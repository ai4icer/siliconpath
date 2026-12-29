#!/usr/bin/env python3
"""Generate data-driven 1200x630 Open Graph / Twitter share card (SVG + PNG).

All numeric counters are read dynamically from data.js, site/site-lessons.js,
book/anchors.json, and site/animations.js (zero hardcoded counts).
"""
import html
import json
import math
import pathlib
import re
import shutil
import struct
import subprocess
import tempfile
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT_SVG = ROOT / "site" / "og-card.svg"
OUT_PNG = ROOT / "site" / "og-card.png"


def load_live_stats():
    data_txt = (ROOT / "data.js").read_text(encoding="utf-8")
    m = re.search(r"const SILICONPATH_DATA = (\{.*\});", data_txt, re.S)
    data = json.loads(m.group(1))

    lessons_txt = (ROOT / "site" / "site-lessons.js").read_text(encoding="utf-8")
    ml = re.search(r"const SILICONPATH_LESSONS = (\{.*\});", lessons_txt, re.S)
    lessons = json.loads(ml.group(1))

    anchors = json.loads((ROOT / "book" / "anchors.json").read_text(encoding="utf-8"))
    anim_txt = (ROOT / "site" / "animations.js").read_text(encoding="utf-8")
    anim_ids = re.findall(r'^\s+id:\s*"([a-z0-9-]+)",', anim_txt, re.M)

    concept_count = len(data["nodes"])
    micro_count = len(data["micro"])
    total_nodes = concept_count + micro_count
    edge_count = sum(len(n.get("prereqs") or []) for n in data["nodes"])
    lesson_quizzes = sum(len(l.get("quiz") or []) for l in lessons["fullLessons"].values())
    micro_quizzes = sum(1 for m in lessons["zhMicro"].values() if m.get("quiz"))
    total_quizzes = lesson_quizzes + micro_quizzes
    total_pages = sum(int(v.get("pages", 0)) for v in (anchors.get("volumes") or {}).values())
    sim_count = len(anim_ids)

    return {
        "total_nodes": total_nodes,
        "concept_count": concept_count,
        "micro_count": micro_count,
        "edge_count": edge_count,
        "total_quizzes": total_quizzes,
        "total_pages": total_pages,
        "sim_count": sim_count,
    }


