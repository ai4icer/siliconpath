#!/usr/bin/env python3
"""SiliconPath L1/L2 + M4 full closed-loop validator.

Usage:
  python3 tools/validate.py [content_dir]
  python3 tools/validate.py [content_dir] --full [--root repo_root]

Exit 0 = pass, 1 = errors found (each printed with file and reason).
Public CI privacy checks use salted SHA-256 digests + generic PII/path regexes
(zero plaintext sensitive terms are ever stored in this repository).
"""
import argparse
import glob
import hashlib
import json
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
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

PRIVACY_SALT = "siliconpath-privacy-v1:"
PRIVACY_DIGESTS = {
    "77813e2054b8be0f5f3d99c423f67e2ae7678a2806f72ddbd528149660a8f545",
    "78e8fb383af0d6c05fcae69212a2109afcefc2bc46e38e1fda792303bad7982d",
    "84ad57a142a46493aac7a0bd738c7ade83340000003a29182066ffd6cfd31a35",
    "88ff8670b1c84c2a44d4f020e13e8da4b19f3828c6ee45508528e5f47024c9a1",
    "9c0bd71502f78c6b7298095f62af39d1f9abfec3ec7ee4311714b54afd7e834e",
    "e7a87c869c72f460c5f42cd7aa8f132f4e8fa784619d9a70f8838a06742f42cc",
    "fbeebeead1c540586152d076fcc65ce411482f5482824943a884e762147b622f",
}
SKIP_EXTS = {".pdf", ".png", ".jpg", ".jpeg", ".woff2", ".gif", ".ico"}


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


def validate_content(root):
    files = sorted(root.rglob("*.md"))
    errors, nodes = [], {}
    if not files:
        return [f"no .md nodes under {root}"], nodes, 0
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

    edges = sum(len(m.get("prereqs") or []) for _, m in nodes.values())
    return errors, nodes, edges


def _iter_repo_text_files(repo_root):
    if (repo_root / ".git").exists():
        try:
            out = subprocess.check_output(
                ["git", "-C", str(repo_root), "ls-files", "--cached", "--others", "--exclude-standard"],
                text=True,
            )
            paths = [repo_root / p for p in out.splitlines() if p.strip()]
        except subprocess.CalledProcessError:
            paths = list(repo_root.rglob("*"))
    else:
        paths = list(repo_root.rglob("*"))
    for p in paths:
        if not p.is_file():
            continue
        if ".git" in p.parts:
            continue
        if p.suffix.lower() in SKIP_EXTS:
            continue
        yield p


