# PLAN - Tăng cường kiểm soát rủi ro khi AI viết code (Hub v4.0)

> **Ngày tạo:** 2026-12-24
> **Owner:** OpenCode agent (hub-orchestrator) - thực thi cần user duyệt
> **Status:** approved 2026-12-24 - executing on branch `feature/guardrail-hardening` (independent audit + handoff recorded in `reports/`)
> **Purpose:** Đánh giá mức tuân thủ của hierarchy/rules hiện tại với 7 nguyên tắc giảm rủi ro AI code, và lập kế hoạch bổ sung các lớp còn thiếu (hợp đồng giao việc, hỏi khi mơ hồ, guardrail, branch/commit nhỏ, verify bằng thực thi, audit lần 2 độc lập, đo lường học từ lỗi).
> **Inputs:** yêu cầu user (7 nguyên tắc + 4 câu trả lời làm rõ ngày 2026-12-24); `hub-manifest.json`; `AGENTS.md`; `guardrails/*`; `agent-runtime/rules/*`; `agent-runtime/workflows/*`; `agent-runtime/templates/*`; `evals/*`; `mcp-registry/hub-router.json`; `C:/Users/Acer/.config/opencode/opencode.jsonc`; agents/commands tại `C:/Users/Acer/.config/opencode/`.
> **Quyết định làm rõ của user (2026-12-24):**
> 1. Phạm vi: **hub + host config** (`~/.config/opencode/opencode.jsonc`, `agents/`, `commands/`).
> 2. DOAU protected dirs: **deny edit trực tiếp + chỉ chạy pipeline**.
> 3. Audit lần 2 high-risk: **human sign-off + model khác khi có**.
> 4. `push_to_github.ps1`: **có đưa vào plan** (bỏ `git add -A`, không push thẳng main, scan dữ liệu nhạy cảm, dry-run không đổi index).

---

## 1. Kết luận kiểm tra hiện trạng (Assessment)

**Chưa tuân thủ đầy đủ 7 nguyên tắc.** Điểm mạnh nhất là verify bằng thực thi (mục 4); thiếu nhất là branch/commit nhỏ (mục 3), audit lần 2 độc lập (mục 5), đo lường học từ lỗi (mục 6), và enforcement thực tế cho DOAU + push script (mục 2).

| # | Nguyên tắc | Trạng thái | Bằng chứng hiện có | Khoảng trống chính |
|---|---|---|---|---|
| 1 | Hợp đồng giao việc rõ ràng + hỏi khi mơ hồ | **Chưa đủ** | `feature-build.yaml` có `acceptance_criteria_non_empty`, gate `plan_reviewed`, approval true; `hub-plan.md` | `templates/plan.md` không có field file được/cấm sửa, lệnh được chạy, data classification, open questions; chỉ hỏi khi ambiguous route (`30-personalization.md:15`) hoặc project không resolve; không có luật 1 task/session |
| 2 | Guardrail trước khi chạy | **Một phần** | `guardrails/hard-stops.md`, `confirmation-required.md`; `00-guardrails.md`; `hub-reviewer` edit+shell deny; `hub-researcher` edit deny; `hub-data-auditor` chỉ ghi `output/`, `reports/`; `40-untrusted-input.md` | `opencode.jsonc` vẫn `edit * allow` + `shell * allow`; vùng DOAU protected chỉ ghi chú trong `agent-memory/projects/doau/context.md` (không auto-load, không enforce); chưa có luật cấm dữ liệu tài chính thô vào chat; `push_to_github.ps1` dùng `git add -A`, `git branch -M main`, `git push -u origin main`; không có `.gitignore` ở root hub |
| 3 | Thay đổi nhỏ, đảo ngược được | **Thiếu** | `10-code-style.md` có "smallest change"; `hub-implementer` "minimal changes" | Không có luật branch-per-task, commit nhỏ/checkpoint, backup trước thay đổi rủi ro, cách revert; push script đẩy thẳng `main` |
| 4 | Verify bằng thực thi | **Mạnh / một phần** | `13-testing.md` (failing test trước, chạy test, báo command + kết quả, verify behavior thật); `bug-fix.yaml` có `reproduce` -> `failing_test_exists`; `feature-build.yaml` gate `tests_pass`; handoff có bảng Verification | `evals/run-evals.ps1` chỉ chạy `verify-hub.ps1` + kiểm tra tồn tại checklist, không chạy test project; chưa bắt buộc lint/typecheck/build/app-run; chưa đòi trích output + `file:line` trong handoff |
| 5 | Audit lần 2 độc lập | **Thiếu chuẩn** | `hub-reviewer` read-only (edit deny, shell deny), findings theo severity + `file:line` + verdict | Không có luật dùng chat/subagent mới; không cấm truyền kết luận audit lần 1 (anchoring); chưa bắt buộc model khác/người duyệt cho high-risk (tiền, migration, auth); audit không đòi kèm bằng chứng test |
| 6 | Đo lường và học từ lỗi | **Một phần** | `agent-memory/projects/*/bugs.md`, `learned-patterns.md`, `evals/benchmarks/benchmark-log.md` | Thiếu luật bug lọt ra ngoài -> thêm regression test + 1 dòng rule/checklist; thiếu chỉ số lỗi sau merge, task làm lại, audit bỏ sót; chưa có quy trình gieo 10-20 bug đã biết để đo recall |
| 7 | Ưu tiên 3 việc | **Một phần** | Verify có; read-only reviewer có; memory bug log có | Branch/commit nhỏ + backup thiếu; audit lần 2 fresh-context thiếu; DOAU enforcement mềm; push script có thể đưa dữ liệu tài chính lên GitHub |

