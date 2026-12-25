# Trung tâm trí tuệ tác tử - README vận hành

Kho mã nguồn này là một **trung tâm vận hành tác tử**: gồm rào chắn, bộ định tuyến, vai trò, chuỗi prompt, kỹ năng chuyên môn, bộ nhớ dự án, registry MCP, xác thực và cổng đánh giá.

README này mô tả:

- Mỗi thư mục có chức năng gì.
- Thư mục nào đang hoạt động, thư mục nào không khả dụng.
- Tác tử đọc và xử lý thông tin theo thứ tự nào.
- Dữ liệu đi qua các lớp như thế nào.
- Cách chạy xác thực và cổng eval.
- Cấu trúc sơ đồ cây và hợp đồng giữa các mô-đun.

---

## 1. Nguồn sự thật

Không được suy đoán thư mục gốc hub từ tên máy tính hoặc từ README.

Thứ tự nguồn sự thật:

1. [AGENTS.md](./AGENTS.md): chính sách workspace và thứ tự ưu tiên.
2. [hub-manifest.json](./hub-manifest.json): manifest có thể thực thi, danh sách tầng đang hoạt động/không khả dụng và điểm vào.
3. [hub-router.json](./mcp-registry/hub-router.json): định tuyến theo ý định, ưu tiên, độ mơ hồ và nhiều ý định.
4. [skills-index-summary.json](./skills-index-summary.json): index nhanh cho kỹ năng đang hoạt động.
5. [project-map.json](./agent-memory/project-map.json): ánh xạ bộ nhớ dự án.
6. File nguồn trong dự án hiện tại: code, config, tests, schema, data.

Quy tắc:

- `hub-manifest.json` quyết định tầng nào có thể tải.
- `hub-router.json` quyết định giao thức nào cho tác vụ.
- Nếu manifest đánh dấu không khả dụng, tác tử không được định tuyến vào thư mục đó.
- Nếu bộ định tuyến tham chiếu file không tồn tại, trình xác thực phải thất bại.
- Nếu mã nguồn và bộ nhớ xung đột, mã nguồn hiện tại và chỉ dẫn người dùng có ưu tiên cao hơn bộ nhớ cũ.
- Nếu host không tự động tải `AGENTS.md`, tác tử phải tự resolve manifest và bộ định tuyến.

---

## 2. Trạng thái của 18 tầng

| ID | Tầng | Trạng thái | Điểm vào / đường dẫn thực tế | Chức năng |
|---:|---|---|---|---|
| 1 | guardrails | đang hoạt động | [guardrails/AGENTS.md](./guardrails/AGENTS.md) | Chặn tuyệt đối, xác nhận, an toàn dữ liệu, an toàn code |
| 2 | ponytail | đang hoạt động | [ponytail/ponytail/AGENTS.md](./ponytail/ponytail/AGENTS.md) | YAGNI, reuse, stdlib, dependency, anti-bloat |
| 3 | agent-personas | đang hoạt động | [agent-personas/README.md](./agent-personas/README.md) | Chọn tư duy/chuyên gia cho tác vụ |
| 4 | cost-optimizer | đang hoạt động | [cost-optimizer/SKILL.md](./cost-optimizer/SKILL.md) | Lựa chọn model, ngân sách token, cache |
| 5 | prompt-library | đang hoạt động | [prompt-library/SKILL.md](./prompt-library/SKILL.md) | Prompt cho tác vụ, prompt theo vai trò, chuỗi nhiều bước |
| 6 | orchestration-patterns | đang hoạt động | [orchestration-patterns/README.md](./orchestration-patterns/README.md) | Tuần tự, song song, critic-reviser, con người trong vòng lặp, RAG |
| 7 | web-design-hub | đang hoạt động | [web-design-hub/SKILL.md](./web-design-hub/SKILL.md) | Quy trình UI, shadcn, animation, Figma, chart |
| 8 | awesome-agent-skills | đang hoạt động | [awesome-agent-skills/awesome-agent-skills/README.md](./awesome-agent-skills/awesome-agent-skills/README.md) | Catalog kỹ năng chuyên môn |
| 9 | agent-skills | đang hoạt động | [agent-skills/agent-skills/AGENTS.md](./agent-skills/agent-skills/AGENTS.md) | React, composition, Vercel, kỹ năng deploy |
| 10 | installed-codex-skills | đang hoạt động | [installed-codex-skills/design-system-codex/SKILL.md](./installed-codex-skills/design-system-codex/SKILL.md) | Kỹ năng Codex đã cài đặt |
| 11 | awesome-design-skills | không khả dụng | không có điểm vào | Không định tuyến tác tử vào tầng này |
| 12 | mcp-registry | đang hoạt động | [mcp-registry/registry.json](./mcp-registry/registry.json) | Index MCP nhanh và tra cứu tài nguyên hub |
| 13 | awesome-mcp-servers | không khả dụng | không có điểm vào | Không định tuyến tác tử vào catalog đầy đủ |
| 14 | tool-catalog | đang hoạt động | [100_github_repos_chi_tiet_chuc_nang.md](./100_github_repos_chi_tiet_chuc_nang.md) | Catalog 100 tool/repo và tình huống sử dụng |
| 15 | evals | đang hoạt động | [evals/README.md](./evals/README.md) | Checklist và cổng tự động |
| 16 | agent-memory | đang hoạt động | [agent-memory/SKILL.md](./agent-memory/SKILL.md) | Sở thích người dùng, ngữ cảnh dự án, quyết định, lỗi |
| 17 | agent-runtime | đang hoạt động | [agent-runtime/README.md](./agent-runtime/README.md) | Rules/skills runtime, workflows, router, templates |
| 18 | reporting-hub | đang hoạt động | [reporting-hub/SKILL.md](./reporting-hub/SKILL.md) | Quy trình báo cáo tháng: render HTML, chart Plotly, PPTX native + embed font, visual gate |

