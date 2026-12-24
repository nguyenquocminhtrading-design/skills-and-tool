---
name: plotly-chart-export
description: Use chart specs embedded in HTML (data-chart-spec) to export editable inline SVG assets and render high-DPI Plotly PNG charts (Kaleido scale=3) sized to the DOM box for native PPTX embedding.
---

# Plotly Chart Export (Inline SVG + PNG for PPTX)

> **Date:** 2026-12-24 · **Status:** active · **Scope:** column / bar / waterfall charts · **Source:** DOAU `src/report/plotly_charts.py`, `src/report/exco_charts.py`, `src/report/chart_assets.py`

## 1. Khi nào dùng

- HTML deck đã có chart inline SVG và cần **PNG độ phân giải cao** để nhúng vào PPTX.
- Cần xuất **SVG rời editable** từ HTML.
- Chart bị cắt nhãn, thiếu trục, kích thước lệch khung khi chuyển sang PPTX.

## 2. Kiến trúc "một spec — hai đầu ra"

```text
chart spec (dict) ──┬──> inline SVG trong HTML  (sắc nét trên browser, export SVG rời)
                    └──> Plotly PNG (Kaleido scale=3) → nhúng vào PPTX đúng kích thước box
```

- Spec được nhúng trong attribute `data-chart-spec="<JSON escaped>"` trên thẻ `<svg>`.
- `chart_assets.export_inline_chart_svgs(html, out_dir)` tách từng `<svg>...</svg>` thành file rời
  `<html-stem>_chart_NN.svg`, chuẩn hóa `xmlns`, `width`, `height` theo `viewBox`.
- `plotly_charts.render_plotly_chart(spec, out, width_px, height_px, scale=3)` vẽ lại bằng Plotly
  đúng kích thước box DOM (px) của chart trên slide rồi lưu PNG.

## 3. Các bước thực thi

1. **Sinh spec** trong module chart (không viết tay JSON rời):
   - Trường chuẩn: `title`, `kind` (`column` | `bar` | `waterfall`), `categories`, `series` (mỗi series:
     `name`, `values`, `color`, `point_labels`), `value_format`, tùy chọn `legend`, `footnote`,
     `show_data_labels`, `reverse_categories`, `category_colors`.
   - Waterfall dùng `steps`: `label`, `value`, `display`, `type` (`delta`/`total`), `start`, `end`.
2. **Trong HTML**: render inline SVG + gắn `data-chart-spec` (JSON đã escape) cùng chart.
3. **Xuất SVG rời** (editable cho designer):
   ```python
   from src.report.chart_assets import export_inline_chart_svgs
   files = export_inline_chart_svgs(html_path, chart_assets_dir)
   ```
4. **Render PNG cho PPTX** ngay lúc export (không dùng ảnh screenshot HTML):
   ```python
   from src.report.plotly_charts import render_plotly_chart
   render_plotly_chart(spec, png_path, width_px=int(round(box_w)), height_px=int(round(box_h)), scale=3)
   ```
   - Naming: `plotly_charts/slide_NN_<kind>_<index>.png`.
   - Kích thước truyền vào = kích thước box chart thực tế trên DOM (px), không tự đoán.
5. **Kiểm tra**: đếm spec = đếm PNG = đếm SVG; JSON parse được; PNG mở được, đúng tỷ lệ box.

## 4. Quy tắc hiển thị (mặc định)

- Font: `"Aptos, Segoe UI, Arial, sans-serif"`; scale font theo bề rộng: `k = clamp(width_px / 720, 1.0, 1.45)`.
- Nền trong suốt (`paper_bgcolor` / `plot_bgcolor` = `rgba(0,0,0,0)`) để hòa vào card.
- Bar/column: label `outside`, `cliponaxis=False`; waterfall label `outside`, connector nét chấm.
- Trục Y/X có đường line + tick rõ ràng; grid chỉ ngang, màu nhạt; trục X của column không grid.
- Headroom: column cộng ~14% trên + 10% dưới nếu âm; bar nhân 1.3; waterfall dùng helper `nice_axis`/`waterfall_bounds`.
- Multi-series: legend ngang phía trên, chỉ hiện khi cần (`legend` hoặc >1 series).
- Value format: `$`, `K`/`M` lấy từ `value_format`; nhãn đã format sẵn ở `point_labels`/`display` để tránh lệch số.

## 5. Pitfalls

| Triệu chứng | Nguyên nhân | Cách tránh |
| :--- | :--- | :--- |
| Nhãn trên cột bị cắt | Thiếu headroom/`cliponaxis` | Cộng headroom + `cliponaxis=False`, `textposition="outside"` |
| Chart PNG mờ/nhỏ khi vào PPTX | Render thiếu `scale` hoặc kích thước nhỏ hơn box | Truyền đúng `width_px/height_px` của box + `scale=3` |
| Chart bị kéo méo | Tỷ lệ PNG khác tỷ lệ box | Dùng đúng kích thước box DOM cho cả render và đặt ảnh |
| Chữ nhãn chồng nhau ở category dài | Label quá dài | Wrap category (`_wrap_category`) hoặc rút gọn nhãn |
| SVG rời thiếu `width/height` | Chỉ copy `<svg>` thô | Dùng `export_inline_chart_svgs` để chuẩn hóa `xmlns`/`viewBox`/kích thước |
| Số trên chart lệch với bảng | Chart tự format lại từ giá trị thô | Truyền nhãn đã format sẵn (`point_labels`, `display`) từ cùng nguồn |

## 6. Checklist

- [ ] Mỗi chart có `data-chart-spec` JSON hợp lệ; kind nằm trong `column|bar|waterfall`.
- [ ] PNG xuất đúng `plotly_charts/slide_NN_<kind>_<n>.png`, `scale=3`, đúng tỷ lệ box.
- [ ] SVG rời đúng `chart_assets/*_chart_NN.svg`, có `viewBox` + `xmlns`.
- [ ] Không cắt nhãn, không đè legend/axis; grid/font/màu đúng chuẩn chart.
- [ ] Số trên chart khớp số trong bảng/title.

## 7. Nguồn tham chiếu

- DOAU: `src/report/plotly_charts.py`, `src/report/exco_charts.py`, `src/report/chart_assets.py`, `src/report/tests/test_plotly_charts.py`, `test_exco_chart_assets.py`.
- Chuẩn chung: [`web-design-hub/chart-design-standard/SKILL.md`](../../web-design-hub/chart-design-standard/SKILL.md).
- Học chi tiết: [`NOTES.md`](./NOTES.md).
