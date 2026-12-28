# Master Plan — Web đẹp (Node.js/TSX) + Backend Uvicorn (FastAPI) + Vận hành bằng PS1 Hub Tools

> **Date:** 2026-12-28
> **Status:** DRAFT — plan-only, chưa triển khai code (file docs-only, chưa commit)
> **Owner:** OpenCode (planner/orchestrator)
> **Risk tier:** Plan = T0 (docs-only). Implementation = T1; nâng T2 nếu thêm auth/payment/production config hoặc sửa host config (`~/.config/opencode/*`).
> **Purpose:** Trả lời rõ "code PS1 trong hub là gì / dùng để làm gì", liệt kê các skill + code Node.js/TSX làm web đẹp, và vạch master plan dựng web frontend (Next.js/TSX) + backend Python (FastAPI chạy bằng Uvicorn) dùng đúng bộ skill/tool của hub.
> **Inputs:** Khảo sát repo `skills-and-tool` ngày 2026-12-28: `README.md`, `hub-manifest.json`, `HUB_MASTER_GUIDE.md`, toàn bộ `*.ps1`, `web-design-hub/SKILL.md`, `installed-codex-skills/*`, `agent-skills/agent-skills/README.md`, `agent-memory/global/user-preferences.md`, `agent-runtime/rules/*`, `PLANNER_BRIDGE_MASTER_PLAN.md`.

---

## 0. TL;DR

- **PS1 (PowerShell script)** trong hub = bộ script vận hành Windows cho hub: kiểm tra toàn vẹn (`verify-hub.ps1`), đồng bộ repo con (`sync-hub.ps1`), kiểm tra cài tool (`install-essential-tools.ps1`), push GitHub an toàn (`push_to_github.ps1`), cổng eval (`evals/run-evals.ps1`), chẩn đoán sức khỏe (`hub-doctor.ps1`), định tuyến task (`router.ps1`), resolve bộ nhớ dự án (`resolve-project.ps1`), và cầu planner→executor cho Codex/Antigravity (`scripts/agent-bridge/*`).
- **Node.js / TSX** = phần làm web đẹp: Next.js App Router + React + TypeScript strict + Tailwind + shadcn/ui + animation, dùng bộ skill `web-design-hub/`, `design-system-codex`, `vercel-react-best-practices`, `agent-skills` (web-design-guidelines, composition-patterns, react-view-transitions...). Node.js là runtime/toolchain (dev server, build, lint, test), TSX là component React có kiểu.
- **Uvicorn** = ASGI server chạy backend Python FastAPI; dev `uvicorn app.main:app --reload --port 8000`, prod chạy nhiều worker phía sau reverse proxy.
- **Master plan** = 7 phase (P0 chốt phạm vi → P6 deploy/handoff), mỗi phase có gate, AC đo được, verification bằng lệnh thật + checklist hub. **Chưa được code cho tới khi chốt mục 10.**

---

## 1. Code PS1 trong hub là cái gì và dùng để làm gì

**PS1 = PowerShell script** (`.ps1`) — file lệnh tự động hoá trên Windows, chạy bằng `powershell.exe` (tương thích Windows PowerShell 5.1). Trong hub này PS1 **không phải** code web; nó là lớp **vận hành / kiểm soát / an toàn** cho hub và cho agent:

- Không chứa business logic của web.
- Thay thế các thao tác tay lặp lại: kiểm tra cấu trúc hub, đồng bộ repo, push an toàn, chạy eval gate, giao task cho Codex/Antigravity.
- Chuẩn chạy: `powershell -NoProfile -ExecutionPolicy Bypass -File <đường-dẫn-script> [params]`.

### 1.1 Bảng tổng hợp toàn bộ PS1 trong repo

