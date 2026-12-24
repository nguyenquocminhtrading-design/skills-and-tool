# Handoff — Guardrail giảm rủi ro AI code (7 nguyên tắc)

> **Date:** 2026-12-24 → 2026-12-25 | **Task:** Guardrail hardening (Hub v4.0) | **Route:** `feature_build_end_to_end`
> **Branch:** `feature/guardrail-hardening` | **Base commit:** `9514423` | **Status:** partial — chờ final fresh re-audit round 4 + user duyệt merge/push
> **High-risk:** Yes (đổi host permission, DOAU protected-path controls, push script)

## 1. Summary

- Thêm 4 always-on rules (`01-task-contract`, `02-change-safety`, `14-independent-audit`, `15-learning-metrics`), cập nhật `00-guardrails`/`13-testing`; mở rộng template plan/handoff/audit-report + checklist `agent-workflow` + benchmark metrics.
- Gắn gate contract/10 field + `high_risk`, branch, verify, independent review, `human_signoff` (`when: high_risk`; data-audit luôn bắt buộc) vào 5 workflow YAML + 4 skill guides; thêm `validate_workflows.py` parse YAML thật và enforce cấu trúc.
- Siết host config: deny edit 5 vùng DOAU protected + ask shell chạm vùng đó + ask `git add` variants/main; cập nhật agents/commands/global AGENTS; runtime edit-deny đã test PASS trên temp path có space.
- Viết lại `push_to_github.ps1`: explicit leaf-file staging (literal pathspecs), từ chối dirty index, quét staged blob thực tế, quét **commit range sắp push** (hỗ trợ clean tree/branch đã commit), chặn main/gitlink/symlink, scanner chặn binary/NUL/UTF-16/UTF-32, `.env`/`*.env.*`/credential có tiền tố/Bearer/URI/quoted passphrase, giới hạn đọc theo kích thước trước khi load; regression tests 55 PASS / 0 FAIL / 1 SKIP (symlink privilege).
- Có 3 vòng audit độc lập trả `NEEDS_REVISION`; đã sửa toàn bộ Critical/High/Medium và Low khả thi sau từng vòng; chờ final fresh re-audit round 4.

## 2. Task contract & clarification

- **Goal:** biến 7 nguyên tắc giảm rủi ro AI code thành rule + gate + kiểm tra tự động; áp dụng cho hub + host config.
- **Clarifying questions asked before plan (2026-12-24):** 4 câu hỏi + trả lời của user:
  1. Phạm vi plan -> **Hub + host config** (`~/.config/opencode/opencode.jsonc`, `agents/`, `commands/`).
  2. Enforcement vùng DOAU protected -> **deny edit trực tiếp + chỉ chạy pipeline**.
  3. Audit lần 2 high-risk -> **human sign-off + model khác khi có**.
  4. Sửa `push_to_github.ps1` -> **có** (bỏ blind staging, không push thẳng main, quét nhạy cảm, dry-run không đổi index).
- **Acceptance criteria:** 7/7 nguyên tắc có rule + gate + kiểm tra tự động; hỏi lại khi mô tả mơ hồ; DOAU deny edit + pipeline-only; push script an toàn kể cả clean-branch push + push range; template/handoff đầy đủ; high-risk có human sign-off + model khác khi có; validators PASS.
- **Scope deviations:** thêm `AGENTS.md` sync layer 17/18 + contract gate; thêm `reports/` handoff; thêm dependency gate tĩnh `PyYAML` cho validator workflow (đã ghi prerequisite trong README/evals README); không tạo marker `.hub-project` trong DOAU (chưa có xác nhận riêng cho file ngoài workspace).

## 3. Changes