def validate_full(repo_root, nodes):
    errors = []
    stats = {"anchors": 0, "svgs": 0, "lessons": 0, "experience": 0, "privacy_hits": 0}

    # 1. Book <-> Node Anchors & Topological Order Gate
    vol_specs = [
        ("vol1", sorted((repo_root / "book" / "chapters-vol1").glob("ch*.md"))),
        ("pll", sorted(p for p in (repo_root / "book" / "chapters").glob("ch[0-9][0-9]-*.md") if "v1" not in p.name)),
    ]
    for vk, dname in [("vol3", "chapters-vol3"), ("vol4", "chapters-vol4"), ("vol5", "chapters-vol5")]:
        cdir = repo_root / "book" / dname
        if cdir.is_dir():
            ch_list = sorted(cdir.glob("ch*.md"))
            if ch_list:
                vol_specs.append((vk, ch_list))
    md_anchors = {}
    for vol_key, ch_files in vol_specs:
        order = []
        pos_map = {}
        for ch in ch_files:
            txt = ch.read_text(encoding="utf-8")
            for nid in re.findall(r"<!--\s*@node:\s*([a-z0-9-]+(?:\.[a-z0-9-]+)+)\s*-->", txt):
                if nid not in nodes:
                    errors.append(f"{ch}: @node '{nid}' does not exist in content/")
                    continue
                if nid in md_anchors:
                    if md_anchors[nid][0] != vol_key:
                        errors.append(
                            f"{ch}: cross-volume duplicate @node '{nid}' "
                            f"(already anchored in {md_anchors[nid][0]}/{md_anchors[nid][1]})"
                        )
                        continue
                    # Deep-dive chapter in the same volume re-anchoring an earlier node:
                    # keep pos_map at first introduction for DAG topo check, update latest chapter ref.
                    md_anchors[nid] = (vol_key, ch.name)
                    continue
                md_anchors[nid] = (vol_key, ch.name)
                pos_map[nid] = len(order)
                order.append(nid)
        # Hard-prereq topological order check inside each volume
        for nid in order:
            for pre in nodes[nid][1].get("prereqs") or []:
                pid = pre.get("id")
                if pre.get("type") == "hard" and pid in pos_map and pos_map[pid] > pos_map[nid]:
                    errors.append(
                        f"topo order violation in volume '{vol_key}': '{nid}' anchored before hard prereq '{pid}'"
                    )

    # All 72 concept nodes across all 5 domains must be anchored in their respective volumes
    expected_vol = {"analog": "vol1", "pll": "pll", "adc": "vol3", "rf": "vol4", "digital": "vol5"}
    for nid in sorted(nodes):
        dom = nid.split(".", 1)[0]
        if dom not in expected_vol:
            continue
        ev = expected_vol[dom]
        if nid not in md_anchors or md_anchors[nid][0] != ev:
            errors.append(f"Concept node '{nid}' is not anchored in volume '{ev}'")

    stats["anchors"] = len(md_anchors)

    # Verify book/anchors.json matches markdown anchors + PDFs + page bounds
    anchors_path = repo_root / "book" / "anchors.json"
    if not anchors_path.exists():
        errors.append("missing book/anchors.json")
        anchors_data = None
    else:
        anchors_data = json.loads(anchors_path.read_text(encoding="utf-8"))
        vols = anchors_data.get("volumes") or {}
        amap = anchors_data.get("anchors") or {}
        for vk, vinfo in vols.items():
            pdf_p = repo_root / vinfo.get("pdf", "")
            if not pdf_p.is_file():
                errors.append(f"anchors.json volume '{vk}' references missing PDF: {vinfo.get('pdf')}")
            if not isinstance(vinfo.get("pages"), int) or vinfo["pages"] < 1:
                errors.append(f"anchors.json volume '{vk}' has invalid page count: {vinfo.get('pages')}")
        for nid, (vk, _) in md_anchors.items():
            if nid not in amap:
                errors.append(f"anchors.json missing anchored node '{nid}'")
                continue
            ent = amap[nid]
            if ent.get("vol") != vk:
                errors.append(f"anchors.json vol mismatch for '{nid}': {ent.get('vol')} != {vk}")
            max_pg = (vols.get(vk) or {}).get("pages", 0)
            pg = ent.get("page", 0)
            if not isinstance(pg, int) or pg < 1 or pg > max_pg:
                errors.append(f"anchors.json invalid page for '{nid}': {pg} (1..{max_pg})")
        for nid in amap:
            if nid not in md_anchors:
                errors.append(f"anchors.json contains stale anchor '{nid}' not present in chapters")

    # 2. Figure & SVG Integrity Gate
    svg_files = sorted((repo_root / "book" / "figs").glob("*.svg"))
    site_figs_dir = repo_root / "site" / "figs"
    if site_figs_dir.exists():
        svg_files += sorted(site_figs_dir.glob("*.svg"))
    stats["svgs"] = len(svg_files)
    for sf in svg_files:
        try:
            ET.parse(sf)
        except ET.ParseError as e:
            errors.append(f"invalid SVG XML in {sf}: {e}")

    active_typs = ["book.typ", "book-vol1.typ"]
    for vk, _ in vol_specs:
        if vk in ("vol3", "vol4", "vol5"):
            active_typs.append(f"book-{vk}.typ")
    for typ_name in active_typs:
        tp = repo_root / "book" / typ_name
        if not tp.exists():
            errors.append(f"missing compiled Typst source: book/{typ_name}")
            continue
        t_src = tp.read_text(encoding="utf-8")
        if re.search(r"@FIG\d+", t_src):
            errors.append(f"unreplaced @FIG placeholder in book/{typ_name}")
        for bad in (r"\frac", r"\text{", '\\"'):
            if bad in t_src:
                errors.append(f"raw LaTeX/escape leak '{bad}' in book/{typ_name}")

    # 3. Lessons, Site Integrity & STATE.md Sync Gate
    def _has_parsed_ctrl(val):
        if isinstance(val, str):
            return bool(re.search(r"[\x00-\x1f]", val))
        if isinstance(val, list):
            return any(_has_parsed_ctrl(v) for v in val)
        if isinstance(val, dict):
            return any(_has_parsed_ctrl(v) for v in val.values())
        return False

    zh_micro_ids = set()
    fdir = repo_root / "lessons" / "foundations"
    if fdir.exists():
        for jf in sorted(fdir.glob("*.json")):
            raw = jf.read_text(encoding="utf-8")
            if re.search(r"[\x00-\x08\x0b\x0c\x0e-\x1f]", raw):
                errors.append(f"control character in {jf}")
            try:
                items = json.loads(raw)
                if _has_parsed_ctrl(items):
                    errors.append(f"parsed JSON control escape in {jf}")
                for it in (items if isinstance(items, list) else [items]):
                    zh_micro_ids.add(it["id"])
            except Exception as e:
                errors.append(f"JSON error in {jf}: {e}")

    ldir = repo_root / "lessons"
    if ldir.exists():
        for d in sorted(ldir.iterdir()):
            if not d.is_dir() or d.name == "foundations":
                continue
            for jf in sorted(d.glob("*.json")):
                stats["lessons"] += 1
                raw = jf.read_text(encoding="utf-8")
                if re.search(r"[\x00-\x08\x0b\x0c\x0e-\x1f]", raw):
                    errors.append(f"control character in {jf}")
                try:
                    obj = json.loads(raw)
                except Exception as e:
                    errors.append(f"JSON error in {jf}: {e}")
                    continue
                if _has_parsed_ctrl(obj):
                    errors.append(f"parsed JSON control escape in {jf}")
                if obj.get("id") not in nodes:
                    errors.append(f"{jf}: lesson id '{obj.get('id')}' not found in content/")
                for mid in obj.get("micro_ids") or []:
                    if mid not in zh_micro_ids:
                        errors.append(f"{jf}: missing micro_id '{mid}' in lessons/foundations/")
                for sec in obj.get("sections") or []:
                    for fig in sec.get("figures") or []:
                        fp = repo_root / fig["src"]
                        if not fp.is_file():
                            errors.append(f"{jf}: missing figure file '{fig['src']}'")

    exp_file = repo_root / "lessons" / "experience.json"
    if exp_file.is_file():
        try:
            exp_cards = json.loads(exp_file.read_text(encoding="utf-8"))
            if not isinstance(exp_cards, list) or not exp_cards:
                errors.append("lessons/experience.json must be a non-empty JSON array")
            else:
                seen_exp = set()
                req_str = [
                    "id", "domain", "title_zh", "title_en",
                    "symptom_zh", "symptom_en", "root_cause_zh", "root_cause_en",
                    "fix_zh", "fix_en",
                ]
                for ec in exp_cards:
                    stats["experience"] += 1
                    eid = ec.get("id", "")
                    if not eid or eid in seen_exp:
                        errors.append(f"lessons/experience.json: missing/duplicate id '{eid}'")
                    seen_exp.add(eid)
                    if _has_parsed_ctrl(ec):
                        errors.append(f"lessons/experience.json ({eid}): control char found")
                    for fld in req_str:
                        if not isinstance(ec.get(fld), str) or not ec[fld].strip():
                            errors.append(f"lessons/experience.json ({eid}): empty field '{fld}'")
                    enodes = ec.get("nodes") or []
                    if not isinstance(enodes, list) or not enodes:
                        errors.append(f"lessons/experience.json ({eid}): must anchor >=1 node")
                    for nid in enodes:
                        if nid not in nodes:
                            errors.append(f"lessons/experience.json ({eid}): unknown node '{nid}'")
                    erefs = ec.get("evidence_refs") or []
                    if not isinstance(erefs, list) or not erefs:
                        errors.append(f"lessons/experience.json ({eid}): missing evidence_refs")
        except Exception as e:
            errors.append(f"JSON error in lessons/experience.json: {e}")

    for wf in ["index.html", "site/app.js", "site/lesson.js", "site/graph.js", "site/animations.js", "site/math.js"]:
        wp = repo_root / wf
        if wp.is_file():
            if re.search(r'github\.com/[^"\'\s]+/blob/', wp.read_text(encoding="utf-8")):
                errors.append(f"{wf}: forbidden github.com/.../blob/ external jump")

    # STATE.md page count sync check against anchors.json
    state_p = repo_root / "book" / "STATE.md"
    if anchors_data and state_p.is_file():
        st_txt = state_p.read_text(encoding="utf-8")
        vols = anchors_data.get("volumes") or {}
        exp_tot = sum(int(v.get("pages", 0)) for v in vols.values())
        vol_regexes = [
            ("vol1", r"卷一\s*模拟基础\s*(\d+)\s*页", "Vol 1 Analog"),
            ("pll", r"卷二\s*PLL\s*(\d+)\s*页", "Vol 2 PLL"),
            ("vol3", r"卷三\s*(?:ADC(?:/DAC)?|数据转换器)\s*(\d+)\s*页", "Vol 3 ADC"),
            ("vol4", r"卷四\s*(?:RF\s*前端|射频前端)\s*(\d+)\s*页", "Vol 4 RF"),
            ("vol5", r"卷五\s*数字与系统\s*(\d+)\s*页", "Vol 5 Digital"),
        ]
        for vk, rx, label in vol_regexes:
            if vk not in vols:
                continue
            exp_pg = int(vols[vk].get("pages", 0))
            m_pg = re.search(rx, st_txt)
            if not m_pg or int(m_pg.group(1)) != exp_pg:
                errors.append(f"book/STATE.md {label} pages ({m_pg.group(1) if m_pg else 'missing'}) != anchors.json ({exp_pg})")
        m_tot = re.search(r"总页数[：:]\s*(\d+)", st_txt)
        if not m_tot or int(m_tot.group(1)) != exp_tot:
            errors.append(f"book/STATE.md total pages ({m_tot.group(1) if m_tot else 'missing'}) != anchors.json ({exp_tot})")

    # 4. Public-Safe Hashed Privacy & Generic PII/Path/Token Gate
    path_re = re.compile(r"(?i)(/home/[a-z0-9._-]+|/users/[a-z0-9._-]+|c:\\users\\)")
    email_re = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
    tok_re = re.compile(r"(ghp_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16})")
    for p in _iter_repo_text_files(repo_root):
        try:
            txt = p.read_text(encoding="utf-8", errors="ignore")
        except Exception:
            continue
        low = txt.lower()
        tokens = set(re.findall(r"[a-z0-9]+(?:-[a-z0-9]+)*", low))
        for tok in list(tokens):
            if "-" in tok:
                tokens.update(tok.split("-"))
        for tok in tokens:
            if hashlib.sha256((PRIVACY_SALT + tok).encode()).hexdigest() in PRIVACY_DIGESTS:
                stats["privacy_hits"] += 1
                errors.append(f"privacy hash hit in {p.relative_to(repo_root)}")
                break
        if path_re.search(txt):
            stats["privacy_hits"] += 1
            errors.append(f"local user path hit in {p.relative_to(repo_root)}")
        for em in email_re.findall(txt):
            if em.endswith("@example.com") or em.endswith("users.noreply.github.com"):
                continue
            stats["privacy_hits"] += 1
            errors.append(f"email address hit in {p.relative_to(repo_root)}")
            break
        if tok_re.search(txt):
            stats["privacy_hits"] += 1
            errors.append(f"secret token prefix hit in {p.relative_to(repo_root)}")

    return errors, stats


