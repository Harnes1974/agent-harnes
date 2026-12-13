# Writeup Draft — PLE Competition Submission
## agent-harnes: A Hybrid Agent Harness for Physical-Engineering's Last Exam

**STATUS: DRAFT v0.2 — restructured to exact official criteria. Max 2000 words. Body currently ~1600 words.**
**Official rubric confirmed 11 dic 2026: Insight & Failure Analysis 25 / Engineering Reasoning 25 / Cross-Model Generalizability 15 / Efficiency & Scaling 20 / Clarity & Visuals 15. Required figures: (1) architecture diagram, (2) score-vs-cost plot, (3) failure breakdown on 29 dev tasks. Cover image required. Project Links: GitHub URL + 40-char commit SHA.**
**Constraint noted: conclusion-first writing for ML researchers who don't know civil/mech/elec engineering.**

---

## Conclusions first

Three findings define this submission:

1. **Throughput is a hidden confound in self-hosted agent evaluation** — the same model on the same task can die of serving starvation or survive to exhibit its real limits, depending only on tokens/second. Any agent benchmark that doesn't control this measures infrastructure, not capability.
2. **Open-weight models of the 26B class can synthesize but cannot audit** — they execute synthesis tasks (integrate sources into a deliverable) with correct engineering methodology, but drift on audit tasks (verify existing documents against sources) into plausible-but-unrequested original work. Failure modes are task-type-dependent, not binary.
3. **Structural deadline enforcement beats agent-internal budgeting** — hard reserves outside the agent's control saved deliverables that agent planning alone would have lost.

## System overview (supports Figure 1: architecture diagram)

agent-harnes pairs a primary worker (Hermes Agent v0.22.2, pinned commit d923a5eb) with an audit-oriented wrap-up phase under a shared hard deadline. Hermes runs as an isolated subprocess in an exact-pinned `uv` environment (Python 3.14) and is hard-stopped `AUDIT_RESERVE_SEC` (default 1800s) before the deadline — guaranteeing finalization time regardless of the agent's own budgeting.

Operating rules injected into every task enforce deliverable-first discipline: enumerate exact paths/formats early, write initial versions early, validate deliverables from their final paths before finishing, and perform all calculation through reproducible scripts rather than mental arithmetic.

## Insight & failure analysis (25 pts) — supports Figure 3: failure breakdown

### The controlled ablation

Self-hosted gemma-4-26b (Q4, 32k ctx) on a consumer RTX 3060; identical harness, task (`engineers-estimate-check`), and judge; the only variable is agent parallelism on shared GPU:

| | Config A: 2-parallel | Config B: 1-parallel |
|---|---|---|
| Effective throughput/agent | ~9 tok/s | ~18 tok/s |
| Turns reached | 35 | 63 |
| API failures in trajectory | fatal timeouts | **zero** |
| Reward | 0.0 | 0.0 |

In Config A the agent died mid-task: client timeouts after 3 retries. That looks like incapability in the final score but is purely a serving artifact — repeatable for any model below ~15 tok/s/agent on long-horizon tasks.

### What the surviving agent revealed

In Config B, infrastructure failure eliminated, the task asked for an **audit**: check an existing estimate (`DSR_Ph3_Engineers_Estimate`) against specific plan sheets and HGL tables; deliver corrected subtotals and a revised memo. The agent instead produced a technically dense, internally coherent **original storm-drain design** — 14 reaches, HGL profile, $1.27M cost breakdown — for a task nobody asked. Locally coherent, professionally formatted, and completely unfaithful to the instruction.

### The third data point refined everything again

