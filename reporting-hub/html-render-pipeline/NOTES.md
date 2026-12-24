# Notes — Render HTML thành PNG/PDF bằng Playwright

> **Ngày:** 2026-12-24 · **Skill:** [`SKILL.md`](./SKILL.md) · **Nguồn:** `src/report/render_playwright.py`, `src/report/chart_assets.py` (DOAU)

## 1. Ý tưởng cốt lõi

HTML/CSS là **bản thiết kế có kích thước cố định**. Chromium (qua Playwright) là "máy in":
nó layout đúng theo CSS, sau đó ta chụp **từng container slide** ra ảnh PNG để review và làm
nguồn tham chiếu trước khi xuất PPTX. Làm ngay trong browser giúp phát hiện sớm lỗi tràn chữ,
đè nhau — thay vì mở PowerPoint mới thấy.

```text
HTML (CSS vars, base64 ảnh, inline SVG)
   └─ Playwright Chromium (viewport cố định)
        ├─ đo layout từng slide (overflow / clip / overlap)
        ├─ chụp từng slide → rendered_pages/exco_slide_NN.png
        └─ (tuỳ chọn) in PDF vector
```

## 2. Con số cần nhớ

| Thành phần | Giá trị |
| :--- | :--- |
| Exco slide CSS | 1280 × 720 px (16:9), tương đương 13.333 × 7.5 in @96dpi |
| Ảnh chụp (`device_scale_factor=2`) | 2560 × 1440 px |
| CFA page CSS | 1200 × 1700 px; PDF A4 |
| Exco PDF (nếu bật) | 20 × 11.25 in, margin 0, `print_background=True` |
| PPTX canvas | 20 × 11.25 in (exporter quy đổi riêng từ DOM) |

Vì sao dùng `dsr=2`? Ảnh nét hơn khi review, đủ chi tiết để nhìn lỗi font/clip nhỏ; còn PPTX
không dùng ảnh chụp slide mà dựng native shapes từ DOM + chart Plotly PNG.

## 3. Đoạn code cốt lõi (rút gọn)

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width": 1280, "height": 720}, device_scale_factor=2)
    page.goto(file_url, wait_until="networkidle")   # wait images/fonts/base64 assets

    slides = page.locator(".exco-slide-container")
    for i in range(slides.count()):
        slide = slides.nth(i)
        # JS check: children out of bounds, text scroll overflow, sibling overlap
        report = slide.evaluate(OVERFLOW_JS)
        if report["overflowingElements"] or report["textOverflow"] or report["overlaps"]:
            raise RuntimeError(f"Slide {i+1} layout failed: {report}")
        slide.screenshot(path=f"rendered_pages/exco_slide_{i+1:02d}.png")
    browser.close()
```

Mẹo logic của JS check:
- Bỏ qua thẻ `metadata/title` và phần trang trí nền (`.cover-bg`, `.cover-overlay`) vì chúng được phép tràn.
- Text clip: so `scrollWidth > clientWidth + 2` hoặc `scrollHeight > clientHeight + 2` trên
  các selector text chính.
- Overlap: duyệt các sibling **trực tiếp** của từng container cha (bỏ `position:absolute`, `display:none`),
  giao nhau > 3px theo cả 2 chiều mới tính.
- Dung sai 2px cho biên để tránh false positive do subpixel.

## 4. Xuất SVG chart rời

`chart_assets.export_inline_chart_svgs(html, out_dir)` tách các block `<svg>...</svg>` trong HTML:
- Thêm `xmlns="http://www.w3.org/2000/svg"` nếu thiếu.
- Lấy `width/height` từ `viewBox` và ghi đè kích thước thật.
- Kết quả: `<tên-html>_chart_01.svg`, `_chart_02.svg`, ...

Dùng khi cần giao chart dạng vector/sửa được cho designer, đồng thời kiểm tra HTML có đủ chart.

## 5. Lỗi thường gặp & bài học

| Lỗi | Vì sao | Cách tránh |
| :--- | :--- | :--- |
| Chụp sớm, chart/ảnh chưa hiện | HTML còn đang load font/ảnh | `wait_until="networkidle"`; nhúng ảnh base64; tránh fetch async |
| Check overflow báo nhầm | Tính cả element ẩn/absolute/decorative | Lọc theo `position`, `display`, `visibility`, class trang trí |
| Slide mới bị thiếu/thừa ảnh | Thư mục còn PNG của bản cũ (vd 15→13 slide) | Xóa PNG stale trước/sau render; kiểm đếm output = số slide HTML |
| PDF exco ra sai khổ/viền | Thiếu width/height/margin | Set `width="20in"`, `height="11.25in"`, margins 0, `print_background=True` |
| Font hiển thị khác máy đồng nghiệp | Không chờ font / không nhúng font | Font stack ưu tiên Aptos; với PPTX nhúng font (xem module `pptx-native-export`) |

## 6. Tự kiểm nhanh

- [ ] Một slide 1280×720 với `dsr=2` cho ảnh bao nhiêu pixel? → 2560×1440.
- [ ] Vì sao phải chụp theo container thay vì full-page? → mỗi slide 1 file, đúng thứ tự, dễ ghép vào PPTX review.
- [ ] Khi nào nên bật `export_pdf=True`? → CFA cần PDF; Exco không (deliverable là PPTX).
