# Writeup Draft — PLE Competition Submission
## agent-harnes: A Hybrid Agent Harness for Physical-Engineering's Last Exam

**STATUS: DRAFT v0.1 — verify exact criterion names/weights against the official competition page before final. Max 2000 words. Currently ~1400 body words.**

---

## 1. System Overview

agent-harnes is a hybrid harness that pairs a primary worker (Hermes Agent v0.22.2, pinned to commit d923a5eb) with an audit-oriented wrap-up phase, sharing a hard task deadline. Hermes runs as an isolated subprocess in its own exact-pinned `uv` environment (Python 3.14) and is hard-stopped `AUDIT_RESERVE_SEC` (default 1800s) before the deadline, guaranteeing time for deliverable finalization regardless of how the agent budgeted its own work.

The design emerged from a simple observation about long-horizon engineering tasks: agents fail not only by reasoning poorly but by *running out of clock with nothing on disk*. Our harness treats deliverable existence as a first-class invariant, enforced structurally rather than by prompt exhortation:

- **Deliverable register discipline**: the operating rules injected into every task require the agent to enumerate exact paths, filenames, and formats of all deliverables early, write initial versions early, and validate them from their final paths before finishing.
- **Reproducible computation**: calculations must be performed by scripts whose outputs are captured, not by mental arithmetic in the chat stream.
- **Deadline-aware budgeting**: hard stops and internal wrap-up notices are derived from the task deadline, not fixed turn counts.

*(Figure 1: harness architecture — primary worker, audit reserve, proxy layer, artifact export chain)*

## 2. Insight & Failure Analysis — the ablation that mattered

Our most significant experimental contribution is a controlled ablation separating two failure modes that the agent literature routinely conflates: **infrastructure failure** (insufficient serving throughput causing client timeouts) and **capability failure** (the model cannot follow the instruction even when serving is perfect).

### Setup

Self-hosted `gemma-4-26b` (Q4, 32k context) on a consumer RTX 3060, identical harness, identical task (`engineers-estimate-check`), identical judge — varying only agent parallelism on shared GPU:

| | Config A: 2 parallel agents | Config B: 1 agent (dedicated GPU) |
|---|---|---|
| Effective throughput | ~9 tok/s | ~18 tok/s |
| Turns reached | 35 | 63 |
| API failures in trajectory | repeated timeouts ("didn't answer after 3 attempts") | **zero** |
| Reward | 0.0 | 0.0 |

### The decisive contrast

The task asked for an **audit**: check an existing engineer's estimate (`DSR_Ph3_Engineers_Estimate`) against specific plan sheets (C-6, C-8, C-9) and HGL tables, deliver a corrected Section 2 subtotal, a line-by-line change table, and a revised memo. In Config B — with throughput failure completely eliminated — the model produced a technically dense, internally coherent **original storm-drain design** (14 reaches, HGL profile, $1.27M cost estimate) for a task nobody asked. Every number was plausible; the deliverable was the wrong deliverable.

### The nuance: synthesis vs. audit

A second task in Config B complicated the story productively. On `fire-test-validation-memo` — a **synthesis** task (integrate a companion simulation, certified test report, and client correspondence into a validation memo) — the same model executed correctly: right deliverables in right formats, correct validation methodology (error +13min against acceptance criterion |E| ≤ 11.8min, validation uncertainty ±9min, correct FAIL determination), and even defensible professional judgment, rejecting a client-amended figure in favor of certified data.

**Our refined hypothesis: open-weight models of this class can synthesize but cannot audit.** Synthesis rewards the generative prior; audit requires suppressing it — resisting the pull to produce plausible engineering content and instead verifying specific facts against specific sources, line by line. This is a finer-grained failure characterization than "the model is incapable," and it is actionable: harness designs that decompose audit tasks into bounded synthesis sub-tasks may partially mitigate it.

*(Figure 2: failure-mode decomposition — throughput ablation results and task-type dependency)*

## 3. Cross-Model Comparison

We evaluated three model classes on identical harness and task subsets:

| Model | Class | Serving | Result | Dominant failure mode |
|---|---|---|---|---|
| nanbeige4-3b (bf16) | 3B dense open | local, 9.4 tok/s | 0 tasks in 6 GPU-hours | agentic latency: correct but too slow for deadline |
| gemma-4-26b (Q4) | 26B MoE open | local, 17.9 tok/s | 0.0–0.014 dev subset | instruction drift on audit tasks |
| gemini-4-neon | frontier cloud | API | 0.692 fire-test (reference) | — (capable) |

Three observations:

1. **Throughput is a hidden confound in self-hosted agent evaluation.** nanbeige's correct-but-glacial behavior and gemma's timeout deaths both look like incapability in final scores but are serving artifacts. Any cross-model comparison that does not control per-agent throughput risks attributing infrastructure differences to model quality.
2. **Local coherence does not imply task correctness.** gemma's deliverables were professional-grade documents answering the wrong question. Metrics that reward partial content quality would mis-rate this failure; the binary deliverable-oriented scoring of PLE correctly assigns 0.
3. **The capability gap concentrates in long-horizon instruction fidelity**, not in engineering computation — gemma's hydraulics math was competent throughout.

*(Figure 3: score vs. serving cost/compute scatter — the local models at zero cost, frontier API performance, and the throughput confound annotated)*

## 4. Efficiency & Scaling

The harness is engine-agnostic and was validated end-to-end at zero marginal cost (consumer GPU, open-weight models, no paid API). Practical measurements from our setup:

- Full pipeline (cold start): ~2.5 min to first agent action with warm docker cache
- Single-agent throughput budget on RTX 3060: ~18 tok/s effective, sufficient for completion within deadline at 1-parallel for synthesis tasks
- Checkpointing is built into the evaluation harness: completed trials survive abrupt termination (verified in practice — a power-loss crash preserved 12/12 completed trials; incomplete tasks retry on relaunch)

For the judged Stage 2 we declare `google-cloud/gemini-4-neon` as the target model, based on the cross-model evidence above — not on intuition. Local gemma remains our free pipeline-test harness: it exercises the proxy, tool-use, budgeting, and artifact-export machinery identically, while quality-affecting harness changes are validated surgically (2–5 representative tasks) against the target model rather than by burning full runs.

## 5. Lessons & Transferable Insights

1. **Separate serving failures from model failures before concluding anything.** Our first interpretation of gemma's zero scores blamed capability; the ablation showed infrastructure was the proximate cause of death — but capability was still the limiting factor. Both truths required controlled isolation.
2. **Task-type dependency of failure modes is the actionable granularity.** "The model fails at engineering tasks" is useless; "the model drifts on audit but executes synthesis" suggests concrete harness mitigations (decompose audits, force evidence-citation structure).
3. **Deadline-aware hard stops matter more than agent-internal budgeting.** Agents systematically over-commit their time budget; structural reserves outside the agent's control saved deliverables repeatedly.
4. **Small-model agentic throughput is a first-order constraint, not a detail.** Below ~15 tok/s per agent, long-horizon tasks become practically impossible regardless of model quality — a scaling law practitioners should measure before benchmarking.

---

## TODO before final submission

- [ ] Verify exact 5 criterion names and weights from official competition page; restructure sections to map 1:1
- [ ] Produce 3 final figures (architecture diagram; ablation table/chart; cross-model scatter)
- [ ] Fill spillway result as third data point in ablation
- [ ] Word count trim to ≤2000
- [ ] Export and validate artifacts bundle (`kit artifacts`) — cite exact paths
- [ ] Team name + required boilerplate elements per competition rules
- [ ] If re-grading succeeds: numeric reward for fire-test Config B strengthens Fig 2