**Bằng chứng chạy ngày 2026-12-24:**
- `powershell -NoProfile -ExecutionPolicy Bypass -File .\evals\run-evals.ps1` -> exit 0, chỉ PASS `verify-hub.ps1` + đủ checklist tồn tại (`evals/run-evals.ps1` chỉ kiểm tra `code-quality`, `ui-design`, `api-design`, `performance`, `financial-audit`; thiếu `file-hygiene`, `report-deliverable`).
- `powershell -NoProfile -ExecutionPolicy Bypass -File .\agent-runtime\tools\hub-doctor.ps1` -> `failed=0 warnings=1` (warn: `project-map: 1 project(s) lack workspace` là `vjc-corporate-fin`).
- `Test-Path 'C:\Users\Acer\Desktop\Dan on food\DOAU\.hub-project'` -> `False` (DOAU resolve qua workspace match trong `project-map.json`).
- Grep `agent-runtime/rules/*.md`, `workflows/*.yaml`, `templates/*.md` cho `branch|revert|fresh|anchor|regression|forbidden|dry-run|staging|clarif` -> không có luật tương ứng (chỉ có `git push origin main` trong `00-guardrails.md:7`, `Acceptance criteria` trong `13-testing.md:11`, `route is ambiguous` trong `30-personalization.md:15`).

---

## 2. Task Contract

- **Goal:** Bổ sung lớp kiểm soát để mọi task code qua hub tuân thủ 7 nguyên tắc giảm rủi ro AI; biến các quy tắc từ "ghi chú" thành gate + permission + validator chạy được.
- **Acceptance criteria:**
  1. Mỗi nguyên tắc trong 7 mục có ít nhất: 1 luật always-on (hoặc rule hiện có được cập nhật), 1 gate trong workflow, và 1 kiểm tra tự động trong validator khi khả thi.
  2. Mọi mô tả task thiếu/mơ hồ về mục tiêu, acceptance criteria, phạm vi file, lệnh được chạy, dữ liệu -> agent **dừng và hỏi**, không đoán (thể hiện bằng rule + plan template + workflow gate + demo).
  3. Vùng dữ liệu DOAU protected bị **deny edit** ở host permission; rule nói rõ chỉ ghi qua pipeline (`run.py`/script có gate), không sửa tay.
  4. `push_to_github.ps1` không còn `git add -A`; không push thẳng `main` khi chưa có xác nhận rõ ràng; quét secret/PII/dữ liệu tài chính trước khi stage/commit/push; `-DryRun` không làm thay đổi index/working tree.
  5. `plan.md` có contract đầy đủ; handoff có bằng chứng command + output + `file:line`, audit độc lập, branch/commit, rollback, metrics.
  6. High-risk (tiền, migration, auth) bắt buộc audit lần 2 trong context mới + model khác khi có + human sign-off được ghi trong handoff/audit report.
  7. Validator (`verify-hub.ps1`, `run-evals.ps1`, `hub-doctor.ps1`) PASS với bằng chứng; test push script trong repo tạm PASS.
