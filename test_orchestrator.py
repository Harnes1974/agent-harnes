"""Orchestrator decision-path tests for serve.py with a fake session.

Run: python test_orchestrator.py
No network, no model, no docker required. Exercises the audit skip/preservation
logic that the single submission slot depends on.
"""

import asyncio
import sys

sys.path.insert(0, ".")

import harness  # noqa: E402
import serve  # noqa: E402


class FakeSession:
  """Minimal stand-in for taskbridge.Session covering orchestrator needs."""

  def __init__(self, left):
    self._left = left
    self.final_message = "primary final"
    self.instruction = "task"
    self.workdir = "/work"
    self.mcp_servers = []
    self.limits = {}
    self.logs = []

  def time_left(self):
    return self._left

  async def log(self, msg):
    self.logs.append(msg)


async def main() -> None:
  primary = {"completed": True, "exit_code": 0, "stopped": False}

  # Case 1: audit disabled -> returns primary answer
  serve.AUDIT_ENABLED = False
  session = FakeSession(1500)
  out = await serve._audit(session, "primary answer", primary)
  assert out == "primary answer", out
  print("case1 ok: audit disabled returns primary")
  serve.AUDIT_ENABLED = True

  # Case 2: too little time -> audit skipped
  session = FakeSession(300)
  out = await serve._audit(session, "primary answer", primary)
  assert out == "primary answer", out
  print("case2 ok: insufficient time skips audit")

  # Case 3: audit failure -> primary answer and final_message both preserved
  async def boom(session, report, budget_sec=None):
    session.final_message = "partial audit garbage"
    raise RuntimeError("audit exploded")

  original = harness.solve_audit
  harness.solve_audit = boom
  session = FakeSession(1500)
  out = await serve._audit(session, "primary answer", primary)
  assert out == "primary answer", out
  assert session.final_message == "primary final", session.final_message
  print("case3 ok: audit failure preserves primary and restores final_message")

  # Case 4: audit success -> audited answer returned, budget within cap
  async def good(session, report, budget_sec=None):
    assert budget_sec and budget_sec <= serve.AUDIT_BUDGET_SEC
    return "audited answer"

  harness.solve_audit = good
  session = FakeSession(1500)
  out = await serve._audit(session, "primary answer", primary)
  assert out == "audited answer", out
  print("case4 ok: audit success returned, budget within cap")

  # Case 5: budget = min(cap, left - POST_AUDIT_SEC)
  captured = {}

  async def capture(session, report, budget_sec=None):
    captured["budget"] = budget_sec
    return "x"

  harness.solve_audit = capture
  session = FakeSession(1500)
  await serve._audit(session, "a", primary)
  assert abs(captured["budget"] - 1320) < 1, captured  # 1500 - 180
  session = FakeSession(10000)
  await serve._audit(session, "a", primary)
  assert captured["budget"] == serve.AUDIT_BUDGET_SEC, captured  # capped
  print("case5 ok: budget math correct on both sides of the cap")

  harness.solve_audit = original
  print("ALL ORCHESTRATOR CASES PASS")


if __name__ == "__main__":
  asyncio.run(main())