Hai tầng không khả dụng không phải là "placeholder rỗng" được coi như đã có:

- `awesome-design-skills/` không có file điểm vào.
- `MCP/MCP/` không có file điểm vào.

Nếu sau này có checkout nội dung, phải cập nhật manifest và chạy trình xác thực trước khi đặt trạng thái `active`.

---

## 3. Sơ đồ cây repository

```text
<hub-root>/
|-- AGENTS.md                         # Chính sách workspace, thứ tự ưu tiên, giao thức thực thi
|-- .gitignore                        # Chặn commit secrets + dữ liệu tài chính/DOAU
|-- hub-manifest.json                 # Manifest 18 tầng có thể thực thi
|-- skills-index-summary.json         # Index kỹ năng nhanh
|-- verify-hub.ps1                    # Trình xác thực graph/schema/reference
|-- sync-hub.ps1                      # Đồng bộ repository lồng nhau
|-- install-essential-tools.ps1       # Cài tool developer tùy chọn
|-- push_to_github.ps1                # Push an toàn: stage tường minh, chặn main, quét nhạy cảm, DryRun
|-- push_to_github.bat                # Wrapper gọi push_to_github.ps1
|-- README.md                         # Tài liệu vận hành
|-- AI_CODE_RISK_GUARDRAIL_PLAN.md    # Plan siết guardrail 7 nguyên tắc giảm rủi ro AI code
|
|-- guardrails/
|   |-- AGENTS.md                     # Điểm vào guardrail
|   |-- hard-stops.md                 # Các hành động không bao giờ được làm
|   |-- confirmation-required.md      # Các hành động cần xác nhận của người dùng
|   |-- data-safety.md                # PII, secret, xử lý dữ liệu
|   `-- code-safety.md                # Quy tắc thực thi an toàn
|
|-- ponytail/
|   `-- ponytail/                     # Repository lồng nhau
|       |-- AGENTS.md
|       `-- skills/
|           |-- ponytail-review/
|           |-- ponytail-debt/
|           `-- ponytail-audit/
|
|-- agent-personas/
|   |-- README.md
|   |-- frontend-specialist.md
|   |-- fullstack-architect.md
|   |-- ai-integration-expert.md
|   |-- strategic-advisor.md
|   |-- fa-auditor.md
|   |-- technical-writer.md
|   `-- roles/senior-dev.md
|
|-- cost-optimizer/
|   |-- SKILL.md
|   |-- diff-only-protocol.md
|   |-- context-pruning-rules.md
|   |-- token-budget-guide.md
|   |-- cache-strategies.md
|   `-- model-comparison.md
|
|-- prompt-library/
|   |-- SKILL.md
|   |-- tasks/
|   `-- chains/
|
|-- orchestration-patterns/
|   |-- README.md
|   `-- patterns/
|       |-- sequential-pipeline.md
|       |-- song song-fanout.md
|       |-- critic-reviser.md
|       |-- con người trong vòng lặp.md
|       `-- rag-enhanced.md
|
|-- web-design-hub/
|   |-- SKILL.md
|   |-- shadcn-reference/
|   |-- animation-cheatsheet/
|   |-- color-tools/
|   |-- figma-to-code/
|   |-- design-system-guide/
|   |-- modern-recipes/
|   |-- vision-to-code/
|   |-- chart-design-standard/
|   `-- font-guide/
|
|-- awesome-agent-skills/
|   `-- awesome-agent-skills/          # Repo catalog lồng nhau
|
|-- agent-skills/
|   `-- agent-skills/                  # Repository lồng nhau
|       `-- skills/
|           |-- react-best-practices/
|           |-- composition-patterns/
|           |-- react-view-transitions/
|           |-- react-native-skills/
|           |-- vercel-optimize/
|           `-- deploy-to-vercel/
|
|-- installed-codex-skills/
|   |-- design-system-codex/
|   `-- vercel-react-best-practices/
|
|-- mcp-registry/
|   |-- README.md
|   |-- registry.json
|   `-- hub-router.json
|
|-- evals/
|   |-- README.md
|   |-- run-evals.ps1
|   |-- checklists/
|   |-- templates/
|   `-- benchmarks/
|
|-- agent-memory/
|   |-- SKILL.md
|   |-- project-map.json
|   |-- resolve-project.ps1
|   |-- global/
|   `-- projects/
|       |-- _TEMPLATE/
|       |-- ai-cv-generator/
|       |-- vjc-corporate-fin/
|       `-- doau/
|
|-- reporting-hub/                       # Tầng 18: kỹ năng báo cáo tháng (HTML/PPTX/visual gate)
|   |-- SKILL.md
|   |-- html-render-pipeline/
|   |-- plotly-chart-export/
|   |-- pptx-native-export/
|   |-- pptx-render-verify/
|   |-- visual-quality-gate/
|   `-- monthly-report-pipeline/
|
|-- 10_essential_dev_repos.md
|-- 100_github_repos_chi_tiet_chuc_nang.md
|-- TOP_100_GITHUB_REPOS_FOR_AI_AGENT_OPTIMIZATION.md
`-- Color Palette Templates - UI UX Master Guide.md
```

---

## 4. Hợp đồng của từng thư mục

### 4.1. Mặt phẳng điều khiển gốc

#### `AGENTS.md`

- Chứa chính sách workspace.
- Định nghĩa thứ tự ưu tiên, quy tắc cứng và giao thức thực thi.
- Không phải là manifest; không được dùng để phát hiện tầng.

#### `hub-manifest.json`

- Nguồn sự thật cho trạng thái và điểm vào.
- `active`: tầng có thể tải.
- `unavailable`: tầng không được định tuyến.
- `required_root_files`: file bắt buộc cho trình xác thực.
- `active_layer_ids`: danh sách tầng đang hoạt động.

#### `mcp-registry/hub-router.json`

- Định tuyến request của người dùng theo keyword và intent.
- Có `default_route`, `priority`, `ambiguity_policy`, `multi_intent`.
- Mỗi route trỏ đến file giao thức.
- Không được tự suy ra route nếu còn mơ hồ.

#### `skills-index-summary.json`

- Index nhanh cho kỹ năng đang hoạt động.
- Giảm tải context.
- Không được dùng để thay thế chi tiết kỹ năng khi tác vụ cần quy tắc đầy đủ.

#### `verify-hub.ps1`

- Xác thực manifest, bộ định tuyến, registry, skill index và reference Markdown.
- Thoát mã khác 0 khi graph thất bại.
- Không phải hành vi eval; chỉ xác thực cấu trúc và reference.

#### `sync-hub.ps1`

- Đồng bộ repository lồng nhau đã đang hoạt động.
- Dùng resolve root từ `$MyInvocation.MyCommand.Path`.
- Không đồng bộ tầng không khả dụng.

### 4.2. An toàn và đơn giản hóa

#### `guardrails/`

Đầu vào:

- Request của người dùng.
- Các hành động được đề xuất: delete, deploy, database migration, external call, secret handling.

Đầu ra:

- Cho phép / hỏi xác nhận / chặn tuyệt đối.

Hợp đồng:

- Rào chắn có ưu tiên cao hơn vai trò, prompt và cost.
- Không được bypass bằng cách nói "người dùng đã xác nhận trước".
- Xác nhận phải xảy ra tại thời điểm hành động.

#### `ponytail/ponytail/`

Đầu vào:

- Thay đổi code hoặc dependency được đề xuất.

Đầu ra:

- Quyết định YAGNI.
- Gợi ý reuse.
- Lựa chọn native/stdlib.
- Lựa chọn dependency hiện có.
- Dependency mới chỉ là phương án cuối.

Hợp đồng:

- Code review cần phải kiểm tra anti-bloat.
- Không được cài package mới khi chưa hoàn tất kiểm tra 5 bước.

### 4.3. Lập luận và thực thi

#### `agent-personas/`

Đầu vào:

- Intent của tác vụ.

Đầu ra:

- Vai trò, ưu tiên, góc nhìn review và phong cách giao tiếp.

Hợp đồng:

- Vai trò thay đổi góc nhìn chất lượng, không thay đổi policy an toàn.
- Vai trò không được overwrite rào chắn.
- `frontend-specialist` cho UI.
- `fullstack-architect` cho thiết kế system/API/data.
- `ai-integration-expert` cho LLM/RAG.
- `strategic-advisor` cho chiến lược kinh doanh.
- `fa-auditor` cho kiểm toán tài chính.
- `technical-writer` cho tài liệu.
- `roles/senior-dev.md` cho chuẩn code review.

#### `cost-optimizer/`

Đầu vào:

- Độ phức tạp tác vụ.
- Kích thước context.
- Khả năng model.

Đầu ra:

- Gợi ý lựa chọn model.
- Chiến lược pruning context.
- Quy tắc output diff-only.

Hợp đồng:

- Bộ tối ưu chi phí có ưu tiên thấp hơn safety và correctness.
- Không được cắt context làm mất bằng chứng.
- Không được dùng lựa chọn model để bỏ qua xác thực.

#### `prompt-library/`

Đầu vào:

- Loại tác vụ.
- Vai trò.

Đầu ra:

- Prompt hoặc chuỗi tác vụ.

Hợp đồng:

- `tasks/` cho tác vụ một bước.
- `chains/` cho tác vụ nhiều bước có thứ tự.
- Thư viện prompt không thay thế bộ định tuyến.
- File prompt phải tồn tại và được trình xác thực xác nhận.

#### `orchestration-patterns/`

Đầu vào:

- Đồ thị dependency của tác vụ.
- Số lượng subtask độc lập.
- Nhu cầu xác nhận của con người.

Đầu ra:

- Tuần tự pipeline.
- Fan-out song song.
- Critic-reviser.
- Human-in-loop.
- Quy trình RAG nâng cao.

Hợp đồng:

- Chỉ dùng orchestration khi tác vụ có dependency hoặc tính song song rõ ràng.
- Không tách tác tử nếu tác vụ có thể xử lý trong một call.
- Mỗi subtask phải có contract output và bằng chứng.

### 4.4. Kỹ năng chuyên môn

#### `web-design-hub/`

Đầu vào:

- Yêu cầu UI.
- Mockup.
- Figma tokens.
- Yêu cầu chart.

Đầu ra:

- Component recipe.
- Design tokens.
- Quyết định animation.
- Chuẩn chart.
- Mục tiêu eval UI.

Hợp đồng:

- Tải `SKILL.md` trước.
- Kiểm tra shadcn/native/Tailwind trước khi custom.
- Tác vụ UI phải tải checklist eval liên quan.
- `awesome-design-skills` không được tải vì không khả dụng.

#### `awesome-agent-skills/awesome-agent-skills/`

Đầu vào:

- Tra cứu kỹ năng chuyên môn.

Đầu ra:

- Catalog của kỹ năng tác tử và reference bên ngoài.

Hợp đồng:

- Đây là catalog, không phải engine thực thi kỹ năng.
- Tác tử chỉ tải chi tiết khi catalog cho thấy kỹ năng phù hợp.

#### `agent-skills/agent-skills/`

Đầu vào:

- Tác vụ React/Next/Vercel.

Đầu ra:

- React best practices.
- Composition patterns.
- Hướng dẫn tối ưu/deploy Vercel.

Hợp đồng:

- `AGENTS.md` là điểm vào.
- Chi tiết kỹ năng được tải theo tác vụ, không tải toàn bộ repo.

#### `installed-codex-skills/`

Đầu vào:

- Tác vụ tương thích Codex/Cursor.

Đầu ra:

- Design-system rules.
- React best-practice rules.

Hợp đồng:

- Chỉ tải kỹ năng có điểm vào thật.
- Không có fallback sang tầng không khả dụng.

### 4.5. Công cụ, catalog và MCP

#### `mcp-registry/`

Đầu vào:

- Nhu cầu tích hợp tool.
- Loại tác vụ.

Đầu ra:

- Ứng viên MCP server.
- Command package/install.
- Biến môi trường.
- Tình huống sử dụng.

Hợp đồng:

- `registry.json` là index nhanh.
- `hub-router.json` là bộ định tuyến tác vụ.
- `README.md` mô tả cách dùng.
- `MCP/MCP` không khả dụng, vì vậy không được reference như catalog đầy đủ.

#### `10_essential_dev_repos.md`

Đầu vào:

- Nhu cầu tool developer.

Đầu ra:

- 10 tool thiết yếu và tình huống sử dụng.

Hợp đồng:

- Đây là catalog gợi ý, không tự động install.
- Hành động install vẫn phải qua guardrail/xác nhận.

#### `100_github_repos_chi_tiet_chuc_nang.md`

Đầu vào:

- Nhu cầu research/chọn tool.

Đầu ra:

- Catalog sâu và ghi chú kiến trúc.

Hợp đồng:

- Dùng cho research.
- Không được coi là source có thể thực thi.
- Không được lấy command package/install mà không kiểm tra registry.

#### `TOP_100_GITHUB_REPOS_FOR_AI_AGENT_OPTIMIZATION.md`

- Catalog tối ưu alternate/top-level.
- Dùng để đối chiếu khi cần tổng hợp tool/repo.
- Không thay thế manifest/bộ định tuyến.

### 4.6. Đánh giá và bộ nhớ

#### `evals/`

Đầu vào:

- Output đã hoàn thành.
- Domain của tác vụ.

Đầu ra:

- Kết quả cổng graph tự động.
- Kết quả checklist dễ đọc.
- Bằng chứng benchmark.

Hợp đồng:

- `run-evals.ps1` phải pass.
- Checklist liên quan phải được tải.
- `verify-hub.ps1` thất bại thì tác vụ không được đánh dấu hoàn thành.
- Checklist Markdown không thể override cổng tự động.

#### `agent-memory/`

Đầu vào:

- Tên dự án hoặc đường dẫn workspace chính xác.
- Sở thích người dùng.
- Quyết định kiến trúc.
- Lịch sử lỗi.

Đầu ra:

- Đường dẫn context đã resolve.
- Đường dẫn quyết định đã resolve.
- Đường dẫn lỗi đã resolve.

Hợp đồng:

- `project-map.json` là ánh xạ.
- `resolve-project.ps1` là resolver.
- Không guess dự án từ tên thư mục.
- Nếu không resolve được dự án, tác tử phải hỏi người dùng.
- Bộ nhớ là context, không phải nguồn sự thật khi xung đột với code hiện tại.

---

## 5. Sơ đồ quy trình: tác tử xử lý request

```text
Request của người dùng
    |
    v