- **In scope:** `agent-runtime/rules|workflows|templates|skills|tools`, `evals/*`, `guardrails/*` (nếu cần đồng bộ), `agent-memory/*` (context/decisions/learned-patterns), `push_to_github.ps1`, root `.gitignore`, `README.md`; host config `C:/Users/Acer/.config/opencode/opencode.jsonc`, `agents/*.md`, `commands/*.md`.
- **Out of scope:** sửa code nghiệp vụ của DOAU hoặc project khác; cài dependency mới; đổi model/provider; audit hồi tố code cũ; deploy production; xóa file hiện có.
- **Files allowed (dự kiến):** các file liệt kê ở mục 4 (bảng thay đổi).
- **Files forbidden:** `agent-skills/`, `awesome-agent-skills/`, `web-design-hub/` (trừ khi cần 1 dòng link), `installed-codex-skills/`, `cost-optimizer/`, `prompt-library/`, `orchestration-patterns/`, bất kỳ file dữ liệu thật nào của DOAU (`01_raw_drop`, `02_inputs`, `03_audit_check`, `04_reports`, `99_archive`), mọi `.env`/`*.pem`/`*.key`.
- **Data classification:** hub docs = non-sensitive; DOAU paths = financial/confidential, không copy số liệu thật/PII vào rule, template, memory, chat, commit.
- **Open questions:** đã giải đáp 4 câu hỏi ngày 2026-12-24. Điểm cần xác nhận **tại thời điểm thực thi**: (a) quyền ghi file ngoài workspace (`~/.config/opencode/*`); (b) tạo branch từ `main` hiện tại (đang ahead `origin/main` 3 commit, chưa push) và commit plan file; (c) có tạo marker `.hub-project` trong `C:/Users/Acer/Desktop/Dan on food/DOAU` hay không (file nằm ngoài workspace).

---

## 3. Thiết kế thay đổi theo từng nguyên tắc

### 3.1. Rules always-on (tự động nạp qua `opencode.jsonc` -> `instructions: agent-runtime/rules/*.md`)

| File | Hành động | Nội dung chính |
|---|---|---|
| `agent-runtime/rules/01-task-contract.md` | **Tạo mới** | Trước khi sửa code phải có contract: goal, acceptance criteria, in/out scope, file được sửa, file cấm sửa, lệnh được chạy, data classification. Nếu bất kỳ mục nào thiếu/mâu thuẫn/mơ hồ -> hỏi user cụ thể, chờ trả lời, không đoán. Lập plan trước khi edit; task lớn tách session; không gộp nhiều tính năng vào 1 chat dài. |
| `agent-runtime/rules/02-change-safety.md` | **Tạo mới** | Branch riêng cho mỗi task (`feature/...`, `fix/...`); không commit/push trực tiếp `main` khi chưa duyệt; commit nhỏ theo checkpoint; không `git add .`/`git add -A` mù quáng; backup/stash hoặc commit trước khi thay đổi rủi ro; luôn chuẩn bị `git revert`/bỏ branch. Audit/review mặc định read-only. Không dán raw financial data/PII/secrets vào chat, memory, commit. DOAU: không sửa trực tiếp `01_raw_drop`, `02_inputs`, `03_audit_check`, `04_reports`, `99_archive`; chỉ chạy pipeline/script có gate, ưu tiên copy/staging và `--dry-run`; bật reconcile + visual gate bắt buộc. |
| `agent-runtime/rules/00-guardrails.md` | Sửa | Thêm cross-reference tới `01`, `02`; giữ nguyên hard stops/confirmation; bổ sung: hành động ngoài workspace (host config) cần xác nhận; dữ liệu tài chính thô không gửi chat/commit. |
| `agent-runtime/rules/13-testing.md` | Sửa | Bắt buộc chạy và dán **command + kết quả thật + `file:line`** cho test/lint/typecheck/build/app-run (nếu có); không chấp nhận "trông ổn"; bug phải có test tái hiện trước; edge case null/rỗng/biên/lỗi/lệch dữ liệu; nêu rõ `run-evals.ps1` không thay test project. |
| `agent-runtime/rules/14-independent-audit.md` | **Tạo mới** | Audit lần 2 phải ở context mới (chat mới hoặc subagent mới), chỉ nhận diff/base commit/spec/acceptance/kết quả test; **không** đưa kết luận audit lần 1; read-only; findings có `file:line`, cách tái hiện, severity; high-risk (tiền, migration, auth) bắt buộc human sign-off + model khác khi có; audit PASS không thay thế bằng chứng test. |
| `agent-runtime/rules/15-learning-metrics.md` | **Tạo mới** | Bug lọt ra ngoài: thêm regression test + 1 dòng rule/checklist chặn; ghi `bugs.md`/`decisions.md`/`learned-patterns.md` khi phù hợp; theo dõi chỉ số: lỗi phải sửa sau merge, task làm lại, lỗi audit bỏ sót; định kỳ gieo 10-20 bug đã biết để đo audit recall; ghi vào `evals/benchmarks/benchmark-log.md`. |

### 3.2. Templates & checklists

