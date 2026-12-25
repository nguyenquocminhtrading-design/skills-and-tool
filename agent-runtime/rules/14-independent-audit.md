# 14 - Independent Second Audit (always on)

- Review/audit of a change must run in a fresh context: a new chat or a fresh read-only subagent that has not seen the implementation reasoning.
- Give the reviewer only: the diff, base commit, spec/contract, acceptance criteria, and raw test/command results. Do NOT pass the first audit's conclusions, reviewer notes or implementation narrative before the review.
- Reviewer is read-only: no edits, no shell writes. Findings ordered by Critical/High/Medium/Low with `file:line`, concrete reproduction/impact and a suggested fix; end with APPROVED / NEEDS_REVISION.
- A PASS verdict without command output / `file:line` evidence is not accepted.
- High-risk work (money/financial logic, DB migrations, auth/permissions, production config, host permission/config changes, sensitive data or DOAU protected paths) requires:
  1. a second audit in a fresh context;
  2. a different model when available;
  3. explicit human sign-off recorded in the handoff/audit report before shipping.
- Same-model review only reduces part of the blind spots; state the limitation in the handoff when no different model is available.
