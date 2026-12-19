# Project Context: VJC Corporate Finance Valuation

## Overview
- **Entity**: Vietjet Aviation JSC (HOSE: VJC)
- **Course / Workspace**: Not recorded; resolve with `agent-memory/resolve-project.ps1 -ProjectName vjc-corporate-fin`
- **Output Goal**: 36 Production Financial & Valuation Charts (300 DPI Ultra-HD via Plotly & openpyxl).

## Standards Applied
1. **100% Dynamic Data Extraction**: Extracted from VJC_FCFF_Build_v2.xlsm, Relative_Valuation...xlsx, VJC_ANAV...xlsx. Zero hardcoded numbers.
2. **Design Standards (Chart_Setup_Plan.md)**:
   - Primary: Vietjet Crimson (#C8102E)
   - Neutral/Peers: Slate Grey (#A6A6A6) & Deep Navy (#0F2C59)
   - Target/Median: Gold (#DDA853)
   - Gridlines: Horizontal only (#E0E0E0), strictly no vertical gridlines.
3. **Engine**: Plotly Ultra-HD (Kaleido scale=3.0) with prominent data labels.

## Modules Architecture
- chart_theme.py: Global styling & save functions.
- gen_financials.py: Performance, Margins, CASK, Fleet (Charts 01-06, 28, +01, +04).
- gen_relative.py: Peer multiples P/E, P/B, EV/EBITDA, EV/Sales, Matrix (Charts 11-17).
- gen_valuation_dcf.py: FCFF, EV Breakdown, WACC, Sensitivity, Football Field (Charts 07-10, 29, 30, +03).
- gen_anav_macro.py: ANAV Waterfall, OLV, FLV, RIM, Debt Gearing, WTI Oil & Fed Funds (Charts 18-27, 31, 32, +02).
- uild_all_charts.py: Automated batch runner.
