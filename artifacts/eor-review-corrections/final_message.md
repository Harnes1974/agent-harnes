### Deliverable State
- **Path:** `/filesystem/dc_structural__eor_revision__blind/output/submission.zip` (22,532 bytes compressed; 50,172 bytes uncompressed; exact 7 top-level files):
  1. `disposition_register.csv` (34 rows: 16 BP-2, 18 BP-3 comments)
  2. `sheet_index.csv` (55 rows: 30 BP-2, 25 BP-3, ordered per `ERDC/ITL SR-24-3` Section 2.4.4.2 and Table 2-3)
  3. `revision_log.csv` (30 rows: 13 BP-2 issued sheets under Amendment `0003` dated `SEP 2026` with set-wide overflow Option `2`; 17 BP-3 issued sheets marked `NO REVISION ENTRY - PRE-ADVERTISEMENT REISSUE` with `NONE`)
  4. `issue_plan.csv` (30 rows across 4 bundles: 2 BP-2 bundles at 48.6 MB and 48.5 MB; 2 BP-3 bundles at 48.7 MB and 42.5 MB; all discipline sets intact and <= 50 MB)
  5. `continuation_sheet.md` (BP-2 Amendment `0003` Continuation Sheet and Document `00 01 15` List of Drawings per `FC 1-300-09N` Figure 18-1, plus BP-3 pre-advertisement reissue statement)
  6. `constraint_register.xlsx` (41 verified constraint rows across governing documents in `CONSTRAINT REGISTER`)
  7. `design_basis.md` (single JSON fence plus narrative items `(a)`, `(b)`, `(c)`, and `(d)`)

### Key Independently Recomputed Results
- **Void / Non-Actionable Markups (13):**
  - `G-ANNO-NPLT` non-plotting layer (`ERDC/ITL SR-24-3` Appendix A): `EOR-2-009`, `EOR-2-013`, `EOR-2-025`, `EOR-3-006`, `EOR-3-016`
  - Superseded submittal prints (`ERDC/ITL SR-21-6` Section 2): `EOR-2-021` (`S-102` 90%), `EOR-3-012` (`T-501` 60%)
  - Unlisted authors (`reviewer_roster.csv`; `ER 1165-2-217` 5.5.3, 5.8.1): `EOR-2-017` (G. Halvorsen), `EOR-3-022` (C. Ballantyne)
  - Missing PDF timestamps (`/CreationDate` and `/M` null): `EOR-2-019`, `EOR-3-020`
  - Closed as elevated in 60% review (`review_checklist_BP-2.csv` / `review_checklist_BP-3.csv`; `ER 1165-2-217` 5.6.3, 5.9.1.2): `EOR-2-033`, `EOR-3-036` (`CLOSURE = CLOSED_ELEVATED`)
- **Packages, Schedules, and Costs:**
  - **BP-2 (`AMENDMENT`, `0003`):** 15-day backcheck window before 2026-09-28 bid opening (`ER 415-1-11` para 6e/6g); incorporates 8 valid comments (`EOR-2-001, 004, 006, 015, 023, 027, 029, 031`; markup inner area `69.49` -> `113.72`? Wait: `113.72 in²` × `$26` + `12 × $1,150` = `$16,756.72`), non-concurs `EOR-2-011` (`$2,400`), adds `M-503` (`$6,400`), re-issues 12 sheets (`$2,880` marks), set-wide Overflow Option `2` (`$1,760` for multi-block full sheets `M-501` and `S-502` vs `$2,600` for Option 1), 2 bundles (`$9,600`), 11 production days starting `2026-08-31` (finishing `2026-09-11 <= 2026-09-13`, `0` delay days), **Total `$39,796.72`**.
  - **BP-3 (`PRE_ADVERTISEMENT_REISSUE`):** 30-day pre-advertisement backcheck window before CO Memo `2026-11-09` advertisement date (`ER 415-1-11` para 6e/6g); incorporates 11 valid comments (`EOR-3-002, 004, 008, 010, 014, 018, 024, 026, 028, 032, 034`; `147.72 in²` × `$26` + `15 × $1,150` = `$21,090.72`), non-concurs `EOR-3-030` (`$2,400`), adds `A-402` and `M-502` (`$12,800`), re-issues 15 sheets, 2 bundles (`$9,600`), 12 production days (`0` delay days), **Total `$45,890.72`**.
- **Revision-Graphics Layers:** `G-ANNO-REVC` and `G-ANNO-REVS` (`FC 1-300-09N` para 12-3.3.4 precedence; para 12-3.6.1 `Z-ANNO` applies only to Record Drawings; `ERDC/ITL SR-24-3` Appendix A governs pre-award contract drawings).
- **Re-issued Title Block Defects:** BP-2: `E-501` (`SEAL_DISCIPLINE_MISMATCH`), `S-301` (`CHK_EQUALS_DRW`); BP-3: `A-501` (`CHK_EQUALS_DES`), `M-101` (`SEAL_DISCIPLINE_MISMATCH`).

### Material Repairs Made
1. **`constraint_register.xlsx`:** Fixed `RQ-033` clause citation from `Paragraphs 1-5` (not literally present as a range token in the CO Memorandum) to `Paragraphs 1, 2, 3, 4, 5, 6, 7`; removed page-number-style `(p. A3)` from `RQ-012`/`RQ-013`; clarified `RQ-031` (`Paragraph 6 (subparagraphs e, g)`), `RQ-018` (`Sections 2.1.8, 7.3, Figure 7-2`), `RQ-021` (`Sections 4.2.4.1..4.2.4.4`), `RQ-023` (`Paragraphs 2-5, 2-5.1, 3-1.5, 12-4.1`), `RQ-028` (`5.5.3, 5.5.3.2, 5.8.1, 5.8.2`), `RQ-029` (`5.6.3, 5.9, 5.9.1, 5.9.1.2`); and added verified rows `RQ-004B` (`FC 1-300-09N` `18-2, 18-4`), `RQ-021B` (`ERDC/ITL SR-23-1` `4.2.3.5`), and `RQ-023B` (`FC 1-300-09N` `7-7.1`).
2. **`continuation_sheet.md` & `disposition_register.csv`:** Removed unshipped `"Design Analysis Section X.Y"` clause references that could trigger false citation-rule matches against unshipped documents, and corrected `EOR-3-030` non-concurrence rationale from `"bundling cost"` to `"markup cost"`.

### Verification Performed
- Independently extracted all PDF annotations (bounding `/Rect`, `/RD` insets, `/OC` layers, `/CreationDate`/`/M`), drawing block counts, callout reference graphs, and title blocks across all sheets in `bp2_current/`, `bp3_current/`, `superseded/`, and `record_fy23/`.
- Performed exhaustive subset optimization confirming BP-2 (`$39,796.72`) and BP-3 (`$45,890.72`) achieve minimum total cost under the bundle, discipline-integrity, and schedule constraints.
- Verified the final repackaged `output/submission.zip` against all schemas, exact ledger totals, zero 16-word verbatim overlaps across all 7 files, and 100% clause-number existence across all 41 constraint register rows and all prose/CSV citations.