def build_svg(st):
    domains = [
        ("Analog", "模拟", "#d97706", 826, 142),
        ("PLL", "锁相环", "#3b5bdb", 914, 252),
        ("ADC", "数据转换", "#0d9488", 1014, 134),
        ("RF", "射频前端", "#db2777", 1076, 248),
        ("Digital", "数字系统", "#7c3aed", 986, 356),
    ]
    # (label, hub_idx, dx, dy, label_pos)  label_pos: "top" | "bottom"
    sats = [
        ("MOS", 0, -48, -36, "top"),
        ("LDO", 0, -52, 38, "bottom"),
        ("Miller", 0, 24, -50, "top"),
        ("VCO", 1, -66, 22, "top"),
        ("ADPLL", 1, -54, 68, "bottom"),
        ("TDC", 1, 14, 62, "bottom"),
        ("SAR", 2, -26, -48, "top"),
        ("ΣΔ", 2, 56, -40, "top"),
        ("S/H", 2, 66, 22, "top"),
        ("LNA", 3, 46, -42, "top"),
        ("Smith", 3, 44, 48, "bottom"),
        ("PA", 3, -22, 62, "bottom"),
        ("STA", 4, -72, 20, "bottom"),
        ("CDC", 4, 0, 48, "bottom"),
        ("SerDes", 4, 70, 22, "bottom"),
    ]

    # Subtle dot matrix background on the right panel
    dots = []
    for gx in range(758, 1146, 22):
        for gy in range(62, 456, 22):
            dots.append(f'<circle cx="{gx}" cy="{gy}" r="1.15" fill="#cbd5e1" opacity="0.52"/>')

    # Edges between hubs and satellites
    edges = []
    hub_links = [(0, 1), (1, 2), (2, 3), (3, 4), (0, 2), (1, 3), (1, 4)]
    for a, b in hub_links:
        x1, y1 = domains[a][3], domains[a][4]
        x2, y2 = domains[b][3], domains[b][4]
        edges.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#94a3b8" stroke-width="2" opacity="0.42"/>')
        mx, my = x1 + (x2 - x1) * 0.56, y1 + (y2 - y1) * 0.56
        edges.append(f'<circle cx="{mx:.1f}" cy="{my:.1f}" r="3.4" fill="{domains[a][2]}"/>')

    sat_nodes = []
    for label, hi, dx, dy, lpos in sats:
        hx, hy, col = domains[hi][3], domains[hi][4], domains[hi][2]
        sx, sy = hx + dx, hy + dy
        ly = sy - 10 if lpos == "top" else sy + 17
        edges.append(f'<line x1="{hx}" y1="{hy}" x2="{sx}" y2="{sy}" stroke="#cbd5e1" stroke-width="1.4" opacity="0.78"/>')
        sat_nodes.append(
            f'<circle cx="{sx}" cy="{sy}" r="4.5" fill="#ffffff" stroke="{col}" stroke-width="2"/>'
            f'<text x="{sx}" y="{ly}" text-anchor="middle" font-size="12" font-weight="700" fill="#475569">{html.escape(label)}</text>'
        )

    hub_nodes = []
    for i, (en, zh, col, x, y) in enumerate(domains):
        is_lit = i == 1
        fill = col if is_lit else "#ffffff"
        tcol = "#ffffff" if is_lit else col
        scol = "rgba(255,255,255,0.88)" if is_lit else "#64748b"
        r = 33 if is_lit else 29
        glow = f'<circle cx="{x}" cy="{y}" r="{r + 10}" fill="{col}" opacity="0.14"/>' if is_lit else ""
        hub_nodes.append(
            f'{glow}<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" stroke="{col}" stroke-width="3"/>'
            f'<text x="{x}" y="{y - 1}" text-anchor="middle" font-size="15.5" font-weight="800" fill="{tcol}">{html.escape(en)}</text>'
            f'<text x="{x}" y="{y + 15}" text-anchor="middle" font-size="11" font-weight="600" fill="{scol}">{html.escape(zh)}</text>'
        )

    # Five domain color pills arranged cleanly in two balanced rows (3 + 2), well left of x=742
    pills = []
    pill_rows = [domains[:3], domains[3:]]
    row_ys = [392, 434]
    for row_idx, row in enumerate(pill_rows):
        px = 64
        py = row_ys[row_idx]
        for en, zh, col, _, _ in row:
            lbl = f"{en} · {zh}"
            pw = len(en) * 9 + len(zh) * 14 + 44
            pills.append(
                f'<rect x="{px}" y="{py}" width="{pw}" height="32" rx="16" fill="#ffffff" stroke="#e2e8f0" stroke-width="1.3"/>'
                f'<circle cx="{px + 16}" cy="{py + 16}" r="5.5" fill="{col}"/>'
                f'<text x="{px + 29}" y="{py + 21}" font-size="13.5" font-weight="700" fill="#334155">{html.escape(lbl)}</text>'
            )
            px += pw + 10

    # Bottom big-number strip (data-driven)
    stats_items = [
        (str(st["total_nodes"]), "概念节点 · Nodes"),
        (str(st["concept_count"]), "节互动课 · Lessons"),
        (str(st["total_quizzes"]), "道判分题 · Quizzes"),
        (str(st["total_pages"]), "页五卷教材 · Pages"),
        (str(st["sim_count"]), "个物理仿真 · Sims"),
    ]
    stat_svg = []
    sx0 = 64
    step_x = 166
    for idx, (val, cap) in enumerate(stats_items):
        x = sx0 + idx * step_x
        stat_svg.append(
            f'<text x="{x}" y="546" font-size="44" font-weight="900" fill="#0f172a" letter-spacing="-1.2">{html.escape(val)}</text>'
            f'<text x="{x}" y="572" font-size="13.5" font-weight="600" fill="#64748b">{html.escape(cap)}</text>'
        )

    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630" viewBox="0 0 1200 630">
  <defs>
    <linearGradient id="bgGrad" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#ffffff"/>
      <stop offset="55%" stop-color="#f8fafc"/>
      <stop offset="100%" stop-color="#eef2ff"/>
    </linearGradient>
    <linearGradient id="brandGrad" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#3b5bdb"/>
      <stop offset="52%" stop-color="#7c3aed"/>
      <stop offset="100%" stop-color="#db2777"/>
    </linearGradient>
    <linearGradient id="topBar" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#d97706"/>
      <stop offset="25%" stop-color="#3b5bdb"/>
      <stop offset="50%" stop-color="#0d9488"/>
      <stop offset="75%" stop-color="#db2777"/>
      <stop offset="100%" stop-color="#7c3aed"/>
    </linearGradient>
  </defs>
  <style>
    text {{ font-family: "Noto Sans CJK SC", "PingFang SC", "Hiragino Sans GB", -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; }}
  </style>

  <rect width="1200" height="630" fill="url(#bgGrad)"/>
  <rect x="0" y="0" width="1200" height="8" fill="url(#topBar)"/>

  <!-- Right constellation card -->
  <rect x="742" y="46" width="414" height="420" rx="26" fill="#ffffff" stroke="#e2e8f0" stroke-width="1.5"/>
  {''.join(dots)}
  {''.join(edges)}
  {''.join(sat_nodes)}
  {''.join(hub_nodes)}
  <text x="949" y="451" text-anchor="middle" font-size="12" font-weight="700" fill="#94a3b8" letter-spacing="0.4">{st["total_nodes"]} NODES · {st["edge_count"]} PREREQ EDGES · 5 VOLUMES</text>

  <!-- Brand header -->
  <g transform="translate(64, 48)">
    <rect width="42" height="42" rx="11" fill="#0f172a"/>
    <path d="M11 30 21 12 31 30" fill="none" stroke="#ffffff" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"/>
    <circle cx="11" cy="30" r="3.6" fill="#d97706"/>
    <circle cx="16" cy="21" r="3.2" fill="#0d9488"/>
    <circle cx="21" cy="12" r="3.8" fill="#3b5bdb"/>
    <circle cx="26" cy="21" r="3.2" fill="#7c3aed"/>
    <circle cx="31" cy="30" r="3.6" fill="#db2777"/>
    <text x="56" y="29" font-size="25" font-weight="900" fill="#0f172a" letter-spacing="-0.6">SiliconPath</text>
    <rect x="208" y="8" width="236" height="27" rx="13.5" fill="#eef2ff" stroke="#c7d2fe" stroke-width="1"/>
    <text x="326" y="26" text-anchor="middle" font-size="12.5" font-weight="800" fill="#3b5bdb">OPEN-SOURCE IC TEXTBOOK</text>
  </g>

  <!-- Manifesto hero -->
  <text x="64" y="192" font-size="72" font-weight="900" fill="#0f172a" letter-spacing="-2">人人都能利用 <tspan fill="url(#brandGrad)">AI</tspan></text>
  <text x="64" y="278" font-size="72" font-weight="900" fill="#0f172a" letter-spacing="-2">设计<tspan fill="url(#brandGrad)">芯片</tspan></text>
  <text x="64" y="334" font-size="28" font-weight="800" fill="#334155" letter-spacing="-0.4">Everyone can design chips with AI.</text>
  <text x="64" y="368" font-size="17" font-weight="500" fill="#64748b">高中生直通前沿芯片架构 · 概念图谱 · 按需微切片 · 交互仿真 · 即时判分</text>

  <!-- Five domain color pills (2 clean rows) -->
  {''.join(pills)}

  <!-- Bottom divider & data-driven stats -->
  <line x1="64" y1="488" x2="1156" y2="488" stroke="#e2e8f0" stroke-width="1.5"/>
  {''.join(stat_svg)}

  <!-- URL footer right -->
  <rect x="898" y="514" width="258" height="54" rx="13" fill="#0f172a"/>
  <text x="1027" y="536" text-anchor="middle" font-size="11.5" font-weight="700" fill="#94a3b8" letter-spacing="0.4">FREE &amp; OPEN · 5 VOLUMES</text>
  <text x="1027" y="556" text-anchor="middle" font-size="13.5" font-weight="800" fill="#ffffff">ai4icer.github.io/siliconpath</text>
