#!/usr/bin/env python3
"""Convert a PDF file to plain text in cache/<cite_key>.txt."""

import argparse
import shutil
import subprocess
import sys
from pathlib import Path


def extract_with_pymupdf(pdf_path: Path) -> str:
    import fitz  # type: ignore

    doc = fitz.open(pdf_path)
    pages = [f"--- Page {i + 1} ---\n{page.get_text('text')}" for i, page in enumerate(doc)]
    return "\n\n".join(pages)


def extract_with_pdftotext(pdf_path: Path) -> str:
    res = subprocess.run(["pdftotext", str(pdf_path), "-"], capture_output=True, text=True, check=True)
    return res.stdout


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract text from PDF to cache/<cite_key>.txt")
    parser.add_argument("pdf", type=Path, help="Path to source PDF")
    parser.add_argument("cite_key", help="Citation key (used for cache/<cite_key>.txt)")
    parser.add_argument("--cache-dir", type=Path, default=Path("cache"), help="Cache directory")
    args = parser.parse_args()

    if not args.pdf.is_file():
        print(f"Error: PDF not found: {args.pdf}", file=sys.stderr)
        return 1

    text = ""
    try:
        text = extract_with_pymupdf(args.pdf)
    except ImportError:
        if shutil.which("pdftotext"):
            text = extract_with_pdftotext(args.pdf)
        else:
            print("Error: install pymupdf (`pip install pymupdf`) or `pdftotext`.", file=sys.stderr)
            return 1

    args.cache_dir.mkdir(parents=True, exist_ok=True)
    out_path = args.cache_dir / f"{args.cite_key}.txt"
    out_path.write_text(text, encoding="utf-8")
    print(f"Saved {len(text)} chars to {out_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
