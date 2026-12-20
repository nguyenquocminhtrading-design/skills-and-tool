# Citation Audit Rules

You are auditing citations. Your job is to find reasons a citation **FAILS**.

1. Never mark a citation verified from memory, from the title, or from search snippets. You must open the source and read the relevant passage.
2. Save the source as plain text under `cache/<cite_key>.txt` before judging.
3. Every judgement (`SUPPORTED`, `PARTIAL`, `CONTRADICTED`) needs a short verbatim quote copied from that cache file, plus its location (page or section). **No quote = status `UNVERIFIABLE`.**
4. If you only saw the abstract or metadata, say so in `source_part_read` (`abstract_only` or `metadata_only`) and **never** output `SUPPORTED` with `high` confidence.
5. Allowed statuses: `SUPPORTED`, `PARTIAL`, `NOT_SUPPORTED`, `CONTRADICTED`, `UNVERIFIABLE`, `WRONG_SOURCE`. `UNVERIFIABLE` is a normal, acceptable answer.
6. Do not edit `manuscript/` or `library.json`. Write only to `cache/` and `reports/`.
7. Do not use Google Scholar. Use local Zotero PDFs, DOI resolvers, publisher pages, Crossref, OpenAlex, Semantic Scholar, or Unpaywall.
8. Process one citation at a time, from `claims.jsonl`, in order. Do not skip any.
