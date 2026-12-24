# 01 - Task Contract & Clarification (always on)

Before editing any file for a non-trivial task, write a task contract:
- Goal (1-2 sentences)
- Acceptance criteria (testable, non-empty)
- In scope / out of scope
- Files allowed to edit / files forbidden to edit
- Commands allowed to run (tests, lint, typecheck, build, app)
- Data classification (public / internal / confidential / financial / PII)
- High-risk classification: yes/no (yes if money/financial logic, DB migration, auth/permissions, production config, host permission, or sensitive data)

## Ask instead of guessing
Stop and ask the user (specific questions, in one message) when any of these is missing, contradictory or ambiguous:
- what outcome is expected or how it will be accepted;
- which files/modules may be changed or must not be touched;
- which commands/scripts may be run or which environment/data is involved;
- whether the data is sensitive (financial, customer, PII, secrets);
- whether the task is high-risk (see criteria above).
Do not edit files until the answers are recorded in the plan/contract.
A `high_risk: yes` task requires fresh-context second audit + explicit human sign-off (plus a different model when available) recorded in the handoff and ledger (`14-independent-audit.md`).

## Plan before code
- Produce a plan (`agent-runtime/templates/plan.md`) before editing; keep it updated when scope changes.
- A plan with unresolved questions must not be executed.
- Split large work into separate tasks/sessions; keep one feature or bug per session when practical.
- Prefer read-only inspection until the contract is confirmed.
