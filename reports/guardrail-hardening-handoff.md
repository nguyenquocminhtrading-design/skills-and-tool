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
| `evals/validate_workflows.py` | new | parse YAML thật + assert contract outputs 10 field, `no_open_questions`, domain + agent checklist, independent review, high-risk `human_signoff` |
| `agent-runtime/tools/tests/push-to-github.tests.ps1` | new | regression tests repo tạm: DryRun index hash, binary/UTF-16, env/credential prefix, path bypass, pre-staged index, explicit commit, gitlink, symlink (skip nếu OS không cho) |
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
| `evals/run-evals.ps1` | PASS (exit 0, 106 PASS / 0 FAIL) | 8 checklists + rules/templates/workflows static checks + workflow structural validation (YAML) + real git check-ignore + push script regression tests (33 PASS / 0 FAIL / 1 SKIP symlink privilege) |
| `hub-doctor.ps1` | PASS (failed=0, warnings=2) | WARN: wildcard edit allow cần runtime permission test (edit deny đã test runtime PASS, shell ask chưa); WARN: `vjc-corporate-fin` thiếu workspace (cũ). Static checks: permission deny edit anchored `/**` 5 vùng DOAU, ask shell DOAU, ask git add variants, agents/commands, router fixtures 25 cases |
| Workflow YAML parse + structural validator | PASS | `python evals/validate_workflows.py` -> `Workflow structural validation OK (5 files)` |
| JSON parse (`opencode.jsonc`, manifest, router, registry, index, project-map, fixtures) | PASS | `opencode.jsonc` 46 permissions |
| Push script regression tests (committed script) | PASS | `agent-runtime/tools/tests/push-to-github.tests.ps1`: 33 PASS, 0 FAIL, 1 SKIP (symlink privilege) — DryRun index SHA unchanged, chặn `.env`/`prod.env`/DOAU xlsx/`.sql`/`leak.json`/keyword credential/binary NUL/UTF-16LE, chặn `.`/dir/glob/missing, pre-staged index, main, gitlink; explicit commit đúng 3 file |
| Runtime permission test (edit deny) | PASS | Temp probe `.../Dan on food/DOAU/01_raw_drop/probe.txt`: edit tool trả `permission.rejected: edit`, file giữ `original` (path có space match `**/DOAU/01_raw_drop/**`); probe đã xóa |
| `git check-ignore` + tracked ignored | PASS | `.env`, `prod.env`, `DOAU_*`, `01_raw_drop/`, `config.pem` ignored; `.env.example` tracked không bị ignore; `git ls-files -ci --exclude-standard` = 0 |
| Encoding | PASS | Files thay đổi UTF-8 no BOM, LF, final newline (raw check trong verification bundle round 3) |
| Clarify demo | PASS | Trước khi lập plan đã hỏi 4 câu làm rõ phạm vi/DOAU/high-risk/push script; không đoán |

**Residual limitations (chưa chứng minh được runtime):**
- Shell ask patterns (`*DOAU/...*`, `git add *`, ...) mới kiểm tra tĩnh; runtime edit-deny đã PASS nhưng shell ask cần user test một lệnh an toàn trong UI (ví dụ `git add .` trong scratch repo) để xác nhận prompt/deny hoạt động đúng.
- Shell ask pattern theo chuỗi lệnh có thể bị né bằng `cd` + đường dẫn tương đối hoặc script; rule always-on `02-change-safety.md` + pipeline gates vẫn bắt buộc.
- Symlink regression test bị SKIP trên máy này do Windows không cho tạo symlink không cần quyền; code đã chặn reparse point + mode `120000` + staged blob scan.
- Chưa có model khác cho audit lần 2 (same model limitation); high-risk cần user sign-off cuối trước merge/push.
- `when: high_risk` hiện được enforce bằng rule 01 contract field + validator workflow + handoff/ledger validation; chưa có workflow engine tự động điều kiện hóa step (orchestrator phải làm theo).

