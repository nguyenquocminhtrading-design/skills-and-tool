# Handoff — Guardrail giảm rủi ro AI code (7 nguyên tắc)

> **Date:** 2026-12-24 → 2026-12-25 | **Task:** Guardrail hardening (Hub v4.0) | **Route:** `feature_build_end_to_end`
> **Branch:** `feature/guardrail-hardening` | **Base commit:** `9514423` | **Status:** partial — chờ final fresh re-audit round 5 + user duyệt merge/push
> **High-risk:** Yes (đổi host permission, DOAU protected-path controls, push script)

## 1. Summary

- Thêm 4 always-on rules (`01-task-contract`, `02-change-safety`, `14-independent-audit`, `15-learning-metrics`), cập nhật `00-guardrails`/`13-testing`; mở rộng template plan/handoff/audit-report + checklist `agent-workflow` + benchmark metrics.
- Gắn gate contract/10 field + `high_risk`, branch, verify, independent review, `human_signoff` (`when: high_risk`; data-audit luôn bắt buộc) vào 5 workflow YAML + 4 skill guides; `validate_workflows.py` parse YAML thật + enforce thứ tự step/reviewer agent/checklist/contract fields.
- Siết host config: deny edit 5 vùng DOAU protected + ask shell chạm vùng đó + ask `git add` variants + `git branch -M/-m main`; cập nhật agents/commands/global AGENTS; runtime edit-deny đã test PASS trên temp path có space.
- Viết lại `push_to_github.ps1`: explicit leaf-file staging (`--literal-pathspecs`), từ chối dirty index, quét staged blob thực tế, quét **commit range sắp push** (hỗ trợ clean branch đã commit), chặn mọi origin khác expected nếu thiếu `CONFIRM_REMOTE=yes` (HTTP(S)/SSH/local), chặn junction/symlink/reparse ancestor, chặn binary/NUL/UTF-16/UTF-32, `.env*`/`*.env.*`, credential tiền tố/Bearer/URI/quoted passphrase, file `.xls/.ods/.tsv`, commit message nhạy cảm, đọc size trước khi load; regression tests 66 ok / 0 fail / 1 SKIP (symlink privilege).
- Có 4 vòng audit độc lập trả `NEEDS_REVISION`; đã sửa toàn bộ Critical/High/Medium và Low khả thi sau từng vòng; chờ final fresh re-audit round 5.

## 2. Task contract & clarification

- **Goal:** biến 7 nguyên tắc giảm rủi ro AI code thành rule + gate + kiểm tra tự động; áp dụng cho hub + host config.
- **Clarifying questions asked before plan (2026-12-24):** 4 câu hỏi + trả lời của user:
  1. Phạm vi plan -> **Hub + host config** (`~/.config/opencode/opencode.jsonc`, `agents/`, `commands/`).
  2. Enforcement vùng DOAU protected -> **deny edit trực tiếp + chỉ chạy pipeline**.
  3. Audit lần 2 high-risk -> **human sign-off + model khác khi có**.
  4. Sửa `push_to_github.ps1` -> **có** (bỏ blind staging, không push thẳng main, quét nhạy cảm, dry-run không đổi index).
- **Acceptance criteria:** 7/7 nguyên tắc có rule + gate + kiểm tra tự động; hỏi lại khi mô tả mơ hồ; DOAU deny edit + pipeline-only; push script an toàn kể cả clean-branch push + push range + origin confirmation; template/handoff đầy đủ; high-risk có human sign-off + model khác khi có; validators PASS.
- **Scope deviations:** thêm `AGENTS.md` sync layer 17/18 + contract gate; thêm `reports/` handoff; validator workflow dùng **Python 3 + PyYAML đã có sẵn trong môi trường** (không cài package mới; nếu user không muốn prerequisite này có thể thay bằng fallback stdlib check); không tạo marker `.hub-project` trong DOAU.
- **Clarify demo note:** kịch bản demo scripted `"làm báo cáo tháng đi"` trong plan không chạy riêng; thay bằng 4 câu hỏi làm rõ thực tế trước khi lập plan (real behavior, đã ghi trong `clarifications.md`); router vẫn chỉ keyword-based nên rule 01/skill/command handle phần hỏi lại ngữ nghĩa.

