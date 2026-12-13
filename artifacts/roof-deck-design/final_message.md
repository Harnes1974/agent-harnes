### Deliverable Verified and Repaired

- **Final archive:** `/filesystem/final_batch4__structural_task7_roof_deck_design__blind/output/submission.zip` (`34,437` bytes, verified non-corrupt, exact four files at archive root):
  1. `deck_design.xlsx` — exact template sheets (`Zones`, `DesignBasis`, `Drifts`, `CalcSummary`, `Diaphragm`, `BOM`), exact required headers and keys, zero empty cells.
  2. `roof_deck_plan.dxf` — feet (`$INSUNITS = 2`), grid coordinates from origin 1-A; 14 closed `LWPOLYLINE` rectangles on `S-DECK-ZONE` matching Excel `Zones` 1-to-1, 14 interior `TEXT` labels on `S-DECK-TEXT` (`halign=0, valign=0`), 56 framing entities on `S-FRAMING`, and 3 closed `LWPOLYLINE` openings on `S-OPENING` (`RO-1`, `RO-2`, `RO-3`).
  3. `constraint_register.xlsx` — sheet `Register` (`document`, `clause`, `value`, `applies_to`), `134` audited rows (`<= 150`), citing only current governing documents with `<= 8` numbers per row across all four columns combined (`<= 6` across `value` + `applies_to`).
  4. `design_basis.md` (`12,084` bytes) — document precedence, snow/wind/seismic bases, FE diaphragm analysis and classification, zoning drivers, and installed cost breakdown.

---

### Independent Engineering Verification & Key Results

- **Governing Geometry & Coverage (`DC2-A-STR Rev C` IFC, mm / 304.8 -> ft):**
  - 40 × 30 checking grid (`6 ft × 6 ft` cells); framed openings `RO-1` (`[96,108]×[48,60]`), `RO-2` (`[132,144]×[120,132]`), and `RO-3` (`[180,210]×[60,80]`, removing cells through `y = 84 ft`) exclude `28` cells (`1,008 sf`), leaving `1,172` active cells (`42,192 sf`) covered with zero overlaps and zero gaps.
  - All runs across joists maintain `>= 5` continuous spans (`>= 3` spans required).
- **Design Basis & Scheduled Drifts (`EOR-DC-RD-01 Rev 2`, `SNOW-2026-014 Rev 0`, `USGS ASCE 7-22 RC-III Site Class D`, `LAT-2026-003 Rev 1`):**
  - Snow: `pg = 63 psf` (RC-II basis), `Ce = 0.90`, `Ct = 1.00`, `Is = 1.10` -> `pf = 43.66 psf`, `gamma = 22.19 pcf`, `hb = 1.968 ft`. Roof live load `Lr = 20 psf` unreduced (`At = 18 sf <= 200 sf`).
  - Drifts: `MEP-PH-1 W` `104.28 psf` (`x = 60.00 -> 41.20 ft`), `SCR-N S` `89.46 psf` (`y = 163.67 -> 147.54 ft`), `PARAPET N` `34.01 psf` (`y = 179.33 -> 167.07 ft`), `RTU-1 E` `98.17 psf` (`x = 36.00 -> 53.70 ft`).
  - Wind & Seismic: `qh = 29.93 psf`, `a = 12.8 ft`, `WIND_X = 118.0 kip`, `WIND_Y = 152.0 kip`, `SDS = 0.44`, `Ie = 1.25`, `R = 3.25`, `W_SEISMIC = 26.73 psf`, `FPX = 195.43 kip` (gross plan area; also verified at net area `190.87 kip`), `DIAPHRAGM_CLASS = semi-rigid`.
- **Deck Design & Compliance (`3` zones, `14` rectangles, `2` gages [18 & 22; 16 ga excluded due to 14-week lead time > 9-week limit], `3` attachment patterns):**
  - `Z1` (`18 ga, 36/9, SCREW-10, 5/span`, `8,640 sf`, `G' = 45.6 kip/in`, `phi*Sn = 1,225.7 plf`): West `[0,18]×[0,180]` & East `[210,240]×[0,180]`; max gravity `160.94 / 177.0 psf` (`S04`), shear `1,005.5 / 1,225.7 plf`, uplift `94.86 / 119.75 psf`.
  - `Z2` (`22 ga, 36/9, BP, 4/span`, `15,768 sf`, `G' = 17.6 kip/in`, `phi*Sn = 521.5 plf`): 4 drift-free blocks; max gravity `103.51 / 106.0 psf` (`S04` at `RTU-11 W`, snow deflection `0.283 in <= 0.300 in`), shear `478.6 / 521.5 plf`, uplift `68.73 / 74.50 psf`.
  - `Z3` (`18 ga, 36/7, SCREW-10, 3/span`, `17,784 sf`, `G' = 26.8 kip/in`, `phi*Sn = 742.7 plf`): 8 heavy-drift and opening-surround rectangles; max gravity `160.94 / 177.0 psf` (`S02`), shear `632.3 / 742.7 plf`, uplift `67.92 / 93.14 psf`.
  - Web crippling (`R_end <= 386 lb/ft`, `R_int <= 1,062 lb/ft` vs `1,180 / 2,310 lb/ft`), fastener pull-out (`Pnot = 2,238 lb >> Pnov`), erection deflection (`<= 0.468 in <= 0.75 in`), and Clause 10.4 perimeter/opening minimums (`>= 36/7`, `>= 3/span`) all satisfied.
