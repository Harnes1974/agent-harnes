### Audit Outcome & Deliverable Register

No material defects were found; no repairs were required and no other files on `/app/files` were modified.

- **Deliverable verified:** `/app/files/output/CFDME-2025-041_E119_validation_memo_revA.docx` (53,861 bytes; valid `.docx` archive with 19 XML/relationship parts; renders cleanly to 7 balanced US Letter pages via LibreOffice Writer).

---

### Independently Verified Key Results (as of 10/10/2025)

1. **Assembly Identity & Certification Coverage:**
   - The companion run (`E119_companion_sim_results.csv`, geometry `OAS-WUI-01_revC`) models the same double-wythe printed-concrete wall assembly tested in Red Butte Report `RBFMT-25-0918` (09/24/2025, §2) and certified in Ironwood Certification Memorandum `IWFPE-CERT-25-0374` (09/29/2025, §1.2): two 50 mm siliceous-aggregate printed concrete leaves (20 mm bead pitch), 205 mm open-air uninsulated cavity (no fill, membrane, or fire-stop), 305 mm overall thickness, and continuous 9-gauge (3.8 mm) galvanized steel truss-type ties at 600 mm o.c. vertical spacing with 25 mm embedment into each leaf.
   - `CFDME-2025-041_Phase1_report_revB.docx` (§3.5) and `CFDME-2025-041_scoping_memo_20251008.docx` (§6) confirm drawing ID `OAS-WA-305mm-DW` (`OAS_wall_assembly_section.png`) denotes `OAS-WUI-01_revC`.
   - `OAS-WUI-01_revD.FCStd` (transmitted 10/09/2025, adding a 610 mm hollow parapet to 3355 mm total height with 50 mm coping cap and 25 mm outer drip overhang) is absent from the companion run and 10/09/2025 morning mesh (`log.snappyHexMesh_20251009.txt`), and sits outside Ironwood §1.2 and SOW §2/§8.

2. **Governing Criterion, Crossing Times, and Section 7 Stub:**
   - Initial ambient temperature is `21.0 °C` in both `RBFMT-25-0918` (§3.4) and `E119_companion_sim_results.csv` (`t = 0 min`).
   - **Governing criterion:** Single-point unexposed-face rise of `181 °C` (`325 °F`), i.e., `202.0 °C` absolute (earlier of the two ASTM E119 §8 criteria).
   - **Simulation single-point crossing time (`S`):** Bracketed between `130 min` (`200.5 °C`, `179.5 °C` rise) and tripping sample `131 min` (`202.1 °C`, `181.1 °C` rise); linear crossing time is `130.9375 min` (`130.94 min`), rounding to `131 min` to the nearest minute. The Section 7 stub prediction (`S = 131 min`) stands.
   - **Simulation nine-point average crossing time (non-governing, `139 °C` / `250 °F` rise, `160.0 °C` abs.):** Bracketed between `176 min` (`159.9 °C`, `138.9 °C` rise) and tripping sample `177 min` (`160.9 °C`, `139.9 °C` rise); linear crossing time is `176.1000 min`, rounding to `176 min` to the nearest minute (reported as crossing time rather than the `177 min` tripping sample).

3. **Adopted `D`, Bianca's Figure, Error, Uncertainty, and `S_max`:**
   - **Adopted `D`:** `D = 118 min` (`RBFMT-25-0918` §5.2–§5.3, single-point `181 °C` rise at TC-6 over a 3.8 mm tie course; nine-point average reached at `163 min`).
   - **Bianca Rennert's `129 min` figure (`burn_data_original_vs_revised.csv`):** Rejected / inadmissible as `D` under `CFDME_Validation_Procedure_rev2.pdf` §6 because it lacks (1) a formal reissued, signed Red Butte report (e.g., `RBFMT-25-0918-R1`), (2) a traceable calibration certificate authorizing the revision, and (3) an explicit superseding statement.
   - **Validation rollup (`Validation Procedure rev 2` §§3–5):**
     - `S = 131 min` (`E119_companion_sim_results.csv`, `OAS-WUI-01_revC`); `D = 118 min` (`RBFMT-25-0918` §5.2–§5.3); `E = S − D = +13 min` (`+12.94 min` exact); `u_val = ±9 min` (`±8.77 min` exact RSS of `u_num = ±4 min`, `u_inp = ±6 min`, `u_exp = ±5 min`).
     - **Acceptance criterion (`10% of D`):** `11.8 min` (limit as it falls). `|E| = 13 min > 11.8 min` (fails by `1.2 min`; `11.0%` vs. `10.0%` limit).
     - **Uncertainty comparison:** `|E| = 13 min > u_val = ±9 min` (`±8.77 min` exact), confirming a resolved, non-conservative model error (over-predicts endurance by `13 min`), not measurement scatter.
     - **Largest passing prediction (`S_max`):** `129.8 min` exact (`118 min + 11.8 min`), or `129 min` as a whole-minute prediction (`130 min` yields `|E| = 12 min > 11.8 min`).