## 6. Independent review

- **Round 1:** fresh-context read-only subagent `hub-reviewer`, model `DeepSeek V4.1 Flash 1214` (same-model limitation noted), nhận bundle gồm plan + repo diff + host config diff + raw verification, không nhận kết luận trước. Verdict **NEEDS_REVISION**: 2 Critical (C1 `-Paths` nhận directory/`.`/glob bypass scan; C2 pre-staged index entry không được quét), 3 High (H1 shell writes DOAU ngoài edit deny; H2 doctor chỉ kiểm tra substring, chưa verify runtime; H3 thiếu human sign-off record), 6 Medium (M1 thiếu ask git add variants; M2 scanner blind spots extension/2MB/unquoted credential; M3 mất domain checklist; M4 data-audit gate thiếu no-open-questions; M5 thiếu memory/artifact/evidence; M6 mất gitlink flatten policy), 5 Low (L1 DryRun index refresh; L2 static checks false positive; L3 status parsing; L4 unconditional approval gate; L5 dead code).
- **Đã xử lý:** C1/C2 -> push script reject non-leaf `.`/thư mục/glob, refuse dirty index, post-stage rescan staged set, tests bổ sung; H1 -> shell ask patterns DOAU + rule 02/README ghi residual; H2 -> doctor anchored `/**` + WARN wildcard allow, shell ask checks; H3 -> handoff này ghi human sign-off; M1 -> thêm ask variants; M2 -> bỏ extension allowlist, binary detect, 5MB flag, credential assignment unquoted; M3 -> giữ domain `checklist` + thêm `agent_checklist`; M4 -> thêm `no_open_questions` mọi workflow; M5 -> memory committed + report/ledger + evidence; M6 -> block tracked gitlink trước khi stage + README policy; L1 -> `GIT_OPTIONAL_LOCKS=0` + test index hash; L2 -> anchored checks + hub-researcher; L3 -> dùng `status -z`; L4 -> thêm `when: high_risk` + doc; L5 -> bỏ biến thừa.
- **Round 2 (fresh re-audit):** fresh-context read-only subagent `hub-reviewer` (same model `DeepSeek V4.1 Flash 1214`), bundle đầy đủ plan/clarifications/handoff/diff/host diff/verification. Verdict **NEEDS_REVISION**: 2 Critical (C1 scanner bỏ qua binary/NUL; C2 post-stage scan đọc working tree thay vì staged blob, symlink bypass), 2 High (H1 credential regex bỏ sót tiền tố `DB_PASSWORD=`/`AWS_SECRET_ACCESS_KEY=`, path bỏ sót `prod.env`/`.envrc`; H2 `design-review.yaml` thiếu `human_signoff` và chưa có validator cho `when: high_risk`), 4 Medium (M1 validator/doctor substring tĩnh; M2 DOAU runtime chưa test; M3 chưa commit regression test push script; M4 contract outputs thiếu field), 3 Low (L1 chưa nối `agent_checklist`; L2 regex gitlink bỏ sót newly-added; L3 metrics ghi audit misses 0 sai và thiếu raw encoding output).
- **Đã xử lý round 2:** C1 -> binary/NUL luôn thêm `ReviewRequired` (chặn) + decode UTF-16/UTF-32 + trích ASCII strings; C2 -> quét **index blob thực tế** (`git ls-files -s` + `git cat-file blob`), reject symlink/reparse point và mode `120000`; H1 -> nhận `*.env`/`.env.*`/`.envrc` (trừ example), regex credential có tiền tố/hậu tố; H2 -> thêm `human_signoff` (`when: high_risk`, approval true) cho `design-review` (và research), bắt buộc `high_risk` trong contract/rule 01, template plan/handoff/ledger, validator cấu trúc; M1 -> `evals/validate_workflows.py` parse YAML thật + assert cấu trúc/gate, `git check-ignore` thật, check-ignore samples, nhãn static rõ ràng; M2 -> **runtime test edit deny**: tạo temp `.../Dan on food/DOAU/01_raw_drop/probe.txt`, gọi edit tool -> `permission.rejected: edit`, nội dung giữ `original` (raw trong verification bundle); shell ask runtime chưa test (cần UI prompt) - residual; M3 -> commit `agent-runtime/tools/tests/push-to-github.tests.ps1` (33 PASS / 0 FAIL / 1 SKIP symlink privilege) và chạy trong `run-evals.ps1`; M4 -> mọi workflow contract step xuất đủ 10 field gồm `high_risk`, validator enforce; L1 -> cập nhật `hub-workflow`/router/commands/ledger đọc `agent_checklist`; L2 -> dùng staged entries mode `160000` (bắt cả newly-added) + raw regex sửa; L3 -> cập nhật report/benchmark trung thực + bổ sung raw encoding output vào verification.
- **Round 3 (final fresh re-audit):** `PENDING` — cập nhật verdict sau khi reviewer mới hoàn tất.
- **Audit misses (honest):** round 1 bỏ sót các lỗi được round 2 phát hiện: 2 Critical (binary skip; staged-blob/symlink), 2 High (credential/env prefix; design-review sign-off/high-risk validator), và Medium/Low (YAML structural validator, committed regression tests, contract outputs, agent_list consumer, gitlink regex). Prevention đã thêm: `02-change-safety.md` (scan staged blobs/binary/env/credential), rule 01 high-risk field, `validate_workflows.py`, `push-to-github.tests.ps1`, workflow contract outputs, `hub-workflow`/ledger docs.
- Same-model limitation: yes (fresh context nhưng cùng model cho cả 2 round; cần model khác khi có).