- **Independent 2D FE Diaphragm Check:**
  - Independently rebuilt the 41 × 7 node pure-shear panel + axial framing + braced-frame spring model and verified all 5 lateral scenarios across 18 sensitivity variants (series-zero vs scaled-active vs active-harmonic openings; linear inertia vs parallel-wall vs 4-wall torsion couple; gross vs net `Fpx`): all variants pass with regularisation reaction `< 0.04%` (`<< 2%`), `S08` deflection `1.367 in <= 1.60 in`, chord `30.76 kip <= 38.0 kip`, `S10` amplified collector `56.39 kip <= 58.0 kip` (`56.67 kip` worst case across variants), and `delta_MDD / Delta_ADVE <= 1.15 <= 2.0` (`semi-rigid`).
- **BOM & Installed Cost (`Cost Plan CP-RD-2026`):**
  - `26,424 sf` 18 ga + `15,768 sf` 22 ga (`$164,886.48`), `19,120` support fasteners + `8,868` sidelap connectors (`5,364` `SCREW-10` + `3,504` `BP`, `$33,101.88`), indirects (`$20,140.00`) = **`$218,128.36`**. Independent check of maximal 22 ga / 20 ga rectangle decompositions confirmed this 3-zone, 14-rectangle solution is at the constrained optimum (20+18 ga alternatives cost `> $221,300`, and downgrading West `[0,18]` to 22 ga fails shear at `558.7 > 521.5 plf`).

---

### Material Repairs Made

During verbatim clause-by-clause audit of `constraint_register.xlsx` against every governing project PDF, spreadsheet, DXF, and library standard, several register defects were identified and repaired in `work/build_submission.py`, then rebuilt cleanly into `output/submission.zip`:
1. **Corrected clause misattributions:**
   - `LAT-2026-003 Rev 1`: fixed braced-frame 2-column reaction citation from `Clause 2.2` to `Clause 2.3` (and added `Clause 2.2` for the 30 ft bay spring model).
   - `EOR-DC-RD-01 Rev 2`: split `Clause 2.1` (`Risk Category III`) and `Clause 2.2` (`Is = 1.10; Ie = 1.25`); moved `GCpi = +/- 0.18` from `Clause 6.1` to `Clause 6.2` where it is actually stated.
2. **Removed derived (non-verbatim) numbers from cited clauses:**
   - `EOR-DC-RD-01 Rev 2 Table 3-1`: removed derived `10.5 psf` sum (cited verbatim `4.5 psf` roofing and `6.0 psf` suspended MEP).
   - `EOR-DC-RD-01 Rev 2 Clause 5.3`: replaced derived `1.968 ft` with verbatim `hb = pf / gamma; hc = h - hb`.
3. **Eliminated `> 8` number counts across all four columns combined:**
   - Rewrote `EOR-DC-RD-01 Rev 2 Clause 5.4.1` drift equation and split `NORDECK` `Table 2-1` (`Ix`) and `Tables 5-1 / 5-3` (`Sn`, `G'`) rows so every single row has `<= 8` numbers even when scanning all four columns (`document`, `clause`, `value`, `applies_to`).
4. **Added missing governing supporting clauses** (still well below the 150-row limit, now `134` rows): `LAT-2026-003` Clauses `2.2`, `2.4`, `3.1`, `6.1`, `6.2`, `7.1`, `7.5`; `NORDECK` Clauses `6.1`–`6.3` (HX-12, pull-over, pull-out/tributary area); `Joist Schedule` Notes `N1`, `N3`, `N6`; and `S-501 Rev 2` Details `1` and `2`.

---

### Important Assumptions & Final Verification

- `MEP-PH-1` is treated per `DC2-A-STR Rev C` (`SolidObstruction = True`, single extruded solid `120 × 60 × 12 ft`) and `EOR-DC-RD-01 Rev 2` Clauses 5.4.4/5.5 as a solid rectangular drift obstruction with drifts on its four exterior faces and continuous roof deck underneath carrying balanced snow.
- Screen walls `SCR-N` and `SCR-E` were checked under both 4-face and 2-broad-face drift models; every zone passes and retains the same governing scenario (`Z1: S04`, `Z2: S04`, `Z3: S02`) under both.
- Final verification unpacked `/filesystem/final_batch4__structural_task7_roof_deck_design__blind/output/submission.zip` into a clean temporary directory and confirmed zip integrity, exact template sheet/header/key conformity, DXF geometry and interior text placement, `constraint_register.xlsx` compliance (`134` rows, max `6` numbers in `value+applies_to`, max `8` across all 4 columns), and full consistency with `design_basis.md`.