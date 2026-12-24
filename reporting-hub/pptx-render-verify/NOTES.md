# Notes — Render & verify PPTX bằng LibreOffice headless

> **Ngày:** 2026-12-24 · **Skill:** [`SKILL.md`](./SKILL.md) · **Liên quan:** `pptx-native-export/NOTES.md`

## 1. Vì sao phải render lại PPTX?

File PPTX là XML + ảnh + font. Mở bằng `python-pptx` hay đọc XML không cho biết cảm giác thật:
font có bị thay không, chữ có wrap khác không, bảng có tràn không. Render qua LibreOffice
(hoặc PowerPoint) rồi xem PNG là **kiểm chứng cuối cùng** trước khi giao.

Trên máy này, automation PowerPoint COM (`POWERPNT.EXE`) báo lỗi `0x80080005 Server execution
failed` → quy trình chuyển sang **LibreOffice headless + PyMuPDF**. Đây là cách ổn định, không cần
mở app GUI.

## 2. Quy trình render

```powershell
# Thư mục tạm ngoài repo (profile riêng để tránh lock)
$tmp = Join-Path $env:TEMP "pptx_render_xxx"
$out = Join-Path $tmp "out"
$png = Join-Path $tmp "png"
New-Item -ItemType Directory -Force -Path $out, $png, (Join-Path $tmp "profile") | Out-Null

& "<LibreOffice>\program\soffice.exe" --headless --norestore `
  "-env:UserInstallation=file:///$((Join-Path $tmp 'profile') -replace '\\','/')" `
  --convert-to pdf --outdir $out "<pptx_path>"
```

Sau đó dùng PyMuPDF để render PDF thành PNG và đọc danh sách font:

```python
import fitz

doc = fitz.open(pdf_path)
print("pages:", doc.page_count)
print("fonts page 1:", [f[3] for f in doc.get_page_fonts(0)])  # vd 'BAAAAA+Aptos'
for i, page in enumerate(doc, start=1):
    page.get_pixmap(dpi=120).save(str(png_dir / f"slide_{i:02d}.png"))
```

## 3. Kiểm tra font embedded (trước/sau render)

Hai lớp kiểm tra:

1. **Trong PPTX package**: mở zip, phải có `ppt/fonts/font1.fntdata`, `ppt/fonts/font2.fntdata`;
   `ppt/presentation.xml` chứa `embedTrueTypeFonts="true"` và `<p:embeddedFontLst>`;
   `ppt/_rels/presentation.xml.rels` có relationship tới `fonts/fontN.fntdata`;
   `[Content_Types].xml` có `Extension="fntdata"`.
2. **Trong PDF render**: `doc.get_page_fonts(0)` phải có tên chứa `Aptos` (thường có prefix subset
   như `BAAAAA+Aptos`). Nếu chỉ thấy `Calibri`, `DejaVu Sans`... → font đang bị fallback, kiểm tra
   lại bước embed hoặc tên font trong run (`Aptos`/`Aptos Bold`).

## 4. So sánh với deck reference

Khi người dùng gửi file đã chỉnh tay (ví dụ `..._mêchck.pptx.pptx`), mục tiêu là output generate
ra "trông như" file đó. Cách so:
- Render cả hai bằng cùng LibreOffice/DPI để so công bằng.
- So theo từng nhóm yếu tố: font family/size, line-height, vị trí bảng (full-width card), màu/nền,
  số slide và footer (`X / 13`).
- Ghi lại khác biệt còn chấp nhận được (nếu có) và lý do.

## 5. Xử lý sự cố

| Hiện tượng | Nguyên nhân thường gặp | Cách xử lý |
| :--- | :--- | :--- |
| `soffice` treo / không tạo PDF | Profile mặc định bị lock / instance cũ | Dùng profile tạm `-env:UserInstallation=...`; timeout rồi kill; thử lại |
| Font trong PDF không phải Aptos | Chưa embed hoặc PPTX cũ chưa regenerate | Embed lại font, export lại PPTX, kiểm tra zip font trước khi render |
| Render ra số trang khác PPTX | Mở nhầm file cũ | In đường dẫn + timestamp + `len(prs.slides)` trước khi render |
| PDF không có màu nền | LibreOffice render hoặc file thiếu shape nền | Kiểm tra shape/background; so với HTML/PPTX gốc |
| Ảnh PNG quá mờ | DPI thấp | Tăng `dpi` (120–150) khi `get_pixmap` |
| Lỗi đường dẫn có khoảng trắng | Quote sai trong PowerShell | Quote biến path, dùng full path |

## 6. Ghi nhớ

- Render không sửa PPTX, nhưng tạo file tạm — dọn sạch sau khi xong.
- Kết hợp 2 lớp: `check_pptx_structure` (cấu trúc/embed) + render (thị giác).
- Với báo cáo quan trọng, nên xem ít nhất các slide có bảng nhiều dòng và slide chart + takeaway.
