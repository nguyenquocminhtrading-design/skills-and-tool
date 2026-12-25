# Handoff — Guardrail giảm rủi ro AI code (7 nguyên tắc)

> **Date:** 2026-12-24 → 2026-12-25 | **Task:** Guardrail hardening (Hub v4.0) | **Route:** `feature_build_end_to_end`
> **Branch:** `feature/guardrail-hardening` | **Base commit:** `9514423` | **Status:** partial — chờ final fresh re-audit round 7 trên **sanitized bundle** + user duyệt merge/push
> **High-risk:** Yes (đổi host permission, DOAU protected-path controls, push script)

## 1. Summary

- Thêm 4 always-on rules (`01-task-contract`, `02-change-safety`, `14-independent-audit`, `15-learning-metrics`), cập nhật `00-guardrails`/`13-testing`; mở rộng template plan/handoff/audit-report + checklist `agent-workflow` + benchmark metrics.
- Gắn gate contract/10 field + `high_risk`, branch, verify, independent review (`hub-reviewer`), `human_signoff` (`when: high_risk`; data-audit unconditional) vào 5 workflow YAML + 4 skill guides; `validate_workflows.py` parse YAML thật + dataflow inputs/outputs/ordering/reviewer agent/checklist/contract fields.
- Siết host config: deny edit 5 vùng DOAU protected + ask shell chạm vùng đó + ask `git add` variants (`.*`, `*`, `:/*`, `-f`, `--force`, `stage`, `-C ... add`) + `git branch -M/-m main`; cập nhật agents/commands/global AGENTS; runtime edit-deny đã test PASS trên temp path có space.
- Viết lại `push_to_github.ps1`: explicit leaf staging (`--literal-pathspecs`), từ chối dirty index, quét staged blob thực tế, quét **blob + commit message trong push range** kèm attribution `commit=... blob=...`, clean branch push được commit đã có, kiểm tra **fetch URL + effective push URL** (`get-url --push --all`, chặn `pushurl`/`pushInsteadOf` nếu thiếu `CONFIRM_REMOTE=yes`), chặn junction/symlink/reparse ancestor, scanner binary/NUL/UTF-16/UTF-32, `.env*`/`.env-*`/`.ppk/.jks/.keystore`, credential kể cả JSON/YAML quoted key + `*_KEY`, Bearer/URI/quoted passphrase, `.xls/.ods/.tsv`, email regex an toàn với SSH URL (`git@host:path`/`ssh://...` không bị bắt nhầm), bỏ qua candidate deletion paths, size-before-read; `-DryRun` exit 1 khi có finding **hoặc blocker** (main thiếu `-AllowMain`, tracked gitlink, pre-staged index); regression tests 84 ok / 0 fail / 1 SKIP (symlink privilege).
- Có 6 vòng audit độc lập trả `NEEDS_REVISION`; đã sửa toàn bộ Critical/High/Medium và Low khả thi sau từng vòng; chờ final fresh re-audit round 7 trên bundle đã sanitize (không kèm handoff/audit history theo rule 14).

## 2. Task contract & clarification

- **Goal:** biến 7 nguyên tắc giảm rủi ro AI code thành rule + gate + kiểm tra tự động; áp dụng cho hub + host config.
- **Clarifying questions asked before plan (2026-12-24):** 4 câu hỏi + trả lời của user:
  1. Phạm vi plan -> **Hub + host config** (`~/.config/opencode/opencode.jsonc`, `agents/`, `commands/`).
  2. Enforcement vùng DOAU protected -> **deny edit trực tiếp + chỉ chạy pipeline**.
  3. Audit lần 2 high-risk -> **human sign-off + model khác khi có**.
  4. Sửa `push_to_github.ps1` -> **có** (bỏ blind staging, không push thẳng main, quét nhạy cảm, dry-run không đổi index).
