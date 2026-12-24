# Notes — Quy trình báo cáo tháng: từ raw Excel đến PPTX 13 slide

> **Ngày:** 2026-12-24 · **Skill:** [`SKILL.md`](./SKILL.md) · **Nguồn:** `run.py`, `src/report/` (DOAU)

## 1. Bản đồ tổng thể

```text
01_raw_drop/<YYYY-MM>/        File Excel thô user drop vào (FS, CF...)
        │ prepare_monthly_input (validate, --dry-run trước)
        ▼
02_inputs/<YYYY>/             YYYY-MM_FS.xlsm, YYYY-MM_CF.xlsm (đã chuẩn hoá)
        │ build_viz_workbook (Excel COM recalc)
        ▼
03_audit_check/<YYYY-MM>/     DOAU_Viz_<YYYY-MM>.xlsx  (workbook kiểm toán trung gian)
        │ extract_from_viz (reconcile, fail-fast)
        ▼
        extracted_data.json   ← nguồn duy nhất cho mọi report generator
        │
        ├─ generate_exco_report → HTML 13 slide
        │      ├─ export_inline_chart_svgs → chart_assets/*.svg
        │      ├─ render_multi_page_report → rendered_pages/exco_slide_01..13.png
        │      ├─ review_exco_visuals → exco_visual_review.md/.json (gate)
        │      └─ export_exco_pptx → PPTX native + plotly_charts/*.png + embedded fonts
        │             └─ check_pptx_structure + record_pptx_check
        └─ (CFA) generate_cfa_agenda_report → HTML/PDF EN/VI
```

## 2. Vì sao đi qua `DOAU_Viz` workbook?

- Mọi con số trên slide phải **truy vết được** về file nguồn/sheet/cell.
- Workbook trung gian là bằng chứng kiểm toán: công thức, reconciliation, log.
- `extracted_data.json` chỉ được trích từ workbook này và có bước đối chiếu; lệch là dừng ngay.
- Nguyên tắc: **không sửa dữ liệu nguồn**, chỉ ghi output sang `03_audit_check`/`04_reports`/`logs`;
  không dùng lossy compression cho số liệu tài chính; tiền dùng `Decimal`/đơn vị rõ ràng.

## 3. Điều kiện đầu vào (fail-fast)

- Tên period `YYYY-MM`; folder/prefix nhất quán.
- Đủ file FS; với Exco cần CF. Thiếu CF mặc định **fail** (cờ `--allow-missing-cf` chỉ dùng khi
  thật sự cần và phải ghi chú).
- `prepare_monthly_input --dry-run` kiểm cấu trúc/sheet trước khi copy vào `02_inputs`.
- Không ghi đè output cũ khi input lỗi.

## 4. Nội dung 13 slide chuẩn

1. Cover
2. Table of Contents (5 nhóm + Report Basis)
3. Executive Summary
4. Quarterly Run-Rate
5. Sales: Monthly Trajectory
6. Sales by SKU
7. Sales by Customer
8. Monthly & YTD P&L
9. COGS & OPEX Deep-Dive (FA takeaway nằm dưới chart ở cột phải)
10. Inventory
11. AR Aging
12. AP Aging
13. Balance Sheet & Cash Flow

Quy ước:
- Footer: `USD ($) | X / 13`.
- Không còn slide Decisions/Appendix (đã chốt bỏ từ bản 13 slide).
- Title/headline/bullet tính động từ dữ liệu (không hardcode tháng cụ thể) → đổi kỳ là đổi nội dung đúng.
- Style: font stack Aptos; line-height 1.2; per-slide CSS vars; bảng full chiều rộng card, header nowrap.

## 5. Lệnh chạy tháng

```powershell
# Validate & stage input
python -m src.report.prepare_monthly_input --period YYYY-MM --dry-run
python -m src.report.prepare_monthly_input --period YYYY-MM

# Full pipeline
python run.py --period YYYY-MM --format exco     # chỉ Exco
python run.py --period YYYY-MM --format all      # CFA + Exco
```