| # | Script | Loại | Làm gì | Khi nào dùng | Chạy |
|---|---|---|---|---|---|
| 1 | `verify-hub.ps1` | Validator | Đọc `hub-manifest.json`, `mcp-registry/hub-router.json`, `skills-index-summary.json`, `mcp-registry/registry.json`; kiểm tra JSON hợp lệ, file bắt buộc tồn tại, reference nội bộ không gãy, path trong registry tồn tại | Trước/sau khi sửa file hub; được `run-evals.ps1` gọi đầu tiên | `.\verify-hub.ps1` |
| 2 | `sync-hub.ps1` | Đồng bộ | `git pull origin main` (fallback `master`) cho 3 repo lồng nhau: `agent-skills`, `awesome-agent-skills`, `ponytail`; in tổng kết OK/lỗi | Cập nhật repo con định kỳ | `.\sync-hub.ps1` |
| 3 | `install-essential-tools.ps1` | Kiểm tra/cài tool | Kiểm tra 10 CLI dev (`lazygit`, `jq`, `fzf`, `ripgrep`, `mitmproxy`, `act`, `tldr`, `hoppscotch-cli`, `commitizen`, `biome`); chỉ cài khi có `-InstallAll` (winget/npm). Mặc định chỉ in trạng thái + lệnh gợi ý | Setup máy dev mới | `.\install-essential-tools.ps1` (xem trước) / `-InstallAll` (cần user xác nhận) |
| 4 | `push_to_github.ps1` + `push_to_github.bat` | Push an toàn | Yêu cầu `-Paths` là danh sách file tồn tại tường minh (chặn thư mục, glob, `..`, symlink/reparse point); chặn push lên `main` trừ khi `-AllowMain`; chặn file nhạy cảm trừ khi `-AllowSensitive`; hỗ trợ `-DryRun`, `-NoPush`; kiểm tra remote khớp `github.com/nguyenquocminhtrading-design/<repo>.git` | Commit/push deliverable web an toàn (không dùng `git add .`) | `.\push_to_github.ps1 -Paths "file1","file2" -DryRun` rồi bỏ `-DryRun` |
| 5 | `evals/run-evals.ps1` | Cổng eval tĩnh | Gọi `verify-hub.ps1`; kiểm tra đủ checklist trong `evals/checklists/`, đủ rule/template/workflow bắt buộc, các static check chuỗi quan trọng, chạy `evals/validate_workflows.py` và test `audit-packet.py` | Trước khi bàn giao task có sửa hub | `powershell -NoProfile -ExecutionPolicy Bypass -File .\evals\run-evals.ps1` |
| 6 | `agent-runtime/tools/hub-doctor.ps1` | Chẩn đoán | Chạy `verify-hub.ps1`, kiểm tra file runtime bắt buộc, kiểm tra host config (`~/.config/opencode/opencode.jsonc`, `AGENTS.md` toàn cục, `~/.claude/skills`); tổng hợp PASS/WARN/FAIL | Đầu session hoặc khi hub có vấn đề | `powershell -NoProfile -ExecutionPolicy Bypass -File .\agent-runtime\tools\hub-doctor.ps1` |
| 7 | `agent-runtime/orchestrator/router.ps1` | Omni-router | Nhận `-InputText "<yêu cầu>"`, đọc `mcp-registry/hub-router.json`, chuẩn hoá tiếng Việt (bỏ dấu), match intent → Persona/Recipe/Protocol/Output template; resolve path tồn tại | Định tuyến task mơ hồ trước khi làm | `powershell -NoProfile -ExecutionPolicy Bypass -File .\agent-runtime\orchestrator\router.ps1 -InputText "làm web đẹp"` |
| 8 | `agent-memory/resolve-project.ps1` | Resolve bộ nhớ | Tìm project theo marker `.hub-project` (tối đa 5 cấp cha) hoặc match `workspace` trong `agent-memory/project-map.json`; trả về context/decisions/bugs | Đầu task thuộc project đã đăng ký trong `project-map.json` | `.\agent-memory\resolve-project.ps1 -WorkspacePath "<path>"` |
| 9 | `scripts/agent-bridge/dispatch.ps1` | Planner→Executor | Giao task non-interactive cho **Codex CLI** (`codex exec`) hoặc **Antigravity CLI** (`agy.exe`): `-Tool codex\|agy`, `-Mode plan\|apply`, `-WorkDir` (allowlist), `-Prompt`/`-PromptFile`, `-TimeoutSec`, `-Profile safe\|full-auto` (+`-AllowFullAuto`), `-DryRun`, `-LogDir`; ghi log stdout/stderr/result JSON; exit code 0/2/3/4/124; chặn DOAU protected dirs + file `.env*.pem/.key` | Giao subtask code/UI cho Codex/Antigravity sau khi user duyệt plan | Xem `scripts/agent-bridge/README.md` |
| 10 | `scripts/agent-bridge/bridge-lib.ps1` | Thư viện dùng chung | Helper quote args, chạy process + timeout (kill cây process), parse final message, parse quota/usage | Được `dispatch.ps1` / `smoke-test.ps1` dot-source; không gọi trực tiếp | — |
| 11 | `scripts/agent-bridge/smoke-test.ps1` | Test hồi quy | Test tự động cho bridge trong sandbox: guard allowlist/protected path, dry-run, parser quota, fake `agy.exe` cho nhánh quota/permission, live Codex tùy chọn | Sau khi sửa bridge hoặc kiểm tra môi trường executor | `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\agent-bridge\smoke-test.ps1` |
| 12 | `agent-runtime/tools/tests/push-to-github.tests.ps1` | Test hồi quy | Test cho `push_to_github.ps1` (chặn main, path nguy hiểm, file nhạy cảm, dry-run...) | Khi sửa tooling push | `powershell -NoProfile -ExecutionPolicy Bypass -File .\agent-runtime\tools\tests\push-to-github.tests.ps1` |
| 13 | `ponytail/ponytail/hooks/ponytail-statusline.ps1` | Hook (repo con) | Hook statusline của repo `ponytail` (bên thứ ba) | Chỉ tham khảo, thuộc repo con | Không sửa |
| 14 | `hex/scripts/setup-windows.ps1`, `build-windows-installer.ps1`, `test-windows-installer.ps1` | Script repo con (Hex) | Setup/đóng gói/test installer Windows của repo `hex` (bên thứ ba) | Không thuộc tooling của hub | Không sửa |

