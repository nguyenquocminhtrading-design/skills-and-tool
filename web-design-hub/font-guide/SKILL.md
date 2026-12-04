---
name: font-guide
description: Curated free/open-source typography guide for Web UI and Charts (Plotly/Matplotlib) with a "more human", editorial feel, organized into 3 language zones (English-only, Vietnamese-native, Bilingual EN+VI).
---

# Font Guide — "More Human" Typography for Web & Charts

Quy chuẩn chọn font **100% miễn phí (Google Fonts / Open Source)** cho Web UI, Dashboard, và Biểu đồ (Plotly / Matplotlib). Loại bỏ hoàn toàn các font trả phí; ưu tiên cảm giác **tự nhiên ("more human"), có tính biên tập (editorial), và hiển thị số liệu rõ ràng (`tabular-nums`)**.

---

## 1. Vùng 1 — Chỉ dành cho Tiếng Anh (English-Only)
Dùng cho các dự án thuần tiếng Anh, cần chất lượng thẩm mỹ biên tập (editorial) hoặc cá tính mạnh:

| Font | Vai trò khuyên dùng | Ghi chú |
| :--- | :--- | :--- |
| **Instrument Serif** | Hero Heading / Chart Title (Editorial) | Rất "human", sang trọng, mềm mại nhưng **thiếu dấu tiếng Việt**. |
| **Space Grotesk** | Tech / SaaS Display | Hiện đại, góc cạnh nhẹ, hợp sản phẩm AI/DevTools. |
| **Syne** | Creative / Portfolio Heading | Cá tính mạnh cho landing page sáng tạo. |

---

## 2. Vùng 2 — Chuyên dụng cho Tiếng Việt (Vietnamese-Native)
Dùng khi giao diện hoặc báo cáo **100% tiếng Việt**, ưu tiên dấu thanh cân đối và độ dễ đọc cao:

| Font | Vai trò khuyên dùng | Ghi chú |
| :--- | :--- | :--- |
| **Be Vietnam Pro** | Web UI, Dashboard, Chart | Thiết kế riêng cho tiếng Việt, dấu rất gọn và sang. |
| **Readex Pro** | Body text, Slide, Chart | Nét tròn trịa, thân thiện, giảm mỏi mắt khi đọc báo cáo dài. |

---

## 3. Vùng 3 — Song ngữ Anh + Việt (Bilingual EN + VI — Khuyên dùng mặc định)
Hỗ trợ đầy đủ glyph tiếng Việt lẫn tiếng Anh, an toàn tuyệt đối cho cả Web lẫn Chart:

| Nhóm | Font | Vai trò khuyên dùng |
| :--- | :--- | :--- |
| **Sans-serif (Human & Modern)** | **Plus Jakarta Sans** | **Khuyên dùng số 1** cho Web UI & Chart Title/Label — mềm mại, "human" hơn Inter. |
| **Sans-serif (Standard & Bold)** | **Inter** (`Inter Black` cho số/tiêu đề lớn) | Chuẩn mực cho Data Label, KPI card, bảng biểu tài chính. |
| **Sans-serif (Clean)** | **DM Sans** | Gọn gàng, thoáng, rất hợp cho trục (Axis Tick) và Legend của chart. |
| **Serif (Editorial)** | **Newsreader** / **Lora** | Thay thế hoàn hảo cho `Instrument Serif` khi cần viết tiêu đề **có dấu tiếng Việt**. |
| **Monospace (Số liệu)** | **JetBrains Mono** / **IBM Plex Mono** | Dùng cho bảng số liệu tài chính, mã code, hoặc trục số cần thẳng hàng (`tabular-nums`). |

---

## 4. Cặp đôi khuyên dùng nhanh (Quick Pairings)
- **Web / Dashboard Song ngữ (Human & Clean)**: Heading `Plus Jakarta Sans` (Bold) + Body/Chart `Inter` + Số liệu `JetBrains Mono`.
- **Editorial / Báo cáo Tài chính (Sang trọng)**: Heading `Newsreader` (hoặc `Instrument Serif` nếu thuần Anh) + Body/Chart `Be Vietnam Pro` hoặc `Plus Jakarta Sans`.
- **Chart Plotly / Matplotlib**: Luôn ưu tiên `Plus Jakarta Sans` hoặc `Inter` (Bold cho Data Label `14–16pt`), bật `tabular-nums` trên Web/CSS khi hiển thị bảng số.
