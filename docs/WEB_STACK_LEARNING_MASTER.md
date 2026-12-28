# Master Learning Mindmap — Hiểu cách vận hành: PS1 Hub Tools → Node.js/TSX Frontend → FastAPI + Uvicorn Backend

> **Date:** 2026-12-28
> **Status:** DRAFT — tài liệu học (docs-only, chưa commit)
> **Owner:** OpenCode (planner/orchestrator)
> **Risk tier:** T0 (docs-only)
> **Purpose:** Một mindmap lớn + lộ trình chia thành **12 tập** để học và hiểu: code chạy như thế nào, các lớp khác nhau ra sao, vì sao backend FastAPI/Uvicorn lúc nào cũng "bắt đầu" theo một khuôn mẫu, và cách đi từ tính năng cơ bản → nâng cao trên **cùng một case study duy nhất**.
> **Inputs:** `WEB_APP_MASTER_PLAN.md` (kế hoạch xây web), `README.md`, `HUB_MASTER_GUIDE.md`, `hub-manifest.json`, `web-design-hub/SKILL.md`, `scripts/agent-bridge/README.md`, `agent-runtime/rules/20-stack-nextjs.md`, `agent-memory/global/user-preferences.md`.

---

## 0. Cách học tài liệu này

- Mỗi **Tập** = 1 buổi 45–90 phút: đọc *Mục tiêu* → nhìn *Vòng đời code* → gõ *Code basic* → nâng lên *Code nâng cao* → trả lời *Câu hỏi kiểm tra* → chạy *Checkpoint*.
- **Một case study duy nhất xuyên suốt**: **TaskFlow** — web quản lý task mini (tạo / xem / đánh dấu xong / xóa task). Mọi tập đều thêm dần tính năng lên TaskFlow, không đổi project giữa chừng.
- Quy ước: giải thích tiếng Việt, tên file/biến/comment tiếng Anh; code chỉ ở mức **minimal** để thấy bản chất, không phải code production hoàn chỉnh.
- Đánh dấu tiến độ: `[ ]` chưa học · `[~]` đang học · `[x]` xong checkpoint.
- Tham chiếu chi tiết khi cần: `web-design-hub/`, `installed-codex-skills/`, `evals/checklists/`, `WEB_APP_MASTER_PLAN.md`.

---

## 1. MINDMAP LỚN — Toàn cảnh hệ thống

```mermaid
mindmap
  root((Web Stack TaskFlow))
    Tang 0 - Van hanh PS1
      verify-hub.ps1
      evals/run-evals.ps1
      hub-doctor.ps1
      router.ps1
      resolve-project.ps1
      agent-bridge dispatch
      push_to_github.ps1
      sync-hub.ps1
    Tang 1 - Frontend Node.js + TSX
      Node.js toolchain
        npm
        next dev/build
        tsc eslint vitest playwright
      React + TSX
        Component
        Props
        State hooks
        Server Component
        Client Component
      Next.js App Router
        app/layout.tsx
        app/page.tsx
        route folders
        dynamic [id]
      Styling dep
        Tailwind CSS v3
        shadcn/ui
        Design tokens
        Animation
      State
        Zustand UI state
        TanStack Query server state
    Tang 2 - Backend Python
      Uvicorn ASGI server
        --reload dev
        --workers prod
        host port
      FastAPI app object
        APIRouter
        Pydantic schemas
        Depends
        CORSMiddleware
        exception handlers
      Cau truc
        main.py
        core/config.py
        api/v1/routes
        services
        repositories
      Tests
        pytest
        TestClient httpx
    Tang 3 - Ket noi va Chat luong
      HTTP REST /api/v1
      JSON contract
      CORS env FRONTEND_ORIGIN
      env NEXT_PUBLIC_API_URL
      Verify gates
        tsc lint build
        vitest playwright
        pytest
        hub checklists
      Deploy
        Vercel FE
        Container BE
```

### 1.1 Cây bản đồ dạng text (nếu không xem được Mermaid)

```text
WEB STACK
├── TẦNG 0 — VẬN HÀNH (PS1, chạy trên Windows, KHÔNG nằm trong request web)
│   ├── Kiểm soát hub: verify-hub.ps1, evals/run-evals.ps1, hub-doctor.ps1
│   ├── Điều phối agent: router.ps1, resolve-project.ps1, scripts/agent-bridge/dispatch.ps1
│   └── An toàn repo: push_to_github.ps1, sync-hub.ps1, install-essential-tools.ps1
│
├── TẦNG 1 — FRONTEND (Node.js runtime + TSX)
│   ├── Toolchain: npm, Next.js (dev/build/start), SWC, Tailwind/PostCSS, ESLint, tsc, Vitest, Playwright
│   ├── Ngôn ngữ: TypeScript strict + TSX (TypeScript + JSX)
│   ├── UI: React components, App Router (layout/page), Server Components (mặc định) + Client Components ("use client")
│   ├── Đẹp: Tailwind v3 + shadcn/ui + design tokens + animation (web-design-hub)
│   └── State: Zustand (UI) + TanStack Query (dữ liệu từ backend)
│
├── TẦNG 2 — BACKEND (Python)
│   ├── Server: Uvicorn (ASGI) — nhận HTTP, gọi app, trả response
│   ├── Framework: FastAPI app = FastAPI() — routing, validation, docs
│   ├── Hợp đồng dữ liệu: Pydantic models (request/response)
│   └── Cấu trúc: routes → services → repositories; config từ env; pytest + TestClient
│
└── TẦNG 3 — KẾT NỐI & CHẤT LƯỢNG
    ├── HTTP JSON: browser → Next.js (:3000) → fetch → Uvicorn/FastAPI (:8000)
    ├── CORS: backend chỉ cho origin trong env FRONTEND_ORIGIN
    ├── Gate: tsc --noEmit, lint, build, vitest, playwright, pytest, checklist hub
    └── Deploy: Vercel (FE) + container/UVicorn workers sau proxy (BE)
```

