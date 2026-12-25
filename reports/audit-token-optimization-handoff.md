# Handoff — Audit token optimization (compact packet / delta / stop rule)

> **Date:** 2026-12-25 | **Task:** Audit token optimization per approved plan | **Route:** `feature_build_end_to_end`
> **Branch:** `feature/audit-token-optimization` | **Base commit:** `feb6305` | **Status:** implemented + compact-audit pilot passed on branch; merge/push pending user
> **Risk tier:** T1 for implementation (tooling/docs/rules + host command/agent docs, no permission change); host config files backed up before edit
> **Plan:** `AUDIT_TOKEN_OPTIMIZATION_PLAN.md` (recommended options chosen by user: "chạy theo recommend")

## 1. Summary

- Added `agent-runtime/tools/audit-packet.py`: builds compact token-budgeted audit packets (risk tiers T0/T1/T2; prompt-byte budgets 40/100/160KB; token estimate bytes/4; automatic exclusion of handoff/audit/ledger json/benchmark/plan/raw log dumps; diff split to `diff-appendix-*`; verification digest + evidence files kept under `evidence/` for on-demand reading; `audit-state.json` + `previous-findings.md` delta rounds; UTF-8-safe capping; fail-loud state validation).
- Added `evals/test_audit_packet.py` (6 unit tests) covering evidence exclusion/ledger README inclusion, digest/finding summary, appendix split/budget, delta/state round, invalid/missing state fail, tier budgets/contract truncation.
- Updated rules/templates/checklist/ledger/docs: rule 14 token-budget tiers + stop rule + reviewer output cap (≤1200 tokens); plan template risk tier + AC IDs; handoff audit efficiency fields; ledger schema; agent-workflow checklist; READMEs.
- Host config (backed up): `/hub-review` now defaults to compact token-budgeted packet workflow and `/hub-review-deep` holds deep/parallel-panel protocol; `hub-reviewer` supports compact schema/cap while preserving deep/shard mode.
- Pilot replay + new-task compact audits measured major reduction and preserved detection quality.

## 2. Pilot metrics (raw)

| Item | Baseline | New compact packet | Reduction |
|---|---|---|---|
| Guardrail replay (T2): round-8 sanitized bundle | 362,000 bytes / ~90,500–110,000 tokens | prompt **130,390 bytes / 32,598 tokens** (full diff 189,107 bytes; 36 included, 4 excluded; 1 appendix on-demand). Note: pilot replay built before R1-H1 fix, so excluded 4 included `agent-runtime/ledger/README.md`; after fix ledger README is included (pattern now `agent-runtime/ledger/*.json`). | **~64% bytes/tokens** |
| New task (this task, T1): R1 packet | old style ~>100KB | **66,591 bytes / 16,648 tokens** (14 included, 2 excluded: plan + ledger json; 0 appendix) | large |
| New task R2 delta (only 3 files after batch fix) | old full re-audit ~full packet | **19,080 bytes / 4,770 tokens** (round 2; `previous-findings.md` included) | tiny |
| New task pilot total input (R1+R2) | 2 full old rounds ~>180k tokens | **~21.4k tokens** | **~88%** |

Token estimate = bytes/4 (conservative proxy per plan). Replay T2 and new-task T1 packets within budget (`budget_ok=true`).

## 3. Compact audit pilot result (real reviewer, fresh context, packet-only)

- **R1** on `pilot-newtask-r1` (66,591B / 16,648 tokens): verdict **NEEDS_REVISION** (output compact ~350 tokens):
  - `R1-H1` High blocking: `agent-runtime/ledger/*` excluded ledger `README.md` (AC doc unauditable).
  - `R1-M1` Medium blocking: verification digest lacked commands/verify-hub/hub-doctor outputs, backup/signoff evidence, warnings explanation.
  - `R1-M2` Medium blocking: `--state` loaded after cleanup; missing/invalid/oversized state silently ignored -> possible delta round with no previous findings.
  - `R1-L1` Low grouped: bare python call, UTF-8 byte slicing, dead mapping loop/regex/stale field/rename stats.