## 7. Human sign-off

- **Implementation approval (high-risk):** user — 2026-12-24 — message "run plan fot all tiêu chí" sau khi plan nêu rõ thay đổi host config + DOAU protection + push script; 4 câu làm rõ đã được trả lời.
- **Merge/push approval:** **NOT YET** — branch chưa merge/push; cần user xác nhận "yes" riêng trước khi push/merge (theo plan mục 9.5).

## 8. Metrics

- Escaped bugs after merge: 0
- Rework needed: Yes — 2 audit rounds returned NEEDS_REVISION; fixes + regression tests applied after each
- Audit misses: Round 1 missed defects later found by round 2 — 2 Critical (binary skip; staged-blob/symlink), 2 High (credential/env prefix; design-review sign-off/high-risk validator), plus Medium/Low (YAML structural validator, committed regression tests, contract outputs, agent_checklist consumption, gitlink regex). Prevention added: `02-change-safety.md` rule line, rule 01 high-risk field, `evals/validate_workflows.py`, `agent-runtime/tools/tests/push-to-github.tests.ps1`, complete contract outputs, skill/ledger docs.
- Benchmark log updated: Yes (`evals/benchmarks/benchmark-log.md`)

## 9. Open issues / next steps

- Chạy runtime shell-ask test an toàn trong UI (ví dụ `git add .` trong scratch repo) để xác nhận prompt/deny; edit-deny đã PASS runtime trong temp path có space.
- Nếu có model khác, chạy audit lần 2 bằng model đó cho high-risk.
- Chờ final fresh re-audit round 3; user xem handoff + audit, xác nhận merge/push nếu đồng ý.
- (Tùy chọn) tạo `.hub-project` marker trong workspace DOAU nếu được phép ghi file ngoài workspace.

## 10. Memory updates

- [x] `agent-memory/projects/doau/decisions.md` — ADR-007
- [x] `agent-memory/projects/doau/context.md` — Do NOT + pipeline-only rules
- [x] `agent-memory/global/learned-patterns.md` — PATTERN-009 3-layer enforcement
- [x] `evals/benchmarks/benchmark-log.md` — metrics row
- [ ] `bugs.md` — không có bug production nào thoát ra (không cần)