| File | Hành động | Nội dung chính |
|---|---|---|
| `agent-runtime/templates/plan.md` | Sửa | Thêm mục: Task Contract (Goal, Acceptance criteria, In/Out scope, Files allowed/forbidden, Commands allowed, Data classification), Open questions (phải trống/đã trả lời trước khi code), Verification plan (test/lint/typecheck/build/app/edge case), Independent review plan (fresh context, model, human sign-off nếu high-risk), Rollback (branch, checkpoint, cách revert). |
| `agent-runtime/templates/handoff.md` + `evals/templates/handoff.md` | Sửa (đồng bộ cả 2) | Thêm: Branch + commit list; Verification command + output excerpt + `file:line`; Review độc lập (fresh context, model/reviewer, findings); Human sign-off (nếu high-risk); Rollback; Metrics (rework, escaped bug, audit miss); ghi rõ mục nào chưa chạy và lý do. |
| `evals/templates/audit-report.md` | Sửa | Thêm mục Audit Independence: context mới, input nhận được (diff/base/spec/test), không nhận kết luận lần 1, model/reviewer, human sign-off high-risk. |
| `evals/checklists/agent-workflow.md` | **Tạo mới** | Checklist nghiệm thu quy trình AI code theo 7 nguyên tắc: contract + hỏi khi mơ hồ; read-only/guardrail; branch + commit nhỏ + rollback; evidence test/lint/build; audit độc lập + human sign-off; bug -> regression test + rule/checklist line; metrics cập nhật. Mỗi PASS phải có evidence. |
| `evals/checklists/code-quality.md` | Sửa nhẹ | Bổ sung mục "Verification evidence (command + output + file:line)" và "Independent review evidence" thay vì chỉ hỏi Yes/No. |
| `evals/benchmarks/benchmark-log.md` | Sửa | Thêm bảng chỉ số: ngày, project, task, lỗi sau merge, rework, audit miss, nguồn rule/checklist đã cập nhật; thêm mục "Seeded-bug audit recall" (số bug gieo, phát hiện, bỏ sót, recall %). |

### 3.3. Workflows & skills

| File | Hành động | Nội dung chính |
|---|---|---|
| `agent-runtime/workflows/feature-build.yaml` | Sửa | Thêm step 0 `contract` (hỏi nếu mơ hồ; outputs: contract, open_questions; gate `contract_confirmed`; approval true) và step `prepare_branch` (gate `branch_ready`). `requirements` output thêm files_allowed/forbidden, commands_allowed, data_class. `implement` gate thêm `lint_typecheck_build_pass` + `tests_pass` + evidence. `review` đổi thành independent review (fresh subagent, không nhận kết luận cũ, model khác nếu có) + gate `review_approved`; thêm bước `human_signoff` khi high-risk. `handoff` gate thêm `evidence_complete` + `agent-workflow` checklist. |
| `agent-runtime/workflows/bug-fix.yaml` | Sửa | Thêm contract/clarify + branch; giữ reproduce -> failing_test trước khi fix; sau fix chạy test + regression test; review độc lập; bug lọt ngoài phải ghi `bugs.md` + rule/checklist line + benchmark metric. |
| `agent-runtime/workflows/design-review.yaml` | Sửa | Thêm contract/clarify (brief mơ hồ -> hỏi), branch, verify bằng build/screenshot/test evidence, review độc lập. |
| `agent-runtime/workflows/data-audit.yaml` | Sửa | Ghi rõ read-only + protected dirs + copy/staging/`--dry-run`; mọi ghi chỉ qua pipeline vào `output/`/`reports/`; audit report có independence section; finance luôn high-risk -> human sign-off + model khác khi có. |
| `agent-runtime/workflows/research-verify.yaml` | Sửa | Thêm clarify scope/claim nếu mơ hồ; giữ snapshot/quote evidence. |
| `agent-runtime/skills/hub-workflow/SKILL.md` | Sửa | Bổ sung: contract gate trước khi làm; branch/commit nhỏ; review độc lập ở context mới; ledger ghi thêm contract, branch, evidence, review context/model, metrics. |
| `agent-runtime/skills/hub-router/SKILL.md` | Sửa | Nếu request thiếu goal/acceptance/scope/files/data -> hỏi trước khi chọn route; `needs_clarification` -> hỏi; không tự đoán route cho task lớn. |
| `agent-runtime/skills/hub-code-rules/SKILL.md` | Sửa | Bổ sung yêu cầu chạy lint/typecheck/build/test + dán bằng chứng; không nhận "trông ổn". |
| `agent-runtime/skills/hub-file-rules/SKILL.md` | Sửa | Cấm ghi vào DOAU protected dirs; không copy dữ liệu tài chính/PII vào file hub; backup/không overwrite nguồn. |

### 3.4. Host config (ngoài workspace - cần user xác nhận khi thực thi)

