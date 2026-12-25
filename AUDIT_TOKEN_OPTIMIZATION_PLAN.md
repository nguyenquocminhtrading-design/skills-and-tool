# PLAN — Tối ưu token cho audit độc lập (chưa code)

> **Ngày tạo:** 2026-12-25
> **Owner:** OpenCode agent (đề xuất cho user duyệt)
> **Status:** executed 2026-12-25 on branch `feature/audit-token-optimization` (user approved "chạy theo recommend"); pilot replay + new task compact audits passed (R1 NEEDS_REVISION -> R2 delta APPROVED); merge/push pending user
> **Purpose:** Giữ độ chắc của audit lần 2 nhưng giảm mạnh token/time tiêu tốn; thay cơ chế "full diff + full evidence + full re-audit mỗi vòng" bằng audit theo risk tier, packet tối thiểu, delta re-review và bằng chứng deterministic.
> **Inputs:** 8 vòng audit thực tế của task guardrail-hardening (2026-12-24→25), kích thước bundle/round, rule `14-independent-audit.md`, `13-testing.md`, `evals/checklists/agent-workflow.md`, `reports/guardrail-hardening-handoff.md`.
> **Ràng buộc:** Không code trong bước này. Mọi thay đổi code/config sau khi user duyệt plan.

---

## 1. Góc nhìn: token đang bị đốt ở đâu

Dữ liệu thực tế từ task guardrail-hardening:
- Round 8 (bản sanitized): `plan.md` ~32KB + `repo.diff` ~239KB + `host-config.diff` ~38KB + `verification.txt` ~7KB + `branch-dryrun.txt` ~43KB + `clarifications.md` ~2KB + `selfscan.txt` ~0.4KB ≈ **362KB input** => ước tính **~90–110k tokens** chỉ cho 1 lượt audit.
- Các round trước còn lớn hơn (repo.diff 250–270KB + handoff/ledger 20–30KB + verification).
- **8 vòng audit** => ước tính **~700k–850k input tokens** cho reviewer + output findings + token của main session để sửa/chạy lại + token tool lặp lại. Chưa kể thời gian chờ.

Nguyên nhân chính (không phải do "audit cần nhiều token" một cách tự nhiên):

| # | Nguyên nhân | Bằng chứng trong task này | Hệ quả |
|---|---|---|---|
| 1 | **Full diff + full evidence mỗi vòng** | `repo.diff` ~239–270KB; `branch-dryrun.txt` 43KB liệt kê 370 findings lặp path; evidence docs (handoff, benchmark, plan) nằm chung diff | 70–85% input là phần không cần đọc để ra quyết định |
| 2 | **Full re-audit từ đầu sau mỗi fix nhỏ** | 8 vòng, mỗi vòng gửi lại toàn bộ diff + bối cảnh | Token tăng tuyến tính theo số vòng; độ chắc tăng không tương xứng |
| 3 | **Low/Medium không phân luồng** | Mỗi vòng reviewer lại tìm thêm Low mới, lại sửa, lại full re-audit | Vòng lặp vô hạn, tốn token cho lỗi không chặn ship |
| 4 | **Bằng chứng trùng lặp & raw log** | verify/doctor/validator/test chạy lại, output lặp PASS lines; 370 findings thô | Reviewer phải đọc lại dữ liệu deterministic mà máy đã kiểm được |
| 5 | **Reviewer output dài, không schema** | Findings narrative dài, trích dẫn lặp, nhiều Low | Tăng token output + token main session đọc/sửa |
| 6 | **Không có state giữa các vòng** | Không có finding ID/status; mỗi reviewer mới phải tự suy lại toàn bộ | Không làm delta review được, không biết finding nào đã đóng |
| 7 | **Một model/tier cho mọi thứ** | Cùng model cho cả docs-only lẫn high-risk | Trả giá cao cho việc dễ; không dành budget cho phần rủi ro thật |
| 8 | **Diff trộn file sinh/evidence với code** | Handoff 20KB, benchmark rows, dryrun logs nằm trong diff/bundle | Nhiễu context, dễ gây anchoring, tốn token |

