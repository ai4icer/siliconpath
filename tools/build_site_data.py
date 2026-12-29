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
import hashlib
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


def load_anchors():
    af = ROOT / "book" / "anchors.json"
    if not af.exists():
        return {"schema_version": 1, "volumes": {}, "anchors": {}}
    return json.loads(af.read_text(encoding="utf-8"))


def read_pdf_pages(anchors_data):
    vols = (anchors_data or {}).get("volumes") or {}
    if vols:
        out = {
            "vol1": int(vols.get("vol1", {}).get("pages", 0)),
            "pll": int(vols.get("pll", {}).get("pages", 0)),
            "vol3": int(vols.get("vol3", {}).get("pages", 0)),
            "vol4": int(vols.get("vol4", {}).get("pages", 0)),
            "vol5": int(vols.get("vol5", {}).get("pages", 0)),
            "volumes": vols,
        }
        out["total"] = sum(int(v.get("pages", 0)) for v in vols.values())
        return out
    state = ROOT / "book" / "STATE.md"
    if not state.exists():
        return {"pll": 29, "vol1": 0, "vol3": 0, "vol4": 0, "vol5": 0, "total": 29, "volumes": {}}
    txt = state.read_text(encoding="utf-8")
    m_pll = re.search(r"卷二\s*PLL\s*(\d+)\s*页", txt)
    m_vol1 = re.search(r"卷一\s*模拟基础\s*(\d+)\s*页", txt)
    m_tot = re.search(r"总页数[：:]\s*(\d+)", txt)
    pll = int(m_pll.group(1)) if m_pll else 29
    vol1 = int(m_vol1.group(1)) if m_vol1 else 0
    total = int(m_tot.group(1)) if m_tot else (pll + vol1)
    return {"pll": pll, "vol1": vol1, "vol3": 0, "vol4": 0, "vol5": 0, "total": total, "volumes": {}}


def load_full_lessons(anchors_map):
    lessons = {}
    ldir = ROOT / "lessons"
    if not ldir.exists():
        return lessons
    for d in sorted(ldir.iterdir()):
        if not d.is_dir() or d.name == "foundations":
            continue
        for f in sorted(d.glob("*.json")):
            obj = json.loads(f.read_text(encoding="utf-8"))
            nid = obj["id"]
            if nid in anchors_map:
                a = anchors_map[nid]
                obj["book_anchor"] = {
                    "volume": a["volume"],
                    "chapter": a["chapter"],
                    "pdf": a["pdf"],
                    "page": int(a["page"]),
                }
            lessons[nid] = obj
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


def load_experience_cards():
    ef = ROOT / "lessons" / "experience.json"
    if not ef.is_file():
        return [], {}
    cards = json.loads(ef.read_text(encoding="utf-8"))
    by_node = {}
    for c in cards:
        for nid in c.get("nodes") or []:
            by_node.setdefault(nid, []).append(c["id"])
    return cards, by_node


def load_nodes(full_lessons, anchors_map):
    nodes = []
    node_cards = {}
    for f in sorted(p for d in (ROOT / "content").iterdir()
                    if d.is_dir() and d.name != "foundations"
                    for p in d.glob("*.md")):
        text = f.read_text(encoding="utf-8")
        meta, body = split_frontmatter(text)
        nid = meta["id"]
        lesson = full_lessons.get(nid)
        a = anchors_map.get(nid)
        anchor = (
            {"volume": a["volume"], "chapter": a["chapter"], "pdf": a["pdf"], "page": int(a["page"])}
            if a else (lesson.get("book_anchor") if lesson else None)
        )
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
            "book_anchor": anchor,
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


def stamp_asset_versions(live_stats=None):
    """Cache-bust local js/css and OG image refs in index.html with ?v=<content hash>.

    GitHub Pages serves assets with long cache headers, so returning
    visitors kept seeing the old hero after a deploy. Stamping each
    local asset with the first 8 hex chars of its sha256 makes the URL
    change exactly when the file changes. External (https://) refs
    (other than our own site/og-card.png) and data: URIs are left untouched.
    """
    index = ROOT / "index.html"
    html = index.read_text(encoding="utf-8")

    def repl(m):
        attr, path = m.group(1), m.group(2)
        asset = ROOT / path
        if not asset.is_file():
            return m.group(0)
        digest = hashlib.sha256(asset.read_bytes()).hexdigest()[:8]
        return f'{attr}="{path}?v={digest}"'

    stamped = re.sub(
        r'(src|href)="((?!https?://|data:|#)[^"?]+\.(?:js|css))(?:\?v=[0-9a-f]+)?"',
        repl,
        html,
    )

    og_png = ROOT / "site" / "og-card.png"
    if og_png.is_file():
        og_digest = hashlib.sha256(og_png.read_bytes()).hexdigest()[:8]
        stamped = re.sub(
            r'(content="https://ai4icer\.github\.io/siliconpath/site/og-card\.png)(?:\?v=[0-9a-f]+)?"',
            rf'\1?v={og_digest}"',
            stamped,
        )

    if live_stats:
        summary = (
            f"高中生直通前沿芯片设计 · Open-source interactive IC textbook &amp; concept graph "
            f"(Analog / PLL / ADC / RF / Digital): {live_stats['total_nodes']} nodes, "
            f"{live_stats['concept_count']} lessons, {live_stats['total_quizzes']} quizzes, "
            f"{live_stats['volume_count']} volumes ({live_stats['total_pages']} pp)."
        )
        stamped = re.sub(
            r'(<meta\s+(?:property="og:description"|name="twitter:description")\s+content=")[^"]*(")',
            rf'\g<1>{summary}\g<2>',
            stamped,
        )

    if stamped != html:
        index.write_text(stamped, encoding="utf-8")
    return len(re.findall(r'\.(?:js|css|png)\?v=[0-9a-f]{8}"', stamped)), stamped


