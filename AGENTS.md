# Workspace Agent Rules v2.1 — Skill & MCP Intelligence Hub

Whenever executing tasks, solving problems, or selecting tools and methodologies, the agent MUST reference and utilize the user's local curated repositories. Resolve the hub root from the current workspace or `$PSScriptRoot`; never assume a machine-specific path.

---

## 🔑 Source of Truth

`hub-manifest.json` is the executable source of truth for layer availability and entry points. `mcp-registry/hub-router.json` is the task router. An unavailable layer is not an active layer and must not be referenced as if it exists.

## 🔑 Active Hierarchy

```
<hub-root>\
├── guardrails/                  ← Layer 1: Safety & Hard stops (AGENTS.md)
├── ponytail/ponytail/           ← Layer 2: Anti-bloat coding skill (YAGNI check)
├── agent-personas/              ← Layer 3: Expert role personas (frontend, architect...)
├── cost-optimizer/              ← Layer 4: Token budget & Model decision tree
├── prompt-library/              ← Layer 5: Role/task prompts & multi-step chains
├── orchestration-patterns/      ← Layer 6: Multi-agent coordination patterns
├── web-design-hub/              ← Layer 7: Web design (shadcn, animation, color, figma)
├── awesome-agent-skills/awesome-agent-skills/ ← Layer 8: domain methodologies
├── agent-skills/agent-skills/skills/ ← Layer 9: coding skills
├── installed-codex-skills/      ← Layer 10: Codex skills (Design System, 100+ rules)
├── awesome-design-skills/       ← Layer 11: unavailable; do not route here
├── mcp-registry/registry.json   ← Layer 12: MCP fast index (use this FIRST)
├── MCP/MCP/                     ← Layer 13: unavailable; do not route here
├── 100_github_repos_...md       ← Layer 14: 100 tools deep analysis
├── evals/                       ← Layer 15: Quality checklists (Code, UI, API, Perf, Agent Workflow) + eval gate
├── agent-memory/                ← Layer 16: Project context, ADRs, user preferences
├── agent-runtime/               ← Layer 17: Always-on rules, workflows, router, templates, ledger
├── reporting-hub/               ← Layer 18: Monthly report HTML/PPTX pipeline skills
└── graphify/                    ← Layer 19: Local codebase knowledge graph (AST-only, 0-token updates; query before grepping)
```

---

## ⚖️ Precedence and Conflict Resolution

When instructions conflict, apply this order:

1. Host/platform policy and current user instruction
2. Hard guardrails and confirmation-required actions
3. Router-selected task protocol
4. Project context and current source-of-truth
5. User preferences
6. Persona
7. Domain skill / prompt chain
8. Cost optimizer
9. Eval checklist

Rules:
- Higher-precedence instructions override lower-precedence instructions.
- If two files at the same precedence conflict, prefer the more specific file and the newer explicit user instruction.
- Never reinterpret a hard stop as a suggestion.
- If the selected route **or the task description** is ambiguous/incomplete on goal, acceptance criteria, file scope, allowed commands or data classification: stop and ask the user specific questions; never guess.
- If a referenced file is unavailable, use the manifest's status; do not fabricate a fallback.

## 🛡️ STEP 0: Guardrails Check (BẮT BUỘC trước mọi hành động)
> Source: `guardrails/AGENTS.md`
- **Cấm tuyệt đối**: `rm -rf`, `git push origin main` / `--force`, `DROP TABLE`, commit `.env` hoặc secret keys.
- **Cần xin phép ("yes")**: Xóa >5 file, chạy migration DB, đổi git remote, publish package, cài package mới.

---

## 🧭 STEP 0.5: Omni-Router Check (Tự Động Bắt Cặp Luồng Xử Lý)
> Source: `mcp-registry/hub-router.json`
- Mọi Agent khi nhận yêu cầu phải tra cứu `hub-router.json` để kích hoạt đúng Persona, Recipe, Protocol và Output Template tương ứng.
- Route matching uses `priority`, `ambiguity_policy`, and `multi_intent` from the router schema.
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

**Contract gate (trước bước 1):** viết task contract theo `agent-runtime/rules/01-task-contract.md` (goal, acceptance criteria, file được/cấm sửa, lệnh được chạy, data classification). Thiếu hoặc mơ hồ -> hỏi user và chờ; không sửa file khi còn câu hỏi mở.

1. **Safety**: Kiểm tra `guardrails/hard-stops.md` + `agent-runtime/rules/02-change-safety.md`
2. **Context**: Tải `agent-memory/global/user-preferences.md` và `projects/<name>/context.md`
3. **Persona**: Chọn persona tương ứng trong `agent-personas/`
4. **Cost**: Chọn model theo `cost-optimizer/SKILL.md`
5. **Prompt/Chain**: Lấy template từ `prompt-library/` hoặc `orchestration-patterns/`
6. **Implementation**: Tra cứu `web-design-hub/`, `awesome-agent-skills/awesome-agent-skills/`, `agent-skills/agent-skills/`
7. **Tooling/MCP**: Tra cứu `mcp-registry/registry.json`
8. **Evals**: Run `evals/run-evals.ps1` and the relevant checklist before handoff

---

