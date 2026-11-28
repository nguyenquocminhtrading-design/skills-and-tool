# Project Context Template

> Copy this file to `projects/<your-project>/context.md` and fill it in.
> Keep it concise — this will be loaded into every agent session.

## Project Overview
- **Name**: [Project name]
- **Type**: [Landing page / SaaS / Portfolio / API / etc.]
- **Status**: [Planning / In development / Launched / Maintenance]
- **URL**: [Production URL if live]
- **Repo**: [GitHub URL]

## Tech Stack
- **Frontend**: [React 18 + Next.js 14 App Router / Vue 3 + Vite / etc.]
- **Styling**: [Tailwind CSS v3 + shadcn/ui / etc.]
- **Backend**: [Next.js API routes / Express / FastAPI / etc.]
- **Database**: [PostgreSQL via Prisma / Supabase / etc.]
- **Auth**: [NextAuth.js / Clerk / Supabase Auth / etc.]
- **Deployment**: [Vercel / Railway / AWS / etc.]
- **Package manager**: [npm / pnpm / yarn]

## Key File Paths
- Entry point: `src/app/page.tsx`
- Components: `src/components/`
- API routes: `src/app/api/`
- DB schema: `prisma/schema.prisma`
- Env vars: `.env.local` (never commit)
- Config: `next.config.js`

## Conventions & Rules
1. [e.g., Always use `cn()` from `lib/utils.ts` for conditional classes]
2. [e.g., Components go in `src/components/ui/` if reusable, else feature-folder]
3. [e.g., All API routes must validate input with Zod]
4. [e.g., Never use `any` in TypeScript — use `unknown` or proper types]

## Do NOT
- [ ] [e.g., Don't modify `src/lib/auth.ts` without reading the NextAuth docs]
- [ ] [e.g., Don't add new dependencies without checking ponytail first]

## Current Focus
[What is currently being worked on? What's the next task?]

## Known Issues
[Any known bugs or limitations to be aware of]
