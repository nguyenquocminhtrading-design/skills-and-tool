# Agent Workflow Checklist (7 Risk-Reduction Principles)

> Run before marking any coding task done. Every PASS must cite evidence (file:line, command output, artifact, ledger/handoff path).
> Score: ✅ Pass | ⚠️ Warning | ❌ Fail (must fix). Done = 0 Fail and <= 2 Warnings.

## 1. Task contract & clarification
- [ ] Contract written before edits: goal, testable acceptance criteria, in/out scope, files allowed/forbidden, commands allowed, data classification.
- [ ] Ambiguities in the description were asked to the user and answered; no guessing.
- [ ] One task/session (no unrelated features bundled); plan updated when scope changed.

## 2. Guardrails before running
- [ ] Audit/review/research/data inspection ran read-only.
- [ ] Destructive/irreversible actions (delete 5+ files, force push, DB migration, production write) had explicit "yes" in the same message.
- [ ] No secrets, PII or raw financial data pasted into chat, memory, logs or commits.
- [ ] DOAU protected paths (`01_raw_drop`, `02_inputs`, `03_audit_check`, `04_reports`, `99_archive`) were not edited directly; changes only via pipeline/scripts with gates and dry-run/staging where applicable.

## 3. Small, reversible changes
- [ ] Work is on a task branch (`feature/...` or `fix/...`); no direct commit/push to `main` without approval.
- [ ] Diff is minimal; small checkpoint commits; rollback (`git revert` / drop branch / data backup) documented.
- [ ] No blind `git add .` or `git add -A`; staged files reviewed explicitly.

## 4. Verification by execution
- [ ] Exact test command + actual output recorded.
- [ ] Lint / typecheck / build / app-or-pipeline run commands + result recorded (or explicit reason not run).
- [ ] Bug fix has a failing test reproduced first, then passing after fix.
- [ ] Edge cases checked: null, empty, boundary, duplicate, wrong type, error path, data mismatch.
- [ ] Data/report changes: if scope/override reclassifies rows, reconcile scoped buckets to scoped totals AND reported summary + override delta; never leave two conflicting totals.
- [ ] Evidence includes `file:line` or artifact path; no "looks fine" without output.

## 5. Independent second audit
- [ ] Risk tier T0/T1/T2 assigned (T2 auto for money, migration, auth/permissions, prod/host config, sensitive data, DOAU protected paths).
- [ ] Audit after changes ran in fresh context with compact packet built by `audit-packet.py` within budget (T0 ≤40KB, T1 ≤100KB, T2 ≤160KB; token estimate = bytes/4).
- [ ] Packet excludes handoff/audit/ledger/benchmark/raw log dumps/prior audit conclusions; reviewer received only contract, diff(+appendix on demand), verification digest, evidence index, previous findings (delta only).
- [ ] Reviewer received only diff, base commit, spec/contract, acceptance criteria, verification digest — not first audit conclusions/implementation narrative.
- [ ] Findings have stable IDs, severity, blocking flag, `file:line`, reproduction/impact, fix; verdict APPROVED / NEEDS_REVISION; output concise (≤ ~1200 tokens).
- [ ] Stop rule followed: default ≤2 rounds (R1 full compact + R2 delta); Low never blocks/starts round; Medium blocks only if AC/security/data integrity, else residual recorded; R3 only new Critical/High or >30% scope/new T2 surface.
- [ ] High-risk (T2) has human sign-off + different model when available; same-model limitation noted if applicable; audit metrics recorded in ledger/handoff.

## 6. Learning from defects & metrics
- [ ] Every escaped/fixed bug has a regression test.
- [ ] One rule/checklist/script line added to prevent recurrence.
- [ ] `bugs.md` / `learned-patterns.md` / `decisions.md` updated where applicable.
- [ ] Metrics recorded in `evals/benchmarks/benchmark-log.md` (escaped bugs, rework, audit misses); seeded-bug recall run periodically.

## 7. Handoff & memory
- [ ] Handoff complete: branch/commits, verification command + output, independent review, rollback, metrics, open issues.
- [ ] Ledger entry written (`agent-runtime/ledger/<date>-<slug>.json`).
- [ ] No unresolved failed gate hidden; blocked items stated with reason.

## Final Score
- Total items: __
- ✅ Pass: __
- ⚠️ Warning: __
- ❌ Fail: __
- **Status**: ✅ READY / ❌ NEEDS WORK
