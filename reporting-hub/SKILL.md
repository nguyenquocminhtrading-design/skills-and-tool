---
name: reporting-hub
description: End-to-end playbook for monthly executive reporting decks — render HTML reports/slides to PNG/PDF, export Plotly chart assets, build native editable PPTX with embedded fonts, verify PPTX via LibreOffice, enforce visual quality gates, and run the monthly pipeline with fail-fast conditions.
---

# Reporting Hub — Monthly Executive Report & PPTX Pipeline

> **Date:** 2026-12-24 · **Status:** active · **Owner:** OpenCode agent · **Source:** DOAU monthly reporting pipeline (de-identified; no company figures or PII)

Bộ kỹ năng này ghi lại toàn bộ pipeline tạo báo cáo tháng dạng trình bày (Exco/Management deck):
từ HTML → chart → PNG → visual quality gate → PPTX native editable → kiểm tra bằng LibreOffice.
Mỗi module có **`SKILL.md`** (hướng dẫn thực thi cho agent) và **`NOTES.md`** (bài học tiếng Việt cho bạn).

---

## 1. Khi nào dùng

- Cần làm/cập nhật báo cáo tháng dạng slide (HTML/PNG/PPTX) từ dữ liệu Excel/JSON có kiểm soát.
- Cần xuất PPTX có **text/bảng/box editable** thay vì ảnh chụp slide.
- Cần nhúng font (ví dụ Aptos / Aptos Bold) để file PPTX render đúng trên máy không cài font.
- Cần render kiểm tra HTML hoặc PPTX (Playwright / LibreOffice headless) và chấm điểm chất lượng slide.
- Cần quy trình tháng có điều kiện fail-fast, truy vết số liệu và cổng PASS/FAIL rõ ràng.

**Không dùng cho:** landing page/web app (dùng `web-design-hub`), hay vẽ chart đơn lẻ không xuất báo cáo
(vẫn áp quy chuẩn màu/nhãn của `web-design-hub/chart-design-standard/SKILL.md`).

---

## 2. Bản đồ 6 module

| # | Module | Dùng để | Tài liệu |
| :-: | :--- | :--- | :--- |
| 1 | `html-render-pipeline` | Playwright Chromium render HTML → PNG từng slide/ trang, check overflow/overlap; xuất PDF vector khi cần | [SKILL](./html-render-pipeline/SKILL.md) · [NOTES](./html-render-pipeline/NOTES.md) |
| 2 | `plotly-chart-export` | `data-chart-spec` → inline SVG + Plotly PNG `scale=3` cho PPTX; xuất SVG rời editable | [SKILL](./plotly-chart-export/SKILL.md) · [NOTES](./plotly-chart-export/NOTES.md) |
| 3 | `pptx-native-export` | DOM → PPTX native editable (text box, card, bảng, KPI, chart image), run-level font, line-height 1.2, embed font OOXML | [SKILL](./pptx-native-export/SKILL.md) · [NOTES](./pptx-native-export/NOTES.md) |
| 4 | `pptx-render-verify` | LibreOffice headless → PDF → PNG, kiểm tra font embedded, so sánh với deck reference | [SKILL](./pptx-render-verify/SKILL.md) · [NOTES](./pptx-render-verify/NOTES.md) |
| 5 | `visual-quality-gate` | Chấm điểm từng slide theo ngưỡng mặc định; gate PASS/WARN/FAIL; lưu review `.md/.json` | [SKILL](./visual-quality-gate/SKILL.md) · [NOTES](./visual-quality-gate/NOTES.md) |
| 6 | `monthly-report-pipeline` | Quy trình tháng + điều kiện fail-fast + artifact + quy tắc AI summary (chạy tay, file riêng) | [SKILL](./monthly-report-pipeline/SKILL.md) · [NOTES](./monthly-report-pipeline/NOTES.md) |

Checklist nghiệm thu: [`evals/checklists/report-deliverable.md`](../evals/checklists/report-deliverable.md)

---

## 3. Luồng chuẩn (13-slide Exco)

```text
01_raw_drop/<YYYY-MM>/  (FS + CF)
  → prepare_monthly_input (validate, stage 02_inputs)
  → build_viz_workbook   → DOAU_Viz_<YYYY-MM>.xlsx  (Excel COM recalc)
  → extract_from_viz     → extracted_data.json      (reconcile, fail-fast)
  → generate_exco_report → DOAU_Exco_Report_<YYYY-MM>.html  (13 slides)
  → export_inline_chart_svgs → chart_assets/*.svg
  → render_multi_page_report(exco_mode=True, export_pdf=False)
        → rendered_pages/exco_slide_01..13.png + overflow/overlap check
  → review_exco_visuals(expected_slides=13) → exco_visual_review.md/.json
  → export_exco_pptx → DOAU_Exco_Report_<YYYY-MM>.pptx
        (native shapes/tables + plotly_charts/*.png + embedded Aptos fonts)
  → check_pptx_structure(expected_slides=13) → record_pptx_check
  → (verify riêng) LibreOffice headless → PDF → PNG để soát giao diện/font
```

