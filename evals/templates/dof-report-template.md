# DOF Corporate Report Template (Dan On Foods / Dan-D Pak)

> **Nguồn chuẩn**: Trích xuất từ mẫu báo cáo chính thức `BAO_CAO_QUY_TRINH_AR_DAN_ON.pdf` (ReportLab PDF Library, font `Segoe UI`).
> **Phạm vi áp dụng**: Mọi báo cáo, tài liệu quy trình, phân tích nghiệp vụ, kế toán/tài chính hoặc đề xuất liên quan đến **DOF / Dan On Foods / Dan-D Pak**.

---

## 1. Hệ Thống Màu Sắc (Color Tokens)

| Vai trò | Tên màu | Hex | RGB | Ứng dụng trong báo cáo |
|---|---|---|---|---|
| **Primary Brand Red** | Dan-D Pak Crimson | `#C8232C` | `200, 35, 44` | Tiêu đề chính trang 1, thanh banner H1 (`1.`, `2.`,...), đường kẻ ngang header trang 1 & trang 2+, mũi tên `↓` trong flowchart |
| **Primary Brand Navy** | Dan-D Pak Navy | `#1A2E6E` | `26, 46, 110` | Phụ đề trang 1, tiêu đề H2 (`1.1`, `1.2`), header bảng dữ liệu, viền & chữ các hộp trong flowchart, chữ running header |
| **Body Text** | Charcoal | `#1F2937` | `31, 41, 55` | Nội dung văn bản chính, bullet points, nội dung ô bảng |
| **Muted Text** | Slate Gray | `#6B7280` | `107, 114, 128` | Running footer, ghi chú phụ, chú thích nguồn tài liệu |
| **Surface / Box** | Light Gray | `#F3F4F6` | `243, 244, 246` | Hộp `MỤC TIÊU & TỔNG QUAN`, hộp `Lưu ý:`, hộp `[GHI CHÚ]` |
| **Table Alt Row** | Ice Gray | `#F8FAFC` | `248, 250, 252` | Hàng xen kẽ (zebra striping) trong bảng |
| **Flowchart Fill** | Soft Blue Tint | `#F4F7FB` | `244, 247, 251` | Nền các bước trong sơ đồ luồng dọc |
| **Border** | Cool Border | `#CBD5E1` | `203, 213, 225` | Viền bảng dữ liệu, viền hộp tóm tắt |
| **Confirmed Bg** | Mint Green | `#EAF7EE` | `234, 247, 238` | Nền hộp `[ĐÃ XÁC NHẬN]` |
| **Confirmed Text** | Forest Green | `#15803D` | `21, 128, 61` | Nhãn `[ĐÃ XÁC NHẬN]` |
| **RACI - R** | Soft Red / Crimson | `#FEE2E2` / `#C8232C` | — | Ô phân công **R** (Thực hiện chính) |
| **RACI - C** | Soft Blue / Navy | `#E0F2FE` / `#1A2E6E` | — | Ô phân công **C** (Phối hợp/tham vấn) |
| **RACI - R/C** | Soft Amber / Amber | `#FEF3C7` / `#B45309` | — | Ô phân công **R/C** |

---

## 2. Hệ Thống Typography (Font `Segoe UI`)

- **Font chính**: `Segoe UI` (`SegoeUI`, `SegoeUI-Bold`, `SegoeUI-Italic`).
- **Fallback (Web/CSS)**: `'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, Helvetica, Arial, sans-serif`.

| Thành phần | Weight | Size | Màu |
|---|---|---|---|
| **Tiêu đề chính (Cover Title)** | Bold | `18–20 pt` | `#C8232C` |
| **Phụ đề (Subtitle)** | Bold | `11–12 pt` | `#1A2E6E` |
| **Metadata (Công ty • Phiên bản • Năm)** | Regular / Bold | `9–9.5 pt` | `#1F2937` |
| **H1 Section Banner** (`1. TỔNG QUAN...`) | Bold (Uppercase, nền `#C8232C`) | `11–12 pt` | `#FFFFFF` |
| **H2 Subsection** (`1.1. Phạm vi công việc`) | Bold | `10.5–11 pt` | `#1A2E6E` |
| **Body Text & Bullets** | Regular | `9.5–10 pt` (line-height `1.45`) | `#1F2937` |
| **Table Header** | Bold (nền `#1A2E6E`) | `9–9.5 pt` | `#FFFFFF` |
| **Table Cell** | Regular | `9 pt` | `#1F2937` |
| **Callout / Note** | Regular / Bold label | `9 pt` | `#1F2937` |
| **Running Header** | Bold | `8.5–9 pt` | `#1A2E6E` |
| **Running Footer** | Regular | `8–8.5 pt` | `#6B7280` |

---

## 3. Cấu Trúc Trang (Page Anatomy)

