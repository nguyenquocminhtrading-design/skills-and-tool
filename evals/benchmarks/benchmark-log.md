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
| 2026-12-24 | skills-and-tool | Guardrail hardening (7 principles) | 0 | Yes - 2 independent audit rounds returned NEEDS_REVISION; fixes + tests applied after each | Round 1 missed defects later found in round 2: 2 Critical (binary skip; staged-blob/symlink), 2 High (credential/env prefix; design-review high-risk signoff), plus Medium/Low (YAML validator, committed tests, contract outputs, agent_checklist consumer, gitlink regex) | rules 01/02/13/14/15, 5 workflow YAMLs, plan/handoff templates, push_to_github.ps1, push-to-github.tests.ps1, validate_workflows.py, run-evals.ps1, hub-doctor.ps1, .gitignore | Clarify gate exercised before plan: 4 questions asked + answered; runtime edit-deny PASS on temp DOAU-like path with space; shell ask runtime pending; same-model reviewer limitation noted; human sign-off recorded; branch not merged/pushed |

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