**Ghi chú an toàn:** các script trên không thay thế `git`/`npm`/`python`; chúng chỉ là lớp gọi/kiểm tra. Script `install-essential-tools.ps1` có `Invoke-Expression` trên lệnh cài cố định — không sửa để nhận input người dùng. `push_to_github.ps1` / `dispatch.ps1` là fail-closed (từ chối khi nghi ngờ).

---

## 2. Các skill + code Node.js/TSX làm web đẹp (có trong hub)

### 2.1 Node.js và TSX là gì trong bức tranh này

| Thành phần | Vai trò | Cụ thể |
|---|---|---|
| **Node.js** | Runtime + toolchain chạy mọi thứ phía frontend | `next dev`/`next build`/`next start`, SWC/PostCSS/Tailwind build, ESLint, `tsc --noEmit`, Vitest, Playwright, `npm install` |
| **TSX** | File TypeScript + JSX (`Component.tsx`) — nơi viết giao diện có kiểu | Component React, page/layout App Router (`app/page.tsx`, `app/layout.tsx`), hooks, component animation |
| **npm** | Quản lý package frontend | Lockfile `package-lock.json`; **mọi package mới phải qua Ponytail 5 bước + user xác nhận** |

> Stack người dùng đã chốt (`agent-memory/global/user-preferences.md` + rule `20-stack-nextjs.md`): **React + Next.js App Router · Tailwind CSS v3 + shadcn/ui · TypeScript strict (no `any`) · Zustand · TanStack Query · npm · Vitest + Playwright · Vercel**.

### 2.2 Skill/tài liệu trong hub cần load cho web đẹp

| Ưu tiên | Skill / Đường dẫn | Cho cái gì | Load khi nào |
|---|---|---|---|
| 1 | `web-design-hub/SKILL.md` | Entry point UI — quy tắc Ponytail UI: dùng shadcn/ui trước, Tailwind utility, animate.css → anime.js → Framer Motion, màu chuẩn WCAG AA | **Bắt buộc trước mọi task UI/CSS/component** |
| 2 | `web-design-hub/shadcn-reference/components.md` | Recipe component hero, CTA, pricing, FAQ, testimonial, table, form, card, dialog, sidebar + lệnh `npx shadcn@latest add <component>` | Dựng component |
| 3 | `web-design-hub/design-system-guide/storybook-guide.md` + `visual-regression.md` | Quy trình design system + visual regression bằng Playwright | Dựng & khoá giao diện |
| 4 | `installed-codex-skills/design-system-codex/SKILL.md` | Bộ luật design system: token, typography scale 12/14/16/20/24/32, spacing 4/8/12/16/24/32, WCAG 2.2 AA, QA checklist | Chốt style/token trước khi code |
| 5 | `web-design-hub/color-tools/palette-guide.md` + `font-guide/SKILL.md` | Palette (chroma.js/Tailwind scale, contrast WCAG AA) + typography/font pairing | Chọn màu, font |
| 6 | `web-design-hub/animation-cheatsheet/README.md` | Chọn animation theo độ phức tạp tăng dần: Tailwind → animate.css → anime.js → Framer Motion → GSAP | Mọi animation/micro-interaction |
| 7 | `web-design-hub/modern-recipes/bento-grid.md` + `saas-interactive-components.md` | Layout Bento grid, pricing switcher, logo marquee kiểu SaaS hiện đại | Landing/SaaS |
| 8 | `web-design-hub/figma-to-code/token-guide.md`, `mitosis-guide.md`, `sd-transforms-ref.md` | Design token → CSS variables; compile 1 source đa framework | Có Figma/tokens |
| 9 | `web-design-hub/vision-to-code/workflow.md` | Bóc mockup/ảnh → code | Có screenshot/ảnh thiết kế |
| 10 | `web-design-hub/chart-design-standard/SKILL.md` (+ template Plotly/Matplotlib) | Chuẩn biểu đồ | Có chart/dashboard |
| 11 | `web-design-hub/canvas-3d-scrub/SKILL.md` + `video-scrub-viewer.tsx` | Ví dụ TSX 3D/video scrub theo scroll | Landing nâng cao (tùy chọn) |
| 12 | `installed-codex-skills/vercel-react-best-practices/SKILL.md` | 70 luật tối ưu React/Next.js (8 nhóm: waterfalls, bundle, server, client, re-render, rendering, JS, advanced) | Khi viết/review code React/Next.js |
| 13 | `agent-skills/agent-skills/skills/web-design-guidelines` | Audit 100+ luật a11y/UX/perf/forms/animation/typography | Gate trước khi done |
| 14 | `agent-skills/agent-skills/skills/react-best-practices`, `composition-patterns`, `react-view-transitions`, `deploy-to-vercel`, `vercel-optimize`, `writing-guidelines` | Pattern React/Next, view transition, deploy Vercel, tối ưu chi phí, writing | Theo nhu cầu |
| 15 | `agent-personas/frontend-specialist.md` | Persona frontend | Vai trò |
| 16 | `evals/checklists/ui-design.md`, `code-quality.md`, `api-design.md`, `performance.md`, `file-hygiene.md`, `agent-workflow.md` | Checklist nghiệm thu | Trước khi báo done |

