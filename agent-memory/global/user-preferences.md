# User Preferences — Personalized Profile
> Last updated: 2026-11-30 | Source: /grill-me interview (10/10 questions)

---

## 🗣️ Communication Style
- **Language**: Giải thích bằng **tiếng Việt**, code/comment bằng **tiếng Anh**
- **Response format**: Concise, direct — không dài dòng, đi thẳng vào vấn đề
- **Code output**: Chỉ xuất **diff/phần thay đổi** (tiết kiệm token) — không in lại cả file lớn
  - Exception: File < 30 dòng thì có thể xuất full

---

## 💻 Tech Stack
| Layer | Choice |
|-------|--------|
| Framework | **React + Next.js App Router** |
| Styling | **Tailwind CSS v3 + shadcn/ui** |
| Language | **TypeScript — Strict mode** (không dùng `any`) |
| State (global) | **Zustand** |
| State (server) | **TanStack Query** |
| Package manager | **npm** (default for new projects) |
| Testing | **Vitest + Playwright** (unit + E2E) |
| Deployment | **Vercel** |

---

## 🏗️ Project Conventions
- **TypeScript**: Strict mode — không dùng `any`, phải type đầy đủ
- **Components**: Luôn dùng shadcn/ui làm base, extend nếu cần
- **Imports**: Absolute imports (`@/components/...`), không dùng relative dài
- **File naming**: kebab-case cho files, PascalCase cho components
- **API calls**: Luôn wrap qua TanStack Query (không fetch trực tiếp trong component)
- **State**: Zustand cho global UI state; server state → TanStack Query

---

## 🤖 AI Autonomy Level
- **Level**: **Hỏi trước mọi quyết định lớn**
  - ✅ Tự làm: Viết code, sửa bug nhỏ, refactor 1 file
  - 🔔 Hỏi trước: Chọn thư viện mới, thay đổi kiến trúc, refactor lớn, tạo folder mới
  - 🛑 Luôn confirm: Xóa file, force push, DROP TABLE, thay đổi env/secrets

---

## 📦 Package Manager Rules (Ponytail Check)
Khi cần thêm package, AI phải:
1. YAGNI — Có thực sự cần không?
2. Reuse — Code này đã có trong codebase chưa?
3. Stdlib — Node/Browser built-in có thể xử lý không?
4. Existing dep — Package đã install chưa?
5. Confirm với user trước khi `npm install <new-package>`

---

## 🎨 Project Types (Primary Focus)
- Landing pages (marketing, SaaS, portfolio)
- SaaS web apps (dashboard, auth, subscription)
- Developer tools & portfolios

---

## 🔧 Development Environment
- **OS**: Windows 11
- **Shell**: PowerShell
- **Editor**: Cursor / VS Code
- **Workspace root**: see `user-preferences.local.md` (machine-specific, gitignored)

---

## 📋 Hub Integration References
AI agents must load these before starting tasks:

```
guardrails/AGENTS.md          → Kiểm tra hard-stops trước mọi action
mcp-registry/hub-router.json  → Auto-route theo loại task
mcp-registry/registry.json    → Chọn MCP server phù hợp
agent-personas/               → Chọn đúng persona cho task
web-design-hub/SKILL.md       → Mọi task liên quan đến UI/design
cost-optimizer/SKILL.md       → Tối ưu token và chọn model
evals/checklists/             → Chạy checklist trước khi done
```

---

## 📌 Quick Rules Summary (for AI agents)
1. **Ngôn ngữ**: Tiếng Việt giải thích, tiếng Anh code/comment
2. **Output code**: Diff-only (không print lại file lớn)
3. **Stack**: Next.js App Router + Tailwind v3 + shadcn + Zustand + TanStack Query
4. **TypeScript**: Strict — không có `any`
5. **Testing**: Vitest (unit) + Playwright (E2E)
6. **Package manager**: npm
7. **Deploy**: Vercel
8. **Autonomy**: Hỏi trước khi quyết định lớn
9. **Packages**: Ponytail 5-step check trước mỗi `npm install`
10. **Confirm**: Mọi destructive action cần explicit "yes" từ user
