---
name: pptx-native-export
description: Export an HTML slide deck to a native editable PPTX — DOM geometry mapped to python-pptx text boxes, cards, tables and Plotly pictures, with run-level Aptos fonts, exact 1.2 line spacing, zero margins, and OOXML-embedded fonts.
---

# PPTX Native Export (Editable Shapes + Embedded Fonts)

> **Date:** 2026-12-24 · **Status:** active · **Scope:** 16:9 Exco deck, 20 × 11.25 in, 13 slides · **Source:** DOAU `src/report/generate_exco_report.py` (`export_exco_pptx`, `_embed_pptx_fonts`, `SLIDE_STYLE_VARS`)

## 1. Khi nào dùng

- Cần chuyển HTML deck sang `.pptx` mà **text, bullet, box, bảng vẫn sửa được** trong PowerPoint.
- Cần kiểm soát font-size/line-height theo từng slide khớp 1:1 với HTML/reference deck.
- Cần nhúng font để máy khác (hoặc LibreOffice) render đúng, không bị thay font.

**Không dùng** khi chỉ cần ảnh từng slide (dùng `html-render-pipeline`).

## 2. Điều kiện đầu vào

- HTML deck đã sinh xong và mở tốt trong Chromium (Playwright).
- `python-pptx`, `playwright`, `plotly` (Kaleido), `lxml` đã có sẵn trong môi trường.
- Có file font để nhúng (trong DOAU: `src/report/assets/fonts/Aptos.fntdata`, `Aptos Bold.fntdata` — trích xuất từ reference deck).
- Slide canvas = 1280×720 px; PPTX = 20×11.25 in → `sx = width_in/1280`, `sy = height_in/720` (cùng = 0.015625 in/px).

## 3. Các bước thực thi

1. **Tạo Presentation trống** `python-pptx`, set `slide_width/height` theo inch; layout blank.
2. **Mở HTML bằng Playwright** (viewport 1280×720, dsr=2, `networkidle`), lặp từng `.exco-slide-container`:
   - Extract DOM → JSON qua JS: `cards`, `headings`, `tables`, `bullets` (kèm `runs` rich text),
     `agenda`, `headers`, `titles`, `subs`, `nums`, `logos`, `kpis`, `free_texts`, `cover` elements,
     `native_charts` (kèm `spec` JSON), `svgs` (không có spec), `cover_svg_count`.
   - **Tables** cần: `rows`, `cell_styles`, `column_widths`, `row_heights`.
     ⚠️ `column_widths` phải lấy từ **đúng một hàng**:
     `[...t.querySelector('tr').querySelectorAll('th,td')].map(c => c.getBoundingClientRect().width)`
     — nếu selector `tr:first-child th, tr:first-child td` sẽ khớp cả header + hàng body đầu → tổng width gấp đôi → cột bị chia ~50%.
3. **Cover**:
   - Ẩn `.cover-content` (`visibility: hidden`) → screenshot `slide_NN_cover_bg.png` làm nền.
   - Thêm text/chip native lên trên (không để lại "ghost text" từ ảnh nền).
   - Chỉ logo và nền cover là ảnh; text cover phải là text box.
4. **Thêm native shapes theo thứ tự từ dưới lên**:
   - Header bar + stripe, logo picture, cards (`ROUNDED_RECTANGLE`, `adjustments[0]=0.06`),
     accent bar cho takeaway, agenda cards (text main/sub), KPI strip + text, tables.
   - `box(v)` = `Inches(max(0, x) * sx)`, ...; mọi shape có toạ độ/kích thước từ DOM.
5. **Chart**:
   - Với mỗi `native_charts`: `render_plotly_chart(spec, png, width_px=round(w), height_px=round(h), scale=3)`
     → `plotly_charts/slide_NN_<kind>_<idx>.png`, rồi `add_picture` đúng box.
   - Coverage test: slide 4–13 phải có 2 picture (logo + chart) khi có chart.
6. **Text & bullet (run-level formatting)**:
   - Textbox: `word_wrap=True`, margins trái/phải/trên/dưới = 0, paragraph alignment theo CSS.
   - Convert CSS px → pt: `pt = font_size_px * sx * 72` (16px → 18pt ở scale 1.5).
   - `paragraph.line_spacing = Pt(pt * 1.2)` (exact spacing, không dùng multiple).
   - Mỗi run: `run.font.name = "Aptos Bold" if bold else "Aptos"`, `run.font.size = Pt(pt)`,
     `run.font.bold = bold`, `run.font.color.rgb = css_color(...)`.
