#!/usr/bin/env python3
"""Extract Zotero citations and surrounding sentences/paragraphs from a .docx file into claims.jsonl."""

import argparse
import json
import re
import sys
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path

W_NS = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
ZOTERO_PREFIX = "ADDIN ZOTERO_ITEM CSL_CITATION"


def extract_paragraphs_from_docx(docx_path: Path) -> list[dict]:
    """Return list of paragraphs with their full text and embedded Zotero citation JSONs."""
    with zipfile.ZipFile(docx_path, "r") as zf:
        if "word/document.xml" not in zf.namelist():
            raise ValueError(f"Invalid .docx file (missing word/document.xml): {docx_path}")
        xml_bytes = zf.read("word/document.xml")

    root = ET.fromstring(xml_bytes)
    paragraphs = []

    for p_elem in root.iter(f"{W_NS}p"):
        text_parts: list[str] = []
        instr_buffer: list[str] = []
        in_field = False
        zotero_items: list[dict] = []

        for elem in p_elem.iter():
            tag = elem.tag
            if tag == f"{W_NS}fldChar":
                fld_type = elem.attrib.get(f"{W_NS}fldCharType", "")
                if fld_type == "begin":
                    in_field = True
                    instr_buffer = []
                elif fld_type == "separate":
                    in_field = False
                    instr_text = "".join(instr_buffer).strip()
                    if instr_text.startswith(ZOTERO_PREFIX):
                        raw_json = instr_text[len(ZOTERO_PREFIX) :].strip()
                        try:
                            data = json.loads(raw_json)
                            zotero_items.append(data)
                        except json.JSONDecodeError:
                            pass
                elif fld_type == "end":
                    in_field = False
            elif tag == f"{W_NS}instrText" and in_field:
                if elem.text:
                    instr_buffer.append(elem.text)
            elif tag == f"{W_NS}t":
                if elem.text:
                    text_parts.append(elem.text)

        full_text = "".join(text_parts).strip()
        if full_text or zotero_items:
            paragraphs.append({"text": full_text, "zotero_items": zotero_items})

    return paragraphs


def extract_cite_keys(zotero_data: dict) -> list[str]:
    """Extract cite_keys or item IDs from a Zotero CSL_CITATION JSON object."""
    keys = []
    for item in zotero_data.get("citationItems", []):
        item_data = item.get("itemData", {})
        key = item_data.get("id") or item.get("id") or item_data.get("citation-key")
        if key:
            keys.append(str(key))
    return keys


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract Zotero citations from .docx to claims.jsonl")
    parser.add_argument("docx", type=Path, help="Path to the .docx manuscript")
    parser.add_argument("-o", "--output", type=Path, default=Path("claims.jsonl"), help="Output JSONL path")
    args = parser.parse_args()

    if not args.docx.is_file():
        print(f"Error: file not found: {args.docx}", file=sys.stderr)
        return 1

    paragraphs = extract_paragraphs_from_docx(args.docx)
    claims = []
    counter = 1

    for para in paragraphs:
        p_text = para["text"]
        for z_data in para["zotero_items"]:
            for cite_key in extract_cite_keys(z_data):
                claims.append(
                    {
                        "claim_id": f"c{counter:03d}",
                        "cite_key": cite_key,
                        "sentence": p_text,
                        "paragraph": p_text,
                    }
                )
                counter += 1

        # Fallback: also support [@citekey] if present in plain text
        for match in re.finditer(r"\[@([A-Za-z0-9_:-]+)\]", p_text):
            claims.append(
                {
                    "claim_id": f"c{counter:03d}",
                    "cite_key": match.group(1),
                    "sentence": p_text,
                    "paragraph": p_text,
                }
            )
            counter += 1

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", encoding="utf-8") as f:
        for c in claims:
            f.write(json.dumps(c, ensure_ascii=False) + "\n")

    print(f"Extracted {len(claims)} claims to {args.output}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
