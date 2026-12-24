---
name: audit-paper
description: 4-Layer Research Paper Audit (Structure & Flow, Argument Coherence, Citation Verification, Academic Style & Consistency) producing paper_audit_report.md.
---

# 4-Layer Research Paper Audit

Before auditing, run `python tools/extract_paper_structure.py manuscript/<file>.docx -o paper_structure.json` so every section, paragraph ID (`p001`, `p002`...), and figure/table caption is grounded in exact text.

## Audit Hierarchy (Execute in Order)

### Layer 1: Structure & Flow (IMRaD)
- Check `sections` in `paper_structure.json`: Does the paper follow a logical IMRaD progression (Abstract $\rightarrow$ Introduction $\rightarrow$ Methods $\rightarrow$ Results $\rightarrow$ Discussion $\rightarrow$ Conclusion)?
- Check paragraph transitions: Flag abrupt topic jumps, missing signposting, or Methods/Results leaked into the wrong section.

### Layer 2: Argument & Claim Coherence
- Trace the core thread: **Research Gap $\rightarrow$ Research Question / Hypothesis $\rightarrow$ Evidence (Results) $\rightarrow$ Conclusion**.
- Flag unsupported leaps, conclusions that overclaim beyond the Results, or Research Questions left unanswered.

### Layer 3: Citation & Evidence (Strict Verification — Default: `paper-qa`)
- Use **`paper-qa`** (`../paper-qa`) as the default engine for RCS (Re-ranking & Contextual Summarization), citation grounding, and cross-paper contradiction detection.
- Run the `verify-citation` skill on `claims.jsonl` and verify every verbatim quote deterministically with `python tools/validate_report.py`.
- Summarize any `NOT_SUPPORTED`, `CONTRADICTED`, `UNVERIFIABLE`, or `WRONG_SOURCE` items.

### Layer 4: Academic Style, Consistency & Formatting
- Check terminology consistency (e.g., same concept called two different names).
- Check hedging & tone (appropriate academic caution: *suggests / indicates* vs overclaiming *proves*).
- Check `figures_tables`: Ensure every Table/Figure caption is referenced in the body text and numbering is sequential.

## Output: `reports/paper_audit_report.md`
Write the final report to `reports/paper_audit_report.md` with:
1. **Executive Summary & Layer Scores** (Pass / Needs Revision / Critical Issues for each of the 4 layers).
2. **Layer-by-Layer Findings** citing exact `paragraph_id` (e.g., `[p014]`) and short verbatim quotes from `paper_structure.json`, plus concrete rewrite suggestions.
