# 13 — Testing & Definition of Done (always on)

## Every behavior change
1. Add a failing test (or reproduce the bug with a minimal test) before fixing where practical.
2. Run the relevant tests; report the exact command and result.
3. If a test cannot be written, say why explicitly in the handoff.
4. Verify the actual requested behavior — not only build/type-check.

## Definition of Done
A task is done only when all apply:
- [ ] Acceptance criteria from the request are met.
- [ ] Relevant tests/validators pass (or documented reason why not run).
- [ ] No new lint/type errors; formatter applied.
- [ ] Checklist executed: `evals/checklists/code-quality.md` (plus domain checklist when applicable).
- [ ] Handoff written with changes, verification, evidence, open issues.
- [ ] Memory updated if a decision, bug or reusable pattern was discovered.

## Scoring
- Pass / Warning / Fail per checklist item. Done = 0 Fail and <= 2 Warnings per checklist.
- For data/finance tasks also follow `evals/checklists/financial-audit.md` and require evidence for each PASS.
