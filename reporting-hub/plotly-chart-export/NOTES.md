# Notes — Chart Plotly: từ `data-chart-spec` đến SVG + PNG

> **Ngày:** 2026-12-24 · **Skill:** [`SKILL.md`](./SKILL.md) · **Nguồn:** `src/report/plotly_charts.py`, `exco_charts.py`, `chart_assets.py` (DOAU)

## 1. Vì sao cần "một spec — hai đầu ra"?

- **Inline SVG** trong HTML: sắc nét, đúng ngay khi mở trình duyệt; xuất rời thành file `.svg` editable.
- **PNG từ Plotly**: PPTX không render SVG động tốt như HTML, nên cần ảnh PNG độ phân giải cao
  (`scale=3`) đúng kích thước vùng chart để nhúng vào slide.

Cả hai đều sinh từ **cùng một dict spec** gắn trên `<svg data-chart-spec="...">` → tránh lệch số
giữa HTML và PPTX.

```text
spec (JSON) ──> SVG inline (browser/HTML) ──> export SVG rời
     └────────> Plotly + Kaleido (scale=3) ──> plotly_charts/slide_NN_kind_n.png → PPTX
```

## 2. Spec trông như thế nào (ví dụ tối giản)

```json
{
  "title": "Revenue by Month",
  "kind": "column",
  "categories": ["Jan", "Feb", "Mar"],
  "series": [{"name": "Revenue", "values": [100, 120, 140], "color": "#2B5B84",
              "point_labels": ["$100K", "$120K", "$140K"]}],
  "value_format": "$#,##0,\"K\"",
  "show_data_labels": true
}
```

- `kind`: `column` (dọc) | `bar` (ngang) | `waterfall` (cầu nối tăng/giảm).
- `waterfall` dùng `steps` [{`label`, `value`, `display`, `type`, `start`, `end`}].
- Nên truyền **nhãn đã format sẵn** (`point_labels`, `display`) để số trên chart khớp bảng/title.

## 3. Quy tắc thẩm mỹ & chống clip

- Font `"Aptos, Segoe UI, Arial, sans-serif"`; scale theo bề rộng: `k = clamp(width_px / 720, 1.0, 1.45)`
  (chart rộng hơn → chữ lớn hơn vừa tỉ lệ).
- Nền trong suốt (`paper_bgcolor`, `plot_bgcolor` = `rgba(0,0,0,0)`) để card trắng của PPTX lộ ra.
- Label `textposition="outside"`, `cliponaxis=False`.
- **Headroom** tránh label chạm mép trên:
  - Column: `raw_hi = y_max + span * 0.14`; nếu có giá trị âm cộng thêm `-span * 0.10`.
  - Bar ngang: `lo, hi = nice_axis(0, max_v * 1.30, 4)` (hoặc scale 1.25/1.3 nếu có số âm).
  - Waterfall: `waterfall_bounds(points)` + `nice_axis`.
- Grid: chỉ ngang, màu nhạt; trục X của column không grid; đường trục rõ (`showline`).
- Multi-series: legend ngang trên cùng; chỉ bật khi thực sự nhiều series.
- Waterfall: `increasing=GREEN`, `decreasing=RED`, `totals=NAVY`, connector nét chấm.

## 4. Xuất file

```python
# 1) SVG rời từ HTML
from src.report.chart_assets import export_inline_chart_svgs
files = export_inline_chart_svgs(html_path, charts_svg_dir)

# 2) PNG cho PPTX (kích thước lấy từ box DOM thực tế)
from src.report.plotly_charts import render_plotly_chart
render_plotly_chart(spec, png_path, width_px=int(round(w)), height_px=int(round(h)), scale=3)
```

- Với box ~700×340 px, `scale=3` cho ảnh 2100×1020 px — đủ nét khi in/trình chiếu.
- Khi đặt ảnh vào PPTX, dùng đúng box `(x, y, w, h)` để không méo (xem `pptx-native-export`).
- Naming: `plotly_charts/slide_NN_<kind>_<index>.png` (index trong slide, bắt đầu từ 1).

## 5. Lỗi thường gặp

| Lỗi | Nguyên nhân | Cách sửa |
| :--- | :--- | :--- |
| Nhãn cột trên cùng bị cắt | Trục Y không đủ headroom | Tăng headroom (14%+) + `cliponaxis=False` |
| Chart mờ trong PPTX | Render nhỏ hoặc không `scale=3` | Dùng đúng kích thước box + `scale=3` |
| Chart méo | Ảnh có tỉ lệ khác khung chứa | Render đúng `width_px/height_px` của box |
| Chữ trục bị chồng khi category dài | Label dài, không wrap | Wrap category (2 dòng) hoặc tên ngắn |
| SVG rời không mở được | Thiếu `xmlns` / `width` / `height` | Dùng `export_inline_chart_svgs` chuẩn hóa |
| Số chart lệch bảng | Format khác nguồn | Dùng chung formatter/nhãn đã format |

## 6. Liên kết chuẩn thiết kế

- Quy chuẩn màu theo dự án + Color Gate: `web-design-hub/chart-design-standard/SKILL.md`.
- Tương phản/label size tối thiểu: tham khảo cùng skill (label ≥ 14–16pt khi chart xuất bản).
- Nhớ nguyên tắc: màu/nhãn phải đọc được trên slide Exco (khoảng cách người xem xa màn hình).

## 7. Tự kiểm nhanh

- [ ] Vì sao không screenshot chart từ HTML để đưa vào PPTX? → chất lượng phụ thuộc HTML; Plotly PNG chủ động 3×, đồng nhất, tách khỏi layout text.
- [ ] `scale=3` nghĩa là gì? → nhân kích thước pixel render lên 3 lần.
- [ ] Cần cập nhật gì nếu đổi spec format? → cả sinh SVG inline (`exco_charts.py`) + `plotly_charts.py` + test `test_exco_chart_assets.py`/`test_plotly_charts.py`.
