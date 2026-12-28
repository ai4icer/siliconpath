#!/usr/bin/env python3
"""Generate data.js and site/site-lessons.js from content nodes, micro-nodes, and lessons.

Usage: python3 tools/build_site_data.py
Reads:
  - content/{pll,adc,...}/*.md (concept nodes)
  - content/foundations/*.md + docs/MICRO-NODES.md (52 micro-nodes)
  - lessons/<domain>/*.json (full Chinese interactive lessons)
  - lessons/foundations/*.json (localized Chinese micro-slices)
  - book/STATE.md (current PDF page count for display stats)
"""
import json
import re
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent


def split_frontmatter(text):
    if not text.startswith("---\n"):
        return {}, text
    end = text.find("\n---\n", 4)
    if end == -1:
        return {}, text
    meta = yaml.safe_load(text[4:end]) or {}
    return meta, text[end + 5:]


def parse_sections(body):
    sections = {}
    parts = re.split(r"^##\s+(.+)$", body, flags=re.M)
    for i in range(1, len(parts) - 1, 2):
        key = parts[i].strip().lower().replace(" ", "_")
        sections[key] = parts[i + 1].strip()
    return sections


def checkpoint(text):
    m = re.search(r"## Checkpoint\n\n(.+?)(?:\n\n##|\Z)", text, re.S)
    if not m:
        return None
    body = " ".join(m.group(1).split())
    a = re.search(r"\(Answer:\s*(.+?)\)\s*$", body)
    if a:
        return {"q": body[:a.start()].strip(), "a": a.group(1).strip()}
    return {"q": body, "a": None}


def read_pdf_pages():
    state = ROOT / "book" / "STATE.md"
    if not state.exists():
        return {"pll": 28, "vol1": 0, "total": 28}
    txt = state.read_text(encoding="utf-8")
    m_pll = re.search(r"卷二\s*PLL\s*(\d+)\s*页", txt)
    m_vol1 = re.search(r"卷一\s*模拟基础\s*(\d+)\s*页", txt)
    m_tot = re.search(r"总页数[：:]\s*(\d+)", txt)
    pll = int(m_pll.group(1)) if m_pll else 28
    vol1 = int(m_vol1.group(1)) if m_vol1 else 0
    total = int(m_tot.group(1)) if m_tot else (pll + vol1)
    return {"pll": pll, "vol1": vol1, "total": total}


def load_full_lessons():
    lessons = {}
    ldir = ROOT / "lessons"
    if not ldir.exists():
        return lessons
    for d in sorted(ldir.iterdir()):
        if not d.is_dir() or d.name == "foundations":
            continue
        for f in sorted(d.glob("*.json")):
            obj = json.loads(f.read_text(encoding="utf-8"))
            lessons[obj["id"]] = obj
    return lessons


def load_zh_micro():
    zh = {}
    fdir = ROOT / "lessons" / "foundations"
    if not fdir.exists():
        return zh
    for f in sorted(fdir.glob("*.json")):
        data = json.loads(f.read_text(encoding="utf-8"))
        items = data if isinstance(data, list) else [data]
        for obj in items:
            zh[obj["id"]] = obj
    return zh


def load_nodes(full_lessons):
    nodes = []
    node_cards = {}
    for f in sorted(p for d in (ROOT / "content").iterdir()
                    if d.is_dir() and d.name != "foundations"
                    for p in d.glob("*.md")):
        text = f.read_text(encoding="utf-8")
        meta, body = split_frontmatter(text)
        nid = meta["id"]
        lesson = full_lessons.get(nid)
        nodes.append({
            "id": nid,
            "domain": meta.get("domain", f.parent.name),
            "stage": meta["stage"],
            "title_en": meta["title_en"],
            "title_zh": meta["title_zh"],
            "status": meta["status"],
            "file": f"content/{f.parent.name}/{f.name}",
            "prereqs": meta.get("prereqs") or [],
            "symbols": meta.get("symbols") or [],
            "checkpoint": checkpoint(text),
            "has_full_lesson": lesson is not None,
            "book_anchor": lesson.get("book_anchor") if lesson else None,
        })
        node_cards[nid] = {
            "id": nid,
            "domain": meta.get("domain", f.parent.name),
            "stage": meta["stage"],
            "title_en": meta["title_en"],
            "title_zh": meta["title_zh"],
            "status": meta["status"],
            "prereqs": meta.get("prereqs") or [],
            "symbols": meta.get("symbols") or [],
            "claims": meta.get("claims") or [],
            "sections": parse_sections(body),
            "checkpoint": checkpoint(text),
            "ai_assisted": meta.get("ai_assisted") or {},
        }
    return nodes, node_cards