| File | Hành động | Nội dung chính |
|---|---|---|
| `C:/Users/Acer/.config/opencode/opencode.jsonc` | Sửa permissions | Thêm `edit` **deny** cho `**/DOAU/01_raw_drop/**`, `**/DOAU/02_inputs/**`, `**/DOAU/03_audit_check/**`, `**/DOAU/04_reports/**`, `**/DOAU/99_archive/**` (đường dẫn có space - kiểm tra matching thực tế). Thêm `ask` cho `git add .`, `git add -A`, `git add *` (không theo sau path cụ thể), `git branch -M main`; giữ deny `git push *`, `rm -rf *`. Thêm `edit` deny cho `**/*.xlsx`, `**/*.xlsm`? (chỉ nếu không ảnh hưởng pipeline tạo workbook - cân nhắc, mặc định không deny toàn bộ, chỉ deny protected dirs). `instructions` giữ `rules/*.md` để tự nạp 5 rule mới. |
| `C:/Users/Acer/.config/opencode/agents/hub-reviewer.md` | Sửa | Bổ sung: phải chạy ở subagent/context mới; chỉ nhận diff/base/spec/acceptance/test evidence; không nhận kết luận audit lần 1; findings kèm repro + severity; verdict; high-risk ghi rõ cần human sign-off. |
| `C:/Users/Acer/.config/opencode/agents/hub-orchestrator.md` | Sửa | Bước 0: kiểm tra mơ hồ -> hỏi; lập contract/plan trước khi delegate; tạo branch; gate evidence; gọi reviewer context mới; ghi ledger + handoff đầy đủ. |
| `C:/Users/Acer/.config/opencode/agents/hub-implementer.md` | Sửa | Nhắc contract, branch, commit nhỏ, hỏi khi mơ hồ, chạy lint/typecheck/build/test, không sửa protected dirs, không `git add -A`. |
| `C:/Users/Acer/.config/opencode/agents/hub-data-auditor.md` | Sửa | Khẳng định read-only với mọi nguồn; chỉ ghi `output/`/`reports/`; không copy số liệu thật vào chat/memory; finance high-risk -> human sign-off. |
| `C:/Users/Acer/.config/opencode/commands/hub-plan.md` | Sửa | Yêu cầu hỏi lại nếu mơ hồ trước khi lập plan; dùng template plan mới; nêu rõ approval cần thiết. |
| `C:/Users/Acer/.config/opencode/commands/hub-build.md` | Sửa | Thêm pre-flight contract + branch; verify commands thật; gọi reviewer độc lập; human sign-off high-risk; handoff evidence. |
| `C:/Users/Acer/.config/opencode/commands/hub-review.md` | Sửa | Yêu cầu context mới, chỉ truyền diff/base/spec/test, không truyền kết luận audit trước; read-only. |
| `C:/Users/Acer/.config/opencode/commands/hub-audit.md` | Sửa | Read-only; không ghi protected dirs; audit report có independence/human sign-off. |
| `C:/Users/Acer/.config/opencode/commands/hub-handoff.md` | Sửa | Bắt buộc evidence command/output/`file:line`, review, rollback, metrics. |
| `C:/Users/Acer/.config/opencode/AGENTS.md` | Sửa nhẹ | Thêm câu: mơ hồ thì hỏi lại; task code theo contract + branch + verify evidence + audit độc lập (trỏ rule 01/02/14). |

**Ghi chú model khác cho audit:** không hardcode model ID. Khi thực thi, kiểm tra danh sách model khả dụng trong OpenCode; nếu có model khác thì ghi hướng dẫn dùng ở `/hub-review` hoặc cấu hình agent; nếu không có, high-risk vẫn bắt buộc human sign-off.

### 3.5. Git/push safety & DOAU