- **Acceptance criteria:** 7/7 nguyên tắc có rule + gate + kiểm tra tự động; hỏi lại khi mô tả mơ hồ; DOAU deny edit + pipeline-only; push script an toàn kể cả clean-branch push + push range + effective push URL; template/handoff đầy đủ; high-risk có human sign-off + model khác khi có; validators PASS; docs/handoff evidence trung thực; audit lần 2 nhận bundle sanitized (không có kết luận audit trước/handoff narrative).
- **Scope deviations:** thêm `AGENTS.md` sync layer 17/18 + contract gate; thêm `reports/` handoff; validator workflow dùng **Python 3 + PyYAML đã có sẵn trong môi trường** (không cài package mới; đã ghi prerequisite; nếu user không muốn prerequisite này có thể thay bằng fallback stdlib); không tạo marker `.hub-project` trong DOAU.
- **Clarify demo:** kịch bản demo scripted trong plan **không chạy riêng** — thay bằng 4 câu hỏi làm rõ thực tế trước khi lập plan (đã ghi trong `clarifications.md`); ghi nhận là "not run — substituted by pre-plan clarification", không claim PASS scripted demo.

## 3. Changes

| Path | Action | Why |
|---|---|---|
| `agent-runtime/rules/01-task-contract.md`, `02-change-safety.md`, `14-independent-audit.md`, `15-learning-metrics.md` | new | 7 nguyên tắc: contract/clarify/high-risk, guardrail/branch/DOAU/staged-blob scan, audit độc lập, học từ lỗi + metrics |
| `agent-runtime/rules/00-guardrails.md`, `13-testing.md` | edit | cross-reference rules mới; bắt buộc evidence test/lint/typecheck/build/app + `file:line` |
| `agent-runtime/templates/plan.md`, `handoff.md`, `evals/templates/handoff.md`, `audit-report.md` | edit | contract fields (gồm high-risk), verification evidence, rollback, independent review, human sign-off |
| `evals/checklists/agent-workflow.md`, `code-quality.md`, `evals/benchmarks/benchmark-log.md` | new/edit | checklist 7 nguyên tắc; metrics escaped bugs/rework/audit misses; seeded-bug recall; row task này cập nhật tới round 6 |
| `agent-runtime/workflows/*.yaml` (5 files) | edit | contract 10 field + `no_open_questions`, `high_risk`; branch/verify; independent review dùng `hub-reviewer`; `human_signoff` (`when: high_risk`, data-audit unconditional); inputs khớp outputs của bước trước (dataflow); domain `checklist` + `agent_checklist` |
| `agent-runtime/skills/hub-{workflow,router,code-rules,file-rules}/SKILL.md` | edit | contract-first, hỏi khi mơ hồ, branch, evidence, audit fresh context, load cả `agent_checklist` |
| `push_to_github.ps1` | rewrite | explicit leaf staging + literal pathspecs, dirty-index refuse, staged-blob scan, pending-commit range **blob + commit message** scan kèm commit/blob attribution, clean-branch push, effective fetch+push URL check, junction/reparse ancestor reject, scanner quoted JSON/YAML key/`*_KEY`/`.env-*`/`.ppk/.jks/.keystore`/Bearer/URI, SSH-safe email regex, deletion path skip, size-before-read, main/gitlink/symlink block, DryRun exit 1 on findings/blockers, local bare remote support |
| `.gitignore` | new | chặn secrets + dữ liệu tài chính/DOAU (`.env*`, `*.env`, `*.env.*`, `.env-*`, `*.env-*`, `.ppk/.jks/.keystore`, DOAU dirs/files); `git ls-files -ci --exclude-standard` = 0 |
| `evals/run-evals.ps1`, `agent-runtime/tools/hub-doctor.ps1`, `verify-hub.ps1` | edit | gate mở rộng: checklist, workflow YAML structural validation + dataflow, real `git check-ignore`, push regression tests, host permissions/agents/commands/gitignore |
| `evals/validate_workflows.py` | new | parse YAML + assert contract 10 outputs, `no_open_questions`, domain + agent checklist, review dùng `hub-reviewer`, đúng thứ tự review < human_signoff < handoff, handoff cuối, dataflow inputs từ output bước trước |
| `agent-runtime/tools/tests/push-to-github.tests.ps1` | new | regression tests repo tạm + local bare remote (84 ok/0 fail/1 skip): DryRun index/exit code, sensitive patterns (quoted key, `*_KEY`, `.env-*`, `.ppk`, `.tsv`, binary/UTF-16/large), SSH URL không bị flag email, path bypass, junction, pre-staged index, commit message scan, explicit commit incl brackets, clean-branch push with CONFIRM_REMOTE, SSH/local/pushurl/pushInsteadOf mismatch refusal, HTTP mismatch reset, DryRun remote untouched, CONFIRM_PUSH/CONFIRM_MAIN_PUSH abort, main push success, AllowSensitive positive path, pending commit message, gitlink, mode-120000 pending symlink |
| `README.md`, `evals/README.md`, `agent-runtime/README.md`, `AGENTS.md`, `agent-runtime/ledger/README.md` | edit | tài liệu hóa 7 nguyên tắc, push an toàn, DryRun exit code gồm blocker, prerequisite Python+PyYAML, origin/push URL confirmation; AGENTS sync layer 17/18 + hard rules; ledger schema high_risk/human_signoff |
| `agent-memory/projects/doau/context.md`, `decisions.md`, `agent-memory/global/learned-patterns.md` | edit | ADR-007, DOAU pipeline-only rule, PATTERN-009 3-layer enforcement |
| Host config ngoài workspace: `opencode.jsonc`, `agents/*.md`, `commands/*.md`, global `AGENTS.md` | edit (backup trước) | permissions DOAU (53 rules) + git add/main asks (gồm `git branch -m main`, `:*`, `-f`, `stage`, `-C`); agents/commands clarify/contract/fresh-review/checklist loading/signoff |