## 🚫 Hard Rules (không được vi phạm)
- **NEVER** thực hiện destructive commands mà không có xác nhận rõ ràng
- **NEVER** cài npm/pip package mới mà không hoàn thành Ponytail 5-step check
- **NEVER** chọn MCP server mà không xem `mcp-registry/registry.json` trước
- **NEVER** implement pattern mới khi `awesome-agent-skills` đã có methodology sẵn
- **NEVER** dùng lossy compression (LLMLingua, etc.) trên số liệu tài chính/hợp đồng
- **ALWAYS** ưu tiên stdlib/native platform features trước external library
- **ALWAYS** pass `evals/run-evals.ps1` and cite executable evidence (test/lint/typecheck/build/app-run command + output + `file:line`) before marking a task complete
- **NEVER** blind `git add .` / `git add -A`; work on a task branch (`feature/...`/`fix/...`) with small commits; never commit/push directly to `main` without explicit approval
- **NEVER** edit DOAU protected dirs (`01_raw_drop`, `02_inputs`, `03_audit_check`, `04_reports`, `99_archive`) directly; change them only through the approved pipeline/scripts with gates (copies/staging, `--dry-run` first)
- **NEVER** paste secrets, PII or raw financial data into chat, logs, memory or commits
- **ALWAYS** run the independent second audit in a fresh context with only diff/base/spec/acceptance/raw test results; high-risk (money, migration, auth, prod config) requires human sign-off + different model when available (`agent-runtime/rules/14-independent-audit.md`)
- **ALWAYS** add a regression test + 1 rule/checklist line + metrics entry for every escaped bug (`agent-runtime/rules/15-learning-metrics.md`)

---

## 🔄 Host Integration

A host may auto-load this file, but the hierarchy is not portable unless the host resolves `hub-manifest.json` and `mcp-registry/hub-router.json`. Agents must not assume that a host loaded these files; they must verify the manifest before executing.

## 🧠 Mandatory Self-Rule: Data & Execution Flow

Mọi tác vụ có dữ liệu hoặc luồng chạy phải tuân thủ quy trình sau:

1. **Resolve source trước** — xác định source-of-truth, path thực tế và artifact đang được chạy; không suy đoán từ tên file.
2. **Inspect before mutate** — đọc schema, API, config và caller liên quan trước khi sửa; không sửa file chưa hiểu.
3. **Preserve data** — không overwrite/clear dữ liệu gốc; không xóa cache, DB, output hoặc artifact trừ khi có mục đích rõ ràng và xác nhận.
4. **Use smallest safe scope** — chỉ sửa file/cơ chế trực tiếp liên quan; tránh refactor hoặc dependency không cần thiết.
5. **Validate exact outcome** — test đúng hành vi yêu cầu, không chỉ build/type-check; kiểm tra edge case và error path.
6. **Build/run chain** — với app desktop, phải theo chain `source -> frontend/dist -> backend executable`; không chỉ build source hoặc chỉ launch bản cũ.
7. **Verify persistent artifact** — xác nhận file output mới tồn tại, timestamp/hash/bundle chứa feature mới và app có thể launch/respond.
8. **Clean only own temporary files** — xóa file tạm do chính agent tạo; restore tracked artifacts bị test/build làm thay đổi nếu không thuộc deliverable.
9. **Report concise evidence** — nêu thay đổi, test/build đã chạy và artifact cuối cùng; không bịa kết quả hoặc che lỗi.

### Data Processing Rules

- Input/output phải được kiểm tra kiểu, rỗng, null, duplicate và boundary trước xử lý.
- Không dùng broad catch hoặc silent fallback; lỗi phải được surfacing với message rõ ràng.
- Không dùng lossy conversion cho số liệu tài chính, hợp đồng hoặc dữ liệu audit.
- Dữ liệu có thể thay đổi phải dùng transaction/rollback khi cần; không để một phần update thành công mà phần khác fail.
- Với file Excel/PDF/DB, luôn kiểm tra source path, encoding/schema và output path trước khi chạy.
- Không gửi dữ liệu nhạy cảm hoặc PII ra external service.

## Python Environment
- Prefer installing Python packages into the global/system Python (`python -m pip install ...`) rather than creating per-project `.venv` virtual environments, unless explicitly requested otherwise.

---

## Definition of Done (code / data tasks)

A task is done only when:
- [ ] Task contract confirmed (goal, acceptance criteria, files allowed/forbidden, commands allowed, data classification); ambiguities asked and answered
- [ ] Work on task branch with small commits + rollback documented
- [ ] Relevant tests/validators pass AND lint/typecheck/build/app-run evidence recorded (or reason not run)
- [ ] Checklists executed: `evals/checklists/code-quality.md`, `evals/checklists/file-hygiene.md`, `evals/checklists/agent-workflow.md`, plus domain checklist
- [ ] Independent second audit in fresh context recorded; high-risk has human sign-off + different model when available
- [ ] Handoff written using `evals/templates/handoff.md`
- [ ] Every PASS has evidence (file/sheet/cell or command output + `file:line`)
- [ ] Memory + metrics updated for decisions/bugs/reusable patterns/escaped bugs (`benchmark-log.md`)
- [ ] Guardrails respected (no secrets/PII/raw financial data; confirmations obtained where required)

Runtime rules: `agent-runtime/rules/*`. Orchestrator: `agent-runtime/orchestrator/router.ps1`. See `agent-runtime/README.md`.
