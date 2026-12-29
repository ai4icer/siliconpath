#!/usr/bin/env python3
"""Deterministic pure-Python vector SVG generator for SiliconPath Volumes I–V (book/figs/*.svg).

Generates 35 multi-panel engineering schematics, Bode plots, waveforms, and spectra:
  - Vol 2 (PLL): fig17..fig20 (4 figs)
  - Vol 1 (Analog): fig_v1_11..fig_v1_16 (6 figs)
  - Vol 3 (ADC/DAC): fig_v3_1..fig_v3_10 (10 figs)
  - Vol 4 (RF): fig_v4_1..fig_v4_7 (7 figs)
  - Vol 5 (Digital & Systems): fig_v5_1..fig_v5_8 (8 figs)

Zero external dependencies (stdlib math/html/xml only), zero AI bitmaps.
"""
import html
import math
import xml.etree.ElementTree as ET
from pathlib import Path

BOOK_DIR = Path(__file__).resolve().parent
OUT = BOOK_DIR / "figs"
OUT.mkdir(parents=True, exist_ok=True)

BG = "#f8fafc"
CARD = "#ffffff"
INK = "#0f172a"
INK2 = "#334155"
MUT = "#64748b"
LINE = "#cbd5e1"
GRID = "#e2e8f0"
BLUE = "#2563eb"
BLUE_BG = "#eff6ff"
ORG = "#c2410c"
ORG_BG = "#fff7ed"
TEAL = "#0d9488"
TEAL_BG = "#f0fdfa"
GRN = "#15803d"
GRN_BG = "#f0fdf4"
RED = "#dc2626"
RED_BG = "#fef2f2"
PURP = "#7c3aed"
PURP_BG = "#f5f3ff"
AMB = "#d97706"
FONT = "Noto Sans CJK SC, -apple-system, BlinkMacSystemFont, sans-serif"


def esc(s):
    return html.escape(str(s), quote=True)


def wrap(w, h, title, subtitle, parts):
    head = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" '
        f'role="img" aria-label="{esc(title)}" style="font-family:{FONT};background:{CARD}">',
        f"<title>{esc(title)}</title>",
        "<defs>",
        f'  <marker id="aK" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{INK2}"/></marker>',
        f'  <marker id="aB" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{BLUE}"/></marker>',
        f'  <marker id="aO" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{ORG}"/></marker>',
        f'  <marker id="aG" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{GRN}"/></marker>',
        f'  <marker id="aR" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{RED}"/></marker>',
        f'  <marker id="aP" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{PURP}"/></marker>',
        "</defs>",
        f'<rect x="0.75" y="0.75" width="{w-1.5}" height="{h-1.5}" rx="10" fill="{BG}" stroke="{LINE}" stroke-width="1.2"/>',
        tx(20, 25, title, 13.5, INK, "700"),
        tx(20, 43, subtitle, 10.5, MUT),
    ]
    return "\n".join(head + parts + ["</svg>\n"])


def panel(x, y, w, h, heading, tag_color=BLUE):
    return "\n".join([
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        f'<rect x="{x+12}" y="{y+11}" width="3.5" height="13" rx="1.5" fill="{tag_color}"/>',
        tx(x + 21, y + 22, heading, 11.2, INK, "700"),
    ])


def tx(x, y, s, size=11, color=INK, weight="400", anchor="start"):
    return f'<text x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}" font-size="{size}" font-weight="{weight}" fill="{color}">{esc(s)}</text>'