## 4. Branch & commits

- Branch: `feature/guardrail-hardening` (từ `main` @ `9514423`), chưa có upstream/pushed, chưa merge.
- Commits nhỏ: `d2f1f81` plan; `1a07ba8` rules/templates/checklists; `98d1d92` workflows/skills; `47eb5da` push script + gitignore; `8ee62b5` validators/doctor/docs; `45676d2` push script hardening (audit 1); `c468d6e` workflow/doc/validator fixes (audit 1); `1a26b1e` memory/metrics/plan status; `c4c83d9` handoff report; `94fbdc3` staged blob/binary/env + committed push tests (audit 2); `451f57c` workflow contract/high-risk validator (audit 2); `e6b8b26` high-risk/checklist/real checks (audit 2); `1d6ad0f` report round 2 fixes; `2d5ad27` pending push-range scan/clean-branch push/extended scanner+tests (audit 3); `b5a628b` self-match fixture fix + report round 3; `0d292d7` origin CONFIRM_REMOTE/junction/commit-message/extensions (audit 4); `bd01fd8` workflow ordering validator + metrics row update (audit 4); `f98f2cf` report round 4 fixes; `53f2bec` removes unrelated DOAU metrics row accidentally staged; `90a80cc` report note; `8190ccf` round 5 fixes; `080c28e` report round 5; `cc6c7d8` benchmark row round 5; `e1a82a5` report note; `25e647a` round 6 fixes (SSH-safe email regex, commit/blob attribution, deletion skip, dry-run blockers, pushInsteadOf test); `6e18400` (`new update`, commit của task DOAU đồng thời) thêm bugs/checklist/benchmark row DOAU vào branch này — không phải phần guardrail nhưng được giữ nguyên; `6fc4d8e` report/metrics round 6; commit cập nhật report cuối cùng (HEAD) là commit con cuối trên branch (xem `git log --oneline 9514423..HEAD`).
- **Rollback:** `git revert <sha>` từng commit hoặc bỏ branch `feature/guardrail-hardening`; host config khôi phục từ backup trong OS temp (copy sang vị trí durable trước khi merge); không có thay đổi dữ liệu DOAU.
- **Remote state:** branch chưa có upstream (`git status -sb` chỉ `## feature/guardrail-hardening`); `origin/main` local ref = `aaef913`; không có `refs/remotes/origin/feature/guardrail-hardening`; chưa push/merge.
- **Ghi chú working tree / commit đồng thời:** commit `6e18400` (`new update`) của task DOAU đồng thời đã landed trên branch này, gồm `agent-memory/projects/doau/bugs.md` (BUG-005/006), 1 dòng checklist `evals/checklists/agent-workflow.md`, và row DOAU trong `evals/benchmarks/benchmark-log.md`. Đây **không phải phần guardrail** nhưng được giữ nguyên (không rewrite/xóa); working tree hiện sạch; self-scan snapshot toàn bộ file thay đổi `9514423..HEAD` (gồm các file này) cho kết quả `[OK]`/exit 0; clean-checkout HEAD pass validators (raw output trong verification bundle).

