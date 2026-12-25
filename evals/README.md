# Evals — Evaluation Checklists & Benchmarks

## What This Folder Contains
Structured checklists to evaluate AI-generated outputs across key domains.
Run these checklists before marking any task as "done."

## Eval Domains

| Domain | Checklist | Use For |
|--------|-----------|---------|
| Code Quality | `checklists/code-quality.md` | Any generated code |
| Agent Workflow | `checklists/agent-workflow.md` | 7 risk-reduction principles: contract/clarify, guardrails, branch/rollback, execution evidence, independent audit, metrics |
| UI Design | `checklists/ui-design.md` | Generated UI components, layouts |
| API Design | `checklists/api-design.md` | Generated API specs/routes |
| Performance | `checklists/performance.md` | Frontend + backend performance |
| File & Artifact Hygiene | `checklists/file-hygiene.md` | File creation, naming, encoding, cleanup, evidence |
| Financial Audit | `checklists/financial-audit.md` | Financial data tie-out and audit evidence |
| Report Deliverable | `checklists/report-deliverable.md` | Monthly executive report (HTML/PNG + visual gate + native PPTX) |

## Benchmark Log
Track checklist scores, escaped bugs, rework, audit misses and seeded-bug recall: `benchmarks/benchmark-log.md`.

## Scoring System
Each checklist item is:
- ✅ Pass
- ⚠️ Warning (acceptable but suboptimal)
- ❌ Fail (must fix before shipping)

A task is **done** when: 0 ❌ items, ≤ 2 ⚠️ items per checklist. Every ✅ PASS must cite evidence (command output, `file:line`, artifact, sheet/cell).

## Automated Gate

Run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\evals\run-evals.ps1
```

The gate:
1. Runs `verify-hub.ps1` with a nonzero exit on graph or schema failure.
2. Confirms every required checklist exists (code-quality, ui-design, api-design, performance, financial-audit, file-hygiene, report-deliverable, agent-workflow).
3. Runs structural validation of all workflow YAMLs (parse YAML + contract outputs/no-open-questions/domain+agent checklist/independent review/high-risk sign-off gates) via `evals/validate_workflows.py`. **Prerequisite:** Python 3 + PyYAML (`python -m pip install pyyaml`); missing dependency fails the gate with an install hint.
4. Checks guardrail invariants statically: rules/templates exist, `push_to_github.ps1` has no blind staging and includes staged-blob/symlink/binary/commit-range guards, real `git check-ignore` behavior for secrets/DOAU samples.
5. Runs `agent-runtime/tools/tests/push-to-github.tests.ps1` in a temporary repo (DryRun purity, sensitive blocks/path bypasses, pre-staged index, explicit commit, gitlink, and local-bare-remote push path: clean-branch push, sensitive pending commit block, push/main confirmation aborts; symlink test skipped when OS privilege missing).
6. Runs `python evals/test_audit_packet.py` unit tests for the compact token-budgeted audit packet builder (evidence exclusion, tier budgets, appendix split, verification digest summary, delta/state round handling).
7. Blocks completion when the executable graph, structural checks or push regression tests fail.

This gate still does **not** run project tests, lint, typecheck or build - those commands and their outputs must still be recorded in the handoff. The markdown checklists remain human-readable acceptance criteria. They cannot override a failed automated gate.
