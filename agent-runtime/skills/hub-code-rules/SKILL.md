---
name: Hub Code Rules
description: Apply the hub baseline code conventions (YAGNI, strict types, error handling, tests, no secrets) plus the user's personal stack rules before writing or reviewing code; require executable evidence for every verification claim.
---

# Hub Code Rules

Always-on rules are in `agent-runtime/rules/10-code-style.md`; stack rules in `20-stack-nextjs.md` and `21-data-python.md`; task/change/testing rules in `01-task-contract.md`, `02-change-safety.md`, `13-testing.md`, `14-independent-audit.md`.

## Steps

1. Read the rules files that apply to the task language/stack.
2. Confirm the task contract first (`01-task-contract.md`); if scope/acceptance/files/commands are ambiguous, ask the user and wait.
3. Reuse existing code before adding files or dependencies (Ponytail 5-step: YAGNI -> Reuse -> Stdlib/Native -> Existing dep -> New dep).
4. Follow project conventions in `agent-memory/projects/<project>/context.md` first when present.
5. Work on a task branch with small commits; never use blind `git add .`/`git add -A` (`02-change-safety.md`).
6. Every behavior change ships with a test or a written reason why not. Run tests **and** lint/typecheck/build/app-run where applicable; paste exact commands + actual output + `file:line` evidence in the handoff. `evals/run-evals.ps1` is only a hub static gate, not a substitute for project tests.
7. For bug fixes: reproduce with a failing test first; after fixing, add a regression test and log an escaped bug's prevention line (`15-learning-metrics.md`).
8. Review against `evals/checklists/code-quality.md` and `evals/checklists/agent-workflow.md` before calling the task done; independent review must be fresh-context read-only (`14-independent-audit.md`).