7. **Bảng native** (`slide.shapes.add_table`):
   - Cột: `table.columns[i].width = Inches(v["w"] * col_w / sum(col_widths) * sx)`.
   - Hàng: `row.height = Inches(v["h"] * row_h / sum(row_heights) * sy)`.
   - Mỗi cell: margins 0.04in 4 phía, `vertical_anchor = MSO_ANCHOR.MIDDLE`, fill theo `cell_styles`
     (default header `1E3A5F`), bottom border XML (`set_cell_bottom_border`), alignment mặc định phải cho cột >0.
   - Run-level font giống mục 6 (`line_spacing = Pt(pt_value * 1.2)`).
8. **Save PPTX → embed fonts hậu xử lý OOXML** (`_embed_pptx_fonts`):
   - Mở zip, thêm `ppt/fonts/font1.fntdata` (Aptos), `font2.fntdata` (Aptos Bold).
   - `ppt/_rels/presentation.xml.rels`: thêm `<Relationship Id="rIdFontN" Type=".../relationships/font" Target="fonts/fontN.fntdata"/>`.
   - `ppt/presentation.xml`: set `embedTrueTypeFonts="true"`, `saveSubsetFonts="1"`, thêm `<p:embeddedFontLst>` (mỗi font: `<p:embeddedFont><p:font typeface="..."/><p:regular r:id="rIdFontN"/></p:embeddedFont>`), đặt sau `notesSz`.
   - `[Content_Types].xml`: thêm `<Default Extension="fntdata" ContentType="application/x-fontdata"/>`.
   - Ghi zip mới ra temp file cùng thư mục → `os.replace`; nhớ `os.close(fd)` sau `mkstemp` (Windows lock).
9. **Kiểm tra cấu trúc**:
   ```python
   check = check_pptx_structure(pptx, expected_slides=13)
   assert check["ok"], check["issues"]
   assert len(check["embedded_fonts"]) == 2
   ```
   `check_pptx_structure` kiểm tra: đủ slide, shape không vượt canvas, cover có đúng 1 picture nền,
   text "DAN-D FOODS / DOAU" và "Monthly Exco Report" xuất hiện đúng 1 lần, ≥3 KPI chips, liệt kê `embedded_fonts`.

## 4. Pitfalls thường gặp

| Triệu chứng | Nguyên nhân | Cách sửa |
| :--- | :--- | :--- |
| Bảng PPTX chỉ rộng ~50% card | `column_widths` lấy cả header + body row (bug selector) | Chỉ lấy `t.querySelector('tr').querySelectorAll('th,td')` |
| Chữ PPTX to/nhỏ lệch HTML | Trộn px với pt, quên scale `sx` | Luôn `pt = font_size_px * sx * 72`; line spacing exact `pt*1.2` |
| Text box đẩy chữ lệch trong card | Margin mặc định của textbox/table cell | Set margins textbox = 0; cell = 0.04in |
| Font bị thay khi mở máy khác / LibreOffice | Chưa embed font | Kiểm tra `ppt/fonts/*.fntdata` + `embeddedFontLst` + rels + Content_Types |
| Cover bị "ghost text" (chữ nằm trong ảnh nền) | Chụp nền khi `.cover-content` còn hiện | Ẩn `.cover-content` trước khi screenshot nền |
| Lỗi `PermissionError` khi embed font trên Windows | Temp zip còn mở handle | `os.close(fd)` sau `mkstemp`; ghi xong mới `os.replace` |
| Mất màu/chữ khi mở PPTX | Shape đè sai thứ tự (z-order) | Add theo thứ tự dưới → trên: nền/card → chart/table → text |

## 5. Checklist

- [ ] PPTX đủ 13 slide (hoặc `TOTAL_SLIDES` hiện hành); footer `X / N` khớp.
- [ ] Text/bullet/bảng là native object; chỉ logo, nền cover, chart là ảnh.
- [ ] Bảng full chiều rộng card; header row đúng màu; cell margin 0.04in; font run-level Aptos.
- [ ] Mỗi run có `font.name` (`Aptos`/`Aptos Bold`), size pt đúng, line spacing exact 1.2×.
- [ ] `embedded_fonts` = 2 file `.fntdata`; `presentation.xml` có `embedTrueTypeFonts="true"` + `embeddedFontLst`.
- [ ] `check_pptx_structure(pptx, expected_slides=13)["ok"]` = True; không shape ngoài canvas.
- [ ] Test `test_exco_pptx_export.py` xanh.

## 6. Nguồn tham chiếu

- DOAU: `src/report/generate_exco_report.py` (`export_exco_pptx`, `_embed_pptx_fonts`, `_EXTRACT_JS`, `SLIDE_STYLE_VARS`), `src/report/exco_visual_review.py` (`check_pptx_structure`), `src/report/tests/test_exco_pptx_export.py`.
- Học chi tiết: [`NOTES.md`](./NOTES.md).
