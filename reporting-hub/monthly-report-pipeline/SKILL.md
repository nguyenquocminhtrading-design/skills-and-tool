---
name: monthly-report-pipeline
description: Run the monthly executive reporting pipeline end-to-end with fail-fast input conditions, traceable numbers, a 13-slide Exco deck, visual gate, native PPTX export, and manual-only AI summary boundaries.
---

# Monthly Report Pipeline (Quy trình báo cáo tháng)

> **Date:** 2026-12-24 · **Status:** active · **Scope:** monthly Exco deck (13 slide) + CFA report · **Source:** DOAU `run.py`, `src/report/` (`paths.py`, `prepare_monthly_input.py`, `extract_from_viz.py`, `generate_exco_report.py`, `exco_visual_review.py`)

## 1. Khi nào dùng

- Bắt đầu kỳ báo cáo tháng mới (`YYYY-MM`) cho Exco/Management deck.
- Cần checklist điều kiện đầu vào + thứ tự chạy + artifact + cổng kiểm tra.
- Cần biết ranh giới với AI summary (hiện tại: chạy tay, file riêng, chưa nhúng slide).

## 2. Điều kiện bắt buộc (fail-fast)

1. **Kỳ báo cáo** đúng định dạng `YYYY-MM`; mọi input/output đặt theo kỳ.
2. **Raw inputs** trong `01_raw_drop/<YYYY-MM>/`: bắt buộc có FS (và CF cho Exco).
   - CF thiếu → **fail** (chỉ override khi thật sự cần bằng `--allow-missing-cf`, và phải ghi chú rõ slide đang Pending).
3. **Stage & validate**:
   ```powershell
   python -m src.report.prepare_monthly_input --period YYYY-MM --dry-run
   python -m src.report.prepare_monthly_input --period YYYY-MM
   ```
   Kiểm tra tên file, sheet bắt buộc, kỳ; input lỗi dừng ngay, không ghi đè output cũ.
4. **Truy vết số liệu**:
   - `build_viz_workbook` tạo `03_audit_check/<YYYY-MM>/DOAU_Viz_<YYYY-MM>.xlsx` (Excel COM recalc; `--skip-recalc` chỉ để iterate nhanh, không dùng cho bản chính thức).
   - `extract_from_viz` tạo `extracted_data.json`, chạy đối chiếu/reconcile và fail-fast nếu lệch.
   - **Không sửa dữ liệu nguồn**; không nhồi số cố định vào code slide; tiền dùng `Decimal`/đơn vị rõ ràng (không float nhị phân cho tiền).
5. **Nội dung deck chuẩn 13 slide**:
   1 Cover · 2 TOC · 3 Executive Summary · 4 Quarterly Run-Rate · 5 Monthly Sales ·
   6 Sales by SKU · 7 Sales by Customer · 8 Monthly & YTD P&L · 9 COGS & OPEX ·
   10 Inventory · 11 AR Aging · 12 AP Aging · 13 Balance Sheet & Cash Flow.
   Footer `X / 13`; TOC 5 nhóm + Report Basis. **Không** có Decisions/Appendix.
6. **Style khóa theo reference**: per-slide CSS vars (`SLIDE_STYLE_VARS`), font `Aptos`/`Aptos Bold`, line-height 1.2, bảng full chiều rộng card (header nowrap), slide 9 takeaway nằm dưới chart ở cột phải.
7. **Exco chỉ xuất PPTX** (`export_pdf=False`); CFA tách riêng (HTML VI/EN + PDF A4).
8. **Nguyên tắc data-quality**: không bịa claim khi input thiếu field (ví dụ không có aging field thì không nói "slow movers 120+ ngày"); chênh lệch chưa xử lý được ghi chú rõ trên slide ("classification to be confirmed"); % trong title tính động từ dữ liệu, không hardcode.

## 3. Các bước chạy tháng

```powershell
# 1) Drop raw files vào 01_raw_drop/<YYYY-MM>/
# 2) Validate & stage
python -m src.report.prepare_monthly_input --period YYYY-MM --dry-run
python -m src.report.prepare_monthly_input --period YYYY-MM

# 3) Full pipeline (Exco only hoặc all)
python run.py --period YYYY-MM --format exco
# hoặc: python run.py --period YYYY-MM --format all
```

