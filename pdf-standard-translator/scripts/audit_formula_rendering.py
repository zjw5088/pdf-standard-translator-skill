#!/usr/bin/env python3
import argparse
import re
import sys
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
if hasattr(sys.stderr, "reconfigure"):
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")

PATTERNS = [
    ("eq_tag", re.compile(r"<\s*/?\s*eq\b", re.I), "Raw <eq> tag remains."),
    ("dollar_math", re.compile(r"(?<!\\)\$(?!\s)(?:(?!\n\n).)+?(?<!\\)\$", re.S), "Dollar-delimited TeX may not render in final PDF."),
    ("latex_command", re.compile(r"\\(?:mathrm|mathcal|frac|sqrt|iint|sum|int|left|right|begin|end)\b"), "Raw LaTeX command remains."),
    ("spaced_subsup", re.compile(r"[_^]\s+\{"), "Subscript/superscript has a space before braces."),
    ("raw_exponent_unit", re.compile(r"\{3\}\s*/\s*h|m\^\{?3\}?|m\s*\^\s*3", re.I), "Unit exponent should render as m³/h or HTML <sup>."),
    ("common_raw_symbol", re.compile(r"\b[DGHLQ]_\{[^}]+\}|\b[DGHLQ]_\s+\{[^}]+\}"), "Common engineering variable still uses raw TeX subscript."),
    ("flash_placeholder", re.compile(r"\b(?:formula|table|image)\s*placeholder\b|<!--\s*(?:formula|table|image)", re.I), "Possible Flash Extract placeholder remains."),
]


def line_col(text: str, offset: int) -> tuple[int, int]:
    line = text.count("\n", 0, offset) + 1
    last_newline = text.rfind("\n", 0, offset)
    col = offset + 1 if last_newline < 0 else offset - last_newline
    return line, col


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit Markdown/HTML for formula rendering risks before PDF conversion.")
    parser.add_argument("paths", nargs="+", help="Markdown or HTML files to scan")
    parser.add_argument("--warn-only", action="store_true", help="Always exit 0")
    parser.add_argument("--max-per-pattern", type=int, default=20)
    args = parser.parse_args()

    total = 0
    for raw in args.paths:
        path = Path(raw)
        if not path.exists():
            print(f"[missing] {path}")
            total += 1
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        print(f"\n== {path} ==")
        file_hits = 0
        for name, pattern, message in PATTERNS:
            matches = list(pattern.finditer(text))
            if not matches:
                continue
            file_hits += len(matches)
            total += len(matches)
            print(f"[{name}] {len(matches)} hit(s): {message}")
            for match in matches[: args.max_per_pattern]:
                line, col = line_col(text, match.start())
                snippet = " ".join(match.group(0).split())
                if len(snippet) > 120:
                    snippet = snippet[:117] + "..."
                print(f"  {line}:{col}: {snippet}")
            if len(matches) > args.max_per_pattern:
                print(f"  ... {len(matches) - args.max_per_pattern} more")
        if file_hits == 0:
            print("No formula-rendering risk patterns found.")

    if total:
        print(f"\nFound {total} potential rendering issue(s). Fix and rerun before final PDF.")
        return 0 if args.warn_only else 1
    print("\nFormula audit passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
