# Handoff

> Date: YYYY-MM-DD | Task: <short title> | Route: `<route>` | Status: done / partial / blocked
> Branch: `<branch>` | Base commit: `<sha>` | High-risk: yes / no

## Summary
What changed and why (3-5 bullets max).

## Task contract & clarification
- Goal / acceptance criteria met:
- Ambiguities asked and answered (or "none found"):
- Scope deviations (if any):

## Changes
| Path | Action (new/edit/delete) | Why |
|------|--------------------------|-----|
| ... | ... | ... |

## Branch & commits
| Commit | Message | Purpose |
|--------|---------|---------|
| ... | ... | ... |

- Rollback: `git revert <sha>` / drop branch `<branch>` / data rollback steps:

## Verification
| Command / check | Result | Evidence (output excerpt, file:line, artifact) |
|-----------------|--------|--------------------------------------------------|
| `pytest ...` / test command | PASS / FAIL / not run (reason) | ... |
| lint / typecheck / build / app run | PASS / FAIL / not run (reason) | ... |
| Hub static gate (`run-evals.ps1`) | PASS / FAIL | exit code + output |
| Edge cases (null / empty / boundary / error / mismatch) | PASS / FAIL | ... |

- Not run and why (if any):

## Independent review
- Context: new chat / fresh subagent; model: `<model>` (different from implementer: yes/no)
- Inputs provided: audit packet only (contract, diff, verification digest, evidence index; no handoff/ledger/benchmark/prior audit conclusions)
- Audit efficiency: tier T0/T1/T2; packet bytes + token estimate (`bytes/4`); round R1/R2; findings IDs/status; mode compact/deep
- Verdict: APPROVED / NEEDS_REVISION
- Findings: `<file:line + severity + fix>` (or "none")
- Residuals accepted (Low non-blocking / Medium non-AC): ...
- Stop reason: clean / max 2 rounds / user sign-off on residual / escalation (new Critical/High)
- Same-model limitation noted: yes/no
- Human sign-off (high-risk only): `<name/user> - yes/no - date`

## Evidence / artifacts
- Files produced:
- Snapshots / reports:
- Run ledger entry: `agent-runtime/ledger/<run-id>.json`

## Metrics
- Escaped bugs after merge: 0 / n
- Rework needed: yes / no
- Audit misses: 0 / n
- Benchmark log updated: yes/no

## Open issues / next steps
- ...

## Memory updates
- [ ] `decisions.md` updated (if architectural decision)
- [ ] `bugs.md` updated (if non-obvious bug) + regression test + rule/checklist line
- [ ] `learned-patterns.md` updated (if reusable pattern)
- [ ] `benchmark-log.md` updated