def load_micro(zh_micro):
    micro = []
    micro_cards = {}
    for line in (ROOT / "docs" / "MICRO-NODES.md").read_text(
            encoding="utf-8").splitlines():
        if line.startswith("| foundations."):
            cells = [c.strip() for c in line.strip("|").split("|")]
            mid = cells[0]
            slug = mid.split(".", 1)[1]
            mfile = ROOT / "content" / "foundations" / f"{slug}.md"
            written = mfile.exists()
            text = mfile.read_text(encoding="utf-8") if written else ""
            meta, body = split_frontmatter(text) if written else ({}, "")
            title_parts = [t.strip() for t in cells[1].split("/", 1)]
            title_zh = title_parts[0]
            title_en = title_parts[1] if len(title_parts) > 1 else meta.get("title_en", title_zh)
            micro.append({
                "id": mid,
                "file": f"content/foundations/{slug}.md" if written else None,
                "title": cells[1],
                "title_zh": title_zh,
                "title_en": title_en,
                "minutes": int(cells[2]),
                "serves": [s.strip() for s in cells[3].split(",")],
                "checkpoint": checkpoint(text) if written else None,
                "has_zh_micro": mid in zh_micro,
            })
            if written:
                micro_cards[mid] = {
                    "id": mid,
                    "title_zh": meta.get("title_zh", title_zh),
                    "title_en": meta.get("title_en", title_en),
                    "minutes": int(cells[2]),
                    "serves": [s.strip() for s in cells[3].split(",")],
                    "status": meta.get("status", "draft"),
                    "symbols": meta.get("symbols") or [],
                    "claims": meta.get("claims") or [],
                    "sections": parse_sections(body),
                    "checkpoint": checkpoint(text),
                }
    return micro, micro_cards


def main():
    full_lessons = load_full_lessons()
    zh_micro = load_zh_micro()
    nodes, node_cards = load_nodes(full_lessons)
    micro, micro_cards = load_micro(zh_micro)

    pdf_pages = read_pdf_pages()
    data = {
        "nodes": nodes,
        "micro": micro,
        "meta_stats": {
            "concept_count": len(nodes),
            "micro_count": len(micro),
            "full_lesson_count": len(full_lessons),
            "zh_micro_count": len(zh_micro),
            "pll_pdf_pages": pdf_pages["pll"],
            "vol1_pdf_pages": pdf_pages["vol1"],
            "total_pdf_pages": pdf_pages["total"],
        },
    }
    out = ROOT / "data.js"
    out.write_text(
        "// Generated by tools/build_site_data.py — do not edit by hand.\n"
        "const SILICONPATH_DATA = "
        + json.dumps(data, ensure_ascii=False, indent=1) + ";\n"
        "if (typeof module !== 'undefined') module.exports = SILICONPATH_DATA;\n",
        encoding="utf-8",
    )

    site_dir = ROOT / "site"
    site_dir.mkdir(parents=True, exist_ok=True)
    lessons_bundle = {
        "fullLessons": full_lessons,
        "zhMicro": zh_micro,
        "nodeCards": node_cards,
        "microCards": micro_cards,
    }
    lout = site_dir / "site-lessons.js"
    lout.write_text(
        "// Generated by tools/build_site_data.py — do not edit by hand.\n"
        "const SILICONPATH_LESSONS = "
        + json.dumps(lessons_bundle, ensure_ascii=False, indent=1) + ";\n"
        "if (typeof module !== 'undefined') module.exports = SILICONPATH_LESSONS;\n",
        encoding="utf-8",
    )
    print(
        f"wrote {out.name}: {len(nodes)} nodes, {len(micro)} micro-nodes; "
        f"wrote site/{lout.name}: {len(full_lessons)} full lesson(s), "
        f"{len(zh_micro)} zh micro-slice(s), {len(node_cards)} node cards, "
        f"{len(micro_cards)} micro cards, pll_pdf_pages={pdf_pages['pll']}, "
        f"vol1_pdf_pages={pdf_pages['vol1']}, total_pdf_pages={pdf_pages['total']}"
    )


if __name__ == "__main__":
    main()
