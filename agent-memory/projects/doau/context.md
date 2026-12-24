# Project Context — DOAU Monthly Reporting Suite

> Resolve paths via `agent-memory/project-map.json` / `resolve-project.ps1 -ProjectName doau`. Không ghi số liệu tài chính/PII vào memory.

## Project Overview
- **Name**: DOAU (Dan On Foods / Dan-D-Pak) — Monthly Financial & Exco Report Suite
- **Type**: Python reporting pipeline (Excel → audit workbook → JSON → CFA HTML/PDF + 13-slide Exco HTML/PPTX)
- **Status**: Active (2026-12-24: 13-slide standard + style sync + embedded Aptos fonts + monthly visual review gate)
- **Workspace**: xem `project-map.json` (máy hiện tại)

## Tech Stack
- **Language**: Python 3.13, pytest, ruff
- **Rendering**: Playwright Chromium (PNG/PDF), Plotly + Kaleido (chart PNG `scale=3`), python-pptx (native shapes/tables), lxml (OOXML font embed), PyMuPDF/fitz (verify render), LibreOffice headless (PPTX→PDF→PNG verify)
- **Excel**: openpyxl/COM recalculation cho `DOAU_Viz_<YYYY-MM>.xlsx`
- **Dependency rule**: không thêm package mới nếu chưa qua Ponytail 5-step + user approval

## Key File Paths
- CLI: `run.py` (`--period YYYY-MM --format {cfa,exco,all}`, `--skip-recalc`, `--allow-missing-cf`, `--debug`)
- Paths: `src/report/paths.py` (`01_raw_drop/<P>`, `02_inputs/<Y>`, `03_audit_check/<P>`, `04_reports/<P>`, `logs/`)
- Input stage: `src/report/prepare_monthly_input.py`, `input_resolver.py`
- Data: `src/report/build_viz_workbook.py`, `extract_from_viz.py` → `extracted_data.json`
- Exco: `src/report/generate_exco_report.py` (`generate_exco_report`, `export_exco_pptx`, `_embed_pptx_fonts`, `SLIDE_STYLE_VARS`), `exco_charts.py`, `exco_insights.py`, `exco_format.py`
- Charts/render: `src/report/plotly_charts.py`, `chart_assets.py`, `render_playwright.py`
- Visual gate: `src/report/exco_visual_review.py` (`review_exco_visuals`, `check_pptx_structure`, `record_pptx_check`)
- Fonts: `src/report/assets/fonts/Aptos.fntdata`, `Aptos Bold.fntdata`
- Tests: `src/report/tests/` (17 tests)
- Plans: `EXCO_REPORT_MASTER_PLAN.md`, `FULL_AUTOMATION_AND_AI_SUMMARY_PLAN.md` (Rev 2), `REPORTING_SKILLS_PLAN.md`

## Conventions & Rules
1. **13-slide Exco deck chuẩn** (bỏ Decisions/Appendix); footer `X / 13`; TOC 5 nhóm + Report Basis.
2. Exco deliverable = HTML + PNG + native `.pptx` (embed Aptos/Aptos Bold); **không xuất PDF cho Exco**; CFA tách riêng.
3. Số liệu must trace từ `extracted_data.json` (nguồn từ `DOAU_Viz`); không hardcode kỳ/số; tiền dùng Decimal/đơn vị rõ ràng.
4. Style theo per-slide CSS vars (`SLIDE_STYLE_VARS`), line-height 1.2, bảng full chiều rộng card; slide 9 FA takeaway dưới chart.
5. Visual gate FAIL phải chặn pipeline; thresholds nằm đầu `exco_visual_review.py`.
6. Khi đổi số slide: cập nhật `TOTAL_SLIDES`, TOC, `SLIDE_STYLE_VARS`, tests, `run.py`, `exco_visual_review` defaults, README/plan; xóa PNG stale.
7. AI summary: **chạy tay**, nguồn gồm `DOAU_Viz` workbook (sheet `Cash_Flow`), xuất `exco_ai_summary.md` riêng trước; chưa nhúng slide/PPTX.

## Do NOT
- [ ] Không sửa trực tiếp `01_raw_drop`, `02_inputs`, `03_audit_check`, `04_reports`, `99_archive` bằng tay/edit tool. Chỉ ghi qua pipeline/script đã duyệt (`run.py`, report/export scripts) kèm gate sẵn có (reconcile, visual quality gate); ưu tiên copy/staging và `--dry-run`.
- [ ] Không sửa file reference người dùng (`DOAU_Exco_Report_*_mêchck.pptx.pptx`).
- [ ] Không thêm dependency/scheduler/API external khi chưa được duyệt.
- [ ] Không ghi/dán số liệu tài chính thô, PII, token vào chat, log, memory, commit hay tài liệu hub.
- [ ] Không tự bịa claim khi input thiếu field (vd aging); chênh lệch phải ghi chú rõ.
- [ ] Mọi thay đổi code: branch riêng (`feature/...`/`fix/...`), commit nhỏ, verify bằng `pytest` + `run.py`/gate, audit lần 2 context mới; high-risk (tiền) cần human sign-off + model khác nếu có.
- [ ] Không dùng `git add .`/`git add -A` mù quáng; không push thẳng `main` khi chưa được duyệt.

## Current Focus
- 2026-12-24: chuẩn 13 slide đã chốt; `reporting-hub/` đã ghi lại kỹ năng vào hub. Kế tiếp (khi user duyệt): P1 `--prepare` + P2A AI summary mẫu 2026-11 từ `DOAU_Viz_2026-11.xlsx` ra file riêng.

## Known Issues
- PowerPoint COM automation lỗi `0x80080005` → verify bằng LibreOffice headless + PyMuPDF.
- Data-quality: BS cash có thể khác CF closing cash (ghi footnote "classification to be confirmed"); input có thể thiếu aging field → không claim tuổi tồn.