## 3. Changes

| Path | Action | Why |
|---|---|---|
| `agent-runtime/rules/01-task-contract.md`, `02-change-safety.md`, `14-independent-audit.md`, `15-learning-metrics.md` | new | 7 nguyên tắc: contract/clarify/high-risk, guardrail/branch/DOAU/staged-blob scan, audit độc lập, học từ lỗi + metrics |
| `agent-runtime/rules/00-guardrails.md`, `13-testing.md` | edit | cross-reference rules mới; bắt buộc evidence test/lint/typecheck/build/app + `file:line` |
| `agent-runtime/templates/plan.md`, `handoff.md`, `evals/templates/handoff.md`, `audit-report.md` | edit | contract fields (gồm high-risk), verification evidence, rollback, independent review, human sign-off |
| `evals/checklists/agent-workflow.md`, `code-quality.md`, `evals/benchmarks/benchmark-log.md` | new/edit | checklist 7 nguyên tắc; metrics escaped bugs/rework/audit misses; seeded-bug recall; row task này đã cập nhật tới round 4 |
| `agent-runtime/workflows/*.yaml` (5 files) | edit | contract 10 field + `no_open_questions`, `high_risk`; branch/verify; independent review bởi `hub-reviewer`; `human_signoff` (`when: high_risk`, data-audit unconditional); domain `checklist` + `agent_checklist` |
| `agent-runtime/skills/hub-{workflow,router,code-rules,file-rules}/SKILL.md` | edit | contract-first, hỏi khi mơ hồ, branch, evidence, audit fresh context, load cả `agent_checklist` |
| `push_to_github.ps1` | rewrite | explicit leaf staging + literal pathspecs, dirty-index refuse, staged-blob scan, pending-commit range scan, clean-branch push, **origin mismatch luôn cần CONFIRM_REMOTE=yes**, junction/reparse ancestor reject, scanner binary/UTF-16/env/credential/Bearer/URI/commit-message/size-before-read, main/gitlink/symlink block, DryRun purity, local bare remote support |
| `.gitignore` | new | chặn secrets + dữ liệu tài chính/DOAU (`.env*`, `*.env`, `*.env.*`, DOAU dirs/files); `git ls-files -ci --exclude-standard` = 0 |
| `evals/run-evals.ps1`, `agent-runtime/tools/hub-doctor.ps1`, `verify-hub.ps1` | edit | gate mở rộng: checklist, workflow YAML structural validation, real `git check-ignore`, push regression tests, host permissions/agents/commands |
| `evals/validate_workflows.py` | new | parse YAML + assert 10 contract outputs, `no_open_questions`, domain + agent checklist, independent review dùng `hub-reviewer` và đúng thứ tự review < human_signoff < handoff, `human_signoff` semantics |
| `agent-runtime/tools/tests/push-to-github.tests.ps1` | new | regression tests repo tạm + local bare remote (66 ok/0 fail/1 skip): DryRun index hash, sensitive patterns/binary/UTF-16/large/env.*/tsv, path bypass, junction, pre-staged index, commit message scan, explicit commit incl brackets, clean-branch push with CONFIRM_REMOTE, pending-commit sensitive block, SSH/local origin refusal, push/main confirm aborts, gitlink, mode-120000 pending symlink |
| `README.md`, `evals/README.md`, `agent-runtime/README.md`, `AGENTS.md`, `agent-runtime/ledger/README.md` | edit | tài liệu hóa 7 nguyên tắc, push an toàn, prerequisite Python+PyYAML, origin confirmation; AGENTS sync layer 17/18 + hard rules; ledger schema high_risk/human_signoff |
| `agent-memory/projects/doau/context.md`, `decisions.md`, `agent-memory/global/learned-patterns.md` | edit | ADR-007, DOAU pipeline-only rule, PATTERN-009 3-layer enforcement |
| Host config ngoài workspace: `opencode.jsonc`, `agents/*.md`, `commands/*.md`, global `AGENTS.md` | edit (backup trước) | permissions DOAU (47 rules) + git add/main asks (gồm `git branch -m main`); agents/commands clarify/contract/fresh-review/checklist loading/signoff |

