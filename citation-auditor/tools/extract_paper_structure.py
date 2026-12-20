#!/usr/bin/env python3
"""Extract headings, numbered paragraphs, and table/figure references from a .docx file into paper_structure.json."""

import argparse
import json
import re
import sys
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path

W_NS = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"


def extract_structure(docx_path: Path) -> dict:
    with zipfile.ZipFile(docx_path, "r") as zf:
        if "word/document.xml" not in zf.namelist():
            raise ValueError(f"Invalid .docx file: {docx_path}")
        root = ET.fromstring(zf.read("word/document.xml"))

    sections = []
    paragraphs = []
    figures_tables = []
    current_section = "Front Matter / Unheaded"
    p_counter = 1

    for p_elem in root.iter(f"{W_NS}p"):
        style_elem = p_elem.find(f".//{W_NS}pStyle")
        style_val = style_elem.attrib.get(f"{W_NS}val", "") if style_elem is not None else ""
        text = "".join(t.text for t in p_elem.iter(f"{W_NS}t") if t.text).strip()
        if not text:
            continue

        if style_val.lower().startswith("heading"):
            current_section = text
            sections.append({"style": style_val, "title": text})
            continue

        pid = f"p{p_counter:03d}"
        p_counter += 1
        paragraphs.append({"id": pid, "section": current_section, "text": text})

        if re.match(r"^(Table|Figure|Fig\.|Bảng|Hình)\s+\d+", text, re.IGNORECASE):
            figures_tables.append({"id": pid, "section": current_section, "caption": text})

    return {
        "source_file": str(docx_path),
        "total_sections": len(sections),
        "total_paragraphs": len(paragraphs),
        "sections": sections,
        "figures_tables": figures_tables,
        "paragraphs": paragraphs,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract .docx structure for 4-layer paper auditing")
    parser.add_argument("docx", type=Path, help="Path to .docx manuscript")
    parser.add_argument("-o", "--output", type=Path, default=Path("paper_structure.json"), help="Output JSON path")
    args = parser.parse_args()

    if not args.docx.is_file():
        print(f"Error: file not found: {args.docx}", file=sys.stderr)
        return 1

    data = extract_structure(args.docx)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Extracted {data['total_sections']} sections, {data['total_paragraphs']} paragraphs to {args.output}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
