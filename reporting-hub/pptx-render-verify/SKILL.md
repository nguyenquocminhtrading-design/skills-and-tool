---
name: pptx-render-verify
description: Verify a generated PPTX by converting it to PDF/PNGs with headless LibreOffice and PyMuPDF, checking embedded fonts and visually comparing against a reference deck — with Windows/LibreOffice pitfalls.
---

# PPTX Render & Verify (LibreOffice headless)

> **Date:** 2026-12-24 · **Status:** active · **Scope:** kiểm tra giao diện/font PPTX sau export · **Source:** quy trình verify đã dùng cho pipeline DOAU

## 1. Khi nào dùng

- Muốn biết PPTX **thực sự trông thế nào** khi mở bằng phần mềm khác (không chỉ tin geometry trong XML).
- Nghi ngờ font bị fallback, chữ wrap khác, bảng tràn/lệch, chart méo.
- Cần so sánh bản generate với deck reference người dùng đã chỉnh sửa.
- Cần ảnh PNG các slide PPTX để review nhanh (không mở PowerPoint).

## 2. Nguyên tắc

- Render chỉ để **kiểm chứng**, không sửa PPTX gốc; file trung gian để ngoài repo (thư mục temp) và dọn sau khi xong.
- Không phụ thuộc PowerPoint COM automation trên Windows (thường lỗi `0x80080005 Server execution failed`).
- Luôn dùng **user profile riêng** cho LibreOffice để tránh lock/xung đột khi có instance khác đang mở.

## 3. Các bước thực thi

1. **Chuẩn bị**
   - Xác định `soffice`/`soffice.exe` (trong `PATH` hoặc thư mục cài LibreOffice).
   - Tạo thư mục tạm: `tmp/` chứa `profile/`, `out/`, `png/` (dùng temp ngoài repo).
2. **Chuyển PPTX → PDF**
   ```powershell
   & $soffice --headless --norestore `
     "-env:UserInstallation=file:///$($profile -replace '\\','/')" `
     --convert-to pdf --outdir $outDir $pptxPath
   ```
   - Kiểm tra exit code + file PDF tồn tại; nếu treo quá timeout thì kill tiến trình soffice và thử lại với profile mới.
3. **Kiểm tra font trong PDF**
   - Dùng PyMuPDF: `doc.get_page_fonts(0)` hoặc `page.get_fonts()` → danh sách font.
   - Nếu dùng font nhúng `Aptos`, PDF phải có tên chứa `Aptos` (có thể có prefix subset như `BAAAAA+Aptos`).
   - Có thể dùng `pdffonts <pdf>` nếu có poppler.
4. **PDF → PNG**
   ```python
   import fitz
   doc = fitz.open(pdf_path)
   for i, page in enumerate(doc, start=1):
       pix = page.get_pixmap(dpi=120)
       pix.save(str(png_dir / f"slide_{i:02d}.png"))
   ```
5. **So sánh & kết luận**
   - Đếm trang PDF = số slide PPTX.
   - Xem ảnh từng slide: font đúng, text không tràn/cắt, bảng full chiều rộng card, chart không méo, màu/nền đúng.
   - So cạnh nhau với deck reference (nếu có) ở các slide trọng tâm (bảng nhiều dòng, slide có chart + takeaway).
   - Ghi lại bằng chứng: slide nào đã so, font list, lỗi phát hiện.
6. **Kiểm tra nhanh cấu trúc trước khi render** (bổ sung):
   - Mở zip PPTX xem có `ppt/fonts/*.fntdata` và `presentation.xml` chứa `embedTrueTypeFonts="true"` + `embeddedFontLst`.
   - `check_pptx_structure(pptx, expected_slides=13)` cho kết quả `ok`, `embedded_fonts`.

## 4. Pitfalls thường gặp

| Triệu chứng | Nguyên nhân | Cách xử lý |
| :--- | :--- | :--- |
| LibreOffice dùng font thay thế (Calibri/DejaVu) | PPTX chưa embed font hoặc embed thiếu | Embed `Aptos` + `Aptos Bold`; kiểm tra lại `ppt/fonts` + `embeddedFontLst`; render lại |
| `soffice` treo hoặc lỗi profile | Profile mặc định đang bị khóa | Dùng `-env:UserInstallation=file:///...` trỏ profile tạm; timeout + kill |
| PowerPoint COM báo `0x80080005` | Automation COM không khả dụng/đăng ký lỗi | Bỏ hướng COM; dùng LibreOffice headless + PyMuPDF |
| PDF không có trang / thiếu ảnh | Đường dẫn có khoảng trắng/quote sai | Dùng full path, quote đúng PowerShell; kiểm tra file out |
| Render trông khác PowerPoint dù đúng | LibreOffice layout engine khác nhẹ | Coi LO là proxy kiểm chứng; kiểm tra thêm geometry XML và font nhúng; so với reference render trên LO cùng điều kiện |
| Render ra 15 slide trong khi deck 13 | Dùng PPTX cũ chưa regenerate | Kiểm tra timestamp/slide_count; regenerate PPTX rồi render lại |

## 5. Checklist

- [ ] PDF xuất thành công, số trang = số slide trong `check_pptx_structure`.
- [ ] PDF font list có `Aptos` (chứng minh embed hoạt động).
- [ ] Ảnh PNG đủ slide, mở được, không cắt nội dung quan trọng.
- [ ] So sánh với reference/HTML: cỡ chữ, line-height, bảng full-width, chart đúng tỷ lệ.
- [ ] Không để lại file tạm trong repo; không sửa PPTX gốc khi verify.

## 6. Nguồn tham chiếu

- DOAU: `src/report/generate_exco_report.py` (`_embed_pptx_fonts`, `export_exco_pptx`), `src/report/exco_visual_review.py` (`check_pptx_structure`).
- Học chi tiết: [`NOTES.md`](./NOTES.md).