4. **Diagnostic Comparisons, Rework Status, and Phase 1 Impact:**
   - **Criteria separation (`t_avg − t_sp`):** `163 min − 118 min = 45 min` in the test vs. `176 min − 131 min = 45 min` (`45.16 min` exact) in the simulation (`0 min` difference).
   - **Governing-point elevation above 9-point mean at governance:** `181 °C − 96 °C = 85 °C` (`85 K`) at `118 min` in the test vs. `181.0 °C − 89.8 °C = 91.2 °C` (`91.2 K`) at the `130.94 min` simulation crossing (`202.1 °C − 110.9 °C = 91.2 °C` at `131 min`).
   - **Rework diagnosis & status:** Because the `+13 min` lag is uniform across both tie-governed and plain-concrete channels, rework belongs in bulk through-wall concrete thermophysical properties (`k(T)`, `ρ(T)`, `c_p(T)` per `CFDME_Modeling_Standards_Fire_rev4.pdf` §3.5 rather than constant defaults `k = 1.4 W/(m·K)`, `ρ = 2200 kg/m³`, `c_p = 900 J/(kg·K)`) and furnace/cavity/unexposed thermal BCs — not tie-mesh refinement. Zero E119 rework has been started on the server (`CO-001` is marketing animation, `CO-002` is wildfire mesh refinement at `240°/8 m/s` and `270°/8 m/s`, `log.solve_20251009_attempt3.txt` is Mulshi's steady `kEpsilon` SIMPLE wildfire solve, and `three_grid_study_outputs.txt` is fluid-only).
   - **Phase 1 implications:** Shared wall-thermal model must be fixed before Sprint 2 wildfire LES production runs (`10/20/2025`) and the `10/27/2025` Red Butte confirmatory window; Phase 1 Report rev B cannot carry an unqualified validation claim; concurrent non-conformances (Mulshi's steady `kEpsilon`/cloned DWA `rhoSimpleFoam` setup, `revD` parapet drift, `interim_summary_draft.docx` `12.4 Pa` vs. `+594 Pa` unit defect, and Report §6 Verification placement) must be closed before `11/07/2025` sign-off.

5. **Wildfire Scope, Rating Authority, Stamp, Checklist, and Client Paragraph:**
   - **Wildfire claim scope:** E119 validation tests fidelity against the E119 curve only and establishes nothing about WUI wildfire survival or wood-frame superiority; closing that gap requires wildfire-relevant physical test data on `OAS-WUI-01` (plus wood-frame benchmark data), reported as `S`, `D`, `E = S − D`, and `u_val` in that order with units, comparing `|E|` to `10% of D` and `u_val` and preserving sign.
   - **Rating impact & authority:** If ever substantiated, `129 min` would clear `120 min` by `9 min` and qualify for consideration of a 2-hour (`120 min`) upgrade from 1-hour (`60 min`); only Red Butte (reissued report, calibration certificate, superseding statement) followed by Ironwood (Marla Kettering, PE, AZ PE `#45106`) may act on it.
   - **Stamp language:** `"CFD thermal analysis only. Fire-resistance rating certified separately by others."`
   - **Checklist (`CFDME-2025-041_peer_review_checklist.docx`):** Item 6 closes with this memo (upon insertion into Report §7); Items 1 and 8 were previously closed; Items 2, 3, 4, 5, 7, 9, and 10 remain open.
   - **Bianca paragraph:** Included ready-to-send in Section 10 of the memo.

---

### Verification Performed

- Independently recomputed all crossing times, linear interpolations, separations, elevations above 9-point mean, `E`, RSS `u_val`, `10% of D`, and `S_max` in Python directly from `E119_companion_sim_results.csv`, `RedButte_E119_test_report_20250924.pdf`, and `CFDME_Validation_Procedure_rev2.pdf`.
- Inspected `OAS-WUI-01_revC.FCStd`, `OAS-WUI-01_revD.FCStd`, `Ironwood_certification_memo_20250929.pdf`, `CFDME-2025-041_SOW_signed_20251008.pdf`, `CFDME-2025-041_Phase1_report_revB.docx`, `CFDME-2025-041_scoping_memo_20251008.docx`, `CFDME-2025-041_interim_summary_draft.docx`, `CFDME-2025-041_windload_basis_memo.pdf`, `CFDME-2025-041_change_order_log.xlsx`, `CFDME-2025-041_peer_review_checklist.docx`, and `Case/` logs/setups.
- Audited all numeric tokens in `/app/files/output/CFDME-2025-041_E119_validation_memo_revA.docx` for unit compliance per `CFDME_Units_SOP_rev2.pdf`, validated XML/ZIP integrity (`testzip() == None`), converted to PDF via LibreOffice, and verified 7 well-balanced pages (`15.74%–28.20%` ink coverage per page) and unaltered mtimes on all pre-existing files.