### 2.3 Code TSX/Node mẫu có sẵn trong hub để tham khảo

| Đường dẫn | Stack | Tham khảo được gì |
|---|---|---|
| `awesome-agent-skills/awesome-agent-skills/website/` | Next.js 16.2.2, React 19, Tailwind 4, framer-motion, three/@react-three, lucide-react, next-themes, d3; scripts `build-skills.mjs` | Bố cục web landing hoàn chỉnh: `src/app/layout.tsx`, `src/app/page.tsx`, `src/components/Navbar.tsx`, `Footer.tsx`, `LayoutShell.tsx`, `sections/Hero.tsx`, `SkillDirectory.tsx`, `FAQ.tsx`, `animations/SnakeGame.tsx`, `i18n.tsx` |
| `hex/site/` | Vite + React 19 TSX (repo con bên thứ ba) | Tham khảo component TSX + build Vite; **không sửa** |
| `web-design-hub/canvas-3d-scrub/video-scrub-viewer.tsx` | TSX | Mẫu hiệu ứng scroll-scrub |

> Lưu ý: `awesome-agent-skills/website` dùng Tailwind 4; stack chuẩn của bạn là **Tailwind v3 + shadcn/ui** — lấy ý tưởng bố cục/component, không copy nguyên config.

### 2.4 Quy trình "làm web đẹp" chuẩn (theo hub)

1. Ponytail UI check: shadcn/ui có sẵn chưa? Tailwind utility đủ chưa? animation có trong animate.css/Tailwind chưa?
2. Chốt token (màu, font, spacing, radius) theo `design-system-codex` + `palette-guide` + `font-guide` → khai báo CSS variables/Tailwind theme.
3. Dựng component từ shadcn/ui + recipe (`shadcn-reference`, `modern-recipes`), responsive mobile-first `base → sm → md → lg → xl → 2xl`.
4. Animation theo thứ tự rẻ → đắt; tôn trọng `prefers-reduced-motion`.
5. Tối ưu theo `vercel-react-best-practices` (không waterfall, dynamic import component nặng, tránh `any`, TanStack Query cho server state).
6. Verify: `npx tsc --noEmit` + `npm run lint` + `npm run build` + Playwright screenshot/visual regression + checklist `ui-design.md` + `web-design-guidelines` audit.

---

## 3. Kiến trúc mục tiêu — Frontend Node.js/TSX + Backend Uvicorn

### 3.1 Sơ đồ

```text
┌─────────────────────────────┐        HTTPS/JSON (REST /api/v1)       ┌──────────────────────────────┐
│  Frontend (Node.js toolchain) │ ────────────────────────────────────▶ │  Backend (Python)            │
│  Next.js App Router + TSX      │ ◀──────────────────────────────────── │  FastAPI app                 │
│  React 19 · Tailwind v3        │        CORS (FRONTEND_ORIGIN)         │  Uvicorn (ASGI server)       │
│  shadcn/ui · Zustand           │                                       │  Pydantic v2 validation      │
│  TanStack Query                │                                       │  Routers / Services / Repos  │
│  npm · Vitest · Playwright     │                                       │  pytest + httpx              │
└──────────────┬──────────────┘                                       └──────────────┬───────────────┘
               │ Vercel deploy                                                         │ Uvicorn/Gunicorn/container
               ▼                                                                       ▼
        CDN / Edge (Vercel)                                                  Host API (port 8000 nội bộ)
```

### 3.2 Cấu trúc thư mục đề xuất (chưa tạo — chờ chốt mục 10)