**Kết luận góc nhìn:** Độ chắc không tỉ lệ thuận với token. Phần lớn giá trị nằm ở:
1. **Deterministic gate** (test/scan/validator) chạy rẻ, verdict rõ, không cần LLM đọc lại.
2. **Review semantic/risk** trên **diff tối thiểu + contract ngắn**.
3. **Delta re-review** sau fix, chỉ xem phần thay đổi + trạng thái finding cũ.
4. **Phân tầng rủi ro**: việc thường audit gọn; high-risk mới dùng full fresh audit + model khác/human sign-off.
5. **Luật dừng rõ ràng**: chỉ Critical/High chặn; Medium/Low còn lại ghi residual + human sign-off, không mở vòng mới.

---

## 2. Mục tiêu & acceptance criteria của plan

- **Mục tiêu:** giảm token/time audit ≥ **60–75%** so với baseline 8 vòng full-bundle, trong khi **không giảm khả năng phát hiện Critical/High** (đo bằng pilot + seeded-bug/replay).
- **Acceptance criteria:**
  1. Audit packet chuẩn ≤ **20–25k tokens ước tính** (≤ ~80–100KB) cho T1; T2 high-risk ≤ ~40k tokens; không bundle nào chứa handoff/ledger/benchmark/raw-log lặp.
  2. Mặc định **tối đa 2 vòng**: R1 full packet + R2 delta (chỉ file/hunk thay đổi + trạng thái findings + test bị ảnh hưởng). Vòng 3 chỉ khi có Critical/High mới hoặc scope đổi >30%.
  3. **Low không block/không kéo vòng mới** (chỉ log backlog). Medium: fix nếu trivial hoặc user accept residual; chỉ Critical/High block ship.
  4. Reviewer output có schema ngắn gọn (≤ ~1.2k tokens), chỉ gồm verdict + findings có severity/file:line/fix + limitations; không lặp diff/quote dài.
  5. Có **audit state** lưu finding ID/status/severity/round + hash file/hunk để R2 biết đúng phần delta.
  6. Pilot trên tối thiểu 2–3 task (1 normal, 1 high-risk, 1 docs) đạt giảm ≥60% token ước tính, số vòng median ≤2, không bỏ sót Critical/High so với baseline.
  7. High-risk vẫn giữ: fresh context, không prior audit conclusions, human sign-off, model khác khi có.

---

## 3. Thiết kế giải pháp (không code ở bước này)

### 3.1. Audit packet tối thiểu ("minimal sufficient evidence")

Thay vì gửi "mọi thứ", packet gồm đúng 4 phần, mỗi phần có budget:

| Phần | Nội dung | Budget đề xuất | Ghi chú |
|---|---|---|---|
| `contract.md` | Goal, acceptance criteria có ID (`AC-1..`), in/out scope, risk tier, file allowed/forbidden | ≤ 4KB | Không chứa narrative/plan dài, không chứa prior audit |
| `diff.patch` | Chỉ **authored code/docs** so với base; loại evidence files (`reports/guardrail-hardening-handoff.md`, `benchmark-log.md`, `ledger`, raw logs), binary/generated assets | ≤ 60KB (T1), ≤ 120KB (T2), nếu lớn hơn thì split `diff-primary.patch` + `diff-appendix/` theo module, reviewer đọc appendix on-demand | Có diff stat + file list + hash để reviewer biết phần nào chưa xem |
| `verification.digest.md` | Kết quả deterministic cô đọng: command, exit code, PASS/FAIL counts, danh sách test/check đã chạy, artifact/hash path; **không dán full PASS lines/raw findings** | ≤ 4KB | Raw log để ở đường dẫn riêng, reviewer chỉ đọc khi cần kiểm chứng cụ thể |
| `evidence-index.md` | Danh sách file evidence kèm path + sha256 + mô tả 1 dòng; raw dryrun chỉ đưa summary (counts theo category + top paths) thay vì 370 dòng lặp | ≤ 2KB | Reviewer muốn xem raw thì đọc file chỉ định (grep/read) |

**Quy tắc loại trừ bắt buộc khỏi diff gửi reviewer:**
- Handoff report, audit report, ledger, benchmark log, decision log (tránh anchoring + nhiễu).
- Lockfile/generated assets/binary; chỉ ghi hash + scanner verdict.
- Plan dài >10KB: thay bằng contract trích xuất (acceptance criteria + scope + risk).
- Findings cũ của audit trước (trừ bản delta R2 có ID/status).