**13 slide chuẩn:** 1 Cover · 2 Table of Contents · 3 Executive Summary · 4 Quarterly Run-Rate ·
5 Monthly Sales · 6 Sales by SKU · 7 Sales by Customer · 8 Monthly & YTD P&L · 9 COGS & OPEX ·
10 Inventory · 11 AR Aging · 12 AP Aging · 13 Balance Sheet & Cash Flow.
Footer `X / 13`; TOC gồm 5 nhóm + thẻ Report Basis. Không có slide Decisions/Appendix.

---

## 4. Nguyên tắc vàng

1. **Số liệu deterministic, không hardcode:** mọi headline/bullet/số trên slide tính từ JSON đầu vào;
   pipeline phải chạy đúng khi đổi kỳ báo cáo.
2. **Editable trước, ảnh sau:** text, card, KPI, bảng phải là shape/table native trong PPTX;
   chỉ logo, nền cover (đã ẩn text) và chart Plotly là ảnh.
3. **Một nguồn sự thật cho style:** per-slide font-size đặt trong CSS vars; exporter đọc computed style
   từ DOM (không đoán lại cỡ chữ). Line-height 1.2; font `Aptos` / `Aptos Bold` được embed.
4. **Render để kiểm chứng, không đoán:** luôn render HTML và (khi cần) PPTX qua LibreOffice,
   kiểm tra overflow/overlap/clip + font trước khi giao.
5. **Gate rõ ràng, mặc định khóa:** ngưỡng visual gate nằm ở đầu module + test; FAIL phải chặn pipeline.
6. **Fail-fast & giữ nguồn:** không sửa dữ liệu nguồn; thiếu CF thì fail (chỉ override có ý thức);
   chênh lệch chưa xử lý được thì ghi chú trên slide, không tự bịa.
7. **Không copy số liệu thật/PII vào tài liệu hub:** ví dụ dùng placeholder `$X.XM`, `NN%`.

---

## 5. Chọn nhanh theo yêu cầu

| Yêu cầu | Đọc |
| :--- | :--- |
| "Render HTML ra ảnh/PDF, check tràn chữ" | `html-render-pipeline/SKILL.md` |
| "Chart trên slide bị vỡ/nhỏ, cần PNG cho PPTX" | `plotly-chart-export/SKILL.md` |
| "Xuất PPTX nhưng phải sửa được chữ/bảng" | `pptx-native-export/SKILL.md` |
| "PPTX mở trên máy khác bị đổi font, cần kiểm tra" | `pptx-native-export/SKILL.md` + `pptx-render-verify/SKILL.md` |
| "Chấm điểm slide, đặt ngưỡng mặc định" | `visual-quality-gate/SKILL.md` |
| "Làm báo cáo tháng mới, đủ điều kiện" | `monthly-report-pipeline/SKILL.md` |

---

## 6. Ghi chú kỹ thuật chung

- Canvas Exco: HTML 1280×720 CSS px (16:9); ảnh chụp `device_scale_factor=2`; PPTX `20 × 11.25 in`
  (tỉ lệ quy đổi `sx = 20/1280 = 0.015625 in/px`, `sy = 11.25/720 = 0.015625 in/px`).
- CFA report dùng canvas 1200×1700 px, PDF A4; không trộn chung quy trình với Exco.
- Thư viện đã dùng trong pipeline tham chiếu: `playwright`, `python-pptx`, `plotly`/Kaleido,
  `lxml`, `PyMuPDF` (fitz). Không thêm dependency mới nếu chưa qua Ponytail 5-step.
- Quy chuẩn màu/nhãn chart: [`web-design-hub/chart-design-standard/SKILL.md`](../web-design-hub/chart-design-standard/SKILL.md).

---

## 7. Verification evidence (khi cập nhật hub)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<hub-root>\verify-hub.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "<hub-root>\evals\run-evals.ps1"
```

- Ngày tạo/cập nhật: 2026-12-24.
- Nguồn đối chiếu: pipeline DOAU `src/report/` (render_playwright, plotly_charts, generate_exco_report,
  exco_visual_review, run.py) — đã regenerate 13 slide PASS 13/13, PPTX 13 slide, embedded fonts 2 file.
- Không chứa số liệu tài chính, PII hay đường dẫn máy cụ thể.