[0] Resolve thư mục gốc hub
    |  - workspace hiện tại
    |  - $PSScriptRoot
    |  - không bao giờ assume đường dẫn theo máy
    v
[1] Tải chính sách host
    |  - AGENTS.md
    |  - chính sách platform/host
    v
[2] Xác thực manifest
    |  - hub-manifest.json
    |  - tầng đang hoạt động/không khả dụng
    v
[3] Tải rào chắn
    |  - chặn tuyệt đối
    |  - cần xác nhận
    |  - an toàn dữ liệu/code
    v
[4] Resolve ngữ cảnh dự án
    |  - sở thích người dùng
    |  - tên dự án/workspace
    |  - resolve-project.ps1
    v
[5] Định tuyến ý định
    |  - hub-router.json
    |  - ưu tiên
    |  - chính sách mơ hồ
    |  - nhiều ý định
    v
[6] Chọn giao thức
    |  - vai trò
    |  - chuỗi prompt
    |  - kỹ năng chuyên môn
    |  - MCP/tool
    v
[7] Thực thi phạm vi an toàn nhỏ nhất
    |  - inspect trước mutation
    |  - bảo toàn dữ liệu
    |  - apply kiểm tra Ponytail
    |  - xác thực kết quả chính xác
    v
[8] Chạy đánh giá
    |  - checklist liên quan
    |  - verify-hub.ps1
    |  - evals/run-evals.ps1
    v