def pill(x, y, w, h, s, fill=BLUE_BG, stroke=BLUE, color=BLUE, size=10.2):
    return "\n".join([
        f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{h/2:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="1.1"/>',
        tx(x + w / 2, y + h / 2 + 3.6, s, size, color, "700", "middle"),
    ])


def box(x, y, w, h, title, sub="", fill=CARD, stroke=BLUE, tc=INK, sw=1.5):
    out = [f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="7" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>']
    if sub:
        out.append(tx(x + w / 2, y + h / 2 - 3, title, 11.2, tc, "700", "middle"))
        out.append(tx(x + w / 2, y + h / 2 + 12, sub, 9.5, MUT, "400", "middle"))
    else:
        out.append(tx(x + w / 2, y + h / 2 + 4, title, 11.2, tc, "700", "middle"))
    return "\n".join(out)


def ln(x1, y1, x2, y2, color=INK2, sw=1.6, dash="", mk=""):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    m = f' marker-end="url(#{mk})"' if mk else ""
    return f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{color}" stroke-width="{sw}"{d}{m}/>'


def poly(pts, color=BLUE, sw=2.0, dash="", fill="none"):
    p = " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<polyline points="{p}" fill="{fill}" stroke="{color}" stroke-width="{sw}"{d} stroke-linejoin="round" stroke-linecap="round"/>'


def dot(x, y, r=3.2, fill=INK, stroke=""):
    st = f' stroke="{stroke}" stroke-width="1.3"' if stroke else ""
    return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{fill}"{st}/>'


def gnd(x, y, color=INK2):
    return "\n".join([
        ln(x - 9, y, x + 9, y, color, 1.7),
        ln(x - 5.5, y + 4.2, x + 5.5, y + 4.2, color, 1.4),
        ln(x - 2.2, y + 8.4, x + 2.2, y + 8.4, color, 1.2),
    ])


def res_h(x1, x2, y, label="", color=INK):
    xm = (x1 + x2) / 2
    rw = min(28.0, (x2 - x1) * 0.6)
    out = [
        ln(x1, y, xm - rw / 2, y, color, 1.6),
        f'<rect x="{xm-rw/2:.1f}" y="{y-6:.1f}" width="{rw:.1f}" height="12" rx="2" fill="{CARD}" stroke="{color}" stroke-width="1.6"/>',
        ln(xm + rw / 2, y, x2, y, color, 1.6),
    ]
    if label:
        out.append(tx(xm, y - 10, label, 9.8, color, "700", "middle"))
    return "\n".join(out)


def res_v(x, y1, y2, label="", color=INK):
    ym = (y1 + y2) / 2
    rh = min(28.0, (y2 - y1) * 0.6)
    out = [
        ln(x, y1, x, ym - rh / 2, color, 1.6),
        f'<rect x="{x-6:.1f}" y="{ym-rh/2:.1f}" width="12" height="{rh:.1f}" rx="2" fill="{CARD}" stroke="{color}" stroke-width="1.6"/>',
        ln(x, ym + rh / 2, x, y2, color, 1.6),
    ]
    if label:
        out.append(tx(x + 10, ym + 3.5, label, 9.8, color, "700"))
    return "\n".join(out)


def cap_v(x, y1, y2, label="", color=INK):
    ym = (y1 + y2) / 2
    g = 3.2
    out = [
        ln(x, y1, x, ym - g, color, 1.6),
        ln(x - 8, ym - g, x + 8, ym - g, color, 2.1),
        ln(x - 8, ym + g, x + 8, ym + g, color, 2.1),
        ln(x, ym + g, x, y2, color, 1.6),
    ]
    if label:
        out.append(tx(x + 11, ym + 3.5, label, 9.8, color, "700"))
    return "\n".join(out)


def cap_h(x1, x2, y, label="", color=INK):
    xm = (x1 + x2) / 2
    g = 3.2
    out = [
        ln(x1, y, xm - g, y, color, 1.6),
        ln(xm - g, y - 8, xm - g, y + 8, color, 2.1),
        ln(xm + g, y - 8, xm + g, y + 8, color, 2.1),
        ln(xm + g, y, x2, y, color, 1.6),
    ]
    if label:
        out.append(tx(xm, y - 11, label, 9.8, color, "700", "middle"))
    return "\n".join(out)


def ind_h(x1, x2, y, label="", loops=4, color=INK):
    step = (x2 - x1) / loops
    d = [f"M {x1:.1f} {y:.1f}"]
    for i in range(loops):
        d.append(f"A {step/2:.1f} 6 0 0 1 {x1+(i+1)*step:.1f} {y:.1f}")
    out = [f'<path d="{" ".join(d)}" fill="none" stroke="{color}" stroke-width="1.8"/>']
    if label:
        out.append(tx((x1 + x2) / 2, y - 10, label, 9.8, color, "700", "middle"))
    return "\n".join(out)


def ind_v(x, y1, y2, label="", loops=4, color=INK):
    step = (y2 - y1) / loops
    d = [f"M {x:.1f} {y1:.1f}"]
    for i in range(loops):
        d.append(f"A 6 {step/2:.1f} 0 0 1 {x:.1f} {y1+(i+1)*step:.1f}")
    out = [f'<path d="{" ".join(d)}" fill="none" stroke="{color}" stroke-width="1.8"/>']
    if label:
        out.append(tx(x + 10, (y1 + y2) / 2 + 3.5, label, 9.8, color, "700"))
    return "\n".join(out)


def axes(ox, oy, pw, ph, xlabel, ylabel):
    return "\n".join([
        ln(ox, oy, ox + pw, oy, MUT, 1.3, mk="aK"),
        ln(ox, oy, ox, oy - ph, MUT, 1.3, mk="aK"),
        tx(ox + pw, oy + 14, xlabel, 9.2, MUT, "600", "end"),
        tx(ox - 4, oy - ph - 6, ylabel, 9.2, MUT, "600", "start"),
    ])


def save(name, content):
    p = OUT / f"{name}.svg"
    p.write_text(content, encoding="utf-8")
    ET.parse(p)
    return p


# ============================================================================
# VOL 2 (PLL) NEW FIGURES: fig17..fig20
# ============================================================================

def gen_pll_extra():
    # fig17: CP mismatch -> V_ctrl ripple -> Reference spurs
    p = [
        panel(16, 54, 336, 210, "(a) 电荷泵上下电流失配与锁定时序", ORG),
        tx(30, 96, "UP 脉冲 (I_UP + ΔI)", 10, BLUE, "700"),
        poly([(138, 100), (168, 100), (168, 82), (190, 82), (190, 100), (250, 100), (250, 82), (272, 82), (272, 100), (332, 100)], BLUE, 1.8),
        tx(30, 134, "DN 脉冲 (-I_DN)", 10, ORG, "700"),
        poly([(138, 124), (168, 124), (168, 144), (195, 144), (195, 124), (250, 124), (250, 144), (277, 144), (277, 124), (332, 124)], ORG, 1.8),
        tx(30, 182, "V_ctrl(t) 周期纹波", 10, RED, "700"),
        ln(138, 182, 332, 182, GRID, 1.1, "3 3"),
        poly([(138, 182), (168, 182), (176, 166), (195, 186), (250, 182), (258, 166), (277, 186), (332, 182)], RED, 2.0),
        pill(32, 216, 302, 24, "净电荷为零，但每周期 T_ref 仍产生瞬态电压波纹 ΔV", ORG_BG, ORG, ORG, 9.6),

        panel(366, 54, 338, 210, "(b) 输出频谱：±f_ref 处的参考杂散边带", BLUE),
        axes(402, 224, 282, 132, "频率 f", "功率 (dBc)"),
        ln(540, 224, 540, 104, BLUE, 2.8, mk="aB"),
        tx(540, 97, "f_out (0 dBc)", 10, BLUE, "700", "middle"),
        ln(472, 224, 472, 174, RED, 2.3, mk="aR"),
        ln(608, 224, 608, 174, RED, 2.3, mk="aR"),
        tx(472, 239, "-f_ref", 9.5, RED, "700", "middle"),
        tx(608, 239, "+f_ref", 9.5, RED, "700", "middle"),
        ln(546, 106, 604, 106, MUT, 1.0, "3 2"),
        ln(608, 106, 608, 170, ORG, 1.3, mk="aO"),
        tx(616, 142, "Spur ≈ 20lg(K_VCO·ΔV / 2ω_ref)", 9.2, ORG, "700"),
    ]
    save("fig17-cp-nonideal", wrap(720, 278, "电荷泵非理想失配如何长成 ±f_ref 参考杂散", "锁定时平均净电荷为 0，但电流源脉宽/幅度不重合会调制 V_ctrl 形成离散边带", p))

    # fig18: Loop bandwidth noise optimum intersection
    p = [
        panel(16, 54, 434, 210, "(a) 带内噪声与带外 VCO 噪声的交叉点即最优带宽 f_opt", BLUE),
        axes(58, 228, 372, 138, "log10(频偏 Δf)", "L(Δf) [dBc/Hz]"),
        # In-band ref+CP flat then roll off; VCO -20 dB/dec
        poly([(66, 148), (230, 148), (320, 185), (408, 218)], ORG, 1.8, "5 3"),
        tx(92, 140, "带内底噪 (Ref+CP)×N²", 9.6, ORG, "700"),
        poly([(80, 102), (230, 148), (380, 196), (412, 206)], PURP, 1.8, "5 3"),
        tx(114, 106, "自由 VCO (-20 dB/dec)", 9.6, PURP, "700"),
        poly([(66, 146), (205, 146), (230, 141), (262, 154), (390, 198)], BLUE, 2.5),
        dot(230, 148, 4.5, GRN, CARD),
        ln(230, 148, 230, 228, GRN, 1.4, "3 3"),
        tx(230, 243, "f_c = f_opt (面积最小)", 9.8, GRN, "700", "middle"),
        tx(332, 165, "闭环总相噪包络", 10, BLUE, "700"),

        panel(464, 54, 240, 210, "(b) 带宽偏宽或偏窄的代价", ORG),
        box(480, 92, 208, 46, "f_c << f_opt（过窄）", "VCO 近端 1/f² 噪声失控泄漏", RED_BG, RED, RED),
        box(480, 148, 208, 46, "f_c = f_opt（交叉点）", "积分抖动 σ_t 取得全局极小值", GRN_BG, GRN, GRN),
        box(480, 204, 208, 46, "f_c >> f_opt（过宽）", "电荷泵/参考噪底过宽 + 杂散恶化", ORG_BG, ORG, ORG),
    ]
    save("fig18-loop-bw-opt", wrap(720, 278, "锁相环最优环路带宽 f_opt 的几何直觉", "把闭环切换点恰好放在“带内放大后参考噪底”与“自由 VCO 裙边”的交点处", p))

    # fig19: Flash inverter-chain TDC vs Vernier TDC
    p = [
        panel(16, 54, 338, 210, "(a) 反相器链 TDC：分辨率受限于单门延迟 t_inv", BLUE),
        tx(28, 106, "START", 10, BLUE, "700"),
        ln(68, 102, 92, 102, BLUE, 1.8, mk="aB"),
        box(94, 88, 46, 28, "τ_inv", "", BLUE_BG, BLUE),
        ln(140, 102, 160, 102, BLUE, 1.8, mk="aB"),
        box(162, 88, 46, 28, "τ_inv", "", BLUE_BG, BLUE),
        ln(208, 102, 228, 102, BLUE, 1.8, mk="aB"),
        box(230, 88, 46, 28, "τ_inv", "", BLUE_BG, BLUE),
        tx(28, 166, "STOP", 10, ORG, "700"),
        ln(68, 162, 304, 162, ORG, 1.6),
        box(100, 134, 34, 22, "DFF", "", CARD, INK2),
        box(168, 134, 34, 22, "DFF", "", CARD, INK2),
        box(236, 134, 34, 22, "DFF", "", CARD, INK2),
        ln(117, 116, 117, 134, INK2, 1.3),
        ln(185, 116, 185, 134, INK2, 1.3),
        ln(253, 116, 253, 134, INK2, 1.3),
        pill(34, 206, 302, 26, "最小刻度 Δt = τ_inv ≈ 10~20 ps (工艺硬上限)", BLUE_BG, BLUE, BLUE, 9.8),

        panel(368, 54, 336, 210, "(b) Vernier TDC：用两链延迟差突破门延迟", TEAL),
        tx(382, 104, "慢链 τ_1", 10, BLUE, "700"),
        box(436, 90, 56, 26, "15 ps", "", BLUE_BG, BLUE),
        box(506, 90, 56, 26, "15 ps", "", BLUE_BG, BLUE),
        box(576, 90, 56, 26, "15 ps", "", BLUE_BG, BLUE),
        tx(382, 156, "快链 τ_2", 10, TEAL, "700"),
        box(436, 142, 56, 26, "13 ps", "", TEAL_BG, TEAL),
        box(506, 142, 56, 26, "13 ps", "", TEAL_BG, TEAL),
        box(576, 142, 56, 26, "13 ps", "", TEAL_BG, TEAL),
        tx(642, 129, "每级追赶 2 ps!", 9.8, GRN, "700"),
        pill(384, 206, 304, 26, "有效分辨率 Δt = τ_1 - τ_2 ≈ 1~2 ps（提升 10 倍）", TEAL_BG, TEAL, TEAL, 9.8),
    ]
    save("fig19-tdc-vernier", wrap(720, 278, "TDC（Time-to-Digital Converter）：如何用皮秒尺子量相位", "就像游标卡尺用主尺与副尺格距差读出 0.1 mm，Vernier TDC 用两链延迟差突破单门极限", p))

    # fig20: Multi-level PLL modeling & verification pyramid
    p = [
        panel(16, 54, 688, 210, "锁相环三级建模与签核验证分工（速度 vs 物理保真度差 10,000 倍）", BLUE),
        box(42, 92, 196, 148, "L1 频域/相位域线性模型", "s 域 / z 域传递函数", BLUE_BG, BLUE, BLUE),
        tx(140, 186, "耗时：< 0.1 秒", 10, INK, "700", "middle"),
        tx(140, 205, "查：PM、带宽、总积分抖动", 9.5, MUT, "400", "middle"),
        tx(140, 222, "盲区：失锁滑周、毛刺", 9.5, RED, "600", "middle"),

        ln(242, 166, 262, 166, INK2, 1.8, mk="aK"),
        box(266, 92, 196, 148, "L2 事件驱动行为级模型", "Verilog-AMS / Python 边沿", TEAL_BG, TEAL, TEAL),
        tx(364, 186, "耗时：数秒 ~ 1 分钟", 10, INK, "700", "middle"),
        tx(364, 205, "查：AFC 选带、ΣΔ 小数杂散", 9.5, MUT, "400", "middle"),
        tx(364, 222, "可跑 10^6 参考周期 FFT", 9.5, GRN, "700", "middle"),

        ln(466, 166, 486, 166, INK2, 1.8, mk="aK"),
        box(490, 92, 192, 148, "L3 晶体管级 + 寄生提取", "Spectre PSS/Pnoise + DSPF", ORG_BG, ORG, ORG),
        tx(586, 186, "耗时：数小时 ~ 数天", 10, INK, "700", "middle"),
        tx(586, 205, "查：VCO 相噪、CP 死区/馈通", 9.5, MUT, "400", "middle"),
        tx(586, 222, "PVT 全角电学签核依据", 9.5, ORG, "700", "middle"),
    ]
    save("fig20-pll-verify-hierarchy", wrap(720, 278, "为什么不能直接用晶体管级 SPICE 仿真整颗锁相环？", "2.4 GHz 载波周期 417 ps 而锁定耗时 20 μs（差 5 万倍）：必须三层模型协同", p))


# ============================================================================
# VOL 1 (ANALOG) NEW FIGURES: fig_v1_11..fig_v1_16
# ============================================================================

def gen_vol1_extra():
    # fig_v1_11: Feedback loop + STB break + Phase margin Bode
    p = [
        panel(16, 54, 336, 214, "(a) 负反馈框图与环路断开测试（STB）", BLUE),
        tx(28, 120, "V_in", 10.5, INK, "700"),
        ln(58, 116, 86, 116, INK2, 1.7, mk="aK"),
        f'<circle cx="100" cy="116" r="13" fill="{CARD}" stroke="{BLUE}" stroke-width="1.7"/>',
        tx(100, 120, "Σ", 11, BLUE, "700", "middle"),
        tx(84, 108, "+", 10, GRN, "700"),
        tx(106, 141, "−", 11, RED, "700"),
        ln(113, 116, 156, 116, BLUE, 1.8, mk="aB"),
        box(158, 94, 96, 44, "开环放大 A(s)", "高增益、易温漂", BLUE_BG, BLUE),
        ln(254, 116, 326, 116, BLUE, 1.8, mk="aB"),
        tx(328, 106, "V_out", 10.5, BLUE, "700", "end"),
        dot(288, 116, 3.2, BLUE),
        ln(288, 116, 288, 192, INK2, 1.6),
        ln(288, 192, 242, 192, INK2, 1.6, mk="aK"),
        box(154, 172, 86, 40, "反馈网络 β", "无源电阻/电容比", TEAL_BG, TEAL),
        ln(154, 192, 100, 192, ORG, 1.6, "4 3"),
        ln(100, 192, 100, 130, ORG, 1.6, mk="aO"),
        tx(126, 182, "× STB 断点", 9.4, RED, "700", "middle"),
        pill(30, 230, 308, 24, "环路增益 T(s)=A(s)β >> 1 时，A_cl ≈ 1/β 仅取决于无源比值", BLUE_BG, BLUE, BLUE, 9.4),

        panel(366, 54, 338, 214, "(b) 波特图判稳：在 |T|=0 dB 处查相位离 -180° 多远", ORG),
        axes(412, 152, 272, 68, "", "|T| (dB)"),
        poly([(418, 96), (484, 96), (588, 152), (668, 206)], BLUE, 2.2),
        dot(588, 152, 4.0, BLUE, CARD),
        tx(592, 143, "ω_u (0 dB 交越)", 9.5, BLUE, "700"),
        axes(412, 244, 272, 68, "log ω", "∠T(jω)"),
        ln(412, 236, 678, 236, RED, 1.2, "4 3"),
        tx(446, 232, "-180° (正反馈自激红线)", 9.0, RED, "700"),
        poly([(418, 182), (476, 184), (588, 210), (668, 234)], ORG, 2.1),
        ln(588, 152, 588, 236, GRN, 1.3, "3 3"),
        ln(588, 235, 588, 212, GRN, 2.2, mk="aG"),
        tx(596, 224, "PM ≥ 60°", 10, GRN, "700"),
    ]
    save("fig_v1_11-feedback-loop", wrap(720, 282, "负反馈驯服增益漂移与相位裕度（PM）几何定义", "赶在相位跌到 -180° 变正反馈之前，先把环路增益 |T(jω)| 压到 0 dB 以下", p))

    # fig_v1_12: Miller compensation pole splitting + Rz nulling resistor
    p = [
        panel(16, 54, 336, 214, "(a) 两级运放跨接 C_c + R_z 消除前馈RHP Zero", BLUE),
        box(32, 114, 86, 52, "第一级 gm1", "高阻 R1, C1", BLUE_BG, BLUE),
        ln(118, 140, 198, 140, INK, 1.7),
        dot(154, 140, 3.2, INK),
        box(198, 114, 86, 52, "第二级 -gm2", "驱动大负载 CL", ORG_BG, ORG),
        ln(284, 140, 334, 140, INK, 1.7, mk="aK"),
        cap_v(314, 140, 206, "C_L", INK2),
        gnd(314, 206),
        # Miller feedback branch above
        ln(154, 140, 154, 92, PURP, 1.7),
        res_h(154, 224, 92, "R_z = 1/gm2", GRN),
        cap_h(224, 296, 92, "C_c (米勒)", PURP),
        ln(296, 92, 296, 140, PURP, 1.7),
        dot(296, 140, 3.2, PURP),
        tx(34, 232, "• 低频等效：第一级看到 (1+gm2·R2)·C_c 巨型电容", 9.6, INK2),
        tx(34, 250, "• 高频等效：C_c 把第二级栅漏短接成 1/gm2 低阻！", 9.6, GRN, "700"),

        panel(366, 54, 338, 214, "(b) 极点分裂：主极点左移、次极点右推分开！", ORG),
        axes(406, 224, 276, 128, "log f", "增益 (dB)"),
        # Uncompensated curve (dashed)
        poly([(412, 110), (496, 110), (546, 145), (620, 224)], MUT, 1.6, "4 3"),
        tx(536, 126, "未补偿：两极点挤在一起 (PM<15°)", 9.2, MUT, "600"),
        # Compensated curve
        poly([(412, 110), (446, 110), (586, 204), (636, 238)], BLUE, 2.4),
        dot(446, 110, 3.8, BLUE),
        dot(500, 110, 3.2, MUT),
        ln(494, 102, 452, 102, BLUE, 1.6, mk="aB"),
        tx(472, 95, "fp1 左移", 9.2, BLUE, "700", "middle"),
        dot(546, 145, 3.2, MUT),
        dot(618, 204, 3.8, GRN),
        ln(552, 145, 612, 145, GRN, 1.6, mk="aG"),
        tx(584, 138, "fp2 右推至 gm2/CL", 9.2, GRN, "700", "middle"),
        ln(406, 204, 676, 204, GRID, 1.1, "3 3"),
        tx(552, 217, "UGBW = gm1/(2πCc)", 9.5, BLUE, "700", "middle"),
    ]
    save("fig_v1_12-miller-split", wrap(720, 282, "Miller 频率补偿为什么能让两个极点“反向分家”？", "一只小电容 C_c 同时完成两件事：借米勒倍增压低 fp1，高频把第二级变二极管连接推高 fp2", p))

    # fig_v1_13: Folded-Cascode OTA vs Two-Stage Miller Op-Amp
    p = [
        panel(16, 54, 336, 214, "(a) Folded-Cascode OTA（单级高阻、自补偿）", BLUE),
        box(34, 104, 110, 54, "NMOS 差分输入", "M1/M2 (只叠2层)", BLUE_BG, BLUE),
        ln(144, 131, 186, 131, BLUE, 1.8, mk="aB"),
        tx(165, 122, "电流折叠↑", 9.0, BLUE, "700", "middle"),
        box(188, 94, 136, 74, "PMOS Cascode 支路", "Ro ≈ gm·ro² 高输出阻抗", TEAL_BG, TEAL),
        cap_v(298, 168, 224, "C_L 即主电容!", GRN),
        gnd(298, 224),
        tx(34, 198, "• 主极点就在输出端：CL 越大反而越稳定！", 9.6, GRN, "700"),
        tx(34, 218, "• 缺点：输出端仍叠 4 层管，摆幅约 VDD - 4Vov", 9.6, MUT),
        tx(34, 238, "• 适用：片上纯容性负载高速开关电容 / SAR 缓冲", 9.6, INK2),

        panel(366, 54, 338, 214, "(b) 两级 Miller Op-Amp（高增益 + 宽摆幅分工）", ORG),
        box(384, 104, 116, 54, "第一级：要增益", "五管 OTA / Cascode", BLUE_BG, BLUE),
        ln(500, 131, 548, 131, ORG, 1.8, mk="aO"),
        cap_h(504, 546, 92, "C_c + R_z", PURP),
        ln(504, 92, 504, 131, PURP, 1.4),
        ln(546, 92, 546, 131, PURP, 1.4),
        box(550, 104, 132, 54, "第二级：要大摆幅", "共源级 (仅叠 2 层管!)", ORG_BG, ORG),
        tx(384, 198, "• 输出摆幅高达 VDD - 2Vov（低压 1.0 V 救星！）", 9.6, ORG, "700"),
        tx(384, 218, "• 缺点：内部有两个高阻节点，必须配米勒补偿", 9.6, MUT),
        tx(384, 238, "• 适用：大摆幅驱动、LDO 误差放大器、阻容负载", 9.6, INK2),
    ]
    save("fig_v1_13-folded-vs-twostage", wrap(720, 282, "OTA 与两级运放架构抉择：单级自补偿 vs 两级宽摆幅", "没有万能运放：先看负载是纯片上电容还是阻性/大摆幅，再选单级折叠或两级 Miller", p))

    # fig_v1_14: Bandgap CTAT + PTAT = 1.20 V + Startup trap
    p = [
        panel(16, 54, 356, 214, "(a) 负温漂 V_BE 与正温漂 K·V_T 互补拉平", BLUE),
        axes(58, 228, 290, 134, "温度 T (K)", "电压 (V)"),
        # CTAT V_BE drops from 0.72 to 0.52
        poly([(68, 152), (328, 194)], BLUE, 1.9, "5 3"),
        tx(260, 198, "CTAT: V_BE (-1.6 mV/K)", 9.4, BLUE, "700", "middle"),
        # PTAT K*VT rises from 0.45 to 0.68
        poly([(68, 198), (328, 154)], ORG, 1.9, "5 3"),
        tx(256, 152, "PTAT: K·ΔV_BE (+1.6 mV/K)", 9.4, ORG, "700", "middle"),
        # Sum ~ 1.20V slight bow
        poly([(68, 118), (140, 114), (200, 112), (260, 114), (328, 119)], GRN, 2.6),
        dot(200, 112, 4.0, GRN, CARD),
        tx(200, 102, "V_REF ≈ 1.205 V (300 K 零斜率)", 9.8, GRN, "700", "middle"),

        panel(386, 54, 318, 214, "(b) 自偏置环路的两个稳定点与启动电路", ORG),
        axes(426, 226, 252, 130, "支路电流 I_1", "再生电流 I_2"),
        poly([(426, 226), (656, 106)], BLUE, 1.9),
        tx(626, 102, "电流镜 1:1 直线", 9.3, BLUE, "700", "middle"),
        poly([(426, 226), (458, 178), (520, 146), (576, 148), (656, 162)], ORG, 2.1),
        tx(614, 176, "ΔV_BE / R 对数曲线", 9.3, ORG, "700", "middle"),
        dot(426, 226, 4.8, RED, CARD),
        tx(474, 218, "简并死点 I=0!", 9.5, RED, "700"),
        dot(578, 147, 4.8, GRN, CARD),
        tx(582, 134, "正常工作点", 9.5, GRN, "700"),
        ln(436, 214, 494, 164, PURP, 1.8, mk="aP"),
        tx(492, 188, "启动电路踢一脚", 9.2, PURP, "700"),
    ]
    save("fig_v1_14-bandgap-ptat-ctat", wrap(720, 282, "Bandgap 基准（Bandgap）：如何用剧烈温漂的器件拼出零温漂标尺", "负温度系数 PN 结电压 + 放大后的正温度系数热电压 = 1.20 V；务必防备 I=0 简并死锁", p))

    # fig_v1_15: LDO dual-pole loop & 3-region PSRR
    p = [
        panel(16, 54, 344, 214, "(a) LDO 闭环结构与两个要命的低频极点", BLUE),
        tx(32, 94, "V_IN (脏电源)", 10, ORG, "700"),
        ln(114, 90, 260, 90, ORG, 2.0),
        box(182, 102, 82, 38, "功率调整管 Mp", "大尺寸 C_gate!", ORG_BG, ORG),
        ln(260, 90, 260, 102, ORG, 1.8),
        box(42, 108, 92, 46, "误差放大器 EA", "高输出阻抗 R_ea", BLUE_BG, BLUE),
        ln(134, 124, 182, 124, RED, 1.8, mk="aR"),
        tx(158, 154, "极点1: R_ea·C_g", 9.0, RED, "700", "middle"),
        ln(224, 140, 224, 174, GRN, 2.0),
        ln(224, 174, 336, 174, GRN, 2.0, mk="aG"),
        tx(334, 164, "V_OUT (干净)", 10, GRN, "700", "end"),
        res_v(224, 174, 236, "R1/R2", INK2),
        gnd(224, 236),
        cap_v(298, 174, 236, "C_OUT", BLUE),
        gnd(298, 236),
        tx(288, 198, "极点2: R_out·C_OUT", 9.0, BLUE, "700"),
        tx(288, 212, "(随 I_LOAD 乱跑!)", 8.8, RED, "700"),

        panel(374, 54, 330, 214, "(b) 全频段电源抑制比（PSRR）三段接力", TEAL),
        axes(416, 228, 266, 132, "log f", "PSRR 抑制能力 (dB)"),
        poly([(422, 114), (492, 114), (582, 192), (618, 182), (672, 126)], TEAL, 2.4),
        ln(492, 96, 492, 228, GRID, 1.2, "3 3"),
        ln(596, 96, 596, 228, GRID, 1.2, "3 3"),
        tx(456, 104, "低频段", 9.5, BLUE, "700", "middle"),
        tx(456, 134, "靠 EA 高环路增益", 8.8, MUT, "600", "middle"),
        tx(544, 104, "中频谷底!", 9.5, RED, "700", "middle"),
        tx(544, 212, "EA 带宽耗尽最脆弱", 8.8, RED, "700", "middle"),
        tx(638, 104, "高频段", 9.5, GRN, "700", "middle"),
        tx(638, 174, "靠 C_OUT 无源旁路", 8.8, GRN, "700", "middle"),
    ]
    save("fig_v1_15-ldo-loop-psrr", wrap(720, 282, "LDO（Low-Dropout Regulator）：随负载游移的双极点与中频 PSRR 死穴", "轻载时输出极点内缩最易振荡；1–10 MHz 处环路增益退潮、输出电容未接管前 PSRR 最差", p))

    # fig_v1_16: Common-centroid ABBA + Guard ring + 45-corner PVT & Monte Carlo
    p = [
        panel(16, 54, 336, 214, "(a) 共质心版图（ABBA）+ 哑元（Dummy）+ Guard Ring", BLUE),
        f'<rect x="44" y="88" width="280" height="118" rx="6" fill="{TEAL_BG}" stroke="{TEAL}" stroke-width="2.0" stroke-dasharray="5 3"/>',
        tx(184, 103, "闭合 P+ 衬底Guard Ring（吸收数字开关衬底噪声，防闩锁）", 9.2, TEAL, "700", "middle"),
        box(60, 116, 36, 70, "D", "哑元", BG, MUT, MUT),
        box(102, 116, 38, 70, "A1", "M1", BLUE_BG, BLUE, BLUE),
        box(146, 116, 38, 70, "B1", "M2", ORG_BG, ORG, ORG),
        box(190, 116, 38, 70, "B2", "M2", ORG_BG, ORG, ORG),
        box(234, 116, 38, 70, "A2", "M1", BLUE_BG, BLUE, BLUE),
        box(278, 116, 36, 70, "D", "哑元", BG, MUT, MUT),
        tx(184, 226, "梯度 x=[-1.5,-0.5,+0.5,+1.5] → A 质心=0, B 质心=0", 9.5, INK, "700", "middle"),
        tx(184, 246, "全部栅极同向排布（严禁混放 R0/R180），彻底抵消线性梯度", 9.2, MUT, "600", "middle"),

        panel(366, 54, 338, 214, "(b) 全局工艺角（PVT）包络 + 局部 Monte Carlo（MC）分布", ORG),
        axes(408, 222, 272, 126, "指标值 (如失调 / PM)", "样本概率密度"),
        # Bell curve
        poly([(424, 222) + (0, 0)] if False else [
            (426 + i * 4.2, 222 - 102 * math.exp(-((i - 26) / 9.5) ** 2))
            for i in range(54)
        ], BLUE, 2.3),
        ln(535, 118, 535, 222, BLUE, 1.3, "3 3"),
        tx(535, 112, "均值 μ (TT/SS/FF 移动它)", 9.3, BLUE, "700", "middle"),
        ln(646, 102, 646, 228, RED, 1.8, "4 3"),
        tx(646, 96, "规格红线 Spec", 9.4, RED, "700", "middle"),
        ln(535, 176, 616, 176, GRN, 1.7, mk="aG"),
        tx(576, 169, "±3σ ~ 4.5σ (Cpk≥1.33)", 9.2, GRN, "700", "middle"),
        pill(390, 236, 292, 22, "TT 单角跑通 ≠ 能流片：必须过 FF/SS/FS/SF×V×T + MC!", ORG_BG, ORG, ORG, 9.2),
    ]
    save("fig_v1_16-common-centroid-pvt", wrap(720, 282, "从理想原理图到硅片量产：版图匹配与全角 PVT / MC 签核", "全局漂移靠偏置与环路鲁棒性兜底，局部梯度与随机失配靠共质心阵列与 √(WL) 面积兜底", p))


# ============================================================================
# VOL 3 (ADC/DAC) FIGURES: fig_v3_1..fig_v3_10
# ============================================================================

def gen_vol3():
    # fig_v3_1: Nyquist periodic spectrum & aliasing + uniform quantization PDF
    p = [
        panel(16, 54, 382, 214, "(a) 采样 = 频谱以 fs 为周期无限复制；欠采样导致高频折叠!", BLUE),
        axes(46, 152, 334, 62, "f", "f_in < fs/2 (安全)"),
        poly([(148, 152), (178, 104), (208, 152)], BLUE, 2.0, fill=BLUE_BG),
        poly([(272, 152), (302, 104), (332, 152)], MUT, 1.5, "4 2"),
        ln(240, 94, 240, 156, GRN, 1.5, "3 3"),
        tx(240, 90, "fs/2 奈奎斯特墙", 9.0, GRN, "700", "middle"),
        tx(302, 165, "fs", 9.2, MUT, "700", "middle"),
        axes(46, 244, 334, 62, "f", "f_in > fs/2 (混叠!)"),
        poly([(132, 244), (198, 194), (264, 244)], BLUE, 1.8),
        poly([(236, 244), (302, 194), (368, 244)], RED, 1.8, "4 2"),
        poly([(236, 244), (250, 224), (264, 244)], RED, 2.2, fill=RED_BG),
        tx(250, 188, "镜像尾巴侵入基带（不可逆混叠!）", 9.2, RED, "700", "middle"),

        panel(412, 54, 292, 214, "(b) 量化误差均匀分布 e ∈ [-Δ/2, +Δ/2]", TEAL),
        axes(454, 210, 226, 114, "误差电压 e", "概率密度 p(e)"),
        f'<rect x="498" y="138" width="136" height="72" fill="{TEAL_BG}" stroke="{TEAL}" stroke-width="2.0"/>',
        tx(498, 226, "-Δ/2", 9.5, INK, "700", "middle"),
        tx(566, 226, "0", 9.5, MUT, "600", "middle"),
        tx(634, 226, "+Δ/2", 9.5, INK, "700", "middle"),
        tx(566, 130, "高 = 1/Δ", 9.5, TEAL, "700", "middle"),
        pill(430, 236, 258, 24, "方差 σ_q² = ∫ e²(1/Δ)de = Δ²/12 → 6.02N+1.76 dB", TEAL_BG, TEAL, TEAL, 9.3),
    ]
    save("fig_v3_1-nyquist-aliasing", wrap(720, 282, "离散化的两道物理铁律：频域周期复制与 Δ²/12 量化噪声底", "混叠一旦在采样开关处发生，后端任何数字滤波器都无法把假低频与真信号分开", p))

    # fig_v3_2: Coherent FFT spectrum -> SNR, THD, SNDR, SFDR, ENOB
    p = [
        panel(16, 54, 434, 214, "(a) 单音相干 FFT 频谱：一眼认清四大动态指标", BLUE),
        axes(58, 226, 372, 136, "频率 f (0 ~ fs/2)", "幅度 (dBFS)"),
        # Noise floor ripples around y=214
        poly([(62 + i * 6, 214 + (3 if i % 2 else -3) + (2 if i % 3 == 0 else -1)) for i in range(60)], MUT, 1.3),
        # Fundamental at x=126
        ln(126, 226, 126, 98, BLUE, 3.0, mk="aB"),
        tx(126, 91, "基波 f_in (-1 dBFS)", 9.5, BLUE, "700", "middle"),
        # HD2, HD3, Spur
        ln(212, 226, 212, 174, RED, 2.2, mk="aR"),
        tx(212, 168, "HD3 (最大杂散)", 9.2, RED, "700", "middle"),
        ln(286, 226, 286, 186, ORG, 2.0, mk="aO"),
        tx(286, 180, "HD2", 9.2, ORG, "700", "middle"),
        ln(358, 226, 358, 196, ORG, 1.8, mk="aO"),
        tx(358, 190, "HD5", 9.2, ORG, "700", "middle"),
        # SFDR arrow
        ln(132, 98, 208, 98, GRN, 1.1, "3 2"),
        ln(204, 98, 204, 172, GRN, 1.6, mk="aG"),
        tx(168, 138, "SFDR (dBc)", 9.6, GRN, "700", "middle"),
        tx(346, 208, "随机热噪+量化噪底", 9.0, MUT, "600", "middle"),

        panel(464, 54, 240, 214, "(b) 指标账本（谁算进了分母？）", ORG),
        box(480, 90, 208, 42, "SNR = P_sig / P_noise", "剔除前 K 次谐波，纯看噪底", BLUE_BG, BLUE, BLUE),
        box(480, 138, 208, 42, "THD = ΣP_harm / P_sig", "只看 HD2, HD3… 非线性谐波", ORG_BG, ORG, ORG),
        box(480, 186, 208, 42, "SNDR = P_sig / (P_noise+P_harm)", "全算进去! ENOB=(SNDR-1.76)/6.02", GRN_BG, GRN, GRN),
        tx(584, 248, "注：报 ENOB 必须注明 f_in 与幅度!", 9.2, RED, "700", "middle"),
    ]
    save("fig_v3_2-fft-snr-enob", wrap(720, 282, "ADC 频谱体检报告：SNR、THD、SFDR、SNDR 与有效位数 ENOB", "SNR 抓热噪声与抖动，THD 抓前端非线性，SFDR 抓最强单根刺，ENOB 是最终综合成绩单", p))

    # fig_v3_3: Bottom-plate sampling + Bootstrapped switch Vgs=VDD
    p = [
        panel(16, 54, 344, 214, "(a) 栅源恒压Bootstrapped Switch：消除 R_on 随 V_in 剧烈抖动", BLUE),
        axes(58, 218, 278, 122, "输入电压 V_in (0 → V_DD)", "导通电阻 R_on"),
        poly([(66, 198), (140, 186), (206, 152), (244, 102)], RED, 2.2, "4 3"),
        tx(206, 106, "单 NMOS: V_GS=VDD-Vin 坍塌!", 9.3, RED, "700"),
        poly([(66, 194), (160, 180), (220, 184), (318, 194)], ORG, 1.8),
        tx(210, 168, "CMOS 传输门 (中段仍有驼峰)", 9.2, ORG, "700", "middle"),
        poly([(66, 202), (322, 202)], GRN, 2.6),
        tx(214, 215, "Bootstrapped Switch: V_G = V_in + V_DD → R_on 恒定!", 9.3, GRN, "700", "middle"),
        pill(32, 236, 312, 22, "预充Flying Capacitor C_boot = V_DD，导通期抬着栅极跟源极同步跑", BLUE_BG, BLUE, BLUE, 9.1),

        panel(374, 54, 330, 214, "(b) Bottom-Plate Sampling（Bottom-Plate Sampling）防电荷注入", ORG),
        tx(390, 118, "V_in", 10, INK, "700"),
        ln(418, 114, 456, 114, INK, 1.7),
        box(456, 98, 56, 32, "S1 (后断)", "接输入", ORG_BG, ORG),
        cap_h(512, 578, 114, "C_S", BLUE),
        box(578, 98, 62, 32, "S2 (先断!)", "接虚地/CM", GRN_BG, GRN),
        ln(640, 114, 672, 114, INK2, 1.7),
        gnd(672, 114),
        tx(392, 168, "1. Φ1e 先断开 S2：此时 S2 两端恒在固定共模电平，", 9.6, INK2),
        tx(406, 186, "沟道吐出的电荷 ΔQ 是固定常数（仅成直流失调，无失真!）", 9.6, GRN, "700"),
        tx(392, 208, "2. 稍后 Φ1 再断开 S1：此时 C_S 右板已悬空开路，", 9.6, INK2),
        tx(406, 226, "与 V_in 相关的非线性电荷根本挤不进 C_S 总电荷!", 9.6, BLUE, "700"),
    ]
    save("fig_v3_3-bootstrapped-sh", wrap(720, 282, "采样保持前端的两大绝技：自举恒定栅源压与Bottom-Plate Sampling", "如果采样开关本身已经把正弦波削歪了，后面放 16-bit 量化器也救不回来", p))

    # fig_v3_4: Flash bubble error & StrongARM regenerative latch
    p = [
        panel(16, 54, 328, 214, "(a) Flash 温度计码“Bubble Error”与格雷码防护", ORG),
        tx(34, 102, "正常温度计码", 9.8, GRN, "700"),
        *[box(130 + i * 26, 86, 22, 24, b, "", GRN_BG if b == "1" else CARD, GRN if b == "1" else LINE) for i, b in enumerate(["0", "0", "0", "1", "1", "1", "1"])],
        tx(34, 144, "亚稳/失调气泡!", 9.8, RED, "700"),
        *[box(130 + i * 26, 128, 22, 24, b, "", RED_BG if i == 3 else (ORG_BG if b == "1" else CARD), RED if i == 3 else LINE) for i, b in enumerate(["0", "0", "1", "0", "1", "1", "1"])],
        tx(221, 168, "↑ 单个比较器翻转晚一步", 9.2, RED, "700", "middle"),
        tx(34, 198, "• 直接转二进制会让最高位 MSB 误翻转（半量程毛刺!）", 9.5, INK2),
        tx(34, 218, "• 3 输入多数表决 + 温度计→格雷码→二进制抑制Sparkle Code", 9.5, BLUE, "700"),
        tx(34, 238, "• N 位需 2^N-1 个比较器：8 bit=255 个，功耗面积指数爆炸", 9.5, MUT),

        panel(358, 54, 346, 214, "(b) StrongARM 动态比较器：正反馈指数再生（零静态功耗）", BLUE),
        axes(398, 224, 282, 126, "时间 t (时钟上升沿后)", "输出节点电压"),
        poly([(404, 108), (456, 134), (506, 152), (566, 122), (620, 104), (668, 104)], BLUE, 2.3),
        poly([(404, 108), (456, 138), (506, 166), (566, 206), (620, 220), (668, 220)], ORG, 2.3),
        ln(456, 98, 456, 224, GRID, 1.1, "3 3"),
        ln(506, 98, 506, 224, GRID, 1.1, "3 3"),
        tx(430, 212, "①预充", 9.0, MUT, "700", "middle"),
        tx(481, 212, "②积分放大", 9.0, BLUE, "700", "middle"),
        tx(586, 164, "③交叉耦合 e^(t/τ_reg) 再生劈叉!", 9.4, GRN, "700", "middle"),
        tx(534, 244, "τ_reg = C_out / g_m：剩余时间不足 → 亚稳态误码 BER", 9.3, RED, "700", "middle"),
    ]
    save("fig_v3_4-flash-strongarm", wrap(720, 282, "一拍出结果的 Flash ADC 与 StrongARM 动态锁存比较器", "动态比较器只在时钟沿抽取飞焦级脉冲电荷，靠背靠背反相器正反馈把微伏差撕裂成轨到轨逻辑", p))

    # fig_v3_5: SAR CDAC charge redistribution & binary search
    p = [
        panel(16, 54, 350, 214, "(a) 电荷守恒：顶板悬空后 Q_top 一粒电子也跑不掉", BLUE),
        ln(54, 122, 274, 122, BLUE, 2.2),
        tx(54, 110, "顶板 V_X (悬空总电荷守恒!)", 9.6, BLUE, "700"),
        box(280, 104, 68, 36, "比较器", "只看 V_X 符号", ORG_BG, ORG),
        *[cap_v(78 + i * 48, 122, 184, lb, BLUE if i == 0 else INK2) for i, lb in enumerate(["8C", "4C", "2C", "1C", "1C"])],
        *[tx(78 + i * 48, 200, sw, 9.2, ORG if i == 0 else MUT, "700", "middle") for i, sw in enumerate(["V_ref", "GND", "V_ref", "GND", "GND"])],
        pill(30, 224, 320, 26, "采样 Q=-16C·Vin → 试探 MSB: V_X = -Vin + 0.5·Vref", BLUE_BG, BLUE, BLUE, 9.4),

        panel(380, 54, 324, 214, "(b) 二分天平搜索轨迹（V_ref=1.6 V, V_in=1.05 V）", TEAL),
        axes(422, 224, 262, 130, "比较拍数 k (1..4)", "DAC 等效试探电平 (V)"),
        ln(422, 142, 676, 142, ORG, 1.5, "4 3"),
        tx(672, 136, "真实 V_in = 1.05 V", 9.3, ORG, "700", "end"),
        poly([(452, 162), (516, 130), (580, 146), (644, 138)], TEAL, 2.2),
        *[dot(px, py, 4.0, TEAL, CARD) for px, py in [(452, 162), (516, 130), (580, 146), (644, 138)]],
        *[tx(px, py - 10 if py < 145 else py + 16, lb, 8.8, INK, "700", "middle") for (px, py), lb in zip([(452, 162), (516, 130), (580, 146), (644, 138)], ["0.8V (<,留1)", "1.2V (>,退0)", "1.0V (<,留1)", "1.1V (>,退0)"])],
        tx(552, 244, "输出码 1010₂ · MCS 合并电容切换可省 93% 开关能耗!", 9.2, GRN, "700", "middle"),
    ]
    save("fig_v3_5-sar-cdac-flow", wrap(720, 282, "SAR ADC 电荷再分配原理：零运放、纯电容开关的二分天平", "靠电容分压与比较器过零判决，在中等精度低功耗甜点区统治现代模拟芯片", p))

    # fig_v3_6: DNL, INL & Missing Code staircase
    p = [
        panel(16, 54, 356, 214, "(a) 理想阶梯 vs 实际台阶宽度偏差（DNL）与丢码", BLUE),
        axes(58, 226, 290, 132, "模拟输入 V_in", "输出数字码 D"),
        ln(58, 226, 326, 102, MUT, 1.3, "4 3"),
        # Ideal steps (faint) vs actual steps with wide step and missing code
        poly([(58, 226), (102, 226), (102, 202), (174, 202), (174, 154), (226, 154), (226, 130), (286, 130), (286, 106), (326, 106)], BLUE, 2.3),
        tx(138, 216, "宽台阶 DNL=+0.6 LSB", 9.0, ORG, "700", "middle"),
        dot(174, 178, 4.2, RED, CARD),
        tx(242, 178, "← DNL = -1 LSB：直接跳过码字 k（丢码!）", 9.2, RED, "700"),

        panel(386, 54, 318, 214, "(b) 积分非线性 INL[k] = Σ DNL[i]（整体弯曲弓背）", ORG),
        axes(426, 172, 256, 70, "码字 k (0 .. 2^N-1)", "INL (LSB)"),
        poly([(426 + i * 8, 172 - 38 * math.sin(math.pi * i / 30) + (5 if i == 15 else 0)) for i in range(31)], ORG, 2.2),
        tx(554, 124, "弓形弯曲 → 产生 HD2/HD3 谐波失真!", 9.4, ORG, "700", "middle"),
        pill(404, 226, 282, 26, "中点 MSB 跳变 0111→1000 失配最大，Segmented Thermometer Code可根治", BLUE_BG, BLUE, BLUE, 9.2),
    ]
    save("fig_v3_6-dnl-inl-transfer", wrap(720, 282, "静态线性度体检：微分非线性（DNL）管局部台阶，积分非线性（INL）管全局弯曲", "记住黄金不等式：DNL > -1 LSB 保证绝不丢码；INL 是前面所有 DNL 的累积和，直接决定低频 THD", p))

    # fig_v3_7: 1.5-bit Pipeline stage & MDAC residue curve
    p = [
        panel(16, 54, 346, 214, "(a) Pipeline 子级：子 ADC 粗判 + MDAC 减法并放大残差", BLUE),
        tx(28, 128, "V_in", 10, INK, "700"),
        ln(56, 124, 96, 124, INK, 1.7),
        dot(78, 124, 3.2, INK),
        ln(78, 124, 78, 188, INK2, 1.5),
        ln(78, 188, 112, 188, INK2, 1.5, mk="aK"),
        box(114, 168, 98, 40, "1.5-bit 子 ADC", "仅 2 个比较器!", TEAL_BG, TEAL),
        ln(212, 188, 250, 188, TEAL, 1.6, mk="aK"),
        tx(254, 192, "粗码 {-1,0,+1}", 9.2, TEAL, "700"),
        box(114, 102, 146, 46, "开关电容 MDAC", "V_res = 2·V_in - D·V_ref", BLUE_BG, BLUE),
        ln(96, 124, 114, 124, INK, 1.7, mk="aK"),
        ln(162, 168, 162, 148, TEAL, 1.5, mk="aB"),
        ln(260, 124, 342, 124, ORG, 1.9, mk="aO"),
        tx(340, 112, "送下一级 →", 9.4, ORG, "700", "end"),
        pill(30, 228, 318, 24, "吞吐率 = 每拍 1 次采样（延迟换速度，级间并发流水）", BLUE_BG, BLUE, BLUE, 9.3),

        panel(376, 54, 328, 214, "(b) 1.5-bit 残差曲线：±V_ref/4 超宽比较器失调容限!", GRN),
        axes(540, 166, 142, 74, "V_in", "V_res"),
        ln(404, 166, 540, 166, MUT, 1.3),
        ln(404, 98, 676, 98, RED, 1.1, "3 3"),
        ln(404, 234, 676, 234, RED, 1.1, "3 3"),
        tx(674, 93, "+V_ref (满量程顶)", 8.8, RED, "700", "end"),
        # Ideal Z-curve
        poly([(414, 216), (504, 114), (504, 216), (576, 114), (576, 216), (666, 114)], GRN, 2.3),
        # Shifted threshold dashed showing it still stays inside +-Vref!
        poly([(504, 114), (522, 98), (522, 200), (576, 114)], ORG, 1.7, "3 2"),
        tx(540, 252, "阈值即使漂移 ±V_ref/4，残差也不越界，数字错位相加全消!", 9.1, GRN, "700", "middle"),
    ]
    save("fig_v3_7-pipeline-1p5bit", wrap(720, 282, "Pipeline ADC 与 1.5-bit 冗余数字纠错的魔术", "给输出范围留一半余量，让粗糙比较器的百毫伏失调被后端移位加法器无损吸收，彻底省掉精密比较器", p))

    # fig_v3_8: Time-interleaved ADC 3 mismatch spurs
    ch_rows = [(92, "Φ1 (0°)", BLUE), (126, "Φ2 (90°)", TEAL), (160, "Φ3 (180°)", ORG), (194, "Φ4 (270°)", PURP)]
    p = [
        panel(16, 54, 326, 214, "(a) M=4 通道轮流采样，吞吐率翻 4 倍", BLUE),
        tx(30, 146, "V_in(t)", 10, INK, "700"),
        ln(72, 142, 108, 142, INK, 1.8),
        *[ln(108, 142, 138, yy, col, 1.5) for _, (yy, _, col) in enumerate(ch_rows)],
        *[box(138, yy - 13, 112, 26, f"子 ADC #{idx+1} ({phs})", "", CARD, col, col) for idx, (yy, phs, col) in enumerate(ch_rows)],
        *[ln(250, yy, 282, 142, col, 1.5) for _, (yy, _, col) in enumerate(ch_rows)],
        box(282, 118, 48, 48, "MUX", "fs=4·fs0", BLUE_BG, BLUE),
        pill(28, 228, 300, 24, "木桶短板：4 个子通道的失调、增益、采样时刻微差!", ORG_BG, ORG, ORG, 9.2),

        panel(356, 54, 348, 214, "(b) 三类通道失配在输出频谱上的“作案指纹”", RED),
        axes(396, 222, 288, 128, "频率 f (0 → fs/2)", "幅度"),
        ln(436, 222, 436, 104, BLUE, 2.8, mk="aB"),
        tx(436, 97, "f_in", 9.6, BLUE, "700", "middle"),
        # Offset spur at fs/4 and fs/2
        ln(536, 222, 536, 162, PURP, 2.2, mk="aP"),
        tx(536, 155, "k·fs/M (失调杂散)", 9.0, PURP, "700", "middle"),
        tx(536, 238, "fs/4 (与幅度无关)", 8.6, PURP, "600", "middle"),
        # Gain & Timing skew spur at fs/4 +- fin -> x=496, 576
        ln(492, 222, 492, 146, RED, 2.2, mk="aR"),
        ln(580, 222, 580, 146, RED, 2.2, mk="aR"),
        tx(590, 138, "k·fs/M ± f_in", 9.3, RED, "700"),
        tx(590, 153, "增益失配 + 时钟偏斜 Δt", 8.8, RED, "600"),
        tx(590, 168, "(偏斜杂散 ∝ 20lg(2π·f_in·Δt)!)", 8.8, ORG, "700"),
    ]
    save("fig_v3_8-ti-adc-spurs", wrap(720, 282, "Time-Interleaved ADC (TI-ADC)冲刺数十 GS/s 的代价：三类交织杂散指纹", "失调钉死在 k·fs/M 固定频点；增益与时钟偏斜缠绕在 k·fs/M ± f_in，且偏斜杂散随输入频率升高而恶化", p))

    # fig_v3_9: Sigma-Delta NTF L=0, 1, 2, 3 shaping
    p = [
        panel(16, 54, 424, 214, "(a) 噪声传递函数 |NTF(f)|：把带内量化噪声“铲”到高频去!", BLUE),
        axes(58, 226, 360, 134, "归一化频率 f / fs (0 → 0.5)", "带内量化噪声谱 (dB)"),
        f'<rect x="58" y="96" width="56" height="130" fill="{GRN_BG}" opacity="0.75"/>',
        ln(114, 96, 114, 226, GRN, 1.5, "3 3"),
        tx(86, 110, "信号带", 9.2, GRN, "700", "middle"),
        tx(86, 123, "fs/(2·OSR)", 8.6, GRN, "600", "middle"),
        # L=0 flat
        ln(58, 172, 408, 172, MUT, 1.6, "4 3"),
        tx(358, 166, "纯过采样 L=0 (平坦)", 9.0, MUT, "700"),
        # L=1, L=2, L=3
        poly([(62, 216), (114, 194), (210, 162), (398, 140)], TEAL, 2.0),
        tx(272, 158, "一阶 L=1 (+20 dB/dec)", 9.1, TEAL, "700"),
        poly([(62, 224), (114, 212), (210, 162), (398, 116)], BLUE, 2.4),
        tx(262, 126, "二阶 L=2 (+40 dB/dec)", 9.3, BLUE, "700"),
        poly([(62, 225), (114, 220), (210, 172), (398, 100)], ORG, 2.0, "5 2"),
        tx(328, 104, "三阶 L=3 (需防失稳!)", 9.2, ORG, "700"),

        panel(454, 54, 250, 214, "(b) OSR 每翻一倍赚多少精度？", TEAL),
        box(470, 92, 218, 42, "纯过采样 (L=0)", "+3 dB SQNR ≈ +0.5 bit", BG, MUT, INK2),
        box(470, 140, 218, 42, "一阶 ΣΔ (L=1)", "+9 dB SQNR ≈ +1.5 bit", TEAL_BG, TEAL, TEAL),
        box(470, 188, 218, 42, "二阶 ΣΔ (L=2)", "+15 dB SQNR ≈ +2.5 bit", BLUE_BG, BLUE, BLUE),
        tx(579, 248, "后级数字抽取滤波器一键切掉高频废料!", 9.2, GRN, "700", "middle"),
    ]
    save("fig_v3_9-sdm-ntf-orders", wrap(720, 282, "ΣΔ 调制器（Sigma-Delta）：用时间过采样 + 反馈积分换 20-bit 超高精度", "环路积分器对输入信号是直通低通（STF≈1），对粗糙量化器误差却是高通微分（NTF=(1-z⁻¹)^L）", p))

    # fig_v3_10: ADC Architecture Map & Walden vs Schreier FoM
    p = [
        panel(16, 54, 418, 214, "(a) 四大 ADC 架构在“采样率 vs 有效位数”版图上的领地", BLUE),
        axes(58, 226, 356, 134, "log10(奈奎斯特带宽 / 采样率 fs)", "有效位数 ENOB (bit)"),
        box(72, 100, 96, 46, "ΣΔ (过采样)", "16~24 bit · Hz~MHz", PURP_BG, PURP, PURP),
        box(156, 134, 114, 48, "SAR / 混合架构", "8~16 bit · kS/s~100MS/s", TEAL_BG, TEAL, TEAL),
        box(248, 156, 104, 44, "Pipeline 流水线", "10~14 bit · 百MS/s~GS/s", BLUE_BG, BLUE, BLUE),
        box(322, 184, 86, 36, "Flash / TI-ADC", "4~10 bit · 10+ GS/s", ORG_BG, ORG, ORG),
        poly([(76, 98), (220, 128), (336, 166), (404, 214)], RED, 1.8, "4 3"),
        tx(332, 122, "孔径抖动 σ_t 物理包络墙", 9.2, RED, "700", "middle"),

        panel(448, 54, 256, 214, "(b) 两把能效标尺：千万别用错!", ORG),
        box(464, 92, 224, 68, "中低精度 (<10 bit): Walden FoM_W", "P / (fs · 2^ENOB) [fJ/conv-step]", TEAL_BG, TEAL, TEAL),
        tx(576, 174, "分界线：kT/C 热噪声墙!", 9.4, RED, "700", "middle"),
        box(464, 184, 224, 68, "高精度 (≥12 bit): Schreier FoM_S", "SNDR + 10·lg(BW / P) [越大约好, dB]", BLUE_BG, BLUE, BLUE),
    ]
    save("fig_v3_10-walden-schreier-fom", wrap(720, 282, "数据转换器全景地形图与 Walden / Schreier 双优值标尺", "高精度受 kT/C 热噪声主宰，每多 1 bit 电容与功耗必须翻 4 倍（而非 2 倍），必须看 Schreier FoM", p))


# ============================================================================
# VOL 4 (RF FRONT-ENDS) FIGURES: fig_v4_1..fig_v4_7
# ============================================================================

def gen_vol4():
    # fig_v4_1: L-match impedance transformation & Smith chart trajectory
    p = [
        panel(16, 54, 356, 214, "(a) L 型 LC 无损阻抗变换：串并互化把高阻变 50 Ω", BLUE),
        box(32, 122, 64, 44, "天线源", "R_S = 50 Ω", BLUE_BG, BLUE),
        ind_h(96, 204, 144, "串联 L_m (抵虚部)", 4, BLUE),
        dot(214, 144, 3.2, INK),
        cap_v(214, 144, 206, "并联 C_m", TEAL),
        gnd(214, 206),
        ln(196, 144, 272, 144, INK, 1.7, mk="aK"),
        box(274, 122, 82, 44, "芯片输入", "高阻 R_P", ORG_BG, ORG),
        pill(32, 226, 324, 26, "变换品质因数 Q = √(R_P/R_S - 1) → 带宽 BW ≈ f0/Q", BLUE_BG, BLUE, BLUE, 9.4),

        panel(386, 54, 318, 214, "(b) Smith Chart两步走回圆心", TEAL),
        f'<circle cx="545" cy="162" r="72" fill="{CARD}" stroke="{INK2}" stroke-width="1.6"/>',
        f'<circle cx="569" cy="162" r="48" fill="none" stroke="{GRID}" stroke-width="1.2"/>',
        f'<circle cx="521" cy="162" r="48" fill="none" stroke="{GRID}" stroke-width="1.2" stroke-dasharray="3 3"/>',
        ln(473, 162, 617, 162, GRID, 1.2),
        dot(596, 162, 4.2, ORG, CARD),
        tx(604, 176, "高阻起点", 8.8, ORG, "700"),
        # Arc 1 along constant G circle, Arc 2 along constant R=1 circle to center (545,162)
        f'<path d="M 596 162 Q 584 206 556 202" fill="none" stroke="{TEAL}" stroke-width="2.3" marker-end="url(#aG)"/>',
        f'<path d="M 556 202 Q 536 188 545 162" fill="none" stroke="{BLUE}" stroke-width="2.3" marker-end="url(#aB)"/>',
        dot(545, 162, 4.5, GRN, CARD),
        tx(545, 149, "50Ω 圆心 (Γ=0)", 9.2, GRN, "700", "middle"),
        tx(545, 250, "串联走等电阻圆，并联走等电导圆，直达无反射中心", 9.1, MUT, "600", "middle"),
    ]
    save("fig_v4_1-lmatch-smith", wrap(720, 282, "为什么要做 50 Ω 共轭阻抗匹配？L 型网络与Smith Chart", "微波走线超过波长 1/10 时失配会引发驻波反射，L 型 LC 在不耗散实功的前提下完成实部缩放与虚部抵消", p))

    # fig_v4_2: On-chip spiral inductor loss mechanisms & Q(f) curve
    p = [
        panel(16, 54, 344, 214, "(a) 片上螺旋电感 π 型等效电路与三大损耗黑洞", ORG),
        ln(36, 126, 84, 126, INK, 1.7),
        ind_h(84, 186, 126, "L_s (1~3 nH)", 4, BLUE),
        res_h(186, 268, 126, "R_metal (趋肤损耗!)", RED),
        ln(268, 126, 326, 126, INK, 1.7),
        cap_h(124, 232, 92, "C_p (匝间电容→自谐振 f_SR)", PURP),
        ln(124, 92, 124, 126, PURP, 1.4),
        ln(232, 92, 232, 126, PURP, 1.4),
        cap_v(84, 126, 186, "C_ox", INK2),
        res_v(84, 186, 224, "R_sub (硅衬底涡流)", ORG),
        gnd(84, 224),
        cap_v(278, 126, 186, "C_ox", INK2),
        res_v(278, 186, 224, "R_sub", ORG),
        gnd(278, 224),

        panel(374, 54, 330, 214, "(b) 品质因数 Q(f) 钟形曲线与自谐振崩塌", BLUE),
        axes(416, 224, 266, 130, "频率 f (GHz)", "品质因数 Q"),
        poly([(416, 224), (456, 182), (506, 132), (546, 114), (586, 136), (626, 192), (646, 224)], BLUE, 2.4),
        dot(546, 114, 4.2, GRN, CARD),
        tx(546, 103, "峰值 Q_max ≈ 10~18 (顶层厚铜 + PGS 屏蔽)", 9.2, GRN, "700", "middle"),
        dot(646, 224, 4.2, RED, CARD),
        tx(642, 240, "f_SR (自谐振 Q=0，再高变电容!)", 9.0, RED, "700", "end"),
        tx(462, 206, "低频受 R_metal 限制", 8.8, MUT),
    ]
    save("fig_v4_2-onchip-spiral-q", wrap(720, 282, "硅片上最娇贵的元件：片上螺旋电感的低 Q 宿命与自谐振频率", "片外电感 Q 轻松上百，片上电感却被薄金属电阻与导电硅衬底涡流夹击，Q 往往只有 10~18", p))

    # fig_v4_3: Friis noise cascade + Two-tone 1:1 vs 3:1 IIP3
    p = [
        panel(16, 54, 336, 214, "(a) Friis 级联公式：第一级增益是后级噪声的“消音墙”", BLUE),
        box(28, 102, 88, 52, "无源开关/滤波", "损耗 L=1.5 dB", RED_BG, RED, RED),
        ln(116, 128, 136, 128, INK2, 1.7, mk="aK"),
        box(138, 102, 92, 52, "第一级 LNA", "G1=16dB, NF=2dB", GRN_BG, GRN, GRN),
        ln(230, 128, 250, 128, INK2, 1.7, mk="aK"),
        box(252, 102, 86, 52, "后级混频器", "NF2 = 12 dB", ORG_BG, ORG, ORG),
        tx(32, 182, "• LNA 前每 1 dB 无源插损 → 总 NF 直接恶化 +1 dB!", 9.5, RED, "700"),
        tx(32, 202, "• LNA 放大 16 dB (40倍) → 混频器噪声被除以 40!", 9.5, GRN, "700"),
        pill(30, 224, 308, 26, "F_tot = F_1 + (F_2 - 1)/G_1 + (F_3 - 1)/(G_1·G_2)", BLUE_BG, BLUE, BLUE, 9.4),

        panel(366, 54, 338, 214, "(b) 双音三阶交调（IM3）：3:1 陡坡追上 1:1 基波交于 IIP3", ORG),
        axes(412, 228, 270, 134, "P_in (dBm)", "P_out (dBm)"),
        poly([(422, 208), (546, 136), (590, 118), (626, 114)], BLUE, 2.2),
        ln(546, 136, 654, 74 if False else 98, BLUE, 1.3, "4 3"),
        poly([(452, 226), (566, 126), (620, 98)], ORG, 2.2),
        ln(566, 126, 624, 98, ORG, 1.3, "4 3"),
        dot(612, 103, 4.5, GRN, CARD),
        ln(612, 103, 612, 228, GRN, 1.3, "3 3"),
        tx(612, 243, "IIP3 (外推虚交点)", 9.3, GRN, "700", "middle"),
        tx(474, 166, "基波斜率 1:1", 9.3, BLUE, "700"),
        tx(554, 178, "IM3 斜率 3:1!", 9.3, ORG, "700"),
    ]
    save("fig_v4_3-friis-iip3-twotone", wrap(720, 282, "接收机灵敏度与大信号阻塞的拔河：Friis 噪声级联 vs 三阶截点 IIP3", "前级增益高能压住后级噪声（利好 NF），却也会把强干扰放大后顶爆后级混频器（恶化级联 IIP3）", p))

    # fig_v4_4: Inductive source-degenerated LNA 3-step real-part magic
    p = [
        panel(16, 54, 326, 214, "(a) 源极电感退化 Cascode LNA 核心支路", BLUE),
        tx(28, 152, "R_S=50Ω", 9.6, INK, "700"),
        ind_h(82, 156, 148, "L_g (调谐)", 3, BLUE),
        ln(156, 148, 198, 148, BLUE, 1.8),
        box(198, 126, 68, 44, "输入管 M1", "gm, C_gs", BLUE_BG, BLUE),
        box(198, 76, 68, 36, "共栅管 M2", "屏蔽 C_gd!", TEAL_BG, TEAL),
        ln(232, 112, 232, 126, INK, 1.7),
        ind_v(232, 170, 224, "L_s (退化电感)", 3, ORG),
        gnd(232, 224),
        cap_v(178, 148, 196, "", PURP),
        tx(166, 176, "C_gs", 9.6, PURP, "700", "end"),
        ln(178, 196, 232, 196, PURP, 1.4, "3 2"),

        panel(356, 54, 348, 214, "(b) 慢镜头破障：纯电抗元件怎么变出“无热噪 50 Ω”？", GRN),
        box(372, 88, 316, 38, "① 注入栅极电流 i_in → 电容积出电压 v_gs = i_in / (jω·C_gs)", "相位滞后 -90°（1/jω 因子）", BLUE_BG, BLUE, INK),
        box(372, 134, 316, 38, "② 跨导放大电流 i_d = gm·v_gs 灌入源极电感 L_s", "电感电压 v_Ls = (jω·L_s)·[gm·i_in / (jω·C_gs)]", ORG_BG, ORG, INK),
        box(372, 180, 316, 44, "③ jω 与 1/(jω) 奇迹约分相消！(+j)×(-j) = +1", "Re(Z_in) = (gm / C_gs)·L_s = ω_T·L_s = 50 Ω（零物理电阻热噪!）", GRN_BG, GRN, GRN),
        tx(530, 246, "再选 L_g 令 ω0²(L_g+L_s)C_gs = 1 把虚部彻底归零!", 9.4, BLUE, "700", "middle"),
    ]
    save("fig_v4_4-lna-inductive-degen", wrap(720, 282, "射频电路第一神来之笔：不用物理电阻，凭空变出零热噪声 50 Ω 输入实部", "电容的 -90° 相移碰上源极电感的 +90° 相移，负负得正合成同相实部阻抗，同时实现功率匹配与极低 NF", p))

    # fig_v4_5: Mixer frequency translation & Reciprocal mixing
    p = [
        panel(16, 54, 332, 214, "(a) 混频器本质：时域乘以方波 = 频域搬移 ±f_LO", BLUE),
        tx(30, 128, "RF (f_RF)", 10, BLUE, "700"),
        ln(88, 124, 132, 124, BLUE, 1.8, mk="aB"),
        f'<circle cx="154" cy="124" r="20" fill="{BLUE_BG}" stroke="{BLUE}" stroke-width="1.8"/>',
        tx(154, 129, "×", 16, BLUE, "700", "middle"),
        ln(154, 190, 154, 146, ORG, 1.8, mk="aO"),
        tx(154, 206, "本振 LO 开关方波 (4/π·cos ω_LO t + …)", 9.5, ORG, "700", "middle"),
        ln(174, 124, 218, 124, TEAL, 1.8, mk="aG"),
        box(220, 102, 112, 44, "低通 / 带通滤波", "留差频 |f_RF - f_LO|", TEAL_BG, TEAL),
        pill(30, 226, 304, 24, "无源开关混频器零直流电流 → 极低 1/f 闪烁噪声!", TEAL_BG, TEAL, TEAL, 9.3),

        panel(362, 54, 342, 214, "(b) Reciprocal Mixing：强邻道干扰把 LO 相噪裙边搬进基带!", RED),
        axes(402, 222, 282, 126, "中频频率 f_IF", "混频后功率"),
        # Weak desired signal at x=466
        ln(466, 222, 466, 156, GRN, 2.6, mk="aG"),
        tx(466, 148, "微弱有用信号", 9.2, GRN, "700", "middle"),
        # Strong blocker shifted to x=586 carrying wide LO phase noise skirt over x=466!
        ln(586, 222, 586, 98, RED, 3.0, mk="aR"),
        tx(586, 91, "强邻道阻塞 (+60 dB)", 9.2, RED, "700", "middle"),
        poly([(428, 198), (466, 142), (536, 118), (586, 102), (636, 118), (672, 168)], RED, 1.9, "4 2", fill=RED_BG),
        tx(488, 206, "LO 相噪裙边吞没微弱信号!", 9.3, RED, "700"),
        tx(540, 244, "这就是为什么无线标准对 PLL 远端相噪卡得极其苛刻!", 9.1, INK, "700", "middle"),
    ]
    save("fig_v4_5-gilbert-reciprocal", wrap(720, 282, "下变频混频器与Reciprocal Mixing：PLL 相噪如何害死接收机", "即便本振中心频率分毫不差，本振裙边与邻道强干扰卷积后也会直接抬高目标信道的中频噪底", p))

    # fig_v4_6: PA conduction angles (A/B/AB/E) & Back-off efficiency + Doherty
    p = [
        panel(16, 54, 344, 214, "(a) 功放导通角 2θ：线性度与理论峰值效率的跷跷板", BLUE),
        box(30, 90, 146, 56, "A 类 (2θ = 360°)", "全程导通 · η_max = 50%", BLUE_BG, BLUE, BLUE),
        box(194, 90, 150, 56, "B / AB 类 (180°~220°)", "半波推挽 · η_max = 78.5%", TEAL_BG, TEAL, TEAL),
        box(30, 158, 146, 56, "C 类 (2θ < 180°)", "窄脉冲谐振 · 非线性", ORG_BG, ORG, ORG),
        box(194, 158, 150, 56, "E/F 开关类 (V·I 不重叠)", "零电压开关 · η→100% 理想", PURP_BG, PURP, PURP),
        tx(188, 242, "省电秘诀：让管子要么全关(I=0)，要么全通(V≈0)!", 9.4, INK, "700", "middle"),

        panel(374, 54, 330, 214, "(b) OFDM 高峰均比（PAPR）6 dB 回退效率崩塌与 Doherty", ORG),
        axes(416, 224, 266, 128, "输出功率回退 P_out (dB)", "漏极效率 η (%)"),
        # Class B drops from 78.5% at 0dB to 39% at -6dB
        poly([(422, 222), (510, 198), (596, 162), (668, 102)], MUT, 2.0, "4 3"),
        tx(554, 192, "传统 B 类 (-6 dB 处跌半!)", 9.0, MUT, "700"),
        # Doherty double peak at -6dB and 0dB!
        poly([(422, 222), (510, 174), (586, 104), (626, 122), (668, 102)], ORG, 2.5),
        dot(586, 104, 4.2, GRN, CARD),
        dot(668, 102, 4.2, ORG, CARD),
        tx(556, 98, "Doherty 双效率峰 (-6 dB 仍高效率!)", 9.2, GRN, "700", "middle"),
        tx(546, 246, "主功放先满摆幅高效运行，峰值才唤醒辅助功放有源Load-Pull", 8.9, INK2, "600", "middle"),
    ]
    save("fig_v4_6-pa-classes-backoff", wrap(720, 282, "射频耗电大户功率放大器（PA）：导通角分类与功率回退效率保卫战", "Wi-Fi / 5G 信号绝大部分时间工作在比峰值低 6~9 dB 的平均功率处，回退效率比峰值效率更决定续航", p))

    # fig_v4_7: Zero-IF IQ transceiver & mmWave phased-array beamforming
    p = [
        panel(16, 54, 356, 214, "(a) 现代Zero-IF正交 I/Q 直接变频接收链", BLUE),
        tx(26, 152, "天线", 9.6, INK, "700"),
        ln(54, 148, 78, 148, INK, 1.7, mk="aK"),
        box(80, 128, 56, 40, "LNA", "低噪放大", BLUE_BG, BLUE),
        ln(136, 148, 160, 148, BLUE, 1.7),
        dot(160, 148, 3.0, BLUE),
        # I branch top, Q branch bottom
        ln(160, 148, 160, 106, BLUE, 1.6),
        ln(160, 106, 188, 106, BLUE, 1.6, mk="aB"),
        box(190, 88, 62, 36, "× cos", "I 混频", TEAL_BG, TEAL),
        ln(252, 106, 276, 106, TEAL, 1.6, mk="aG"),
        box(278, 88, 80, 36, "LPF + ADC", "I 基带", GRN_BG, GRN),
        ln(160, 148, 160, 190, BLUE, 1.6),
        ln(160, 190, 188, 190, BLUE, 1.6, mk="aB"),
        box(190, 172, 62, 36, "× (-sin)", "Q 混频 90°", ORG_BG, ORG),
        ln(252, 190, 276, 190, ORG, 1.6, mk="aO"),
        box(278, 172, 80, 36, "LPF + ADC", "Q 基带", GRN_BG, GRN),
        pill(28, 228, 330, 24, "省掉片外镜像滤波器；需校准 DC 失调、偶次失真 IP2 与 IQ 失配", BLUE_BG, BLUE, BLUE, 8.9),

        panel(386, 54, 318, 214, "(b) 毫米波 N 阵元相控阵：电子移相操控空间波束", PURP),
        *[ln(416, yy, 444, yy, PURP, 1.8) for yy in [104, 142, 180, 218]],
        *[tx(406, yy + 4, f"阵元{idx+1}", 8.8, INK2, "700", "end") for idx, yy in enumerate([104, 142, 180, 218])],
        *[box(444, yy - 12, 74, 24, f"移相 {idx}·Δφ", "", PURP_BG, PURP, PURP) for idx, yy in enumerate([104, 142, 180, 218])],
        *[ln(518, yy, 566, 161, PURP, 1.4) for yy in [104, 142, 180, 218]],
        box(566, 139, 54, 44, "Σ", "同相相加", GRN_BG, GRN, GRN),
        # Tilted wavefront
        ln(424, 92, 396, 228, ORG, 1.8, "4 3"),
        tx(632, 152, "阵列增益", 9.8, GRN, "700"),
        tx(632, 170, "+10·lg(N) dB", 10.2, GRN, "700"),
        tx(632, 190, "发射 EIRP", 9.6, ORG, "700"),
        tx(632, 208, "+20·lg(N) dB!", 10.2, ORG, "700"),
    ]
    save("fig_v4_7-zeroif-link-phased", wrap(720, 282, "Zero-IF正交（I/Q）收发机架构与毫米波相控阵空间合成", "I/Q 两路正交保留正负频率符号区分上下边带；毫米波靠多通道相干合成弥补高频自由空间路径损耗", p))


# ============================================================================
# VOL 5 (DIGITAL & SYSTEMS) FIGURES: fig_v5_1..fig_v5_8
# ============================================================================

def gen_vol5():
    # fig_v5_1: CMOS Inverter VTC, short-circuit current & RC propagation delay
    p = [
        panel(16, 54, 344, 214, "(a) CMOS 反相器电压传输曲线（VTC）与翻转瞬间直通电流", BLUE),
        axes(58, 222, 274, 128, "输入 V_in (0 → V_DD)", "V_out / I_sc"),
        poly([(60, 102), (154, 104), (188, 160), (220, 218), (318, 220)], BLUE, 2.5),
        tx(114, 118, "V_out (陡峭高增益过渡区)", 9.3, BLUE, "700"),
        poly([(60, 222), (146, 222), (188, 148), (230, 222), (318, 222)], ORG, 1.9, "4 2"),
        tx(248, 174, "I_sc 短路电流尖峰", 9.2, ORG, "700"),
        tx(188, 251, "稳态下 PMOS 与 NMOS 必有一管彻底关断 → 静态电流≈0!", 9.0, GRN, "700", "middle"),

        panel(374, 54, 330, 214, "(b) 50%→50% 传播延迟 t_p ≈ 0.69·R_eq·C_L 与三大功耗", TEAL),
        axes(414, 182, 266, 86, "t", "电压"),
        poly([(420, 176), (464, 176), (484, 104), (664, 104)], MUT, 1.7, "3 2"),
        poly([(420, 104), (476, 104), (546, 176), (664, 176)], TEAL, 2.3),
        ln(474, 140, 512, 140, RED, 1.8, mk="aR"),
        tx(536, 144, "t_pHL = 0.69·R_n·C_L", 9.4, RED, "700"),
        pill(390, 218, 298, 28, "P_tot = α·C_L·V_DD²·f (平方杠杆!) + P_sc + V_DD·I_leak", BLUE_BG, BLUE, BLUE, 9.2),
    ]
    save("fig_v5_1-cmos-vtc-delay", wrap(720, 282, "数字芯片的原子：CMOS 互补反相器为什么静态不耗电、动态怕高电压？", "稳态零直流通路奠定了百亿晶体管集成可能；动态充放电能耗与 V_DD² 成正比是调压调频（DVFS）的物理根源", p))

    # fig_v5_2: Distributed RC wire L^2 delay, repeater insertion & Miller crosstalk
    p = [
        panel(16, 54, 344, 214, "(a) 长金属互连延迟 ∝ L² 灾难与插入Repeater 分段救赎", BLUE),
        axes(58, 222, 274, 128, "导线长度 L (mm)", "互连延迟 t_wire"),
        poly([(60, 220), (130, 208), (200, 174), (270, 118), (304, 92)], RED, 2.3),
        tx(222, 114, "无缓冲直连：0.38·r·c·L²!", 9.4, RED, "700"),
        poly([(60, 220), (316, 146)], GRN, 2.4),
        tx(244, 182, "最优插入 M 级 Buffer：变线性 ∝ L!", 9.4, GRN, "700"),
        tx(192, 244, "先进工艺细金属线电阻暴涨，连线延迟早已远超逻辑门本身!", 9.0, INK2, "600", "middle"),

        panel(374, 54, 330, 214, "(b) 相邻平行线耦合电容 C_c 与反向翻转 2C_c 密勒串扰", ORG),
        ln(404, 112, 672, 112, RED, 2.6),
        tx(404, 100, "攻击线 Aggressor (0 → V_DD 陡跳!)", 9.5, RED, "700"),
        cap_v(504, 112, 174, "C_c", ORG),
        cap_v(588, 112, 174, "C_c", ORG),
        ln(404, 174, 672, 174, BLUE, 2.6),
        tx(404, 194, "受害线 Victim：①安静时被拉出毛刺；②反向跳时等效 2·C_c!", 9.2, BLUE, "700"),
        pill(390, 222, 298, 26, "防护三招：拉开线距、插入接地屏蔽线、打断长平行走线", ORG_BG, ORG, ORG, 9.2),
    ]
    save("fig_v5_2-elmore-repeater", wrap(720, 282, "当导线比晶体管还慢：Elmore 分布式 RC 平方律与邻线耦合串扰", "长度翻倍时总电阻与总电容同时翻倍（延迟×4）；把长线切成 M 段缓冲可将平方爆炸驯服为线性增长", p))

    # fig_v5_3: STA Setup (next edge) vs Hold (same edge)
    p = [
        panel(16, 54, 344, 214, "(a) 源触发器 FF1 → 组合逻辑云 → 捕获触发器 FF2", BLUE),
        box(34, 106, 68, 54, "FF1", "Launch", BLUE_BG, BLUE),
        ln(102, 133, 134, 133, BLUE, 1.8, mk="aB"),
        box(136, 106, 104, 54, "组合逻辑云", "最长 max / 最短 min", ORG_BG, ORG),
        ln(240, 133, 272, 133, ORG, 1.8, mk="aO"),
        box(274, 106, 68, 54, "FF2", "Capture", GRN_BG, GRN),
        # Clock tree at bottom
        tx(30, 206, "CLK", 9.8, PURP, "700"),
        ln(60, 202, 296, 202, PURP, 1.8),
        ln(68, 202, 68, 160, PURP, 1.6, mk="aP"),
        box(156, 188, 82, 26, "+t_skew 偏斜", "", PURP_BG, PURP, PURP),
        ln(308, 202, 308, 160, PURP, 1.6, mk="aP"),
        tx(188, 244, "正 Skew (FF2 钟晚到)：帮 Setup，但狠坑 Hold!", 9.3, RED, "700", "middle"),

        panel(374, 54, 330, 214, "(b) 时序双窗口：为什么降主频救不活 Hold 违例？", RED),
        ln(402, 118, 684, 118, GRID, 1.3),
        ln(444, 92, 444, 214, PURP, 1.8),
        tx(444, 86, "第 1 拍沿 (t=0)", 9.2, PURP, "700", "middle"),
        ln(626, 92, 626, 214, PURP, 1.8),
        tx(626, 86, "第 2 拍沿 (t=T_clk)", 9.2, PURP, "700", "middle"),
        f'<rect x="444" y="132" width="46" height="32" fill="{RED_BG}" stroke="{RED}" stroke-width="1.5"/>',
        tx(467, 152, "Hold窗", 9.0, RED, "700", "middle"),
        f'<rect x="576" y="132" width="50" height="32" fill="{BLUE_BG}" stroke="{BLUE}" stroke-width="1.5"/>',
        tx(601, 152, "Setup窗", 9.0, BLUE, "700", "middle"),
        tx(536, 194, "• Setup 查第 2 拍沿前赶到 → 加大 T_clk(降频)立刻宽裕!", 9.1, BLUE, "700", "middle"),
        tx(536, 214, "• Hold 查第 1 拍同一沿别太快冲掉旧数 → 与 T_clk 无关!", 9.1, RED, "700", "middle"),
        pill(394, 232, 290, 22, "芯片流片犯了 Hold 违例 = 降频到 1 Hz 照样死机!", RED_BG, RED, RED, 9.2),
    ]
    save("fig_v5_3-sta-setup-hold", wrap(720, 282, "STA（Static Timing Analysis）生死线：下一拍检查的 Setup 与同一拍检查的 Hold", "Setup 怕最长慢路径（高温低压 SS 角最紧），Hold 怕最短快路径（低温高压 FF 角最险，且流片后降频无效）", p))

    # fig_v5_4: CDC metastability barrier, 2-FF synchronizer & Gray-code FIFO
    p = [
        panel(16, 54, 336, 214, "(a) 亚稳态双稳势垒顶与 2-FF 同步器指数衰减", BLUE),
        # Potential curve with middle peak (avoid forbidden English word!)
        poly([
            (46, 156), (76, 184), (104, 170), (144, 114), (184, 98),
            (224, 114), (264, 170), (292, 184), (322, 156)
        ], BLUE, 2.3),
        dot(184, 92, 6.0, RED, CARD),
        tx(184, 80, "0/1 中点势垒顶 (薛定谔停滞!)", 9.2, RED, "700", "middle"),
        tx(76, 200, "稳态 '0'", 9.5, GRN, "700", "middle"),
        tx(292, 200, "稳态 '1'", 9.5, GRN, "700", "middle"),
        pill(28, 222, 312, 28, "2-FF 多等一整拍 T_clk → MTBF ∝ exp(T_res/τ) 暴增亿万倍!", GRN_BG, GRN, GRN, 9.1),

        panel(366, 54, 338, 214, "(b) 多比特总线严禁直接打两拍! 必须走格雷码异步 FIFO", ORG),
        tx(384, 102, "二进制 011→100 (3 位全翻!)", 9.6, RED, "700"),
        tx(582, 102, "→ 同步抓出 000/111 假数!", 9.6, RED, "700"),
        tx(384, 130, "格雷码 010→110 (仅翻 1 位!)", 9.6, GRN, "700"),
        tx(582, 130, "→ 顶多停在旧值，绝无伪码!", 9.6, GRN, "700"),
        box(384, 156, 94, 48, "写时钟域", "数据进双口RAM", BLUE_BG, BLUE),
        ln(478, 180, 514, 180, TEAL, 1.8, mk="aG"),
        box(516, 156, 82, 48, "格雷码指针", "2-FF 跨钟域", TEAL_BG, TEAL),
        ln(598, 180, 622, 180, TEAL, 1.8, mk="aG"),
        box(624, 156, 66, 48, "读域", "判空满", GRN_BG, GRN),
        tx(535, 240, "黄金法则：单比特控制用 2-FF，多比特数据走异步 FIFO / 握手", 9.1, INK, "700", "middle"),
    ]
    save("fig_v5_4-cdc-metastability-fifo", wrap(720, 282, "CDC（Clock-Domain Crossing）：亚稳态无法彻底消灭，但能把故障间隔推到宇宙寿命之外", "异步沿踩进触发器采样窗会让输出卡在半高电平；多比特并行打两拍会因各线偏斜拼出灾难性的假地址", p))

    # fig_v5_5: PDN IR drop + L*di/dt bounce & multi-tier decap Z_target
    p = [
        panel(16, 54, 344, 214, "(a) PDN（Power Delivery Network）：电阻吃静态 IR，电感炸动态 L·di/dt", ORG),
        box(24, 114, 58, 44, "VRM", "片外稳压", BLUE_BG, BLUE),
        ind_h(86, 158, 136, "L_pkg (键合)", 3, RED),
        res_h(160, 228, 136, "R_grid (网格)", ORG),
        ln(228, 136, 326, 136, INK, 1.8),
        cap_v(246, 136, 206, "C_d", GRN),
        gnd(252, 206),
        box(282, 156, 64, 50, "亿万门", "突发翻转!", RED_BG, RED),
        ln(314, 136, 314, 156, RED, 1.8, mk="aR"),
        pill(28, 226, 318, 26, "ΔV_drop = I·R_grid + L_pkg·(di/dt) → 电压塌陷门延迟暴涨!", RED_BG, RED, RED, 9.1),

        panel(374, 54, 330, 214, "(b) 多层级去耦电容接力把全频段 |Z_PDN(f)| 压在目标线以下", BLUE),
        axes(416, 226, 266, 130, "log f (kHz → GHz)", "log |Z_PDN(f)|"),
        ln(416, 138, 676, 138, GRN, 1.8, "5 3"),
        tx(672, 131, "目标阻抗上限 Z_target = ΔV_max / I_max", 8.9, GRN, "700", "end"),
        # Without on-die decap peak breaches Z_target!
        poly([(422, 174), (484, 166), (554, 158), (618, 108), (668, 148)], RED, 1.7, "4 2"),
        tx(596, 95, "无片上去耦：100 MHz 反谐振峰越界!", 8.6, RED, "700", "middle"),
        # With 3-tier decap
        poly([(422, 176), (484, 172), (546, 168), (614, 154), (670, 162)], BLUE, 2.5),
        tx(464, 206, "板级MLCC", 8.8, MUT, "700"),
        tx(546, 206, "封装电容", 8.8, TEAL, "700"),
        tx(628, 206, "片上MOS/MIM", 8.8, BLUE, "700"),
    ]
    save("fig_v5_5-pdn-irdrop-decap", wrap(720, 282, "供电完整性（PI）：为什么电源线不是理想一条横线？", "高频突变电流来不及从板级电源赶来，全靠紧贴逻辑门的On-Die Decap就近“吐电荷”救急", p))

    # fig_v5_6: 6T SRAM cell sizing conflict & Butterfly SNM curve
    p = [
        panel(16, 54, 344, 214, "(a) 6T SRAM 单元：读不扰（CR）与写得进（PR）的尺寸拔河", BLUE),
        box(40, 96, 126, 48, "上拉管 PU (PMOS)", "最弱：让写 '0' 拉得动", PURP_BG, PURP, PURP),
        box(40, 156, 126, 48, "访问管 PG (NMOS)", "居中：位线进出阀门", ORG_BG, ORG, ORG),
        box(188, 126, 154, 54, "下拉管 PD (NMOS)", "最强：读操作时死死摁住 '0'!", BLUE_BG, BLUE, BLUE),
        ln(166, 180, 188, 154, INK2, 1.6),
        ln(166, 120, 188, 154, INK2, 1.6),
        pill(30, 224, 316, 26, "强弱铁律：PD (下拉最强) > PG (访问居中) > PU (上拉最弱)", BLUE_BG, BLUE, BLUE, 9.2),

        panel(374, 54, 330, 214, "(b) Butterfly Curve（蝴蝶曲线）内切正方形 = 噪声容限 SNM", TEAL),
        axes(430, 224, 210, 132, "节点 Q 电压 V_Q", "节点 Q_bar 电压"),
        poly([(430, 94), (496, 98), (535, 159), (574, 220), (636, 224)], BLUE, 2.2),
        poly([(430, 94), (434, 156), (535, 159), (632, 162), (636, 224)], ORG, 2.2),
        f'<rect x="446" y="106" width="52" height="52" fill="{GRN_BG}" stroke="{GRN}" stroke-width="1.8"/>',
        f'<rect x="570" y="164" width="52" height="52" fill="{GRN_BG}" stroke="{GRN}" stroke-width="1.8"/>',
        tx(472, 136, "SNM", 9.6, GRN, "700", "middle"),
        tx(596, 194, "SNM", 9.6, GRN, "700", "middle"),
        tx(538, 246, "低压下 Vth 随机涨落挤瘪翅膀 → 需 6σ 稀有事件良率验证", 8.9, RED, "700", "middle"),
    ]
    save("fig_v5_6-sram-6t-margins", wrap(720, 282, "占据处理器半壁硅片的 6T SRAM：读稳定与写翻转的蝴蝶曲线博弈", "读操作时预充高电平的位线会试图把内部 '0' 节点往上拽（读干扰）；写操作时位线 '0' 又必须拽赢上拉 PMOS", p))

    # fig_v5_7: SerDes ISI pulse tail, CTLE + DFE eye opening & CDR
    p = [
        panel(16, 54, 344, 214, "(a) 损耗信道把窄脉冲拖成漫长尾巴（码间串扰 ISI）", BLUE),
        axes(52, 216, 284, 116, "时间 (UI)", "单比特脉冲 h(t)"),
        poly([(62, 216), (118, 216), (150, 110), (182, 168), (216, 194), (258, 208), (316, 214)], BLUE, 2.4),
        dot(118, 214, 3.8, MUT),
        dot(150, 110, 4.5, GRN, CARD),
        tx(156, 106, "Main-cursor h_0", 9.3, GRN, "700", "start"),
        dot(182, 168, 4.2, RED, CARD),
        dot(216, 194, 4.0, ORG, CARD),
        tx(190, 164, "← Post-cursor h_{+1}, h_{+2} 拖尾", 9.0, RED, "700", "start"),
        pill(28, 236, 316, 22, "CTLE 抬高频压尾巴；DFE 用已判比特减 h_{+1}（不放大噪声!）", TEAL_BG, TEAL, TEAL, 8.9),

        panel(374, 54, 330, 214, "(b) 闭合眼图 → 均衡张开眼图 + CDR（Clock and Data Recovery）采样", GRN),
        box(390, 96, 134, 96, "", "", RED_BG, RED),
        tx(457, 114, "均衡前 (18 dB 损)", 9.3, RED, "700", "middle"),
        *[poly([(398, 144 + off), (457, 144 - off * 0.2), (516, 144 + off)], RED, 1.3) for off in [-18, -6, 6, 18]],
        tx(457, 182, "眼高闭合!", 9.5, RED, "700", "middle"),
        ln(526, 144, 548, 144, GRN, 2.0, mk="aG"),
        box(552, 96, 136, 96, "", "", GRN_BG, GRN),
        tx(620, 114, "CTLE + DFE 后", 9.3, GRN, "700", "middle"),
        f'<polygon points="566,144 620,122 674,144 620,166" fill="{CARD}" stroke="{GRN}" stroke-width="2.0"/>',
        ln(620, 122, 620, 166, BLUE, 1.6, "3 2"),
        dot(620, 144, 3.8, BLUE),
        tx(620, 183, "CDR 锁眼中心!", 9.3, BLUE, "700", "middle"),
        tx(538, 236, "CDR 从边沿跳变提取相位超前/滞后，动态追踪无伴随源时钟的数据流", 8.9, INK2, "600", "middle"),
    ]
    save("fig_v5_7-serdes-ctle-dfe-cdr", wrap(720, 282, "28~112 Gb/s 高速串行链路（SerDes）：在闭死眼图里捞出无误码比特", "并行总线跨板偏斜失控，高速芯片改走串行差分对：发送 FFE + 接收 CTLE + 判决反馈 DFE + CDR 四剑合璧", p))

    # fig_v5_8: RTL-to-GDSII flow & AMS SoC Real-Number Modeling (RNM)
    p = [
        panel(16, 54, 688, 102, "(a) 数字物理实现闭环：从 Verilog RTL 到流片 GDSII 的六道关卡", BLUE),
        *[
            box(28 + i * 112, 88, 96, 52, t, sub, BLUE_BG if i < 3 else TEAL_BG, BLUE if i < 3 else TEAL)
            for i, (t, sub) in enumerate([
                ("1. 逻辑综合", "RTL→门级网表"),
                ("2. 布局规划", "宏单元/电源网"),
                ("3. 布局+CTS", "摆标准单元/时钟树"),
                ("4. 绕线+RC", "金属互连/寄生提取"),
                ("5. STA+PI", "全角时序/压降收敛"),
                ("6. DRC/LVS", "物理版图零违例"),
            ])
        ],
        *[ln(124 + i * 112, 114, 140 + i * 112, 114, INK2, 1.6, mk="aK") for i in range(5)],

        panel(16, 166, 688, 104, "(b) 数模混合 SoC 顶层验证：实数建模（RNM/SV-real）揪出极性反接与握手死锁", ORG),
        box(34, 200, 178, 52, "数字控制核 (Verilog)", "校准状态机 / SPI 寄存器", BLUE_BG, BLUE),
        ln(212, 218, 266, 218, BLUE, 1.8, mk="aB"),
        tx(239, 210, "ctrl[7:0]", 8.8, BLUE, "700", "middle"),
        box(268, 200, 204, 52, "模拟硬核 RNM 实数行为模型", "PLL / ADC / LDO (比SPICE快1000×)", ORG_BG, ORG),
        ln(268, 236, 214, 236, ORG, 1.8, mk="aO"),
        tx(239, 250, "lock / dout", 8.8, ORG, "700", "middle"),
        box(492, 200, 196, 52, "顶层必查致命低级 Bug", "码字极性反、掉电悬空、复位死锁", RED_BG, RED, RED),
    ]
    save("fig_v5_8-rtl-gds-ams-soc", wrap(720, 282, "从代码到硅片闭环：RTL-to-GDSII 签核流水线与数模混合 SoC 协同验证", "超过一半的混合信号流片翻车并非器件公式算错，而是数模边界上的控制字大小端、使能极性与上电顺序漏验", p))


def main():
    gen_pll_extra()
    gen_vol1_extra()
    gen_vol3()
    gen_vol4()
    gen_vol5()
    svgs = sorted(OUT.glob("*.svg"))
    print(f"OK: generated 35 multi-panel textbook SVGs; book/figs/ now has {len(svgs)} valid XML SVGs.")


if __name__ == "__main__":
    main()
