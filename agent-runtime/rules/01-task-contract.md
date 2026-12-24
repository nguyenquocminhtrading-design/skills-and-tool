# 01 - Task Contract & Clarification (always on)

Before editing any file for a non-trivial task, write a task contract:
- Goal (1-2 sentences)
- Acceptance criteria (testable, non-empty)
- In scope / out of scope
- Files allowed to edit / files forbidden to edit
- Commands allowed to run (tests, lint, typecheck, build, app)
- Data classification (public / internal / confidential / financial / PII)

## Ask instead of guessing
Stop and ask the user (specific questions, in one message) when any of these is missing, contradictory or ambiguous:
- what outcome is expected or how it will be accepted;
- which files/modules may be changed or must not be touched;
- which commands/scripts may be run or which environment/data is involved;
- whether the data is sensitive (financial, customer, PII, secrets).
Do not edit files until the answers are recorded in the plan/contract.

## Plan before code
- Produce a plan (`agent-runtime/templates/plan.md`) before editing; keep it updated when scope changes.
- A plan with unresolved questions must not be executed.
- Split large work into separate tasks/sessions; keep one feature or bug per session when practical.
- Prefer read-only inspection until the contract is confirmed.
