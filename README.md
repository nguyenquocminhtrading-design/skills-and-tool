# 🧠 Agent Intelligence Hub (16-Layer Skill & MCP Hub)

> **Single Source of Truth** cho tất cả Skills, MCP Servers, Agent Personas, Guardrails, Prompts, Patterns và Evals — Tự động tích hợp cho **Antigravity**, **Codex**, và **Claude Code**.

---

## 🏛️ 1. Bản Đồ 16 Tầng Hệ Thống (Architecture Map)

Toàn bộ hệ thống được phân thành 16 tầng chuyên biệt, bao phủ từ an toàn, tối ưu chi phí, thực thi cho đến đánh giá và ghi nhớ:

| Tầng | Thư mục / File | Vai trò & Mục đích | Khi nào dùng? |
|:---:|---|---|---|
| **1** | [`guardrails/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/guardrails/AGENTS.md) | **An toàn & Chặn nguy hiểm** (Hard-stops, confirmation required, data/code safety) | Tự động đọc trước mọi thao tác để chặn `rm -rf`, force push, drop table, lọt secrets |
| **2** | [`ponytail/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/ponytail/AGENTS.md) | **Anti-Bloat & YAGNI v5.3.3** (Chống viết code thừa, chống cài thư viện bừa bãi) | Trước khi viết code hoặc thêm dependencies |
| **3** | [`agent-personas/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-personas/README.md) | **5 Personas Chuyên gia** (Frontend, Architect, AI Expert, DevOps, Tech Writer) | Kích hoạt mindset chuyên môn cao cho từng bài toán |
| **4** | [`cost-optimizer/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/cost-optimizer/SKILL.md) | **Tối ưu chi phí & Token** (Decision tree chọn model, caching, token budget) | Chọn model (Flash vs Pro/Sonnet) phù hợp độ khó để tiết kiệm chi phí |
| **5** | [`prompt-library/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/prompt-library/SKILL.md) | **Thư viện Prompt & Chains** (Code review, bug diagnosis, copy, feature chain) | Lấy prompt chuẩn hoặc chạy luồng nhiều bước |
| **6** | [`orchestration-patterns/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/orchestration-patterns/README.md) | **Mô hình điều phối Agent** (Pipeline, Fan-out, Critic-Reviser, Human-in-loop, RAG) | Khi bài toán phức tạp cần chia nhỏ hoặc chạy nhiều agent |
| **7** | [`web-design-hub/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/web-design-hub/SKILL.md) | **Web Design Engine** (shadcn/ui, animation cheatsheet, palette, Figma-to-code, Storybook) | Thiết kế Landing Page, SaaS UI, Portfolio, Design System |
| **8** | [`awesome-agent-skills/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/awesome-agent-skills/README.md) | **1,497+ Domain Methodologies** (McKinsey MECE, Amazon WB, Tesla FP, TDD...) | Giải quyết bài toán chiến lược, nghiệp vụ, kiến trúc lớn |
| **9** | [`agent-skills/skills/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-skills/skills/) | **Coding Skills** (React best practices, Component Composition, Vercel optimize) | Viết code React/Next.js chuẩn production |
| **10** | [`installed-codex-skills/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/installed-codex-skills/) | **Codex Rules** (Design System Codex, 100+ Vercel React Rules) | Tự động ép rules khi dùng OpenAI Codex / Cursor |
| **11** | [`awesome-design-skills/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/awesome-design-skills/) | **50+ Visual UI Styles** (Glassmorphism, Minimal, Retro, Vibrant, Skeuomorphism...) | Chọn phong cách đồ họa và CSS theme cho website |
| **12** | [`mcp-registry/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/mcp-registry/registry.json) | **Fast MCP Index (JSON)** (Tra cứu nhanh server PostgreSQL, SQLite, Playwright, Tavily...) | Kết nối công cụ ngoại vi hoặc AI tools |
| **13** | [`MCP/MCP/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/MCP/MCP/README.md) | **Full Awesome MCP Catalog** | Tra cứu chuyên sâu khi registry chưa liệt kê |
| **14** | [`100_github_repos...md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/100_github_repos_chi_tiet_chuc_nang.md) | **100 AI/ML/Agent Repositories** (LiteLLM, Mem0, Qdrant, Chroma, LlamaIndex...) | Phân tích sâu kiến trúc công cụ trước khi tích hợp |
| **15** | [`evals/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/evals/README.md) | **Checklists đánh giá chất lượng** (Code Quality, UI Design, API, Performance) | Đánh giá trước khi bàn giao (0 Fail, ≤2 Warn) |
| **16** | [`agent-memory/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-memory/SKILL.md) | **Bộ nhớ dự án & Sở thích** (Project context, ADR decisions, Bug log, Preferences) | Giữ ngữ cảnh qua nhiều phiên làm việc mà không mất |

---

## 👤 2. Bạn (User) Cần Làm Những Gì? (Hướng Dẫn Thực Tế)

Bạn **không cần phải tự tay làm lại mọi thứ**. Hệ thống đã tự động liên kết. Dưới đây là các hành động thực tế bạn cần làm:

### ✅ Việc 1: Khi Bắt Đầu Một Dự Án Mới (Setup Context)
Khi bạn bắt đầu code một dự án mới (ví dụ: `my-saas-app`):
1. Vào thư mục [`agent-memory/projects/`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-memory/projects/).
2. Copy thư mục `_TEMPLATE` và đổi tên thành tên dự án (ví dụ: `my-saas-app`).
3. Mở file `context.md` trong đó, điền nhanh:
   - Tech stack (Next.js, Tailwind, Supabase...)
   - Quy ước code riêng nếu có.