def main():
    parser = argparse.ArgumentParser(description="SiliconPath L1/L2 & M4 closed-loop validator.")
    parser.add_argument("content_dir", nargs="?", default="content")
    parser.add_argument("--full", action="store_true", help="Also run anchor, topo, SVG, lesson, STATE sync, and hashed privacy checks.")
    parser.add_argument("--root", default=None, help="Repository root for --full checks.")
    args = parser.parse_args()

    content_root = Path(args.content_dir)
    errors, nodes, edges = validate_content(content_root)
    if errors:
        print(f"FAIL: {len(errors)} error(s) in {content_root}")
        for e in errors:
            print(" -", e)
        return 1

    if not args.full:
        print(f"PASS: {len(nodes)} nodes, {edges} prereq edges, DAG ok")
        return 0

    repo_root = Path(args.root).resolve() if args.root else Path(__file__).resolve().parent.parent
    full_errors, stats = validate_full(repo_root, nodes)
    if full_errors:
        print(f"FAIL (--full): {len(full_errors)} error(s)")
        for e in full_errors:
            print(" -", e)
        return 1

    print(
        f"PASS (--full): {len(nodes)} nodes, {edges} prereq edges, "
        f"{stats['anchors']} book anchors (topo ok), {stats['svgs']} SVGs, "
        f"{stats['lessons']} lessons, {stats['experience']} exp cards, privacy={stats['privacy_hits']}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
