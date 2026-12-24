# Report Deliverable Checklist (HTML → Charts → Gate → Native PPTX)

> Run before handing off a monthly executive report / Exco deck.
> Score: ✅ Pass | ⚠️ Warning | ❌ Fail (must fix). Every ✅ needs evidence (file/command/metric).

## 1. Input & Traceability
- [ ] Period `YYYY-MM` consistent across raw drop, `DOAU_Viz_<P>.xlsx`, `extracted_data.json`, reports.
- [ ] FS + CF present (or `--allow-missing-cf` explicitly noted in handoff with reason).
- [ ] `extract_from_viz` reconciliation passed; no source workbook/data modified.
- [ ] All slide numbers/headlines/bullets derive from `extracted_data.json` (no hardcoded period figures).
- [ ] Data-quality gaps/differences are footnoted ("to be confirmed") instead of silently fixed or invented.

## 2. HTML & Charts
- [ ] Deck has the canonical slide count (currently **13**) and footer `X / 13`; TOC matches actual sections (5 groups + Report Basis).
- [ ] No `&amp;amp;`, `None`, or literal template artifacts in HTML.
- [ ] Chart count == `data-chart-spec` count == Plotly PNG count == standalone SVG count needed.
- [ ] `chart_assets/*.svg` open as standalone vector SVGs; `plotly_charts/*.png` rendered at `scale=3`.
- [ ] Chart labels not clipped; axes/grid/format consistent with table/title numbers.

## 3. Render & Visual Gate
- [ ] `render_multi_page_report(exco_mode=True, export_pdf=False)` passed overflow/overlap checks.
- [ ] `rendered_pages/exco_slide_01..13.png` fresh; no stale `exco_slide_14/15.png` from older decks.
- [ ] `exco_visual_review.json`: `gate == "PASS"`, `len(slides) == 13`, 0 FAIL (record WARN count).
- [ ] `content_fill_pct >= 75`, `visual_share_pct >= 55` (data slides), `bottom_gap_pct <= 8`, `takeaway_share_pct <= 22` as applicable.
- [ ] `text_clip_count == 0`, `overlap_count == 0`, `overflow_count == 0`.
- [ ] Chart height ≥ 300 px on chart slides; min table font ≥ 11.5 px; min bullet font ≥ 13 px.

## 4. Native PPTX & Embedded Fonts
- [ ] `export_exco_pptx` produced deck 20 × 11.25 in with 13 slides.
- [ ] Text/bullets/cards/KPI/tables are native editable objects; only logo, cover background (text hidden), chart PNGs are pictures.
- [ ] Tables are native `add_table`, full card width, header styled, cell margins 0.04 in, column widths measured from one row only.
- [ ] Run-level fonts `Aptos` / `Aptos Bold`; sizes follow computed CSS × scale; line spacing exact 1.2× font.
- [ ] `check_pptx_structure(pptx, expected_slides=13)`: `ok == True`, slide_count 13, cover picture 1, 3 KPI chips, no shape outside canvas.
- [ ] `embedded_fonts` lists 2 `.fntdata` parts; XML has `embedTrueTypeFonts="true"`, `embeddedFontLst`, rels + Content_Types entry.

## 5. PPTX Visual Verification (when needed)
- [ ] LibreOffice headless → PDF with isolated profile; PDF page count == 13.
- [ ] PDF font list contains `Aptos` (embedded font actually used).
- [ ] Rendered PNGs reviewed: no clipped text, table/ chart proportions match HTML reference.
- [ ] Temp render files cleaned up; PPTX unchanged by verification.

## 6. Pipeline Hygiene
- [ ] `python -m pytest src\report\tests -q` passes; no new lint/type issues.
- [ ] Source data untouched; artifacts only in expected `04_reports/<P>/`, `03_audit_check/<P>/`, `logs/`.
- [ ] Handoff lists changed/created files, commands run, metric evidence, and remaining flags.

## 7. AI Summary Boundary (if/when used)
- [ ] Manual run only (no scheduler/watcher/automatic external API call).
- [ ] Sources include `DOAU_Viz_<P>.xlsx` (with `Cash_Flow`) + `extracted_data.json` + visual review + slide images.
- [ ] Output is a separate `exco_ai_summary.md` (+ audit `.json` with source/model/hash) — not injected into PPTX yet.
- [ ] Every figure cross-checked; sources (sheet/cell or JSON key) recorded.

## Final Score
- Total items: __ · ✅ Pass: __ · ⚠️ Warning: __ · ❌ Fail: __
- **Status**: ✅ READY / ❌ NEEDS WORK