[9] Lưu bằng chứng/bộ nhớ
    |  - decisions.md
    |  - bugs.md
    |  - context.md
    |  - bằng chứng benchmark
    v
Phản hồi cuối
    - tóm tắt thay đổi
    - bằng chứng
    - kết quả kiểm thử
    - rủi ro còn tồn tại
```

### 5.1. Resolve route

1. Trích xuất ý định và từ khóa kích hoạt.
2. Tìm tất cả route khớp.
3. Nếu một route: chọn route đó.
4. Nếu nhiều route:
   - chọn priority cao nhất.
   - nếu hòa: chọn ý định tường minh.
   - nếu hòa: chọn độ cụ thể.
   - nếu tie: chọn route_order.
   - nếu vẫn mơ hồ: hỏi người dùng.
5. Nếu nhiều ý định:
   - tách giao thức.
   - gộp giao thức theo thứ tự dependency.
   - hỏi người dùng cho bước phá hủy/không thể hoàn tác.

### 5.2. Thứ tự ưu tiên

Thứ tự ưu tiên:

1. Chính sách host/platform và chỉ dẫn hiện tại của người dùng.
2. Rào chắn cứng và cần xác nhận.
3. Giao thức do bộ định tuyến chọn.
4. Ngữ cảnh dự án và nguồn sự thật hiện tại.
5. Sở thích người dùng.
6. Vai trò.
7. Kỹ năng chuyên môn/chuỗi prompt.
8. Cost optimizer.
9. Checklist eval.

Quy tắc:

- Quy tắc cao hơn ghi đè quy tắc thấp hơn.
- Nếu cùng thứ tự ưu tiên, file cụ thể hơn và chỉ dẫn mới hơn thắng.
- Chặn tuyệt đối không được reinterpret.
- Tài nguyên thiếu/không khả dụng không được tạo fallback giả.

---

## 6. Sơ đồ luồng dữ liệu

```text
Request của người dùng
    |
    v