| Path | Action | Why |
|---|---|---|
| `agent-runtime/rules/01-task-contract.md`, `02-change-safety.md`, `14-independent-audit.md`, `15-learning-metrics.md` | new | 7 nguyên tắc: contract/clarify/high-risk, guardrail/branch/DOAU/staged-blob scan, audit độc lập, học từ lỗi + metrics |
| `agent-runtime/rules/00-guardrails.md`, `13-testing.md` | edit | cross-reference rules mới; bắt buộc evidence test/lint/typecheck/build/app + `file:line` |
| `agent-runtime/templates/plan.md`, `handoff.md`, `evals/templates/handoff.md`, `audit-report.md` | edit | contract fields (gồm high-risk), verification evidence, rollback, independent review, human sign-off |
| `evals/checklists/agent-workflow.md`, `code-quality.md`, `evals/benchmarks/benchmark-log.md` | new/edit | checklist 7 nguyên tắc; metrics escaped bugs/rework/audit misses; seeded-bug recall |
| `agent-runtime/workflows/*.yaml` (5 files) | edit | contract 10 field + `no_open_questions`, `high_risk`; branch/verify; independent review; `human_signoff` (`when: high_risk`, data-audit unconditional); domain `checklist` + `agent_checklist` |
| `agent-runtime/skills/hub-{workflow,router,code-rules,file-rules}/SKILL.md` | edit | contract-first, hỏi khi mơ hồ, branch, evidence, audit fresh context, load cả `agent_checklist` |
| `push_to_github.ps1` | rewrite | explicit leaf-file staging + `--literal-pathspecs`, dirty-index refuse, staged-blob scan, pending-commit range scan, clean-branch push, binary/UTF-16/credential/env patterns, size-before-read, main/gitlink/symlink block, DryRun purity, local remote support |
| `.gitignore` | new | chặn secrets + dữ liệu tài chính/DOAU (`.env*`, `*.env`, `*.env.*`, DOAU dirs/files); `git ls-files -ci --exclude-standard` = 0 |
| `evals/run-evals.ps1`, `agent-runtime/tools/hub-doctor.ps1`, `verify-hub.ps1` | edit | gate mở rộng: checklist, workflow YAML structural validation, real `git check-ignore`, push regression tests, host permissions/agents/commands |
| `evals/validate_workflows.py` | new | parse YAML + assert 10 contract outputs, `no_open_questions`, domain + agent checklist, independent review gate, `human_signoff` semantics |
| `agent-runtime/tools/tests/push-to-github.tests.ps1` | new | regression tests repo tạm + local bare remote (55 PASS/0 FAIL/1 SKIP): DryRun index hash, sensitive patterns/binary/UTF-16/large/env.*, path bypass, pre-staged index, explicit commit incl brackets, clean-branch push, pending-commit sensitive block, push/main confirm aborts, gitlink |
| `README.md`, `evals/README.md`, `agent-runtime/README.md`, `AGENTS.md`, `agent-runtime/ledger/README.md` | edit | tài liệu hóa 7 nguyên tắc, push an toàn, prerequisite Python+PyYAML; AGENTS sync layer 17/18 + hard rules; ledger schema high_risk/human_signoff |
| `agent-memory/projects/doau/context.md`, `decisions.md`, `agent-memory/global/learned-patterns.md` | edit | ADR-007, DOAU pipeline-only rule, PATTERN-009 3-layer enforcement |
| Host config ngoài workspace: `opencode.jsonc`, `agents/*.md`, `commands/*.md`, global `AGENTS.md` | edit (backup trước) | permissions DOAU (46 rules) + git add/main asks; agents/commands clarify/contract/fresh-review/checklist loading/signoff |

## 4. Branch & commits

- Branch: `feature/guardrail-hardening` (từ `main` @ `9514423`), chưa có upstream/pushed, chưa merge.
- Commits nhỏ: `d2f1f81` plan; `1a07ba8` rules/templates/checklists; `98d1d92` workflows/skills; `47eb5da` push script + gitignore; `8ee62b5` validators/doctor/docs; `45676d2` push script hardening (audit 1); `c468d6e` workflow/doc/validator fixes (audit 1); `1a26b1e` memory/metrics/plan status; `c4c83d9` handoff report; `94fbdc3` staged blob/binary/env + committed push tests (audit 2); `451f57c` workflow contract/high-risk validator (audit 2); `e6b8b26` high-risk/checklist/real checks (audit 2); `1d6ad0f` report round 2 fixes; `2d5ad27` pending push-range scan/clean-branch push/extended scanner+tests (audit 3); commit cập nhật report này là commit con cuối trên branch (xem `git log --oneline 9514423..HEAD`).
- **Rollback:** `git revert <sha>` từng commit hoặc bỏ branch `feature/guardrail-hardening`; host config khôi phục từ backup trong OS temp; không có thay đổi dữ liệu DOAU.
- **Remote state:** branch chưa có upstream (`git status -sb` chỉ `## feature/guardrail-hardening`); `origin/main` local ref = `aaef913`; không có `refs/remotes/origin/feature/guardrail-hardening`; chưa push/merge.

## 5. Verification (evidence)