4. **Từ lúc này**: Mỗi khi chat với Agent, chỉ cần nói:
   > *"Tôi đang làm dự án `my-saas-app`, hãy đọc context trong `agent-memory/projects/my-saas-app/context.md` và giúp tôi..."*  
   Agent sẽ nắm 100% ngữ cảnh mà không cần bạn giải thích lại từ đầu!

---

### ✅ Việc 2: Khi Có Sở Thích / Thói Quen Code Mới
Nếu bạn thích code theo phong cách riêng (ví dụ: luôn dùng pnpm thay vì npm, giao diện luôn là Dark Mode, hoặc câu trả lời luôn ngắn gọn):
- Mở file: [`agent-memory/global/user-preferences.md`](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/agent-memory/global/user-preferences.md)
- Thêm hoặc sửa dòng sở thích của bạn. Mọi Agent sẽ tự động tôn trọng quy ước này trong tất cả các session.

---

### ✅ Việc 3: Khi Làm Việc Với AI Hàng Ngày (Prompting Siêu Nhàn)
Bạn không cần viết prompt dài dòng nữa, chỉ cần ra lệnh ngắn gọn kèm từ khóa:

| Nhu cầu của bạn | Bạn chỉ cần chat với Agent: |
|---|---|
| **Làm UI / Web** | *"Đóng vai persona `frontend-specialist`, dùng `web-design-hub` tạo component Pricing Section cho Next.js"* |
| **Review code** | *"Dùng `prompt-library/tasks/code-review.md` và kiểm tra YAGNI theo `ponytail` cho đoạn code này"* |
| **Fix bug khó** | *"Chạy quy trình `prompt-library/chains/bug-fix.md` để chẩn đoán lỗi sau..."* |
| **Thiết kế hệ thống** | *"Kích hoạt persona `fullstack-architect` và dùng Amazon Working Backwards trong `awesome-agent-skills` lên spec"* |
| **Cần tool/database** | *"Tra `mcp-registry/registry.json` xem kết nối PostgreSQL dùng MCP nào"* |

---

### ✅ Việc 4: Chạy Lệnh Kiểm Tra Định Kỳ (Khi Cần)
- **Kiểm tra sức khỏe toàn bộ 16 tầng:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File ".\verify-hub.ps1"
  ```
- **Tự động cập nhật code mới nhất từ các repo upstream (Ponytail, Awesome Skills...):**
  ```powershell
  powershell -ExecutionPolicy Bypass -File ".\sync-hub.ps1"
  ```

---

## 💡 3. Ví Dụ Thực Chiến (Walkthroughs)

### 🌟 Ví Dụ 1: Tạo Landing Page SaaS Chuyên Nghiệp
```
Bạn: "Tôi muốn dựng trang Landing Page cho công cụ AI SaaS. 
Dùng persona frontend-specialist, tham khảo web-design-hub và chọn phong cách modern minimal."

AI sẽ tự động:
1. Đọc: agent-personas/frontend-specialist.md (tập trung UX, responsive, accessibility).
2. Tra cứu: web-design-hub/shadcn-reference/components.md lấy code mẫu Hero + Pricing.
3. Tra cứu: web-design-hub/animation-cheatsheet/README.md lấy hiệu ứng stagger reveal.
4. Kiểm tra: evals/checklists/ui-design.md để đảm bảo contrast WCAG AA và responsive mobile.
5. Xuất code sạch, type-safe, không bloat thư viện thừa.
```

### 🌟 Ví Dụ 2: Chẩn Đoán và Fix Bug Phức Tạp
```
Bạn: "API login bị timeout ngẫu nhiên trên production. Hãy debug giúp tôi."

AI sẽ tự động:
1. Đọc: prompt-library/tasks/bug-diagnosis.md (phân loại triệu chứng, cô lập nguyên nhân).
2. Kích hoạt: guardrails/hard-stops.md (không bao giờ đề xuất xóa dữ liệu hoặc thay đổi config trực tiếp trên prod).
3. Đề xuất minimal fix theo triết lý Ponytail YAGNI (sửa đúng điểm nghẽn, không refactor lan man).
4. Viết regression test case để phòng ngừa lỗi tái diễn.
5. Cập nhật giải pháp vào: agent-memory/projects/<name>/bugs.md.
```

---

## ⚡ 4. Quy Trình Vận Hành Tự Động Của Agent (8 Bước Chuẩn)

Khi nhận bất kỳ yêu cầu nào, Agent trong hub này luôn tự động tuân thủ:

```
[BƯỚC 1: Guardrails Check] ➔ Kiểm tra an toàn, chặn lệnh phá hủy
       ↓
[BƯỚC 2: Context Loading] ➔ Đọc user preferences & project context
       ↓
[BƯỚC 3: Persona Activation] ➔ Bật vai trò chuyên gia (Frontend / Architect / SRE...)
       ↓
[BƯỚC 4: Cost Optimization] ➔ Chọn model & phân bổ token hợp lý
       ↓
[BƯỚC 5: Prompt & Chain] ➔ Chọn template prompt chuẩn hóa
       ↓
[BƯỚC 6: Implementation] ➔ Ponytail YAGNI check ➔ Tra cứu Hub skills
       ↓
[BƯỚC 7: Tool / MCP Lookup] ➔ Tra cứu mcp-registry/registry.json
       ↓
[BƯỚC 8: Quality Evals & Memory] ➔ Chạy checklist Evals ➔ Lưu ADR/Log vào Memory
```

---

*Hệ thống được bảo trì tự động qua [verify-hub.ps1](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/verify-hub.ps1) và [sync-hub.ps1](file:///c:/Users/Acer/Desktop/My%20carrer/skills%20and%20tool/sync-hub.ps1).*
