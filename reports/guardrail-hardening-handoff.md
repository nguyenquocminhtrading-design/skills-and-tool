# Handoff — Guardrail giảm rủi ro AI code (7 nguyên tắc)

> **Date:** 2026-12-24 | **Task:** Guardrail hardening (Hub v4.0) | **Route:** `feature_build_end_to_end`
> **Branch:** `feature/guardrail-hardening` | **Base commit:** `9514423` | **Status:** partial — chờ final re-audit + user duyệt merge/push
> **High-risk:** Yes (đổi host permission, DOAU protected-path controls, push script)

## 1. Summary

- Thêm 4 always-on rules mới (`01-task-contract`, `02-change-safety`, `14-independent-audit`, `15-learning-metrics`), cập nhật `00-guardrails` và `13-testing`.
- Mở rộng template plan/handoff/audit-report, checklist `agent-workflow`, benchmark metrics; gắn gate contract/branch/verify/independent-review vào 5 workflow YAML và 4 skill guides.
- Siết host config: deny edit 5 vùng DOAU protected, ask shell chạm các vùng đó, ask `git add .`/`git add -A`/`git add *` và biến thể, ask `git branch -M main`; cập nhật agents/commands/global AGENTS.
- Viết lại `push_to_github.ps1` theo hướng an toàn: stage tường minh file lá tồn tại, từ chối index bẩn, quét lại staged set, chặn main mặc định, quét secret/PII/dữ liệu tài chính, `-DryRun` không đổi index, chặn gitlink.
- Audit lần 1 (fresh context) trả `NEEDS_REVISION` với 2 Critical + 3 High + 6 Medium + 5 Low; **đã sửa toàn bộ Critical/High và các Medium/Low khả thi**; chờ final fresh re-audit.

## 2. Task contract & clarification

- **Goal:** biến 7 nguyên tắc giảm rủi ro AI code thành rule + gate + kiểm tra tự động; áp dụng cho cả hub và host config.
- **Clarifying questions asked before plan (2026-12-24):** 4 câu hỏi + câu trả lời của user:
  1. Phạm vi plan -> **Hub + host config** (`~/.config/opencode/opencode.jsonc`, `agents/`, `commands/`).
  2. Enforcement vùng DOAU protected -> **deny edit trực tiếp + chỉ chạy pipeline**.
  3. Audit lần 2 high-risk -> **human sign-off + model khác khi có**.
  4. Sửa `push_to_github.ps1` -> **có** (bỏ blind staging, không push thẳng main, quét nhạy cảm, dry-run không đổi index).
- **Acceptance criteria:** 7/7 nguyên tắc có rule + gate + kiểm tra tự động; hỏi lại khi mô tả mơ hồ; DOAU deny edit + pipeline-only; push script an toàn; template/handoff đầy đủ; high-risk có human sign-off + model khác khi có; validators PASS.
- **Scope deviations:** thêm `AGENTS.md` (hub root) sync layer 17/18 + contract gate; thêm `reports/` handoff; không tạo marker `.hub-project` trong DOAU (chưa có xác nhận riêng cho file ngoài workspace).

## 3. Changes