---

## 2. SỰ KHÁC BIỆT CỐT LÕI — Vì sao có từng lớp?

### 2.1 Bảng phân biệt 4 thứ dễ nhầm

| Tiêu chí | **PS1 (PowerShell)** | **Node.js** | **TSX (React)** | **Python: Uvicorn + FastAPI** |
|---|---|---|---|---|
| Bản chất | Ngôn ngữ script của Windows | Runtime JS (engine V8) | Cú pháp TypeScript + JSX (component) | Uvicorn = ASGI server; FastAPI = web framework |
| Chạy ở đâu | Shell Windows (máy dev/agent) | Máy dev / server render Next.js / CI | Được compile thành JS, chạy trong browser **hoặc** server React | Server backend |
| Có nằm trong request web? | **Không** — chỉ vận hành bên ngoài | Có (Next.js server render/build) | Có (UI hiển thị) | Có (xử lý API) |
| Làm gì | Kiểm tra hub, push an toàn, giao task, chạy eval | Chạy toolchain: `npm`, `next`, `tsc`, test | Mô tả giao diện bằng function trả JSX | Nhận HTTP request → validate → xử lý → trả JSON |
| Ai gọi nó | Người / agent gõ lệnh | CLI (`npm run ...`), Next.js gọi | Next.js/React render | Uvicorn gọi FastAPI app; browser gọi qua HTTP |
| Lỗi kinh điển | Sai ExecutionPolicy, quên `-File` | Sai version Node, quên `npm install` | Dùng hook `useState` trong Server Component (thiếu `"use client"`), dùng `any` | Quên `--reload`, sai `module:object`, CORS thiếu origin, quên `.env` |

**Một câu chốt:** PS1 *lái* quy trình; Node.js *chạy* frontend; TSX *mô tả* giao diện; Python *chạy* backend; còn **HTTP JSON + CORS** là cầu nối giữa frontend và backend.

### 2.2 Frontend vs Backend — khác nhau cái gì?

| Câu hỏi | Frontend (Next.js/TSX) | Backend (FastAPI/Uvicorn) |
|---|---|---|
| Code chạy ở đâu? | Browser người dùng + server Node.js (SSR/RSC) | Server Python |
| Tin được client không? | **Không** — client có thể bị sửa | Nơi quyết định quyền/validate thật |
| Dữ liệu sống bao lâu? | State component/hook mất khi refresh; cache TanStack Query | Bền vững trong DB/file/session nếu thiết kế |
| Ai sở hữu "hợp đồng" API? | Phải khớp với backend | FastAPI + Pydantic định nghĩa schema + OpenAPI là source-of-truth |
| Ngôn ngữ | TypeScript strict (no `any`) | Python 3 (Pydantic v2) |
| Làm đẹp ở đâu? | Tailwind/shadcn/animation | Không liên quan |

### 2.3 Vì sao mỗi project FastAPI lúc nào cũng "bắt đầu" giống nhau?

Mọi hướng dẫn FastAPI đều mở đầu bằng:

```python
# app/main.py
from fastapi import FastAPI

app = FastAPI()

@app.get("/healthz")
def healthz():
    return {"status": "ok"}
```

```powershell
python -m uvicorn app.main:app --reload --port 8000
```

**Giải thích chuỗi khởi động (startup chain):**

1. Bạn chạy `python -m uvicorn ...` → **Uvicorn** là chương trình chính, không phải FastAPI.
2. Uvicorn đọc chuỗi `app.main:app` theo cú pháp `<module>:<biến_object>`:
   - `app.main` = import file `app/main.py` (thư mục `app` có `main.py`).
   - `:app` = lấy biến tên `app` trong module đó — biến này **phải là một ASGI app** (FastAPI tạo ra đối tượng ASGI callable).
3. Khi import `app/main.py`, Python chạy code top-level: `app = FastAPI(...)` → tạo app → các `@app.get(...)`, `app.include_router(...)`, `app.add_middleware(...)` đăng ký route/middleware vào app.
4. Uvicorn mở socket `host:port` (mặc định `127.0.0.1:8000`), gọi vào app cho từng request qua giao thức **ASGI**.
5. Vì sao không thấy "bắt đầu" ở đâu khác? Vì FastAPI **không tự chạy server** — nó chỉ là app object; **Uvicorn mới là server**. Đó là lý do khuôn mẫu luôn là `uvicorn <module>:<app>` (hoặc trong code: `uvicorn.run(app, ...)`).

