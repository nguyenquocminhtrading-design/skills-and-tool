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

## Token-budgeted audit (default) and stop rule
- Risk tier: **T0** trivial/docs-only (no logic/config/permissions, <= ~20 changed lines); **T1** normal code; **T2** high-risk auto when touching money/financial logic, DB migration, auth/permissions, production/host config, sensitive data or DOAU protected paths.
- Packet budgets (estimated tokens = bytes/4): T0 <= 40KB (~10k tokens), T1 <= 100KB (~25k), T2 <= 160KB (~40k). Build packets with `agent-runtime/tools/audit-packet.py build`; prompt files only: contract (<=4KB), reviewer-prompt, diff.patch (split to diff-appendix-* on demand), diff-index, verification.digest (summaries/counts, raw logs under evidence/), evidence-index, previous-findings (delta only), manifest.
- **Never include** handoff/audit reports, ledgers, benchmark logs, raw log dumps, plan narratives or prior audit conclusions in the reviewer diff/packet (`audit-packet.py` excludes them by default).
- **Stop rule:** default max **2 rounds** — R1 full compact packet, fix Critical/High (and blocking Medium) in one batch, R2 delta only (`--delta-from <r1_head> --state <r1>/audit-state.json` with prior finding IDs/statuses). R3 only for new Critical/High or >30% scope change/new T2 surface.
- Severity gates: Low never blocks and never starts a new round (log backlog); Medium blocks only if it affects acceptance criteria, security or data integrity, otherwise record residual + human sign-off.
- Reviewer output: concise schema only (Verdict, findings with stable ID `R<round>-<sev><n>`, severity, blocking yes/no, `file:line`, issue, fix; evidence limits; same-model note), <= ~1200 tokens. Do not restate diff/raw logs or write narrative.
- Record in ledger/handoff: tier, packet bytes + token estimate, rounds, finding IDs/statuses, accepted residuals, stop reason. Keep `/hub-review-deep` for explicit deep/diagnostic/parallel-panel audits (not default).