| Path | Action | Why |
|---|---|---|
| `agent-runtime/rules/01-task-contract.md`, `02-change-safety.md`, `14-independent-audit.md`, `15-learning-metrics.md` | new | 7 nguyên tắc: contract/clarify, guardrail/branch/DOAU, audit độc lập, học từ lỗi + metrics |
| `agent-runtime/rules/00-guardrails.md`, `13-testing.md` | edit | cross-reference rules mới; bắt buộc evidence test/lint/typecheck/build/app + `file:line` |
| `agent-runtime/templates/plan.md`, `handoff.md`, `evals/templates/handoff.md`, `audit-report.md` | edit | contract fields, verification evidence, rollback, independent review, human sign-off |
| `evals/checklists/agent-workflow.md`, `code-quality.md`, `evals/benchmarks/benchmark-log.md` | new/edit | checklist 7 nguyên tắc; metrics escaped bugs/rework/audit misses; seeded-bug recall |
| `agent-runtime/workflows/*.yaml` (5 files) | edit | gate contract + no open questions, branch, verify, independent review, human signoff `when: high_risk`; giữ domain checklist + `agent_checklist` |
| `agent-runtime/skills/hub-{workflow,router,code-rules,file-rules}/SKILL.md` | edit | hướng dẫn contract-first, hỏi khi mơ hồ, branch, evidence, audit fresh context |
| `push_to_github.ps1` | rewrite | explicit leaf-file staging, dirty-index refusal, post-stage rescan, sensitive scan, main/gitlink block, DryRun purity |
| `.gitignore` | new | chặn secrets + dữ liệu tài chính/DOAU; `git ls-files -ci --exclude-standard` = 0 tracked ignored |
| `evals/run-evals.ps1`, `agent-runtime/tools/hub-doctor.ps1`, `verify-hub.ps1` | edit | static gate mở rộng + kiểm tra host permission/agents/commands/push script/gitignore |
| `README.md`, `evals/README.md`, `agent-runtime/README.md`, `AGENTS.md` | edit | tài liệu hóa 7 nguyên tắc, push an toàn, gate; AGENTS sync layer 17/18 + hard rules |
| `agent-memory/projects/doau/context.md`, `decisions.md`, `agent-memory/global/learned-patterns.md` | edit | ADR-007, DOAU pipeline-only rule, PATTERN-009 3-layer enforcement |
| Host config ngoài workspace: `opencode.jsonc`, `agents/*.md`, `commands/*.md`, global `AGENTS.md` | edit (backup trước) | permissions DOAU + git add/main asks; agents/commands clarify/contract/fresh-review/signoff |

## 4. Branch & commits

- Branch: `feature/guardrail-hardening` (từ `main` @ `9514423`).
- Commits nhỏ: `d2f1f81` plan; `1a07ba8` rules/templates/checklists; `98d1d92` workflows/skills; `47eb5da` push script + gitignore; `8ee62b5` validators/doctor/docs; `45676d2` push script hardening sau audit; `c468d6e` workflow/doc/validator fixes sau audit; `1a26b1e` memory/metrics/plan status; + commit handoff/report cuối.
- **Rollback:** `git revert <sha>` từng commit hoặc bỏ branch `feature/guardrail-hardening`; host config khôi phục từ backup trong OS temp; không có thay đổi dữ liệu DOAU.

## 5. Verification (evidence)

| Command / check | Result | Evidence |
|---|---|---|
| `verify-hub.ps1` | PASS (exit 0) | Hub graph validation complete |
| `evals/run-evals.ps1` | PASS (exit 0) | 8 checklists + rules/templates/workflows/push/gitignore static checks |
| `hub-doctor.ps1` | PASS (failed=0, warnings=2) | WARN: wildcard edit allow cần runtime permission test; WARN: `vjc-corporate-fin` thiếu workspace (cũ). Static checks: permission deny edit anchored `/**` 5 vùng DOAU, ask shell DOAU, ask git add variants, agents/commands, router fixtures 25 cases |
| Workflow YAML parse | PASS | `python -c "import yaml..."` -> `YAML OK` |
| JSON parse (`opencode.jsonc`, manifest, router, registry, index, project-map, fixtures) | PASS | `opencode.jsonc` 46 permissions |
| Push script temp-repo tests | PASS | A DryRun: exit 0, index SHA-256 unchanged, status unchanged, phát hiện `.env`/DOAU xlsx/`dump.sql`/`leak.json`/PII; B chặn main; C chặn `.env`; E chặn `.`/directory/glob/leak; F chặn pre-staged index; G chặn `.sql`; D stage+commit đúng 3 file explicit (`NoPush`) |
| `git check-ignore` + tracked ignored | PASS | `.env`, `DOAU_*`, `01_raw_drop/` ignored; `.env.example` tracked không bị ignore; `git ls-files -ci --exclude-standard` = 0 |
| Encoding | PASS | Files thay đổi UTF-8 no BOM, LF, final newline (sau khi normalize `AGENTS.md`) |
| Clarify demo | PASS | Trước khi lập plan đã hỏi 4 câu làm rõ phạm vi/DOAU/high-risk/push script; không đoán |

**Residual limitations (chưa chứng minh được runtime):**
- OpenCode host permission matcher (glob `**/DOAU/...`, dấu cách trong `Dan on food`, thứ tự wildcard edit allow vs deny, ask `git add *`, ask shell chứa path DOAU) mới được kiểm tra tĩnh, chưa chạy thử runtime vì không được ghi vào vùng protected; cần user test một lệnh/edit an toàn trong UI.
- Shell ask pattern theo chuỗi lệnh có thể bị né bằng `cd` + đường dẫn tương đối hoặc script; rule always-on `02-change-safety.md` + pipeline gates vẫn bắt buộc.
- Chưa có model khác cho audit lần 2 (same model limitation); high-risk cần user sign-off cuối trước merge/push.
- `when: high_risk` là field điều phối của orchestrator (schema YAML chưa có validator riêng); agent phải tuân theo như ghi trong `hub-workflow` skill/ledger.