Ý định + ràng buộc
    |
    +--> Quyết định rào chắn
    |       cho phép / hỏi / dừng
    |
    +--> Resolver dự án
    |       ngữ cảnh dự án / quyết định / lỗi
    |
    +--> Bộ định tuyến
            route + giao thức
                |
                +--> Vai trò
                +--> Chuỗi prompt
                +--> Kỹ năng chuyên môn
                +--> Registry MCP/tool
                +--> Chính sách cost/context
                |
                v
          Kế hoạch thực thi
                |
                v
          Inspect source/data
                |
                v
          Mutation/generation
                |
                v
          Artifact/answer
                |
                +--> Checklist liên quan
                +--> Validator graph
                +--> Runtime/test/build
                |
                v
          Pass / fail / cannot-measure
                |
                +--> thành công: phản hồi + bằng chứng
                +--> fail: fix và chạy lại
                +--> cannot-measure: nêu giới hạn
```

### 6.1. Quyền sở hữu dữ liệu

| Dữ liệu | Chủ sở hữu | Đọc bởi | Ghi bởi |
|---|---|---|---|
| Sở thích người dùng | `agent-memory/global/user-preferences.md` | Mỗi session | Cập nhật sở thích người dùng/tường minh |
| Ngữ cảnh dự án | `agent-memory/projects/<project>/context.md` | Tác vụ dự án | Tác tử khi context thay đổi |
| Nhật ký quyết định | `projects/<project>/decisions.md` | Tác vụ kiến trúc | Tác tử khi có ADR |
| Nhật ký lỗi | `projects/<project>/bugs.md` | Tác vụ debug | Tác tử khi fix bug không tầm thường |
| Pattern đã học | `agent-memory/global/learned-patterns.md` | Implementation lặp lại | Tác tử khi pattern reusable tồn tại |
| Cấu trúc hub | `hub-manifest.json` | Validator/router loader | Người bảo trì |
| Route tác vụ | `mcp-registry/hub-router.json` | Bộ định tuyến | Người bảo trì |
| Skill index | `skills-index-summary.json` | Tra cứu skill | Người bảo trì |
| Kết quả đánh giá | `evals/benchmarks/benchmark-log.md` | Review con người/tác tử | Lần chạy đánh giá tường minh |

### 6.2. Quy tắc an toàn dữ liệu

- Không ghi PII vào log/plain-text.
- Không hardcode secret.
- Không overwrite production config.
- Không clear database/cache khi chưa có xác nhận.
- Không gửi PII ra external service.
- Không dùng lossy conversion cho dữ liệu financial/contracts/audit.
- Input/output phải check type, null, empty, duplicate, boundary.
- Transaction/rollback cần dùng cho data mutation.

---

## 7. Ma trận tương tác thư mục

| Tác vụ | Đọc trước | Sau đó tải | Sau đó thực thi | Cổng |
|---|---|---|---|---|
| Sửa lỗi | `guardrails`, `user-preferences` | bộ định tuyến -> chuỗi bug-fix -> Ponytail | Inspect -> reproduce -> test -> fix | code-quality + cổng eval |
| Xây dựng tính năng | `manifest`, `guardrails` | vai trò -> chuỗi feature-build -> kỹ năng chuyên môn | Design -> implement -> test | code-quality + cổng eval |
| Xây dựng UI | `manifest`, `guardrails` | vai trò frontend -> web-design-hub | Component -> responsive -> interaction | ui-design + cổng eval |
| Mockup sang code | bộ định tuyến | workflow vision-to-code -> vai trò frontend | Inspect mockup -> implement -> compare | ui-design + cổng eval |
| Kiểm toán tài chính | bộ định tuyến | fa-auditor -> ngữ cảnh dự án -> checklist tài chính | Extract -> reconcile -> explain | financial-audit + cổng eval |
| Tích hợp external | bộ định tuyến | registry MCP -> safety check | Select tool -> configure -> test | graph + eval liên quan |
| Tra cứu research/tool | skill index hoặc tool catalog | registry -> detailed catalog | Compare -> recommend | evidence check |
| Bộ nhớ dự án | resolver dự án | context -> quyết định/lỗi | Use -> update nếu cần | graph + xác thực đường dẫn |

---

## 8. Quy trình xác thực và eval

### 8.1. Xác thực cấu trúc

Chạy:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\verify-hub.ps1
```