## 5. Verification (evidence)

| Command / check | Result | Evidence |
|---|---|---|
| `verify-hub.ps1` | PASS (exit 0) | `[PASS] Hub graph validation complete` |
| `evals/run-evals.ps1` | PASS (exit 0, 116 PASS / 0 FAIL) | 8 checklists + static guards + YAML structural/dataflow validation + real git check-ignore + push script regression tests |
| `hub-doctor.ps1` | PASS (failed=0, warnings=2) | WARN: wildcard edit allow cần runtime permission test (edit-deny đã test PASS); WARN: `vjc-corporate-fin` thiếu workspace (cũ). Static: permission deny edit anchored `/**` 5 vùng DOAU, ask shell DOAU, ask git add variants + `git branch -M/-m main`, agents/commands, gitignore behavior, router fixtures 25 cases |
| Workflow structural validator | PASS | `python evals/validate_workflows.py` -> `Workflow structural validation OK (5 files)`; dataflow + reviewer agent + ordering |
| Push script regression tests (committed) | PASS | `agent-runtime/tools/tests/push-to-github.tests.ps1`: **84 ok, 0 fail, 1 skip** (symlink privilege); chi tiết cases trong mục 3 và `verification.txt` |
| Actual hub branch `-DryRun` (raw) | exit 1 (đúng thiết kế) | Raw output đầy đủ trong `branch-dryrun.txt` (tạo tại HEAD cuối, có dòng `EXIT_CODE`); working tree sạch sau commit `6e18400` nên candidate scan không có finding; pending range báo findings có attribution `(commit=..., blob=...)` từ **các version cũ trong lịch sử branch** + **file có sẵn trong main-ahead commits** (README/handoff/test cũ, graphify/paper-qa docs/images/emails, router/registry...); không có finding nào từ nội dung hiện tại của file guardrail (xem self-scan dưới) |
| Self-scan raw trên snapshot file thay đổi | PASS (exit 0) | Temp repo chỉ chứa snapshot các file thay đổi `9514423..HEAD` (single commit, branch không phải main): DryRun -> `Candidate files: 0`, `Pending commits in push range: 1`, `[OK] No sensitive content found`, `Clean...`; raw trong `selfscan.txt`/`verification.txt` |
| Runtime permission test (edit deny) | PASS | Temp probe `.../Dan on food/DOAU/01_raw_drop/probe.txt`: edit tool trả `permission.rejected: edit`, file giữ `original`; probe đã xóa; config unchanged |
| JSON parse / `opencode.jsonc` | PASS | all JSON OK; `opencode.jsonc` permissions=53 |
| `git check-ignore` + tracked ignored | PASS | `.env`, `.env-prod`, `prod.env`, `prod.env.local`, `putty.ppk`, `DOAU_*`, `01_raw_drop/`, `config.pem`, `dataset.tsv` ignored; `.env.example` tracked không bị ignore; `git ls-files -ci --exclude-standard` = 0 |
| Encoding | PASS | Repo changed files + 16 host config files (14 modified + 2 unchanged `hub-me`/`hub-remember`): UTF-8 no BOM, LF, final newline (raw output trong verification bundle) |
| Clean-HEAD worktree validators | PASS | `git worktree add --detach <HEAD>` -> `verify-hub.ps1`, `run-evals.ps1`, `hub-doctor.ps1` PASS trên checkout sạch (raw output trong verification bundle) |
| lint / typecheck / build | not run (N/A) | Repo docs/PowerShell/YAML không có linter/bundler cấu hình; đã chạy validators + PowerShell push regression tests; PyYAML validate workflows |
| Clarify demo | not run — substituted | Không chạy scripted demo; đã hỏi 4 câu làm rõ thực tế trước khi lập plan (user đã trả lời, ghi trong `clarifications.md`) |