**Các biến thể của cùng khuôn mẫu:**

| Tình huống | Cách viết |
|---|---|
| App nhỏ, 1 file | `uvicorn main:app --reload` |
| Cấu trúc package | `uvicorn app.main:app --reload --port 8000` |
| Tách app factory | `def create_app() -> FastAPI: ...` rồi `app = create_app()` trong `app/main.py` |
| Dev | `--reload` (watcher tự reset khi đổi file; chỉ dùng khi dev) |
| Prod (Linux container) | `uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4` sau reverse proxy (VPS/nginx/cloud) |
| Test (không cần server) | `TestClient(app)` / `httpx.ASGITransport` gọi thẳng app trong bộ nhớ |

**Vì sao chọn FastAPI thay vì Flask/Django (ngắn gọn)?**

| | FastAPI | Flask | Django |
|---|---|---|---|
| Kiểu dữ liệu/validate | Pydantic built-in | Tự làm | Forms/DRF |
| Async | Native (`async def`) | Hạn chế | Hỗ trợ một phần |
| Docs API | Tự sinh `/docs` (OpenAPI) | Không có sẵn | Không có sẵn |
| Phù hợp | REST API JSON hiện đại | App nhỏ, linh hoạt | App full-stack có ORM/admin sẵn |

### 2.4 Vòng đời một request trong TaskFlow (cách code vận hành thật sự)

```mermaid
sequenceDiagram
    participant B as Browser (React TSX)
    participant N as Next.js server (:3000)
    participant Q as TanStack Query
    participant U as Uvicorn (:8000)
    participant F as FastAPI app
    participant S as Service + Repo
    B->>N: GET /tasks
    N-->>B: HTML + JS (Server Component render shell)
    B->>Q: useQuery(["tasks"]) kích hoạt
    Q->>U: GET http://localhost:8000/api/v1/tasks
    U->>F: ASGI scope -> router match
    F->>F: CORS middleware + dependency
    F->>S: list_tasks()
    S-->>F: list[Task]
    F-->>U: JSON + response_model
    U-->>Q: 200 OK + CORS headers
    Q-->>B: cache data, re-render TSX (Client Component)
    B->>B: User bấm "Add" -> useMutation POST /api/v1/tasks
    Note over B,U: Lỗi 422 -> FastAPI trả chi tiết Pydantic; UI hiện error state
```

**Đọc vòng đời này theo 3 câu hỏi:**
- *Ai render HTML ban đầu?* Next.js server (Node.js).
- *Ai lấy dữ liệu động?* TanStack Query trong Client Component gọi backend.
- *Ai quyết định dữ liệu hợp lệ?* FastAPI + Pydantic ở backend (client chỉ hiển thị lỗi).

### 2.5 Vì sao tách "Server Component" và "Client Component"?

- Mặc định trong App Router là **Server Component** (chạy trên server Node.js, không có `useState`, không có `window`).
- Cần state/hook/event/browser API → thêm `"use client"` ở đầu file để thành **Client Component** (chạy trong browser).
- Nguyên tắc: giữ phần tĩnh ở Server Component cho nhẹ; chỉ đẩy phần tương tác xuống Client Component.

---

## 3. LỘ TRÌNH 12 TẬP (cùng case study TaskFlow)

> Bảng tổng quát trước, chi tiết từng tập ở dưới.

| Tập | Chủ đề | Code "vận hành" điều gì | Checkpoint nhanh |
|---|---|---|---|
| 0 | Bản đồ & môi trường | 4 tầng, công cụ cần có | `node -v`, `python --version`, `verify-hub.ps1` PASS |
| 1 | PS1 Hub Tools | Script điều khiển máy/git/agent, exit code | `verify-hub.ps1`, `dispatch.ps1 -DryRun`, `push_to_github.ps1 -DryRun` |
| 2 | Node.js & npm | Runtime JS + toolchain Next.js | `npm run dev` lên cổng 3000 |
| 3 | TSX & React | JSX → element → render; props/state; Server/Client Component | `TaskCard.tsx` hiển thị đúng props, `tsc --noEmit` PASS |
| 4 | Next.js App Router | Routing thư mục, layout, dynamic route, data flow | `/` và `/tasks/[id]` render đúng |
| 5 | Làm đẹp: Tailwind + shadcn + tokens | Utility class, component base, token, responsive, animation | UI đạt checklist `ui-design.md` mức cơ bản |
| 6 | State: Zustand + TanStack Query | UI state vs server state; query/mutation/cache | Có hook `use-tasks.ts` (mock), loading/error/empty rõ ràng |
| 7 | FastAPI + Uvicorn từ số 0 | Startup chain, route, params, Pydantic, `/docs` | `uvicorn` chạy, `/healthz` 200, `/docs` mở được |
| 8 | FastAPI nâng cao & cấu trúc | Router/Service/Repo, config env, CORS, exception, lifespan, pytest | `pytest` PASS happy/422/404 |
| 9 | Nối FE ↔ BE | `lib/api.ts`, env, CORS preflight, contract, E2E | Tạo task từ UI lưu sang backend, refresh vẫn còn (tạm in-memory) |
| 10 | Feature ladder: cơ bản → nâng cao | 8 mức tính năng trên cùng TaskFlow | Hoàn thành ít nhất tới Level 4 |
| 11 | Test, gate, delegate & push an toàn | Vitest, Playwright, pytest, checklist hub, agent-bridge, push_to_github | Tất cả lệnh verify PASS |
| 12 | Deploy & vận hành | Vercel, Uvicorn workers, logs, rollback | Smoke test môi trường deploy 200 |

