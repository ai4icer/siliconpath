#!/usr/bin/env python3
"""Generate pure-Python vector SVG diagrams for SiliconPath web lessons (site/figs/*.svg).

Zero external dependencies (stdlib only), zero AI bitmaps, deterministic XML output.
Usage: python3 tools/make_site_figs.py
"""
import html
import math
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "site" / "figs"

BG = "#fbfaf7"
CARD = "#ffffff"
INK = "#17203a"
INK_SOFT = "#33415f"
MUTED = "#5b6a8c"
LINE = "#cfc9ba"
GRID = "#ebe7dc"
BLUE = "#0b6bcb"
BLUE_SOFT = "#eaf3fd"
ORANGE = "#c2410c"
ORANGE_SOFT = "#fff7ed"
GREEN = "#15803d"
GREEN_SOFT = "#edf9f1"
AMBER = "#b45309"
FONT = "-apple-system, BlinkMacSystemFont, 'Noto Sans CJK SC', 'PingFang SC', sans-serif"


def esc(s):
    return html.escape(str(s), quote=True)


def svg_wrap(w, h, title, body):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
        f'width="{w}" height="{h}" role="img" aria-label="{esc(title)}" '
        f'style="font-family:{FONT};background:{CARD};border-radius:10px">\n'
        f'<defs>\n'
        f'  <marker id="arrB" viewBox="0 0 10 8" refX="9" refY="4" markerWidth="6.5" markerHeight="5.5" orient="auto">'
        f'<path d="M0,0 L10,4 L0,8 Z" fill="{BLUE}"/></marker>\n'
        f'  <marker id="arrO" viewBox="0 0 10 8" refX="9" refY="4" markerWidth="6.5" markerHeight="5.5" orient="auto">'
        f'<path d="M0,0 L10,4 L0,8 Z" fill="{ORANGE}"/></marker>\n'
        f'  <marker id="arrG" viewBox="0 0 10 8" refX="9" refY="4" markerWidth="6.5" markerHeight="5.5" orient="auto">'
        f'<path d="M0,0 L10,4 L0,8 Z" fill="{GREEN}"/></marker>\n'
        f'  <marker id="arrK" viewBox="0 0 10 8" refX="9" refY="4" markerWidth="6.5" markerHeight="5.5" orient="auto">'
        f'<path d="M0,0 L10,4 L0,8 Z" fill="{INK_SOFT}"/></marker>\n'
        f'</defs>\n'
        f'<rect x="0.5" y="0.5" width="{w-1}" height="{h-1}" rx="10" fill="{BG}" stroke="{LINE}"/>\n'
        f'{body}\n'
        f'</svg>\n'
    )


def box(x, y, w, h, label, sub="", fill=CARD, stroke=BLUE, tx_color=INK, sw=1.6):
    lines = [
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'
    ]
    if sub:
        lines.append(
            f'<text x="{x+w/2}" y="{y+h/2-4}" text-anchor="middle" font-size="12.5" font-weight="700" fill="{tx_color}">{esc(label)}</text>'
        )
        lines.append(
            f'<text x="{x+w/2}" y="{y+h/2+13}" text-anchor="middle" font-size="10.2" fill="{MUTED}">{esc(sub)}</text>'
        )
    else:
        lines.append(
            f'<text x="{x+w/2}" y="{y+h/2+4}" text-anchor="middle" font-size="12.5" font-weight="700" fill="{tx_color}">{esc(label)}</text>'
        )
    return "\n".join(lines)


def txt(x, y, s, size=11.5, color=INK, weight="400", anchor="start"):
    return f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-size="{size}" font-weight="{weight}" fill="{color}">{esc(s)}</text>'


def line(x1, y1, x2, y2, color=INK_SOFT, sw=1.6, dash="", marker=""):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    m = f' marker-end="url(#{marker})"' if marker else ""
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" stroke-width="{sw}"{d}{m}/>'


def polyline(pts, color=BLUE, sw=2.2, dash=""):
    p = " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<polyline points="{p}" fill="none" stroke="{color}" stroke-width="{sw}"{d}/>'


def inductor_h(x1, y, x2, loops=4, r=6.5, color=INK):
    span = x2 - x1
    step = span / loops
    d = [f"M {x1:.1f} {y:.1f}"]
    for i in range(loops):
        xe = x1 + (i + 1) * step
        d.append(f"A {step/2:.1f} {r:.1f} 0 0 1 {xe:.1f} {y:.1f}")
    return f'<path d="{" ".join(d)}" fill="none" stroke="{color}" stroke-width="1.9"/>'


def inductor_v(x, y1, y2, loops=4, r=6.5, color=INK):
    span = y2 - y1
    step = span / loops
    d = [f"M {x:.1f} {y1:.1f}"]
    for i in range(loops):
        ye = y1 + (i + 1) * step
        d.append(f"A {r:.1f} {step/2:.1f} 0 0 1 {x:.1f} {ye:.1f}")
    return f'<path d="{" ".join(d)}" fill="none" stroke="{color}" stroke-width="1.9"/>'


def cap_v(x, y1, y2, plate=14, color=INK):
    mid = (y1 + y2) / 2
    g = 3.5
    return "\n".join([
        line(x, y1, x, mid - g, color, 1.8),
        line(x - plate / 2, mid - g, x + plate / 2, mid - g, color, 2.2),
        line(x - plate / 2, mid + g, x + plate / 2, mid + g, color, 2.2),
        line(x, mid + g, x, y2, color, 1.8),
    ])


def cap_h(x1, x2, y, plate=14, color=INK):
    mid = (x1 + x2) / 2
    g = 3.5
    return "\n".join([
        line(x1, y, mid - g, y, color, 1.8),
        line(mid - g, y - plate / 2, mid - g, y + plate / 2, color, 2.2),
        line(mid + g, y - plate / 2, mid + g, y + plate / 2, color, 2.2),
        line(mid + g, y, x2, y, color, 1.8),
    ])


def gnd(x, y, color=INK_SOFT):
    return "\n".join([
        line(x - 10, y, x + 10, y, color, 1.8),
        line(x - 6, y + 4.5, x + 6, y + 4.5, color, 1.5),
        line(x - 2.5, y + 9, x + 2.5, y + 9, color, 1.2),
    ])


# =========================================================================
# 4 ADC Diagrams
# =========================================================================

