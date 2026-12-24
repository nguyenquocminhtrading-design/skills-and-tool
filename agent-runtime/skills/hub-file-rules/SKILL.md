---
name: Hub File Rules
description: Apply the hub file-creation and artifact conventions (when to create vs edit, where files go, naming, UTF-8, no scratch in repo, cleanup) before creating or moving any file; never touch protected financial data paths directly.
---

# Hub File Rules

Rules live in `agent-runtime/rules/11-file-creation.md` and `agent-runtime/rules/12-artifacts.md`; data protection in `02-change-safety.md`.

## Steps

1. Check whether an existing file already owns the responsibility - edit it instead of creating a duplicate.
2. Pick the correct location: source in `src/`, scripts in `scripts/`, deliverables in `output/` or `reports/`, temporary files in `tmp/`.
3. Use kebab-case file names; docs start with H1 title + date (YYYY-MM-DD) + purpose + status.
4. Write UTF-8 (no BOM) with LF and a final newline; use templates from `agent-runtime/templates/` when available.
5. Never overwrite source data; derived outputs go to `output/` or `reports/`. Never edit DOAU protected dirs (`01_raw_drop`, `02_inputs`, `03_audit_check`, `04_reports`, `99_archive`) directly - only via the approved pipeline/scripts with gates; prefer copies/staging and `--dry-run`.
6. Never write secrets/PII/raw financial data into hub files, memory, logs or commits; never create files outside the workspace without explicit permission (back up host config first).
7. Clean up your own temporary files and report created/changed/deleted paths plus verification evidence.
