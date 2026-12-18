# Workspace Agent Rules v2.1 — Skill & MCP Intelligence Hub

Whenever executing tasks, solving problems, or selecting tools and methodologies, the agent MUST reference and utilize the user's local curated repositories located at:
`C:\Users\Acer\Desktop\My carrer\skills and tool\`

---

## 🔑 Single Source of Truth: Full 16-Layer Hub

```
c:\Users\Acer\Desktop\My carrer\skills and tool\
├── guardrails/                  ← Layer 1: Safety & Hard stops (AGENTS.md)
├── ponytail/                    ← Layer 2: Anti-bloat coding skill (YAGNI check)
├── agent-personas/              ← Layer 3: Expert role personas (frontend, architect...)
├── cost-optimizer/              ← Layer 4: Token budget & Model decision tree
├── prompt-library/              ← Layer 5: Role/task prompts & multi-step chains
├── orchestration-patterns/      ← Layer 6: Multi-agent coordination patterns
├── web-design-hub/              ← Layer 7: Web design (shadcn, animation, color, figma)
├── awesome-agent-skills/        ← Layer 8: Domain methodologies (McKinsey, Amazon WB...)
├── agent-skills/skills/         ← Layer 9: Coding skills (React, Vercel, Composition...)
├── installed-codex-skills/      ← Layer 10: Codex skills (Design System, 100+ rules)
├── awesome-design-skills/       ← Layer 11: UI/Design styles (50+ styles)
├── mcp-registry/registry.json   ← Layer 12: MCP fast index (use this FIRST)
├── MCP/MCP/README.md            ← Layer 13: Awesome MCP Servers full catalog
├── 100_github_repos_...md       ← Layer 14: 100 tools deep analysis
├── evals/                       ← Layer 15: Quality checklists (Code, UI, API, Perf)
└── agent-memory/                ← Layer 16: Project context, ADRs, user preferences
```

---

## 🛡️ STEP 0: Guardrails Check (BẮT BUỘC trước mọi hành động)
> Source: `guardrails/AGENTS.md`
- **Cấm tuyệt đối**: `rm -rf`, `git push origin main` / `--force`, `DROP TABLE`, commit `.env` hoặc secret keys.
- **Cần xin phép ("yes")**: Xóa >5 file, chạy migration DB, đổi git remote, publish package, cài package mới.

---

## 🧭 STEP 0.5: Omni-Router Check (Tự Động Bắt Cặp Luồng Xử Lý)
> Source: `mcp-registry/hub-router.json`
- Mọi Agent khi nhận yêu cầu phải tra cứu `hub-router.json` để kích hoạt đúng Persona, Recipe, Protocol và Output Template tương ứng.
- **Quy tắc xuất mã**: Luôn tuân thủ `cost-optimizer/diff-only-protocol.md` (chỉ xuất Git Diff / khối mã neo ngữ cảnh, tuyệt đối không in lại cả file lớn).
- **Quy tắc đọc tài liệu**: Luôn dùng `skills-index-summary.json` để tra cứu nhanh, không nạp cả file README hàng nghìn dòng.

---

## ⚡ STEP 1: Ponytail Anti-Bloat Check
> Source: `ponytail/` — "The best code is the code you never wrote."
1. **YAGNI** — Có thực sự cần không?
2. **Reuse** — Logic này đã có trong codebase/hub chưa?
3. **Stdlib/Native** — Platform có sẵn built-in không?
4. **Existing dep** — Package đã install trong project chưa?
5. **New dep** — Chỉ dùng như phương án cuối cùng.

---

## 🎯 Task Execution Protocol (Mọi session tuân thủ 8 bước)

1. **Safety**: Kiểm tra `guardrails/hard-stops.md`
2. **Context**: Tải `agent-memory/global/user-preferences.md` và `projects/<name>/context.md`
3. **Persona**: Chọn persona tương ứng trong `agent-personas/`
4. **Cost**: Chọn model theo `cost-optimizer/SKILL.md`
5. **Prompt/Chain**: Lấy template từ `prompt-library/` hoặc `orchestration-patterns/`
6. **Implementation**: Tra cứu `web-design-hub/`, `awesome-agent-skills/`, `agent-skills/`
7. **Tooling/MCP**: Tra cứu `mcp-registry/registry.json`
8. **Evals**: Chạy checklist trong `evals/checklists/` trước khi bàn giao

---

## 🚫 Hard Rules (không được vi phạm)
- **NEVER** thực hiện destructive commands mà không có xác nhận rõ ràng
- **NEVER** cài npm/pip package mới mà không hoàn thành Ponytail 5-step check
- **NEVER** chọn MCP server mà không xem `mcp-registry/registry.json` trước
- **NEVER** implement pattern mới khi `awesome-agent-skills` đã có methodology sẵn
- **NEVER** dùng lossy compression (LLMLingua, etc.) trên số liệu tài chính/hợp đồng
- **ALWAYS** ưu tiên stdlib/native platform features trước external library
- **ALWAYS** pass checklist trong `evals/` trước khi đánh dấu task hoàn thành

---

## 🔄 Codex & Claude Code Integration
Codex và Claude Code đọc file này tự động tại workspace root. Mọi agent đều tuân thủ các quy định này.

## Python Environment
- Prefer installing Python packages into the global/system Python (`python -m pip install ...`) rather than creating per-project `.venv` virtual environments, unless explicitly requested otherwise.
