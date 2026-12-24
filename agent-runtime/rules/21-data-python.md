# 21 — Python & Data / Finance Rules

## Python environment
- Prefer installing packages into the global/system Python (`python -m pip install ...`), not per-project `.venv`, unless the user asks otherwise.
- Pin versions in `requirements.txt` for deliverables.
- Run scripts with explicit paths; check output path and schema before running.

## Data & numbers
- Never use binary floats for money. Use `Decimal` or integer minor units.
- Define rounding (display vs stored) and unit (VND / triệu / tỷ) explicitly in the output.
- Never hardcode results; every number must trace to a source file/sheet/cell or URL.
- Validate types, empty/null, duplicates and boundaries before processing; surface errors clearly (no silent fallback).
- Do not use lossy compression/summarization on financial or audit data.
- No PII or secrets in logs, outputs, reports or memory files.
- Write derived outputs to `output/` or `reports/`; never overwrite source data.

## Data audits
- Source manifest with SHA-256 snapshot before processing.
- Checklist: `evals/checklists/financial-audit.md`; report: `evals/templates/audit-report.md`.
- Evidence required for every PASS (source location + command/result).
