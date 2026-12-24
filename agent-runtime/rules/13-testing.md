# 13 — Testing & Definition of Done (always on)

## Every behavior change
1. Add a failing test (or reproduce the bug with a minimal test) before fixing where practical.
2. Run the relevant tests **and** the relevant lint/typecheck/build commands; run the app/feature or pipeline when applicable.
3. Report the exact command + actual result (+ `file:line` for code evidence). Never claim "looks fine" without output.
4. If a test or command cannot be run, say why explicitly in the handoff.
5. Verify the actual requested behavior - not only build/type-check.
6. `evals/run-evals.ps1` is a hub static gate only; it never replaces project tests.

## Definition of Done
A task is done only when all apply:
- [ ] Task contract exists (goal, acceptance criteria, files allowed/forbidden, commands allowed) and ambiguities were asked and answered (`01-task-contract.md`).
- [ ] Work is on a task branch (or explicit user approval for direct main work) with small commits and a rollback path (`02-change-safety.md`).
- [ ] Acceptance criteria from the request are met and each PASS cites evidence (command output / file:line / sheet/cell).
- [ ] Relevant tests/validators pass, plus lint/typecheck/build/app-run evidence (or documented reason why not run).
- [ ] Edge cases covered: null, empty, boundary, duplicate, error path, wrong type, data mismatch where applicable.
- [ ] Independent second audit in fresh context recorded; high-risk changes have human sign-off and a different model when available (`14-independent-audit.md`).
- [ ] Checklists executed: `evals/checklists/code-quality.md`, `evals/checklists/agent-workflow.md` (plus domain checklist when applicable).
- [ ] Handoff written with changes, verification commands + output, evidence, open issues.
- [ ] Escaped bug -> regression test + rule/checklist line + metrics updated (`15-learning-metrics.md`); memory updated if a decision, bug or reusable pattern was discovered.

## Scoring
- Pass / Warning / Fail per checklist item. Done = 0 Fail and <= 2 Warnings per checklist.
- For data/finance tasks also follow `evals/checklists/financial-audit.md` and require evidence for each PASS.
