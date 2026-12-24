# Notes — Dựng PPTX editable từ HTML (native shapes + font embed)

> **Ngày:** 2026-12-24 · **Skill:** [`SKILL.md`](./SKILL.md) · **Nguồn:** `src/report/generate_exco_report.py` (`export_exco_pptx`, `_embed_pptx_fonts`)

## 1. Mục tiêu: PPTX "sống", không phải ảnh chụp slide

Người dùng Exco cần sửa chữ, số, bảng ngay trong PowerPoint. Vì vậy:

| Thành phần | Cách dựng trong PPTX | Sửa được? |
| :--- | :--- | :--- |
| Title, subtitle, slide number | Text box native | ✅ |
| Card, nền, accent bar | Shape (rounded/rectangle) | ✅ |
| Bullet, FA takeaway, analysis | Text box + paragraph runs (bold/regular) | ✅ |
| KPI strip, stat tile | Shape + rich text | ✅ |
| Bảng số liệu | Native table (`add_table`) | ✅ |
| Chart | Ảnh PNG Plotly `scale=3` (spec vẫn còn trong HTML) | ❌ (sửa bằng regenerate) |
| Logo, nền cover | Ảnh PNG | ❌ |

**Kỳ chuẩn hiện tại: 13 slide** (bỏ Decisions & Appendix so với bản 15 slide cũ).
TOC gồm 5 nhóm + 1 thẻ Report Basis; footer `X / 13`; `TOTAL_SLIDES = 13`.

## 2. Quy đổi toạ độ & font

```text
CSS slide = 1280 × 720 px
PPTX slide = 20 × 11.25 in
sx = 20 / 1280 = 0.015625 in/px
sy = 11.25 / 720 = 0.015625 in/px

1 CSS px (font) = 0.75 pt (ở 96dpi) → khi scale 1.5× theo canvas:
pt = font_size_px × sx × 72 = font_size_px × 1.125
Ví dụ: 16px → 18pt; 17.78px → 20.0pt
line_spacing exact = Pt(pt × 1.2)
```

Mọi shape đặt bằng `Inches(x * sx)`, `Inches(y * sy)`; font convert sang `Pt(...)`. Không dùng
font-size mặc định của theme (tránh lệch khi người dùng đổi theme).

## 3. Luồng dựng một slide

1. Playwright mở HTML (viewport 1280×720, dsr=2), chọn slide thứ i.
2. `slide_el.evaluate(_EXTRACT_JS)` trả về một "scene graph" nhỏ:
   - `headers` (thanh tiêu đề), `titles`, `subs`, `nums`, `logos`;
   - `cards` (nền card, kèm class để biết takeaway accent), `agenda` (main/sub), `kpis`, `free_texts`;
   - `bullets` (kèm `runs`: chữ thường/bold), `headings`, `tables`, `native_charts`, `svgs`;
   - `cover` (các phần tử chữ/chip trên cover) + `is_cover`.
3. Tạo slide blank, thêm shape **từ dưới lên**: nền/header → logo → card → chart/table → chữ.
4. Với cover: ẩn `.cover-content`, chụp nền đã "sạch chữ" → `add_picture` full-bleed; sau đó vẽ
   chữ/chip native lên trên. Tuyệt đối không để text nằm trong ảnh nền (ghost text / không sửa được).
5. Với chart có `data-chart-spec`: không chụp ảnh HTML mà gọi `render_plotly_chart(spec, png, width_px=round(w), height_px=round(h))`.
6. Với SVG không có spec (nếu có): screenshot element rồi chèn picture theo box.

## 4. Text box & bullet

```python
shape = slide.shapes.add_textbox(x, y, w, h)
tf = shape.text_frame
tf.clear()
tf.word_wrap = True
tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
p = tf.paragraphs[0]
p.alignment = alignment
p.line_spacing = Pt(pt_value * 1.2)   # exact spacing, KHÔNG dùng multiple 1.2
run = p.add_run()
run.text = text
run.font.name = "Aptos Bold" if bold else "Aptos"
run.font.size = Pt(pt_value)
run.font.bold = bold
run.font.color.rgb = rgb
```

Với bullet nhiều đoạn in đậm (rich text): tách thành `runs = [{text, bold}, ...]` từ DOM
(`strong`, `b` → bold; text node còn lại → thường), rồi add từng run với cùng `pt_size`.

## 5. Bảng native — bài học bug `column_widths`

