# 🧭 HUB MASTER GUIDE — Toàn cảnh Hệ sinh thái `skills-and-tool`

Tài liệu này tổng hợp toàn bộ kiến trúc, chức năng, cây thư mục và kịch bản sử dụng thực tế của **15 thư mục** trong `skills-and-tool/`. Mục tiêu là giúp bạn (và AI Agent) nắm được **bức tranh tổng thể** chỉ trong một lần đọc, biết chính xác **khi nào dùng thư mục nào**, và **tối ưu hóa chi phí token + độ chính xác** trong mọi tác vụ.

$env:CONFIRM_PUSH="yes"; .\push_to_github.bat lệnh push lên github

---

## 1. Bức tranh tổng thể (Big Picture)

Hệ sinh thái `skills-and-tool` được thiết kế như một **hệ điều hành cho AI Agent**, chia làm 4 tầng phối hợp chặt chẽ:

1. **Tầng Kiểm soát & Định tuyến (Control & Routing)**: `guardrails/`, `mcp-registry/`, `ponytail/`, `cost-optimizer/`
   $\rightarrow$ Chặn hành động nguy hiểm, chọn đúng luồng xử lý, chống viết code thừa (YAGNI), và ép xuất diff để tiết kiệm token.
2. **Tầng Nhân cách & Điều phối (Personas & Orchestration)**: `agent-personas/`, `prompt-library/`, `orchestration-patterns/`
   $\rightarrow$ Đóng vai đúng chuyên gia (Architect, Frontend, Strategic Advisor...), dùng đúng chuỗi prompt, và điều phối nhiều agent khi cần.
3. **Tầng Tri thức & Công cụ Chuyên môn (Domain & Tooling)**: `web-design-hub/`, `awesome-agent-skills/`, `agent-skills/`, `installed-codex-skills/`, `citation-auditor/`, `graphify/`
   $\rightarrow$ Cung cấp kỹ năng lập trình, thiết kế UI/UX, phương pháp luận kinh doanh, kiểm chứng citation, và bản đồ codebase (Knowledge Graph).
4. **Tầng Kiểm thử & Trí nhớ (Quality & Memory)**: `evals/`, `agent-memory/`
   $\rightarrow$ Chạy checklist kiểm tra chất lượng trước khi bàn giao và lưu lại ngữ cảnh dự án/ADR/sở thích người dùng cho các phiên sau.

```mermaid
flowchart TD
    U["Yêu cầu từ User"] --> G["1. guardrails/<br/>Kiểm tra an toàn & Hard stops"]
    G --> R["2. mcp-registry/hub-router.json<br/>Định tuyến tác vụ"]
    R --> P["3. ponytail/ & cost-optimizer/<br/>Chống bloat (YAGNI) & Diff-Only"]
    P --> PE["4. agent-personas/ & prompt-library/<br/>Chọn chuyên gia & Prompt chain"]
    PE --> EX{"5. Thực thi chuyên môn"}
    EX -->|"Codebase lớn"| GR["graphify/<br/>Truy vấn Knowledge Graph"]
    EX -->|"UI / Web"| WD["web-design-hub/ &<br/>installed-codex-skills/"]
    EX -->|"Lập trình / Chiến lược"| SK["agent-skills/ &<br/>awesome-agent-skills/"]
    EX -->|"Kiểm tra Citation"| CA["citation-auditor/<br/>Word + Zotero Audit"]
    EX -->|"Đa tác tử"| OR["orchestration-patterns/"]
    GR & WD & SK & CA & OR --> EV["6. evals/<br/>Chạy run-evals.ps1 & Checklist"]
    EV --> MEM["7. agent-memory/<br/>Lưu ngữ cảnh & ADR"]
```

---

## 2. Cây thư mục đầy đủ (Directory Tree)

