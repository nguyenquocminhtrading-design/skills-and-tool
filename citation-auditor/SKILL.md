---
name: verify-citation
description: Audit a single citation claim from claims.jsonl against its source PDF or DOI, save a plain-text snapshot in cache/, and write a strict evidence-backed report in reports/<claim_id>.json.
---

# Verify Citation Skill

For the given `claim_id`:

1. **Read the claim**: Read the claim sentence and its surrounding paragraph from `claims.jsonl`.
2. **Acquire the source**:
   - Prefer the PDF attachment in Zotero storage (read-only) and convert it to plain text using `tools/extract_pdf_text.py` into `cache/<cite_key>.txt`.
   - If no local PDF exists, use the DOI link or URL from `library.json` (via Browser subagent if paywalled/JS-rendered) and save the full extracted text into `cache/<cite_key>.txt`.
3. **Confirm identity**:
   - Verify that title, authors, year, and venue match `library.json`.
   - Check whether the source is a preprint, a correction, or retracted.
4. **Evaluate support**:
   - Find the exact passage in `cache/<cite_key>.txt` that bears on the claim.
   - Check numbers, scope, population, direction of effect, and hedging words (*may / suggests / causes*).
   - Be strict: a related topic is NOT support.
5. **Write report**:
   - Write `reports/<claim_id>.json` with **exactly** this schema:

```json
{
  "claim_id": "c001",
  "cite_key": "smith2021",
  "status": "SUPPORTED",
  "source_url": "https://doi.org/...",
  "retrieved_at": "2026-12-20T10:15:00Z",
  "snapshot_path": "cache/smith2021.txt",
  "source_part_read": "full_text",
  "evidence_quote": "short verbatim sentence from the source",
  "evidence_location": "p. 7, Results",
  "reasoning": "1-3 sentences explaining why the quote supports or fails to support the claim.",
  "confidence": "high"
}
```

Allowed `status` values: `SUPPORTED`, `PARTIAL`, `NOT_SUPPORTED`, `CONTRADICTED`, `UNVERIFIABLE`, `WRONG_SOURCE`.
Allowed `source_part_read` values: `full_text`, `abstract_only`, `metadata_only`, `none`.
Allowed `confidence` values: `high`, `medium`, `low`.