</svg>
'''
    ET.fromstring(svg)
    return svg


def render_png(svg_path, png_path):
    chrome = shutil.which("google-chrome") or shutil.which("chromium") or shutil.which("chromium-browser")
    if not chrome:
        raise RuntimeError("No Chromium/Chrome binary found to rasterize OG SVG to PNG.")
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False, encoding="utf-8") as tf:
        tf.write(
            "<!DOCTYPE html><html><head><meta charset='utf-8'>"
            "<style>html,body{margin:0;padding:0;width:1200px;height:630px;overflow:hidden;background:#fff;}"
            "img{display:block;width:1200px;height:630px;}</style></head>"
            f"<body><img src='file://{svg_path.resolve()}'></body></html>"
        )
        html_path = pathlib.Path(tf.name)
    try:
        subprocess.run(
            [
                chrome,
                "--headless=new",
                "--no-sandbox",
                "--disable-gpu",
                "--hide-scrollbars",
                "--force-device-scale-factor=1",
                "--window-size=1200,630",
                "--virtual-time-budget=1500",
                f"--screenshot={png_path}",
                f"file://{html_path.resolve()}",
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    finally:
        html_path.unlink(missing_ok=True)

    raw = png_path.read_bytes()
    assert raw[:8] == b"\x89PNG\r\n\x1a\n", "Invalid PNG signature"
    w, h = struct.unpack(">II", raw[16:24])
    assert (w, h) == (1200, 630), f"Expected 1200x630 PNG, got {w}x{h}"
    return w, h, len(raw)


def main():
    st = load_live_stats()
    svg = build_svg(st)
    OUT_SVG.write_text(svg, encoding="utf-8")
    w, h, nbytes = render_png(OUT_SVG, OUT_PNG)
    print(
        f"OK: wrote {OUT_SVG.relative_to(ROOT)} & {OUT_PNG.relative_to(ROOT)} "
        f"({w}x{h}, {nbytes} bytes; nodes={st['total_nodes']}, lessons={st['concept_count']}, "
        f"quizzes={st['total_quizzes']}, pages={st['total_pages']}, sims={st['sim_count']})"
    )


if __name__ == "__main__":
    main()
