#!/usr/bin/env python3
"""SiliconPath L1/L2 validator: structure + graph integrity.

Usage: python3 tools/validate.py [content_dir]
Exit 0 = pass, 1 = errors found (each printed with file and reason).
"""
import sys
from pathlib import Path

import yaml

REQUIRED_FIELDS = ["id", "domain", "stage", "title_en", "title_zh",
                   "prereqs", "symbols", "claims", "status", "ai_assisted"]
STAGES = {0, 1, 10, 50, 100}
STATUSES = {"draft", "reviewed", "verified"}
REQUIRED_SECTIONS = ["## Intuition", "## Model", "## Worked example",
                     "## Misconceptions", "## Checkpoint"]
# Concept nodes end with Frontier; micro-nodes end with Where it bites.
FINAL_SECTIONS = ["## Frontier", "## Where it bites"]


def parse(path):
    text = path.read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        return None, text, "missing YAML frontmatter"
    end = text.find("\n---\n", 4)
    if end == -1:
        return None, text, "unterminated frontmatter"
    try:
        meta = yaml.safe_load(text[4:end])
    except yaml.YAMLError as e:
        return None, text, f"YAML parse error: {e}"
    return meta, text[end + 5:], None


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else "content")
    files = sorted(root.rglob("*.md"))
    errors, nodes = [], {}
    if not files:
        print(f"FAIL: no .md nodes under {root}")
        return 1
    for f in files:
        meta, body, err = parse(f)
        if err:
            errors.append(f"{f}: {err}")
            continue
        for field in REQUIRED_FIELDS:
            if field not in meta:
                errors.append(f"{f}: missing field '{field}'")
        if meta.get("stage") not in STAGES:
            errors.append(f"{f}: stage must be one of {sorted(STAGES)}")
        if meta.get("status") not in STATUSES:
            errors.append(f"{f}: status must be one of {sorted(STATUSES)}")
        for claim in meta.get("claims") or []:
            if not claim.get("evidence_refs"):
                errors.append(f"{f}: claim without evidence_refs: "
                              f"{str(claim.get('text'))[:40]}")
        for section in REQUIRED_SECTIONS:
            if section not in body:
                errors.append(f"{f}: missing body section '{section}'")
        if not any(s in body for s in FINAL_SECTIONS):
            errors.append(f"{f}: missing final section (Frontier or Where it bites)")
        nid = meta.get("id")
        if nid in nodes:
            errors.append(f"{f}: duplicate id '{nid}'")
        elif nid:
            nodes[nid] = (f, meta)
    # L2: prereq existence + cycle detection
    for nid, (f, meta) in nodes.items():
        for pre in meta.get("prereqs") or []:
            if pre.get("type") not in ("hard", "soft"):
                errors.append(f"{f}: prereq type must be hard|soft")
            if pre.get("id") not in nodes:
                errors.append(f"{f}: prereq '{pre.get('id')}' not found")
    WHITE, GRAY, BLACK = 0, 1, 2
    color = {n: WHITE for n in nodes}

    def dfs(n, stack):
        color[n] = GRAY
        for pre in nodes[n][1].get("prereqs") or []:
            p = pre.get("id")
            if p not in nodes:
                continue
            if color[p] == GRAY:
                errors.append(f"cycle: {' -> '.join(stack + [n, p])}")
            elif color[p] == WHITE:
                dfs(p, stack + [n])
        color[n] = BLACK

    for n in nodes:
        if color[n] == WHITE:
            dfs(n, [])
    if errors:
        print(f"FAIL: {len(errors)} error(s) in {len(files)} file(s)")
        for e in errors:
            print(" -", e)
        return 1
    edges = sum(len(m.get("prereqs") or []) for _, m in nodes.values())
    print(f"PASS: {len(nodes)} nodes, {edges} prereq edges, DAG ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
