---
name: visual-quality-gate
description: Grade every rendered slide with measurable layout thresholds (content fill, visual share, bottom gap, takeaway share, clipping, overlap, overflow, chart height, font sizes) and enforce a PASS/WARN/FAIL gate with locked defaults.
---

# Visual Quality Gate (Chấm điểm slide & đặt ngưỡng mặc định)

> **Date:** 2026-12-24 · **Status:** active · **Scope:** Exco slide deck 13 slide · **Source:** DOAU `src/report/exco_visual_review.py`, `src/report/tests/test_exco_visual_review.py`

## 1. Khi nào dùng

- Sau khi render HTML deck và trước khi giao PPTX: muốn biết slide nào quá trống, quá nhiều chữ, clip, overlap hay chart quá nhỏ.
- Muốn **khóa chất lượng mặc định** để lần chạy tháng sau tự chặn nếu layout tệ đi.
- Cần artifact review dạng `.md` (người đọc) + `.json` (máy đọc/test).

## 2. Ngưỡng mặc định (locked ở đầu module)

| Metric | Đạt (target) | Fail | Ghi chú |
| :--- | :--- | :--- | :--- |
| `content_fill_pct` | ≥ 75% | < 65% (WARN nếu 65–75%) | Diện tích ink/card chiếm body slide |
| `visual_share_pct` | ≥ 55% (slide data) | < 45% (WARN nếu 45–55%) | Bảng + chart + KPI + agenda + takeaway / body |
| `bottom_gap_pct` | ≤ 8% | > 15% (WARN nếu 8–15%) | Khoảng trống dưới cùng trong body |
| `takeaway_share_pct` | ≤ 22% | > 30% (WARN nếu 22–30%) | Diện tích khối takeaway/analysis |
| `chart_max_height_px` | ≥ 300 px (slide có chart) | < 240 px (WARN nếu 240–300) | Chart chính trên slide 4–13 |
| `min_table_font_px` | ≥ 11.5 px | < 10.5 px | Cỡ chữ nhỏ nhất trong `th/td` |
| `min_bullet_font_px` | ≥ 13 px | < 12 px | Cỡ chữ nhỏ nhất trong bullet |
| `text_clip_count` | 0 | > 0 | Text bị cắt (`scrollWidth/Height` vượt client) |
| `overlap_count` | 0 | > 0 | Khối nội dung đè nhau > 3px |
| `overflow_count` | 0 | > 0 | Phần tử vượt biên body slide |
| Cover inline `<svg>` | 0 | > 0 | Cover không được có SVG chữ (tránh baked text) |

Phân loại slide:
- Slide 1: `cover` — chỉ fail nếu có inline SVG trên cover.
- Slide 2: `control` (TOC) — bỏ qua `visual_share`/chart; vẫn check fill, gap, clip/overlap/overflow.
- Slide 4–13: có check thêm chiều cao chart tối thiểu.
- Các slide còn lại: `data` — check đủ bộ.

## 3. Các bước thực thi

1. **Đảm bảo HTML + rendered PNG mới nhất** (`render_multi_page_report(..., exco_mode=True, export_pdf=False)`).
2. **Chạy gate**:
   ```python
   from src.report.exco_visual_review import review_exco_visuals
   reviews = review_exco_visuals(
       html_path, review_md_path, review_json_path, expected_slides=13
   )
   ```
   - Module mở HTML bằng Playwright, đo từng `.exco-slide-container`, tính metrics, ghi md/json.
   - Nếu có bất kỳ slide FAIL → raise `RuntimeError("Exco visual review failed on slide(s): ...")`.
3. **Đọc kết quả review**:
   - `exco_visual_review.md`: bảng tổng hợp từng slide + bullet FAIL/WARN + FA takeaway trích từ slide.
   - `exco_visual_review.json`: `gate`, `expected_slides`, `thresholds`, `slides[]` (kind/status/fails/warns/metrics).
4. **Kiểm tra cấu trúc PPTX sau export**:
   ```python
   from src.report.exco_visual_review import check_pptx_structure, record_pptx_check
   check = check_pptx_structure(pptx_path, expected_slides=13)
   record_pptx_check(review_md_path, review_json_path, check)
   if not check["ok"]:
       raise RuntimeError("; ".join(check["issues"]))
   ```
   - `record_pptx_check` nối section `## PPTX structural check — PASS/FAIL` vào `.md` và gắn `pptx_check` vào `.json`.
5. **Xử lý khi FAIL**:
   - Slide quá trống/thiếu hình → tăng chart/table hoặc giảm khoảng trống, xem lại font-size slide.
   - Text clip/overlap → rút gọn bullet/title hoặc giảm font (theo reference), tăng chiều cao card.
   - Chart nhỏ → tăng `flex`/chiều cao chart card, giảm heading size nếu cần.
   - Sửa xong → render + review lại tới khi 0 FAIL, ≤ vài WARN chấp nhận được (tốt nhất 0 WARN).

## 4. Cách đặt ngưỡng làm mặc định

1. **Đo từ deck reference đã được duyệt**: chấm metrics trên HTML/reference, ghi nhận khoảng fill/visual/gap/font thực tế.
2. **Chọn ngưỡng hai tầng**: `MIN_* / MAX_*` = mục tiêu (WARN nếu lệch), `WARN_*` lệch xa = FAIL cứng.
3. **Đưa vào module dưới dạng hằng số đầu file** (`exco_visual_review.py`), không rải magic number trong code kiểm tra.
4. **Khóa bằng test + pipeline**: test `test_exco_visual_review.py` assert gate PASS/FAIL; `run.py` gọi gate, FAIL là dừng pipeline.
5. **Ghi lịch sử thay đổi ngưỡng** vào plan/ADR khi điều chỉnh; không hạ ngưỡng im lặng để "cho qua".

## 5. Pitfalls

- Chỉ đo trên HTML (không xem PNG/PPTX render) → có thể bỏ sót lỗi font khi mở PPTX; luôn kết hợp `pptx-render-verify` khi cần.
- Sửa ngưỡng để pass thay vì sửa layout → gate mất giá trị; hạ ngưỡng phải có lý do + ghi chú.
- Quên `expected_slides` khi đổi 15 → 13 → gate báo sai số slide; cập nhật cả `run.py`, test, docs.
- Quên xóa review cũ → `.md/.json` bị append trùng `PPTX structural check`; regenerate từ đầu rồi mới `record_pptx_check`.
- Đo metrics trên slide có animation/chưa load font → chờ `networkidle` (module đã làm).

## 6. Checklist

- [ ] `review_exco_visuals` PASS toàn bộ (0 FAIL; WARN ghi rõ nếu có).
- [ ] `exco_visual_review.md/.json` được tạo mới cùng timestamp với HTML/PPTX.
- [ ] `check_pptx_structure` ok; `embedded_fonts` có 2 file `.fntdata`.
- [ ] Có ít nhất 1 test pass + 1 test fail cho gate (`test_exco_visual_review.py`).
- [ ] Ngưỡng nằm ở hằng số đầu module, không bị thay đổi tùy tiện.

## 7. Nguồn tham chiếu

- DOAU: `src/report/exco_visual_review.py`, `src/report/tests/test_exco_visual_review.py`, `run.py`.
- Học chi tiết: [`NOTES.md`](./NOTES.md).
