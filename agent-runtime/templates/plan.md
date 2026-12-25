# Plan: <title>

> Date: YYYY-MM-DD | Route: `<route>` | Status: draft / approved / in-progress / done
> Owner: <agent> | Branch: `feature/<slug>` / `fix/<slug>`

## 1. Task Contract

- **Goal:**
- **Risk tier:** T0 (trivial/docs) / T1 (normal code) / T2 (high-risk: money, migration, auth/permissions, prod/host config, sensitive data, DOAU protected paths)
- **Acceptance criteria (testable):** label each `AC-1`, `AC-2`, ... so audit packet/delta can reference IDs
  1.
- **In scope:**
- **Out of scope:**
- **Files allowed to edit:**
- **Files forbidden to edit:**
- **Commands allowed to run:**
- **Data classification:** public / internal / confidential / financial / PII
- **High-risk classification:** yes / no (criteria: money/financial logic, DB migration, auth/permissions, production config, host permission, sensitive data)
- **Ambiguities found -> questions asked to user:**
  - [ ] None, or list question + answer; **do not start editing while a question is open**.

## 2. Route & workflow
- Route: `<route>` (priority, confidence)
- Persona: `<file>`
- Workflow: `<workflow yaml>`
- Skills: `<skill ids>`
- Checklist: `<checklist file>`

## 3. Steps
| # | Step | Agent | Output | Gate | Approval |
|---|------|-------|--------|------|----------|
| 0 | Contract + clarify | hub-orchestrator | contract, answers to open questions | contract_confirmed | no / yes |
| 1 | Prepare branch | hub-implementer | branch, clean baseline | branch_ready | no / yes |
| 2 | Implement | ... | diff, tests | tests_pass + lint_typecheck_build | no |
| 3 | Independent review | hub-reviewer (fresh context) | review report | review_approved | no |
| 4 | Human sign-off (high-risk only) | user | approval note | human_signoff | yes |

## 4. Verification plan
| Check | Command | Expected result | Evidence to record |
|-------|---------|-----------------|--------------------|
| Unit tests | `<exact command>` | PASS | command + output + file:line |
| Lint / typecheck / build | `<exact command>` | PASS | command + output |
| App / pipeline run | `<exact command>` | expected behavior | command + output / artifact path |
| Edge cases | null / empty / boundary / duplicate / error / mismatch | PASS | test names or command output |
| Hub static gate | `evals/run-evals.ps1` | PASS | exit code + output |

## 5. Independent review plan
- Reviewer: new chat or fresh read-only subagent (`hub-reviewer`), model: `<current or different>`.
- Inputs given to reviewer ONLY: diff, base commit, spec/contract, acceptance criteria, raw test/command results.
- Do NOT pass first audit conclusions or implementation narrative.
- High-risk (money / migration / auth / production config): human sign-off required = yes/no.

## 6. Risks & mitigations
| Risk | Likelihood | Mitigation |
|------|------------|------------|
| ... | ... | ... |

## 7. Rollback
- Branch / base commit:
- Checkpoints (small commits):
- How to revert: `git revert <sha>` or drop branch `<name>`
- Data rollback (copies / backups / snapshots):

## 8. Definition of Done
- [ ] Task contract confirmed; all open questions answered
- [ ] Work on task branch with small commits; rollback documented
- [ ] Tests + lint/typecheck/build/app-run executed with command + output evidence
- [ ] Independent review recorded (fresh context); high-risk has human sign-off
- [ ] Checklists passed (0 FAIL): `code-quality.md` + `agent-workflow.md` (+ domain checklist)
- [ ] Handoff written with evidence
- [ ] Memory/metrics updated (decisions/bugs/patterns, `benchmark-log.md`)

## 9. Handoff
See `agent-runtime/templates/handoff.md`.