def make_adc_sar_cdac():
    parts = [
        txt(22, 28, "4-bit 二进制权重电容阵列（CDAC）与逐次逼近轨迹", 14.5, INK, "700"),
        txt(22, 46, "例：V_ref = 1.6 V, V_in = 1.0 V → 逐拍试探 0.8 / 1.2 / 1.0 / 1.1 V → 输出码字 1010", 11, MUTED),
        # Left: CDAC block diagram
        f'<rect x="20" y="64" width="380" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 86, "电荷再分配 SAR 核心（1 个比较器复用 N 拍）", 11.5, BLUE, "700"),
        # Top plate bus
        line(64, 134, 290, 134, INK, 2.2),
        txt(52, 130, "V_in", 10.5, BLUE, "700", "end"),
        line(54, 134, 72, 134, BLUE, 2.0),
        f'<circle cx="76" cy="134" r="3.5" fill="{CARD}" stroke="{BLUE}" stroke-width="1.8"/>',
        txt(76, 118, "S/H", 9.5, BLUE, "600", "middle"),
    ]
    # Binary caps: 8C, 4C, 2C, 1C, 1C(dummy)
    caps = [("8C", "MSB", 96, BLUE), ("4C", "B2", 136, INK_SOFT), ("2C", "B1", 176, INK_SOFT), ("C", "LSB", 216, INK_SOFT), ("C", "Dmy", 254, MUTED)]
    for lbl, bit, cx, col in caps:
        parts.append(cap_v(cx, 134, 198, plate=18, color=col))
        parts.append(txt(cx, 214, lbl, 10.5, col, "700", "middle"))
        parts.append(txt(cx, 228, bit, 9.2, MUTED, "400", "middle"))
        if bit != "Dmy":
            parts.append(f'<rect x="{cx-14}" y="238" width="28" height="20" rx="4" fill="{ORANGE_SOFT}" stroke="{ORANGE}" stroke-width="1.1"/>')
            parts.append(txt(cx, 252, "SW", 9.0, ORANGE, "700", "middle"))
        else:
            parts.append(gnd(cx, 238, MUTED))
            parts.append(line(cx, 232, cx, 238, MUTED, 1.4))
    parts.append(txt(162, 278, "底板按判决切至 V_ref 或 GND（MSB 8C 失配最敏感）", 9.5, MUTED, "400", "middle"))
    # Comparator triangle
    parts.append(f'<polygon points="300,114 300,174 352,144" fill="{BLUE_SOFT}" stroke="{BLUE}" stroke-width="1.9"/>')
    parts.append(txt(308, 139, "−", 12, BLUE, "700"))
    parts.append(txt(308, 156, "+", 12, BLUE, "700"))
    parts.append(line(290, 134, 300, 134, INK, 1.8))
    parts.append(line(274, 154, 300, 154, MUTED, 1.5))
    parts.append(txt(272, 158, "V_cm", 8.8, MUTED, "600", "end"))
    parts.append(line(352, 144, 384, 144, BLUE, 1.8, marker="arrB"))
    parts.append(txt(374, 136, "判决", 9.5, BLUE, "700", "middle"))
    # SAR control logic box + feedback
    parts.append(box(296, 206, 90, 44, "SAR 逻辑", "逐次逼近状态机", ORANGE_SOFT, ORANGE, ORANGE, 1.5))
    parts.append(f'<polyline points="384,144 392,144 392,228 386,228" fill="none" stroke="{ORANGE}" stroke-width="1.6" marker-end="url(#arrO)"/>')
    parts.append(f'<polyline points="296,248 232,248" fill="none" stroke="{ORANGE}" stroke-width="1.5" marker-end="url(#arrO)"/>')

    # Right: Binary search waveform (V_ref = 1.6 V, V_in = 1.0 V)
    gx, gy, gw, gh = 420, 64, 320, 236
    parts.append(f'<rect x="{gx}" y="{gy}" width="{gw}" height="{gh}" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>')
    parts.append(txt(gx + 16, gy + 22, "4 拍二分试探波形（码字 1010）", 11.5, ORANGE, "700"))
    px, py, pw, ph = gx + 46, gy + 44, gw - 66, 152
    def mv(v): return py + ph - (v / 1.6) * ph
    for v in [0.0, 0.4, 0.8, 1.2, 1.6]:
        yy = mv(v)
        parts.append(line(px, yy, px + pw, yy, GRID, 1.0))
        parts.append(txt(px - 6, yy + 3.5, f"{v:.1f}V", 9.5, MUTED, "400", "end"))
    # Target V_in = 1.0 V dashed green
    parts.append(line(px, mv(1.0), px + pw, mv(1.0), GREEN, 1.7, "5 4"))
    parts.append(f'<rect x="{px+4}" y="{mv(1.0)-16:.1f}" width="64" height="13" rx="3" fill="{CARD}" opacity="0.92"/>')
    parts.append(txt(px + 6, mv(1.0) - 6, "V_in = 1.0 V", 9.4, GREEN, "700", "start"))
    # Step DAC trial trajectory
    steps = [(0, 0.8, "B3=1"), (1, 1.2, "B2=0"), (2, 1.0, "B1=1"), (3, 1.1, "B0=0")]
    sw = pw / 4
    pts = []
    for i, v, lbl in steps:
        x0, x1 = px + i * sw, px + (i + 1) * sw
        yy = mv(v)
        pts.extend([(x0, yy), (x1, yy)])
        parts.append(f'<circle cx="{(x0+x1)/2:.1f}" cy="{yy:.1f}" r="4" fill="{ORANGE}"/>')
        label_y = yy - 10 if v >= 1.0 else yy + 15
        parts.append(txt((x0 + x1) / 2, label_y, f"{v:.1f}V", 9.4, ORANGE, "700", "middle"))
        parts.append(txt((x0 + x1) / 2, py + ph + 16, f"T{i+1}", 9.6, INK_SOFT, "600", "middle"))
        parts.append(txt((x0 + x1) / 2, py + ph + 30, lbl, 9.6, BLUE, "700", "middle"))
    parts.append(polyline(pts, BLUE, 2.3))
    parts.append(line(px, py, px, py + ph, INK_SOFT, 1.4))
    parts.append(line(px, py + ph, px + pw, py + ph, INK_SOFT, 1.4))
    return svg_wrap(760, 320, "4-bit SAR CDAC 架构与逐次逼近波形", "\n".join(parts))


def make_adc_pipeline_stage():
    parts = [
        txt(22, 28, "Pipeline ADC 1.5-bit/级 MDAC 余差特性与失调冗余", 14.5, INK, "700"),
        txt(22, 46, "V_res = 2 V_in − d · (V_ref/2)，阈值 ±V_ref/4，允许子比较器高达 ±V_ref/8 大失调而不溢出", 11, MUTED),
        # Left: block diagram
        f'<rect x="20" y="64" width="330" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 86, "单级 1.5-bit 流水线模块（MDAC + 子 ADC）", 11.5, BLUE, "700"),
        box(38, 114, 96, 46, "子 ADC", "2 个比较器", ORANGE_SOFT, ORANGE, ORANGE, 1.5),
        box(38, 198, 96, 46, "1.5-bit DAC", "输出 d·V_ref/2", BLUE_SOFT, BLUE, BLUE, 1.5),
        f'<circle cx="176" cy="180" r="16" fill="{CARD}" stroke="{INK}" stroke-width="1.7"/>',
        txt(176, 184, "Σ", 14, INK, "700", "middle"),
        txt(167, 173, "+", 10, GREEN, "700", "middle"),
        txt(167, 193, "−", 11, ORANGE, "700", "middle"),
        box(218, 157, 108, 46, "余差放大 ×2", "闭环 MDAC", GREEN_SOFT, GREEN, GREEN, 1.6),
        line(24, 137, 38, 137, BLUE, 1.7, marker="arrB"),
        f'<polyline points="26,137 26,180 160,180" fill="none" stroke="{BLUE}" stroke-width="1.7" marker-end="url(#arrB)"/>',
        line(86, 160, 86, 198, ORANGE, 1.6, marker="arrO"),
        f'<polyline points="134,137 318,137 318,118" fill="none" stroke="{ORANGE}" stroke-width="1.4" stroke-dasharray="4 3"/>',
        txt(228, 129, "数字码 d ∈ {−1, 0, +1} → 数字纠错", 9.6, ORANGE, "700", "middle"),
        f'<polyline points="134,221 176,221 176,196" fill="none" stroke="{BLUE}" stroke-width="1.6" marker-end="url(#arrB)"/>',
        line(192, 180, 218, 180, INK_SOFT, 1.7, marker="arrK"),
        line(326, 180, 346, 180, GREEN, 1.9, marker="arrG"),
        txt(336, 172, "V_res", 9.5, GREEN, "700", "middle"),
        txt(184, 278, "注：首样本延迟 = 级数，稳态吞吐率 = 每周期 1 样本", 9.8, MUTED, "400", "middle"),

        # Right: Residue transfer plot
        f'<rect x="370" y="64" width="370" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(386, 86, "1.5-bit 余差传输曲线（归一化 V_ref = 1.0 V）", 11.5, ORANGE, "700"),
    ]
    px, py, pw, ph = 420, 108, 294, 152
    def mx(v): return px + (v + 0.5) * pw
    def my(v): return py + ph - (v + 0.5) * ph
    # Green safe window [-0.5, 0.5]
    parts.append(f'<rect x="{px}" y="{py}" width="{pw}" height="{ph}" fill="{GREEN_SOFT}" opacity="0.55"/>')
    for v in [-0.5, -0.25, 0.0, 0.25, 0.5]:
        xx, yy = mx(v), my(v)
        parts.append(line(xx, py, xx, py + ph, GRID, 1.0))
        parts.append(line(px, yy, px + pw, yy, GRID, 1.0))
        parts.append(txt(xx, py + ph + 14, f"{v:+.2f}" if v != 0 else "0", 9.2, MUTED, "400", "middle"))
        parts.append(txt(px - 6, yy + 3.5, f"{v:+.2f}" if v != 0 else "0", 9.2, MUTED, "400", "end"))
    # Threshold dashed lines at +/-0.25
    parts.append(line(mx(-0.25), py, mx(-0.25), py + ph, ORANGE, 1.2, "4 3"))
    parts.append(line(mx(0.25), py, mx(0.25), py + ph, ORANGE, 1.2, "4 3"))
    # Axes
    parts.append(line(px, my(0), px + pw, my(0), INK_SOFT, 1.2))
    parts.append(line(mx(0), py, mx(0), py + ph, INK_SOFT, 1.2))
    # 3 residue segments: d=-1 [-0.5,-0.25], d=0 [-0.25,0.25], d=+1 [0.25,0.5]
    parts.append(polyline([(mx(-0.5), my(-0.5)), (mx(-0.25), my(0.0))], BLUE, 2.6))
    parts.append(polyline([(mx(-0.25), my(-0.5)), (mx(0.25), my(0.5))], BLUE, 2.6))
    parts.append(polyline([(mx(0.25), my(0.0)), (mx(0.5), my(0.5))], BLUE, 2.6))
    # Highlight redundancy jump headroom
    parts.append(txt(mx(-0.375), py + 15, "d = −1", 10, BLUE, "700", "middle"))
    parts.append(txt(mx(0.0), py + 15, "d = 0", 10, BLUE, "700", "middle"))
    parts.append(txt(mx(0.375), py + 15, "d = +1", 10, BLUE, "700", "middle"))
    parts.append(txt(mx(0.30), my(-0.30), "±V_ref/8", 9.6, GREEN, "700", "middle"))
    parts.append(txt(mx(0.30), my(-0.42), "失调容限", 9.2, GREEN, "600", "middle"))
    parts.append(txt(px + pw / 2, py + ph + 30, "输入电压 V_in / V_ref", 10, INK_SOFT, "600", "middle"))
    return svg_wrap(760, 320, "1.5-bit 流水线 MDAC 余差曲线", "\n".join(parts))