- Cần đo width từng cột trên DOM rồi scale theo tổng width card:
  `table.columns[c].width = Inches(w * col_w / sum(col_widths) * sx)`.
- **Bug đã gặp:** selector `tr:first-child th, tr:first-child td` khớp **cả `<tr>` header lẫn
  `<tr>` đầu tiên trong `<tbody>`** (vì cả hai đều là con đầu của parent chúng) → mảng
  `column_widths` dài gấp đôi, tổng = 2× chiều rộng thật → cột bị chia ~50% card.
- **Fix:** `[...t.querySelector('tr').querySelectorAll('th,td')].map(...)` — chỉ đúng một hàng.
- Style cell:
  - margins `Inches(0.04)` cả 4 phía, `vertical_anchor = MSO_ANCHOR.MIDDLE`;
  - fill: header default `1E3A5F`, body theo `cell_styles.background_color` / default trắng;
  - bottom border vẽ bằng XML (`a:lnB`), các cạnh khác noFill;
  - mỗi run trong cell cũng cần `font.name`, `font.size`, `font.bold`, `font.color`, `line_spacing`.

## 6. Nhúng font (embed font) bằng hậu xử lý OOXML

`python-pptx` chưa hỗ trợ embed font. DOAU làm sau khi save PPTX:

1. Thêm file font: `ppt/fonts/font1.fntdata` (Aptos), `ppt/fonts/font2.fntdata` (Aptos Bold)
   — lấy từ `src/report/assets/fonts/` (trích xuất từ deck reference người dùng cung cấp).
2. `ppt/_rels/presentation.xml.rels`: thêm
   `<Relationship Id="rIdFont1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/font" Target="fonts/font1.fntdata"/>`
   (và tương tự `rIdFont2`).
3. `ppt/presentation.xml`:
   - thêm attribute `embedTrueTypeFonts="true"`, `saveSubsetFonts="1"`;
   - thêm `<p:embeddedFontLst>` với `<p:embeddedFont><p:font typeface="Aptos" .../><p:regular r:id="rIdFont1"/></p:embeddedFont>` (và Aptos Bold).
4. `[Content_Types].xml`: thêm `<Default Extension="fntdata" ContentType="application/x-fontdata"/>`.
5. Ghi lại zip: đọc toàn bộ entry cũ `z.infolist()`, ghi entry cũ giữ nguyên nội dung + thêm phần
   font mới; **tạo temp file bằng `tempfile.mkstemp(dir=cùng_thư_mục)` rồi `os.close(fd)` ngay**
   (trên Windows nếu để handle mở sẽ không ghi/đọc được), sau đó `os.replace(tmp, pptx)`.

Vì sao cần: máy không cài Aptos (hoặc LibreOffice) sẽ fallback sang font khác → wrap dòng và
line-height đổi, bảng lệch. Embedded font giúp LibreOffice render PDF dùng đúng `Aptos`
(font list có dạng `BAAAAA+Aptos`).

## 7. Kiểm tra tự động sau export

```python
check = check_pptx_structure(pptx_path, expected_slides=13)
assert check["ok"], check["issues"]
assert len(check["embedded_fonts"]) == 2
```

- Shape không vượt canvas (dung sai 1pt).
- Cover: đúng 1 picture nền, text `DAN-D FOODS / DOAU` & `Monthly Exco Report` xuất hiện đúng 1 lần, ≥3 chip KPI.
- Test `test_exco_pptx_export.py` còn kiểm tra: slide 4–13 có 2 picture (logo + chart), slide có bảng
  phải có native table, và XML có `embedTrueTypeFonts`/`embeddedFontLst`/rels/content-type.

## 8. Khi thêm/bớt slide (ví dụ 15 → 13)

Checklist cập nhật đồng bộ:
1. `TOTAL_SLIDES` + danh sách `slides` trong `generate_exco_report.py`.
2. Builder slide mới/bỏ builder + CSS vars `SLIDE_STYLE_VARS` + TOC entries + layout rows.
3. `run.py`: expected_slides, message; `exco_visual_review.py`: `CONTROL_SLIDES`, `CHART_HEIGHT_SLIDES`, default `expected_slides`.
4. Tests: `test_exco_chart_assets.py`, `test_exco_html_cleanup.py`, `test_exco_visual_review.py`, `test_exco_pptx_export.py`.
5. Xóa PNG stale (`rendered_pages/exco_slide_14/15.png`) rồi regenerate + kiểm tra review.
6. README, plan, và các note trong `reporting-hub` cập nhật theo.