```text
skills-and-tool/
├── AGENTS.md                        # Luật gốc toàn workspace (Precedence, 8-step protocol)
├── hub-manifest.json                # Nguồn chân lý (source-of-truth) về trạng thái các layer
├── skills-index-summary.json        # Chỉ mục tóm tắt để tra cứu skill nhanh (tiết kiệm token)
├── README.md                        # Giới thiệu tổng quan repo
├── sync-hub.ps1 / verify-hub.ps1    # Script đồng bộ & kiểm tra tính toàn vẹn hub
│
├── 1. guardrails/                   # Tầng an toàn & Hard stops
│   ├── AGENTS.md, hard-stops.md     # Cấm rm -rf, force push, lộ secret
│   ├── code-safety.md, data-safety.md
│   └── confirmation-required.md     # Danh sách hành động bắt buộc hỏi "yes"
│
├── 2. mcp-registry/                 # Bộ định tuyến & Danh mục MCP
│   ├── hub-router.json              # Omni-Router: map intent -> Persona + Protocol
│   └── registry.json                # Fast index các MCP server (Playwright, Postgres, GitHub...)
│
├── 3. ponytail/                     # Tầng chống phình code (Anti-bloat)
│   └── ponytail/                    # Quy tắc 5 bước: YAGNI -> Reuse -> Stdlib -> Existing -> New dep
│
├── 4. cost-optimizer/               # Tầng tối ưu Token & Model
│   ├── SKILL.md, token-budget-guide.md
│   ├── diff-only-protocol.md        # Bắt buộc xuất Git Diff / khối neo, không in lại cả file
│   ├── context-pruning-rules.md     # Cắt tỉa ngữ cảnh thừa
│   ├── caching-strategies.md        # Chiến lược cache prompt/context
│   └── model-comparison.md          # Cây quyết định chọn model (Flash vs Pro)
│
├── 5. agent-personas/               # Tầng vai trò chuyên gia
│   └── roles/                       # fullstack-architect, frontend-specialist, ai-integration-expert,
│                                    # strategic-advisor, fa-auditor, technical-writer
│
├── 6. prompt-library/               # Thư viện Prompt & Chains
│   ├── SKILL.md
│   ├── tasks/                       # Prompt mẫu theo từng loại tác vụ
│   └── chains/                      # Chuỗi prompt nhiều bước
│
├── 7. orchestration-patterns/       # Mô hình điều phối đa tác tử (Multi-agent)
│   ├── README.md
│   └── patterns/                    # Fan-out/fan-in, pipeline, reviewer-implementer...
│
├── 8. web-design-hub/               # Trung tâm thiết kế Web & UI/UX
│   ├── SKILL.md
│   ├── design-system-guide/         # Quy chuẩn design system
│   ├── shadcn-reference/            # Tham chiếu component shadcn/ui
│   ├── animation-cheatsheet/        # Công thức animation mượt
│   ├── color-tools/, font-guide/    # Bảng màu & Typography
│   ├── chart-design-standard/       # Chuẩn thiết kế biểu đồ
│   ├── figma-to-code/, vision-to-code/
│   ├── canvas-3d-scrub/             # Hiệu ứng 3D/Canvas
│   └── modern-recipes/              # Các mẫu giao diện hiện đại
│
├── 9. awesome-agent-skills/         # Kho phương pháp luận & kỹ năng doanh nghiệp
│   └── awesome-agent-skills/        # McKinsey MECE, Amazon Working Backwards, Tesla First Principles...
│
├── 10. agent-skills/                # Kho kỹ năng lập trình chuyên sâu
│   └── agent-skills/                # Coding patterns, testing, refactoring, architecture
│
├── 11. installed-codex-skills/      # Bộ skill Codex đã cài đặt sẵn
│   ├── design-system-codex/         # 100+ quy tắc Design System
│   └── vercel-react-best-practices/ # Best practices cho React/Next.js từ Vercel
│
├── 12. citation-auditor/            # Hệ thống kiểm tra Citation (Word + Zotero)
│   ├── SKILL.md                     # Quy trình verify từng citation
│   ├── rules/citation-audit-rule.md # Luật chống AI bịa trích dẫn
│   ├── tools/                       # extract_word_claims.py, check_metadata.py,
│   │                                # extract_pdf_text.py, validate_report.py
│   └── template/                    # Thư mục mẫu (manuscript/, cache/, reports/)
│
├── 13. graphify/                    # Công cụ Knowledge Graph cho Codebase
│   ├── graphify/, skills/, hooks/   # Phân tích AST ~40 ngôn ngữ (tree-sitter, local 100%)
│   └── graphify-out/ (khi chạy)     # Sinh graph.json, GRAPH_REPORT.md, graph.html
│
├── 14. evals/                       # Tầng kiểm thử chất lượng trước bàn giao
│   ├── run-evals.ps1                # Script chạy kiểm tra tự động
│   ├── checklists/                  # Checklist cho Code, UI, API, Performance
│   └── benchmarks/, templates/
│
└── 15. agent-memory/                # Bộ nhớ dài hạn xuyên phiên
    ├── SKILL.md, resolve-project.ps1, project-map.json
    ├── global/                      # Sở thích người dùng (user-preferences.md)
    └── projects/                    # Ngữ cảnh & ADR riêng của từng dự án
```