def make_adc_sdm_loop():
    parts = [
        txt(22, 28, "一阶/二阶 Sigma-Delta 调制器环路与噪声整形频谱", 14.5, INK, "700"),
        txt(22, 46, "信号近似原样通过 STF ≈ 1，1-bit 量化误差 E 被高通 NTF = (1 − z⁻¹)^L 推向带外并由数字抽取滤除", 11, MUTED),
        # Top: loop block diagram
        f'<rect x="20" y="64" width="720" height="122" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 120, "X(z)", 11.5, BLUE, "700"),
        line(64, 116, 104, 116, BLUE, 2.0, marker="arrB"),
        f'<circle cx="120" cy="116" r="15" fill="{CARD}" stroke="{INK}" stroke-width="1.7"/>',
        txt(120, 121, "Σ", 14, INK, "700", "middle"),
        txt(110, 109, "+", 10, GREEN, "700", "middle"),
        txt(129, 134, "−", 11, ORANGE, "700", "middle"),
        line(135, 116, 174, 116, INK_SOFT, 1.8, marker="arrK"),
        box(176, 92, 128, 48, "环路滤波器 H(z)", "如 1/(1−z⁻¹) 积分", BLUE_SOFT, BLUE, BLUE, 1.6),
        line(304, 116, 344, 116, INK_SOFT, 1.8, marker="arrK"),
        f'<circle cx="360" cy="116" r="15" fill="{ORANGE_SOFT}" stroke="{ORANGE}" stroke-width="1.7"/>',
        txt(360, 121, "Σ", 14, ORANGE, "700", "middle"),
        line(360, 76, 360, 101, ORANGE, 1.7, marker="arrO"),
        txt(370, 88, "量化噪声 E(z)", 10.2, ORANGE, "700"),
        line(375, 116, 424, 116, INK_SOFT, 1.8, marker="arrK"),
        box(426, 92, 92, 48, "1-bit 量化器", "高速 f_s = OSR·2B", ORANGE_SOFT, ORANGE, ORANGE, 1.6),
        line(518, 116, 566, 116, GREEN, 2.0, marker="arrG"),
        box(568, 92, 132, 48, "数字抽取 LPF", "切除带外推高噪声", GREEN_SOFT, GREEN, GREEN, 1.6),
        line(700, 116, 730, 116, GREEN, 2.0, marker="arrG"),
        txt(714, 106, "Y_out", 10, GREEN, "700", "middle"),
        # Feedback DAC path
        f'<polyline points="536,116 536,164 410,164" fill="none" stroke="{ORANGE}" stroke-width="1.7"/>',
        box(274, 148, 136, 32, "1-bit 反馈 DAC (天然线性)", "", ORANGE_SOFT, ORANGE, ORANGE, 1.4),
        f'<polyline points="274,164 120,164 120,131" fill="none" stroke="{ORANGE}" stroke-width="1.7" marker-end="url(#arrO)"/>',
        # Bottom: conceptual PSD plot
        f'<rect x="20" y="198" width="720" height="108" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 218, "概念频谱对比：信号带（绿色）内的噪声被大幅压低", 11.2, INK, "700"),
    ]
    px, py, pw, ph = 52, 226, 650, 58
    # Green signal band
    bw_w = 110
    parts.append(f'<rect x="{px}" y="{py}" width="{bw_w}" height="{ph}" fill="{GREEN_SOFT}"/>')
    parts.append(line(px + bw_w, py, px + bw_w, py + ph, GREEN, 1.4, "4 3"))
    parts.append(txt(px + bw_w / 2, py + ph + 15, "信号带宽 B (f_s/2·OSR)", 9.6, GREEN, "700", "middle"))
    parts.append(txt(px + pw - 20, py + ph + 15, "f_s / 2", 9.6, MUTED, "600", "middle"))
    # Curves: L=0 flat, L=1 (+20 dB/dec), L=2 (+40 dB/dec)
    parts.append(line(px, py + 30, px + pw, py + 30, MUTED, 1.5, "5 4"))
    parts.append(txt(px + pw - 6, py + 25, "L=0 平坦 (+3 dB/oct)", 9.3, MUTED, "600", "end"))
    pts1, pts2 = [], []
    for i in range(120):
        u = (i + 1) / 120
        xx = px + u * pw
        ntf1 = 2 * math.sin(math.pi * u / 2)
        ntf2 = ntf1 * ntf1
        y1 = min(py + ph - 3, max(py + 6, py + 24 - 16 * math.log10(max(ntf1, 0.02))))
        y2 = min(py + ph - 3, max(py + 6, py + 20 - 16 * math.log10(max(ntf2, 0.008))))
        pts1.append((xx, y1))
        pts2.append((xx, y2))
    parts.append(polyline(pts1, BLUE, 2.0))
    parts.append(polyline(pts2, ORANGE, 2.3))
    parts.append(txt(px + 260, py + 15, "L=2 NTF (+40 dB/dec, +15 dB/oct)", 9.6, ORANGE, "700"))
    parts.append(txt(px + 185, py + 43, "L=1 (+20 dB/dec, +9 dB/oct)", 9.6, BLUE, "700"))
    # Signal spike
    parts.append(line(px + 38, py + ph, px + 38, py + 6, GREEN, 3.0))
    parts.append(txt(px + 44, py + 15, "有用信号", 9.4, GREEN, "700"))
    parts.append(line(px, py + ph, px + pw, py + ph, INK_SOFT, 1.2))
    parts.append(line(px, py, px, py + ph, INK_SOFT, 1.2))
    return svg_wrap(760, 320, "Sigma-Delta 调制器环路与噪声整形频谱", "\n".join(parts))