### 3.2. Phân tầng rủi ro (risk tier) — "cheap by default, expensive on risk"

| Tier | Khi nào | Audit áp dụng | Model/context |
|---|---|---|---|
| **T0 — Trivial/docs** | Chỉ docs/comment/test data, không đổi logic/config/permissions, ≤ ~20 dòng | Deterministic checks + 1 reviewer gọn (packet ≤ 8–10k tokens) hoặc self-check + peer-check nếu user đồng ý | Cùng model; 1 vòng, không R2 nếu không Critical/High |
| **T1 — Normal code** | Feature/fix thường, không chạm tiền/auth/migration/host config | R1 full packet tối thiểu; R2 chỉ delta nếu có Critical/High/Medium cần sửa | Cùng model, fresh context |
| **T2 — High-risk** | Tiền/financial logic, DB migration, auth/permissions, production/host config, dữ liệu nhạy cảm/DOAU protected paths | R1 full packet (có thể rộng hơn ≤40k); R2 delta; **final delta review bằng model khác nếu có**; human sign-off bắt buộc | Fresh context, không prior conclusions; model khác khi có |

T2 không có nghĩa gửi full mọi thứ: vẫn dùng packet + digest + evidence index; chỉ nâng budget và yêu cầu model khác ở lượt cuối.

### 3.3. Vòng audit & luật dừng (delta re-review)

- **R1 (full compact):** Reviewer nhận packet tối thiểu; trả JSON/Markdown schema:
  - `verdict`: APPROVED / NEEDS_REVISION
  - `findings`: `[id, severity (Critical/High/Medium/Low), file:line, issue, fix, blocking(true/false)]`
  - `limitations`
- **Fix & map:** Main agent sửa; tạo `audit-state.json`: finding ID → status (fixed/accepted/not_applicable), commit/hunk liên quan; test/validator chạy lại; cập nhật packet delta.
- **R2 (delta only):** Gửi:
  - Findings R1 + trạng thái + diff của các hunk liên quan (hoặc full hunk nhỏ ≤10KB/file)
  - Danh sách file thay đổi sau R1 + hash
  - Test/validator bị ảnh hưởng + kết quả summary
  - Nếu có Critical/High mới → reviewer được phép yêu cầu thêm file liên quan (on-demand) thay vì gửi toàn bộ từ đầu.
- **Luật dừng:**
  - Hết Critical/High + không có Medium blocking → **dừng**, ghi residual Low/Medium accepted + human sign-off (nếu high-risk).
  - Tối đa **2 vòng mặc định**; vòng 3 chỉ khi phát sinh Critical/High mới hoặc scope thay đổi >30% / chạm surface T2 mới.
  - Low không được yêu cầu fix trong audit; chỉ backlog (`bugs.md`/checklist/benchmark) và không chặn merge/push.
  - Nếu user muốn "zero known issues" → chọn chế độ deep riêng, không mặc định.

### 3.4. Reviewer prompt & output tối ưu

- Prompt ngắn gọn, cố định template ~300–500 tokens: scope, file list, severity definition, yêu cầu **chỉ nêu finding có bằng chứng**, **không viết lại diff**, **không lặp raw output**, output giới hạn (~≤1.2k tokens; tối đa 15 findings, gộp Low thành 1 mục).
- Reviewer được quyền đọc file cụ thể trong packet (read/grep) thay vì nhét hết nội dung vào prompt; packet dùng file nhỏ, có mục lục + hash.
- Findings phải có ID ổn định (`R1-H1`, `R1-M2`) để R2 tham chiếu.
- Không bao giờ gửi kết luận audit trước/handoff narrative (giữ rule 14); R2 chỉ gửi finding IDs của chính R1 như trạng thái cần xác nhận (không gửi "bài học" hay tranh luận dài).

### 3.5. Tận dụng deterministic checks thay vì LLM

- Test/lint/typecheck/validator/scanner/gitignore/origin checks do script chạy → chỉ gửi **summary** (exit code, counts, danh sách check fail nếu có) cho reviewer.
- Các việc như đếm PASS lines, kiểm tra file tồn tại, regex patterns, git status, encoding: không giao LLM kiểm lại; validator tự fail.
- Reviewer tập trung vào: logic sai, edge case chưa test, rủi ro bảo mật/dữ liệu, thiết kế contract/gate, mâu thuẫn spec ↔ code, bằng chứng chưa đủ.
- Bỏ các static string check trùng lặp giữa `run-evals.ps1` và `validate_workflows.py` (đã bị audit nêu ở L5) để giảm maintenance + output token.