```text
<web-root>/                         # vị trí chưa chốt — xem câu hỏi Q1 mục 10
├── frontend/                       # Next.js App Router
│   ├── package.json                # npm scripts: dev, build, lint, typecheck, test:e2e
│   ├── app/
│   │   ├── layout.tsx              # root layout, font, metadata
│   │   ├── page.tsx                # landing / dashboard
│   │   └── globals.css             # Tailwind v3 + CSS variables (design tokens)
│   ├── components/
│   │   ├── ui/                     # shadcn/ui components
│   │   └── sections/               # Hero, Features, Pricing, FAQ...
│   ├── lib/
│   │   ├── api.ts                  # fetch wrapper gọi backend (base URL từ env)
│   │   └── query-client.ts         # TanStack Query client
│   ├── hooks/                      # use-*.ts (query hooks)
│   ├── stores/                     # Zustand stores
│   └── tests/                      # Vitest unit + Playwright e2e/screenshot
├── backend/
│   ├── requirements.txt            # pin version: fastapi, uvicorn[standard], pydantic, pytest, httpx
│   ├── .env.example                # biến mẫu, KHÔNG chứa secret thật
│   ├── app/
│   │   ├── main.py                 # FastAPI app factory, CORS, include routers, /healthz
│   │   ├── core/config.py          # pydantic-settings đọc env
│   │   ├── api/
│   │   │   └── v1/
│   │   │       ├── router.py
│   │   │       └── routes/         # health.py, items.py...
│   │   ├── schemas/                # Pydantic request/response models
│   │   ├── services/               # business logic
│   │   └── repositories/           # data access (DB/file/API ngoài)
│   └── tests/                      # pytest + httpx AsyncClient
└── README.md                       # cách chạy local + env + commands
```

### 3.3 Backend — FastAPI + Uvicorn

| Hạng mục | Quyết định mặc định | Ghi chú |
|---|---|---|
| Framework | **FastAPI** + Pydantic v2 | OpenAPI tự sinh tại `/docs`, `/openapi.json` |
| ASGI server | **Uvicorn** (`uvicorn[standard]`) | Dev: `python -m uvicorn app.main:app --reload --port 8000`; Prod: `--host 0.0.0.0 --port 8000 --workers N` sau reverse proxy (hoặc `gunicorn -k uvicorn.workers.UvicornWorker`) |
| Prefix API | `/api/v1/...` + `/healthz` | `GET /healthz` trả `{"status":"ok"}` để smoke test |
| CORS | `allow_origins` chỉ từ env `FRONTEND_ORIGIN` (vd `http://localhost:3000`) | Không `*` ở môi trường thật |
| Config/secret | Env vars / `.env` (gitignored); `.env.example` chỉ tên biến | Không hardcode, không log secret/PII |
| Validation | Pydantic ở boundary; lỗi trả `422` rõ ràng; không silent fallback | Tiền dùng `Decimal`/đơn vị nhỏ, không float nhị phân |
| Test | `pytest` + `httpx.ASGITransport` (không cần server thật) | Test happy path + 422 + 404 + CORS |
| Python env | Cài vào Python hệ thống: `python -m pip install -r requirements.txt` | Theo `agent-runtime/rules/21-data-python.md`; pin version trong `requirements.txt` |

### 3.4 Frontend — Next.js + TSX

| Hạng mục | Quyết định mặc định | Ghi chú |
|---|---|---|
| Framework | Next.js App Router + React + TypeScript strict | Không `any` |
| Styling | Tailwind CSS v3 + shadcn/ui + `cn()` | Base từ shadcn/ui, extend bằng className |
| State | Zustand (UI) + TanStack Query (server state) | Không `fetch` trực tiếp trong component |
| API base URL | `NEXT_PUBLIC_API_URL` (vd `http://localhost:8000`) | Cấu hình ở `frontend/lib/api.ts` |
| Test | Vitest (unit) + Playwright (e2e + screenshot visual regression) | `npx playwright test` |
| Lint/typecheck/build | `npm run lint`, `npx tsc --noEmit`, `npm run build` | Bắt buộc pass trước khi done |
| Deploy | Vercel (frontend) | Backend host riêng / container |

### 3.5 Chuỗi lệnh dev local (dự kiến)

```powershell
# Backend
cd backend
python -m pip install -r requirements.txt
python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000

# Frontend (cửa sổ khác)
cd frontend
npm install
npm run dev          # http://localhost:3000
npm run lint; npx tsc --noEmit; npm run build; npx vitest run; npx playwright test
```

---

## 4. Vai trò của PS1 trong vòng đời web này