def make_adc_ti_spurs():
    parts = [
        txt(22, 28, "4 通道Time-Interleaved ADC (TI-ADC)时钟相位与失配杂散频谱", 14.5, INK, "700"),
        txt(22, 46, "等效采样率 f_s,eff = M · f_s,ch；通道失配产生固定偏移杂散与输入镜像杂散", 11, MUTED),
        # Left: 4-phase sampling architecture
        f'<rect x="20" y="64" width="290" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 86, "4 路轮询交替采样（相位差 T_s/4）", 11.5, BLUE, "700"),
    ]
    for i in range(4):
        yy = 104 + i * 44
        parts.append(line(36, yy + 15, 76, yy + 15, BLUE, 1.6, marker="arrB"))
        parts.append(box(78, yy, 118, 30, f"CH{i+1} · f_s/4", f"φ = {i*90}°", BLUE_SOFT if i % 2 == 0 else ORANGE_SOFT, BLUE if i % 2 == 0 else ORANGE, INK, 1.3))
        parts.append(line(196, yy + 15, 232, yy + 15, INK_SOFT, 1.4, marker="arrK"))
    parts.append(txt(34, 100, "V_in", 9.6, BLUE, "700"))
    parts.append(box(234, 128, 60, 116, "MUX", "拼合", GREEN_SOFT, GREEN, GREEN, 1.6))
    parts.append(txt(165, 288, "注：每路开关仍须覆盖全输入带宽 f_in", 9.6, MUTED, "400", "middle"))

    # Right: Spur spectrum (M=4, f_s=10 GS/s -> f_s/4 = 2.5 GHz, f_in = 0.8 GHz)
    gx, gy, gw, gh = 330, 64, 410, 236
    parts.append(f'<rect x="{gx}" y="{gy}" width="{gw}" height="{gh}" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>')
    parts.append(txt(gx + 16, gy + 22, "交织失配杂散位置示意（M=4, f_s=10 GS/s, f_in=0.8 GHz）", 11, ORANGE, "700"))
    px, py, pw, ph = gx + 38, gy + 44, gw - 58, 148
    parts.append(line(px, py + ph, px + pw, py + ph, INK_SOFT, 1.3))
    parts.append(line(px, py, px, py + ph, INK_SOFT, 1.3))
    def fx(f): return px + (f / 5.0) * pw
    # Noise floor
    parts.append(line(px, py + ph - 16, px + pw, py + ph - 16, GRID, 1.5))
    # Signal f_in = 0.8
    parts.append(line(fx(0.8), py + ph, fx(0.8), py + 24, BLUE, 3.4))
    parts.append(txt(fx(0.8), py + 17, "信号 f_in", 9.5, BLUE, "700", "middle"))
    # Offset spur at f_s/4 = 2.5 GHz
    parts.append(line(fx(2.5), py + ph, fx(2.5), py + 62, ORANGE, 2.8))
    parts.append(txt(fx(2.5), py + 54, "Offset 失配", 9.2, ORANGE, "700", "middle"))
    parts.append(txt(fx(2.5), py + 42, "f_s / M", 9.0, ORANGE, "600", "middle"))
    # Gain / Skew spurs at f_s/4 +/- f_in = 1.7, 3.3 GHz and f_s/2 - f_in = 4.2 GHz
    for sp, lbl in [(1.7, "f_s/M−f_in"), (3.3, "f_s/M+f_in"), (4.2, "f_s/2−f_in")]:
        parts.append(line(fx(sp), py + ph, fx(sp), py + 82, GREEN, 2.6))
        parts.append(txt(fx(sp), py + 74, "Gain/Skew", 8.5, GREEN, "700", "middle"))
        parts.append(txt(fx(sp), py + ph + 28, lbl, 8.3, GREEN, "600", "middle"))
    for tick in [0, 1.0, 2.5, 4.0, 5.0]:
        parts.append(txt(fx(tick), py + ph + 14, f"{tick:.1f}G", 8.8, MUTED, "400", "middle"))
    parts.append(txt(px + pw / 2, py + ph + 44, "频率（第一奈奎斯特区 0 ~ f_s/2）", 9.8, INK_SOFT, "600", "middle"))
    return svg_wrap(760, 320, "4 通道 Time-Interleaved ADC 架构与杂散频谱", "\n".join(parts))


# =========================================================================
# 4 RF Diagrams
# =========================================================================

def make_rf_friis_chain():
    parts = [
        txt(22, 28, "RF 接收机 Friis 级联噪声系数与 IIP3 预算（例：T = 290 K）", 14.5, INK, "700"),
        txt(22, 46, "前级损耗 1.5 dB 直接抬高后续全部噪声；LNA 增益压低混频器 NF，却同时放大阻塞考验 IIP3", 11, MUTED),
        f'<rect x="20" y="64" width="720" height="104" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        # Chain boxes
        txt(36, 121, "天线", 11, INK_SOFT, "700"),
        line(62, 117, 94, 117, BLUE, 2.0, marker="arrB"),
        box(96, 86, 126, 62, "SAW 滤波器", "损耗 1.5 dB | F=1.41", ORANGE_SOFT, ORANGE, ORANGE, 1.5),
        line(222, 117, 258, 117, BLUE, 2.0, marker="arrB"),
        box(260, 86, 138, 62, "LNA 低噪放大", "G=16 dB | NF=2.0 dB", BLUE_SOFT, BLUE, BLUE, 1.7),
        line(398, 117, 434, 117, BLUE, 2.0, marker="arrB"),
        box(436, 86, 136, 62, "下变频混频器", "NF=11 dB | IIP3=+10", GREEN_SOFT, GREEN, GREEN, 1.5),
        line(572, 117, 608, 117, BLUE, 2.0, marker="arrB"),
        box(610, 86, 112, 62, "基带 / ADC", "滤波与数字化", CARD, INK_SOFT, INK, 1.4),
        # Bottom: cumulative NF contribution bars
        f'<rect x="20" y="180" width="720" height="126" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 202, "线性噪声因子 F_tot = 1.413 + 0.826 + 0.411 = 2.650  →  级联总 NF = 4.23 dB", 11.8, INK, "700"),
    ]
    bx, by, bw, bh = 36, 218, 688, 36
    total_f = 2.650
    segs = [
        (1.413, ORANGE, "滤波器贡献 F₁ = 1.413 (53.3%)"),
        (0.826, BLUE, "LNA 贡献 (F₂−1)/G₁ = 0.826 (31.2%)"),
        (0.411, GREEN, "混频器 0.411 (15.5%)"),
    ]
    cur = bx
    for val, col, lbl in segs:
        sw = (val / total_f) * bw
        parts.append(f'<rect x="{cur:.1f}" y="{by}" width="{sw:.1f}" height="{bh}" fill="{col}" opacity="0.88" stroke="{CARD}" stroke-width="1.5"/>')
        parts.append(txt(cur + sw / 2, by + 22, lbl, 9.8, "#ffffff", "700", "middle"))
        cur += sw
    parts.append(txt(36, 278, "关键直觉：把 1.5 dB 损耗放在 LNA 前，等于同时恶化了 NF（直接+1.5 dB）并把 LNA 与混频器噪声除以 0.708。", 10.5, INK_SOFT))
    parts.append(txt(36, 295, "反之：若盲目把 LNA 增益从 16 dB 拉到 24 dB，混频器噪声贡献降到 0.065，但级联 IIP3 会暴跌约 8 dB！", 10.2, ORANGE, "600"))
    return svg_wrap(760, 320, "RF 接收机 Friis 级联噪声预算", "\n".join(parts))


