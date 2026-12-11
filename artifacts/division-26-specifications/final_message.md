I have reviewed the project documents and identified the following key information for the Division 26 specification development and the electrical design basis:

1.  **Scope of Work**: I am responsible for delivering five specific Division 26 sections:
    *   `26 05 73 POWER SYSTEM STUDIES`
    *   `26 20 00 INTERIOR DISTRIBUTION SYSTEM`
    *   `26 24 13 SWITCHBOARDS`
    *   `26 32 15 ENGINE-GENERATOR SET, STATIONARY (STANDBY)`
    *   `26 36 23 AUTOMATIC TRANSFER SWITCHES`
    *   `26 51 00 INTERIOR LIGHTING`

2.  **Critical Design Updates**:
    *   **Service Transformer**: Per `DD-03`, the service transformer has been upsized to **1000 kVA, 480Y/277V** (from the previous 35% design value).
    *   **Short-Circuit Data**: The previous `SCB-01` results are superseded by `DD-03`. I must recalculate the short-circuit current at all buses (MSB, HM1, H1A, H2A, ATS-E, HE1, ATS-L, LP1A, LP2A, LC1, LE1) using the new 1000 kVA transformer data (Z=5.75%, X/R=6.5) and the utility primary fault MVA of 250 MVA (X/R=12).
    *   **Motor Contribution**: I must include motor contribution (4x FLA) for all 480V motors (AHU-1, AHU-2, CHWP-1, CHWP-2, EF-1 through EF-4) in the short-circuit calculations.

3.  **Design Basis Requirements**:
    *   **Feeders**: I need to extract routed lengths and raceway sizes from the IFC model (`50_bim/BLDG4410-E_RevC.ifc`) and calculate voltage drop and fill per `FDB-01`.
    *   **Photometrics**: I must parse the IFC model for space dimensions and luminaire quantities, then use the `.ies` files in `40_product_data/photometrics` to calculate average/minimum maintained illuminance and LPD per `PCB-01`.
    *   **Generator Step-Load**: I must use the load sequence from `M-601` (Sheet: Generator transfer loads) to calculate voltage dips and recovery times per `GSB-01`.

4.  **Next Steps**:
    *   I will begin by parsing the IFC model and photometric files to gather the necessary data for the `design_basis.xlsx`.
    *   I will perform the short-circuit calculations to determine the required ratings for the specifications.