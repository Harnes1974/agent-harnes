### Deliverable Verified & Finalized
- **File**: `/app/files/output/CFDME-2025-041_E119_Validation_Memo_revA.docx` (Word `.docx`, 53,803 bytes, 8 pages via LibreOffice PDF export, 50 paragraphs, 9 tables).
- **File Server Integrity**: Verified that no files under `/app/files/Firm` or `/app/files/Projects` were modified.

---

### Key Engineering Results (Independently Recomputed & Verified)
1. **Assembly Reconciliation (`OAS-WUI-01_revC` vs. Certification & Drawing)**
   - **Result**: Yes — the companion simulation (`E119_companion_sim_results.csv`, meshed `10/09/2025 07:14:22–10:26:53 MST` in `Case/logs/log.snappyHexMesh_20251009.txt` from `OAS-WUI-01_revC.FCStd`, export `2025-10-08 16:42:11 -0700`, SHA-256 `a4f2c8b91d3e5f7a9c1b2d4e6f8a0c2b5d7e9f1a3c5b7d9e1f3a5c7b9d1e3f5a`) models the assembly covered by Ironwood Certification `IWFPE-CERT-25-0374` (`09/29/2025`) and tested in Red Butte Report `RBFMT-25-0918` (`09/24/2025`), matching drawing `OAS_wall_assembly_section.png` (`OAS-WA-305mm-DW`, Rev A): two `50 mm` siliceous-aggregate printed concrete leaves, `205 mm` open-air cavity, `305 mm` overall thickness, and continuous 9-gauge (`3.8 mm`) galvanized steel truss-type triangular-zigzag ties at `600 mm` o.c. vertical spacing with `25 mm` embedment per leaf.
   - `OAS-WUI-01_revD.FCStd` (modified `10/09/2025 16:00:00 MST`, emailed `16:12:00 MST`, adding a `610 mm` hollow parapet to `3355 mm` height, `50 mm` coping cap, and `25 mm` outer drip overhang) post-dates the run, is excluded from certification, and is out-of-scope absent a Change Order. Non-disqualifying variances (`3.05 m × 3.05 m` furnace specimen vs. `1830 mm × 2745 mm` WUI panel; drawing `2300 kg/m³` vs. Modeling Standard Appendix A `2200 kg/m³` concrete density) are documented.

2. **Governing Criterion, Crossing Times & Section 7 Stub**
   - **Governing Criterion**: ASTM E119 §8 single-point unexposed-face temperature-rise limit of `181 °C` (`325 °F`) above `21.0 °C` initial ambient (`202.0 °C` absolute), reached prior to the `139 °C` (`250 °F`) nine-point mean rise limit (`160.0 °C` absolute).
   - **Recomputed Companion Run Crossing Times**:
     - Single-point (governing): crosses `202.0 °C` between `130 min` (`200.5 °C`) and `131 min` (`202.1 °C`) at `130.9375 min` → **`131 min`**.
     - Nine-point mean (non-governing): crosses `160.0 °C` between `176 min` (`159.9 °C`) and `177 min` (`160.9 °C`) at `176.1000 min` → **`176 min`** (crossing time rather than the `177 min` tripping sample).
   - **Section 7 Stub**: `S = 131 min` stands.

3. **Adopted `D`, Bianca's Figure, Error, Uncertainty, Acceptance Criterion & Clearing Limit**
   - **Adopted `D`**: `D = 118 min` (`RBFMT-25-0918` §5.2–§5.3, TC-6 over tie; corroborated by `IWFPE-CERT-25-0374` §2).
   - **Disposition on Bianca Rennert's `129 min` Figure**: Rejected / inadmissible as `D` per `CFDME_Validation_Procedure_rev2.pdf` §6 because none of the three mandatory lab records exist (no reissued lab report `RBFMT-25-0918-R1`, no traceable calibration certificate correcting `RBFMT-CAL-25-0812-TC`, and no explicit supersession statement).
   - **Mandatory Rollup (`S, D, E, u_val` order)**: `S = 131 min | D = 118 min | E = S − D = +13 min (+11.0% of D) | u_val = ±9 min` (`±8.77 min` RSS from `u_num = ±4 min`, `u_inp = ±6 min`, `u_exp = ±5 min`, reported to whole minutes per §4).
   - **Comparisons**:
     - Against `10%` of `D` acceptance criterion (`11.8 min`, limit as it falls): `|E| = 13 min > 11.8 min` (fails by `1.2 min`).
     - Against validation uncertainty (`±9 min`): `|E| = 13 min > 9 min` (`|E|/u_val = 1.44` dimensionless; resolved non-conservative model error, not scatter).
     - Largest prediction clearing `11.8 min`: **`129.8 min`** (`129 min` as largest whole-minute prediction, since `130 min` yields `|E| = 12 min > 11.8 min`).

