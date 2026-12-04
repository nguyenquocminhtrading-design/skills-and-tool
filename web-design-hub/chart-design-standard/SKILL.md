---
name: chart-design-standard
description: Global standard for creating publication-grade charts with Plotly and Matplotlib/Seaborn. Enforces project-level color confirmation (Color Gate), large readable data labels (14-16pt bold), smart number formatting, and clean layout.
---

# Chart Design Standard (Plotly & Matplotlib/Seaborn)

Mọi tác vụ vẽ biểu đồ (chart, plot, graph, data visualization) trong workspace phải tuân thủ quy chuẩn này.

---

## 1. Color Gate (BẮT BUỘC trước khi viết code vẽ)

1. Kiểm tra `agent-memory/projects/<tên-dự-án>/context.md` xem đã có **Color Palette** chưa.
2. **Nếu đã có**: Áp dụng đúng bảng màu đó (`Primary`, `Secondary/Peers`, `Accent/Target`, `Neutral`).
3. **Nếu chưa có**: **DỪNG LẠI và HỎI NGƯỜI DÙNG** trước khi vẽ:
   - Gợi ý 2–3 bảng màu phù hợp domain từ [🎨 Color Palette Templates – UI UX Master Guide.md](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/%F0%9F%8E%A8%20Color%20Palette%20Templates%20%E2%80%93%20UI%20UX%20Master%20Guide.md) (hoặc nhận mã Hex / Brand color từ người dùng).
   - Sau khi người dùng chọn, lưu bảng màu vào `agent-memory/projects/<tên-dự-án>/context.md` để tái sử dụng cho các chart sau.

---

## 2. Quy chuẩn Data Label (Luôn lớn & dễ đọc)

### Typography Hierarchy
| Thành phần | Kích thước (pt) | Trọng lượng | Ghi chú |
| :--- | :--- | :--- | :--- |
| **Chart Title** | `18–22pt` | Bold | Căn trái hoặc giữa, có subtitle nếu cần |
| **Data Label** | `14–16pt` | Bold | **Bắt buộc lớn hơn hoặc bằng Axis Tick** |
| **Axis Tick / Legend** | `12–13pt` | Regular/Medium | Rõ ràng, không xoay chữ quá 45° |

### Định dạng & Chống cắt/chồng chéo
- **Rút gọn số thông minh**: Tự động format `K` (nghìn), `M` (triệu), `B` (tỷ), `%`, giữ 1–2 chữ số thập phân.
- **Vị trí chuẩn**:
  - Bar / Column: `outside` (`textposition="outside"` ở Plotly).
  - Line: `top center` (`textposition="top center"` ở Plotly).
- **Headroom trục Y**: Luôn cộng thêm **+15% đến +20%** vào giới hạn trên của trục Y (`ymax * 1.18`) và bật `constraintext="none"` (Plotly) để data label không bao giờ bị cắt ở mép trên.

---

## 3. Quy chuẩn Layout & Xuất file
- **Gridlines**: Chỉ dùng đường kẻ ngang mờ (`#E0E0E0`), **tắt hoàn toàn đường kẻ dọc**.
- **Nền (Background)**: Trắng sạch (`#FFFFFF`), bỏ viền khung trên và phải (`top/right spines`).
- **Độ phân giải xuất file**:
  - **Plotly**: `scale=3.0` (qua Kaleido, tương đương 300 DPI).
  - **Matplotlib**: `dpi=300`, `bbox_inches="tight"`.

---

## 4. Templates sẵn có
- Plotly: [plotly_template.py](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/chart-design-standard/plotly_template.py)
- Matplotlib / Seaborn: [matplotlib_template.py](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/chart-design-standard/matplotlib_template.py)