Trình xác thực kiểm tra:

- File root bắt buộc.
- Điểm vào tầng active.
- Điểm vào tầng unavailable là null.
- Cú pháp JSON.
- Route mặc định.
- Schema ambiguity/multi-intent của router.
- Priority route và target protocol.
- Đường dẫn skill index.
- Đường dẫn registry.
- Đường dẫn Acer hardcode.
- Reference Markdown.

Thoát:

- `0`: graph hợp lệ.
- `1`: graph không hợp lệ.

### 8.2. Cổng eval tự động

Chạy:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\evals\run-evals.ps1
```

Cổng:

1. Chạy `verify-hub.ps1`.
2. Xác nhận checklist bắt buộc tồn tại (`code-quality`, `ui-design`, `api-design`, `performance`, `financial-audit`, `file-hygiene`, `report-deliverable`, `agent-workflow`).
3. Kiểm tra tĩnh guardrail: rule contract/change-safety/audit/metrics, template `plan.md`/handoff, gate trong 5 workflow, `push_to_github.ps1` không còn blind staging, `.gitignore` chặn secrets + dữ liệu DOAU.
4. Validate cấu trúc workflow thật bằng YAML parse (`evals/validate_workflows.py`; yêu cầu Python 3 + PyYAML - cài bằng `python -m pip install pyyaml` nếu thiếu) + kiểm tra `git check-ignore` thật; chạy regression tests của push script trong repo tạm (`agent-runtime/tools/tests/push-to-github.tests.ps1`).
5. Thoát mã khác 0 khi graph/checklist/cấu trúc workflow/guardrail tĩnh/push tests thất bại.

Cổng eval không thay thế runtime/test/build. Tác vụ code/UI/API/finance cần thêm:

- Command test liên quan.
- Command build/runtime + lint/typecheck nếu có.
- Check behavior chính xác.
- Output bằng chứng + `file:line`.

### 8.3. Resolver dự án

Chạy:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\agent-memory\resolve-project.ps1 -ProjectName ai-cv-generator
```

Resolver:

- Đọc `project-map.json`.
- Resolve context/quyết định/lỗi.
- Thất bại nếu dự án không xác định.
- Thất bại nếu file ánh xạ bị thiếu.
- Không đoán dự án.

### 8.4. Guardrail giảm rủi ro AI code (7 nguyên tắc)

Always-on rules được nạp qua `agent-runtime/rules/*.md`:

| Nguyên tắc | Rule / kiểm soát | Enforcement |
|---|---|---|
| 1. Hợp đồng rõ ràng + hỏi khi mơ hồ | [01-task-contract.md](./agent-runtime/rules/01-task-contract.md), [plan.md](./agent-runtime/templates/plan.md) | Gate `contract_confirmed` trong workflow; `hub-plan`/`hub-build` dừng và hỏi nếu thiếu/mơ hồ |
| 2. Guardrail trước khi chạy | [00-guardrails.md](./agent-runtime/rules/00-guardrails.md), [02-change-safety.md](./agent-runtime/rules/02-change-safety.md) | Host permission deny edit 5 vùng DOAU protected + ask shell chạm các path này; ask `git add .`/`git add -A`/`git add *` và biến thể; agent read-only cho review/research/audit |
| 3. Thay đổi nhỏ, đảo ngược được | `02-change-safety.md`, plan/handoff rollback | Branch `feature/...`/`fix/...`, commit nhỏ, không blind staging; [push_to_github.ps1](./push_to_github.ps1) chặn push `main` mặc định, `-DryRun` không đổi index |
| 4. Verify bằng thực thi | [13-testing.md](./agent-runtime/rules/13-testing.md), [code-quality.md](./evals/checklists/code-quality.md) | Bắt buộc command + output + `file:line` cho test/lint/typecheck/build/app; `run-evals.ps1` chỉ là cổng tĩnh hub |
| 5. Audit lần 2 độc lập | [14-independent-audit.md](./agent-runtime/rules/14-independent-audit.md), [audit-report.md](./evals/templates/audit-report.md) | Fresh context, chỉ nhận diff/base/spec/acceptance/test results; high-risk cần human sign-off + model khác khi có |
| 6. Đo lường & học từ lỗi | [15-learning-metrics.md](./agent-runtime/rules/15-learning-metrics.md), [benchmark-log.md](./evals/benchmarks/benchmark-log.md) | Bug lọt ra -> regression test + 1 dòng rule/checklist; metrics escaped bugs/rework/audit misses; seeded-bug recall |
| 7. Checklist tổng | [agent-workflow.md](./evals/checklists/agent-workflow.md) | Chạy trước khi đánh dấu done; mỗi PASS cần evidence |

Host config (`~/.config/opencode/opencode.jsonc`, `agents/`, `commands/`, `AGENTS.md`) được backup trước khi sửa; `hub-doctor.ps1` kiểm tra permission + agent/command đã đồng bộ.

### 8.5. Push an toàn (`push_to_github.ps1`)