def make_rf_lna_degen():
    parts = [
        txt(22, 28, "源极电感退化共源共栅 LNA：无物理电阻生成 50 Ω 实部", 14.5, INK, "700"),
        txt(22, 46, "Z_in(s) = s(L_g + L_s) + 1/(sC_gs) + (g_m/C_gs)·L_s；谐振处 Re(Z_in) = ω_T·L_s = 50 Ω", 11, MUTED),
        # Left: Schematic
        f'<rect x="20" y="64" width="380" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 86, "Cascode LNA 原理示意（忽略 C_gd）", 11.5, BLUE, "700"),
        # VDD rail
        line(240, 96, 336, 96, ORANGE, 2.2),
        txt(288, 90, "V_DD", 10, ORANGE, "700", "middle"),
        # Load inductor L_d + R_L tank
        inductor_v(288, 96, 138, loops=4, r=6, color=INK),
        txt(302, 120, "L_d 负载谐振", 9.6, INK_SOFT),
        line(288, 138, 288, 152, INK, 1.7),
        line(288, 144, 344, 144, GREEN, 1.9, marker="arrG"),
        txt(350, 148, "V_out", 10.5, GREEN, "700"),
        # Cascode M2
        line(268, 152, 268, 184, INK, 2.0),
        line(273, 152, 273, 184, INK, 2.2),
        line(273, 156, 288, 156, INK, 1.7),
        line(273, 180, 288, 180, INK, 1.7),
        line(288, 152, 288, 156, INK, 1.7),
        line(232, 168, 268, 168, INK_SOFT, 1.6),
        txt(228, 172, "V_b2", 9.5, MUTED, "600", "end"),
        txt(296, 172, "M₂ (共栅隔离)", 9.6, INK_SOFT),
        line(288, 180, 288, 198, INK, 1.7),
        # Input NMOS M1
        line(268, 198, 268, 230, BLUE, 2.2),
        line(273, 198, 273, 230, BLUE, 2.4),
        line(273, 202, 288, 202, INK, 1.7),
        line(273, 226, 288, 226, INK, 1.7),
        line(288, 198, 288, 202, INK, 1.7),
        txt(296, 218, "M₁ (g_m, C_gs)", 9.8, BLUE, "700"),
        # C_gs visual annotation
        line(242, 214, 242, 242, BLUE, 1.1, "3 2"),
        line(242, 242, 288, 242, BLUE, 1.1, "3 2"),
        f'<rect x="247" y="226" width="26" height="12" rx="2" fill="{CARD}"/>',
        txt(260, 235, "C_gs", 9.0, BLUE, "700", "middle"),
        # Source inductor L_s to GND
        line(288, 226, 288, 238, INK, 1.7),
        inductor_v(288, 238, 276, loops=4, r=6, color=ORANGE),
        txt(302, 261, "L_s (0.40 nH)", 9.8, ORANGE, "700"),
        line(288, 276, 288, 284, INK, 1.7),
        gnd(288, 284),
        # Gate match L_g from R_S=50
        txt(44, 218, "V_in", 10.2, BLUE, "700", "end"),
        f'<rect x="52" y="206" width="44" height="16" rx="3" fill="{ORANGE_SOFT}" stroke="{ORANGE}" stroke-width="1.4"/>',
        txt(74, 218, "50Ω", 9.2, ORANGE, "700", "middle"),
        line(46, 214, 52, 214, BLUE, 1.7),
        line(96, 214, 134, 214, INK, 1.7),
        inductor_h(134, 214, 218, loops=4, r=7, color=BLUE),
        txt(176, 198, "L_g (4.67 nH)", 9.8, BLUE, "700", "middle"),
        line(218, 214, 268, 214, INK, 1.7),

        # Right: Key equations & 5 GHz design example
        f'<rect x="420" y="64" width="320" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(436, 88, "5.0 GHz 设计速算（无损理想模型）", 11.8, ORANGE, "700"),
        box(436, 102, 288, 42, "1. 实部匹配：Re(Z_in) = g_m·L_s / C_gs", "无物理热噪声电阻，避免 NF 直接恶化 ≥ 3 dB", BLUE_SOFT, BLUE, BLUE, 1.3),
        box(436, 154, 288, 42, "2. 谐振抵消：ω₀ = 1 / √[(L_g+L_s)C_gs]", "令输入虚部归零，并借串联谐振被动抬高跨导电流", GREEN_SOFT, GREEN, GREEN, 1.3),
        box(436, 206, 288, 42, "3. 参数示例（g_m=25 mS, C_gs=200 fF）", "L_s = 0.40 nH（可用键合线提供），L_g = 4.67 nH", ORANGE_SOFT, ORANGE, ORANGE, 1.3),
        txt(436, 272, "工程提醒：M₂ 共栅级屏蔽 C_gd 密勒反馈，否则", 10.2, INK_SOFT),
        txt(436, 289, "不仅破坏 S₁₁/S₁₂ 隔离度，还极易引发输入端自激！", 10.2, ORANGE, "600"),
    ]
    return svg_wrap(760, 320, "源极电感退化 LNA 架构与阻抗匹配方程", "\n".join(parts))


def make_rf_zero_low_if():
    parts = [
        txt(22, 28, "超外差镜像折叠 vs Zero-IF / Low-IF I/Q 正交接收架构", 14.5, INK, "700"),
        txt(22, 46, "Zero-IF省掉昂贵片外镜像滤波器，代价转为 DC 失调、1/f 噪声与 IIP2；Low-IF绕开 DC 但需高 IRR", 11, MUTED),
        # Top: Heterodyne image problem
        f'<rect x="20" y="64" width="720" height="104" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 86, "传统超外差：实混频无法区分 f_LO ± f_IF（必须先用片外滤波器打掉镜像）", 11.2, ORANGE, "700"),
        line(46, 144, 340, 144, INK_SOFT, 1.3),
        # Image, LO, RF spikes
        line(110, 144, 110, 106, ORANGE, 3.0),
        txt(110, 100, "镜像 f_IM", 9.4, ORANGE, "700", "middle"),
        line(186, 144, 186, 114, MUTED, 2.0, "4 3"),
        txt(186, 108, "f_LO", 9.4, MUTED, "700", "middle"),
        line(262, 144, 262, 100, BLUE, 3.2),
        txt(262, 95, "有用信号 f_RF", 9.4, BLUE, "700", "middle"),
        txt(186, 158, "f_IF = f_RF − f_LO = f_LO − f_IM", 9.2, MUTED, "600", "middle"),
        line(356, 120, 412, 120, INK_SOFT, 1.7, marker="arrK"),
        txt(384, 112, "实混频", 9.4, INK_SOFT, "600", "middle"),
        # Collapsed IF spectrum
        line(430, 144, 710, 144, INK_SOFT, 1.3),
        line(520, 144, 520, 102, BLUE, 3.4),
        line(528, 144, 528, 108, ORANGE, 3.0),
        txt(524, 96, "f_IF 处信号与镜像彻底重叠！", 9.6, ORANGE, "700", "middle"),
        txt(570, 158, "频率", 9.2, MUTED, "400", "middle"),

        # Bottom: Zero-IF / Low-IF I/Q block diagram
        f'<rect x="20" y="180" width="720" height="126" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 202, "正交 I/Q 架构（Zero-IF: f_LO=f_RF；Low-IF: f_IF 略大于 0 躲开 DC / 1/f）", 11.2, BLUE, "700"),
        box(40, 224, 78, 42, "LNA", "射频放大", BLUE_SOFT, BLUE, BLUE, 1.5),
        line(118, 245, 148, 245, BLUE, 1.8),
        f'<polyline points="148,245 148,220 184,220" fill="none" stroke="{BLUE}" stroke-width="1.7" marker-end="url(#arrB)"/>',
        f'<polyline points="148,245 148,270 184,270" fill="none" stroke="{BLUE}" stroke-width="1.7" marker-end="url(#arrB)"/>',
        box(186, 206, 94, 28, "I 混频 ×cos", "", BLUE_SOFT, BLUE, BLUE, 1.4),
        box(186, 256, 94, 28, "Q 混频 ×sin", "", ORANGE_SOFT, ORANGE, ORANGE, 1.4),
        line(280, 220, 316, 220, BLUE, 1.6, marker="arrB"),
        line(280, 270, 316, 270, ORANGE, 1.6, marker="arrO"),
        box(318, 206, 98, 28, "LPF + ADC (I)", "", GREEN_SOFT, GREEN, GREEN, 1.4),
        box(318, 256, 98, 28, "LPF + ADC (Q)", "", GREEN_SOFT, GREEN, GREEN, 1.4),
        line(416, 220, 456, 220, GREEN, 1.6, marker="arrG"),
        line(416, 270, 456, 270, GREEN, 1.6, marker="arrG"),
        box(458, 212, 114, 66, "数字复数处理", "镜像抑制 + 校准", CARD, INK_SOFT, INK, 1.5),
        box(592, 212, 130, 66, "失配限制 IRR", "ε=2%, Δθ=1.5° → 35.7 dB", ORANGE_SOFT, ORANGE, ORANGE, 1.4),
        txt(36, 297, "工程权衡：Direct-RF Sampling跳过模拟混频器直连 GS/s ADC，灵活性最高但抖动与功耗压力转移给 PLL 与 ADC。", 9.9, MUTED),
    ]
    return svg_wrap(760, 320, "超外差镜像与Zero-IF / Low-IF I/Q 收发架构", "\n".join(parts))


