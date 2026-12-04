# Context Pruning Rules (Quy Tắc Thu Gọn Ngữ Cảnh)

> **Mục tiêu**: Giảm thiểu lượng Input Token khi Agent nạp tài liệu vào context, giải quyết triệt để hiện tượng "Lost-in-the-Middle" (AI bị ngợp thông tin nên suy luận kém chính xác).

---

## 🔍 1. Quy Tắc Thu Hẹp Phạm Vi Đọc (File Reading Caps)

1. **Không bao giờ đọc toàn bộ file mã nguồn > 200 dòng** nếu chưa biết chính xác vị trí cần can thiệp.
   - *Thực hành đúng*: Dùng lệnh grep / tìm kiếm chuỗi định danh (Function name, Class name, Error message) để xác định số dòng.
   - *Sau đó*: Dùng `read_file` chỉ đọc trong phạm vi `StartLine = N - 30` đến `EndLine = N + 50` xung quanh vị trí đó.

2. **Cắt tỉa các thư viện và file rác tự động**:
   - Nghiêm cấm đọc nội dung các thư mục: `node_modules/`, `.git/`, `dist/`, `.next/`, `build/`, `package-lock.json`, `yarn.lock`.
   - Nếu cần kiểm tra version của một package, chỉ đọc khối `"dependencies"` trong `package.json` (khoảng 30 dòng).

---

## ✂️ 2. Quy Tắc Đọc Tài Liệu Lớn (Catalog Pruning)

1. **Sử dụng Index 2 cấp (Two-Tier Lookup)**:
   - Khi cần tra cứu kỹ năng từ `awesome-agent-skills` hoặc `100_github_repos`:
     * **Cấp 1**: Đọc file rút gọn `skills-index-summary.json` (~2KB) để lấy ID hoặc tên thư mục chính xác.
     * **Cấp 2**: Chỉ mở đúng file `SKILL.md` hoặc section tương ứng của kỹ năng đó.
   - **Tuyệt đối không** nạp cả file README hàng chục nghìn dòng vào context nếu chỉ cần 1 phương pháp luận.

---

## 💬 3. Quy Tắc Quản Lý Lịch Sử Hội Thoại (Rolling Context)

1. **Tóm tắt sau 10 lượt trao đổi (Rolling Summary)**:
   - Khi cuộc trò chuyện kéo dài quá 10 turns, Agent chủ động tóm tắt:
     * *Đã quyết định được gì*: (Tech stack, architectural decisions).
     * *Đã sửa xong file nào*: (List of modified files).
     * *Đang làm dở việc gì*: (Current active task).
   - Xóa bỏ các log output dòng lệnh cũ không còn giá trị phân tích.