---

## 3. Chi tiết từng thư mục & Cách tối ưu

### 1. `guardrails/` — Lớp bảo vệ tuyệt đối

- **Chức năng**: Định nghĩa các giới hạn đỏ (`hard-stops.md`, `code-safety.md`, `data-safety.md`) và các hành động cần xác nhận (`confirmation-required.md`).
- **Tối ưu**: Ngăn AI chạy lệnh phá hoại (`rm -rf`, `DROP TABLE`, `git push --force`), bảo vệ `.env`/secret keys và dữ liệu tài chính/audit.

### 2. `mcp-registry/` — Bộ định tuyến & Tra cứu công cụ

- **Chức năng**: `hub-router.json` tự động ghép loại yêu cầu với Persona và Protocol phù hợp; `registry.json` là danh mục các MCP server đã kiểm chứng.
- **Tối ưu**: AI không phải đoán mò hay tự bịa cấu hình MCP server; tra cứu `registry.json` mất vài trăm token thay vì đọc tài liệu dài dòng.

### 3. `ponytail/` — Bộ lọc chống phình code (YAGNI)

- **Chức năng**: Áp dụng quy tắc 5 bước trước khi viết code: _1. YAGNI $\rightarrow$ 2. Reuse $\rightarrow$ 3. Stdlib/Native $\rightarrow$ 4. Existing dep $\rightarrow$ 5. New dep_.
- **Tối ưu**: Tránh việc AI cài thêm thư viện nặng nề hoặc viết hàng trăm dòng boilerplate cho những thứ Python/JS/OS đã có sẵn.

### 4. `cost-optimizer/` — Tối ưu Token & Chọn Model

- **Chức năng**: Cung cấp `diff-only-protocol.md` (chỉ xuất phần thay đổi), `context-pruning-rules.md`, và `model-comparison.md`.
- **Tối ưu**: Giảm 60–80% lượng token đầu ra và ngữ cảnh thừa, giúp AI phản hồi nhanh hơn và không bị tràn context window.

### 5. `agent-personas/` — Chuyên gia hóa AI

- **Chức năng**: Chứa các file định nghĩa vai trò trong `roles/` (`fullstack-architect.md`, `frontend-specialist.md`, `strategic-advisor.md`, `fa-auditor.md`, `ai-integration-expert.md`, `technical-writer.md`).
- **Tối ưu**: Giúp AI trả lời đúng góc nhìn chuyên môn (ví dụ: không viết văn phong marketing khi đang cần kiến trúc hệ thống).

### 6. `prompt-library/` — Thư viện Prompt & Chuỗi lệnh

- **Chức năng**: Lưu các prompt mẫu theo tác vụ (`tasks/`) và chuỗi nhiều bước (`chains/`).
- **Tối ưu**: Tái sử dụng các prompt đã được tinh chỉnh sẵn, đảm bảo chất lượng đầu ra đồng đều giữa các lần chạy.

### 7. `orchestration-patterns/` — Điều phối Đa tác tử

- **Chức năng**: Cung cấp các mẫu thiết kế khi chia việc cho nhiều subagent (song song, pipeline, implementer + reviewer).
- **Tối ưu**: Xử lý các tác vụ lớn nhanh hơn bằng cách chia nhỏ độc lập mà không làm rối ngữ cảnh của agent chính.

### 8. `web-design-hub/` — Trung tâm Thiết kế Web

- **Chức năng**: Tập hợp chuẩn mực về màu sắc, font chữ, `shadcn/ui`, animation, biểu đồ, và chuyển đổi Figma/ảnh sang code.
- **Tối ưu**: Loại bỏ giao diện "AI-made" nhàm chán, giúp AI xuất ra UI/UX nhất quán và hiện đại ngay từ lần đầu.

### 9. `awesome-agent-skills/` — Kho Phương pháp luận

- **Chức năng**: Chứa các framework nổi tiếng (McKinsey MECE, Amazon Working Backwards, Tesla First Principles, v.v.).
- **Tối ưu**: Khi gặp bài toán chiến lược, sản phẩm hoặc kiến trúc phức tạp, AI áp dụng ngay khung tư duy chuẩn thay vì phân tích cảm tính.

### 10. `agent-skills/` — Kho Kỹ năng Lập trình

- **Chức năng**: Tập hợp các skill chuyên về coding, refactoring, testing, debugging.
- **Tối ưu**: Chuẩn hóa cách AI viết code và xử lý lỗi theo best practices.

### 11. `installed-codex-skills/` — Bộ Skill Codex