def make_rf_pa_classes():
    parts = [
        txt(22, 28, "射频功率放大器（PA）：漏极电流导通角与回退效率曲线", 14.5, INK, "700"),
        txt(22, 46, "理想峰值漏极效率：Class-A 50% | Class-B π/4≈78.5%；高 PAPR 信号需 Doherty 抬高 6 dB 回退效率", 11, MUTED),
        # Left: Current conduction waveforms
        f'<rect x="20" y="64" width="330" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 86, "归一化漏极电压 V_D 与电流 I_D 波形（反相减交叠）", 11.2, BLUE, "700"),
    ]
    px, py, pw, ph = 48, 106, 280, 152
    parts.append(line(px, py + ph / 2, px + pw, py + ph / 2, GRID, 1.0))
    parts.append(line(px, py + ph, px + pw, py + ph, INK_SOFT, 1.2))
    parts.append(line(px, py, px, py + ph, INK_SOFT, 1.2))
    v_pts, ia_pts, ib_pts = [], [], []
    for i in range(101):
        u = i / 100
        th = u * 2 * math.pi
        xx = px + u * pw
        v_val = 0.5 - 0.45 * math.sin(th)
        ia_val = 0.5 + 0.42 * math.sin(th)
        ib_val = 0.08 + 0.85 * max(0.0, math.sin(th))
        v_pts.append((xx, py + ph - v_val * ph))
        ia_pts.append((xx, py + ph - ia_val * ph))
        ib_pts.append((xx, py + ph - ib_val * ph))
    parts.append(polyline(v_pts, ORANGE, 2.2, "5 3"))
    parts.append(polyline(ia_pts, MUTED, 1.9))
    parts.append(polyline(ib_pts, BLUE, 2.4))
    parts.append(txt(px + 68, py + 18, "Class-B I_D (θ=180°)", 9.4, BLUE, "700"))
    parts.append(txt(px + 178, py + 122, "Class-A I_D (360°)", 9.2, MUTED, "600"))
    parts.append(txt(px + 180, py + 24, "V_D 摆幅（反相）", 9.3, ORANGE, "700"))
    parts.append(txt(px + pw / 2, py + ph + 20, "射频相位角 θ (0 → 2π)", 9.8, INK_SOFT, "600", "middle"))

    # Right: Efficiency vs Output Power Back-off (OBO)
    gx, gy, gw, gh = 370, 64, 370, 236
    parts.append(f'<rect x="{gx}" y="{gy}" width="{gw}" height="{gh}" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>')
    parts.append(txt(gx + 16, gy + 22, "效率 η_D 随输出功率回退（OBO）变化趋势（理想模型）", 11, ORANGE, "700"))
    qx, qy, qw, qh = gx + 48, gy + 44, gw - 68, 148
    def ox(obo): return qx + ((12 - obo) / 12) * qw  # left=-12 dB, right=0 dB peak
    def ey(eta): return qy + qh - (eta / 100.0) * qh
    for e in [0, 25, 50, 75, 100]:
        parts.append(line(qx, ey(e), qx + qw, ey(e), GRID, 1.0))
        parts.append(txt(qx - 6, ey(e) + 3.5, f"{e}%", 9.2, MUTED, "400", "end"))
    for obo in [12, 9, 6, 3, 0]:
        parts.append(line(ox(obo), qy, ox(obo), qy + qh, GRID, 1.0))
        parts.append(txt(ox(obo), qy + qh + 15, f"−{obo}" if obo > 0 else "0 dB", 9.1, MUTED, "400", "middle"))
    parts.append(line(qx, qy, qx, qy + qh, INK_SOFT, 1.3))
    parts.append(line(qx, qy + qh, qx + qw, qy + qh, INK_SOFT, 1.3))
    # Curves
    pa_pts, pb_pts, pd_pts = [], [], []
    for i in range(61):
        obo = 12 * (1 - i / 60)
        lin_v = 10 ** (-obo / 20)
        lin_p = 10 ** (-obo / 10)
        ea = 50.0 * lin_p
        eb = 78.54 * lin_v
        # Ideal Doherty: peaks at OBO=6 dB and OBO=0 dB
        if obo >= 6.0:
            ed = 78.54 * (2 * lin_v)
        else:
            ed = 78.54 * ((2 * lin_p) / (3 * lin_v - 1)) if (3 * lin_v - 1) > 0.1 else 78.54
        ed = max(0, min(78.54, ed))
        pa_pts.append((ox(obo), ey(ea)))
        pb_pts.append((ox(obo), ey(eb)))
        pd_pts.append((ox(obo), ey(ed)))
    parts.append(polyline(pa_pts, MUTED, 2.0, "4 3"))
    parts.append(polyline(pb_pts, BLUE, 2.3))
    parts.append(polyline(pd_pts, GREEN, 2.5))
    parts.append(line(ox(6), qy, ox(6), qy + qh, GREEN, 1.1, "3 3"))
    parts.append(txt(ox(6), qy + 11, "6 dB 回退", 8.8, GREEN, "700", "middle"))
    parts.append(txt(qx + 6, ey(76), "Doherty 双峰平台", 9.3, GREEN, "700"))
    parts.append(txt(qx + 22, ey(33), "Class-B (39.3%@-6dB)", 9.0, BLUE, "700"))
    parts.append(txt(qx + 42, ey(14), "Class-A (50% 峰)", 9.0, MUTED, "600"))
    parts.append(txt(qx + qw / 2, qy + qh + 30, "相对饱和峰值的输出功率回退 OBO", 9.8, INK_SOFT, "600", "middle"))
    return svg_wrap(760, 320, "RF 功率放大器波形与回退效率曲线", "\n".join(parts))


# =========================================================================
# 4 Digital & Systems Diagrams
# =========================================================================