## 4. Branch & commits

- Branch: `feature/guardrail-hardening` (từ `main` @ `9514423`), chưa có upstream/pushed, chưa merge.
- Commits nhỏ: `d2f1f81` plan; `1a07ba8` rules/templates/checklists; `98d1d92` workflows/skills; `47eb5da` push script + gitignore; `8ee62b5` validators/doctor/docs; `45676d2` push script hardening (audit 1); `c468d6e` workflow/doc/validator fixes (audit 1); `1a26b1e` memory/metrics/plan status; `c4c83d9` handoff report; `94fbdc3` staged blob/binary/env + committed push tests (audit 2); `451f57c` workflow contract/high-risk validator (audit 2); `e6b8b26` high-risk/checklist/real checks (audit 2); `1d6ad0f` report round 2 fixes; `2d5ad27` pending push-range scan/clean-branch push/extended scanner+tests (audit 3); `b5a628b` self-match fixture fix + report round 3; `0d292d7` origin CONFIRM_REMOTE/junction/commit-message/extensions (audit 4); `bd01fd8` workflow ordering validator + metrics row update (audit 4); `f98f2cf` report round 4 fixes; `53f2bec` removes unrelated DOAU metrics row accidentally staged, keeping it uncommitted in working tree; commit cập nhật report này là commit con cuối trên branch (xem `git log --oneline 9514423..HEAD`).
- **Rollback:** `git revert <sha>` từng commit hoặc bỏ branch `feature/guardrail-hardening`; host config khôi phục từ backup trong OS temp (copy sang vị trí durable trước khi merge); không có thay đổi dữ liệu DOAU.
- **Remote state:** branch chưa có upstream (`git status -sb` chỉ `## feature/guardrail-hardening`); `origin/main` local ref = `aaef913`; không có `refs/remotes/origin/feature/guardrail-hardening`; chưa push/merge.
- **Ghi chú working tree:** 2 file có thay đổi chưa commit (`agent-memory/projects/doau/bugs.md`, `evals/checklists/agent-workflow.md`) là công việc đồng thời của task DOAU khác (BUG-005/006), **không thuộc task này**, không stage/commit; `evals/benchmarks/benchmark-log.md` cũng có row DOAU của task khác chưa commit (đã giữ nguyên, chỉ commit đúng row của task này). Clean-checkout của HEAD vẫn pass validators (raw output trong verification bundle round 5).

## 5. Verification (evidence)