Stage-by-stage (khi debug/tái tạo artifact):
1. `generate_exco_report(extracted_json, exco_html)`
2. `export_inline_chart_svgs(html, chart_assets)`
3. Xóa PNG stale nếu giảm số slide (`exco_slide_14.png`, `exco_slide_15.png`).
4. `render_multi_page_report(html, reports, exco_mode=True, export_pdf=False)`
5. `review_exco_visuals(html, review_md, review_json, expected_slides=13)`
6. `export_exco_pptx(rendered_pages, exco_pptx, html, slide_width_inches=20, slide_height_inches=11.25, use_css_typography=True)`
7. `check_pptx_structure(pptx, expected_slides=13)` → `record_pptx_check(...)`

## 6. Data-quality: ứng xử với dữ liệu chưa hoàn hảo

- **Không bịa:** input thiếu trường (ví dụ tuổi tồn kho) thì không viết claim định lượng kiểu
  "slow movers 120+ days" — thay bằng bullet trung tính và ghi chú "aging report to be confirmed".
- **Ghi chú chênh lệch:** nếu hai nguồn lệch nhau (ví dụ BS cash vs CF closing cash), giữ cả hai số
  và chú thích rõ "classification to be confirmed" thay vì tự chọn một số.
- **Tính động:** % trong title (ví dụ tỷ trọng AP hiện tại) tính từ buckets dữ liệu, không copy từ
  bản cũ; nếu số không khớp title cũ thì sửa logic, không sửa số.
- **Giữ nguồn gốc:** ghi nguồn/model/hash trong artifact review khi dùng AI summary (xem mục 8).

## 7. Artifact & kiểm tra

- `04_reports/<YYYY-MM>/DOAU_Exco_Report_<YYYY-MM>.html/.pptx`
- `rendered_pages/exco_slide_01..13.png`
- `chart_assets/*.svg`, `plotly_charts/slide_NN_<kind>_<n>.png`
- `exco_visual_review.md` (bảng + bullet + PPTX check), `exco_visual_review.json` (metrics/gate)
- Tests: `python -m pytest src\report\tests -q` (17 test baseline; gồm gate pass/fail, PPTX embed font,
  chart specs, HTML cleanup, generic period).

## 8. AI summary (tóm tắt tháng) — ranh giới đã chốt

- Chạy **tay** khi user yêu cầu; **không** scheduler, không watcher, không tự gửi dữ liệu ra API ngoài.
- Nguồn phải gồm `DOAU_Viz_<YYYY-MM>.xlsx` (workbook đầy đủ, có sheet `Cash_Flow` cho CF statement)
  + `extracted_data.json` + `exco_visual_review.json` + ảnh slide.
- Output ra **file riêng** trước: `exco_ai_summary.md` (+ `.json` lưu nguồn/model/hash). Chưa thêm
  slide vào PPTX, chưa sửa số trên slide.
- Mọi số trong summary phải đối chiếu JSON ↔ workbook và ghi nguồn (sheet/ô/key); có thể fail nếu
  không khớp.

## 9. Sổ tay sự cố nhanh

| Sự cố | Kiểm tra |
| :--- | :--- |
| Thiếu CF | Input `01_raw_drop/<P>/`; cờ `--allow-missing-cf` chỉ khi chấp nhận Pending |
| Số không đổi khi đổi kỳ | Có hardcode tháng/năm trong generator? title/insights phải dựa `extracted_data.json` |
| Test fail vì còn expect 15 slide | Cập nhật test, `run.py`, `exco_visual_review.py` default, README/plan/notes |
| Gate PASS nhưng PPTX lỗi | `check_pptx_structure`: đủ slide, cover shape, `embedded_fonts`; render LibreOffice kiểm tra |
| Thừa ảnh/slide cũ | Xóa PNG stale trong `rendered_pages/`; regenerate |
| Không chạy được Excel COM | Cần Excel/recalc cho bản chính thức; `--skip-recalc` chỉ để iterate |

## 10. Checklist tháng mới

- [ ] `prepare_monthly_input --dry-run` OK → apply.
- [ ] `run.py --period YYYY-MM --format exco` chạy hết, review PASS 13/13, PPTX check ok.
- [ ] `rendered_pages` đúng 13 file; không còn ảnh cũ.
- [ ] `pytest` xanh; không sửa dữ liệu nguồn.
- [ ] Nếu làm AI summary: chạy tay, nguồn có `DOAU_Viz` + `Cash_Flow`, xuất file riêng, ghi nguồn.
- [ ] Handoff: nêu artifact + kết quả verify + data-quality flags (nếu có).