- **Khổ giấy**: A4 Portrait (`210mm x 297mm`), lề trái/phải ~`18–20mm`.
- **Trang 1 (Cover Header)**:
  - Bên trái: Tiêu đề chính (`#C8232C`), Phụ đề (`#1A2E6E`), dòng Metadata (`Công ty: Dan On Foods / Dan-D Pak • Phiên bản: X.Y • Năm: YYYY`).
  - Bên phải: Logo Dan-D Pak (`[LOGO_DAN_D_PAK_PATH]`).
  - Dưới header: Đường kẻ ngang màu đỏ `#C8232C` (`1.5pt–2pt`).
  - Tiếp theo: Hộp `MỤC TIÊU & TỔNG QUAN` (nền `#F3F4F6`) + Hộp `Quy ước độ tin cậy` (nếu là báo cáo tổng hợp/nghiệp vụ).
- **Trang 2 trở đi (Running Header)**:
  - Logo Dan-D Pak nhỏ bên trái + chữ `DAN-D PAK | <TÊN BÁO CÁO>` bên phải (`#1A2E6E`) + đường kẻ ngang đỏ `#C8232C`.
- **Mọi trang (Running Footer)**:
  - Đường kẻ mảnh `#CBD5E1` phía trên.
  - Trái: `<Tên báo cáo> – Dan On Foods / Dan-D Pak • Bảo mật nội bộ`.
  - Phải: `Trang X / Y`.

---

## 4. Các Thành Phần Chuẩn (Component Templates)

### A. Khung Metadata & Độ Tin Cậy
- Hộp **MỤC TIÊU & TỔNG QUAN** (`#F3F4F6`): gồm `Mục tiêu báo cáo`, `Phạm vi`, `Nguồn dữ liệu`.
- Hộp **Quy ước độ tin cậy**:
  - `[ĐÃ XÁC NHẬN]` (xanh `#15803D`): Nội dung được nêu rõ trong nguồn dữ liệu/transcript.
  - `[GHI CHÚ]` (xám `#1F2937`): Ghi chú diễn giải để người đọc hiểu quy trình.

### B. Sơ Đồ Luồng Dọc (Vertical Flowchart)
- Mỗi bước là 1 hộp chữ nhật bo nhẹ/vuông, nền `#F4F7FB`, viền `#1A2E6E`, chữ in hoa đậm `#1A2E6E` căn giữa.
- Giữa các bước là mũi tên `↓` màu đỏ `#C8232C` căn giữa.

### C. Bảng Dữ Liệu Chuẩn
- Header nền `#1A2E6E`, chữ trắng `#FFFFFF` in đậm.
- Hàng dữ liệu xen kẽ trắng `#FFFFFF` và `#F8FAFC`, viền mảnh `#CBD5E1`.
- Dùng cho: *Các bên liên quan*, *Thông tin cần theo dõi*, *Điểm kiểm soát và rủi ro*, *Thuật ngữ*.

### D. Ma Trận Phân Công Trách Nhiệm (RACI)
- Header nền `#1A2E6E`, chữ trắng.
- Ô giá trị tô màu theo vai trò: `R` (`#FEE2E2` / `#C8232C`), `C` (`#E0F2FE` / `#1A2E6E`), `R/C` (`#FEF3C7` / `#B45309`), `I` hoặc `—` (nền trắng/xám nhạt).
- Kèm dòng chú thích ngay dưới bảng: `Chú thích: R = Thực hiện chính; A = Chịu trách nhiệm cuối cùng; C = Phối hợp/tham vấn; I = Được thông tin.`

---

## 5. Snippets Triển Khai Nhanh (CSS & ReportLab)

### CSS Variables (cho HTML / Web Preview / WeasyPrint)
```css
:root {
  --dof-red: #C8232C;
  --dof-navy: #1A2E6E;
  --dof-text: #1F2937;
  --dof-muted: #6B7280;
  --dof-bg-box: #F3F4F6;
  --dof-bg-alt: #F8FAFC;
  --dof-bg-flow: #F4F7FB;
  --dof-border: #CBD5E1;
  --dof-confirmed-bg: #EAF7EE;
  --dof-confirmed-text: #15803D;
  --dof-font: 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
}
```

### Python ReportLab Palette (cho xuất PDF)
```python
from reportlab.lib import colors

DOF_RED = colors.HexColor("#C8232C")
DOF_NAVY = colors.HexColor("#1A2E6E")
DOF_TEXT = colors.HexColor("#1F2937")
DOF_MUTED = colors.HexColor("#6B7280")
DOF_BG_BOX = colors.HexColor("#F3F4F6")
DOF_BG_ALT = colors.HexColor("#F8FAFC")
DOF_BG_FLOW = colors.HexColor("#F4F7FB")
DOF_BORDER = colors.HexColor("#CBD5E1")
DOF_CONFIRMED_BG = colors.HexColor("#EAF7EE")
DOF_CONFIRMED_TEXT = colors.HexColor("#15803D")
```
