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
| Act as senior dev | `roles/senior-dev.md` |
| Act as UX designer | `roles/ux-designer.md` |
| Act as PM | `roles/product-manager.md` |
| Act as security auditor | `roles/security-auditor.md` |
| Act as data analyst | `roles/data-analyst.md` |
| Build a feature end-to-end | `chains/feature-build.md` |
| Fix a bug systematically | `chains/bug-fix.md` |
| Review UI/UX design | `chains/design-review.md` |

## Usage Pattern
1. Identify the task type
2. Load the matching prompt file
3. Paste the prompt content at the START of your request to the AI
4. Combine role + task prompts for best results (e.g., senior-dev + code-review)