### Tập 0 — Bản đồ & môi trường `[ ]`

- **Mục tiêu:** nhìn được 4 tầng ở mục 1; biết mỗi tầng chạy bằng lệnh nào.
- **Kiến thức:** PS1 ≠ Node ≠ Python; frontend/backend; dev vs prod.
- **Checkpoint:**

```powershell
node -v; npm -v; python --version
powershell -NoProfile -ExecutionPolicy Bypass -File .\verify-hub.ps1
```

- **Câu hỏi kiểm tra:** Kể tên 3 thứ KHÔNG nằm trong request web nhưng vẫn cần để làm web an toàn. *(Gợi ý: verify-hub, push_to_github, agent-bridge.)*

### Tập 1 — PS1 Hub Tools: PowerShell vận hành như thế nào `[ ]`

- **Mục tiêu:** hiểu một file `.ps1` là gì, tham số, exit code, vì sao fail-closed.
- **Code vận hành:** PowerShell đọc file từ trên xuống, chạy lệnh tuần tự; `$ErrorActionPreference = "Stop"` → lỗi dừng ngay; `exit N` trả mã cho caller; tham số khai báo bằng `param(...)`, gọi bằng `-File script.ps1 -ThamSo GiaTri`.
- **Đọc 4 script tiêu biểu trong hub:**
  1. `verify-hub.ps1` — đọc JSON (`ConvertFrom-Json`), kiểm tra path tồn tại (`Test-Path`), in PASS/FAIL.
  2. `evals/run-evals.ps1` — gọi script con, kiểm tra checklist, chạy `python evals/validate_workflows.py`.
  3. `scripts/agent-bridge/dispatch.ps1` — validate allowlist, chặn protected path, gọi CLI ngoài, ghi log + `result.json`, trả exit code 0/2/3/4/124.
  4. `push_to_github.ps1` — yêu cầu `-Paths` tường minh, `-DryRun` in kế hoạch trước khi push.
- **Thực hành:**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\verify-hub.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\agent-runtime\orchestrator\router.ps1 -InputText "làm web đẹp"
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\agent-bridge\dispatch.ps1 -Tool codex -Mode plan -WorkDir "<sandbox>" -Prompt "hello" -DryRun
```

- **Câu hỏi kiểm tra:** Vì sao `dispatch.ps1 -DryRun` hữu ích trước khi gọi Codex/Antigravity thật? *(Xem trước lệnh + promptChars, không chạy CLI, không ghi log.)*
- **Hub ref:** `README.md`, `scripts/agent-bridge/README.md`, `HUB_MASTER_GUIDE.md`.

### Tập 2 — Node.js & npm: frontend bắt đầu từ đâu `[ ]`

- **Mục tiêu:** phân biệt JavaScript chạy trong browser vs Node.js; hiểu `package.json` scripts và `node_modules`.
- **Kiến thức:**
  - **Node.js** chạy JS ngoài browser (không có DOM, có `fs`, `process`, `http`).
  - `package.json` = danh sách dependency + script; `npm install` tạo `node_modules/` + `package-lock.json` (không commit `node_modules`).
  - `npm run dev` chạy script `dev`; `next dev` biên dịch TSX → JS bằng SWC và phục vụ tại `:3000`.
- **Code tối thiểu:**

```json
{
  "name": "taskflow-frontend",
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "lint": "eslint",
    "typecheck": "tsc --noEmit"
  }
}
```

- **Thực hành:** cài Next.js/TS/Tailwind đúng stack (Next App Router, TS strict, Tailwind v3, `@/` alias) rồi chạy `npm run dev`.
- **Câu hỏi kiểm tra:** `node_modules` có được commit không? Vì sao? *(Không — tái tạo bằng `npm ci`/`npm install` từ lockfile.)*
- **Ponytail rule:** package mới phải qua 5 bước + user xác nhận.

### Tập 3 — TSX & React: giao diện vận hành như thế nào `[ ]`

- **Mục tiêu:** hiểu TSX được compile thế nào; component là function; props; state; khi nào cần `"use client"`.
- **Kiến thức:**
  - TSX = TypeScript + JSX → Next/SWC compile thành JS gọi `jsx()` → tạo React element → React render ra DOM (browser) hoặc RSC payload (server).
  - Component là **function nhận props, trả JSX**; tên PascalCase.
  - `useState`/`useEffect`/event handler chỉ dùng trong **Client Component** (`"use client"` ở dòng đầu).
- **Code basic:**

```tsx
// components/task-card.tsx
type TaskCardProps = { title: string; done: boolean };

