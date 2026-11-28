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

## Benchmark Log
Track scores over time: `benchmarks/benchmark-log.md`

## Scoring System
Each checklist item is:
- ✅ Pass
- ⚠️ Warning (acceptable but suboptimal)
- ❌ Fail (must fix before shipping)

A task is **done** when: 0 ❌ items, ≤ 2 ⚠️ items per checklist.

## Running Evals
1. Complete implementation
2. Load relevant checklist(s)
3. Go through each item, mark ✅/⚠️/❌
4. Fix all ❌ before claiming done
5. Log final score in benchmark-log.md