**Thứ tự Exco trong `run.py`:**
1. `generate_exco_report(extracted_data.json, exco_html)` → HTML 13 slide.
2. `export_inline_chart_svgs(html, chart_assets)` → `chart_assets/*.svg`.
3. (Nếu deck giảm slide) xóa PNG stale như `rendered_pages/exco_slide_14.png`, `15.png`.
4. `render_multi_page_report(html, reports, exco_mode=True, export_pdf=False)`
   → `rendered_pages/exco_slide_01..13.png` + check overflow/overlap.
5. `review_exco_visuals(html, review_md, review_json, expected_slides=13)` → gate PASS.
6. `export_exco_pptx(rendered_pages, exco_pptx, html, slide_width_inches=20, slide_height_inches=11.25, use_css_typography=True)`
   → native PPTX + `plotly_charts/*.png` + embed fonts.
7. `check_pptx_structure(pptx, expected_slides=13)` → `record_pptx_check(...)`; nếu `ok=False` → raise.

## 4. Artifact kỳ vọng

```text
01_raw_drop/<YYYY-MM>/      input thô (không sửa)
02_inputs/<YYYY>/           YYYY-MM_FS.xlsm, YYYY-MM_CF.xlsm (đã chuẩn hóa)
03_audit_check/<YYYY-MM>/   DOAU_Viz_<YYYY-MM>.xlsx, extracted_data.json, preflight_check
04_reports/<YYYY-MM>/
  DOAU_Exco_Report_<YYYY-MM>.html           13 slide
  DOAU_Exco_Report_<YYYY-MM>.pptx           PPTX native + embedded fonts
  exco_visual_review.md / .json             gate + PPTX check
  rendered_pages/exco_slide_01..13.png      ảnh HTML từng slide
  chart_assets/*.svg                        chart vector editable
  plotly_charts/slide_NN_<kind>_<n>.png     chart PNG cho PPTX
logs/                                       log pipeline
```

## 5. AI summary (ranh giới hiện tại)

- **Chạy tay** khi user yêu cầu; không scheduler, không watcher, không tự gửi dữ liệu ra API ngoài.
- **Nguồn** phải gồm `03_audit_check/<YYYY-MM>/DOAU_Viz_<YYYY-MM>.xlsx` (đủ sheet `Cash_Flow` cho CF statement) + `extracted_data.json` + `exco_visual_review.json` + ảnh slide.
- **Output file riêng trước**: `04_reports/<YYYY-MM>/exco_ai_summary.md` (+ `.json` lưu nguồn/model/hash). Chưa thêm slide vào PPTX, chưa thay số trên slide.
- Phải đối chiếu số JSON ↔ workbook và ghi nguồn (sheet/ô/key).

## 6. Checklist sau chạy

- [ ] `python -m pytest src\report\tests -q` xanh.
- [ ] `exco_visual_review.json`: `gate=PASS`, `len(slides)=13`, `pptx_ok=True`, `embedded_fonts` = 2 file.
- [ ] `rendered_pages/` đúng 13 file `exco_slide_01..13.png`; không còn PNG slide 14/15 cũ.
- [ ] `plotly_charts` + `chart_assets` khớp số chart specs.
- [ ] Không sửa dữ liệu nguồn; artifact nằm đúng kỳ.
- [ ] Nếu dùng `--allow-missing-cf` hoặc `--skip-recalc`: ghi chú rõ trong handoff.

## 7. Nguồn tham chiếu

- DOAU: `run.py`, `src/report/paths.py`, `prepare_monthly_input.py`, `input_resolver.py`, `build_viz_workbook.py`, `extract_from_viz.py`, `generate_exco_report.py`, `exco_visual_review.py`.
- Plan tham chiếu: `EXCO_REPORT_MASTER_PLAN.md`, `FULL_AUTOMATION_AND_AI_SUMMARY_PLAN.md` (Rev 2).
- Học chi tiết: [`NOTES.md`](./NOTES.md).
