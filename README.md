# 🧠 Agent Intelligence Hub (16-Layer Skill & MCP Hub)

> **Single Source of Truth** cho tất cả Skills, MCP Servers, Agent Personas, Guardrails, Prompts, Orchestration Patterns và Evals.
> Tự động kích hoạt cho **Google Antigravity**, **OpenAI Codex**, và **Claude Code**.

---

## 🧭 Mục lục
1. [Tổng Quan Kiến Trúc 16 Tầng](#-tổng-quan-kiến-trúc-16-tầng)
2. [Chi Tiết Từng Thư Mục: File Nào Làm Gì & Hướng Dẫn AI Như Thế Nào](#-chi-tiết-từng-thư-mục-file-nào-làm-gì--hướng-dẫn-ai-như-thế-nào)
   - [Tầng 1: guardrails/ — Lá Chắn An Toàn](#tầng-1-guardrails--lá-chắn-an-toàn)
   - [Tầng 2: ponytail/ — Triết Lý Chống Phình Code (YAGNI)](#tầng-2-ponytail--triết-lý-chống-phình-code-yagni)
   - [Tầng 3: agent-personas/ — Đóng Vai Chuyên Gia](#tầng-3-agent-personas--đóng-vai-chuyên-gia)
   - [Tầng 4: cost-optimizer/ — Tiết Kiệm Chi Phí & Token](#tầng-4-cost-optimizer--tiết-kiệm-chi-phí--token)
   - [Tầng 5: prompt-library/ — Thư Viện Prompt & Chuỗi Nhiệm Vụ](#tầng-5-prompt-library--thư-viện-prompt--chuỗi-nhiệm-vụ)
   - [Tầng 6: orchestration-patterns/ — Mô Hình Phối Hợp Multi-Agent](#tầng-6-orchestration-patterns--mô-hình-phối-hợp-multi-agent)
   - [Tầng 7: web-design-hub/ — Cỗ Máy Thiết Kế Web](#tầng-7-web-design-hub--cỗ-máy-thiết-kế-web)
   - [Tầng 8: awesome-agent-skills/ — Phương Pháp Luận Chuẩn Quốc Tế](#tầng-8-awesome-agent-skills--phương-pháp-luận-chuẩn-quốc-tế)
   - [Tầng 9: agent-skills/ — Kỹ Năng Lập Trình Frontend & Vercel](#tầng-9-agent-skills--kỹ-năng-lập-trình-frontend--vercel)
   - [Tầng 10: installed-codex-skills/ — Bộ Quy Tắc Cho Codex & Cursor](#tầng-10-installed-codex-skills--bộ-quy-tắc-cho-codex--cursor)
   - [Tầng 11: awesome-design-skills/ — 50+ Phong Cách Thiết Kế](#tầng-11-awesome-design-skills--50-phong-cách-thiết-kế)
   - [Tầng 12: mcp-registry/ — Chỉ Mục Tra Cứu Nhanh MCP Server](#tầng-12-mcp-registry--chỉ-mục-tra-cứu-nhanh-mcp-server)
   - [Tầng 13: MCP/ — Danh Mục Toàn Diện Awesome MCP Servers](#tầng-13-mcp--danh-mục-toàn-diện-awesome-mcp-servers)
   - [Tầng 14: 100_github_repos...md — Bách Khoa Toàn Thư 100 Repos](#tầng-14-100_github_reposmd--bách-khoa-toàn-thư-100-repos)
   - [Tầng 15: evals/ — Bộ Tiêu Chuẩn Đánh Giá Nghiệm Thu](#tầng-15-evals--bộ-tiêu-chuẩn-đánh-giá-nghiệm-thu)
   - [Tầng 16: agent-memory/ — Bộ Nhớ Dự Án & Cá Nhân Hóa](#tầng-16-agent-memory--bộ-nhớ-dự-án--cá-nhân-hóa)
3. [Quy Trình 8 Bước Tự Động Vận Hành Của Agent](#-quy-trình-8-bước-tự-động-vận-hành-của-agent)
4. [Hướng Dẫn Sử Dụng Thực Tế Cho Bạn (User Checklist)](#-hướng-dẫn-sử-dụng-thực-tế-cho-bạn-user-checklist)
5. [Ví Dụ Thực Chiến](#-ví-dụ-thực-chiến)

---

## 🏛️ Tổng Quan Kiến Trúc 16 Tầng

```
c:\Users\Acer\Desktop\My carrer\skills and tool\
├── 1. guardrails/                 ← [BẢO VỆ] An toàn, chặn lệnh phá hủy, bảo mật PII/Token
├── 2. ponytail/                   ← [TỐI GIẢN] YAGNI, chống cài package bừa bãi
├── 3. agent-personas/             ← [VAI TRÒ] Mindset chuyên gia (Frontend, Architect, DevOps...)
├── 4. cost-optimizer/             ← [NGÂN SÁCH] Chọn model Flash vs Pro, tối ưu token & cache
├── 5. prompt-library/             ← [BIỂU MẪU] Prompt chuẩn hóa cho task & chains nhiều bước
├── 6. orchestration-patterns/     ← [ĐIỀU PHỐI] Pipeline, Fan-out, Critic-Reviser, RAG
├── 7. web-design-hub/             ← [GIAO DIỆN] shadcn/ui, animation, token Figma, Storybook
├── 8. awesome-agent-skills/       ← [PHƯƠNG PHÁP] 1,497+ methodology (McKinsey, Amazon, Tesla)
├── 9. agent-skills/               ← [CODE PRODUCTION] React best practices, Vercel optimization
├── 10. installed-codex-skills/    ← [CODEX/CURSOR] 100+ Vercel React rules, Design System Codex
├── 11. awesome-design-skills/     ← [THẨM MỸ] 50+ Visual UI styles (Glassmorphism, Minimal...)
├── 12. mcp-registry/              ← [TRA CỨU NHANH] Registry JSON kết nối Postgres, Browser...
├── 13. MCP/                       ← [KHO MCP GỐC] Full catalog awesome MCP servers
├── 14. 100_github_repos...md      ← [BÁCH KHOA TOÀN THƯ] Phân tích sâu 100 công cụ AI hàng đầu
├── 15. evals/                     ← [NGHIỆM THU] Checklists kiểm tra Code, UI, API, Perf
└── 16. agent-memory/              ← [BỘ NHỚ] Ngữ cảnh dự án, quyết định kiến trúc ADR, Bug log
```

---

## 📂 Chi Tiết Từng Thư Mục: File Nào Làm Gì & Hướng Dẫn AI Như Thế Nào

---

### Tầng 1: `guardrails/` — Lá Chắn An Toàn
> **Mục tiêu**: Đảm bảo AI là một trợ lý thông minh nhưng **tuyệt đối không bao giờ làm hỏng hệ điều hành, làm mất dữ liệu hay lộ mã bí mật**.

* [`AGENTS.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/guardrails/AGENTS.md): Bản tổng hợp các lệnh cấm tuyệt đối (Hard Stops) được nạp tự động vào context của Codex/Claude Code ngay khi khởi động.
* [`hard-stops.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/guardrails/hard-stops.md): Định nghĩa danh sách các thao tác **nghiêm cấm AI tự ý thực hiện**: `rm -rf`, `git push origin main`, `git push --force`, `DROP TABLE`, `TRUNCATE`, commit file `.env` hoặc private keys.
* [`confirmation-required.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/guardrails/confirmation-required.md): Định nghĩa các thao tác **bắt buộc phải dừng lại hỏi người dùng và nhận được chữ "yes"**: xóa > 5 file cùng lúc, chạy database migration, đổi git remote, publish package lên npm/pypi, cài package mới.
* [`data-safety.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/guardrails/data-safety.md): Hướng dẫn AI cách bảo vệ dữ liệu nhạy cảm: khóa API keys trong `.env`, không in thông tin người dùng (PII như email, phone, IP) vào console log hoặc file plain-text.
* [`code-safety.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/guardrails/code-safety.md): Quy chuẩn sandbox và thực thi an toàn: không dùng `eval()`, kiểm tra input đầu vào để chống SQL Injection / XSS, kiểm tra code AI sinh ra trước khi chạy.

---

### Tầng 2: `ponytail/` — Triết Lý Chống Phình Code (YAGNI)
> **Mục tiêu**: Ngăn chặn AI viết code phức tạp quá mức, ép AI ưu tiên giải pháp tinh gọn nhất.
> *"The best code is the code you never wrote." (Dòng code tốt nhất là dòng code bạn không phải viết).*

* [`AGENTS.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/ponytail/AGENTS.md): Nạp triết lý lười biếng thông minh (Lazy Senior Developer) cho AI.
* **Quy trình 5 bước kiểm tra trước khi gõ code:**
  1. **YAGNI (You Aren't Gonna Need It)**: Tính năng này có thực sự cần thiết lúc này không?
  2. **Reuse**: Trong codebase hoặc trong Hub đã có hàm/component tương tự chưa?
  3. **Stdlib/Native**: Ngôn ngữ hay nền tảng (JS native, HTML5, CSS native) đã có sẵn tính năng này chưa? (Ví dụ: dùng `<input type="date">` thay vì cài thêm thư viện date picker 200KB; dùng `fetch()` thay vì cài `axios`).
  4. **Existing Dependency**: Dự án đã có package nào xử lý được việc này chưa?
  5. **New Dependency**: Cài package mới chỉ là biện pháp đường cùng cuối cùng.
* Các kỹ năng bổ trợ trong `ponytail/skills/`:
  - `ponytail-review`: Soi code dưới góc nhìn tinh gọn.
  - `ponytail-debt`: Đo lường nợ kỹ thuật phát sinh.
  - `ponytail-audit`: Quét dọn code thừa, file rác.

---

### Tầng 3: `agent-personas/` — Đóng Vai Chuyên Gia
> **Mục tiêu**: Giúp AI đổi góc nhìn và tiêu chuẩn kỹ thuật phù hợp với từng bài toán chuyên môn cụ thể.

* [`README.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-personas/README.md): Hướng dẫn kích hoạt và ma trận chọn Persona.
* [`frontend-specialist.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-personas/frontend-specialist.md): Đóng vai Kỹ sư UI/UX thực chiến: ám ảnh về độ mượt, Core Web Vitals (LCP < 2.5s), chuẩn accessibility (WCAG AA), chia nhỏ component có type rõ ràng, luôn code responsive mobile-first.
* [`fullstack-architect.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-personas/fullstack-architect.md): Đóng vai Kiến trúc sư hệ thống: cân nhắc trade-offs, chuẩn hóa RESTful/tRPC API, quan tâm tính toàn vẹn dữ liệu, mô hình C4 và khả năng mở rộng.
* [`ai-integration-expert.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-personas/ai-integration-expert.md): Chuyên gia tích hợp LLM & RAG: chunking dữ liệu chuẩn xác, tối ưu prompt, chống ảo giác (hallucination), quản lý vector database (Qdrant, Chroma).
* [`devops-sre.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-personas/devops-sre.md): Chuyên gia CI/CD và hạ tầng: cấu hình Docker, giám sát lỗi, tối ưu container image, thiết lập pipeline triển khai an toàn.
* [`technical-writer.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-personas/technical-writer.md): Người viết tài liệu kỹ thuật: tạo README dễ đọc, changelog theo chuẩn Keep a Changelog, tài liệu API rõ ràng có ví dụ minh họa.
* [`roles/senior-dev.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-personas/roles/senior-dev.md): Lập trình viên cấp cao: thẳng thắn, tập trung vào tính đúng đắn, luôn viết test case đi kèm, bài trừ code trùng lặp và magic number.

---

### Tầng 4: `cost-optimizer/` — Tiết Kiệm Chi Phí & Token
> **Mục tiêu**: Hướng dẫn AI không dùng "dao mổ trâu để giết gà", chọn đúng model rẻ và nhanh nhất mà vẫn bảo đảm chất lượng.

* [`SKILL.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/cost-optimizer/SKILL.md): Cây quyết định (Decision Tree):
  - *Tác vụ đơn giản (phân loại, format dữ liệu)* ➔ Dùng model siêu rẻ: Gemini Flash-lite / GPT-4o-mini.
  - *Tác vụ trung bình (viết component, fix bug, viết tài liệu)* ➔ Dùng Gemini Flash.
  - *Tác vụ phức tạp (kiến trúc hệ thống, audit bảo mật)* ➔ Dùng Gemini Pro / Claude 3.5 Sonnet / GPT-4o.
* [`model-comparison.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/cost-optimizer/model-comparison.md): Bảng biểu giá chi tiết từng model trên 1 triệu token của Google, OpenAI và Anthropic.
* [`token-budget-guide.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/cost-optimizer/token-budget-guide.md): Quy tắc quản lý context: giữ System Prompt < 500 token, chỉ gửi file code liên quan trực tiếp, tóm tắt lịch sử hội thoại sau mỗi 10 turns.
* [`caching-strategies.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/cost-optimizer/caching-strategies.md): Chiến lược Semantic Cache và Prefix Cache để giảm tối đa chi phí khi prompt lặp lại.

---

### Tầng 5: `prompt-library/` — Thư Viện Prompt & Chuỗi Nhiệm Vụ
> **Mục tiêu**: Cung cấp các khung prompt có cấu trúc chặt chẽ, giúp AI phản hồi chính xác, không thừa từ, không lan man.

* [`SKILL.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/SKILL.md): Bảng tra cứu ánh xạ từng task với prompt tương ứng.
* **Thư mục `tasks/` (Prompt cho nhiệm vụ đơn lẻ):**
  - [`code-review.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/tasks/code-review.md): Soi lỗi theo 4 cấp độ nghiêm trọng (Critical, High, Medium, Low) kèm mã lỗi và giải pháp cụ thể.
  - [`bug-diagnosis.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/tasks/bug-diagnosis.md): Chẩn đoán lỗi theo phương pháp khoa học: Tái hiện ➔ Cô lập ➔ Giả thuyết ➔ Kiểm chứng ➔ Fix tối thiểu ➔ Viết test chặn tái diễn.
  - [`landing-page-copy.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/tasks/landing-page-copy.md): Viết nội dung chuyển đổi cao cho Landing page (Headline 8 từ, Pain points, Social proof, CTA rõ ràng).
  - [`api-design.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/tasks/api-design.md): Soạn thảo hợp đồng API: Resource models, HTTP status codes, schema lỗi chuẩn hóa.
  - [`refactor-plan.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/tasks/refactor-plan.md): Lên kế hoạch tái cấu trúc an toàn: chia nhỏ các bước độc lập và có phương án rollback nếu sự cố.
* **Thư mục `chains/` (Chuỗi prompt liên hoàn cho nhiệm vụ lớn):**
  - [`feature-build.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/chains/feature-build.md): Chuỗi 5 bước xây dựng tính năng từ đầu: Phân tích User Story ➔ Thiết kế kỹ thuật ➔ Code & Type ➔ Code Review ➔ Viết tài liệu.
  - [`bug-fix.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/chains/bug-fix.md): Chuỗi sửa lỗi có hệ thống: Thu thập dữ liệu ➔ Tìm nguyên nhân gốc ➔ Tạo test case lỗi ➔ Fix ➔ Post-mortem.
  - [`design-review.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/chains/design-review.md): Chuỗi đánh giá thiết kế: Phân tích thị giác ➔ Bóc tách component ➔ Lập lộ trình dựng giao diện ➔ Audit độ tương phản màu sắc.

---

### Tầng 6: `orchestration-patterns/` — Mô Hình Phối Hợp Multi-Agent
> **Mục tiêu**: Hướng dẫn AI cách tự chia nhỏ bài toán khó và phối hợp nhiều tác tử (subagents) một cách khoa học.

* [`README.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/orchestration-patterns/README.md): Bản đồ lựa chọn mô hình điều phối.
* [`patterns/sequential-pipeline.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/orchestration-patterns/patterns/sequential-pipeline.md): Đường ống nối tiếp: Kết quả của Agent trước làm đầu vào cho Agent sau (Nghiên cứu ➔ Viết nháp ➔ Biên tập ➔ Xuất bản).
* [`patterns/parallel-fanout.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/orchestration-patterns/patterns/parallel-fanout.md): Tỏa ra song song: Khi cần xử lý N tác vụ độc lập (ví dụ review cùng lúc 10 files hoặc dịch đồng thời 5 thứ tiếng) để tiết kiệm thời gian.
* [`patterns/critic-reviser.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/orchestration-patterns/patterns/critic-reviser.md): Tác tử tạo nháp & Tác tử phản biện: Lặp lại vòng lặp tạo ➔ chấm điểm ➔ sửa chữa cho đến khi đạt điểm tối ưu.
* [`patterns/human-in-loop.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/orchestration-patterns/patterns/human-in-loop.md): Con người kiểm duyệt: Dừng lại xin xác nhận tại các điểm then chốt (xóa file, deploy, thanh toán).
* [`patterns/rag-enhanced.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/orchestration-patterns/patterns/rag-enhanced.md): Tìm kiếm dữ liệu trước khi trả lời: Trích xuất context từ vector DB rồi mới tổng hợp đáp án, tránh bịa đặt.

---

### Tầng 7: `web-design-hub/` — Cỗ Máy Thiết Kế Web
> **Mục tiêu**: Giúp AI tạo ra các website, Landing Page, SaaS Dashboard chuẩn thẩm mỹ hiện đại, đúng responsive và code sạch.

* [`SKILL.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/SKILL.md): Cổng điều hướng toàn bộ công cụ thiết kế web.
* [`shadcn-reference/components.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/shadcn-reference/components.md): Thư viện mã nguồn mẫu nguyên khối sẵn có cho: Hero Section, Pricing Card, Testimonials, FAQ Accordion, Dashboard Layout.
* [`animation-cheatsheet/README.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/animation-cheatsheet/README.md): Bí kíp chuyển động: Khi nào dùng CSS transition, anime.js hay Framer Motion; các mẫu scroll reveal, stagger card, counter number.
* [`color-tools/palette-guide.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/color-tools/palette-guide.md): Hướng dẫn phối màu, tạo bảng màu hài hòa và kiểm tra độ tương phản WCAG (tối thiểu 4.5:1 cho text).
* [`figma-to-code/token-guide.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/figma-to-code/token-guide.md): Quy trình biến Token thiết kế từ Figma thành biến CSS Variables chuẩn chỉnh.
* [`figma-to-code/mitosis-guide.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/figma-to-code/mitosis-guide.md): Hướng dẫn viết 1 component duy nhất bằng Mitosis để tự động compile sang React, Vue, Svelte.
* [`design-system-guide/storybook-guide.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/design-system-guide/storybook-guide.md): Hướng dẫn viết Storybook stories và dùng Playwright để test giao diện chống vỡ layout.

---

### Tầng 8: `awesome-agent-skills/` — Phương Pháp Luận Chuẩn Quốc Tế
> **Mục tiêu**: Nạp kho tri thức hơn 1,497 phương pháp luận thực chiến của các tập đoàn hàng đầu thế giới.

* [`README.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/awesome-agent-skills/README.md): Danh mục tra cứu toàn bộ các kỹ năng nghiệp vụ:
  - **McKinsey MECE**: Phân tích vấn đề toàn diện, không trùng lặp và không bỏ sót.
  - **Amazon Working Backwards**: Bắt đầu bằng việc viết bản thông cáo báo chí (PR/FAQ) trước khi code tính năng.
  - **Tesla First Principles**: Bóc tách vấn đề về chân lý vật lý/kỹ thuật cơ bản nhất để tìm giải pháp đột phá.
  - **TestMu AI Testing Patterns**: Chiến lược kiểm thử tự động toàn diện.
  - **Supabase & Neon Best Practices**: Thiết kế kiến trúc cơ sở dữ liệu Postgres chuẩn production.

---

### Tầng 9: `agent-skills/` — Kỹ Năng Lập Trình Frontend & Vercel
> **Mục tiêu**: Cung cấp các best practices chuyên sâu khi lập trình với hệ sinh thái React, Next.js và Vercel.

* Thư mục `skills/react-best-practices/`: Quy chuẩn React hooks, tránh re-render thừa, tách logic ra custom hooks.
* Thư mục `skills/composition-patterns/`: Mẫu ghép nối component (Compound Components, Render Props).
* Thư mục `skills/vercel-optimize/`: Tối ưu Core Web Vitals, Edge functions, Static generation (SSG) vs Dynamic (SSR).
* Thư mục `skills/deploy-to-vercel/`: Quy trình deploy và quản lý môi trường staging/production.

---

### Tầng 10: `installed-codex-skills/` — Bộ Quy Tắc Cho Codex & Cursor
> **Mục tiêu**: Tối ưu riêng cho các tác tử dòng lệnh như OpenAI Codex và Cursor.

* [`design-system-codex/SKILL.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/installed-codex-skills/design-system-codex/SKILL.md): Quy tắc xây dựng Design System đồng nhất theo chuẩn Codex.
* [`vercel-react-best-practices/SKILL.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/installed-codex-skills/vercel-react-best-practices/SKILL.md): Bộ sưu tập hơn 100 quy tắc khắt khe của Vercel khi viết code React, giúp tránh lỗi runtime và rò rỉ bộ nhớ.

---

### Tầng 11: `awesome-design-skills/` — 50+ Phong Cách Thiết Kế
> **Mục tiêu**: Nguồn cảm hứng và thông số CSS chuẩn xác cho hơn 50 phong cách giao diện trực quan.

* [`README.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/awesome-design-skills/README.md) & `skills/index.json`: Tra cứu các style thị giác:
  - **Glassmorphism**: Hiệu ứng kính mờ (backdrop-blur, border sáng mờ).
  - **Neumorphism / Skeuomorphism**: Hiệu ứng nổi khối mềm.
  - **Minimal & Spacious**: Phong cách tối giản, khoảng trắng rộng rãi.
  - **Cyberpunk / Retro / Sega**: Phong cách hoài cổ, cá tính mạnh.

---

### Tầng 12: `mcp-registry/` — Chỉ Mục Tra Cứu Nhanh MCP Server
> **Mục tiêu**: Bảng tra cứu tốc độ cao (dưới 1 giây) để AI biết cần dùng MCP Server nào cho công việc ngoại vi.

* [`registry.json`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/mcp-registry/registry.json): Tập tin JSON cấu trúc chứa:
  - Bản đồ nhanh 21 trường hợp thường gặp (`quick_lookup`): Kết nối PostgreSQL, SQLite, Crawl web với Playwright, Search web với Tavily, Tích hợp GitHub...
  - Hướng dẫn cài đặt (`npx -y ...` hoặc `pip install ...`) và các biến môi trường cần thiết.
* [`README.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/mcp-registry/README.md): Hướng dẫn kích hoạt file config `mcp_config.json`.

---

### Tầng 13: `MCP/` — Danh Mục Toàn Diện Awesome MCP Servers
> **Mục tiêu**: Thư viện tham khảo đầy đủ hàng trăm MCP server mã nguồn mở trên toàn thế giới khi registry tóm tắt chưa có.

* [`MCP/README.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/MCP/MCP/README.md): Danh mục khổng lồ phân loại theo: Database, File Storage, Developer Tools, AI Provider, Analytics, IoT...

---

### Tầng 14: `100_github_repos...md` — Bách Khoa Toàn Thư 100 Repos
> **Mục tiêu**: Tài liệu phân tích sâu ưu/nhược điểm và kiến trúc của 100 công cụ AI mã nguồn mở nổi tiếng nhất hiện nay.

* [`100_github_repos_chi_tiet_chuc_nang.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/100_github_repos_chi_tiet_chuc_nang.md):
  - *Phần A*: Token Efficiency & Memory (tiktoken, LLMLingua, Mem0, Zep, Letta).
  - *Phần B*: LLM Gateways & Local Models (LiteLLM, Ollama, llama.cpp, vLLM).
  - *Phần C*: Agent Frameworks & Skills (CrewAI, LangGraph, AutoGen).
  - *Phần D*: Coding Agents & Developer Tools.
  - *Phần E*: RAG, Document Intelligence & Vector DB (Qdrant, Chroma).
  - *Phần F*: Workflow & Finance Automation.

---

### Tầng 15: `evals/` — Bộ Tiêu Chuẩn Đánh Giá Nghiệm Thu
> **Mục tiêu**: Ngăn chặn AI báo "Xong rồi!" khi code chưa chạy thử hoặc giao diện bị lỗi.
> **Luật cốt lõi**: Phải đạt **0 Fail (❌)** và không quá **2 Warning (⚠️)** mới được coi là hoàn thành.

* [`README.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/evals/README.md): Quy định thang điểm nghiệm thu.
* [`checklists/code-quality.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/evals/checklists/code-quality.md): Checklist chất lượng code: không dùng `any`, hàm < 30 dòng, không magic number, đã bắt lỗi ngoại lệ.
* [`checklists/ui-design.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/evals/checklists/ui-design.md): Checklist giao diện: chuẩn 375px/768px/1280px, không vỡ layout, độ tương phản chữ đạt chuẩn, có loading state.
* [`checklists/api-design.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/evals/checklists/api-design.md): Checklist API: đúng HTTP verbs, validate body bằng Zod, format lỗi đồng nhất.
* [`checklists/performance.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/evals/checklists/performance.md): Checklist tốc độ: LCP < 2.5s, CLS < 0.1, ảnh định dạng WebP/AVIF, không import cả thư viện nặng.
* [`benchmarks/benchmark-log.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/evals/benchmarks/benchmark-log.md): Nhật ký theo dõi điểm số chất lượng qua các đợt kiểm thử.

---

### Tầng 16: `agent-memory/` — Bộ Nhớ Dự Án & Cá Nhân Hóa
> **Mục tiêu**: Giải quyết nhược điểm "hay quên" của LLM giữa các phiên làm việc, giữ vững ngữ cảnh kỹ thuật xuyên suốt.

* [`SKILL.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-memory/SKILL.md): Giao thức đọc/ghi bộ nhớ cho Agent.
* **Thư mục `global/` (Áp dụng cho mọi dự án):**
  - [`user-preferences.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-memory/global/user-preferences.md): Nơi bạn lưu sở thích cá nhân: ngôn ngữ giao tiếp tiếng Việt, code TypeScript, ưu tiên Dark mode, luôn trả lời ngắn gọn.
  - [`learned-patterns.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-memory/global/learned-patterns.md): Nơi lưu các mẹo hoặc pattern lập trình hay mà bạn và AI đã đúc rút được trong quá trình làm việc.
* **Thư mục `projects/` (Bộ nhớ riêng từng dự án):**
  - `_TEMPLATE/`: Thư mục mẫu chứa `context.md`, `decisions.md` (ADR), `bugs.md`.
  - [`projects/ai-cv-generator/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-memory/projects/ai-cv-generator/): Ví dụ thực tế một dự án có đầy đủ context, quyết định kiến trúc và nhật ký lỗi đã sửa.

---

## ⚡ Quy Trình 8 Bước Tự Động Vận Hành Của Agent

Mỗi khi nhận nhiệm vụ, Agent sẽ tự động chạy qua phễu chuẩn 8 bước sau:

```
[BƯỚC 1: Guardrails Check] 
   └── Đọc guardrails/hard-stops.md: Tuyệt đối không xóa dữ liệu bừa bãi.
[BƯỚC 2: Memory Loading]
   └── Nạp user-preferences.md và context.md của dự án hiện tại.
[BƯỚC 3: Persona Activation]
   └── Chọn góc nhìn phù hợp: Frontend Specialist, Architect, hay DevOps...
[BƯỚC 4: Cost Optimization]
   └── Chọn model phù hợp độ phức tạp, giữ System Prompt < 500 token.
[BƯỚC 5: Prompt & Chain]
   └── Lấy mẫu prompt từ prompt-library/ và mô hình phối hợp từ orchestration-patterns/.
[BƯỚC 6: Ponytail YAGNI & Implementation]
   └── Kiểm tra có thực sự cần code/cài thư viện không ➔ Tra cứu Web Design Hub hoặc Agent Skills.
[BƯỚC 7: Tool & MCP Lookup]
   └── Tra cứu mcp-registry/registry.json nếu cần kết nối công cụ bên ngoài.
[BƯỚC 8: Evals & Memory Update]
   └── Soát lại theo evals/checklists/ ➔ Cập nhật ADR hoặc Bug log vào agent-memory/.
```

---

## 👤 Hướng Dẫn Sử Dụng Thực Tế Cho Bạn (User Checklist)

Hệ thống đã tự động liên kết hoàn toàn. Bạn chỉ cần thực hiện 3 hành động đơn giản:

### 1. Khi bắt đầu dự án mới
1. Copy thư mục `agent-memory/projects/_TEMPLATE/` thành `agent-memory/projects/<tên-dự-án>/`.
2. Điền thông tin cơ bản vào `context.md` (Tech stack, quy ước code).
3. Chat với AI: *"Hãy đọc context tại `agent-memory/projects/<tên-dự-án>/context.md` và bắt đầu..."*

### 2. Khi muốn thay đổi thói quen làm việc của AI
Chỉnh sửa file [`agent-memory/global/user-preferences.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-memory/global/user-preferences.md). AI sẽ ghi nhớ vĩnh viễn cho tất cả các phiên chat sau.

### 3. Kiểm tra và đồng bộ Hub
* **Kiểm tra trạng thái 16 tầng**:
  ```powershell
  powershell -ExecutionPolicy Bypass -File ".\verify-hub.ps1"
  ```
* **Kéo cập nhật mới nhất từ GitHub**:
  ```powershell
  powershell -ExecutionPolicy Bypass -File ".\sync-hub.ps1"
  ```

---

## 💡 Ví Dụ Thực Chiến

### Ví Dụ 1: Tạo Giao Diện Landing Page
```
Bạn: "Dùng persona frontend-specialist, tham khảo web-design-hub tạo giúp tui trang Hero section và Pricing table cho SaaS."

AI sẽ tự động:
1. Nạp agent-personas/frontend-specialist.md để ưu tiên UX, Tailwind, Typescript sạch.
2. Nạp web-design-hub/shadcn-reference/components.md lấy code mẫu Hero và Pricing.
3. Thêm animation mượt mà từ web-design-hub/animation-cheatsheet/.
4. Tự soi lại bảng tiêu chí evals/checklists/ui-design.md để bảo đảm màu tương phản tốt và responsive trên điện thoại trước khi đưa code cho bạn.
```

### Ví Dụ 2: Chẩn Đoán Lỗi Database & API
```
Bạn: "API get-users phản hồi chậm và thỉnh thoảng trả về lỗi 504. Hãy chẩn đoán giúp tui."

AI sẽ tự động:
1. Áp dụng quy trình prompt-library/tasks/bug-diagnosis.md để cô lập nguyên nhân.
2. Kiểm tra guardrails/hard-stops.md để đảm bảo không chạy query nặng làm sập DB production.
3. Đề xuất giải pháp index dữ liệu theo triết lý Ponytail YAGNI (sửa tận gốc, không cài thêm thư viện phức tạp).
4. Lưu bài học kinh nghiệm vào agent-memory/projects/<tên-dự-án>/bugs.md.
```

---

*Hệ thống được thiết kế và bảo trì tự động tại `c:\Users\Acer\Desktop\My carrer\skills and tool\`.*