**Key file:line evidence:**
- Contract/high-risk rule: `agent-runtime/rules/01-task-contract.md:10,20`; change safety/DOAU/staged blob scan: `agent-runtime/rules/02-change-safety.md:7,17`.
- Push path/confinement: `push_to_github.ps1:47,62`; scanner patterns: `push_to_github.ps1` mục `$contentPatterns`; pending range/message scan + attribution: `Get-PendingEntries`/`Get-PendingFindings`; DryRun exit: nhánh `$dryFindingsCount + $dryBlockers`; origin/effective push URL: `Get-OriginPushUrls` + `[PUSH-TARGET]`.
- Workflow structural/dataflow validation: `evals/validate_workflows.py` (`EXPECTED_CONTRACT_STEP`, `external_inputs`, `review_steps`, ordering) ; evidence gates: `evals/run-evals.ps1`.
- Push regression tests: `agent-runtime/tools/tests/push-to-github.tests.ps1` (junction, commit message, SSH URL not email, SSH/local/pushurl/pushInsteadOf refusal, HTTP reset, main success, AllowSensitive, pending message, mode-120000).

**Residual limitations (chưa chứng minh được runtime):**
- Shell ask patterns (`*DOAU/...*`, `git add` variants, `git branch -M/-m main`) mới kiểm tra tĩnh; runtime edit-deny đã PASS nhưng shell ask cần user test một lệnh an toàn trong UI (ví dụ `git add .` trong scratch repo, một lệnh harmless chạm path DOAU) để xác nhận prompt/deny hoạt động đúng. Đã thêm ask cho `git add :*`, `:/*`, `-f`, `--force`, `git stage *`, `git -C * add *`; biến thể khác (alias shell, script, `cd` + relative path) vẫn có thể lọt pattern — rule `02-change-safety.md` + pipeline gates là lớp chính.
- Symlink tạo thật bị SKIP trên máy này do Windows không cho tạo symlink không cần quyền; đã test junction thật (mklink /J) PASS + mode `120000` pending commit qua `git update-index --cacheinfo` PASS.
- Chưa có model khác cho audit (same-model limitation); high-risk cần user sign-off cuối trước merge/push.
- `when: high_risk` được enforce bằng rule 01 contract field + `validate_workflows.py` + template handoff/ledger; chưa có workflow engine tự động chạy điều kiện step (orchestrator phải làm theo); chưa có validator tự động parse nội dung handoff/ledger.
- Scanner credential pattern vẫn có thể false-positive với vài tên biến/key trông giống secret (vd `public_key`, `token:` mô tả trong tài liệu) — ưu tiên an toàn, cần review khi gặp; đã bỏ qua path findings cho candidate bị xóa để không chặn cleanup deletion.
- Code gates cần Python 3 + PyYAML (`python -m pip install pyyaml`) — đã có sẵn trong môi trường, chưa cài package mới; đã tài liệu hóa trong README/evals README.
- Actual branch pending-range scan (xem `branch-dryrun.txt`) còn findings từ lịch sử branch cũ + main-ahead commits. Trước khi push thật cần review raw findings (có commit/blob ID), chọn cách xử lý: squash/rewrite local branch sau `9514423` để bỏ blob fixture cũ (không xóa được findings thuộc main-ahead), hoặc `-AllowSensitive` + `CONFIRM_SENSITIVE=yes` sau khi review. **Push main cũng sẽ gặp cùng findings main-ahead** và cũng cần quyết định override tương tự — không đơn giản là "push main trước cho sạch".