### 3.6. State, đo lường, ledger

- `audit-state.json` (hoặc trong ledger): task, tier, base commit, current commit, acceptance criteria IDs, rounds, findings IDs/status/severity, packet hash/bytes, token proxy = `ceil(bytes/4)` (hoặc token thật nếu host log có), reviewer model/context, stop reason.
- Metric audit: `packet_bytes`, `estimated_input_tokens`, `output_tokens_est`, `rounds`, `blocking_findings`, `accepted_residuals`, `escaped_bugs`.
- Lưu raw logs/evidence ở thư mục riêng (không nhét vào packet), link bằng path + hash.
- Rule cứng: evidence files (handoff, benchmark, ledger) **không được** nằm trong reviewer diff; nếu cần reviewer xác minh evidence riêng thì audit theo lượt riêng với excerpt giới hạn.

---

## 4. Các phase triển khai (khi user duyệt — chưa code)

| Phase | Việc | Output | Gate | Ước lượng |
|---|---|---|---|---|
| 0 | Baseline & định nghĩa metric: ghi lại kích thước/token proxy các bundle cũ; chốt ngân sách T0/T1/T2; chốt luật dừng | `audit-budget.md` (hoặc mục trong rule 14) | user approves budget/tier | 0.5 ngày |
| 1 | Chuẩn hóa contract/spec & evidence separation: contract ngắn có AC IDs; quy định evidence files không đưa vào reviewer diff; cập nhật template plan/handoff/audit-report + rule 13/14/checklist | rule/template updates | validator/checklist pass | 0.5–1 ngày |
| 2 | Thiết kế & viết prompt/schema reviewer gọn; quy trình R1/R2 delta; luật dừng; risk tier | reviewer prompt/skill update (draft) | review by user; thử 1 case giả lập | 1 ngày |
| 3 | Tooling (khi duyệt): builder packet (loại evidence, budget/cap, diff split, digest generation, hash), audit-state, delta packet builder, cập nhật `hub-review`/ledger/metrics | scripts/tools + command/agent updates | unit tests cho builder (loại file, cap, hash, delta) | 1–2 ngày |
| 4 | Pilot: chạy trên 1 task normal + 1 task high-risk (hoặc replay guardrail task bằng bundle thu gọn) + 1 docs; đo token proxy, số vòng, findings; so sánh baseline; seeded-bug replay nếu có | pilot report | giảm ≥60% token, median ≤2 vòng, không sót Critical/High | 1 ngày |
| 5 | Rollout: mặc định dùng compact packet/R1-R2; giữ `/hub-review-deep` cho trường hợp đặc biệt; cập nhật README/handoff | docs + config | user sign-off | 0.5 ngày |

---

## 5. Rủi ro & biện pháp

| Rủi ro | Mức | Biện pháp |
|---|---|---|
| Packet quá gọn làm reviewer bỏ sót lỗi | Trung bình | Digest có đủ file list/diff stat/hash; reviewer được đọc thêm file on-demand; T2 giữ budget rộng hơn + model khác; pilot đo sót Critical/High |
| Delta re-review bỏ sót tác động dây chuyền | Trung bình | R2 gửi thêm callers/tests liên quan theo dependency map; nếu fix >30% scope hoặc chạm surface mới → quay lại T1/T2 full packet |
| Luật dừng làm còn Medium/Low tồn đọng | Thấp–TB | Ghi residual rõ + user sign-off; Medium blocking nếu ảnh hưởng AC/security; backlog có owner |
| Evidence files bị đưa lại vào diff gây nhiễu/anchoring | Thấp | Builder loại cứng path evidence; test builder kiểm tra không có handoff/benchmark/ledger |
| T0/T1 bỏ sót vì đánh giá tier sai | Trung bình | Tier auto-rule (đường dẫn nhạy cảm/host config/auth/money/migration → T2); tier ghi trong contract; reviewer được nâng tier nếu thấy rủi ro |
| Không có model khác cho T2 | Trung bình | Human sign-off vẫn bắt buộc; ghi same-model limitation; optional nếu sau này có model khác |
| Đo token proxy sai lệch | Thấp | Dùng bytes/4 ước tính + nếu host log token thật thì ưu tiên; so sánh tương đối giữa các vòng |

