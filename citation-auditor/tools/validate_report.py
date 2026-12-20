#!/usr/bin/env python3
"""Validate that every claim in claims.jsonl has a report and its evidence_quote exists verbatim in cache/."""

import glob
import json
import pathlib
import re
import sys
import unicodedata


def norm(s: str) -> str:
    s = unicodedata.normalize("NFKC", s).lower()
    return re.sub(r"\s+", " ", s).strip()


def main() -> int:
    claims_path = pathlib.Path("claims.jsonl")
    if not claims_path.is_file():
        print("Error: claims.jsonl not found", file=sys.stderr)
        return 1

    claims = {json.loads(line)["claim_id"] for line in claims_path.read_text(encoding="utf-8").splitlines() if line.strip()}
    reports = [json.loads(pathlib.Path(p).read_text(encoding="utf-8")) for p in glob.glob("reports/*.json")]
    done = {r["claim_id"] for r in reports}

    bad = [(c, "chưa có báo cáo") for c in sorted(claims - done)]
    for r in reports:
        if r.get("status") in ("SUPPORTED", "PARTIAL", "CONTRADICTED"):
            snap = pathlib.Path(r.get("snapshot_path", ""))
            if not snap.is_file():
                bad.append((r["claim_id"], "không có bản chụp nguồn"))
                continue
            text = norm(snap.read_text(encoding="utf-8", errors="ignore"))
            quote = norm(r.get("evidence_quote") or "")
            if not quote or quote not in text:
                bad.append((r["claim_id"], "trích dẫn không có trong bản chụp"))

    for cid, why in bad:
        print(f"FAIL {cid}: {why}")
    print(f"{len(claims)} claim, {len(done)} có báo cáo, {len(bad)} lỗi")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
