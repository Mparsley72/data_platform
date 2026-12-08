#!/usr/bin/env python3
"""Conservative guard for literal physical relations in dbt SQL.

This first version intentionally reports only relation references with at least
two qualified identifier components. It ignores Jinja expressions, CTE names,
comments, and single-quoted strings. Expand the grammar only with tests.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

RELATION_KEYWORDS = re.compile(
    r"\b(?:from|join|into|update|using)\s+"
    r"((?:[A-Za-z_][\w$]*|\"(?:[^\"]|\"\")+\")"
    r"(?:\s*\.\s*(?:[A-Za-z_][\w$]*|\"(?:[^\"]|\"\")+\")){1,3})",
    re.IGNORECASE,
)
CTE_PATTERN = re.compile(
    r"(?:\bwith\b|,)\s*(?:recursive\s+)?"
    r"([A-Za-z_][\w$]*)\s+as\s*\(",
    re.IGNORECASE,
)


def mask_comments_and_strings(sql: str) -> str:
    """Replace comments and single-quoted literals with spaces, preserving lines."""
    out = list(sql)
    i = 0
    state = "code"
    while i < len(sql):
        ch = sql[i]
        nxt = sql[i + 1] if i + 1 < len(sql) else ""
        if state == "code":
            if ch == "-" and nxt == "-":
                out[i] = out[i + 1] = " "
                i += 2
                state = "line_comment"
                continue
            if ch == "/" and nxt == "*":
                out[i] = out[i + 1] = " "
                i += 2
                state = "block_comment"
                continue
            if ch == "'":
                out[i] = " "
                state = "single_quote"
                i += 1
                continue
        elif state == "line_comment":
            if ch == "\n":
                state = "code"
            else:
                out[i] = " "
        elif state == "block_comment":
            if ch == "*" and nxt == "/":
                out[i] = out[i + 1] = " "
                i += 2
                state = "code"
                continue
            if ch != "\n":
                out[i] = " "
        elif state == "single_quote":
            if ch == "'" and nxt == "'":
                out[i] = out[i + 1] = " "
                i += 2
                continue
            if ch == "'":
                out[i] = " "
                state = "code"
            elif ch != "\n":
                out[i] = " "
        i += 1
    return "".join(out)


def find_hard_coded_relations(sql: str) -> list[tuple[int, str]]:
    masked = mask_comments_and_strings(sql)
    ctes = {m.group(1).lower() for m in CTE_PATTERN.finditer(masked)}
    findings = []
    for match in RELATION_KEYWORDS.finditer(masked):
        relation = re.sub(r"\s+", "", match.group(1))
        first_part = relation.split(".", 1)[0].strip('"').lower()
        if first_part in ctes:
            continue
        line = masked.count("\n", 0, match.start(1)) + 1
        findings.append((line, relation))
    return findings


def scan(paths: list[Path]) -> int:
    failures = 0
    for root in paths:
        sql_files = [root] if root.is_file() else sorted(root.rglob("*.sql"))
        for path in sql_files:
            try:
                content = path.read_text(encoding="utf-8")
            except OSError as exc:
                print(f"ERROR {path}: {exc}", file=sys.stderr)
                failures += 1
                continue
            for line, relation in find_hard_coded_relations(content):
                print(f"{path}:{line}: hard-coded qualified relation: {relation}")
                failures += 1
    if failures:
        print(f"Found {failures} prohibited relation reference(s).")
    else:
        print("No hard-coded qualified relation references found.")
    return 1 if failures else 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("paths", nargs="+", type=Path)
    args = parser.parse_args()
    return scan(args.paths)


if __name__ == "__main__":
    raise SystemExit(main())