## 6. Independent review

- **Rounds 1–5 (fresh context, same model `DeepSeek V4.1 Flash 1214`):** lần lượt `NEEDS_REVISION`; các nhóm lỗi đã sửa gồm contract/hỏi lại, branch/DOAU/staged-blob/binary/UTF-16, audit độc lập + human signoff, push staging bypass, dirty index, commit-range scan, clean-branch push, origin/push URL, junction confinement, workflow dataflow, scanner patterns (`*.env*`, `*_KEY`, quoted JSON key, `.ppk`, `*.env-*`, commit message), evidence/ledger consistency.
- **Round 6 (fresh context):** `NEEDS_REVISION` — không còn Critical/High; 3 Medium (M1 email regex `(?!:)` bị backtracking nên vẫn bắt nhầm SSH URL, thiếu test; M2 handoff/ledger số liệu tự mâu thuẫn raw (candidate 3 vs 13, pending 27 vs 23, thiếu raw exit/self-scan, benchmark/ledger wording); M3 audit bundle có handoff/audit history vi phạm rule 14) + Low (L1 pending findings thiếu commit/blob attribution & hướng dẫn main push; L2 DryRun exit 0 dù blocker main/gitlink/pre-staged; L3 scanner false positive & deletion candidate; L4 thiếu test pushInsteadOf; L5 static checks trùng lặp; L6 clarify demo ghi PASS dù không chạy scripted). **Đã xử lý round 6:** M1 -> regex `[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}(?![A-Za-z0-9_-])(?![:/])` + test `ssh_notes.txt` (SSH URL không bị flag, email vẫn flag); M2 -> report/ledger cập nhật raw, thêm `branch-dryrun.txt` có exit code và `selfscan.txt` raw, benchmark row cập nhật tới round 6/84 tests, bỏ số liệu sai; M3 -> vòng audit 7 dùng **sanitized bundle** (chỉ plan/clarifications/repo.diff/host-config.diff/verification.txt/branch-dryrun.txt/selfscan.txt; không có handoff/ledger/audit history); L1 -> findings có `(commit=..., blob=...)`, handoff hướng dẫn rõ squash vs AllowSensitive và main push cũng cần override; L2 -> DryRun tính cả blocker (main/gitlink/pre-staged) + README; L3 -> bỏ qua path findings cho candidate deletion, ghi nhận residual false-positive; L4 -> thêm test `pushInsteadOf` (PASS); L5 -> giữ static checks (residual chấp nhận, không blocking); L6 -> đổi Clarify demo thành "not run — substituted".
- **Round 7 (final fresh re-audit):** `PENDING` — thực hiện trên sanitized bundle, không kèm handoff/audit history; cập nhật verdict sau khi reviewer hoàn tất.
- **Audit misses (honest):** Round 1 bỏ sót lỗi round 2; Round 2 bỏ sót lỗi round 3; Round 3 bỏ sót lỗi round 4; Round 4 bỏ sót lỗi round 5; Round 5 bỏ sót lỗi round 6 (email regex backtracking/evidence mismatch/bundle contamination). Prevention: rule lines, validator dataflow, expanded scanner + runtime-built fixtures, tests, sanitized audit bundle practice, operator checklist.
- Same-model limitation: yes (fresh context nhưng cùng model cho cả 6 vòng; cần model khác khi có).

## 7. Human sign-off

