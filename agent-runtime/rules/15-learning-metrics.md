# 15 - Learning from Defects & Metrics (always on)

## Every escaped bug
1. Add a regression test that fails without the fix.
2. Add one line to the relevant rule, checklist or verification script that prevents recurrence.
3. Log the bug in `agent-memory/projects/<project>/bugs.md` (root cause + prevention) and append the reusable pattern to `learned-patterns.md` when it applies across projects.

## Metrics
Record in `evals/benchmarks/benchmark-log.md` after each task/release:
- escaped bugs fixed after merge;
- tasks requiring rework;
- audit misses (defects missed by the second audit).
Periodically seed 10-20 known bugs (in a scratch copy) to measure audit recall: log seeded, found, missed, and recall %.

## Review
- Recurring FAIL items in the same category -> update the rule/checklist/prompt, not just the code.
- Never hide a missed defect or a failed gate; record it with evidence.
