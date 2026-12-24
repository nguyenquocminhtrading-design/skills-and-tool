---
name: html-render-pipeline
description: Render generated HTML reports/slides to per-slide PNGs (and optional vector PDF) with Playwright Chromium, validating layout overflow, overlap and text clipping before export.
---

# HTML Render Pipeline

> **Date:** 2026-12-24 · **Status:** active · **Scope:** Exco slides (1280×720) & CFA pages (1200×1700) · **Source:** DOAU `src/report/render_playwright.py`, `src/report/chart_assets.py`

## 1. Khi nào dùng

- Sau khi generate HTML (và chart SVG inline), cần chụp từng slide/trang ra PNG để review hoặc làm reference.
- Cần chặn lỗi layout (tràn khung, chữ bị cắt, đè nhau) **trước khi** xuất PPTX.
- Cần PDF vector cho bản CFA (Exco mặc định **không** xuất PDF).

## 2. Điều kiện đầu vào

- HTML tồn tại, tự chứa ảnh/font (base64 hoặc asset local) và mở được bằng Chromium.
- Mỗi slide/trang là một container riêng:
  - Exco: `.exco-slide-container` (kích thước CSS 1280×720 px).
  - CFA: `.cfa-page-container` (1200×1700 px).
- Nếu deck đổi số slide (ví dụ 15 → 13), xóa PNG cũ còn sót (`exco_slide_14.png`, `exco_slide_15.png`) trước/sau render.

## 3. Các bước thực thi

1. **Mở HTML bằng Playwright Chromium headless**
   - Exco: `viewport={"width": 1280, "height": 720}`, `device_scale_factor=2`.
   - CFA: `viewport={"width": 1200, "height": 1700}`, `device_scale_factor=2`.
   - `page.goto(file_url, wait_until="networkidle")` để chờ ảnh/chart/font ổn định.
   - URL dạng `file:///...`; trên Windows đổi `\` → `/` và ưu tiên absolute path.

2. **Đo layout từng container trước khi chụp** (inject JS):
   - Phần tử con vượt biên (`rect.bottom > box.bottom + 2`, `top/left/right` tương tự), bỏ qua
     thẻ metadata và phần decorative (`.cover-bg`, `.cover-overlay`).
   - Text overflow: `scrollWidth > clientWidth + 2` hoặc `scrollHeight > clientHeight + 2` trên các
     selector text chính (title, sub, slide num, card heading, bullets, `th/td`, cover text...).
   - Overlap: các sibling con trực tiếp (không absolute/không display none) có giao nhau > 3px.
   - Exco mode: nếu có bất kỳ lỗi nào → **raise `RuntimeError`** kèm slide number & chi tiết; dừng pipeline.
   - CFA mode: cảnh báo, không chặn cứng.

3. **Chụp từng slide/trang**
   - `container.screenshot(path=...)`.
   - Exco: `rendered_pages/exco_slide_NN.png` (zero-pad 2 chữ số).
   - CFA: `rendered_pages/page_NN.png`.

4. **Xuất PDF (chỉ khi `export_pdf=True`)**
   - Exco: `width="20in"`, `height="11.25in"`, `print_background=True`, margin 0.
   - CFA: `format="A4"`, `print_background=True`, margin 0.
   - Pipeline Exco gọi `render_multi_page_report(..., exco_mode=True, export_pdf=False)` vì deliverable là PPTX.

5. **Kiểm tra kết quả**
   - Đếm PNG = số slide trong HTML; tên file đúng thứ tự.
   - Không còn ảnh cũ của slide đã bỏ.
   - Log in ra số slide phát hiện + kích thước file.

## 4. Ví dụ gọi chuẩn

```python
from src.report.render_playwright import render_multi_page_report

render_multi_page_report(
    html_path,
    output_dir,
    pdf_name="DOAU_Exco_Report_YYYY-MM.pdf",
    exco_mode=True,
    export_pdf=False,
)
```

## 5. Pitfalls thường gặp

| Triệu chứng | Nguyên nhân | Cách tránh |
| :--- | :--- | :--- |
| Font sai/nhảy dòng so với thiết kế | Chromium fallback font khác máy/không chờ load font | Dùng font stack `"Aptos", "Segoe UI", Calibri, Arial, sans-serif`; chờ `networkidle`; nhúng font vào PPTX |
| Ảnh slide sau bị thiếu chart | Chưa chờ mạng/chart render xong | `wait_until="networkidle"`; đảm bảo chart là inline SVG/spec, không phải fetch async |
| Check overflow báo nhầm | Tính cả phần hidden/absolute hoặc decorative | Loại `position:absolute`, `display:none`, `visibility:hidden`, metadata, decorative |
| Bảng/đoạn chữ bị cắt nhẹ vài px | Khác biệt subpixel/font | Dùng dung sai 2px cho clip/bounds, >3px cho overlap; font-size/line-height phải khớp reference |
| Render thừa slide cũ | Deck giảm số slide nhưng PNG cũ còn trong thư mục | Xóa PNG stale trước khi render/export; exporter chỉ nên đọc đúng `01..N` |
| `page.pdf` ra sai khổ | Không set width/height/print_background | Set đúng khổ in + margin 0 + `print_background=True` |

## 6. Checklist sau khi render

- [ ] Số PNG = số slide HTML, tên `exco_slide_01..N.png` liên tục.
- [ ] Không có lỗi text overflow / overlap / out-of-bounds ở Exco mode.
- [ ] Ảnh mở được, đúng 16:9 (2560×1440 với dsr=2), không viền đen/margin lạ.
- [ ] Không còn file slide cũ khi số slide thay đổi.
- [ ] Chart SVG rời đã xuất đồng thời nếu cần (`export_inline_chart_svgs`).

## 7. Nguồn tham chiếu

- DOAU: `src/report/render_playwright.py`, `src/report/chart_assets.py`, `src/report/paths.py`.
- Học chi tiết: [`NOTES.md`](./NOTES.md).