- **Implementation approval (high-risk):** user — 2026-12-24 — message "run plan fot all tiêu chí" sau khi plan nêu rõ thay đổi host config + DOAU protection + push script; 4 câu làm rõ đã được trả lời.
- **Merge/push approval:** **NOT YET** — branch chưa merge/push; cần user xác nhận "yes" riêng trước khi push/merge (theo plan mục 9.5).

## 8. Metrics

- Escaped bugs after merge: 0
- Rework needed: Yes — 6 audit rounds returned NEEDS_REVISION; fixes + regression tests applied after each
- Audit misses: Round 1→2, 2→3, 3→4, 4→5, 5→6 (email regex ineffective, evidence mismatch, audit bundle contamination). Prevention recorded in rule lines/validator/tests/scanner/sanitized-bundle practice/operator checklist.
- Benchmark log updated: Yes (`evals/benchmarks/benchmark-log.md` row task này cập nhật tới round 6/84 tests; row DOAU khác giữ uncommitted)

## 9. Open issues / next steps

- **Pre-push/merge checklist (bắt buộc trước khi merge/push):**
  1. Chạy smoke test UI an toàn: `git add .` trong scratch repo + một lệnh harmless chạm path DOAU để xác nhận shell `ask`; edit-deny đã PASS runtime.
  2. Copy backup host config trong OS temp sang vị trí durable/rollback; xác nhận backup trước khi merge.
  3. Review `branch-dryrun.txt`: pending range còn findings từ lịch sử branch cũ + main-ahead commits (có commit/blob ID). Chọn: squash/rewrite local branch sau `9514423` để bỏ blob fixture cũ (không giải quyết main-ahead findings) **hoặc** explicit `-AllowSensitive` + `CONFIRM_SENSITIVE=yes` sau khi review. Working tree hiện sạch; lưu ý branch có thêm commit DOAU đồng thời `6e18400` (không thuộc guardrail) — quyết định giữ/tách khi merge.
  4. Kiểm tra `git remote get-url --push --all origin` = HTTPS expected; mọi khác biệt/pushurl/pushInsteadOf cần `CONFIRM_REMOTE=yes` rõ ràng; push cần `CONFIRM_PUSH=yes`/prompt; `main` cần `-AllowMain` + `CONFIRM_MAIN_PUSH=yes`; lưu ý **push main cũng gặp findings main-ahead** và cần quyết định override tương tự.
  5. Nếu có model khác, chạy audit lần 2 bằng model đó cho high-risk; sau đó user xem handoff + audit, xác nhận "yes" merge/push.
- Chạy final fresh re-audit round 7 trên sanitized bundle; user xem handoff + audit, xác nhận merge/push nếu đồng ý.
- Eval gate: `evals/run-evals.ps1` (yêu cầu Python 3 + PyYAML đã có sẵn) + `evals/validate_workflows.py` + push regression tests.
- Ledger entry: `agent-runtime/ledger/2026-12-25-guardrail-hardening.json` (gitignored, cập nhật rounds=6, review.inputs danh sách sanitized).
- (Tùy chọn) tạo `.hub-project` marker trong workspace DOAU nếu được phép ghi file ngoài workspace.

## 10. Memory updates

- [x] `agent-memory/projects/doau/decisions.md` — ADR-007
- [x] `agent-memory/projects/doau/context.md` — Do NOT + pipeline-only rules
- [x] `agent-memory/global/learned-patterns.md` — PATTERN-009 3-layer enforcement
- [x] `evals/benchmarks/benchmark-log.md` — metrics row task này (cập nhật round 6/84 tests; row DOAU giữ uncommitted)
- [x] `agent-runtime/ledger/2026-12-25-guardrail-hardening.json` — run ledger entry (updated)
- [ ] `bugs.md` — không có bug production nào thoát ra (không cần; `agent-memory/projects/doau/bugs.md` BUG-005/006 thuộc commit đồng thời `6e18400` của task DOAU khác, không đụng tới)
