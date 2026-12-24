# 20 — Personal Stack Rules: Next.js / React (user profile)

Source: `agent-memory/global/user-preferences.md`. Apply when the project uses this stack.

| Layer | Choice |
|-------|--------|
| Framework | React + Next.js App Router |
| Styling | Tailwind CSS v3 + shadcn/ui |
| Language | TypeScript strict mode (no `any`) |
| Global state | Zustand |
| Server state | TanStack Query (never call fetch directly inside components) |
| Package manager | npm |
| Testing | Vitest (unit) + Playwright (E2E) |
| Deployment | Vercel |

## Conventions
- Base components on shadcn/ui, extend with `cn()`.
- Absolute imports (`@/components/...`); no deep relative imports.
- File names kebab-case; components PascalCase.
- Responsive: mobile-first (`base -> sm -> md -> lg -> xl -> 2xl`).
- No new package without Ponytail 5-step check and explicit user confirmation.
- Design work: follow `web-design-hub/SKILL.md` and `evals/checklists/ui-design.md`.

Project-specific overrides in `agent-memory/projects/<project>/context.md` take precedence for that project.
