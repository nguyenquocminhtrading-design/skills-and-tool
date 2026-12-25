# Benchmark Log

> Track evaluation scores and defect/audit metrics over time.
> Format: Date | Project | Task | Checklist | Score | Notes

## Checklist Log

| Date | Project | Task | Checklist | Pass | Warn | Fail | Notes |
|------|---------|------|-----------|------|------|------|-------|
| — | — | — | — | — | — | — | *Add entries here* |

## Quality Metrics (after each task/release)

| Date | Project | Task | Escaped bugs (post-merge) | Rework needed (Y/N) | Audit misses | Rule/checklist/script updated | Notes |
|------|---------|------|---------------------------|---------------------|--------------|-------------------------------|-------|
| 2026-12-24 → 2026-12-25 | skills-and-tool | Guardrail hardening (7 principles) | 0 | Yes - 6 independent audit rounds returned NEEDS_REVISION; fixes + regression tests applied after each | Round 1 missed round 2 defects (2 Critical, 2 High, Medium/Low); Round 2 missed round 3 defects (1 High, 4 Medium, 4 Low); Round 3 missed round 4 defects (1 High, 2 Medium, 5 Low); Round 4 missed round 5 defects (1 High, 3 Medium, 6 Low); Round 5 missed round 6 defects (3 Medium, 6 Low: SSH email regex backtracking, evidence mismatch, bundle contamination, operator/blocker/dry-run nits) | rules 01/02/13/14/15, 5 workflow YAMLs, templates, push_to_github.ps1, push-to-github.tests.ps1 (84 ok/0 fail/1 skip), validate_workflows.py, run-evals.ps1, hub-doctor.ps1, .gitignore, README | Clarify gate exercised (4 questions); runtime edit-deny PASS; junction/symlink-mode/gitlink/origin/pushurl/pushInsteadOf/HTTP reset/dataflow/dry-run exit tests; self-scan clean; shell-ask runtime pending; same-model reviewer limitation; human implementation sign-off recorded; branch not merged/pushed |
| 2026-12-25 | DOAU | Workflow hardening P0–P2 (high-risk: yes) | 0 | Yes - 2 audit rework rounds (atomic promote/failed-run archive; post-promote manifest ordering) | 0 missed in final re-review (round 1 flagged findings fixed; same-model limitation noted) | checklist aging reconcile invariant; bugs.md BUG-005/006; project memory/ledger | Branch `fix/workflow-pipeline-hardening` commits `ae1f0f9`→`1c35ea9`→`0260414`; 38 tests passed; pipeline Exco PASS 13 slides; final review APPROVED; human sign-off pending; no data index/history changes |
| 2026-12-25 | skills-and-tool | Audit token optimization (tiers/packet/delta) | 0 | Yes - pilot R1 NEEDS_REVISION (1 High + 2 Medium blocking + Low), fixed in batch, R2 delta APPROVED | 0 remaining in R2 | rules 14, plan/handoff templates, ledger README, checklist, audit-packet.py, test_audit_packet.py, run-evals, hub-doctor, verify-hub, docs, host hub-review/deep/hub-reviewer | Replay guardrail T2 130KB/32.6k tokens vs baseline 362KB/90.5-110k (~64% reduction); new task T1 66.6KB/16.6k + delta R2 19KB/4.8k; R2 APPROVED; same-model limitation; branch feature/audit-token-optimization not merged/pushed |

- **Escaped bugs after merge**: bugs found after merge that a gate/audit missed (include bug ID).
- **Rework needed**: task had to be redone or reopened after handoff.
- **Audit misses**: defects the independent second audit failed to detect; add one prevention line per miss.

## Seeded-Bug Audit Recall (periodic)

| Date | Project/Task | Bugs seeded | Found by audit | Missed | Recall % | Notes |
|------|--------------|-------------|----------------|--------|----------|-------|
| — | — | 10-20 | — | — | — | *Run in a scratch copy; never seed bugs in real data* |

How to run: in a **scratch copy** (never production/source data), seed 10-20 known defects from `bugs.md`/past audits; run the independent audit blind (reviewer does not know which bugs were seeded or the count); compare found/missed; log recall % and add prevention lines for misses.

## How to Add an Entry
After completing an eval checklist or a task:
1. Note the date and project/task.
2. Note which checklist(s) were used and count ✅/⚠️/❌.
3. Record metric rows (escaped bugs, rework, audit misses) and which rule/checklist/script line was updated.
4. Run the seeded-bug recall exercise periodically and add a row.

## Trend Analysis
If you see ❌ items recurring in the same category across projects, it indicates a systematic issue to fix in:
- Prompt templates (if AI keeps making the same mistake)
- Rules/AGENTS.md (if a constraint needs to be added)
- Checklist (if a new item needs adding)
- Verification script / host permission (if a rule is not enforced automatically)
