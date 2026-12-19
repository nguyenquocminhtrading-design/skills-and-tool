# Prompt Library — SKILL.md
---
name: prompt-library
description: Reusable role prompts, task prompts, and multi-step chains for AI agents. Load the matching prompt before starting any significant task.
---

## When to Use
Load this skill when you need to:
- Adopt a specific expert persona for a task
- Use a proven prompt template for a recurring task type
- Chain multiple prompts for a complex workflow

## Lookup Table

| Task | Prompt to load |
|------|---------------|
| Code review | `tasks/code-review.md` |
| Bug diagnosis | `tasks/bug-diagnosis.md` |
| Landing page copy | `tasks/landing-page-copy.md` |
| API design | `tasks/api-design.md` |
| Refactor planning | `tasks/refactor-plan.md` |
| Act as senior dev | [senior-dev.md](../agent-personas/roles/senior-dev.md) |
| Act as frontend specialist | [frontend-specialist.md](../agent-personas/frontend-specialist.md) |
| Act as fullstack architect | [fullstack-architect.md](../agent-personas/fullstack-architect.md) |
| Act as AI integration expert | [ai-integration-expert.md](../agent-personas/ai-integration-expert.md) |
| Act as finance auditor | [fa-auditor.md](../agent-personas/fa-auditor.md) |
| Act as strategic advisor | [strategic-advisor.md](../agent-personas/strategic-advisor.md) |
| Build a feature end-to-end | `chains/feature-build.md` |
| Fix a bug systematically | `chains/bug-fix.md` |
| Review UI/UX design | `chains/design-review.md` |

## Usage Pattern
1. Identify the task type
2. Load the matching prompt file
3. Paste the prompt content at the START of your request to the AI
4. Combine role + task prompts for best results (e.g., senior-dev + code-review)