def sync_service_worker(index_html):
    """Sync sw.js APP_SHELL and CACHE_VERSION with stamped index.html assets."""
    sw_path = ROOT / "sw.js"
    if not sw_path.is_file():
        return None
    stamped_assets = re.findall(
        r'(?:src|href)="((?!https?://|data:|#)[^"]+\.(?:js|css)\?v=[0-9a-f]{8})"',
        index_html,
    )
    shell = [
        "./",
        "./index.html",
        "./manifest.webmanifest",
        "./site/icons/icon.svg",
        "./site/icons/icon-192.png",
        "./site/icons/icon-512.png",
    ] + [f"./{a}" for a in stamped_assets]

    h = hashlib.sha256()
    h.update(index_html.encode("utf-8"))
    manifest = ROOT / "manifest.webmanifest"
    if manifest.is_file():
        h.update(manifest.read_bytes())
    h.update("\n".join(shell).encode("utf-8"))
    ver = h.hexdigest()[:8]

    sw_src = sw_path.read_text(encoding="utf-8")
    sw_new = re.sub(
        r'const CACHE_VERSION = "[0-9a-zA-Z_-]+";',
        f'const CACHE_VERSION = "{ver}";',
        sw_src,
        count=1,
    )
    shell_js = "const APP_SHELL = " + json.dumps(shell, ensure_ascii=False, indent=2) + ";"
    sw_new = re.sub(
        r"const APP_SHELL = \[[\s\S]*?\];",
        shell_js,
        sw_new,
        count=1,
    )
    if sw_new != sw_src:
        sw_path.write_text(sw_new, encoding="utf-8")
    return ver, len(shell)


def main():
    anchors_data = load_anchors()
    anchors_map = anchors_data.get("anchors") or {}
    full_lessons = load_full_lessons(anchors_map)
    zh_micro = load_zh_micro()
    exp_cards, exp_by_node = load_experience_cards()
    nodes, node_cards = load_nodes(full_lessons, anchors_map)
    micro, micro_cards = load_micro(zh_micro)

    pdf_pages = read_pdf_pages(anchors_data)
    data = {
        "nodes": nodes,
        "micro": micro,
        "meta_stats": {
            "concept_count": len(nodes),
            "micro_count": len(micro),
            "full_lesson_count": len(full_lessons),
            "zh_micro_count": len(zh_micro),
            "experience_card_count": len(exp_cards),
            "vol1_pdf_pages": pdf_pages["vol1"],
            "pll_pdf_pages": pdf_pages["pll"],
            "vol3_pdf_pages": pdf_pages["vol3"],
            "vol4_pdf_pages": pdf_pages["vol4"],
            "vol5_pdf_pages": pdf_pages["vol5"],
            "total_pdf_pages": pdf_pages["total"],
            "anchored_node_count": len(anchors_map),
            "volumes": pdf_pages["volumes"],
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
        "anchors": anchors_data,
        "experienceCards": exp_cards,
        "experienceByNode": exp_by_node,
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
        f"{len(micro_cards)} micro cards, anchors={len(anchors_map)}, "
        f"pll_pdf_pages={pdf_pages['pll']}, vol1_pdf_pages={pdf_pages['vol1']}, "
        f"total_pdf_pages={pdf_pages['total']}"
    )
    lesson_quizzes = sum(len(l.get("quiz") or []) for l in full_lessons.values())
    micro_quizzes = sum(1 for m in zh_micro.values() if m.get("quiz"))
    live_stats = {
        "total_nodes": len(nodes) + len(micro),
        "concept_count": len(nodes),
        "total_quizzes": lesson_quizzes + micro_quizzes,
        "volume_count": len(pdf_pages["volumes"]) or 5,
        "total_pages": pdf_pages["total"],
    }
    stamped_count, stamped_html = stamp_asset_versions(live_stats)
    print(f"stamped {stamped_count} asset version(s) in index.html")
    sw_info = sync_service_worker(stamped_html)
    if sw_info:
        print(f"synced sw.js: CACHE_VERSION={sw_info[0]}, APP_SHELL={sw_info[1]} asset(s)")


if __name__ == "__main__":
    main()
