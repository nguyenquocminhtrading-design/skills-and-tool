# Evals — Evaluation Checklists & Benchmarks

## What This Folder Contains
Structured checklists to evaluate AI-generated outputs across key domains.
Run these checklists before marking any task as "done."

## Eval Domains

| Domain | Checklist | Use For |
|--------|-----------|---------|
| Code Quality | `checklists/code-quality.md` | Any generated code |
| UI Design | `checklists/ui-design.md` | Generated UI components, layouts |
| API Design | `checklists/api-design.md` | Generated API specs/routes |
| Performance | `checklists/performance.md` | Frontend + backend performance |
| File & Artifact Hygiene | `checklists/file-hygiene.md` | File creation, naming, encoding, cleanup, evidence |
| Financial Audit | `checklists/financial-audit.md` | Financial data tie-out and audit evidence |

## Benchmark Log
Track scores over time: `benchmarks/benchmark-log.md`

## Scoring System
Each checklist item is:
- ✅ Pass
- ⚠️ Warning (acceptable but suboptimal)
- ❌ Fail (must fix before shipping)

A task is **done** when: 0 ❌ items, ≤ 2 ⚠️ items per checklist.

## Automated Gate

Run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\evals\run-evals.ps1
```

The gate:
1. Runs `verify-hub.ps1` with a nonzero exit on graph or schema failure.
2. Confirms every required checklist exists.
3. Blocks completion when the executable graph is invalid.

The markdown checklists remain human-readable acceptance criteria. They cannot override a failed automated gate.
