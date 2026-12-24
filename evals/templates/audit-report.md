# Audit Report: <engagement / target>

> Date: YYYY-MM-DD | Auditor: <agent/user> | Standard: VAS / IFRS / US GAAP | Status: draft / final

## 1. Scope & objectives
- Entity / period / statements in scope:
- Out of scope:
- Applicable standard & key differences:

## 2. Materiality & tolerances
| Concept | Value | Base / rationale |
|---------|-------|------------------|
| Presentation rounding | ... | unit of presentation |
| Tie-out tolerance | ... | derived from rounding unit |
| Overall materiality | ... | base × % (e.g. 5% PBT) |
| Performance materiality | ... | 50–75% of overall |
| Clearly trivial threshold | ... | 3–5% of performance materiality |

## 3. Source manifest & evidence
| ID | Source file / URL | Provider | Date | SHA-256 | Snapshot path |
|----|-------------------|----------|------|---------|---------------|
| S1 | ... | ... | ... | ... | ... |

## 4. Procedures & results
| # | Procedure | Input / cell refs | Result (PASS/FAIL) | Difference | Evidence |
|---|-----------|-------------------|--------------------|------------|----------|
| 1 | Balance sheet equation | ... | ... | ... | ... |
| 2 | Cash flow tie-out | ... | ... | ... | ... |
| 3 | Retained earnings roll-forward | ... | ... | ... | ... |
| 4 | D&A consistency | ... | ... | ... | ... |
| 5 | Debt & lease tie-out | ... | ... | ... | ... |
| 6 | ΔNWC sign check | ... | ... | ... | ... |
| 7 | Effective tax rate reasonableness | ... | ... | ... | ... |
| 8 | FCFF / FCFE / WACC formulas | ... | ... | ... | ... |

## 5. Findings register
| ID | Finding | Root cause | Severity | Net misstatement | Owner | Status | Re-test |
|----|---------|------------|----------|------------------|-------|--------|---------|
| F1 | ... | ... | ... | ... | ... | open | ... |

## 6. Conclusion
State whether the data is fairly stated within materiality; list unresolved limitations.

## 7. Audit independence
- Fresh context: new chat / fresh read-only subagent (no prior access to implementation reasoning)
- Inputs provided to reviewer ONLY: diff/base commit, contract/spec, acceptance criteria, source manifest, raw command/test results
- First-pass audit conclusions withheld from reviewer: yes / no
- Reviewer / model: `<name> - <model>` (different from preparer: yes / no)
- Same-model limitation noted: yes / no
- Reviewer verdict: APPROVED / NEEDS_REVISION
- Findings (file/sheet/cell reference + reproduction + severity): ...

## 8. Sign-off
- Prepared by / date:
- Reviewed by / date:
- Human sign-off (high-risk: financial logic, migration, auth): name / date / explicit "approved"
