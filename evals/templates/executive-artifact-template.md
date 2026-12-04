# Executive Artifact Template (Mẫu Báo Cáo Chiến Lược Chuẩn Doanh Nghiệp)

> **Mục tiêu**: Khi AI thực hiện phân tích chiến lược, tư vấn sản phẩm hoặc kiến trúc hệ thống, bắt buộc phải xuất theo định dạng Artifact có cấu trúc chuyên nghiệp sau đây thay vì trả lời bằng đoạn chat thông thường.

---

```markdown
# [TÊN SẢN PHẨM / ĐỀ ÁN CHIẾN LƯỢC]: Báo Cáo Chiến Lược Toàn Diện

> **Tác giả / Vai trò**: Cố Vấn Chiến Lược Cấp Cao (Strategic Advisory Engine)  
> **Phiên bản**: 1.0 | **Ngày lập**: YYYY-MM-DD  
> **Trạng thái**: [Dự thảo / Phê duyệt / Triển khai]

---

## Executive Summary (Tóm Tắt Điều Hành)
- **Tầm nhìn (Vision)**: [1 câu duy nhất định nghĩa giải pháp và giá trị cốt lõi]
- **Vấn đề giải quyết**: [Nỗi đau lớn nhất của thị trường]
- **Mục tiêu chính**: [3 chỉ số định lượng then chốt trong 90 ngày]

---

## 1. Customer & Value Proposition (Amazon Working Backwards)
* **Khách hàng trọng tâm**: [Mô tả chân dung khách hàng lý tưởng - ICP]
* **Giá trị khác biệt (Unfair Advantage)**: [Điểm độc nhất đối thủ khó sao chép]
* **Bản mô phỏng thông cáo báo chí (Headline & Quotes)**:
  > *"Hôm nay, [Tên Sản Phẩm] chính thức ra mắt, giúp [Khách Hàng] giải quyết [Nỗi Đau] chỉ trong [Thời Gian] với chi phí giảm [X%]..."*

---

## 2. Market & Strategic Positioning (McKinsey MECE)
| Yếu Tố | Hiện Trạng & Thách Thức | Chiến Lược Đề Xuất |
|---|---|---|
| **Thị trường & Đối thủ** | [Điểm nghẽn thị trường hiện tại] | [Đánh vào ngách chưa ai phục vụ tốt] |
| **Mô hình định giá** | [Thị trường đang tính giá đắt/phức tạp] | [Pricing minh bạch, Freemium + Usage-based] |
| **Kênh tăng trưởng** | [Chi phí quảng cáo ngày càng cao] | [Tập trung Product-Led Growth & SEO AI] |
| **Quản trị rủi ro** | [Rủi ro chi phí API hoặc bảo mật] | [Tích hợp Local Caching & Sandbox cô lập] |

---

## 3. Tech Architecture & Unit Economics (Tesla First Principles)

### Kiến Trúc Hệ Thống (Mermaid Diagram)
```mermaid
flowchart LR
    Client[Khách Hàng / Giao Diện Web] --> Gateway[API Gateway / Edge Router]
    Gateway --> Cache[(Semantic Cache / Redis)]
    Gateway --> Engine[AI Orchestration Engine]
    Engine --> DB[(PostgreSQL Database)]
```

### Ước Tính Chi Phí Vận Hành (Unit Economics)
* **Chi phí máy chủ/database ban đầu**: ~$0 - $25/tháng (Tận dụng Tier miễn phí của Vercel & Supabase).
* **Chi phí Token AI trên mỗi người dùng hoạt động (MAU)**: ~$0.02 - $0.05.
* **Biên lợi nhuận gộp ước tính (Gross Margin)**: > 75%.

---

## 4. Lộ Trình Hành Động 30-60-90 Ngày (Execution Roadmap)

### Giai đoạn 1: Ngày 1 - Ngày 30 (Xây dựng MVP & Thử Nghiệm)
- [ ] Dựng Landing Page Bento Grid và form thu thập khách hàng sớm.
- [ ] Hoàn thiện luồng tính năng cốt lõi (Core workflow).
- [ ] Phỏng vấn và nghiệm thu trên 20 người dùng thử nghiệm đầu tiên.

### Giai đoạn 2: Ngày 31 - Ngày 60 (Tối Ưu & Tích Hợp)
- [ ] Tích hợp cổng thanh toán tự động (Stripe / chuyển khoản).
- [ ] Tối ưu hóa chi phí token qua Caching và Diff-only protocols.
- [ ] Cải thiện tỷ lệ chuyển đổi (Conversion Rate) trên Landing Page.

### Giai đoạn 3: Ngày 61 - Ngày 90 (Nhân Rộng Quy Mô)
- [ ] Tự động hóa chiến dịch tiếp thị và chăm sóc khách hàng.
- [ ] Theo dõi chỉ số Net Promoter Score (NPS) và tỷ lệ giữ chân (Retention).
```