| Bước | PS1 / tool | Dùng thế nào |
|---|---|---|
| Đầu session | `hub-doctor.ps1`, `router.ps1` | Kiểm tra hub khỏe; định tuyến task web (`web-design-hub` / frontend / backend) |
| Trước khi code | `resolve-project.ps1` | Nếu web được đăng ký trong `project-map.json` → load context/decisions/bugs |
| Khi sửa hub/skill | `verify-hub.ps1`, `evals/run-evals.ps1` | Static gate bắt buộc PASS |
| Khi cần giao task lớn cho executor | `scripts/agent-bridge/dispatch.ps1` (+ `smoke-test.ps1`) | Chỉ sau khi user duyệt plan; workdir allowlist; profile safe; log trong `tmp/agent-bridge-logs/` |
| Cập nhật repo con | `sync-hub.ps1` | Đồng bộ `ponytail`, `agent-skills`, `awesome-agent-skills` |
| Setup máy dev | `install-essential-tools.ps1` | Kiểm tra trước, chỉ `-InstallAll` khi user đồng ý |
| Commit/push deliverable web | `push_to_github.ps1` | Liệt kê `-Paths` tường minh, `-DryRun` trước, không đẩy `main` khi chưa được phép |

---

## 5. Lộ trình triển khai (phases + gate)

| Phase | Nội dung | Deliverable | Gate / AC |
|---|---|---|---|
| **P0** | Chốt câu hỏi mục 10 + contract | Câu trả lời Q1–Q8 + contract chốt | User xác nhận; nếu chưa rõ → dừng |
| **P1** | Khung 2 app chạy local | `frontend/` Next.js trắng + `backend/` FastAPI `/healthz`; env mẫu; README | `npm run dev` lên 3000; `uvicorn` lên 8000; `GET /healthz` 200; `npm run build` PASS |
| **P2** | Design foundation + "wow" pass | Tokens (màu/font/spacing/radius) ở `globals.css`; layout shell, Navbar/Footer; shadcn ui base; hero + 2–3 section chính; micro-interaction (ưu tiên Tailwind/animate.css) | Checklist `ui-design.md` PASS; contrast WCAG AA ≥ 4.5:1; responsive 375/768/1280/1536 không vỡ; `prefers-reduced-motion` tôn trọng |
| **P3** | Backend API thật | Router/schema/service/repo cho resource chính; Pydantic validation; lỗi chuẩn; CORS từ env | `pytest` PASS (happy/422/404); `/docs` mở được; `curl /healthz` 200 |
| **P4** | Tích hợp FE ↔ BE | `lib/api.ts` + TanStack Query hooks; loading/empty/error state; typed response; env `NEXT_PUBLIC_API_URL` | E2E happy path PASS; không `fetch` trực tiếp trong component; CORS preflight OK |
| **P5** | Chất lượng & visual gate | Vitest unit, Playwright e2e + screenshot baseline, `tsc --noEmit`, lint, build; audit `web-design-guidelines`; perf theo `vercel-react-best-practices` | Tất cả lệnh verify PASS + checklist `code-quality.md`, `api-design.md`, `performance.md`, `agent-workflow.md`; independent audit APPROVED |
| **P6** | Deploy & handoff | Hướng dẫn deploy Vercel (FE) + host backend (Uvicorn workers sau proxy/container); README vận hành; handoff theo template | Smoke test môi trường deploy; handoff có evidence; `push_to_github.ps1 -DryRun` rồi push theo duyệt |

### Chia task nhỏ (để có thể giao Codex/Antigravity qua `dispatch.ps1`)

| Task | Nội dung | Phụ thuộc | Verify |
|---|---|---|---|
| T1 | Scaffold `frontend` (Next.js + TS strict + Tailwind v3 + shadcn init) | P0, P1 | `npm run build`, `npx tsc --noEmit` |
| T2 | Scaffold `backend` (FastAPI + Uvicorn + `/healthz` + CORS env + tests) | P0, P1 | `pytest -q`, `uvicorn` + curl 200 |
| T3 | Design tokens + layout shell (Navbar/Footer/font/theme) | T1 | Checklist `ui-design.md`, screenshot 375/1280 |
| T4 | Landing sections (Hero + Features/Bento + CTA/FAQ) | T3 | Playwright screenshot, responsive check |
| T5 | Backend resource API (schemas/routes/services/tests) | T2 | `pytest -q` ≥ happy+422+404 |
| T6 | Frontend data layer (TanStack Query + `lib/api.ts`) + UI states | T4, T5 | Vitest unit + Playwright e2e happy path |
| T7 | QA pass (a11y, perf, visual regression, lint/typecheck/build) | T6 | Tất cả lệnh verify PASS + audit APPROVED |
| T8 | Deploy config + README + handoff | T7 | Smoke deploy + handoff evidence |

---