def make_dig_sta_paths():
    parts = [
        txt(22, 28, "STA（Static Timing Analysis）：建立（Setup）与保持（Hold）路径窗口", 14.5, INK, "700"),
        txt(22, 46, "Setup 约束下一拍时钟沿（降频可修）；Hold 约束同一拍沿（与 T_clk 无关，只能插延时修）", 11, MUTED),
        f'<rect x="20" y="64" width="720" height="104" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        box(46, 86, 84, 52, "FF1 发射", "CLK → Q", BLUE_SOFT, BLUE, BLUE, 1.6),
        line(130, 112, 184, 112, BLUE, 2.0, marker="arrB"),
        txt(157, 104, "t_cq", 9.6, BLUE, "700", "middle"),
        box(186, 86, 210, 52, "组合逻辑云 + 互连 RC", "最大延时 t_comb,max | 最小 t_comb,min", ORANGE_SOFT, ORANGE, ORANGE, 1.5),
        line(396, 112, 460, 112, BLUE, 2.0, marker="arrB"),
        txt(428, 104, "D_in", 9.6, BLUE, "700", "middle"),
        box(462, 86, 84, 52, "FF2 捕获", "t_setup / t_hold", GREEN_SOFT, GREEN, GREEN, 1.6),
        box(572, 86, 148, 52, "Clock Skew", "t_skew = t_cap − t_launch", CARD, INK_SOFT, INK, 1.4),
        line(88, 152, 88, 138, INK_SOFT, 1.6, marker="arrK"),
        line(504, 152, 504, 138, INK_SOFT, 1.6, marker="arrK"),
        txt(296, 158, "发射时钟 CLK₁ ──(t_launch)──┐                  └──(t_cap)── 捕获时钟 CLK₂", 9.8, MUTED, "600", "middle"),

        # Bottom: timing waveform showing setup & hold windows
        f'<rect x="20" y="180" width="720" height="126" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 202, "时序裕量波形（例：T_clk = 1000 ps，Slack_setup = +40 ps）", 11.2, INK, "700"),
        # Clock edges at x=120 and x=580
        polyline([(60, 240), (120, 240), (120, 216), (260, 216), (260, 240), (580, 240), (580, 216), (690, 216)], BLUE, 2.0),
        txt(74, 232, "CLK", 9.6, BLUE, "700"),
        line(120, 212, 120, 290, BLUE, 1.1, "4 3"),
        line(580, 212, 580, 290, BLUE, 1.1, "4 3"),
        txt(120, 298, "Edge 0 (发射 + 保持检查)", 9.2, BLUE, "700", "middle"),
        txt(580, 298, "Edge 1 (T_clk 后建立检查)", 9.2, BLUE, "700", "middle"),
        # Hold hazard zone around Edge 0
        f'<rect x="120" y="252" width="52" height="24" fill="{ORANGE_SOFT}" stroke="{ORANGE}" stroke-width="1.2"/>',
        txt(146, 268, "t_hold", 8.9, ORANGE, "700", "middle"),
        # Data valid bar
        f'<rect x="178" y="252" width="332" height="24" fill="{GREEN_SOFT}" stroke="{GREEN}" stroke-width="1.3"/>',
        txt(344, 268, "安全到达窗口（新数据稳定）", 9.8, GREEN, "700", "middle"),
        # Setup window before Edge 1
        f'<rect x="526" y="252" width="54" height="24" fill="{ORANGE_SOFT}" stroke="{ORANGE}" stroke-width="1.2"/>',
        txt(553, 268, "t_setup", 8.9, ORANGE, "700", "middle"),
        # Slack arrow
        line(510, 264, 526, 264, BLUE, 2.2),
        txt(518, 249, "+Slack", 8.8, BLUE, "700", "middle"),
        txt(650, 268, "t_skew<0 压缩窗口", 9.1, ORANGE, "600", "middle"),
    ]
    return svg_wrap(760, 320, "静态时序分析建立与保持路径窗口", "\n".join(parts))


def make_dig_cdc_fifo():
    parts = [
        txt(22, 28, "CDC（Clock-Domain Crossing）：2-FF 同步器与格雷码异步 FIFO", 14.5, INK, "700"),
        txt(22, 46, "MTBF 随决议窗口 T_res 指数飙升；多位总线禁止并行 2-FF，必须用单比特翻转格雷码或握手", 11, MUTED),
        # Left: 2-FF synchronizer + metastability ridge sketch
        f'<rect x="20" y="64" width="368" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(36, 86, "单比特 CDC：两级同步器（严禁在中间插组合逻辑！）", 11, BLUE, "700"),
        box(36, 110, 74, 50, "FF_src", "域 CLK_A", ORANGE_SOFT, ORANGE, ORANGE, 1.4),
        line(110, 135, 148, 135, ORANGE, 1.9, marker="arrO"),
        txt(129, 127, "异步", 9.0, ORANGE, "700", "middle"),
        box(150, 110, 86, 50, "FF1 同步", "给足 T_res", BLUE_SOFT, BLUE, BLUE, 1.6),
        line(236, 135, 278, 135, GREEN, 2.0, marker="arrG"),
        txt(257, 127, "纯净直连", 8.8, GREEN, "700", "middle"),
        box(280, 110, 86, 50, "FF2 同步", "域 CLK_B", GREEN_SOFT, GREEN, GREEN, 1.6),
        # Potential ridge curve
        txt(204, 186, "亚稳态势能脊（ridge）：像竖立的硬币随机滑向 0 或 1", 9.6, INK_SOFT, "600", "middle"),
        polyline([(66 + i * 2.76, 258 - 46 * math.exp(-((i - 50) / 14) ** 2)) for i in range(101)], ORANGE, 2.3),
        f'<circle cx="204" cy="212" r="5" fill="{ORANGE}" stroke="{CARD}" stroke-width="1.4"/>',
        txt(106, 248, "稳定 '0'", 9.6, BLUE, "700", "middle"),
        txt(302, 248, "稳定 '1'", 9.6, GREEN, "700", "middle"),
        txt(204, 282, "MTBF = exp(T_res / τ_m) / (T₀ · f_clk · f_data)", 10.0, INK, "700", "middle"),

        # Right: Gray-code async FIFO
        f'<rect x="404" y="64" width="336" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        txt(420, 86, "多位总线 CDC：格雷码指针异步 FIFO", 11, GREEN, "700"),
        box(420, 108, 138, 42, "写时钟域 CLK_A", "写指针 → 格雷码", ORANGE_SOFT, ORANGE, ORANGE, 1.3),
        box(584, 108, 138, 42, "读时钟域 CLK_B", "读指针 → 格雷码", BLUE_SOFT, BLUE, BLUE, 1.3),
        box(470, 174, 204, 48, "双端口 SRAM 阵列", "数据留原地，只跨时钟域传指针", GREEN_SOFT, GREEN, GREEN, 1.5),
        line(489, 150, 515, 174, ORANGE, 1.6, marker="arrO"),
        line(653, 150, 625, 174, BLUE, 1.6, marker="arrB"),
        box(420, 240, 302, 42, "格雷码相邻态仅变 1 bit（防错采样）", "000 → 001 → 011 → 010 → 110 → 111 → 101 → 100", CARD, INK_SOFT, INK, 1.3),
    ]
    return svg_wrap(760, 320, "跨时钟域 2-FF 同步器与格雷码异步 FIFO", "\n".join(parts))


