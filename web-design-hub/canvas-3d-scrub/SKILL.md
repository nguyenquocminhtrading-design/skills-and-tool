---
name: canvas-3d-scrub
description: Workflow dựng animation 3D sản phẩm tương tác xoay 360° và tách lớp (exploded view) bằng Blender headless xuất chuỗi WebP sequence, hiển thị trên Canvas React/Next.js điều khiển bằng cuộn trang và thanh kéo chạm. 100% mã nguồn mở, không tốn phí bản quyền hay AI video credit.
---

# 3D Product Canvas Scrub Workflow (Blender → WebP Sequence)

> **Mục tiêu**: Thay thế thẻ `<video>` hoặc embed nặng nề bằng chuỗi khung hình WebP được vẽ trên thẻ `<canvas>`.  
> Người xem có thể cuộn chuột (scroll scrub) hoặc kéo thanh trượt (slider touch scrub) để điều khiển tiến trình chuyển động xoay 360 độ hoặc tách lớp sản phẩm.  
> **Ưu điểm**: Mượt mà trên cả Safari/iOS, không lag giật khi tua ngược, không tốn credit video AI, hoàn toàn miễn phí nhờ Blender Cycles.

---

## 🛠️ BƯỚC 1: Cài đặt Blender Portable (Zero-Cost & Không cần cài đặt)

1. Tải bản Blender Portable (zip) chính thức cho Windows tại: [Blender Download](https://www.blender.org/download/).
2. Giải nén vào thư mục công cụ cục bộ (ví dụ: `C:\tools\blender-portable\`).
3. Lệnh chạy headless qua CLI:
   ```bash
   blender -b -P scripts/render_blender_pad.py
   ```
   *(Tự động chạy ngầm, không mở giao diện GUI, thích hợp tự động hóa qua script).*

---

## 🎬 BƯỚC 2: Script Render Python Headless (`bpy`)

Quy chuẩn 60 khung hình WebP (1080×1080):
- **Khung 1–30**: Xoay sản phẩm 360° quanh trục Z.
- **Khung 31–60**: Tách lớp (Exploded view) thành các thành phần hình học/cấu tạo, di chuyển theo trục Y hoặc Z.
- **Render Engine**: Cycles (chạy được trên cả CPU nếu máy không có GPU CUDA), bật Denoiser (OpenImageDenoise).
- **Định dạng xuất**: WebP trực tiếp từ Blender API:
  ```python
  scene.render.image_settings.file_format = 'WEBP'
  scene.render.image_settings.quality = 90
  scene.render.resolution_x = 1080
  scene.render.resolution_y = 1080
  ```
- *Xem file template đính kèm:* `template-render-script.py`.

---

## 💻 BƯỚC 3: Kiến trúc Frontend Canvas Viewer (React / Next.js)

Dùng thẻ `<canvas>` kết hợp `requestAnimationFrame`:

### 1. Chiến lược Nạp Frame Thông Minh (Smart Buffering)
1. **Lần đầu tải**: Nạp `frame_001.webp` làm poster tĩnh hiển thị ngay lập tức (zero LCP penalty).
2. **Khi chạm vùng nhìn (`IntersectionObserver`)**: Kích hoạt nạp các frame lân cận quanh vị trí hiện tại.
3. **Khi rảnh rỗi (`requestIdleCallback`)**: Tải dần toàn bộ 60 frames vào bộ nhớ cache RAM.
4. **Giữ frame gần nhất**: Nếu frame mục tiêu đang tải dở, giữ nguyên frame trước đó đã vẽ để canvas **không bao giờ bị nháy trắng**.

### 2. Tương tác đa nền tảng
- **Desktop**: Ghim vùng Canvas (`position: sticky`) và scrub theo tỷ lệ cuộn của section cha.
- **Mobile / Touch**: Giữ cuộn trang tự nhiên, cung cấp thanh kéo cảm ứng `<input type="range" min="1" max="60">` để lướt bằng ngón tay.
- **Bàn phím**: Hỗ trợ phím mũi tên `←` / `→` tăng/giảm frame phục vụ khả năng tiếp cận (Accessibility).
- **Reduced Motion**: Nếu người dùng bật `prefers-reduced-motion: reduce`, hủy bỏ scroll-pin, chỉ hiển thị poster tĩnh hoặc cho phép bấm chuyển đổi đơn giản.

---

## ⚖️ BƯỚC 4: Quy chuẩn Pháp lý & Nhãn Chú thích

- Nếu dựng mô hình dựa trên ảnh tham chiếu concept mà chưa có bản vẽ CAD chính thức từ nhà sản xuất, **BẮT BUỘC** hiển thị chú thích minh bạch:
  > *"Minh họa concept, không mô tả cấu tạo chính thức của sản phẩm."*
- Tuyệt đối không tự ý khẳng định các thông số kỹ thuật (như "8 lớp phân hủy sinh học", "khí động học") nếu chưa có tài liệu kiểm định phê duyệt.

---

## ✅ BƯỚC 5: Checklist Nghiệm thu

- [ ] Đủ 60 file `frame_001.webp` đến `frame_060.webp` trong thư mục `public/frames/`.
- [ ] Kích thước đúng 1080×1080, dung lượng mỗi frame tối ưu (< 80KB/frame).
- [ ] Tua tiến và tua lùi đều mượt, không có hiện tượng drop frame hay nháy trắng.
- [ ] Hoạt động trơn tru trên cả Chrome Desktop, Safari iOS và Chrome Android.
- [ ] Không có lỗi console rò rỉ bộ nhớ (memory leak) khi chuyển qua trang khác.
