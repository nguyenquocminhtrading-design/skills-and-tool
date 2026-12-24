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
3. Checks guardrail invariants statically: new rules/templates exist, contract/independent-review/human-signoff gates are present in workflows, `push_to_github.ps1` has no blind `git add -A`/`git add .`, `.gitignore` blocks secrets + DOAU data.
4. Blocks completion when the executable graph or static guardrail checks fail.

This gate is a **hub static check only**. It never runs project tests, lint, typecheck or build - those commands and their outputs must still be recorded in the handoff. The markdown checklists remain human-readable acceptance criteria. They cannot override a failed automated gate.