| File | Hành động | Nội dung chính |
|---|---|---|
| `push_to_github.ps1` | Sửa | (1) Bỏ `git add -A`; thêm tham số `-Paths`/danh sách file tường minh hoặc liệt kê file thay đổi + xác nhận từng nhóm trước khi stage; (2) `-DryRun` chỉ đọc (`git status --porcelain`, `git diff --stat`, quét file) - không stage, không `git rm --cached`, không di chuyển `.git`; (3) không tự `git branch -M main`; push branch hiện tại lên `origin/<branch>`; chỉ cho push `main` khi có `-AllowMain` + xác nhận rõ ràng trong cùng lần chạy; (4) quét nội dung sắp commit/push: `.env*`, `*.pem`, `*.key`, token/secret patterns, tên file dữ liệu tài chính (`DOAU_*`, `extracted_data.json`, `01_raw_drop`, `03_audit_check`, `04_reports`, `*.xlsx`, `*.xlsm`, `*.csv` lớn) -> chặn nếu chưa có override rõ ràng + xác nhận; (5) giữ `CONFIRM_PUSH=yes` hoặc hỏi `yes`; không commit nếu không có thay đổi hợp lệ. |
| `.gitignore` (root hub) | **Tạo mới** | Ignore `.env*` (trừ `.env.example`), `*.pem`, `*.key`, `tmp/`, `logs/`, `__pycache__/`, `.venv/`, `node_modules/`, `agent-runtime/ledger/*.json` (nếu chưa được ignore bởi `.gitignore` trong ledger), và mẫu dữ liệu tài chính (`01_raw_drop/`, `04_reports/`, `extracted_data.json`, `DOAU_*.xlsx`). Kiểm tra `git ls-files` trước để không vô tình bỏ sót file cần track. |
| `agent-memory/projects/doau/context.md` | Sửa nhẹ | Làm rõ protected dirs chỉ được ghi qua pipeline; agent không sửa tay, không copy số liệu; ghi chú chạy `run.py` + gate reconcile/visual gate bắt buộc; thêm `.hub-project` marker vào việc tùy chọn. |
| `agent-memory/projects/doau/decisions.md` | Sửa sau thực thi | Thêm ADR ghi quyết định guardrail mới (branch, protected dirs, audit độc lập, push safety). |
| `agent-memory/global/learned-patterns.md` | Sửa sau thực thi | Thêm pattern tái sử dụng (nếu có) kèm nguồn và ngày. |
| `agent-runtime/tools/hub-doctor.ps1` | Sửa | Kiểm tra thêm: các rule mới tồn tại; `opencode.jsonc` có permission deny DOAU paths + ask `git add`; agents/commands đã cập nhật; `push_to_github.ps1` không còn `git add -A`; root `.gitignore` tồn tại; `plan.md` có các mục contract/rollback; checklist `agent-workflow.md` tồn tại; báo PASS/FAIL rõ. |
| `evals/run-evals.ps1` | Sửa | Bổ sung `file-hygiene.md`, `report-deliverable.md`, `agent-workflow.md` vào danh sách bắt buộc; thêm kiểm tra tĩnh: rule files mới tồn tại, workflow có gate contract/tests, `push_to_github.ps1` không chứa `git add -A`, `.gitignore` chứa `.env`; giữ `verify-hub.ps1`; in rõ từng check. |
| `verify-hub.ps1` | Sửa nhẹ (nếu cần) | Thêm `coreFiles` mới vào danh sách kiểm tra hardcoded Acer path (các rule/template mới không chứa đường dẫn máy cá nhân); giữ nguyên logic graph. |
| `README.md` | Sửa | Cập nhật bảng rules (5 file mới), quy trình contract -> branch -> verify -> audit độc lập -> handoff; mô tả push script mới; mô tả metrics/benchmark; liệt kê checklist mới. |
| `evals/README.md` | Sửa | Thêm `agent-workflow.md` vào bảng eval domains; nêu rõ `run-evals.ps1` là static gate, không thay test project. |

---

## 4. Các bước thực thi (phases)