- Branch hiện tại: từ chối commit/push trên `main`/`master` nếu thiếu `-AllowMain` + xác nhận (`CONFIRM_MAIN_PUSH=yes` hoặc hỏi trực tiếp; `CONFIRM_MAIN_PUSH=no` hủy rõ ràng).
- `-DryRun`: liệt kê file thay đổi + quét nhạy cảm + **quét commits pending trong push range**; **không** stage/commit/push, không đổi index/working tree (`GIT_OPTIONAL_LOCKS=0`, test so hash `.git/index`). Exit code: `0` khi không có finding/blocker, `1` khi có finding hoặc blocker (main thiếu `-AllowMain`, tracked gitlink, pre-staged index) — tức một real run sẽ bị chặn.
- `-Paths <danh sách file>`: chỉ nhận **file lá đang tồn tại** trong repo; từ chối `.`, thư mục, glob `*`/`?`, pathspec magic, đường dẫn ngoài repo, symlink/junction/reparse point ở bất kỳ component nào trên đường dẫn. Không truyền `-Paths` thì lấy file thay đổi từ `git status -z` (kể cả rename) và vẫn phải xác nhận; staging dùng `--literal-pathspecs` nên tên file có `[`/`]` vẫn xử lý đúng.
- Từ chối nếu index đã có staged entry trước đó (tránh commit file staged lạ chưa quét). Sau khi stage, quét lại **toàn bộ staged blob thực tế trong index**; nếu có file nhạy cảm thì unstage lại.
- Quét secret trên mọi file: các biến thể tên file env (`.env`, `.env.*`, `*.env`, `*.env.*`, `.env-*`, `*.env-*`, `.envrc`, trừ `*.env.example`), khóa `.pem`/`.key`/`.p12`/`.pfx`/`.ppk`/`.jks`/`.keystore`, `DOAU_*`/spreadsheet (`.xlsx/.xls/.xlsm/.ods/.tsv`)/vùng dữ liệu tài chính, PII (email, điện thoại — không bắt nhầm `git@host:path`), private key/AWS/GitHub/Slack/API key, token dạng Bearer, credentials nhúng trong URL, và gán giá trị bí mật (kể cả key JSON/YAML có quote, tiền tố dạng DB_PASS, STRIPE_KEY, AWS_SECRET_ACCESS_KEY, passphrase có space/quote). Quét cả **commit message** của commit mới và commit pending. UTF-16/UTF-32 được decode; file binary/NUL hoặc >5 MB bị chặn để review **trước khi đọc toàn bộ vào bộ nhớ** (dùng kích thước blob/file trước).
- **Clean tree vẫn push được commit đã có:** trước khi push, script quét **toàn bộ blob và commit message trong push range** (`refs/remotes/origin/<branch>`, fallback `origin/main`/`origin/master`, nếu không có thì toàn bộ HEAD) — gồm lịch sử commit đã có, không chỉ working tree. Nếu commit pending chứa file nhạy cảm/binary/symlink/gitlink hoặc message nhạy cảm -> **chặn push**. Có `-NoPush` thì chỉ stage/commit/scan local rồi dừng.
- `-NoPush`: stage + commit local (nếu có file thay đổi) rồi dừng sau khi quét push range; `CONFIRM_STAGE=yes`, `COMMIT_MSG`, `CONFIRM_PUSH=yes|no`, `CONFIRM_MAIN_PUSH=yes|no`, `CONFIRM_REMOTE=yes`, `CONFIRM_SENSITIVE=yes|no` dùng cho automation có kiểm soát; không set thì script hỏi trực tiếp.
- Origin: kiểm tra **cả fetch URL và effective push URL** (`git remote get-url --push --all origin`, nên `remote.origin.pushurl`/`url.*.pushInsteadOf` cũng bị soi). **Mọi** khác biệt so với expected (HTTP(S), SSH, `git://`, local path, pushurl override) đều cần `CONFIRM_REMOTE=yes`; thiếu sẽ bị từ chối và không push. HTTP(S) fetch mismatch sau confirm sẽ reset fetch origin về expected; non-HTTP/SSH/local chỉ dùng khi đã confirm rõ ràng. Prompt push in `[PUSH-TARGET] branch=... origin=... push=...` và URL push thực tế.
- Tracked gitlink/nested repository entry **chặn** commit/push (không còn tự động flatten); phải flatten/remove thủ công trước. Script không tự rename branch sang `main`.
- Regression tests: `agent-runtime/tools/tests/push-to-github.tests.ps1` tạo repo tạm + local bare remote; test DryRun/index hash, phát hiện/chặn secret (gồm binary/NUL, UTF-16, `*.env.*`, DB_PASS, URI creds, Bearer, passphrase quote, file >5 MB), chặn path `.`/thư mục/glob, pre-staged index, explicit commit kể cả tên có `[ ]`, commit range chứa secret bị chặn, clean-branch push commit đã có, DryRun không đổi remote, `CONFIRM_PUSH=no`/`CONFIRM_MAIN_PUSH=no` abort, gitlink block; symlink test tự skip nếu OS không cho tạo symlink.

### 8.6. Audit tiết kiệm token (mặc định) & stop rule

