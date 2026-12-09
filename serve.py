# Copyright 2026 Google LLC
#
# Licensed under the Apache License, Version 2.0

"""Hybrid PLE harness entrypoint.

Hermes is the primary worker because it is the strongest publicly measured
harness family on PLE. A custom Python agent then performs a bounded,
independent audit and repair pass using the time reserved before the task
deadline. If Hermes cannot start or fails almost immediately, the Python agent
falls back to solving the task itself.
"""

from __future__ import annotations

import os
import sys

import harness
import hermes_runner
import taskbridge


def _flag(name: str, default: bool = True) -> bool:
  """Reads a boolean environment flag."""
  value = os.environ.get(name)
  if value is None:
    return default
  return value.strip().lower() not in ("0", "false", "no", "off")


def _seconds(name: str, default: float) -> float:
  """Reads a positive seconds value from the environment."""
  try:
    return max(1.0, float(os.environ.get(name, str(default))))
  except ValueError:
    return default


HERMES_ENABLED = _flag("HERMES_ENABLED", True)
AUDIT_ENABLED = _flag("AUDIT_ENABLED", True)
# For a six-hour task this reserves the final thirty minutes for audit. The
# subprocess wrapper still scales the reserve down on unusually short tasks.
AUDIT_RESERVE_SEC = _seconds("AUDIT_RESERVE_SEC", 1800)
# A cap, not a target: a sound audit can finish much sooner. If the primary
# finishes early, this cap prevents the second stage from consuming hours.
AUDIT_BUDGET_SEC = _seconds("AUDIT_BUDGET_SEC", 2400)
MIN_AUDIT_SEC = _seconds("MIN_AUDIT_SEC", 420)
# A nonzero exit within this many seconds is treated as an adapter/config
# failure rather than useful partial work.
PRIMARY_STARTUP_FAILURE_SEC = _seconds("PRIMARY_STARTUP_FAILURE_SEC", 180)
# Real time kept after the audit budget so the final protocol response and
# summary call are not squeezed by the second stage.
POST_AUDIT_SEC = _seconds("POST_AUDIT_SEC", 180)


async def _log(session: taskbridge.Session, message: str) -> None:
  """Writes a bounded orchestrator message to the trial log."""
  try:
    await session.log(f"orchestrator: {message}"[:1000])
  except taskbridge.Cancelled:
    raise
  except Exception:
    # Logging must never decide whether task work continues.
    pass


async def _audit(
    session: taskbridge.Session, primary_answer: str, primary: dict
) -> str:
  """Runs the bounded second-stage audit and returns the best available answer.

  Args:
    session: Active task session.
    primary_answer: Untrusted answer emitted by the primary worker.
    primary: Metadata returned by `hermes_runner.run_primary`.

  Returns:
    The auditor's answer when available, otherwise the primary answer.
  """
  left = session.time_left()
  if not AUDIT_ENABLED:
    await _log(session, "audit disabled; returning primary result")
    return primary_answer
  if left is not None and left < MIN_AUDIT_SEC:
    await _log(
        session,
        f"skipping audit: only {left:.0f}s remain; returning primary result",
    )
    return primary_answer

  if left is None:
    budget = AUDIT_BUDGET_SEC
  else:
    budget = min(AUDIT_BUDGET_SEC, max(60.0, left - POST_AUDIT_SEC))
  await _log(
      session,
      "starting audit "
      f"(budget {budget:.0f}s; primary completed={primary.get('completed')}, "
      f"exit={primary.get('exit_code')}, stopped={primary.get('stopped')})",
  )
  pre_audit_final = session.final_message
  try:
    audited = await harness.solve_audit(
        session, primary_answer, budget_sec=budget
    )
  except taskbridge.Cancelled:
    raise
  except Exception as exc:
    await _log(
        session,
        "audit failed; returning primary result "
        f"({type(exc).__name__}: {str(exc)[:300]})",
    )
    session.final_message = pre_audit_final or session.final_message
    return primary_answer or session.final_message
  return audited or primary_answer or session.final_message


async def solve(session: taskbridge.Session) -> str:
  """Runs primary Hermes and then the bounded audit/fallback agent.

  Args:
    session: Active task session.

  Returns:
    The best final summary available after the hybrid run.
  """
  if not HERMES_ENABLED:
    await _log(session, "Hermes disabled; using Python primary solver")
    return await harness.solve(session)

  try:
    primary = await hermes_runner.run_primary(
        session, stop_before_sec=AUDIT_RESERVE_SEC
    )
  except taskbridge.Cancelled:
    raise
  except Exception as exc:
    await _log(
        session,
        "Hermes adapter failed before returning a result; using Python "
        f"primary solver ({type(exc).__name__}: {str(exc)[:300]})",
    )
    return await harness.solve(session)

  answer = str(primary.get("answer") or "")
  early_failure = (
      not primary.get("completed")
      and not primary.get("stopped")
      and int(primary.get("exit_code") or 0) != 0
      and float(primary.get("elapsed_sec") or 0.0)
      < PRIMARY_STARTUP_FAILURE_SEC
  )
  if early_failure:
    await _log(
        session,
        "Hermes exited almost immediately without completing; using Python "
        f"primary solver (exit {primary.get('exit_code')})",
    )
    return await harness.solve(session)

  return await _audit(session, answer, primary)


if __name__ == "__main__":
  print("hybrid harness: hermes primary + bounded python audit", file=sys.stderr)
  taskbridge.run(solve)