## 6. Independent review

- **Round 1:** fresh-context read-only subagent `hub-reviewer`, model `DeepSeek V4.1 Flash 1214` (same-model limitation noted), nhận bundle gồm plan + repo diff + host config diff + raw verification, không nhận kết luận trước. Verdict **NEEDS_REVISION**: 2 Critical (C1 `-Paths` nhận directory/`.`/glob bypass scan; C2 pre-staged index entry không được quét), 3 High (H1 shell writes DOAU ngoài edit deny; H2 doctor chỉ kiểm tra substring, chưa verify runtime; H3 thiếu human sign-off record), 6 Medium (M1 thiếu ask git add variants; M2 scanner blind spots extension/2MB/unquoted credential; M3 mất domain checklist; M4 data-audit gate thiếu no-open-questions; M5 thiếu memory/artifact/evidence; M6 mất gitlink flatten policy), 5 Low (L1 DryRun index refresh; L2 static checks false positive; L3 status parsing; L4 unconditional approval gate; L5 dead code).
- **Đã xử lý:** C1/C2 -> push script reject non-leaf `.`/thư mục/glob, refuse dirty index, post-stage rescan staged set, tests bổ sung; H1 -> shell ask patterns DOAU + rule 02/README ghi residual; H2 -> doctor anchored `/**` + WARN wildcard allow, shell ask checks; H3 -> handoff này ghi human sign-off; M1 -> thêm ask variants; M2 -> bỏ extension allowlist, binary detect, 5MB flag, credential assignment unquoted; M3 -> giữ domain `checklist` + thêm `agent_checklist`; M4 -> thêm `no_open_questions` mọi workflow; M5 -> memory committed + report/ledger + evidence; M6 -> block tracked gitlink trước khi stage + README policy; L1 -> `GIT_OPTIONAL_LOCKS=0` + test index hash; L2 -> anchored checks + hub-researcher; L3 -> dùng `status -z`; L4 -> thêm `when: high_risk` + doc; L5 -> bỏ biến thừa.
- **Round 2 (final fresh re-audit):** `PENDING` — cập nhật verdict sau khi reviewer mới hoàn tất.
- Same-model limitation: yes (fresh context nhưng cùng model).

## 7. Human sign-off

- **Implementation approval (high-risk):** user — 2026-12-24 — message "run plan fot all tiêu chí" sau khi plan nêu rõ thay đổi host config + DOAU protection + push script; 4 câu làm rõ đã được trả lời.
- **Merge/push approval:** **NOT YET** — branch chưa merge/push; cần user xác nhận "yes" riêng trước khi push/merge (theo plan mục 9.5).

## 8. Metrics

- Escaped bugs after merge: 0
- Rework needed: Yes — 1 audit round `NEEDS_REVISION`, fixes applied
- Audit misses: 0 ghi nhận; round 1 phát hiện đủ nhóm lỗi chính
- Benchmark log updated: Yes (`evals/benchmarks/benchmark-log.md`)

## 9. Open issues / next steps

- Chạy runtime permission test an toàn (edit thử file test trong UI hoặc lệnh `git add .` trong scratch) để xác nhận matcher; nếu precedence sai -> chỉnh `opencode.jsonc`.
- Nếu có model khác, chạy audit lần 2 bằng model đó cho high-risk.
- User xem handoff + audit, xác nhận merge/push nếu đồng ý.
- (Tùy chọn) tạo `.hub-project` marker trong workspace DOAU nếu được phép ghi file ngoài workspace.

## 10. Memory updates

- [x] `agent-memory/projects/doau/decisions.md` — ADR-007
- [x] `agent-memory/projects/doau/context.md` — Do NOT + pipeline-only rules
- [x] `agent-memory/global/learned-patterns.md` — PATTERN-009 3-layer enforcement
- [x] `evals/benchmarks/benchmark-log.md` — metrics row
- [ ] `bugs.md` — không có bug production nào thoát ra (không cần)
