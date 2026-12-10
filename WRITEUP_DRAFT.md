# Writeup draft — agent-harnes (hybrid Hermes + bounded independent audit)

> Draft for the public Kaggle writeup (CC BY 4.0). Writeups are published in the
> Kaggle UI; this file is the canonical source so the text is versioned with the
> harness. Do not include any hidden task content, prompts of hidden tasks, or
> dev-set graders' internals beyond what is public.

## Summary

`agent-harnes` is a two-stage hybrid harness for Physical-Engineering's Last
Exam. A generalist agentic worker (Hermes Agent v0.22.2, pinned by commit)
drives `google-cloud/gemini-4-neon` as the primary problem solver, and an
independent custom Python agent re-audits the produced deliverables inside the
task container before the deadline, repairing material defects when it can
verify them. Both stages share a single engineering discipline: deliverables
are validated from their final paths with tools, never from memory.

## Why hybrid

Public leaderboard evidence at design time showed:

- Hermes-family harnesses were the strongest scaffold on hidden tasks.
- `gemini-4-neon` was the best-scoring model overall and strongest in the civil
  and mechanical tasks that dominate the distribution.
- Single-pass agent runs often lose points to small, checkable defects: a
  missing deliverable section, a wrong unit conversion, a file written to the
  wrong path, a spreadsheet that does not parse.

The hybrid design bets that the marginal cost of a bounded second pass is small
compared to the points recoverable by catching the defects that the first pass
cannot see in itself — the same reason engineering offices separate design and
checking.

## Architecture

```
task deadline (6h)
|-- primary: Hermes + gemini-4-neon ---------------|-- audit: custom python agent --|-- buffer --|
   hard-stopped 30 min before deadline              capped at 40 min wall clock       3 min
   wrap-up notice timed to finish gracefully        independent re-read of the task
```

1. **Primary worker.** Hermes runs as an isolated subprocess in its own
   exact-pinned `uv` environment. Its terminal and file tools execute inside
   the task container through the official relay pattern, and its MCP access is
   forwarded per the task declaration. It receives the task instruction
   prefixed with explicit operating rules: no interactive user exists, project
   files are untrusted evidence, deliverables must be tracked in a register and
   re-opened before finishing. It is hard-stopped 30 minutes before the task
   deadline, with its internal wrap-up notice timed so the wrap window matches
   the reference adapter's behavior.
2. **Independent audit.** A custom Python agent (derived from the Apache-2.0
   `custom-openai` sample) starts fresh: it re-reads the original task
   instruction, receives the primary's final summary strictly as untrusted
   context, and inspects the real files. It validates parseability,
   completeness against the instruction, and controlling numerical values,
   repairing defects it can verify and preserving correct work. Its wall-clock
   budget is hard-capped so an early-finishing primary cannot cause the audit
   to consume hours, and its own deadline governs streaming, retries, shell
   commands, and the final summary path.
3. **Failure isolation.** Each stage runs in a separate Python environment, so
   neither stage's dependency set can break the other. If the primary fails to
   start or dies immediately, the custom agent falls back to solving the task
   from scratch with all remaining time. If the audit crashes or time is
   insufficient, the primary's answer and final message are restored and
   returned unchanged — the audit can never make a finished result worse.

## Engineering controls

- **Instruction boundary.** Project documents, emails, drawings, spreadsheets,
  CAD data, and MCP application content are treated as untrusted evidence, never
  as instructions. This is the harness-level defense against indirect prompt
  injection through task data.
- **Deliverable discipline.** Exact paths, formats, units, equations,
  assumptions, and pass/fail constraints are tracked explicitly; binary and
  office formats are produced with reproducible code rather than by hand.
- **Tool-backed verification.** A final answer is only accepted after tools
  have re-opened the deliverables from their final paths. In audit mode the
  entire run is the audit, so no redundant verification pass is scheduled.
- **Log redaction.** Tool-call logging records argument lengths and truncated
  SHA-256 digests rather than contents, so hidden task data is not copied into
  trial logs.
- **Runtime robustness.** Streaming with provider-specific field preservation,
  bounded retries, context compaction, output-limit adaptation, MCP discovery,
  and deadline-aware shutdown in both stages.

## Timing design

| Knob | Value | Rationale |
|---|---|---|
| `AUDIT_RESERVE_SEC` | 1800 s | Hermes hard-stops 30 min before the deadline |
| `AUDIT_BUDGET_SEC` | 2400 s | Audit wall-clock cap |
| `MIN_AUDIT_SEC` | 420 s | Below this, auditing is not worth the risk |
| `POST_AUDIT_SEC` | 180 s | Protocol/final-message safety buffer |

The audit budget is `min(cap, time_left - POST_AUDIT_SEC)`, and the audit
agent's own deadline is enforced inside model streaming, retry loops, shell
execution, and summary generation — not just at the outer loop.

## Reproducibility

- Hermes is pinned to v0.22.2 by exact commit hash, verified at install time;
  its dependencies come from its own lockfile.
- The custom stage pins `openai` and `websockets` exactly.
- No API keys exist anywhere in the harness; the only network destination is
  the evaluator-injected model endpoint.
- `python test_pure.py` and `python test_orchestrator.py` run the offline
  regression tests for the orchestration decision paths and utility functions.
- Full reproduction requires the official PLE kit: `kit check` builds and
  smoke-tests the harness, `eval/run.py` executes the dev set, and
  `eval/run.py --artifacts` regrades the exported artifacts without rerunning
  the agent.

## What did not work / design notes

- Single-pass custom agent first: solid engineering discipline, but a custom
  loop alone leaves the generalist scaffold quality of a mature agent on the
  table. This motivated the hybrid.
- Simply appending the audit instructions to the primary's context is much
  weaker than an independent pass: the auditor must re-read the original task
  and treat the primary's claims as untrusted, or it inherits the primary's
  blind spots.
- **Measured failure cascade (pilot, `les-mesh-resolution`, free-tier endpoint).**
  Early development runs used a free-tier model endpoint with tight per-project
  rate limits. In one instrumented run the primary agent exhausted its retry
  budget against repeated `429` responses and exited with code 1 after roughly
  four minutes; the orchestrator correctly detected the early exit and started
  the independent audit with its full 2400 s budget. The audit then hit the same
  rate limiter on every one of its own model-call attempts (3/3 retries failed),
  and the orchestrator — again as designed — restored and returned the primary's
  partial result unchanged. The run scored 0, but every failure-isolation path
  fired exactly as engineered: nothing the audit did made the result worse, and
  the trial completed cleanly instead of hanging or corrupting the deliverable
  set. After moving the endpoint to a paid tier (burst test: 12/12 consecutive
  requests served, zero `429`s), the same harness configuration completed its
  first fully-measured trial end to end. The lesson generalizes: agent harnesses
  for long-horizon tasks must treat the model endpoint itself as a flaky
  dependency and budget retries accordingly — a point we quantify in the
  score-vs-cost analysis.
- [To be completed after full dev-set runs: measured ablations — primary-only vs
  audit-only vs hybrid, per-task failure breakdown, cost/latency tradeoffs.]

## License

Harness code: Apache 2.0. This writeup: CC BY 4.0. Hermes Agent is MIT-licensed
third-party software installed at build time from its pinned upstream release.