---

## 6. Điểm cần user quyết định trước khi code

1. **Ngân sách packet mặc định:** chấp nhận T1 ≤ ~20–25k tokens ước tính (~80–100KB), T2 ≤ ~40k tokens, T0 ≤ ~8–10k? (Recommend: có)
2. **Luật dừng:** tối đa 2 vòng mặc định, Low không block, Medium residual được accept + human sign-off? (Recommend: có; chỉ Critical/High + Medium ảnh hưởng AC/security mới block)
3. **Risk tier:** T2 tự động khi chạm tiền/financial, migration, auth/permissions, host config, dữ liệu nhạy cảm/DOAU protected paths? (Recommend: có)
4. **Model khác cho T2:** hiện có model khác khả dụng không, hay chỉ dùng human sign-off + ghi limitation? (Recommend: dùng nếu có; không thì human sign-off)
5. **Deep mode:** giữ `/hub-review-deep` (full packet, không giới hạn vòng) cho task đặc biệt/user yêu cầu? (Recommend: có, nhưng không mặc định)
6. **Pilot:** chạy pilot trên task mới (normal + high-risk) hay replay task guardrail để so sánh trực tiếp? (Recommend: replay + 1 task mới)

---

## 8. Kết quả thực thi & pilot (2026-12-25)

- Đã triển khai Phase 0–4 trên branch `feature/audit-token-optimization` (base `feb6305`): rule 14 token-budget/tier/stop-rule; template plan (risk tier/AC ID) & handoff (audit efficiency); ledger schema; checklist; tool `agent-runtime/tools/audit-packet.py` + unit tests `evals/test_audit_packet.py` (6 tests PASS); host commands `/hub-review` compact + `/hub-review-deep`, `hub-reviewer` compact output cap + deep/shard preserved; READMEs, run-evals, hub-doctor, verify-hub cập nhật.
- **Pilot replay guardrail T2:** prompt 130,390 bytes / 32,598 token ước tính vs baseline round-8 sanitized bundle 362,000 bytes / ~90,500–110,000 tokens => **~64% reduction**; auto split 1 appendix; loại evidence files (plan/handoff/benchmark; lưu ý bản pilot build trước khi sửa R1-H1 nên còn loại ledger README — sau fix pattern chỉ loại `agent-runtime/ledger/*.json`). Chi tiết: `reports/audit-token-optimization-handoff.md`.
- **Pilot task mới (chính task này):** R1 packet 66,591 bytes / 16,648 tokens; compact reviewer R1 `NEEDS_REVISION` (1 High + 2 Medium blocking + Low); sửa batch; R2 delta 19,080 bytes / 4,770 tokens -> `APPROVED` không còn finding. Tổng input 2 vòng ~21.4k tokens.
- **Quyết định recommended đã áp dụng:** budgets T0/T1/T2 = 40/100/160KB; tier auto T2; max 2 rounds mặc định; Low non-blocking; Medium chỉ block AC/security/data integrity; giữ `/hub-review-deep`; pilot replay + task mới.
- **Verification:** `run-evals.ps1` exit 0 — 124 PASS / 0 FAIL (gồm packet unit tests + workflow structural + push tests); `verify-hub.ps1` exit 0; `hub-doctor.ps1` failed=0 warnings=2; `validate_workflows.py` PASS; `test_audit_packet.py` 6 tests OK.
- **Residual:** same-model limitation; token proxy bytes/4; pilot nhỏ; shell-ask runtime UI smoke test chưa chạy; host config backup ở temp; branch chưa merge/push.

---

## 7. Next step (kế hoạch gốc)

- User trả lời 6 quyết định ở mục 6 (hoặc chọn recommended hết) → bắt đầu Phase 0–1 (rules/templates/budget), sau đó Phase 2–3 (prompt/tooling), Phase 4 pilot trước khi đổi default.
- Chưa sửa bất kỳ code/config nào cho đến khi user duyệt plan này.