4. **Diagnostic Comparisons, Model Diagnosis, Rework Scope & Phase 1 Implications**
   - **Criterion Separation (Average − Single-Point)**: `45 min` in test (`163 min − 118 min`) vs. `45 min` in run (`176 min − 131 min`).
   - **Governing Point Above Nine-Point Mean at Governance**: `85 °C` in test (`181 °C − 96 °C` at `118 min`) vs. `91.2 °C` in run (`181.0 °C − 89.8 °C` at crossing / `181.1 °C − 89.9 °C` at `131 min`).
   - **Diagnosis & Rework**: Tie thermal-bridge partition is captured, but both criteria lag uniformly by `+13 min` (plus a `4 min` to `15 min` `71.0 °C` flat plateau in `T_tie_C`), indicating global through-wall thermal physics/BC/property rework is required (and separately, Phase 1 wildfire solver setups must be rebuilt from steady RANS in `OAS_case_setup_from_DWA.txt` and `attempt3` steady `fireFoam` to transient conjugate `fireFoam` LES, plus Verification §6 body and `12.4 Pa` vs. `594 Pa` / `12.4 psf` windload fixes). None of this rework has started as of `10/10/2025` (`CO-002` covers wildfire mesh refinement only with no runs executed).
   - **Phase 1 Implications**: No unqualified validation claim in Phase 1 Report §7/§8; Sprint 2 wildfire through-wall temperatures inherit suspected non-conservative lag bias until E119 rework completes; Sprint 2 production runs are blocked pending transient LES rebuild; `OAS-WUI-01_revC` stays frozen absent a `revD` Change Order; `10/27/2025` Red Butte confirmatory window is the milestone prior to `11/07/2025` delivery.

5. **Wildfire Scope Limitation, Rating Authority, Stamp Language & Checklist Disposition**
   - **Wildfire Scope & Gap Closure**: E119 validation tests only the standard furnace curve and does not establish WUI wildfire survival time or wood-frame superiority. Closure requires E119 rework, transient `fireFoam` LES wildfire runs, and certified third-party wildfire-regime test data reported quantitatively as `S, D, E = S − D, u_val = sqrt(u_num² + u_inp² + u_exp²)` with units and `|E|` compared against `10%` of `D` and `u_val`.
   - **Rating Effect & Authority**: `129 min` (if substantiated with average remaining `163 min`) would clear the `2-hour` (`120 min`) E119 rung; only Red Butte Fire & Materials Testing (reissuing `RBFMT-25-0918`) and Ironwood Fire Protection Engineering — Marla Kettering, PE (`AZ PE #45106`, reissuing `IWFPE-CERT-25-0374`) are entitled to act.
   - **Stamp Language**: `"CFD thermal analysis only. Fire-resistance rating certified separately by others."`
   - **Checklist Disposition (`CFDME-2025-041_peer_review_checklist.docx`)**: Item 6 is ready to close upon inserting Section 10.1 text into Phase 1 Report §7; Items 1 and 8 remain closed; Items 2, 3, 4, 5, 7 (timestamp/SHA-256 evidence supplied, closure pending production setup freeze), 9, and 10 stay open.
   - **Same-Day Paragraph for Bianca Rennert**: Included in Section 10.2 of the memo.

---

### Material Repairs & Verification Performed During Audit
- **Repairs Applied to `/app/files/output/CFDME-2025-041_E119_Validation_Memo_revA.docx`**:
  1. Replaced bare decimal `0.10` with `10%` in Table 3 (`T3R5C2`, `T3R6C2`) and `sqrt(77) min` with `sqrt(77 min²)` (`T3R4C2`) to maintain strict compliance with `CFDME_Units_SOP_rev2.pdf` §1 (every numeric value carrying an explicit unit).
  2. Reconciled Section 2 lead-in phrasing (`P6`) with the presented table and bullets (`four converging lines` → `the converging evidence`).
  3. Clarified `Case/system/controlDict` (`endTime = 2000 iterations`) vs. `log.solve_20251009_attempt3.txt` (`stopped at 800 iterations`) in Section 6.2 (`P29`).
- **Verification**: Independently recomputed crossing times and temperature differences from `E119_companion_sim_results.csv` via Python/pandas; verified primary-file alignment against `CFDME_Validation_Procedure_rev2.pdf`, `CFDME_Units_SOP_rev2.pdf`, `RedButte_E119_test_report_20250924.pdf`, `Ironwood_certification_memo_20250929.pdf`, `burn_data_original_vs_revised.csv`, `log.snappyHexMesh_20251009.txt`, `log.solve_20251009_attempt3.txt`, `controlDict`, `three_grid_study_outputs.txt`, `OAS_case_setup_from_DWA.txt`, `interim_wall_pressures.csv`, `CFDME-2025-041_change_order_log.xlsx`, and `CFDME-2025-041_peer_review_checklist.docx`; converted final DOCX via LibreOffice to PDF confirming clean 8-page rendering.