export function TaskCard({ title, done }: TaskCardProps) {
  return (
    <div className="rounded-lg border p-4">
      <span className={done ? "line-through text-muted-foreground" : ""}>{title}</span>
    </div>
  );
}
```

- **Code nâng cao:** thêm `TaskList` nhận `tasks: Task[]`, `onToggle(id: string)`, `onDelete(id: string)`; không `any`, type props rõ ràng; tách file `lib/types.ts` dùng chung:

```ts
// lib/types.ts
export type Task = { id: string; title: string; done: boolean; createdAt: string };
```

- **Câu hỏi kiểm tra:** Vì sao `useState` trong file không có `"use client"` sẽ lỗi? *Vì Server Component chạy trên server, không có state tương tác.*

### Tập 4 — Next.js App Router: URL và render đi như thế nào `[ ]`

- **Mục tiêu:** hiểu routing bằng thư mục; `layout.tsx` bọc `page.tsx`; dynamic route.
- **Kiến thức:**
  - `app/page.tsx` → URL `/`; `app/tasks/page.tsx` → `/tasks`; `app/tasks/[id]/page.tsx` → `/tasks/123` (`params.id`).
  - `app/layout.tsx` giữ khung chung (Navbar/Footer, font, metadata).
  - `layout` bọc `page`; component được compose theo cây, render song song khi có thể.
  - Server Component có thể `await` dữ liệu; Client Component dùng hooks + TanStack Query.
- **Thực hành:** tạo `/` (landing), `/tasks` (danh sách), `/tasks/[id]` (chi tiết) cho TaskFlow.
- **Câu hỏi kiểm tra:** `app/tasks/page.tsx` ánh xạ URL nào? *`/tasks`.*

### Tập 5 — Làm đẹp: Tailwind + shadcn/ui + design tokens `[ ]`

- **Mục tiêu:** biết vì sao giao diện "đẹp" có quy trình, không phải cảm tính.
- **Thứ tự bắt buộc theo `web-design-hub/SKILL.md`:**
  1. Ponytail UI check: có trong shadcn/ui chưa? Tailwind utility đủ chưa? animation có sẵn trong Tailwind/animate.css chưa?
  2. Chốt **tokens** (màu, font, spacing, radius) trong `app/globals.css` → Tailwind config dùng token.
  3. Dựng component từ shadcn/ui (`npx shadcn@latest add button card input`) + extend bằng `cn()`.
  4. Responsive mobile-first: `base → sm → md → lg → xl → 2xl`.
  5. Animation theo thứ tự rẻ→đắt: Tailwind → animate.css → anime.js → Framer Motion; tôn trọng `prefers-reduced-motion`.
  6. Contrast WCAG AA; font theo `font-guide`; palette theo `color-tools/palette-guide.md`.
- **Code basic (utility-first):**

```tsx
<button className="rounded-full bg-black px-5 py-2 text-sm font-medium text-white transition hover:opacity-90">
  Add task
</button>
```

- **Code nâng cao:** card Bento cho thống kê task (`web-design-hub/modern-recipes/bento-grid.md`), micro-interaction bằng `transition-*`, skeleton loading cho `TaskList`.
- **Câu hỏi kiểm tra:** Vì sao không viết custom CSS khi Tailwind utility làm được? *(Giảm CSS thừa, nhất quán token, dễ review.)*

### Tập 6 — State: Zustand (UI) + TanStack Query (server data) `[ ]`

- **Mục tiêu:** biết dữ liệu nào thuộc về UI state, dữ liệu nào thuộc server; không gọi `fetch` trực tiếp trong component.
- **Kiến thức:**
  - **Zustand**: state UI toàn cục (filter, modal mở/đóng, theme tạm). `create<T>()((set) => (...))`.
  - **TanStack Query**: cache dữ liệu server, tự refetch/retry/invalidate; `useQuery` để đọc, `useMutation` để ghi.
- **Code basic (Zustand):**

```ts
// stores/ui-store.ts
import { create } from "zustand";

type UiState = { filter: "all" | "active" | "done"; setFilter: (f: UiState["filter"]) => void };

export const useUiStore = create<UiState>()((set) => ({
  filter: "all",
  setFilter: (filter) => set({ filter }),
}));
```

- **Code nâng cao (TanStack Query + API thật):**

```ts
// hooks/use-tasks.ts
"use client";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { api } from "@/lib/api";
import type { Task } from "@/lib/types";

export function useTasks() {
  return useQuery({ queryKey: ["tasks"], queryFn: () => api.get<Task[]>("/api/v1/tasks") });
}

export function useCreateTask() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (title: string) => api.post<Task>("/api/v1/tasks", { title }),
    onSuccess: () => qc.invalidateQueries({ queryKey: ["tasks"] }),
  });
}
```

- **Trạng thái bắt buộc:** loading (skeleton), empty (chưa có task), error (hiện lỗi rõ ràng, không nuốt lỗi).
- **Câu hỏi kiểm tra:** Vì sao `fetch` trong `useEffect` của component là anti-pattern theo rule 20? *(Không cache/không dedup, khó đồng bộ; phải đi qua TanStack Query.)*

### Tập 7 — FastAPI + Uvicorn từ số 0 `[ ]`

- **Mục tiêu:** tự tay dựng backend đầu tiên và hiểu vì sao chạy bằng `uvicorn app.main:app`.
- **Code tối thiểu:**

```python
# backend/app/main.py
from fastapi import FastAPI

