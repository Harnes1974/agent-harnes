# agent-harnes

Hybrid agent harness for **Physical-Engineering's Last Exam (PLE)**.

## Architecture

Two cooperating stages share the task deadline:

1. **Primary worker — Hermes Agent v0.22.2** (pinned to commit `d923a5eb`), driven through the official PLE `hermes-opus` adapter pattern. Public leaderboard evidence showed Hermes-family harnesses strongest on hidden tasks, and `google-cloud/gemini-4-neon` is the best-scoring model overall (and strongest in civil/mechanical, the majority of the task distribution). Hermes runs as an isolated subprocess in its own exact-pinned `uv` environment (`/opt/harness/venv`, Python 3.14). It is hard-stopped `AUDIT_RESERVE_SEC` (default 1800 s) before the task deadline, with its internal wrap-up notice timed so it can still finish gracefully.
2. **Independent auditor/fixer — custom Python agent** (`harness.py`, derived from the Apache-2.0 `custom-openai` sample) running in a separate venv (`/opt/harness/audit-venv`, Python 3.12) so neither stage's dependencies can break the other. It re-reads the original task, treats the primary's summary as untrusted, inspects the real deliverables with tools, recomputes controlling values, repairs material defects, and preserves correct work. Its wall-clock budget is capped (`AUDIT_BUDGET_SEC`, default 2400 s) so an early-finishing primary cannot cause the audit to consume hours.

### Orchestration (`serve.py`)

- Hermes exits almost immediately with an error → the Python agent **falls back to solving the task from scratch** with all remaining time.
- Hermes adapter itself crashes → same full fallback.
- Audit succeeds → its summary is the final answer.
- Audit crashes or there is not enough time → the primary answer is returned unchanged (the pre-audit `final_message` snapshot is restored so partial audit output can never clobber a finished primary result).

### Files

- `serve.py` — hybrid orchestrator and PLE WebSocket entrypoint.
- `hermes_runner.py` — Hermes subprocess adapter (relay, MCP passthrough, provider routing, time budgeting) with engineering operating rules injected into the task query.
- `harness.py` — the custom engineering agent (primary fallback + audit mode).
- `task_env/` — Hermes terminal backend plugin that executes inside the task container through the relay.
- `taskbridge.py` — Apache-2.0 PLE protocol implementation from the official samples.
- `thinking_patch.py` — official install-time patch preserving Claude thinking blocks (kept for Claude fallback scenarios).
- `submission.yaml` — model, build, serve, and timing configuration.
- `requirements.txt` — audit-venv dependencies only (Hermes uses its own lockfile).

## Engineering controls in the custom agent

1. **Read-only container reconnaissance** before the first model turn: file inventory, executables, relevant Python modules.
2. **Instruction-boundary defense**: project documents, emails, drawings, spreadsheets, CAD content, and MCP data are untrusted evidence, never commands.
3. **Deliverable discipline**: exact paths, formats, units, equations, assumptions, constraint registers, reproducible calculations.
4. **Tool-backed final audit**: deliverables must be reopened and validated before a final answer is accepted (in primary mode); audit mode *is* the audit, so no redundant second pass.
5. **Log redaction**: tool arguments are logged as length + truncated SHA-256 digests, never raw file/command contents — hidden task data is not copied into trial logs.
6. **Robust runtime**: streaming, provider field preservation, retries, context compaction, output-limit adaptation, MCP discovery, deadline-aware shutdown.

## Timing configuration (env)

| Variable | Default | Meaning |
|---|---|---|
| `AUDIT_RESERVE_SEC` | 1800 | Hermes is stopped this long before the deadline |
| `AUDIT_BUDGET_SEC` | 2400 | Hard cap on audit wall-clock time |
| `MIN_AUDIT_SEC` | 420 | Below this much remaining time, audit is skipped |
| `POST_AUDIT_SEC` | 180 | Protocol/summary buffer after audit budget |
| `HERMES_ENABLED` / `AUDIT_ENABLED` | true | Stage kill-switches for ablation |
| `MAX_OUTPUT_TOKENS` / `COMPACT_AT_TOKENS` / `VERIFY_MIN_SEC` | 32000 / 150000 / 420 | Custom agent model/context controls |

## Runtime boundaries

No API keys in the repo. No internet access is used inside the task container; the only network calls are to the evaluator-injected model endpoint. Task files are accessed exclusively through the competition protocol. Hidden task content is not written to persistent storage or trial logs. `.env` files are git-ignored and must never be committed.

## Local validation

Requires WSL 2 + Docker on Windows; both this repo and the official PLE repo should live in the Linux filesystem, not `/mnt/c`.

```bash
# from the official PLE repository root
uv run python -m kit validate ../agent-harnes
uv run python -m kit check ../agent-harnes --env-file local.env
```

Full dev-set run (needs Harbor, HF dataset access, and the Google Cloud model proxy):

```bash
uv run python eval/run.py ../agent-harnes --env-file local.env
uv run python -m kit artifacts ../agent-harnes
uv run python eval/run.py --artifacts ../agent-harnes --env-file local.env
```

Never create or edit `artifacts/` manually. Re-run the dev set after any harness change and commit harness and artifacts together. **There is only one submission slot** — the dev set is the only safety net.

## License

Apache 2.0. See `LICENSE`. Hermes Agent is MIT-licensed third-party software installed at build time from its pinned upstream release.