- **Chức năng**: Chứa `design-system-codex` (100+ quy tắc design system) và `vercel-react-best-practices`.
- **Tối ưu**: Bổ sung trực tiếp các quy tắc thực chiến cho React/Next.js và Design System.

### 12. `citation-auditor/` — Kiểm chứng Citation (Word + Zotero)

- **Chức năng**: Tách Zotero field codes từ `.docx` (`extract_word_claims.py`), kiểm tra DOI/retraction qua Crossref (`check_metadata.py`), trích text PDF (`extract_pdf_text.py`), và đối chiếu trích dẫn nguyên văn của AI (`validate_report.py`).
- **Tối ưu**: Ngăn chặn 100% tình trạng AI "bịa" trích dẫn hoặc đánh dấu `SUPPORTED` khi chưa đọc nguồn.

### 13. `graphify/` — Bản đồ Codebase (Knowledge Graph)

- **Chức năng**: Dùng `tree-sitter` AST (local 100%, không tốn token LLM cho code) để biến codebase thành `graph.json`, `GRAPH_REPORT.md`, và `graph.html`.
- **Tối ưu**: Ở các dự án lớn, AI chỉ cần query graph (`graphify explain`, `graphify path`) thay vì `grep` và đọc lại hàng chục file mỗi phiên.

### 14. `evals/` — Cổng kiểm tra Chất lượng

- **Chức năng**: Chứa `run-evals.ps1` và các `checklists/` (Code, UI, API, Performance).
- **Tối ưu**: Ép AI tự kiểm chứng kết quả trước khi báo "xong", giảm thiểu lỗi sót và bug ngớ ngẩn.

### 15. `agent-memory/` — Trí nhớ Dài hạn

- **Chức năng**: Lưu `user-preferences.md` (`global/`) và ngữ cảnh/ADR từng dự án (`projects/`).
- **Tối ưu**: Không phải giải thích lại sở thích cá nhân hay kiến trúc dự án mỗi khi bắt đầu cuộc hội thoại mới.

---

## 4. Kịch bản sử dụng theo từng trường hợp (Use-Case Playbook)

| Tình huống thực tế                                    | Thứ tự các thư mục cần kích hoạt                                                                                                         | Cách phối hợp tối ưu                                                                                                                                                                                |
| ----------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1. Sửa bug / Thêm tính năng trên codebase lớn**     | `graphify/` $\rightarrow$ `ponytail/` $\rightarrow$ `cost-optimizer/` $\rightarrow$ `evals/`                                             | Dùng `graphify` tìm đúng file & luồng gọi hàm $\rightarrow$ check `ponytail` để không viết code thừa $\rightarrow$ xuất code theo `diff-only-protocol.md` $\rightarrow$ chạy `evals/run-evals.ps1`. |
| **2. Thiết kế Web / Landing Page mới**                | `agent-personas/` (`frontend-specialist`) $\rightarrow$ `web-design-hub/` $\rightarrow$ `installed-codex-skills/` $\rightarrow$ `evals/` | Bật persona Frontend $\rightarrow$ lấy bảng màu, font, `shadcn-reference` từ `web-design-hub/` + quy tắc React từ `installed-codex-skills/` $\rightarrow$ kiểm tra UI checklist.                    |
| **3. Phân tích chiến lược / Lập kế hoạch sản phẩm**   | `agent-personas/` (`strategic-advisor`) $\rightarrow$ `awesome-agent-skills/` $\rightarrow$ `prompt-library/`                            | Bật persona Strategic Advisor $\rightarrow$ áp dụng framework MECE hoặc Working Backwards từ `awesome-agent-skills/` $\rightarrow$ dùng cấu trúc output từ `prompt-library/`.                       |
| **4. Kiểm tra độ chính xác Citation (Word + Zotero)** | `citation-auditor/` (`tools/` + `SKILL.md` + `rules/`)                                                                                   | Chạy `extract_word_claims.py` tách câu từ `.docx` $\rightarrow$ `check_metadata.py` check DOI $\rightarrow$ AI đọc `cache/` & ghi `reports/` $\rightarrow$ `validate_report.py` bắt lỗi bịa quote.  |
| **5. Kết nối Database / API / Browser bên ngoài**     | `mcp-registry/registry.json` $\rightarrow$ `guardrails/`                                                                                 | Tra cứu `registry.json` để lấy đúng MCP server (Postgres, Playwright, GitHub...) $\rightarrow$ đối chiếu `guardrails/` để đảm bảo không lộ secret/credential.                                       |