- **Fixes** commit `69acb67` + `5e82db2` (ledger README included while ledger JSON excluded; state validation before cleanup + UTF-8 BOM accepted + tests; UTF-8-safe caps; digest commands/notes/backup/signoff keywords; `--no-renames`; run-evals resolved python; removed dead/stale logic).
- **R2 delta** on `pilot-newtask-r2` (19,080B / 4,770 tokens; delta diff 3 files + previous findings + updated verification): verdict **APPROVED**, no remaining/regressed findings; evidence limit noted `run-evals.ps1:160` code-reviewed only (now executed and passing separately; see verification).
- Same-model limitation: yes (reviewer DeepSeek V4.1 Flash 1214; implementer model not recorded in packet; high-risk different-model audit remains recommended when available).

## 4. Verification evidence

| Command / check | Result |
|---|---|
| `python evals/validate_workflows.py` | exit 0 — Workflow structural validation OK (5 files) |
| `python evals/test_audit_packet.py` | exit 0 — Ran 6 tests OK |
| `powershell -File verify-hub.ps1` | exit 0 — Hub graph validation complete |
| `powershell -File agent-runtime/tools/hub-doctor.ps1` | exit 0 — failed=0 warnings=2 (wildcard edit allow runtime note; vjc-corporate-fin missing workspace pre-existing) |
| `powershell -File evals/run-evals.ps1` | exit 0 — 124 PASS / 0 FAIL (includes workflow structural validation, audit-packet unit tests, push script regression tests) |
| Pilot replay build | `[PASS] packet=... tier=T2 round=1 prompt_bytes=130390 token_estimate=32598 budget=163840 ...` |
| Pilot newtask R1 build | `[PASS] ... tier=T1 round=1 prompt_bytes=66591 token_estimate=16648 budget=102400 ...` |
| Pilot newtask R2 build | `[PASS] ... tier=T1 round=2 prompt_bytes=19080 token_estimate=4770 ...` |

Host config backup: `C:/Users/Acer/AppData/Local/Temp/opencode/audit-opt-backup-20261225-111511` (`hub-review.md`, `hub-reviewer.md` original copies; `hub-review-deep.md` new).
Human sign-off: user `"chạy theo recommend"` 2026-12-25 (implementation approval including host command/agent docs; merge/push not explicitly requested for this branch).

## 5. Residuals / known limits

- Reviewer is same model; no different model available; record same-model limitation.
- Packet token estimate is bytes/4 proxy, not exact host tokenizer count.
- Pilot only one replay + one new task; review quality at scale should be monitored with seeded-bug recall/esp volume.
- Host shell-ask runtime still needs one manual UI smoke test (pre-existing from guardrail task); edit-deny runtime probes passed.
- Deep/parallel-panel mode retained in `/hub-review-deep`; concurrent parallel-review-panel host protocol text remains owned by that task (we preserved panel logic there; rule 14 panel trigger reconciliation not part of this token plan).
- `audit-packet.py` is Python 3 stdlib (no new package); requires `git` available.
- `audit-state.json` findings/residuals are updated by orchestrator/handoff (tool persists packet state/round; no automated parser of reviewer output yet).
- `evals/run-evals.ps1` now runs packet unit tests; execution time slightly increases (~8s).
- Branch not merged/pushed yet (main remains `feb6305` pushed); merge/push requires user instruction.

## 6. Handoff / next steps

1. If satisfied, merge `feature/audit-token-optimization` into `main` and push `origin/main` (same safe git flow as previous task).
2. Optionally run a seeded-bug recall pilot on a scratch copy to quantify detection retention against full-review baseline.
3. In future tasks, record audit metrics in ledger/handoff: tier, packet_bytes/token_estimate, rounds, finding IDs/status, stop reason; default max 2 rounds and Low non-blocking.
4. Keep `/hub-review-deep` for incidents/high-risk panel needs; don't use on routine tasks.