- **Tier rủi ro:** T0 docs/trivial (không logic/config/permissions, ≤ ~20 dòng); T1 code thường (mặc định); T2 high-risk tự động khi chạm tiền/tài chính, migration DB, auth/permissions, prod/host config, dữ liệu nhạy cảm hoặc vùng DOAU protected.
- **Packet builder:** `python agent-runtime/tools/audit-packet.py build --repo <repo> --base <base> --head <head> --tier T0|T1|T2 --out <dir> --contract <contract.md ≤4KB> --verification <verification.txt>`; prompt files gồm `contract.md`, `reviewer-prompt.md`, `diff.patch` (+ `diff-appendix-*` đọc on-demand), `diff-index.md`, `verification.digest.md`, `evidence-index.md`, `manifest.json` (+ `previous-findings.md` cho R2). Token ước tính = `bytes/4`.
- **Ngân sách:** T0 ≤ 40KB (~10k tokens), T1 ≤ 100KB (~25k), T2 ≤ 160KB (~40k); builder tự loại evidence files (`reports/*handoff*`, `reports/*audit*`, `reports/*review*`, `evals/benchmarks/benchmark-log.md`, `agent-runtime/ledger/*`, `*_PLAN.md`, raw log dumps) khỏi diff và cắt raw log vào `evidence/` chỉ đọc khi cần. `manifest.budget_ok` phải true.
- **Vòng & dừng:** mặc định tối đa 2 vòng — R1 full compact → sửa Critical/High (và Medium blocking) một batch → R2 delta (`--base <r1_head> --head <new_head> --delta-from <r1_head> --state <r1>/audit-state.json`). R3 chỉ khi có Critical/High mới hoặc scope đổi >30%/surface T2 mới. Low không bao giờ block/không mở vòng mới; Medium chỉ block nếu ảnh hưởng acceptance/security/data integrity, còn lại residual + human sign-off.
- **Reviewer output:** ≤ ~1200 tokens schema (Verdict, findings ID/severity/blocking/file:line/issue/fix, evidence limits, same-model note); không lặp diff/raw log.
- **Commands:** `/hub-review <scope>` mặc định compact token-budgeted; `/hub-review-deep <scope>` cho audit sâu/incident/parallel-panel khi được yêu cầu rõ (không mặc định).
- **Unit tests:** `python evals/test_audit_packet.py` (loại evidence, budget, appendix split, digest, delta/state, tier budgets); nằm trong `evals/run-evals.ps1`.

---

## 9. Quy tắc làm việc của tác tử

1. Resolve root và manifest trước khi tải.
2. Check rào chắn trước mutation.
3. Resolve dự án trước khi dùng bộ nhớ dự án.
4. Định tuyến ý định trước khi tải kỹ năng chuyên môn.
5. Chỉ tải các file liên quan.
6. Apply Ponytail 5 bước trước quyết định code/package.
7. Inspect source, schema, caller, tests và artifact hiện tại.
8. Dùng phạm vi an toàn nhỏ nhất.
9. Bảo toàn dữ liệu.
10. Hỏi xác nhận cho hành động phá hủy hoặc không thể hoàn tác.
11. Xác thực behavior chính xác, không chỉ build/type-check.
12. Chạy cổng eval trước khi đánh dấu hoàn thành.
13. Report bằng chứng, command test và rủi ro còn tồn tại.
14. Viết contract (goal, acceptance criteria, file được/cấm sửa, lệnh được chạy, data classification) trước khi sửa; thiếu/mơ hồ thì hỏi lại, không đoán.
15. Làm trên branch riêng, commit nhỏ, không blind `git add .`/`git add -A`; không push thẳng `main` khi chưa duyệt.
16. Audit lần 2 ở context mới, chỉ nhận diff/base/spec/acceptance/kết quả test; high-risk (tiền, migration, auth) cần human sign-off + model khác khi có.
17. Bug lọt ra ngoài: thêm regression test + 1 dòng rule/checklist + ghi metrics.
18. Không dán dữ liệu tài chính thô/PII/secrets vào chat, memory, log hay commit; vùng DOAU protected chỉ ghi qua pipeline có gate.

---

## 10. Giới hạn hiện tại

- `awesome-design-skills` không khả dụng.
- `MCP/MCP` không khả dụng.
- Matching của router hiện tại dựa trên từ khóa; tác tử vẫn cần chính sách mơ hồ.
- Ánh xạ dự án chỉ có 2 ánh xạ dự án.
- Cổng eval hiện tại xác thực tồn tại graph/checklist + kiểm tra tĩnh guardrail, chưa thay thế trình chạy test của từng dự án.
- Host permission chỉ enforce được trong phạm vi OpenCode hỗ trợ pattern; rule always-on `02-change-safety.md` vẫn áp dụng cho mọi hành vi ghi DOAU.
- Chưa có model khác được cấu hình sẵn cho audit lần 2; high-risk vẫn bắt buộc human sign-off, model khác dùng khi host có.
- `mcp-registry/registry.json` là index nhanh, không phải catalog MCP đầy đủ.
- Tự động tải host không được assume; tác tử phải xác thực manifest.

---

## 11. Thêm tầng/tài nguyên mới

Trước khi thêm:

1. Xác định tầng/tài nguyên thuộc nhóm nào.
2. Thêm điểm vào thật.
3. Cập nhật `hub-manifest.json`.
4. Cập nhật `hub-router.json` nếu có route mới.
5. Cập nhật `skills-index-summary.json` nếu cần tra cứu nhanh.
6. Cập nhật `mcp-registry/registry.json` nếu có tích hợp tool.
7. Cập nhật README và checklist liên quan.
8. Chạy `verify-hub.ps1`.
9. Chạy `evals/run-evals.ps1`.

Không được:

- Thêm tầng vào README mà không cập nhật manifest.
- Đặt trạng thái đang hoạt động khi điểm vào không tồn tại.
- Tham chiếu thư mục không khả dụng như fallback.
- Hardcode đường dẫn theo máy.
- Tự động install package nếu chưa qua Ponytail + xác nhận.