def make_dig_serdes_link():
    parts = [
        txt(22, 28, "高速 SerDes 链路均衡与CDR（Clock and Data Recovery）架构", 14.5, INK, "700"),
        txt(22, 46, "TX FFE 预加重 + RX CTLE 高频提升 + 1-Tap DFE 无噪消拖尾 + CDR 自动对齐眼图中心", 11, MUTED),
        f'<rect x="20" y="64" width="720" height="148" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        box(36, 94, 108, 56, "TX FFE", "3-tap · Σ|c_k|=1", BLUE_SOFT, BLUE, BLUE, 1.6),
        line(144, 122, 174, 122, BLUE, 2.0, marker="arrB"),
        box(176, 94, 126, 56, "铜线 / 封装信道", "16–24 dB @ f_Nyq", ORANGE_SOFT, ORANGE, ORANGE, 1.6),
        line(302, 122, 332, 122, ORANGE, 2.0, marker="arrO"),
        box(334, 94, 108, 56, "RX CTLE", "高频抬升 + 放噪", BLUE_SOFT, BLUE, BLUE, 1.6),
        line(442, 122, 470, 122, BLUE, 2.0, marker="arrB"),
        f'<circle cx="486" cy="122" r="14" fill="{CARD}" stroke="{INK}" stroke-width="1.7"/>',
        txt(486, 126, "Σ", 13, INK, "700", "middle"),
        txt(478, 114, "+", 9.5, GREEN, "700", "middle"),
        txt(495, 139, "−", 10.5, ORANGE, "700", "middle"),
        line(500, 122, 534, 122, GREEN, 2.0, marker="arrG"),
        box(536, 94, 94, 56, "判决器", "BER 10⁻¹² 采样", GREEN_SOFT, GREEN, GREEN, 1.6),
        line(630, 122, 704, 122, GREEN, 2.0, marker="arrG"),
        txt(676, 112, "D_out[n]", 10.2, GREEN, "700", "middle"),
        # DFE feedback path
        f'<polyline points="656,122 656,184 584,184" fill="none" stroke="{ORANGE}" stroke-width="1.7"/>',
        box(488, 166, 96, 32, "1-Tap DFE (d₁)", "严控 1 UI 环路", ORANGE_SOFT, ORANGE, ORANGE, 1.4),
        f'<polyline points="488,184 486,184 486,136" fill="none" stroke="{ORANGE}" stroke-width="1.7" marker-end="url(#arrO)"/>',
        # CDR loop underneath right
        box(634, 162, 90, 38, "CDR 环路", "对齐眼图中心", CARD, BLUE, BLUE, 1.4),
        line(679, 162, 608, 150, BLUE, 1.3, "3 3", "arrB"),

        # Bottom summary strip
        f'<rect x="20" y="224" width="720" height="82" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        box(36, 238, 212, 54, "TX FFE 权衡", "压低 DC 摆幅换高频锐度（DE=6 dB）", CARD, BLUE, BLUE, 1.3),
        box(274, 238, 212, 54, "RX CTLE 权衡", "开眼明显，但放大高频噪声与串扰", CARD, ORANGE, ORANGE, 1.3),
        box(512, 238, 212, 54, "RX DFE + CDR", "零噪声放大抵消后拖尾；TJ=DJ+14.06·RJ", CARD, GREEN, GREEN, 1.3),
    ]
    return svg_wrap(760, 320, "高速 SerDes TX FFE / CTLE / DFE 与 CDR 架构", "\n".join(parts))


def make_dig_rtl_to_gds():
    parts = [
        txt(22, 28, "数字全芯片 RTL-to-GDSII 物理实现与多角签核闭环", 14.5, INK, "700"),
        txt(22, 46, "后仿/布线寄生、时钟偏斜与动态 IR 压降常吞噬 20–40% 周期，全角签核通过方可流片", 11, MUTED),
        f'<rect x="20" y="64" width="720" height="236" rx="10" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        # Row 1: Front-to-Back
        box(42, 92, 114, 54, "1. 综合 Synthesis", "RTL → 门级网表", BLUE_SOFT, BLUE, BLUE, 1.5),
        line(156, 119, 180, 119, BLUE, 1.8, marker="arrB"),
        box(182, 92, 114, 54, "2. 布局 Floorplan", "宏单元 / PDN / 管脚", BLUE_SOFT, BLUE, BLUE, 1.5),
        line(296, 119, 320, 119, BLUE, 1.8, marker="arrB"),
        box(322, 92, 114, 54, "3. 摆放与 CTS", "时钟树 / 拥塞控制", BLUE_SOFT, BLUE, BLUE, 1.5),
        line(436, 119, 460, 119, BLUE, 1.8, marker="arrB"),
        box(462, 92, 114, 54, "4. 布线 Routing", "寄生 RC / 串扰屏蔽", ORANGE_SOFT, ORANGE, ORANGE, 1.5),
        line(576, 119, 600, 119, ORANGE, 1.8, marker="arrO"),
        box(602, 92, 118, 54, "5. 寄生提取 PEX", "SPEF / DSPF 精确网表", ORANGE_SOFT, ORANGE, ORANGE, 1.5),
        # Down arrow to sign-off row
        f'<polyline points="661,146 661,182" fill="none" stroke="{GREEN}" stroke-width="2.0" marker-end="url(#arrG)"/>',
        # Row 2: Sign-off gates (right to left)
        box(516, 184, 204, 52, "MCMM STA + OCV/CPPR", "多角建立/保持 + 串扰 SI", GREEN_SOFT, GREEN, GREEN, 1.6),
        line(516, 210, 490, 210, GREEN, 1.8, marker="arrG"),
        box(284, 184, 204, 52, "EM / IR 动态压降", "电源完整性与片上退耦验证", GREEN_SOFT, GREEN, GREEN, 1.6),
        line(284, 210, 258, 210, GREEN, 1.8, marker="arrG"),
        box(42, 184, 214, 52, "DRC / LVS / DFT / CDC", "几何 / 网表一致 / 良率测试覆盖", GREEN_SOFT, GREEN, GREEN, 1.6),
        # ECO feedback loop
        f'<polyline points="149,184 149,164 519,164 519,146" fill="none" stroke="{ORANGE}" stroke-width="1.5" stroke-dasharray="5 3" marker-end="url(#arrO)"/>',
        txt(334, 159, "ECO 迭代修复：违例回流至摆放/换阈/加缓冲直至全角转绿", 9.6, ORANGE, "700", "middle"),
        # Bottom note
        box(42, 250, 678, 34, "硅前闭环准则：SV-RNM 加速全芯片回归（~数千倍）+ 模拟/RF 模块 SPICE/DSPF 原生签核 + 高 DFT 覆盖率压低 DPM", "", BG, LINE, INK_SOFT, 1.2),
    ]
    return svg_wrap(760, 320, "数字全芯片 RTL-to-GDSII 与多角签核闭环", "\n".join(parts))


GENERATORS = {
    "adc_sar_cdac.svg": make_adc_sar_cdac,
    "adc_pipeline_stage.svg": make_adc_pipeline_stage,
    "adc_sdm_loop.svg": make_adc_sdm_loop,
    "adc_ti_spurs.svg": make_adc_ti_spurs,
    "rf_friis_chain.svg": make_rf_friis_chain,
    "rf_lna_degen.svg": make_rf_lna_degen,
    "rf_zero_low_if.svg": make_rf_zero_low_if,
    "rf_pa_classes.svg": make_rf_pa_classes,
    "dig_sta_paths.svg": make_dig_sta_paths,
    "dig_cdc_fifo.svg": make_dig_cdc_fifo,
    "dig_serdes_link.svg": make_dig_serdes_link,
    "dig_rtl_to_gds.svg": make_dig_rtl_to_gds,
}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in GENERATORS.items():
        svg_text = fn()
        # Validate well-formed XML immediately
        ET.fromstring(svg_text)
        p = OUT / name
        p.write_text(svg_text, encoding="utf-8")
        print(f"wrote {p.relative_to(ROOT)} ({len(svg_text)} bytes)")
    print(f"base site figs: {len(GENERATORS)} valid SVGs")
    import make_more_site_figs
    make_more_site_figs.generate_all()
    print(f"total site/figs SVGs: {len(list(OUT.glob('*.svg')))}")


if __name__ == "__main__":
    main()