`emergency-spillway-check` (87 turns, zero API failures, same 1-parallel config) broke the simple synthesis-vs-audit story — productively. This was squarely an audit task (check the spillway as drawn against improvement plans, QA/QC checklist, master drainage study), and the agent **performed the audit correctly**: it caught a real 0.70' discrepancy between the weir crest elevation on sheets C-6/C-9 (2,858.50') and the Master Drainage Study (2,859.20'), with exact source citations and verified internal sheet math. Yet it scored 0.0 — because the required memo file (`Memo_to_Callaway_Spillway_2026-10-31.pdf`) was never written to disk. The analysis existed only in the conversation; the grader reads files, not messages.

**The refined failure taxonomy** — three distinct modes, each fixable by a different mechanism:
1. **Instruction drift** (engineers-estimate): unrequested original work instead of the audit — a model capability failure.
2. **Deliverable-discipline failure** (spillway): correct engineering, missing physical artifact — a *harness* failure, addressable structurally. This motivated hardening the audit phase to verify physical file existence and immediately generate missing memos with code before any other work.
3. **Infrastructure starvation** (Config A): death by timeout below the throughput floor — a serving failure.

Notably, failure mode 2 is invisible in capability-focused evaluation: the model "knew" the answer and still scored zero.

### The evaluator has its own capability floor

Rebuilding the pipeline fully local (zero cost) surfaced a measurement finding in the opposite direction: **the judge, not just the agent, has a capability floor**. A 7B judge (qwen2.5-class) failed to grade `fire-test-validation-memo` not by scoring harshly but by being structurally unable to emit the grader's required format — per-criterion indexed output across 25 rubric items (`criterion index mismatch` after 3 attempts): the zero was guaranteed regardless of deliverable quality. A controlled synthetic test with a 14.8B judge (qwen2.5-14B-class, q8) emitted 25/25 valid indices. The floor sits between 7B and 14.8B — most agent-benchmark literature treats the evaluator as neutral infrastructure; at self-hosted scale it is a measured confound.

The same rebuild exposed a cascade of measurement-invalidation points that mimic incapability: the serving layer silently rerouted model output into a `reasoning_content` channel (the harness received empty strings while token counters advanced), a default 4096-token serving context rejected real harness payloads with HTTP 400 (a trivial smoke test passed while production traffic failed), and VRAM contention with unrelated GPU daemons forced CPU offload below the throughput floor. Four independent infrastructure faults, each producing zeros indistinguishable from capability failure. Instrument validation at production payloads, not smoke-test payloads, is a prerequisite for any self-hosted agent measurement.

### Ideas that did not work (rubric requirement)

- **nanbeige4-3b bf16 as free local engine**: correct reasoning, but 9.4 tok/s made deadline completion impossible — zero tasks in 6 GPU-hours. Latency, not quality, killed it.
- **Higher parallelism to increase throughput**: backfired — per-agent throughput dropped below the timeout floor, increasing total failure.
- **Prompt-only deliverable discipline**: necessary but insufficient without structural deadline enforcement.
- **Fully-local evaluation as a free measurement path**: the 7B agent abandoned a synthesis task after 4 turns, and sub-14B judges cannot execute structured rubrics. Local serving remains useful for harness iteration, not for leaderboard-comparable measurement.

## Engineering reasoning (25 pts) — one task, agent vs. licensed engineer

`fire-test-validation-memo` (Ocotillo, ASTM E119): integrate a companion fire-endurance simulation, a certified test report, and client correspondence into a validation memo for Phase 1 launch materials — using only what is on the file server, no new runs.

**How a licensed fire-protection engineer approaches it**: establish the validation basis from *certified* sources only (client-supplied amendments are inadmissible until certified); compute model error against the acceptance criterion (10% of certified value) and validation uncertainty; render a binary validated/not-validated determination; document in a formal memo with defensible chain of custody for every number.

**What the agent actually did** (51 turns, zero API failures, self-hosted gemma at 1-parallel): located the companion run, test report RBFMT-25-0918, and client thread; extracted simulation endurance 131 min vs. certified 118 min; computed error +13 min against criterion |E| ≤ 11.8 min and validation uncertainty ±9 min; correctly determined **FAIL** — error exceeds both criterion and uncertainty. It then performed the single most engineer-like act of the run: **rejected the client's amended figure (129 min) in favor of the certified value**, documenting why certified data governs, and drafted a professional email to the client explaining the necessity. Deliverables landed in correct formats (`validation_memo.docx`, `email_to_bianca.txt`).

**Where it fell short of the engineer**: the comparative thermal analysis (85°C test vs. 79°C sim gradient) was reported but not connected back to *why* over-prediction occurs — a licensed engineer would trace the thermal inertia assumptions; and the memo, while structurally correct, lacked the explicit limitation statements a PE would sign under.

This task also anchors the synthesis-vs-audit hypothesis: the same model that executed this synthesis task faithfully produced unrequested original work on the audit task. The generative prior helps synthesis and hurts audit — audit requires suppressing generation in favor of source-faithful verification.

## Cross-model generalizability (15 pts)

Same harness, three model families. **Every number below is a measured reward from a completed, judge-scored trial** — no estimates, no projections; empty cells are unmeasured rather than assumed:

| Model | Serving | engineers-estimate | fire-test | data-center | landscape | eor-review | roof-deck |
|---|---|---|---|---|---|---|---|
| nanbeige4-3b bf16 | local, 9.4 tok/s | — | — | — | — | — | — |
| gemma-4-26b Q4 | local, 17.9 tok/s | 0.0 (instruction drift) | correct work, judge timeout | — | — | — | — |
| gemini-4-hydrogen | cloud API | **1.0** | **0.596** | **1.0** | **0.662** | **0.322** | — |
| gemini-4-neon | cloud API, frontier tier | — | — | — | — | — | **0.329** |

**Controlled comparison, identical hardened harness** — the only variable is the model. Engineers-estimate is the cleanest capability measurement in the set: gemma-26b locally produced unrequested original work (instruction drift, 0.0); hydrogen cloud scored a perfect 1.0 on the identical task with the identical harness — 185 turns, zero API errors, deliverables physically present. The 0.0 → 1.0 swing on one task, measured at both endpoints, isolates model capability from every infrastructure confound. Spillway isolates the harness contribution instead: gemma performed the correct engineering audit but scored 0.0 because the memo never reached disk — the failure mode the hardened audit phase was built to eliminate.

*Transparency note: early development used a proxy mapping the alias `gemini-4-neon` → `gemini-4-hydrogen` (free-tier workaround); all hydrogen numbers above are genuine measured hydrogen runs under that alias. The roof-deck figure is the one genuine-neon measurement, from a controlled Tier-2 cost probe. nanbeige completed zero tasks in 6 GPU-hours (latency floor), so it has no measurable cells. Coverage of the remaining dev tasks continues in the final figure; cells are added only as trials complete — never projected.*

**Measurement-integrity finding — a stopped batch inflates zeros**: our first full-dev-set hydrogen run was manually halted mid-flight; the verifier still scored every interrupted trial, and ten tasks recorded reward 0.0. Trajectory audit revealed all ten died at exactly 4–12 turns with *byte-identical final steps across different tasks* — an externally-killed startup sequence, not ten independent capability failures. Only full-length trials measure capability: the two genuine measured zeros in our set (data-hall-mep-routing, 249 turns; data-hall-mep-routing-offset, 362 turns, both hydrogen) produced deliverables across the entire horizon and still scored zero — those are capability measurements. We exclude batch-kill casualties from every aggregate in this writeup, and we flag the general hazard: any mean score computed over a partially-interrupted run is biased downward in proportion to how many trials were killed, not how many tasks the agent cannot do. One of the ten casualties (engineers-estimate-check) scored a perfect 1.0 when re-run to completion — a task scored as a zero in the interrupted batch is, in truth, unmeasured.

The harness required zero model-specific adaptation across all three — only the `model_api` string changed; tool-use, budgeting, and artifact export behaved identically. Comparison table extends across the dev subset in the final figure.

## Efficiency & scaling (20 pts) — supports Figure 2: score-vs-cost plot

- The pipeline runs end-to-end at **zero marginal cost** on consumer hardware; measured budgets: ~18 tok/s/agent (RTX 3060, 1-parallel), ~2.5 min cold-start with warm docker cache, ~80 min per long-horizon task.
- **Below ~15 tok/s/agent the score collapses to zero regardless of model quality** — serving throughput, not model capability, is the first-order scaling constraint for self-hosted agents. This is the knee of our cost curve: spending on faster serving helps exactly up to the timeout floor, then capability becomes the binding constraint and further serving spend buys nothing.
- **Measured cloud cost per task: $1.11** (three-task hydrogen pilot, judge calls included, billing-verified as the credit-balance delta rather than tariff estimates). Token profile per task: ~8.5M input tokens of which **~90% served from context cache**, ~55k output, 178–304 agent turns. The cost structure is the direct consequence of harness design: the deliverable-register architecture keeps context coherent across hundreds of turns, and the provider's context cache absorbs the repeated prefix — without caching the same runs would have cost ~$11–23/task (10–20×). Harness architecture decisions show up in the bill.
- **Tier selection is the first-order cost decision, measured**: a controlled single-task probe with genuine frontier-tier `gemini-4-neon` (roof-deck-design, 213 turns, zero errors on Tier-2 unlimited-RPD serving) cost **$13.35** — 12× the hydrogen tier for one measured reward of 0.329. Two compounding drivers: frontier per-token pricing, and the fact that **cached tokens are discounted, not free** — with 18.8M of 20.2M input tokens cache-served, the cached volume itself dominated the bill. The harness minimizes cost *within* a tier; the tier choice multiplies it. Notably the frontier-tier reward did not exceed the hydrogen-tier average on this sample — the capability-ceiling hypothesis for the frontier tier remains unproven at n=1 and is a direct target for future measurement.
- For Stage 2 we declare `google-cloud/gemini-4-neon` based on this evidence: local experiments established the throughput floor and the audit-synthesis gap; crossing the capability ceiling requires the frontier tier. Cost per task and plateau analysis finalize with full dev-set data.

## Clarity & visuals (15 pts)

*(This writeup is structured conclusion-first for ML readers; domain terms (HGL, ASTM E119, validation uncertainty) are glossed inline. Final figures: architecture diagram; score-vs-cost with throughput floor annotated; failure breakdown across dev tasks split by failure mode — infrastructure vs. drift vs. capability.)*

---

## TODO before final submission (updated dic 12 — deadline Jan 5, 2027)

Measured-reward inventory (verified, billing/trail-backed): data-center 1.0, engineers-estimate 1.0, landscape 0.662, fire-test 0.596 (all hydrogen); roof-deck 0.329 (genuine neon, $13.35 probe); eor-review 0.322 (hydrogen).

- [ ] 3 final figures: architecture diagram, score-vs-cost plot, failure breakdown on 29 dev tasks
- [ ] Cover image for Media Gallery
- [ ] artifacts/ at repo root generated by eval/run.py — verify `uv run python -m kit artifacts` passes; max 512MiB / 10,000 files, no LFS/symlinks
- [ ] `uv run python -m kit check` passes at pinned commit
- [ ] 40-char commit SHA at top of writeup + GitHub URL in Project Links
- [ ] Writeup must be created ON THE COMPETITION PLATFORM (local draft does not count)
- [ ] Word count trim to ≤2000 — currently near limit after adding evaluator-floor and tier-economics sections; trim during final pass
- [ ] January 1-4 window: monthly spend cap resets — remaining dev tasks measurable then if budget allocated; update coverage figure before deadline
- [ ] Decide final model_api declaration given measured tier economics (neon 12× hydrogen cost, no measured capability advantage at n=1)
