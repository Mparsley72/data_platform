#!/usr/bin/env python3
"""Enforce the naming, placement, and properties-file rules from ADR-003.

Checks that every model:
- uses a prefix that is allowed in its layer directory;
- has a colocated properties file with the same basename;
- is the only model that properties file describes, and has a description.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import yaml

# Directory relative to models/ -> allowed prefixes. The longest match wins.
LAYER_PREFIXES: dict[str, tuple[str, ...]] = {
    "staging": ("stg_",),
    "intermediate": ("tr_", "ref_", "map_"),
    "curated/dimensions": ("dim_",),
    "curated/facts": ("fct_",),
    "curated/obt": ("obt_",),
    "marts": ("mart_", "semantic_"),
}
# Integration models are named for their destination: <destination>__<contract>.
INTEGRATIONS = "integrations"


def allowed_prefixes(relative_dir: str) -> tuple[str, ...] | None:
    parts = relative_dir.split("/")
    if parts[0] == INTEGRATIONS and len(parts) > 1:
        return (f"{parts[1]}__",)
    if parts[0] == "staging" and len(parts) > 1:
        return (f"stg_{parts[1]}__",)
    for depth in range(len(parts), 0, -1):
        prefixes = LAYER_PREFIXES.get("/".join(parts[:depth]))
        if prefixes:
            return prefixes
    return None


def check_model(sql_path: Path, models_root: Path) -> list[str]:
    problems = []
    name = sql_path.stem
    relative_dir = sql_path.parent.relative_to(models_root).as_posix()

    prefixes = allowed_prefixes(relative_dir)
    if prefixes is None:
        problems.append(f"'{relative_dir}' is not a recognized model directory")
    elif not name.startswith(prefixes):
        problems.append(f"name must start with {' or '.join(prefixes)} in {relative_dir}/")

    properties_path = sql_path.with_suffix(".yml")
    if not properties_path.exists():
        problems.append(f"missing properties file {properties_path.name}")
        return problems

    properties = yaml.safe_load(properties_path.read_text(encoding="utf-8")) or {}
    models = properties.get("models") or []
    described = [model.get("name") for model in models]
    if described != [name]:
        problems.append(f"{properties_path.name} must describe only {name}; found {described}")
    elif not (models[0].get("description") or "").strip():
        problems.append(f"{properties_path.name} has no model description")
    return problems


def check_tree(models_root: Path) -> list[tuple[Path, str]]:
    return [
        (sql_path, problem)
        for sql_path in sorted(models_root.rglob("*.sql"))
        for problem in check_model(sql_path, models_root)
    ]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("models_root", type=Path)
    args = parser.parse_args()

    if not any(args.models_root.rglob("*.sql")):
        print(f"ERROR no models found under {args.models_root}", file=sys.stderr)
        return 1

    findings = check_tree(args.models_root)
    for path, problem in findings:
        print(f"{path}: {problem}")
    print(f"{len(findings)} convention problem(s) found.")
    return 1 if findings else 0


if __name__ == "__main__":
    raise SystemExit(main())