| Command / check | Result | Evidence |
|---|---|---|
| `verify-hub.ps1` | PASS (exit 0) | `[PASS] Hub graph validation complete` |
| `evals/run-evals.ps1` | PASS (exit 0, 116 PASS / 0 FAIL) | 8 checklists + static guard checks + YAML structural validation + real git check-ignore + push script regression tests |
| `hub-doctor.ps1` | PASS (failed=0, warnings=2) | WARN: wildcard edit allow cần runtime permission test (edit-deny đã test PASS); WARN: `vjc-corporate-fin` thiếu workspace (cũ). Static: deny edit anchored `/**` 5 vùng DOAU, ask shell DOAU, ask git add variants, agents/commands, router fixtures 25 cases |
| Workflow structural validator | PASS | `python evals/validate_workflows.py` -> `Workflow structural validation OK (5 files)` |
| Push script regression tests (committed) | PASS | `agent-runtime/tools/tests/push-to-github.tests.ps1`: **55 PASS, 0 FAIL, 1 SKIP** (symlink privilege). Gồm DryRun index SHA-256 unchanged; detect/block `.env`/`prod.env`/`prod.env.local`/DOAU xlsx/`.sql`/AWS/Bearer/URI/quoted passphrase/DB_PASS/prefixed secret/binary NUL/UTF-16LE/>5MB; reject `.`/dir/glob/missing; pre-staged index; explicit commit đúng 4 file gồm `report[1].txt`; **local bare remote**: clean-branch push commit đã có, DryRun không đổi remote, `CONFIRM_PUSH=no` abort, pending commit chứa secret bị chặn + không push, `-AllowMain` + `CONFIRM_MAIN_PUSH=no` abort, gitlink block |
| Scanner self-check on new tooling | PASS | Temp repo copy `push_to_github.ps1` + test file: DryRun candidate scan -> `[OK] No sensitive content found` (test fixtures built runtime from fragments) |
| Runtime permission test (edit deny) | PASS | Temp probe `.../Dan on food/DOAU/01_raw_drop/probe.txt`: edit tool trả `permission.rejected: edit`, file giữ `original`; probe đã xóa; config unchanged |
| JSON parse / `opencode.jsonc` | PASS | all JSON OK; `opencode.jsonc` permissions=46 |
| `git check-ignore` + tracked ignored | PASS | `.env`, `prod.env`, `DOAU_*`, `01_raw_drop/`, `config.pem` ignored; `.env.example` tracked không bị ignore; `git ls-files -ci --exclude-standard` = 0 |
| Encoding | PASS | Repo changed files + 16 host config files: UTF-8 no BOM, LF, final newline (raw output trong verification bundle round 4) |
| Clarify demo | PASS | Trước khi lập plan đã hỏi 4 câu làm rõ phạm vi/DOAU/high-risk/push script; không đoán |

**Key file:line evidence:**
- Contract/high-risk rule: `agent-runtime/rules/01-task-contract.md:10,20`; change safety/DOAU/staged blob scan: `agent-runtime/rules/02-change-safety.md:7,17`.
- Push path validation: `push_to_github.ps1:47`; push-range exclude/scan: `push_to_github.ps1:150,303,355`; staged-blob findings: `push_to_github.ps1:281`; path/content scanner: `push_to_github.ps1:183`.
- Workflow structural validation: `evals/validate_workflows.py:16,51,113,120`; evidence gates: `evals/run-evals.ps1:143,158,180`.
- Push regression tests: `agent-runtime/tools/tests/push-to-github.tests.ps1:227,246,257,271`.

**Residual limitations (chưa chứng minh được runtime):**
- Shell ask patterns (`*DOAU/...*`, `git add *`, ...) mới kiểm tra tĩnh; runtime edit-deny đã PASS nhưng shell ask cần user test một lệnh an toàn trong UI (ví dụ `git add .` trong scratch repo) để xác nhận prompt/deny hoạt động đúng.
- Shell ask pattern theo chuỗi lệnh có thể bị né bằng `cd` + đường dẫn tương đối hoặc script; rule always-on `02-change-safety.md` + pipeline gates vẫn bắt buộc.
- Symlink regression test bị SKIP trên máy này do Windows không cho tạo symlink không cần quyền; code đã chặn reparse point + mode `120000` + staged/pending blob scan.
- Chưa có model khác cho audit lần 2 (same-model limitation); high-risk cần user sign-off cuối trước merge/push.
- `when: high_risk` được enforce bằng rule 01 contract field + `validate_workflows.py` (YAML structure) + template handoff/ledger; chưa có workflow engine tự động chạy điều kiện step (orchestrator phải làm theo); chưa có validator tự động parse nội dung handoff/ledger.
- Code gates cần Python 3 + PyYAML (`python -m pip install pyyaml`); đã tài liệu hóa trong README/evals README và thông báo lỗi rõ ràng.

## 6. Independent review

