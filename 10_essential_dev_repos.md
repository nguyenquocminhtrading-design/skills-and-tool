# 10 Repositories Tiêu Biểu Cho Mọi Developer (Essential Developer Repositories)

Tài liệu này phân tích chi tiết **10 công cụ nguồn mở cốt lõi** mà bất kỳ lập trình viên nào cũng nên trang bị. Được tuyển chọn theo các tiêu chí: độc lập ngôn ngữ (language-agnostic), tối ưu năng suất hàng ngày, độ tin cậy cao (>10k stars) và bổ khuyết hoàn hảo cho hệ thống AI Agent Hub hiện có.

---

## MỤC LỤC
1. [lazygit — Git Terminal UI Thần Tốc](#1-lazygit)
2. [hoppscotch — Nền Tảng API Testing Mã Nguồn Mở](#2-hoppscotch)
3. [jq — Bộ Xử Lý & Truy Vấn JSON Cho Command Line](#3-jq)
4. [fzf — Công Cụ Tìm Kiếm Mờ (Fuzzy Finder)](#4-fzf)
5. [biome — Toolchain Linter & Formatter Rust Siêu Tốc](#5-biome)
6. [act — Chạy & Debug GitHub Actions Ngay Tại Local](#6-act)
7. [mitmproxy — Bắt & Phân Tích Traffic HTTP/HTTPS Tương Tác](#7-mitmproxy)
8. [tldr-pages — Tra Cứu Lệnh Terminal Thực Chiến](#8-tldr-pages)
9. [ripgrep — Tìm Kiếm Nội Dung Mã Nguồn Nhanh Nhất](#9-ripgrep)
10. [commitizen — Chuẩn Hóa Commit Message & Tự Động Hóa Changelog](#10-commitizen)

---

### 1. [lazygit](https://github.com/jesseduffield/lazygit)
* **Repo**: `jesseduffield/lazygit` (55k+ ⭐)
* **Mô tả cốt lõi**: Giao diện dòng lệnh (TUI - Terminal User Interface) cho Git được viết bằng Go, biến các thao tác Git phức tạp thành các phím bấm trực quan.
* **Tính năng nổi bật**:
  - Stage/unstage từng dòng hoặc từng khối code (hunk staging) cực nhanh bằng phím cách.
  - Interactive rebase trực quan: đổi vị trí commit, squash, reword chỉ bằng vài phím tắt không lo xung đột.
  - Quản lý stash, branch và merge conflict với giao diện 2 cửa sổ trực tiếp trong terminal.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Hỗ trợ lập trình viên review nhanh các thay đổi trước khi chạy quy trình `evals/checklists/code-quality.md`.
  - Giúp quản lý Git an toàn tuyệt đối, tránh vi phạm các quy tắc trong `guardrails/hard-stops.md` (như lỡ tay push force).
* **Cài đặt nhanh**:
  - Windows: `winget install jesseduffield.lazygit` hoặc `scoop install lazygit`

---

### 2. [hoppscotch](https://github.com/hoppscotch/hoppscotch)
* **Repo**: `hoppscotch/hoppscotch` (65k+ ⭐)
* **Mô tả cốt lõi**: Hệ sinh thái phát triển và kiểm thử API mã nguồn mở, nhẹ hơn Postman gấp nhiều lần, chạy trực tiếp trên nền tảng web hoặc self-hosted.
* **Tính năng nổi bật**:
  - Hỗ trợ toàn diện REST, GraphQL, WebSocket, Server-Sent Events (SSE) và Socket.IO.
  - Hoạt động mượt mà không yêu cầu đăng nhập bắt buộc, không gửi telemetry nhạy cảm.
  - Hỗ trợ CLI (`@hoppscotch/cli`) để tích hợp kiểm thử tự động vào CI/CD pipeline.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Kiểm thử nhanh các endpoint API được thiết kế từ `prompt-library/tasks/api-design.md`.
  - Bắt gói và xác thực các phản hồi SSE streaming từ các model AI / LLM gateway.
* **Cài đặt nhanh**:
  - Web: Sử dụng trực tiếp tại [hoppscotch.io](https://hoppscotch.io) hoặc CLI: `npm install -g @hoppscotch/cli`

---

### 3. [jq](https://github.com/jqlang/jq)
* **Repo**: `jqlang/jq` (29k+ ⭐)
* **Mô tả cốt lõi**: Bộ xử lý JSON dòng lệnh siêu nhẹ và linh hoạt, được ví như `sed` / `awk` dành riêng cho dữ liệu JSON.
* **Tính năng nổi bật**:
  - Định dạng (pretty-print), lọc, bóc tách và biến đổi cấu trúc JSON phức tạp chỉ bằng 1 dòng lệnh.
  - Kết hợp hoàn hảo với đường ống Unix pipeline: `curl ... | jq '.data[] | {id, title}'`.
  - Hỗ trợ tính toán, gom nhóm (group_by), ánh xạ (map) và xử lý mảng sâu.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Trích xuất dữ liệu nhanh từ các file cấu hình của Hub (`mcp-registry/registry.json`, `hub-router.json`).
  - Lọc và kiểm tra output JSON từ các MCP server hoặc API responses mà không cần mở trình duyệt.
* **Cài đặt nhanh**:
  - Windows: `winget install jqlang.jq` hoặc `choco install jq`

---

### 4. [fzf](https://github.com/junegunn/fzf)
* **Repo**: `junegunn/fzf` (64k+ ⭐)
* **Mô tả cốt lõi**: Công cụ tìm kiếm mờ (fuzzy finder) mục đích chung cho terminal, viết bằng Go, hoạt động với tốc độ tức thì.
* **Tính năng nổi bật**:
  - Tìm kiếm tương tác với cửa sổ xem trước (preview window) cho nội dung file, commit git, hoặc danh sách tiến trình.
  - Tích hợp sâu vào Shell: `Ctrl+R` để tìm lại lịch sử lệnh thông minh, `Ctrl+T` để chèn đường dẫn file nhanh.
  - Không có độ trễ ngay cả khi tìm kiếm trong kho mã nguồn hàng triệu dòng.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Giúp lập trình viên di chuyển và mở nhanh các tài liệu hướng dẫn trong 16 tầng của Hub.
  - Tương thích tốt khi tìm kiếm ngữ cảnh mã nguồn cục bộ.
* **Cài đặt nhanh**:
  - Windows: `winget install junegunn.fzf` hoặc `scoop install fzf`

---

### 5. [biome](https://github.com/biomejs/biome)
* **Repo**: `biomejs/biome` (15k+ ⭐)
* **Mô tả cốt lõi**: Toolchain all-in-one thế hệ mới dành cho web (JS, TS, JSX, JSON, CSS), thay thế đồng thời cả ESLint và Prettier với hiệu năng gấp 25-97 lần nhờ viết bằng Rust.
* **Tính năng nổi bật**:
  - Định dạng và kiểm tra lỗi mã nguồn (Linting + Formatting) với chỉ duy nhất 1 file cấu hình `biome.json`.
  - Hỗ trợ tự động sửa lỗi (Safe Fixes) và cảnh báo chất lượng code theo thời gian thực.
  - Chuẩn đoán lỗi cực kỳ rõ ràng, trực quan, hỗ trợ IDE mượt mà không bị giật lag.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Tự động kiểm tra chất lượng code AI sinh ra trước khi chạy `evals/checklists/code-quality.md`.
  - Tiết kiệm thời gian và loại bỏ hàng tá dependencies nặng nề của ESLint/Prettier theo đúng tinh thần `ponytail`.
* **Cài đặt nhanh**:
  - Project: `npm install --save-dev --save-exact @biomejs/biome`
  - CLI: `npx @biomejs/biome init`

---

### 6. [act](https://github.com/nektos/act)
* **Repo**: `nektos/act` (56k+ ⭐)
* **Mô tả cốt lõi**: Công cụ cho phép chạy và kiểm thử các pipeline GitHub Actions trực tiếp trên máy cục bộ bằng Docker.
* **Tính năng nổi bật**:
  - Đọc các file `.github/workflows/*.yml` và giả lập môi trường runner chính xác như GitHub.
  - Hỗ trợ truyền biến môi trường, secrets và artifacts để debug từng bước mà không cần commit mã giả.
  - Giảm thiểu hoàn toàn chu kỳ "commit test CI ➔ đợi 5 phút ➔ thấy lỗi ➔ sửa ➔ commit lại".
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Hỗ trợ persona `agent-personas/devops-sre.md` kiểm tra tính đúng đắn của pipeline CI/CD trước khi xuất mã.
  - Ngăn ngừa việc push commit rác lên remote repository.
* **Cài đặt nhanh**:
  - Windows: `winget install nektos.act` hoặc `choco install act-cli`

---

### 7. [mitmproxy](https://github.com/mitmproxy/mitmproxy)
* **Repo**: `mitmproxy/mitmproxy` (36k+ ⭐)
* **Mô tả cốt lõi**: Proxy tương tác trung gian (Man-in-the-middle proxy) cho HTTP/1, HTTP/2 và WebSocket, viết bằng Python.
* **Tính năng nổi bật**:
  - Chặn đứng, xem xét, chỉnh sửa và gửi lại (replay) các HTTP/HTTPS request và response theo thời gian thực.
  - Giao diện web trực quan (`mitmweb`) hoặc giao diện console mạnh mẽ (`mitmproxy`).
  - Hỗ trợ viết script bằng Python để tự động chỉnh sửa payload hoặc giả lập phản hồi của máy chủ.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Debug và kiểm tra dữ liệu thực tế truyền giữa ứng dụng và các MCP servers.
  - Giám sát các gói tin payload gửi lên các API AI để kiểm tra rò rỉ token hoặc dữ liệu PII theo `guardrails/data-safety.md`.
* **Cài đặt nhanh**:
  - Windows: `winget install mitmproxy.mitmproxy` hoặc `pip install mitmproxy`

---

### 8. [tldr-pages](https://github.com/tldr-pages/tldr)
* **Repo**: `tldr-pages/tldr` (50k+ ⭐)
* **Mô tả cốt lõi**: Bộ cẩm nang câu lệnh rút gọn do cộng đồng duy trì, thay thế các trang `man` dài dòng bằng các ví dụ thực chiến nhất.
* **Tính năng nổi bật**:
  - Cung cấp 5-8 ví dụ thông dụng nhất cho mọi lệnh (`tar`, `ffmpeg`, `docker`, `find`, `git`, v.v.).
  - Tra cứu trong 3 giây, giải thích trực tiếp cờ (flags) làm nhiệm vụ gì.
  - Hỗ trợ đa nền tảng và có thể tra cứu offline.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Cung cấp ngữ cảnh lệnh ngắn gọn cho Agent khi cần gọi các lệnh CLI phức tạp mà không tốn token nạp tài liệu hướng dẫn dài.
* **Cài đặt nhanh**:
  - Windows: `npm install -g tldr` hoặc `winget install tldr`

---

### 9. [ripgrep](https://github.com/BurntSushi/ripgrep)
* **Repo**: `BurntSushi/ripgrep` (48k+ ⭐)
* **Mô tả cốt lõi**: Công cụ tìm kiếm nội dung mã nguồn dòng lệnh (command-line search tool) nhanh nhất thế giới hiện nay, viết bằng Rust.
* **Tính năng nổi bật**:
  - Tự động bỏ qua các file trong `.gitignore`, thư mục ẩn và file nhị phân theo mặc định.
  - Hỗ trợ biểu thức chính quy (Regex), tìm kiếm đa dòng (multiline) và bảng mã Unicode đầy đủ.
  - Tốc độ vượt trội hoàn toàn so với `grep`, `ack` hay `ag`.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Là công cụ xương sống hỗ trợ `cost-optimizer/context-pruning-rules.md`: Agent sử dụng `rg` để khoanh vùng chính xác dòng code cần sửa trước khi nạp vào bộ nhớ, tránh đọc thừa token.
* **Cài đặt nhanh**:
  - Windows: `winget install BurntSushi.ripgrep.MSVC` hoặc `choco install ripgrep`

---

### 10. [commitizen](https://github.com/commitizen/cz-cli)
* **Repo**: `commitizen/cz-cli` (11k+ ⭐)
* **Mô tả cốt lõi**: Công cụ hỗ trợ viết commit message theo quy chuẩn chuẩn mực (Conventional Commits) thông qua giao diện tương tác từng bước.
* **Tính năng nổi bật**:
  - Hướng dẫn chọn loại commit: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`.
  - Tự động định dạng thông điệp commit chuẩn, giúp các công cụ CI/CD tự động phân tích phiên bản (Semantic Versioning) và tự sinh `CHANGELOG.md`.
  - Tích hợp hook kiểm tra tính hợp lệ trước khi cho phép commit.
* **Ứng dụng thực tế & Kết hợp Agent Hub**:
  - Kết hợp chặt chẽ với `guardrails/AGENTS.md` để đảm bảo lịch sử commit sạch sẽ, minh bạch và chuyên nghiệp.
* **Cài đặt nhanh**:
  - Toàn cục: `npm install -g commitizen cz-conventional-changelog`
  - Sử dụng: Thay lệnh `git commit` bằng `git cz`
