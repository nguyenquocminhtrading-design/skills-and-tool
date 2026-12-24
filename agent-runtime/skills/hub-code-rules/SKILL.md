---
name: Hub Code Rules
description: Apply the hub baseline code conventions (YAGNI, strict types, error handling, tests, no secrets) plus the user's personal stack rules before writing or reviewing code.
---

# Hub Code Rules

Always-on rules are in `agent-runtime/rules/10-code-style.md`; stack rules in `20-stack-nextjs.md` and `21-data-python.md`.

## Steps

1. Read the rules files that apply to the task language/stack.
2. Reuse existing code before adding files or dependencies (Ponytail 5-step: YAGNI → Reuse → Stdlib/Native → Existing dep → New dep).
3. Follow project conventions in `agent-memory/projects/<project>/context.md` first when present.
4. Every behavior change ships with a test or a written reason why not.
5. Review against `evals/checklists/code-quality.md` before calling the task done.