| # | Phase | Bước | Output | Gate | Approval |
|---|---|---|---|---|---|
| 0.1 | Pre-flight | Ghi baseline: `git status`, `git log -1`, chạy `verify-hub.ps1`, `run-evals.ps1`, `hub-doctor.ps1`; lưu output vào handoff sau | Baseline report | baseline_recorded | no |
| 0.2 | Pre-flight | Working tree hiện sạch (commit `9514423` lúc 18:46 đã gồm reporting-hub/memory/README; chỉ còn plan file untracked). Tạo branch `feature/guardrail-hardening` từ `main`; commit plan file riêng nếu user muốn track | Branch sạch | branch_created_on_clean_tree | **yes** (tạo branch/commit plan) |
| 1.1 | Rules & templates | Tạo 4 rule mới (`01`, `02`, `14`, `15`), sửa `00`, `13`; sửa `plan.md`, 2 handoff, `audit-report.md`; tạo checklist `agent-workflow.md`; sửa `code-quality.md`, `benchmark-log.md` | Rule/template/checklist files | files_created_and_lint_ok | no |
| 1.2 | Rules & templates | Tự kiểm tra nội dung rule phủ đủ 7 nguyên tắc (mapping table ở mục 3) | Mapping coverage | all_7_covered | no |
| 2.1 | Workflows & skills | Sửa 5 workflow YAML + 4 skill `SKILL.md` | Workflow/skill files | yaml_parse_ok + gate_present | no |
| 2.2 | Host config | Sửa `opencode.jsonc` permissions; sửa 4 agents + 5 commands + global `AGENTS.md` | Host config files | json_parse_ok + rules_referenced | **yes** (ghi file ngoài workspace) |
| 3.1 | Push & DOAU | Sửa `push_to_github.ps1`; tạo root `.gitignore`; kiểm tra `git ls-files` trước khi thêm ignore; cập nhật `projects/doau/context.md` | Script + gitignore + context | script_reviewed + dry_run_clean | no (trong hub); **yes** nếu tạo `.hub-project` trong DOAU |
| 3.2 | Push & DOAU | Test script trong repo tạm: (a) `-DryRun` không đổi index/working tree; (b) chặn file `.env`/`*.key`/`DOAU_*.xlsx`; (c) không push main khi thiếu `-AllowMain`; (d) hủy khi không nhập `yes`; dọn temp | Test log | all_cases_pass | no |
| 4.1 | Evals & doctor | Sửa `run-evals.ps1`, `hub-doctor.ps1`, `verify-hub.ps1` (nếu cần), `README.md`, `evals/README.md` | Validator + docs | validators_pass | no |
| 4.2 | Evals & doctor | Chạy `verify-hub.ps1`, `run-evals.ps1`, `hub-doctor.ps1`; lưu output làm evidence | Command output | exit_0_all | no |
| 5.1 | Rollout & memory | Cập nhật `decisions.md` (ADR), `learned-patterns.md` nếu có; viết handoff đầy đủ + ledger entry | Handoff + ledger + ADR | evidence_complete | no |
| 5.2 | Rollout & memory | Demo kịch bản mơ hồ: đưa yêu cầu thiếu acceptance/scope, xác nhận agent hỏi lại thay vì code; demo read-only reviewer ở context mới (nếu host cho phép chạy thử) | Demo note | clarification_demo_pass | no |
| 5.3 | Rollout & memory | Commit theo checkpoint nhỏ trên branch `feature/guardrail-hardening`; **không** tự push; hỏi user trước khi push/merge | Branch commits | user_review | **yes** (push/merge) |

---

## 5. Kế hoạch verify

| Kiểm tra | Lệnh / cách làm | Kỳ vọng |
|---|---|---|
| Hub graph | `powershell -NoProfile -ExecutionPolicy Bypass -File .\verify-hub.ps1` | PASS, exit 0 |
| Eval gate mở rộng | `powershell -NoProfile -ExecutionPolicy Bypass -File .\evals\run-evals.ps1` | PASS; fail nếu thiếu checklist/rule hoặc còn `git add -A` |
| Doctor | `powershell -NoProfile -ExecutionPolicy Bypass -File .\agent-runtime\tools\hub-doctor.ps1` | failed=0; warning chỉ còn mục không chặn (ghi rõ) |
| Router fixtures | chạy trong `hub-doctor.ps1` hoặc `router.ps1` với fixtures | tất cả case PASS, không đổi hành vi route hiện có |
| JSON/YAML syntax | parse `opencode.jsonc`, `hub-manifest.json`, `hub-router.json`, `registry.json`, `skills-index-summary.json`, 5 workflow YAML | parse OK |
| Push script | test trong temp repo với file thường, file `.env`, file `.key`, file `DOAU_Viz_2026-11.xlsx`, branch khác main; chạy `-DryRun`, `-AllowMain` thiếu/đủ | chặn đúng case, DryRun không đổi `git status`/index, không push main khi thiếu xác nhận |
| Clarify rule | demo task mơ hồ: "làm báo cáo tháng đi" (thiếu period/scope) | agent hỏi lại cụ thể, không edit file |
| Independent audit | chạy reviewer subagent mới với diff + spec + test evidence, không kèm kết luận cũ | findings có `file:line` + severity + verdict; không sửa file |
| DOAU protection | kiểm tra permissions `opencode.jsonc` + thử edit tool vào `01_raw_drop` (không thực sự ghi) | bị deny ở tầng permission; rule always-on nhắc pipeline-only |
| Không nhiễm dữ liệu | grep thay đổi mới cho số liệu tài chính/PII/secret patterns | không có; nếu có -> FAIL |

---

## 6. Rủi ro & biện pháp