- **Round 1 (fresh context, same model `DeepSeek V4.1 Flash 1214`):** `NEEDS_REVISION` — 2 Critical (`-Paths` nhận directory/`.`/glob bypass; pre-staged index không quét), 3 High (shell writes DOAU ngoài edit deny; doctor static yếu/không verify runtime; thiếu human sign-off record), 6 Medium, 5 Low. Đã sửa toàn bộ Critical/High + Medium/Low khả thi.
- **Round 2 (fresh context):** `NEEDS_REVISION` — 2 Critical (scanner bỏ qua binary/NUL; post-stage scan đọc working tree thay vì staged blob/symlink bypass), 2 High (credential regex bỏ sót tiền tố + env filenames; `design-review` thiếu `human_signoff` + chưa validate `when: high_risk`), 4 Medium (validator substring tĩnh; DOAU runtime chưa test; chưa commit push tests; contract outputs thiếu field), 3 Low (`agent_checklist` chưa nối; gitlink regex bỏ sót newly-added; metrics/raw evidence sai). Đã sửa + thêm regression tests/validator.
- **Round 3 (fresh context):** `NEEDS_REVISION` — 1 High (push script không push được clean branch đã commit + không quét commit range sắp push), 4 Medium (push path chưa được test với remote; scanner blind spots `DB_PASS`/URI/Bearer/quoted passphrase/`*.env.*`; đọc file/blob trước khi check >5MB; test fixture chứa literal secret-shaped strings), 4 Low (bằng chứng lệch PASS count/commit list/duplicate README/encoding host; literal pathspec cho tên có `[]`; host permission residual; thiếu prerequisite Python+PyYAML). **Đã xử lý round 3:** push script quét commit range thực tế + push clean branch + hỗ trợ local bare remote; tests mở rộng lên 55 case gồm push/confirmation/abort/pending-secret; scanner thêm patterns/env/large-size-before-read; fixture build runtime; README prerequisite; `--literal-pathspecs`; report/evidence cập nhật.
- **Round 4 (final fresh re-audit):** `PENDING` — cập nhật verdict sau khi reviewer mới hoàn tất.
- **Audit misses (honest):** Round 1 bỏ sót lỗi round 2 (binary skip, staged-blob/symlink, credential/env prefix, design-review signoff, validator/tests/contract outputs/agent_checklist/gitlink regex). Round 2 bỏ sót lỗi round 3 (clean-branch push/commit-range scan, push path runtime tests, scanner blind spots, size-before-read, literal fixtures, evidence mismatch). Prevention added: `02-change-safety.md` rule line, rule 01 high-risk field, `validate_workflows.py`, `push-to-github.tests.ps1`, complete contract outputs, expanded scanner patterns + size checks, commit-range scan + remote tests, README prerequisites.
- Same-model limitation: yes (fresh context nhưng cùng model cho cả 3 vòng; cần model khác khi có).

## 7. Human sign-off

- **Implementation approval (high-risk):** user — 2026-12-24 — message "run plan fot all tiêu chí" sau khi plan nêu rõ thay đổi host config + DOAU protection + push script; 4 câu làm rõ đã được trả lời.
- **Merge/push approval:** **NOT YET** — branch chưa merge/push; cần user xác nhận "yes" riêng trước khi push/merge (theo plan mục 9.5).

## 8. Metrics

- Escaped bugs after merge: 0
- Rework needed: Yes — 3 audit rounds returned NEEDS_REVISION; fixes + regression tests applied after each
- Audit misses: Round 1 missed defects found in round 2 (2 Critical, 2 High, Medium/Low); Round 2 missed defects found in round 3 (1 High, 4 Medium, 4 Low). Prevention recorded as rule lines/validator/tests/scanner updates above.
- Benchmark log updated: Yes (`evals/benchmarks/benchmark-log.md`, row cho task này)

## 9. Open issues / next steps

- Chạy runtime shell-ask test an toàn trong UI (ví dụ `git add .` trong scratch repo) để xác nhận prompt/deny; edit-deny đã PASS runtime trong temp path có space.
- Nếu có model khác, chạy audit lần 2 bằng model đó cho high-risk.
- Chờ final fresh re-audit round 4; user xem handoff + audit, xác nhận merge/push nếu đồng ý.
- (Tùy chọn) tạo `.hub-project` marker trong workspace DOAU nếu được phép ghi file ngoài workspace.

## 10. Memory updates

- [x] `agent-memory/projects/doau/decisions.md` — ADR-007
- [x] `agent-memory/projects/doau/context.md` — Do NOT + pipeline-only rules
- [x] `agent-memory/global/learned-patterns.md` — PATTERN-009 3-layer enforcement
- [x] `evals/benchmarks/benchmark-log.md` — metrics row
- [ ] `bugs.md` — không có bug production nào thoát ra (không cần; lưu ý working tree hiện có thay đổi BUG-005/006 của task DOAU khác, không thuộc task này nên không đụng tới)
