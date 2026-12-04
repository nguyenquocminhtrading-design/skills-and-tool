# Vision-to-Code Workflow (Quy Trình Bóc Tách Thiết Kế Sang Mã Nguồn)

> **Mục tiêu**: Chuẩn hóa cách AI nhìn nhận một hình ảnh giao diện UI (Mockup, Dribbble, Figma screenshot, Site đối thủ) và chuyển thể thành mã nguồn React/Tailwind sạch, chuẩn pixel, chuẩn accessibility và không bị "AI slop" (màu mè sến sẩm).

---

## 📸 Quy Trình 4 Bước Bắt Buộc Khi Nhận Ảnh Mockup

```mermaid
flowchart LR
    A[Ảnh Mockup / Figma] --> B[Bước 1: Bóc Tách Visual Tokens]
    B --> C[Bước 2: Cây Phân Cấp Atomic]
    C --> D[Bước 3: Dựng Layout Grid/Flex]
    D --> E[Bước 4: Motion & Micro-interactions]
```

### Bước 1: Visual Token Deconstruction (Bóc Tách Thông Số Thị Giác)
Trước khi viết mã JSX, AI phải liệt kê 4 nhóm thông số ra giấy nháp:
1. **Typography Scale**:
   - Tiêu đề chính (H1): font-size (~48px-64px), font-weight (700/800), tracking (tight / -0.02em).
   - Phụ đề (Subhead): font-size (~18px-20px), text-muted-foreground.
   - Body text: font-size (14px-16px), line-height (1.6).
2. **Spacing Grid**:
   - Xác định hệ số padding/gap: luôn là bội số của 4px hoặc 8px (`p-4`, `p-6`, `p-8`, `gap-6`).
3. **Color Palette Hex**:
   - `background`: Màu nền chính (Dark: `#09090b` hoặc Light: `#ffffff`).
   - `card-bg`: Màu nền thẻ bài (`#18181b` hoặc `#f4f4f5`).
   - `primary`: Màu nhấn (Accent color).
   - `border`: Màu đường viền mảnh (`rgba(255,255,255,0.1)`).
4. **Border Radius**: Xác định độ bo tròn góc (`rounded-xl` ~12px hoặc `rounded-2xl` ~16px).

---

### Bước 2: Atomic Component Breakdown (Cây Phân Cấp Thành Phần)
Bóc tách giao diện thành các thành phần có thể tái sử dụng:
* **Atoms**: `Badge`, `Button`, `Avatar`, `Input`, `Heading`.
* **Molecules**: `MetricCard`, `UserReviewItem`, `SearchInputWithIcon`.
* **Organisms**: `BentoSection`, `HeroBanner`, `PricingMatrix`, `GlobalNav`.

---

### Bước 3: Layout & Responsive Structure
* Sử dụng CSS Grid hiện đại (`grid grid-cols-1 md:grid-cols-3 gap-6`).
* Mobile-First: Mặc định hiển thị 1 cột, lên tablet `md:` hiển thị 2 cột, lên desktop `lg:` hoặc `xl:` hiển thị đầy đủ layout.
* Kiểm tra `overflow-x-hidden` trên container chính để chống vỡ màn hình mobile.

---

### Bước 4: Motion & Micro-interactions
* **Hover State**: Tăng nhẹ độ sáng hoặc nâng thẻ lên (`hover:-translate-y-1 hover:shadow-xl transition-all duration-300`).
* **Border Glow**: Viền phát sáng nhẹ khi hover (`hover:border-primary/50`).
* **Active State**: Nút bấm lún nhẹ (`active:scale-95`).