| Command / check | Result | Evidence |
|---|---|---|
| `verify-hub.ps1` | PASS (exit 0) | `[PASS] Hub graph validation complete` |
| `evals/run-evals.ps1` | PASS (exit 0, 116 PASS / 0 FAIL) | 8 checklists + static guard checks + YAML structural validation + real git check-ignore + push script regression tests |
| `hub-doctor.ps1` | PASS (failed=0, warnings=2) | WARN: wildcard edit allow cần runtime permission test (edit-deny đã test PASS); WARN: `vjc-corporate-fin` thiếu workspace (cũ). Static: deny edit anchored `/**` 5 vùng DOAU, ask shell DOAU, ask git add variants + `git branch -M/-m main`, agents/commands, router fixtures 25 cases |
| Workflow structural validator | PASS | `python evals/validate_workflows.py` -> `Workflow structural validation OK (5 files)`; có check reviewer agent + thứ tự step |
| Push script regression tests (committed) | PASS | `agent-runtime/tools/tests/push-to-github.tests.ps1`: **66 ok, 0 fail, 1 skip** (symlink privilege). Gồm DryRun index SHA-256 unchanged + remote unchanged; detect/block `.env`/`prod.env`/`prod.env.local`/DOAU xlsx/`.sql`/AWS/Bearer/URI/quoted passphrase/DB_PASS/prefixed secret/binary NUL/UTF-16LE/>5MB/`.tsv`; reject `.`/dir/glob/missing/**junction**; pre-staged index; **credential commit message** bị chặn + unstage; explicit commit đúng 4 file gồm `report[1].txt`; local bare remote: **SSH/local origin khác expected bị từ chối nếu thiếu CONFIRM_REMOTE**; clean-branch push commit đã có với `CONFIRM_REMOTE=yes`; DryRun không đổi remote; `CONFIRM_PUSH=no` abort; pending commit chứa secret bị chặn + không push; `-AllowMain` + `CONFIRM_MAIN_PUSH=no` abort; gitlink block; mode-120000 pending symlink bị phát hiện |
| Scanner self-check on new tooling | PASS | Temp repo copy `push_to_github.ps1` + test file: DryRun candidate scan -> `[OK] No sensitive content found` (fixtures dựng runtime) |
| Runtime permission test (edit deny) | PASS | Temp probe `.../Dan on food/DOAU/01_raw_drop/probe.txt`: edit tool trả `permission.rejected: edit`, file giữ `original`; probe đã xóa; config unchanged |
| JSON parse / `opencode.jsonc` | PASS | all JSON OK; `opencode.jsonc` permissions=47 |
| `git check-ignore` + tracked ignored | PASS | `.env`, `prod.env`, `DOAU_*`, `01_raw_drop/`, `config.pem` ignored; `.env.example` tracked không bị ignore; `git ls-files -ci --exclude-standard` = 0 |
| Encoding | PASS | Repo changed files + 16 host config files (14 modified + 2 unchanged `hub-me`/`hub-remember`): UTF-8 no BOM, LF, final newline (raw output trong verification bundle round 5) |
| Clean-HEAD worktree validators | PASS | `git worktree add --detach <temp> HEAD` -> `verify-hub.ps1`, `run-evals.ps1`, `validate_workflows.py`, push tests PASS trên checkout sạch (raw output trong verification bundle round 5) |
| Clarify demo | PASS | Trước khi lập plan đã hỏi 4 câu làm rõ phạm vi/DOAU/high-risk/push script; không đoán (xem note ở mục 2) |

**Key file:line evidence:**
- Contract/high-risk rule: `agent-runtime/rules/01-task-contract.md:10,20`; change safety/DOAU/staged blob scan: `agent-runtime/rules/02-change-safety.md:7,17`.
- Push path/confinement: `push_to_github.ps1:47,62`; push-range exclude/scan: `push_to_github.ps1:164,317,369`; staged-blob findings: `push_to_github.ps1:295`; scanner: `push_to_github.ps1:197`; commit-message scan: `push_to_github.ps1:658`; origin confirmation/push target: `push_to_github.ps1:745,759`.
- Workflow structural validation: `evals/validate_workflows.py:46,87,128,174,181`; evidence gates: `evals/run-evals.ps1:143,158,180`.
- Push regression tests: `agent-runtime/tools/tests/push-to-github.tests.ps1:191,198,212,258,275,308,340`.

**Residual limitations (chưa chứng minh được runtime):**
- Shell ask patterns (`*DOAU/...*`, `git add *`, `git branch -M/-m main`) mới kiểm tra tĩnh; runtime edit-deny đã PASS nhưng shell ask cần user test một lệnh an toàn trong UI (ví dụ `git add .` trong scratch repo, một lệnh harmless chạm path DOAU) để xác nhận prompt/deny hoạt động đúng. Nếu engine coi `*` là glob rộng, `git add *` có thể prompt cho mọi lệnh `git add <file>` (chấp nhận để an toàn).
- Shell ask pattern theo chuỗi lệnh có thể bị né bằng `cd` + đường dẫn tương đối hoặc script; rule always-on `02-change-safety.md` + pipeline gates vẫn bắt buộc.
- Symlink tạo thật bị SKIP trên máy này do Windows không cho tạo symlink không cần quyền; đã test junction thật (mklink /J) PASS + mode `120000` pending commit qua `git update-index --cacheinfo` PASS.
- Chưa có model khác cho audit (same-model limitation); high-risk cần user sign-off cuối trước merge/push.
- `when: high_risk` được enforce bằng rule 01 contract field + `validate_workflows.py` (YAML structure + ordering/agent) + template handoff/ledger; chưa có workflow engine tự động chạy điều kiện step (orchestrator phải làm theo); chưa có validator tự động parse nội dung handoff/ledger.
- Code gates cần Python 3 + PyYAML (`python -m pip install pyyaml`) — đã có sẵn trong môi trường, chưa cài package mới; đã tài liệu hóa trong README/evals README và thông báo lỗi rõ ràng.

## 6. Independent review

- **Round 1 (fresh context, same model `DeepSeek V4.1 Flash 1214`):** `NEEDS_REVISION` — 2 Critical (`-Paths` nhận directory/`.`/glob bypass; pre-staged index không quét), 3 High (shell writes DOAU ngoài edit deny; doctor static yếu/không verify runtime; thiếu human sign-off record), 6 Medium, 5 Low. Đã sửa toàn bộ Critical/High + Medium/Low khả thi.
- **Round 2 (fresh context):** `NEEDS_REVISION` — 2 Critical (scanner bỏ qua binary/NUL; post-stage scan đọc working tree thay vì staged blob/symlink bypass), 2 High (credential regex bỏ sót tiền tố + env filenames; `design-review` thiếu `human_signoff` + chưa validate `when: high_risk`), 4 Medium (validator substring tĩnh; DOAU runtime chưa test; chưa commit push tests; contract outputs thiếu field), 3 Low (`agent_checklist` chưa nối; gitlink regex bỏ sót newly-added; metrics/raw evidence sai). Đã sửa + thêm regression tests/validator.
- **Round 3 (fresh context):** `NEEDS_REVISION` — 1 High (push script không push được clean branch đã commit + không quét commit range sắp push), 4 Medium (push path chưa được test với remote; scanner blind spots `DB_PASS`/URI/Bearer/quoted passphrase/`*.env.*`; đọc file/blob trước khi check >5MB; test fixture chứa literal secret-shaped strings), 4 Low (bằng chứng lệch PASS count/commit list/duplicate README/encoding host; literal pathspec cho tên có `[]`; host permission residual; thiếu prerequisite Python+PyYAML). Đã xử lý.
- **Round 4 (fresh context):** `NEEDS_REVISION` — 1 High (origin non-HTTP/SSH khác expected bị push không cần confirmation), 2 Medium (branch HEAD/worktree có deliverable chưa commit + metrics row stale; chỉ check reparse leaf, không check junction ở ancestor), 5 Low (`.xls/.ods/.tsv`/commit message/symlink runtime test; validator chưa check ordering/agent; evidence count/ledger/PyYAML/demo; operator pre-push instructions; shell ask runtime/`git branch -m main`). **Đã xử lý round 4:** mọi origin khác expected cần `CONFIRM_REMOTE=yes` + test SSH/local refusal + print origin; `Test-ReparseInPath` check từng component + test junction; `.xls/.ods/.tsv` + scan commit message + mode-120000 pending symlink test; validator assert first-step/reviewer agent/order/handoff last; benchmark row + handoff/evidence cập nhật + ledger; clean-HEAD worktree validators; operator checklist; host add `git branch -m main`; ghi rõ file không thuộc task (bugs/checklist DOAU) không commit.
- **Round 5 (final fresh re-audit):** `PENDING` — cập nhật verdict sau khi reviewer mới hoàn tất.
- **Audit misses (honest):** Round 1 bỏ sót lỗi round 2; Round 2 bỏ sót lỗi round 3; Round 3 bỏ sót lỗi round 4 (origin confirmation, junction ancestor, benchmark/evidence/operator nits). Prevention đã thêm: origin test + rule docs, junction containment test, workflow ordering validator, benchmark row, operator checklist, prerequisite docs.
- Same-model limitation: yes (fresh context nhưng cùng model cho cả 4 vòng; cần model khác khi có).

## 7. Human sign-off

- **Implementation approval (high-risk):** user — 2026-12-24 — message "run plan fot all tiêu chí" sau khi plan nêu rõ thay đổi host config + DOAU protection + push script; 4 câu làm rõ đã được trả lời.
- **Merge/push approval:** **NOT YET** — branch chưa merge/push; cần user xác nhận "yes" riêng trước khi push/merge (theo plan mục 9.5).

## 8. Metrics

- Escaped bugs after merge: 0
- Rework needed: Yes — 4 audit rounds returned NEEDS_REVISION; fixes + regression tests applied after each
- Audit misses: Round 1 missed round 2 defects; Round 2 missed round 3 defects; Round 3 missed round 4 defects (1 High origin confirmation, 2 Medium junction/evidence, 5 Low). Prevention recorded as rule lines/validator/tests/scanner/operator checklist updates above.
- Benchmark log updated: Yes (`evals/benchmarks/benchmark-log.md` row task này đã commit; row DOAU khác đang uncommitted của task khác được giữ nguyên)

## 9. Open issues / next steps

- **Pre-push/merge checklist (bắt buộc trước khi merge/push):**
  1. Chạy smoke test UI an toàn: `git add .` trong scratch repo + một lệnh harmless chạm path DOAU để xác nhận shell `ask`; edit-deny đã PASS runtime.
  2. Copy backup host config trong OS temp sang vị trí durable/rollback; xác nhận backup trước khi merge.
  3. Chạy `powershell -File push_to_github.ps1 -DryRun` trên branch thật (hoặc `git worktree` clean HEAD) và review `[BLOCK]` output; working tree hiện có file DOAU khác chưa commit nên nếu dùng script phải truyền `-Paths` tường minh (không dùng no-Paths) hoặc commit/merge trên checkout sạch.
  4. Kiểm tra `git remote get-url origin` là HTTPS expected; nếu khác phải có `CONFIRM_REMOTE=yes` rõ ràng; push cần `CONFIRM_PUSH=yes`/prompt; `main` cần `-AllowMain` + `CONFIRM_MAIN_PUSH=yes`.
  5. Nếu có model khác, chạy audit lần 2 bằng model đó cho high-risk; sau đó user xem handoff + audit, xác nhận "yes" merge/push.
- Chạy final fresh re-audit round 5; user xem handoff + audit, xác nhận merge/push nếu đồng ý.
- Eval gate: `evals/run-evals.ps1` (yêu cầu Python 3 + PyYAML đã có sẵn; `python -m pip install pyyaml` nếu thiếu) + `evals/validate_workflows.py` + `agent-runtime/tools/tests/push-to-github.tests.ps1`.
- Ledger entry: `agent-runtime/ledger/2026-12-25-guardrail-hardening.json` (gitignored).
- Ghi chú commit `53f2bec`: tách row DOAU của task khác khỏi commit guardrail; row đó vẫn nằm trong working tree dạng uncommitted (không mất).
- (Tùy chọn) tạo `.hub-project` marker trong workspace DOAU nếu được phép ghi file ngoài workspace.

## 10. Memory updates

- [x] `agent-memory/projects/doau/decisions.md` — ADR-007
- [x] `agent-memory/projects/doau/context.md` — Do NOT + pipeline-only rules
- [x] `agent-memory/global/learned-patterns.md` — PATTERN-009 3-layer enforcement
- [x] `evals/benchmarks/benchmark-log.md` — metrics row task này (commit `bd01fd8`)
- [x] `agent-runtime/ledger/2026-12-25-guardrail-hardening.json` — run ledger entry
- [ ] `bugs.md` — không có bug production nào thoát ra (không cần; file `agent-memory/projects/doau/bugs.md` đang có thay đổi BUG-005/006 của task DOAU khác, không thuộc task này nên không đụng tới)