app = FastAPI(title="TaskFlow API")


@app.get("/healthz")
def healthz() -> dict[str, str]:
    return {"status": "ok"}
```

```powershell
cd backend
python -m pip install fastapi "uvicorn[standard]"
python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
# Mở http://127.0.0.1:8000/healthz  -> {"status":"ok"}
# Mở http://127.0.0.1:8000/docs     -> Swagger UI tự sinh
```

- **Thêm dần trong tập này:**
  - Path param: `@app.get("/api/v1/tasks/{task_id}")` → `task_id: str`.
  - Query param: `@app.get("/api/v1/tasks")` → `done: bool | None = None`.
  - Body + Pydantic: `class TaskCreate(BaseModel): title: str = Field(min_length=1, max_length=200)`.
- **Kiến thức vận hành:** Uvicorn nhận HTTP → tạo ASGI scope → FastAPI match route → bind tham số (path/query/body) → validate Pydantic → gọi hàm → serialize response → trả JSON. Lỗi validate tự trả `422`.
- **Câu hỏi kiểm tra:** `--reload` khác gì không có? *Có watcher tự restart khi file đổi, chỉ dùng khi dev.*
- **Hub ref:** `agent-runtime/rules/21-data-python.md` (pytest, Decimal cho tiền, không secret trong log).

### Tập 8 — FastAPI nâng cao & cấu trúc dự án `[ ]`

- **Mục tiêu:** từ 1 file → cấu trúc routes → services → repositories; config bằng env; CORS; exception; test.
- **Cấu trúc file (TaskFlow backend):**

```text
backend/
├── requirements.txt
├── .env.example
└── app/
    ├── main.py                 # create_app, CORS, include router, lifespan
    ├── core/config.py          # Settings đọc env
    ├── api/v1/router.py        # gom router con
    ├── api/v1/routes/tasks.py  # endpoints
    ├── schemas/task.py         # Pydantic models
    ├── services/task_service.py
    └── repositories/task_repo.py   # in-memory -> file/DB sau
```

- **Code nâng cao (rút gọn):**

```python
# app/core/config.py
from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")
    frontend_origin: str = "http://localhost:3000"

settings = Settings()
```

```python
# app/main.py
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.v1.router import api_router
from app.core.config import settings

def create_app() -> FastAPI:
    app = FastAPI(title="TaskFlow API")
    app.add_middleware(
        CORSMiddleware,
        allow_origins=[settings.frontend_origin],
        allow_methods=["*"],
        allow_headers=["*"],
    )
    app.include_router(api_router, prefix="/api/v1")
    @app.get("/healthz")
    def healthz() -> dict[str, str]:
        return {"status": "ok"}
    return app

app = create_app()
```

```python
# app/schemas/task.py
from pydantic import BaseModel, Field

class TaskCreate(BaseModel):
    title: str = Field(min_length=1, max_length=200)

class TaskOut(BaseModel):
    id: str
    title: str
    done: bool
```

```python
# app/api/v1/routes/tasks.py
from fastapi import APIRouter, HTTPException
from app.schemas.task import TaskCreate, TaskOut
from app.services.task_service import TaskService

router = APIRouter(prefix="/tasks", tags=["tasks"])

@router.post("", response_model=TaskOut, status_code=201)
def create_task(payload: TaskCreate) -> TaskOut:
    return TaskService.create(payload.title)

@router.get("/{task_id}", response_model=TaskOut)
def get_task(task_id: str) -> TaskOut:
    task = TaskService.get(task_id)
    if task is None:
        raise HTTPException(status_code=404, detail="Task not found")
    return task
```

```python
# tests/test_tasks.py
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_healthz():
    r = client.get("/healthz")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}

def test_create_task_rejects_empty_title():
    r = client.post("/api/v1/tasks", json={"title": ""})
    assert r.status_code == 422
```

- **Kiến thức vận hành:**
  - `response_model` lọc/định kiểu output; không trả field nội bộ.
  - `HTTPException` chuẩn hoá lỗi 4xx; không lộ stack trace.
  - `lifespan` (asynccontextmanager) thay cho `@app.on_event("startup")` để mở/đóng tài nguyên.
  - `async def` cho IO async; `def` thường được FastAPI chạy trong threadpool — không blocking event loop bằng việc sync nặng.
  - `depends` (`Depends`) tiêm repository/config; dễ test.
  - `pytest` + `TestClient` chạy trong bộ nhớ, không cần bật Uvicorn.
- **Câu hỏi kiểm tra:** Vì sao `response_model=TaskOut` quan trọng? *(Chặn lộ field nội bộ, giữ contract JSON ổn định.)*

### Tập 9 — Nối FE ↔ BE `[ ]`

- **Mục tiêu:** gọi API thật từ TSX qua TanStack Query; hiểu CORS và lỗi hay gặp.
- **Code client:**

```ts
// frontend/lib/api.ts
const API_URL = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000";

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const res = await fetch(`${API_URL}${path}`, {
    headers: { "Content-Type": "application/json" },
    ...init,
  });
  if (!res.ok) {
    const body = await res.json().catch(() => null);
    throw new Error(body?.detail ? JSON.stringify(body.detail) : `HTTP ${res.status}`);
  }
  return res.json() as Promise<T>;
}

