#!/usr/bin/env python3
"""Check library.json entries against Crossref API for DOI validity, metadata match, and retractions."""

import argparse
import json
import sys
import urllib.error
import urllib.request
from pathlib import Path


def fetch_crossref(doi: str) -> dict | None:
    url = f"https://api.crossref.org/works/{doi}"
    req = urllib.request.Request(url, headers={"User-Agent": "CitationAuditor/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            return json.loads(resp.read().decode("utf-8")).get("message", {})
    except (urllib.error.URLError, TimeoutError, json.JSONDecodeError):
        return None


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify library.json metadata against Crossref")
    parser.add_argument("library", type=Path, nargs="?", default=Path("library.json"), help="Path to library.json")
    args = parser.parse_args()

    if not args.library.is_file():
        print(f"Error: {args.library} not found", file=sys.stderr)
        return 1

    items = json.loads(args.library.read_text(encoding="utf-8"))
    issues = 0

    for item in items:
        cite_key = item.get("id") or item.get("citation-key") or "unknown"
        doi = item.get("DOI")
        if not doi:
            print(f"WARN {cite_key}: no DOI in library.json")
            continue

        cr = fetch_crossref(doi)
        if not cr:
            print(f"FAIL {cite_key}: DOI {doi} failed to resolve on Crossref")
            issues += 1
            continue

        # Check retraction / update notices
        updates = cr.get("update-to", [])
        for u in updates:
            if "retract" in str(u.get("type", "")).lower():
                print(f"FAIL {cite_key}: RETRACTED ({doi})")
                issues += 1

        # Check year
        lib_year = None
        issued = item.get("issued", {}).get("date-parts", [[]])
        if issued and issued[0]:
            lib_year = issued[0][0]
        cr_issued = cr.get("issued", {}).get("date-parts", [[]])
        cr_year = cr_issued[0][0] if cr_issued and cr_issued[0] else None

        if lib_year and cr_year and int(lib_year) != int(cr_year):
            print(f"WARN {cite_key}: year mismatch (library={lib_year}, crossref={cr_year})")
            issues += 1

    print(f"Checked {len(items)} items, {issues} issues found.")
    return 1 if issues else 0


if __name__ == "__main__":
    sys.exit(main())