## 6. Acceptance criteria (toàn plan)

- **AC-1:** Master plan được user duyệt và các câu hỏi mục 10 được trả lời (hoặc chốt "dùng mặc định").
- **AC-2:** Frontend chạy local tại `:3000`, **không** có `any` trong code TS/TSX (`rg "\bany\b"` trong `frontend/` không đếm được ngoài comment/thư viện), `npx tsc --noEmit` + `npm run lint` + `npm run build` PASS.
- **AC-3:** Backend chạy bằng Uvicorn tại `:8000`; `GET /healthz` → 200 `{"status":"ok"}`; `pytest` PASS; OpenAPI `/docs` truy cập được.
- **AC-4:** Giao diện đạt checklist `evals/checklists/ui-design.md` và contrast WCAG AA; responsive ở 375/768/1280/1536px; animation dùng đúng thứ tự ưu tiên của `web-design-hub`; có `prefers-reduced-motion`.
- **AC-5:** Tích hợp gọi API qua TanStack Query (không fetch trực tiếp trong component); có trạng thái loading/empty/error; CORS chỉ cho origin từ env.
- **AC-6:** Không có secret/PII trong repo, log, prompt, commit; `.env` gitignored; `.env.example` chỉ có tên biến.
- **AC-7:** Mọi package mới có Ponytail 5-step + user xác nhận trước khi cài.
- **AC-8:** Independent audit fresh context APPROVED (T1); nếu chạm auth/payment/prod config (T2) có human sign-off.
- **AC-9:** Không sửa file ngoài scope; work branch riêng; rollback rõ; không push `main` khi chưa được phép.
- **AC-10:** Handoff theo template `evals/templates/handoff.md` kèm command + output + `file:line` cho từng PASS.

---

## 7. Verification plan

| Check | Command | Kỳ vọng | Bằng chứng |
|---|---|---|---|
| Hub integrity (khi sửa hub) | `powershell -NoProfile -ExecutionPolicy Bypass -File .\verify-hub.ps1` | exit 0 | output + timestamp |
| Hub eval gate | `powershell -NoProfile -ExecutionPolicy Bypass -File .\evals\run-evals.ps1` | exit 0 | output |
| Typecheck FE | `cd frontend; npx tsc --noEmit` | exit 0, 0 error | output |
| Lint FE | `cd frontend; npm run lint` | exit 0 | output |
| Build FE | `cd frontend; npm run build` | exit 0 | output |
| Unit FE | `cd frontend; npx vitest run` | all PASS | output |
| E2E/visual FE | `cd frontend; npx playwright test` | all PASS | output + screenshot diff |
| Backend unit/API | `cd backend; python -m pytest -q` | all PASS | output |
| Backend run | `python -m uvicorn app.main:app --host 127.0.0.1 --port 8000` + `curl http://127.0.0.1:8000/healthz` | HTTP 200 `{"status":"ok"}` | output |
| CORS | curl preflight `OPTIONS` với `Origin: http://localhost:3000` | header `access-control-allow-origin` đúng | output |
| Responsive/UI | Playwright viewport 375/768/1280/1536 | không overflow, ảnh chụp pass | ảnh + review |
| Push an toàn | `.\push_to_github.ps1 -Paths "<file>" -DryRun` | in kế hoạch, không đẩy | output |

---

## 8. Rủi ro & giảm thiểu

| Rủi ro | Mức | Giảm thiểu |
|---|---|---|
| Làm đẹp kiểu "over-engineer" (nhiều animation/thư viện) | Trung bình | Ponytail UI check trong `web-design-hub/SKILL.md`; ưu tiên Tailwind/shadcn; package mới cần user duyệt |
| Tạo web sai thư mục/ngoài workspace | Trung bình | Chỉ tạo sau khi chốt Q1 (vị trí web); không ghi ra ngoài workspace khi chưa được phép |
| FE/BE lệch contract | Trung bình | Pydantic schema + response typed; test contract; OpenAPI là source-of-truth |
| CORS/secret cấu hình sai | Cao | Env-based; `.env` gitignored; không `*`; review trước deploy |
| `npm install` tự ý thêm package | Trung bình | Ponytail 5-step + confirm user (rule 20) |
| Uvicorn dev `--reload` dùng nhầm production | Trung bình | README tách rõ dev vs prod (`--workers`, sau proxy) |
| Agent executor sửa ngoài scope | Cao | `dispatch.ps1` allowlist + safe profile + worktree/branch + git diff verify |
| Push nhầm file nhạy cảm/lên main | Cao | `push_to_github.ps1` explicit `-Paths`, `-DryRun`, không `-AllowMain` mặc định |
| PS1 không chạy do ExecutionPolicy/encoding | Thấp | Dùng `powershell -NoProfile -ExecutionPolicy Bypass -File`; file UTF-8 |