export const api = {
  get: <T>(path: string) => request<T>(path),
  post: <T>(path: string, data: unknown) =>
    request<T>(path, { method: "POST", body: JSON.stringify(data) }),
};
```

- **File env:** `frontend/.env.local` → `NEXT_PUBLIC_API_URL=http://localhost:8000`; `backend/.env` → `FRONTEND_ORIGIN=http://localhost:3000` (**không commit `.env`**, chỉ commit `.env.example`).
- **CORS là gì:** browser chặn response khác origin nếu backend không khai báo; request POST JSON có preflight `OPTIONS`. Cách sửa: thêm origin frontend vào `CORSMiddleware` của backend (đọc từ env), không mở `*` ở môi trường thật.
- **Debug theo thứ tự:** DevTools Network (status, response, CORS) → log Uvicorn → `/docs` thử gọi trực tiếp → test pytest → kiểm tra env.
- **Câu hỏi kiểm tra:** Lỗi CORS thấy ở đâu? *Console browser + Network; backend có thể không nhận/log request nếu preflight bị chặn.*

### Tập 10 — Feature ladder: từ cơ bản đến tính năng cao (cùng TaskFlow) `[ ]`

| Level | Tính năng | Backend thay đổi | Frontend thay đổi | Kiến thức mới | Verify |
|---|---|---|---|---|---|
| L1 | Static UI | Chưa có | Page + component tĩnh | TSX, Tailwind | `npm run build` |
| L2 | In-memory list (client) | Chưa có | `useState` list task, add/toggle/delete | React state, event | UI hoạt động, refresh mất |
| L3 | REST CRUD | FastAPI routes + schema + in-memory repo | TanStack Query `useTasks`/`useCreateTask` | HTTP, JSON, CORS, Pydantic | tạo task từ UI tới backend |
| L4 | Lưu trữ bền vững | Thêm repository SQLite/SQLAlchemy (hoặc file JSON) | Thêm `useTask(id)`, hiển thị loading/error | repository pattern, migrations | restart backend vẫn còn task; pytest |
| L5 | Auth (đăng nhập) | JWT/session, `Depends(get_current_user)` | Login form, gắn token, protected route | auth, bảo mật — **T2 high-risk, cần human sign-off** | test 401/403/200 |
| L6 | Realtime | WebSocket hoặc SSE | Subscribe cập nhật list | ASGI websocket, reconnect | 2 tab thấy task mới |
| L7 | Upload/background job | Endpoint upload + tác vụ nền | Progress UI | file streaming, queue đơn giản | upload file hợp lệ/từ chối sai kiểu |
| L8 | Deploy & observability | `--workers` sau proxy, healthcheck, log có cấu trúc | Env production, error boundary | vận hành, rollback | smoke test 200 + xem log không PII |

- **Nguyên tắc đi level:** mỗi level là 1 branch task + 1 vòng verify; không nhảy level khi gate trước chưa PASS; L5 trở đi tự đánh giá lại rủi ro theo rule `14-independent-audit.md`.
- **Câu hỏi kiểm tra:** Ở L3, nếu bỏ Pydantic validation thì rủi ro gì? *Client gửi dữ liệu rác/độ dài tuỳ ý → backend lưu sai/overflow/500 thay vì 422.*

### Tập 11 — Test, gate, delegate & push an toàn `[ ]`

- **Mục tiêu:** biết "xong" nghĩa là gì; biết dùng PS1 để giao việc và đưa code lên an toàn.
- **Gate bắt buộc trước khi báo done:**

```powershell
# Frontend
cd frontend
npx tsc --noEmit
npm run lint
npm run build
npx vitest run
npx playwright test

# Backend
cd backend
python -m pytest -q

# Hub
powershell -NoProfile -ExecutionPolicy Bypass -File .\evals\run-evals.ps1
```

- **Checklist hub:** `evals/checklists/code-quality.md`, `ui-design.md`, `api-design.md`, `performance.md`, `file-hygiene.md`, `agent-workflow.md`.
- **Giao việc tách nhỏ (tùy chọn):** `scripts/agent-bridge/dispatch.ps1 -Tool codex -Mode apply -WorkDir <worktree> -PromptFile <file> -TimeoutSec 600` — chỉ sau khi user duyệt; workdir allowlist; profile `safe`; không `--dangerously-*`.
- **Push an toàn:** `.\push_to_github.ps1 -Paths "WEB_APP_MASTER_PLAN.md" -DryRun` trước; không dùng `git add .`; không push `main` khi chưa được phép.
- **Independent audit:** subagent fresh context chỉ nhận diff + contract + raw test results; verdict APPROVED mới merge.
- **Câu hỏi kiểm tra:** Vì sao `push_to_github.ps1` bắt liệt kê từng file? *Chặn vô tình commit secret/file ngoài scope.*

