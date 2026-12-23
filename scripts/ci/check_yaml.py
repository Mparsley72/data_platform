#!/usr/bin/env python3
"""Parse repository YAML files and report syntax errors with file locations."""

from pathlib import Path
import sys

import yaml


ROOT = Path(__file__).resolve().parents[2]
SEARCH_ROOTS = (ROOT / "analytics", ROOT / "terraform", ROOT / ".github")


def main() -> int:
    files = sorted(
        path
        for search_root in SEARCH_ROOTS
        if search_root.exists()
        for path in search_root.rglob("*")
        if path.is_file() and path.suffix.lower() in {".yml", ".yaml"}
    )
    failures = 0

    for path in files:
        try:
            with path.open(encoding="utf-8") as stream:
                yaml.safe_load(stream)
        except yaml.YAMLError as exc:
            mark = getattr(exc, "problem_mark", None)
            location = f":{mark.line + 1}:{mark.column + 1}" if mark else ""
            print(f"YAML ERROR {path.relative_to(ROOT)}{location}: {exc}")
            failures += 1

    if failures:
        print(f"YAML validation failed: {failures} file(s) contain syntax errors.")
        return 1

    print(f"YAML validation passed: {len(files)} file(s) parsed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
