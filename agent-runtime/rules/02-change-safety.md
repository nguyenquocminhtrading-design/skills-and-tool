# 02 - Change Safety & Reversibility (always on)

## Guardrails before running
- Audit, review, research and data inspection are read-only by default.
- Get explicit confirmation in the same message before destructive/irreversible actions (see `00-guardrails.md`).
- Never paste secrets, PII or raw financial data into chat, logs, memory, commits or external services.
- Protected DOAU data directories (`01_raw_drop`, `02_inputs`, `03_audit_check`, `04_reports`, `99_archive`): never edit directly with edit tools. Change them only through the approved pipeline/scripts (`run.py`, report/export scripts) with the existing gates (reconcile, visual quality gate); prefer copies/staging and `--dry-run` flags first. Shell commands touching these paths also trigger host `ask` patterns; that is defense in depth only (relative paths, `cd`, or scripts can bypass path patterns), so this pipeline-only rule and its gates remain mandatory.
- Do not modify files outside the workspace root without explicit permission; back up host config before editing.

## Small, reversible changes
- Work on a dedicated branch per task: `feature/<slug>` or `fix/<slug>`. Do not commit or push directly to `main` without explicit approval.
- Keep diffs minimal and focused; no unrelated refactors.
- Commit in small checkpoints so `git revert` or dropping the branch is always possible.
- Never run blind `git add .` or `git add -A`; stage explicit paths after reviewing `git status` and the staged diff.
- Before risky changes, ensure a clean tree/backup or stash; report how to roll back.
- Never force-push or rewrite shared history.
- Before commit/push, scan the actual staged blobs (not just the working tree), including binary/NUL, UTF-16, `*.env`/`.env*`/`.envrc` filenames and prefixed credential assignments; reject symlinks/gitlinks; run `agent-runtime/tools/tests/push-to-github.tests.ps1` after changing push tooling.