### Tập 12 — Deploy & vận hành thật `[ ]`

- **Frontend Vercel:** cấu hình env `NEXT_PUBLIC_API_URL` trỏ backend production; build `next build`; preview → production.
- **Backend:** container Linux chạy `uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers N` sau reverse proxy (HTTPS, đặt sau nội bộ); `FRONTEND_ORIGIN=https://your-domain`; healthcheck `/healthz`; không dùng `--reload` trên production.
- **Log & an toàn:** log có cấu trúc, không log token/PII/body nhạy cảm; giới hạn rate limit nếu public.
- **Rollback:** FE revert deployment trên Vercel; BE vá image/tag trước đó; DB migration luôn có backup + kế hoạch rollback.
- **Câu hỏi kiểm tra:** Vì sao không dùng `--reload` và `--workers` cùng lúc kiểu dev? *`--reload` cho watcher dev, không dành cho production.*

---

## 4. BẢNG TRA NHANH — "Khi gặp lỗi này thì hiểu lớp nào?"

| Hiện tượng | Lớp khả nghi | Nguyên nhân hay gặp | Cách xử lý |
|---|---|---|---|
| `'npm' is not recognized` | Môi trường | Chưa cài Node.js / chưa mở terminal mới | Cài Node LTS, kiểm tra `node -v` |
| `Module not found: '@/...'` | Frontend | Thiếu alias `@/` trong `tsconfig.json` | Cấu hình `paths` |
| `useState only works in Client Components` | TSX/Next | Thiếu `"use client"` đầu file | Thêm `"use client"` hoặc tách Client Component |
| Type `any` bị cảnh báo | TypeScript | Rule strict no `any` | Định nghĩa type/interface cụ thể |
| `uvicorn: command not found` | Backend env | Chưa cài `uvicorn` hoặc sai Python | `python -m pip install "uvicorn[standard]"`; gọi `python -m uvicorn` |
| `Error loading ASGI app. Could not import module "main"` | FastAPI startup | Chạy sai thư mục hoặc sai `module:app` | `cd backend`, đúng `app.main:app` |
| `422 Unprocessable Entity` | FastAPI/Pydantic | Body thiếu/sai kiểu | Xem `detail`, sửa schema hoặc payload |
| CORS error trên browser | Kết nối | Backend thiếu origin frontend | Thêm `FRONTEND_ORIGIN` vào `CORSMiddleware` |
| Network `ERR_CONNECTION_REFUSED` | Backend chưa chạy | Uvicorn chưa bật/sai port | Bật backend, kiểm tra `curl /healthz` |
| `verify-hub.ps1` FAIL | Hub/PS1 | Sửa file ref làm gãy liên kết | Đọc dòng FAIL, sửa file/path rồi chạy lại |

---

## 5. CHECKLIST TIẾN ĐỘ HỌC

- [ ] Tập 0 — Môi trường & bản đồ
- [ ] Tập 1 — PS1 hub tools
- [ ] Tập 2 — Node.js & npm
- [ ] Tập 3 — TSX & React
- [ ] Tập 4 — Next.js App Router
- [ ] Tập 5 — Tailwind + shadcn + tokens
- [ ] Tập 6 — Zustand + TanStack Query
- [ ] Tập 7 — FastAPI + Uvicorn cơ bản
- [ ] Tập 8 — FastAPI nâng cao + cấu trúc + pytest
- [ ] Tập 9 — Nối FE ↔ BE + CORS
- [ ] Tập 10 — Feature ladder L1→L8
- [ ] Tập 11 — Test, gate, delegate, push an toàn
- [ ] Tập 12 — Deploy & vận hành

---

## 6. Nguồn tham chiếu trong hub

| Cần gì | Đọc file nào |
|---|---|
| Master plan xây web TaskFlow | `WEB_APP_MASTER_PLAN.md` |
| Bức tranh hub + cây thư mục | `HUB_MASTER_GUIDE.md`, `README.md` |
| Quy tắc stack Next.js/TSX | `agent-runtime/rules/20-stack-nextjs.md`, `agent-memory/global/user-preferences.md` |
| Quy tắc Python/data | `agent-runtime/rules/21-data-python.md` |
| Hướng dẫn làm đẹp UI | `web-design-hub/SKILL.md` + các thư mục con |
| Design system rules | `installed-codex-skills/design-system-codex/SKILL.md` |
| Tối ưu React/Next | `installed-codex-skills/vercel-react-best-practices/SKILL.md` |
| Audit UI 100+ luật | `agent-skills/agent-skills/skills/web-design-guidelines/` |
| Checklist nghiệm thu | `evals/checklists/*.md` |
| Giao task cho Codex/Antigravity | `scripts/agent-bridge/README.md` |
| An toàn git/push | `agent-runtime/rules/02-change-safety.md`, `push_to_github.ps1` |

---

## 7. Ghi chú trạng thái

- File này là **tài liệu học** (docs-only, T0), không tạo code, không sửa hub rules, chưa commit.
- Khi bắt đầu học thật (tạo project TaskFlow): cần chốt vị trí thư mục + contract theo `WEB_APP_MASTER_PLAN.md` mục 10 trước khi tạo file ngoài hub.