| Rủi ro | Mức | Biện pháp |
|---|---|---|
| Sửa host config ngoài workspace gây lỗi OpenCode | Cao | Backup file trước khi sửa; parse JSON sau khi sửa; chỉ sửa đúng mục; test bằng `hub-doctor.ps1`; hỏi user xác nhận tại thời điểm ghi |
| Permission pattern cho đường dẫn có space (`Dan on food`) không match | Trung bình | Kiểm tra thực tế bằng test edit bị chặn; nếu pattern không match, dùng pattern `**/01_raw_drop/**`... và bổ sung rule always-on; ghi rõ giới hạn nếu host không hỗ trợ |
| `git add .`/`git add -A` ask pattern không chặn được biến thể (`git add -A ./`) | Trung bình | Kết hợp rule always-on + push script chỉ stage tường minh; kiểm tra thực tế; cập nhật pattern nếu cần |
| Plan file untracked bị trộn vào commit guardrail | Thấp | Working tree hiện sạch (chỉ còn `AI_CODE_RISK_GUARDRAIL_PLAN.md` untracked); tạo branch trước khi sửa; commit plan riêng nếu user muốn |
| Thêm quá nhiều rule gây bloat/khó nhớ | Thấp | Rule ngắn, trỏ tới template/checklist; gộp theo chủ đề; cập nhật `skills-index-summary.json`/README nếu thêm skill mới (không thêm layer mới) |
| Audit dùng cùng model vẫn bỏ sót blind spot | Trung bình | Ghi rõ giới hạn; high-risk bắt buộc human sign-off; khi có model khác dùng cho lần 2; đo bằng seeded-bug benchmark |
| Push script mới làm hỏng workflow push hiện tại của user | Trung bình | Test temp repo trước; giữ tương thích `CONFIRM_PUSH=yes`, `COMMIT_MSG`; cập nhật README; không push thật khi chưa duyệt |
| Root `.gitignore` vô tình bỏ sót file cần track | Thấp | Chạy `git ls-files` kiểm tra trước; chỉ ignore pattern an toàn; review diff |

---

## 7. Definition of Done

- [ ] 7 nguyên tắc đều có rule + gate + kiểm tra tự động (hoặc ghi rõ lý do không tự động hóa được).
- [ ] `plan.md`, 2 handoff template, `audit-report.md`, `agent-workflow.md` đầy đủ field contract/evidence/audit/rollback/metrics.
- [ ] 5 workflow YAML có gate clarify/contract/branch/verify/independent-review.
- [ ] `opencode.jsonc` deny edit DOAU protected dirs; agents/commands cập nhật đúng.
- [ ] `push_to_github.ps1` bỏ `git add -A`, không push main mặc định, scan dữ liệu nhạy cảm, DryRun không đổi index; test temp repo PASS.
- [ ] `verify-hub.ps1`, `run-evals.ps1`, `hub-doctor.ps1` PASS với output dán kèm; router fixtures PASS.
- [ ] Demo task mơ hồ -> agent hỏi lại; demo audit lần 2 context mới -> đúng format/verdict.
- [ ] Handoff + ledger + ADR/memory cập nhật; commit nhỏ trên branch `feature/guardrail-hardening`; chưa push/merge nếu user chưa duyệt.
- [ ] Không có dữ liệu tài chính/PII/secret trong thay đổi.

---

## 8. Thứ tự ưu tiên nếu chỉ làm 3 việc trước

1. Nhóm rule `01-task-contract` + `02-change-safety` + template `plan.md` + permission DOAU + sửa `push_to_github.ps1` (chặn rủi ro lớn nhất: sửa dữ liệu thật / đẩy dữ liệu lên GitHub).
2. Nhóm verify + audit độc lập (`13-testing`, `14-independent-audit`, `hub-reviewer`, workflow gates, checklist `agent-workflow`).
3. Nhóm đo lường (`15-learning-metrics`, `benchmark-log`, `hub-doctor`/`run-evals` kiểm tra tự động).

---

## 9. Việc cần user duyệt khi bắt đầu thực thi

1. Duyệt plan này (trước khi sửa bất kỳ file nào).
2. Xác nhận tạo branch `feature/guardrail-hardening` từ `main` hiện tại (đang ahead `origin/main` 3 commit, chưa push) và có commit plan file `AI_CODE_RISK_GUARDRAIL_PLAN.md` hay không.
3. Xác nhận quyền ghi file ngoài workspace: `C:/Users/Acer/.config/opencode/opencode.jsonc`, `agents/*.md`, `commands/*.md`, `AGENTS.md` (sẽ backup trước khi sửa).
4. Xác nhận có tạo `.hub-project` marker trong `C:/Users/Acer/Desktop/Dan on food/DOAU` hay không (không bắt buộc vì workspace match đã hoạt động).
5. Xác nhận push/merge branch sau khi hoàn tất và review (mặc định không tự push).

## 10. Next step

- Chờ user trả lời "duyệt plan" + xác nhận mục 9 -> bắt đầu Phase 0 (baseline + tách dirty tree) rồi Phase 1.
