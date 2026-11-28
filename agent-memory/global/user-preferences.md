# User Preferences — Global Agent Memory

> This file is loaded at the start of every session.
> Update when preferences change.

## Communication
- **Language**: Vietnamese (primary), English technical terms are fine
- **Response style**: Concise, direct — no fluff
- **Code examples**: Always TypeScript over JavaScript
- **Format**: Markdown with code blocks

## Project Preferences
- **Primary work**: Landing pages, SaaS products, portfolios
- **Stack bias**: React/Next.js, Tailwind CSS, shadcn/ui
- **Package manager preference**: Check project first, default to pnpm for new projects
- **Testing**: Vitest + Playwright preferred

## AI Agent Preferences
- **Code generation**: Show full implementation, not just snippets
- **Decision making**: Present options when genuinely ambiguous; decide for simple cases
- **File creation**: Always create files in workspace root, never in tmp/Desktop
- **Confirmation**: Ask before any destructive action

## Design Preferences
- **Style**: Clean, modern — no skeuomorphic or heavily decorated designs
- **Color**: Dark mode preferred for SaaS, assess per-project
- **Typography**: Clear hierarchy, sans-serif for UI
- **Motion**: Subtle — micro-interactions only, no heavy animations unless requested
- **Components**: shadcn/ui first, build custom only when needed

## Tools to Always Check First
1. `ponytail/` — Before adding any dependency
2. `mcp-registry/registry.json` — Before selecting an MCP server
3. `awesome-agent-skills/README.md` — Before implementing a business pattern
4. `web-design-hub/SKILL.md` — Before building any UI component