---

## 9. Rollback

- Plan/docs-only (file này): xóa file hoặc `git checkout -- WEB_APP_MASTER_PLAN.md` nếu đã track.
- P1–P6: làm trên branch riêng (`feature/web-app-foundation`); rollback bằng `git revert <sha>` hoặc xóa branch; không push `main`.
- Không có thay đổi dữ liệu thật/DOAU ở bất kỳ phase nào.
- Nếu phải sửa host config (không khuyến khích): backup `opencode.jsonc.bak-<timestamp>` trước, khôi phục bằng copy lại.

---

## 10. Câu hỏi cần chốt trước khi code (P0)

| # | Câu hỏi | Mặc định đề xuất |
|---|---|---|
| Q1 | "Web mình" là web nào và nằm ở thư mục nào? (web mới hoàn toàn hay nâng cấp web có sẵn; có phải `AI CV generator` hay một project khác?) | Tạo mới tại `<workspace>/web-app/` (hoặc bạn chỉ định path) |
| Q2 | Mục đích web: landing page, SaaS dashboard, portfolio, tool nội bộ? Cần bao nhiêu trang/section ở P2? | Landing + 1 dashboard đơn giản |
| Q3 | Backend có cần database/auth/payment không, hay chỉ REST API tĩnh/đọc file? Nếu cần DB, loại nào? | Chưa DB ở P1; thiết kế repo pattern để thêm sau |
| Q4 | Style hình ảnh mong muốn (minimal như `design-system-codex`, bento SaaS, hay theo ảnh/Figma có sẵn)? | Minimal hiện đại + accent màu theo palette-guide |
| Q5 | Backend deploy ở đâu (VPS/Docker/Railway/Fly...) và frontend chỉ Vercel đúng không? | FE Vercel, BE container + Uvicorn sau proxy |
| Q6 | Có dùng `dispatch.ps1` giao task cho Codex/Antigravity không, hay OpenCode tự làm (chế độ B)? | OpenCode tự làm; chỉ dispatch khi bạn yêu cầu |
| Q7 | Dữ liệu xử lý là gì (public/internal/confidential/PII/financial)? Có cần tuân thủ `financial-audit` không? | Public/internal; không PII/financial |
| Q8 | Có duyệt dùng các package ngoài stack chuẩn (vd framer-motion, d3, three) không, hay giữ tối thiểu? | Tối thiểu trước (Tailwind + shadcn); thêm sau khi qua Ponytail + bạn duyệt |

> Plan **chưa được phép triển khai** cho tới khi các câu hỏi trên được trả lời (hoặc bạn xác nhận "dùng mặc định").

---

## 11. Out of scope

- Sửa guardrails/rules/skill hiện có của hub khi chưa được duyệt.
- Sửa repo con bên thứ ba (`hex/`, `ponytail/`, `awesome-agent-skills/`, `agent-skills/`).
- Chạm DOAU protected dirs (`01_raw_drop`, `02_inputs`, `03_audit_check`, `04_reports`, `99_archive`) hoặc dữ liệu tài chính/PII/secrets.
- Đọc/ghi credential, API key, token.
- Auto-push/auto-merge lên `main`; cài package mới khi chưa qua Ponytail + user xác nhận.
- Sửa host config ngoài workspace khi chưa có phép + backup.

---

## 12. Definition of Done (của chương trình)

- [ ] User chốt mục 10 (hoặc xác nhận "dùng mặc định").
- [ ] Plan + contract được duyệt; branch task được tạo trước khi code.
- [ ] P1–P6 PASS với evidence (command + output + file:line / screenshot).
- [ ] Checklist hub vượt qua toàn bộ: `ui-design.md`, `code-quality.md`, `api-design.md`, `performance.md`, `file-hygiene.md`, `agent-workflow.md`.
- [ ] Independent audit fresh context APPROVED; high-risk (nếu có) có human sign-off.
- [ ] Handoff theo `evals/templates/handoff.md`: thay đổi, cách chạy, env, rollback, open issues.
- [ ] Không secret/PII trong repo/log/commit; `git status` chỉ chứa file thuộc task.

---

## 13. Bước kế tiếp

1. Bạn đọc mục 1 (PS1 là gì) + mục 2 (skill/TSX làm web đẹp) + mục 3 (kiến trúc) — nếu đúng ý, trả lời Q1–Q8 ở mục 10 (hoặc nói "dùng mặc định").
2. Mình chốt contract P0 → tạo branch task → bắt đầu P1 (scaffold 2 app chạy local).
3. Sau mỗi phase: chạy verification plan mục 7 + cập nhật file plan này (append lịch sử, không xóa bản cũ).
