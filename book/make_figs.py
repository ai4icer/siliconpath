#!/usr/bin/env python3
"""Code-generated vector figures for SiliconPath PLL textbook.

- fig1..fig11: generated via matplotlib (when installed).
- fig12..fig16: pure Python + numpy vector SVGs (zero matplotlib required).

Usage (from repo root or book/):
  python3 book/make_figs.py
"""
from pathlib import Path
import numpy as np

BOOK_DIR = Path(__file__).resolve().parent
FIGS_DIR = BOOK_DIR / "figs"
FIGS_DIR.mkdir(parents=True, exist_ok=True)

ACC = "#c2410c"
ACC_SOFT = "#fff7ed"
INK = "#1c1917"
MUT = "#78716c"
GRID = "#e7e5e4"
BLUE = "#0b6bcb"
FONT = "Noto Sans CJK SC, Noto Sans, sans-serif"


def _svg_open(w, h, title=""):
    t = f"<title>{title}</title>" if title else ""
    return [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" '
        f'style="font-family:{FONT};background:#ffffff;">',
        t,
        '<defs>'
        f'<marker id="arr-ink" markerWidth="8" markerHeight="6" refX="7" refY="3" orient="auto">'
        f'<path d="M0,0 L8,3 L0,6 Z" fill="{INK}"/></marker>'
        f'<marker id="arr-acc" markerWidth="8" markerHeight="6" refX="7" refY="3" orient="auto">'
        f'<path d="M0,0 L8,3 L0,6 Z" fill="{ACC}"/></marker>'
        f'<marker id="arr-mut" markerWidth="7" markerHeight="5" refX="6" refY="2.5" orient="auto">'
        f'<path d="M0,0 L7,2.5 L0,5 Z" fill="{MUT}"/></marker>'
        '</defs>',
    ]


def _polyline(pts, color=INK, sw=1.8, dash=None, fill="none"):
    d = " ".join(f"{x:.2f},{y:.2f}" for x, y in pts)
    da = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<polyline points="{d}" fill="{fill}" stroke="{color}" stroke-width="{sw}"{da} stroke-linejoin="round" stroke-linecap="round"/>'


def _text(x, y, s, size=11, color=INK, anchor="middle", weight="normal"):
    s = (s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))
    return (
        f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" fill="{color}" '
        f'text-anchor="{anchor}" font-weight="{weight}">{s}</text>'
    )


def _box(x, y, w, h, title, sub="", fc="#ffffff", ec=INK, tc=INK, sw=1.4):
    parts = [
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="7" ry="7" fill="{fc}" stroke="{ec}" stroke-width="{sw}"/>',
    ]
    if sub:
        parts.append(_text(x + w / 2, y + h / 2 - 4, title, size=11.5, color=tc, weight="bold"))
        parts.append(_text(x + w / 2, y + h / 2 + 12, sub, size=9.2, color=MUT))
    else:
        parts.append(_text(x + w / 2, y + h / 2 + 4, title, size=11.5, color=tc, weight="bold"))
    return parts


def make_fig12_vco_startup():
    """Parallel RLC tank + negative resistance -R_N and startup envelope."""
    W, H = 680, 250
    s = _svg_open(W, H, "LC 振荡器负阻补偿与起振包络")
    s.append(_text(W / 2, 22, "LC 振荡器：负阻补偿损耗与极限环起振包络（示意）", size=13, weight="bold"))

    # Left panel: equivalent circuit
    s.append(_text(142, 46, "等效并联模型", size=10.5, color=MUT))
    top_y, bot_y = 74, 198
    s.append(f'<line x1="48" y1="{top_y}" x2="236" y2="{top_y}" stroke="{INK}" stroke-width="1.6"/>')
    s.append(f'<line x1="48" y1="{bot_y}" x2="236" y2="{bot_y}" stroke="{INK}" stroke-width="1.6"/>')
    # Ground
    s.append(f'<line x1="142" y1="{bot_y}" x2="142" y2="{bot_y+12}" stroke="{INK}" stroke-width="1.6"/>')
    s.append(f'<line x1="128" y1="{bot_y+12}" x2="156" y2="{bot_y+12}" stroke="{INK}" stroke-width="1.6"/>')
    s.append(f'<line x1="133" y1="{bot_y+17}" x2="151" y2="{bot_y+17}" stroke="{INK}" stroke-width="1.4"/>')
    s.append(f'<line x1="138" y1="{bot_y+22}" x2="146" y2="{bot_y+22}" stroke="{INK}" stroke-width="1.2"/>')

    # Inductor L at x=62
    s.append(f'<line x1="62" y1="{top_y}" x2="62" y2="100" stroke="{INK}" stroke-width="1.5"/>')
    ind = "M 62 100 " + " ".join(f"A 9 9 0 0 1 62 {100 + 18*(i+1)}" for i in range(4))
    s.append(f'<path d="{ind}" fill="none" stroke="{INK}" stroke-width="1.7"/>')
    s.append(f'<line x1="62" y1="172" x2="62" y2="{bot_y}" stroke="{INK}" stroke-width="1.5"/>')
    s.append(_text(40, 140, "L", size=11, weight="bold"))

    # Capacitor C at x=116
    s.append(f'<line x1="116" y1="{top_y}" x2="116" y2="128" stroke="{INK}" stroke-width="1.5"/>')
    s.append(f'<line x1="102" y1="128" x2="130" y2="128" stroke="{INK}" stroke-width="2.0"/>')
    s.append(f'<line x1="102" y1="142" x2="130" y2="142" stroke="{INK}" stroke-width="2.0"/>')
    s.append(f'<line x1="116" y1="142" x2="116" y2="{bot_y}" stroke="{INK}" stroke-width="1.5"/>')
    s.append(_text(95, 139, "C", size=11, weight="bold"))

    # Loss resistor Rp at x=168
    s.append(f'<line x1="168" y1="{top_y}" x2="168" y2="108" stroke="{INK}" stroke-width="1.5"/>')
    s.append(f'<rect x="159" y="108" width="18" height="56" fill="#fff" stroke="{INK}" stroke-width="1.5"/>')
    s.append(f'<line x1="168" y1="164" x2="168" y2="{bot_y}" stroke="{INK}" stroke-width="1.5"/>')
    s.append(_text(168, 140, "Rp", size=9.5, color=MUT, weight="bold"))

    # Negative resistance -Rn at x=224
    s.append(f'<line x1="224" y1="{top_y}" x2="224" y2="108" stroke="{ACC}" stroke-width="1.6"/>')
    s.append(f'<rect x="212" y="108" width="24" height="56" rx="3" fill="{ACC_SOFT}" stroke="{ACC}" stroke-width="1.6"/>')
    s.append(f'<line x1="224" y1="164" x2="224" y2="{bot_y}" stroke="{ACC}" stroke-width="1.6"/>')
    s.append(_text(224, 140, "-RN", size=9.2, color=ACC, weight="bold"))
    s.append(_text(142, 236, "起振条件：α = Rp / |RN| ≥ 2.5~3", size=9.5, color=ACC))

    # Divider line
    s.append(f'<line x1="274" y1="42" x2="274" y2="232" stroke="{GRID}" stroke-width="1.4" stroke-dasharray="4 3"/>')

    # Right panel: startup waveform + envelope
    ox, oy, pw, ph = 304, 134, 344, 72
    s.append(_text(ox + pw / 2, 46, "时域起振波形：从热噪声到极限环稳态", size=10.5, color=MUT))
    s.append(f'<line x1="{ox}" y1="{oy}" x2="{ox+pw+10}" y2="{oy}" stroke="{MUT}" stroke-width="1.0" marker-end="url(#arr-mut)"/>')
    s.append(f'<line x1="{ox}" y1="{oy+ph}" x2="{ox}" y2="{oy-ph-8}" stroke="{MUT}" stroke-width="1.0" marker-end="url(#arr-mut)"/>')
    s.append(_text(ox + pw + 8, oy + 14, "t", size=10, color=MUT))
    s.append(_text(ox - 12, oy - ph - 2, "v(t)", size=9.5, color=MUT, anchor="end"))

    t = np.linspace(0, 1.0, 500)
    env = 0.08 + 0.80 * (1 / (1 + np.exp(-10.5 * (t - 0.36))))
    env *= np.minimum(1.0, 0.25 + 1.4 * np.exp(-0.0) * (0.3 + 0.7 * t))  # smooth clip
    # Simpler clean logistic saturation envelope
    env = 0.04 + 0.84 / (1.0 + np.exp(-11.0 * (t - 0.42)))
    v = env * np.cos(2 * np.pi * 15.0 * t)
    xs = ox + t * pw
    s.append(_polyline(list(zip(xs, oy - env * (ph - 8))), color=MUT, sw=1.2, dash="4 3"))
    s.append(_polyline(list(zip(xs, oy + env * (ph - 8))), color=MUT, sw=1.2, dash="4 3"))
    s.append(_polyline(list(zip(xs, oy - v * (ph - 8))), color=ACC, sw=1.6))

    # Region labels
    s.append(_text(ox + 72, oy + ph - 6, "小信号起振 (RHP)", size=9.2, color=MUT))
    s.append(_text(ox + 266, oy + ph - 6, "非线性限幅 → 极限环 A0", size=9.2, color=ACC))
    s.append(f'<line x1="{ox+195}" y1="{oy-ph+6}" x2="{ox+195}" y2="{oy+ph-18}" stroke="{GRID}" stroke-width="1.2" stroke-dasharray="3 3"/>')

    s.append("</svg>")
    (FIGS_DIR / "fig12-vco-startup.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig13_isf():
    """Aligned oscillation voltage and Hajimiri ISF Gamma(omega_0 t)."""
    W, H = 680, 270
    s = _svg_open(W, H, "ISF（Impulse Sensitivity Function） 与注入时刻")
    s.append(_text(W / 2, 22, "脉冲注入时刻与ISF（Impulse Sensitivity Function）（示意）", size=13, weight="bold"))

    ox, pw = 68, 572
    t = np.linspace(0, 2 * np.pi, 400)
    xs = ox + (t / (2 * np.pi)) * pw

    # Top panel: v(t) = cos(t)
    y1, a1 = 92, 42
    s.append(f'<line x1="{ox}" y1="{y1}" x2="{ox+pw+10}" y2="{y1}" stroke="{GRID}" stroke-width="1.1"/>')
    s.append(f'<line x1="{ox}" y1="{y1+a1+8}" x2="{ox}" y2="{y1-a1-10}" stroke="{MUT}" stroke-width="1.0" marker-end="url(#arr-mut)"/>')
    s.append(_text(ox - 10, y1 - a1 + 4, "v(t)", size=10, color=INK, anchor="end", weight="bold"))
    s.append(_polyline(list(zip(xs, y1 - a1 * np.cos(t))), color=INK, sw=2.0))

    # Peak injection at t = pi (or 0, let's use t = 2pi? No, use t = pi trough / peak at t = 0)
    # Better: use sin(t) so peak is at pi/2 and zero-crossing is at pi!
    s.pop()  # replace with sin(t)
    s.append(_polyline(list(zip(xs, y1 - a1 * np.sin(t))), color=INK, sw=2.0))

    x_peak = ox + 0.25 * pw  # pi/2
    x_zero = ox + 0.50 * pw  # pi
    s.append(f'<line x1="{x_peak}" y1="{y1-a1-2}" x2="{x_peak}" y2="{226}" stroke="{MUT}" stroke-width="1.1" stroke-dasharray="4 3"/>')
    s.append(f'<line x1="{x_zero}" y1="{y1}" x2="{x_zero}" y2="{226}" stroke="{ACC}" stroke-width="1.2" stroke-dasharray="4 3"/>')

    # Dots and labels
    s.append(f'<circle cx="{x_peak}" cy="{y1-a1}" r="4.5" fill="{BLUE}"/>')
    s.append(_text(x_peak, y1 - a1 - 10, "波峰注入 Δq：仅改幅度，Δφ ≈ 0", size=9.2, color=BLUE))
    s.append(f'<circle cx="{x_zero}" cy="{y1}" r="4.5" fill="{ACC}"/>')
    s.append(_text(x_zero + 8, y1 - 14, "过零点注入 Δq：最大相位偏移 Δφmax", size=9.2, color=ACC, anchor="start"))

    # Bottom panel: ISF Gamma(wt) = cos(t) (derivative of sin(t))
    y2, a2 = 194, 34
    s.append(f'<line x1="{ox}" y1="{y2}" x2="{ox+pw+10}" y2="{y2}" stroke="{MUT}" stroke-width="1.0" marker-end="url(#arr-mut)"/>')
    s.append(f'<line x1="{ox}" y1="{y2+a2+10}" x2="{ox}" y2="{y2-a2-12}" stroke="{MUT}" stroke-width="1.0" marker-end="url(#arr-mut)"/>')
    s.append(_text(ox - 10, y2 - a2 + 4, "Γ(ω0t)", size=10, color=ACC, anchor="end", weight="bold"))
    s.append(_polyline(list(zip(xs, y2 - a2 * np.cos(t))), color=ACC, sw=2.0))
    s.append(f'<circle cx="{x_peak}" cy="{y2}" r="4.5" fill="{BLUE}"/>')
    s.append(f'<circle cx="{x_zero}" cy="{y2+a2}" r="4.5" fill="{ACC}"/>')
    s.append(_text(x_peak + 6, y2 + 16, "Γ = 0", size=9.2, color=BLUE, anchor="start"))
    s.append(_text(x_zero + 8, y2 + a2 + 3, "|Γ| 最大", size=9.2, color=ACC, anchor="start"))

    # X axis ticks
    for frac, lab in [(0, "0"), (0.25, "π/2"), (0.5, "π"), (0.75, "3π/2"), (1.0, "2π")]:
        tx = ox + frac * pw
        s.append(_text(tx, 246, lab, size=9.5, color=MUT))
    s.append(_text(ox + pw / 2, 263, "振荡相位 ω0t（半波奇对称波形使直流分量 c0 = 0）", size=9.8, color=MUT))

    s.append("</svg>")
    (FIGS_DIR / "fig13-isf.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig14_sdm_shaping():
    """Log-log Sigma-Delta open-loop quantization noise (L=1,2,3) vs PLL LPF."""
    W, H = 680, 286
    s = _svg_open(W, H, "Sigma-Delta 量化噪声整形与环路滤波配合")
    s.append(_text(W / 2, 22, "ΣΔ 量化相位噪声整形（L=1,2,3）与环路低通配合（fref = 40 MHz）", size=12.5, weight="bold"))

    ox, oy, pw, ph = 72, 48, 560, 186
    f_min, f_max = 1e4, 2e7
    y_min, y_max = -170.0, -50.0

    def map_x(f):
        return ox + (np.log10(f) - np.log10(f_min)) / (np.log10(f_max) - np.log10(f_min)) * pw

    def map_y(db):
        db = np.clip(db, y_min, y_max)
        return oy + (y_max - db) / (y_max - y_min) * ph

    # Grid
    for fv, lab in [(1e4, "10 kHz"), (1e5, "100 kHz"), (1e6, "1 MHz"), (1e7, "10 MHz"), (2e7, "20 MHz")]:
        x = map_x(fv)
        s.append(f'<line x1="{x:.1f}" y1="{oy}" x2="{x:.1f}" y2="{oy+ph}" stroke="{GRID}" stroke-width="1"/>')
        s.append(_text(x, oy + ph + 15, lab, size=9, color=MUT))
    for db in [-60, -80, -100, -120, -140, -160]:
        y = map_y(db)
        s.append(f'<line x1="{ox}" y1="{y:.1f}" x2="{ox+pw}" y2="{y:.1f}" stroke="{GRID}" stroke-width="1"/>')
        s.append(_text(ox - 8, y + 3.5, str(db), size=9, color=MUT, anchor="end"))

    s.append(f'<rect x="{ox}" y="{oy}" width="{pw}" height="{ph}" fill="none" stroke="{INK}" stroke-width="1.1"/>')
    s.append(_text(ox + pw / 2, oy + ph + 34, "频偏 Δf", size=10.5, color=INK))
    s.append(f'<text x="18" y="{oy+ph/2}" font-size="10.5" fill="{INK}" text-anchor="middle" transform="rotate(-90 18 {oy+ph/2})">相位噪声 (dBc/Hz)</text>')

    fref = 40e6
    fs = np.logspace(np.log10(f_min), np.log10(f_max), 300)
    fc = 300e3
    # Open-loop L=1,2,3
    def sd_open(ord_L):
        return 10 * np.log10(((2 * np.pi) ** 2 / (12 * fref)) * (2 * np.sin(np.pi * fs / fref)) ** (2 * (ord_L - 1)))

    L1 = sd_open(1)
    L2 = sd_open(2)
    L3 = sd_open(3)
    # 3rd-order PLL (-40 dB/dec) vs 4th-order PLL (-60 dB/dec) applied to L=3
    h_lp3 = -40 * np.log10(np.sqrt(1 + (fs / fc) ** 2))
    h_lp4 = -60 * np.log10(np.sqrt(1 + (fs / fc) ** 2))
    L3_f3 = L3 + h_lp3
    L3_f4 = L3 + h_lp4

    # Draw fc marker
    xfc = map_x(fc)
    s.append(f'<line x1="{xfc:.1f}" y1="{oy}" x2="{xfc:.1f}" y2="{oy+ph}" stroke="{INK}" stroke-width="1.0" stroke-dasharray="3 3"/>')
    s.append(_text(xfc + 4, oy + 14, "fc = 300 kHz", size=8.8, color=INK, anchor="start"))

    s.append(_polyline([(map_x(f), map_y(v)) for f, v in zip(fs, L1)], color=MUT, sw=1.4, dash="5 3"))
    s.append(_polyline([(map_x(f), map_y(v)) for f, v in zip(fs, L2)], color=BLUE, sw=1.5, dash="4 2"))
    s.append(_polyline([(map_x(f), map_y(v)) for f, v in zip(fs, L3)], color=ACC, sw=1.9, dash="6 3"))
    s.append(_polyline([(map_x(f), map_y(v)) for f, v in zip(fs, L3_f3)], color="#b45309", sw=1.8))
    s.append(_polyline([(map_x(f), map_y(v)) for f, v in zip(fs, L3_f4)], color="#15803d", sw=2.1))

    # Direct curve labels with crisp white background halos so zero lines cross text
    def _tag(x, y, txt, color, anchor="middle"):
        tw = sum(9.2 if ord(ch) > 127 else 5.2 for ch in txt) + 6
        rx = x - tw / 2 if anchor == "middle" else (x - tw if anchor == "end" else x)
        s.append(f'<rect x="{rx:.1f}" y="{y-10:.1f}" width="{tw:.1f}" height="13.5" rx="2.5" fill="#ffffff" fill-opacity="0.92"/>')
        s.append(_text(x, y, txt, size=8.6, color=color, anchor=anchor))

    _tag(map_x(1.3e5), map_y(-66) - 8, "L=1（平坦）", MUT)
    _tag(map_x(1.6e6), map_y(-92) - 8, "L=2（+20 dB/dec）", BLUE, anchor="end")
    _tag(map_x(1.85e7), map_y(-66) - 6, "L=3 开环（+40 dB/dec）", ACC, anchor="end")
    _tag(map_x(7.5e6), map_y(-118) - 4, "L=3 + 三阶环路（平顶）", "#b45309", anchor="middle")
    _tag(map_x(5.8e6), map_y(-157), "L=3 + 四阶环路（继续下降）", "#15803d", anchor="end")

    s.append("</svg>")
    (FIGS_DIR / "fig14-sdm-shaping.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig15_adpll_arch():
    """CP-PLL to ADPLL architectural mapping diagram."""
    W, H = 680, 265
    s = _svg_open(W, H, "CP-PLL 与 ADPLL 架构模块映射")
    s.append(_text(W / 2, 22, "从模拟 CP-PLL 到全数字 ADPLL 的模块映射", size=13, weight="bold"))

    # Top row: CP-PLL
    y_top = 60
    s.append(_text(36, y_top + 28, "CP-PLL", size=10.5, color=MUT, anchor="start", weight="bold"))
    s.append(_text(36, y_top + 43, "（模拟）", size=9.2, color=MUT, anchor="start"))
    blocks_top = [
        (106, "PFD + CP", "相位差 → 电流脉冲"),
        (248, "无源 LPF", "R1, C1, C2"),
        (390, "VCO", "Vctrl → f_out"),
        (532, "÷N 分频器", "整数 / ΣΔ 多模"),
    ]
    for x, t, sub in blocks_top:
        s.extend(_box(x, y_top, 114, 52, t, sub, fc="#fafaf9", ec=INK))
    for x1, x2 in [(220, 248), (362, 390), (504, 532)]:
        s.append(f'<line x1="{x1}" y1="{y_top+26}" x2="{x2}" y2="{y_top+26}" stroke="{INK}" stroke-width="1.5" marker-end="url(#arr-ink)"/>')

    # Vertical mapping arrows
    for cx, lab in [(163, "数字化"), (305, "离散算术"), (447, "电容阵列"), (589, "相位累加")]:
        s.append(f'<line x1="{cx}" y1="{y_top+56}" x2="{cx}" y2="152" stroke="{ACC}" stroke-width="1.6" stroke-dasharray="4 3" marker-end="url(#arr-acc)"/>')
        s.append(f'<rect x="{cx-28}" y="121" width="56" height="17" rx="4" fill="#ffffff"/>')
        s.append(_text(cx, 133, lab, size=8.8, color=ACC, weight="bold"))

    # Bottom row: ADPLL
    y_bot = 158
    s.append(_text(36, y_bot + 28, "ADPLL", size=10.5, color=ACC, anchor="start", weight="bold"))
    s.append(_text(36, y_bot + 43, "（数字）", size=9.2, color=ACC, anchor="start"))
    blocks_bot = [
        (106, "TDC", "Δt → 数字码"),
        (248, "DLF (α, ρ)", "比例积分 + IIR"),
        (390, "DCO", "控制字 → f_out"),
        (532, "数字反馈", "计数器 / 相位预测"),
    ]
    for x, t, sub in blocks_bot:
        s.extend(_box(x, y_bot, 114, 52, t, sub, fc=ACC_SOFT, ec=ACC, tc=INK))
    for x1, x2 in [(220, 248), (362, 390), (504, 532)]:
        s.append(f'<line x1="{x1}" y1="{y_bot+26}" x2="{x2}" y2="{y_bot+26}" stroke="{ACC}" stroke-width="1.5" marker-end="url(#arr-acc)"/>')

    # Bottom annotation bar
    s.append(f'<rect x="106" y="226" width="540" height="24" rx="5" fill="#f5f5f4" stroke="{GRID}"/>')
    s.append(_text(376, 242, "核心收益：无大电容漏电、可编程带宽、易自校准  |  新瓶颈：TDC / DCO 量化噪声", size=9.2, color=INK))

    s.append("</svg>")
    (FIGS_DIR / "fig15-adpll-arch.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig16_afc_bands():
    """Multi-band VCO tuning curves showing ~40% overlap and temperature shift."""
    W, H = 680, 270
    s = _svg_open(W, H, "VCO 开关电容阵列多频带调谐与温度漂移")
    s.append(_text(W / 2, 22, "粗调开关电容阵列 + 细调变容管：多频带重叠与温漂余量（示意）", size=12.5, weight="bold"))

    ox, oy, pw, ph = 70, 48, 536, 174
    vmin, vmax = 0.0, 1.0
    fmin, fmax = 3.9, 6.2

    def mx(v): return ox + (v - vmin) / (vmax - vmin) * pw
    def my(f): return oy + (fmax - f) / (fmax - fmin) * ph

    for fv in [4.0, 4.5, 5.0, 5.5, 6.0]:
        y = my(fv)
        s.append(f'<line x1="{ox}" y1="{y:.1f}" x2="{ox+pw}" y2="{y:.1f}" stroke="{GRID}" stroke-width="1"/>')
        s.append(_text(ox - 8, y + 3.5, f"{fv:.1f}", size=9.2, color=MUT, anchor="end"))
    for vv in [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]:
        x = mx(vv)
        s.append(f'<line x1="{x:.1f}" y1="{oy}" x2="{x:.1f}" y2="{oy+ph}" stroke="{GRID}" stroke-width="1"/>')
        s.append(_text(x, oy + ph + 15, f"{vv:.1f}", size=9.2, color=MUT))

    s.append(f'<rect x="{ox}" y="{oy}" width="{pw}" height="{ph}" fill="none" stroke="{INK}" stroke-width="1.1"/>')
    s.append(_text(ox + pw / 2, oy + ph + 33, "变容管控制电压 Vctrl (V)", size=10.5, color=INK))
    s.append(f'<text x="20" y="{oy+ph/2}" font-size="10.5" fill="{INK}" text-anchor="middle" transform="rotate(-90 20 {oy+ph/2})">输出频率 f_out (GHz)</text>')

    # Target frequency line and Vdd/2 AFC clamp line
    ytgt = my(5.05)
    s.append(f'<line x1="{ox}" y1="{ytgt:.1f}" x2="{ox+pw}" y2="{ytgt:.1f}" stroke="{BLUE}" stroke-width="1.2" stroke-dasharray="5 3"/>')
    s.append(_text(ox + 8, ytgt - 6, "目标 f_target = 5.05 GHz", size=8.8, color=BLUE, anchor="start"))
    xmid = mx(0.5)
    s.append(f'<line x1="{xmid:.1f}" y1="{oy}" x2="{xmid:.1f}" y2="{oy+ph}" stroke="{MUT}" stroke-width="1.0" stroke-dasharray="3 3"/>')
    s.append(_text(xmid + 5, oy + 14, "AFC 钳位 Vctrl = VDD/2", size=8.5, color=MUT, anchor="start"))

    # 6 overlapping S-shaped sub-bands (25°C)
    vs = np.linspace(0.08, 0.92, 80)
    s_shape = 0.5 + 0.5 * np.tanh(4.0 * (vs - 0.5))
    centers = [4.25, 4.58, 4.91, 5.24, 5.57, 5.90]
    bw = 0.56  # overlap = (0.56 - 0.33)/0.56 ≈ 41%
    for i, fc in enumerate(centers):
        fs = fc - bw / 2 + bw * s_shape
        col = ACC if i == 2 else "#78716c"
        sw = 2.3 if i == 2 else 1.4
        s.append(_polyline([(mx(v), my(f)) for v, f in zip(vs, fs)], color=col, sw=sw))
        if i in (0, 2, 5):
            s.append(_text(mx(0.93), my(fs[-1]) + 3, f"频带 {i}", size=8.5, color=col, anchor="start"))

    # Temperature-shifted curve for band 2 (100°C shifts down ~0.16 GHz)
    fs_hot = (centers[2] - 0.16) - bw / 2 + bw * s_shape
    s.append(_polyline([(mx(v), my(f)) for v, f in zip(vs, fs_hot)], color=ACC, sw=1.8, dash="5 3"))
    s.append(f'<rect x="{mx(0.06):.1f}" y="{my(fs_hot[0])+3:.1f}" width="150" height="14" rx="2.5" fill="#ffffff" fill-opacity="0.92"/>')
    s.append(_text(mx(0.07), my(fs_hot[0]) + 13, "高温 100°C 下移后仍可锁定", size=8.5, color=ACC, anchor="start"))

    # Steep single-band comparison dashed line
    s.append(_polyline([(mx(0.1), my(4.0)), (mx(0.9), my(6.0))], color="#a8a29e", sw=1.5, dash="6 4"))
    s.append(f'<rect x="{mx(0.56):.1f}" y="{my(4.92)-11:.1f}" width="152" height="14" rx="2.5" fill="#ffffff" fill-opacity="0.92"/>')
    s.append(_text(mx(0.57), my(4.92), "单段粗暴调谐（KVCO 过大）", size=8.3, color="#78716c", anchor="start"))

    s.append("</svg>")
    (FIGS_DIR / "fig16-afc-bands.svg").write_text("\n".join(s), encoding="utf-8")


def generate_matplotlib_figs():
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.patches import FancyBboxPatch, FancyArrowPatch

    plt.rcParams.update({"font.family": "Noto Sans CJK SC", "font.size": 10, "axes.linewidth": 0.8, "figure.dpi": 200})

    # Fig1 harmonic comb
    fig, ax = plt.subplots(figsize=(6.2, 2.6))
    for n in range(55, 66):
        f = n * 40
        h = 1.0 if n == 60 else 0.62 / abs(n - 60) ** 0.7
        ax.plot([f, f], [0, h], color=ACC if n == 60 else MUT, lw=2.2 if n == 60 else 1.4)
    ax.annotate("想要的 2400", xy=(2400, 1.02), ha="center", color=ACC, fontsize=9)
    ax.annotate("2360 杂散", xy=(2360, 0.62), ha="center", color=MUT, fontsize=9)
    ax.annotate("2440 杂散", xy=(2440, 0.62), ha="center", color=MUT, fontsize=9)
    ax.set_xlabel("MHz"); ax.set_ylabel("相对幅度"); ax.set_ylim(0, 1.25)
    ax.set_title("谐波滤波倍频：想要的载波两侧站满杂散", fontsize=11)
    for sp in ["top", "right"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig1-comb.svg"); plt.close(fig)

    # Fig2 drift vs band
    fig, ax = plt.subplots(figsize=(6.2, 2.4))
    ax.axvspan(2400, 2483.5, color="#e7e5e4")
    ax.text(2441, 0.82, "Wi-Fi 频段 2400–2483.5 MHz", ha="center", fontsize=9, color=INK)
    ax.annotate("", xy=(2280, 0.45), xytext=(2520, 0.45), arrowprops=dict(arrowstyle="<->", color=ACC, lw=1.8))
    ax.text(2400, 0.52, "自由振荡器漂移 ±120 MHz", ha="center", color=ACC, fontsize=9)
    ax.plot([2437, 2437], [0.1, 0.7], color=INK, lw=2)
    ax.text(2437, 0.14, "频道 6\n2437", ha="center", fontsize=8)
    ax.set_xlim(2240, 2560); ax.set_ylim(0, 1); ax.set_yticks([])
    ax.set_xlabel("MHz"); ax.set_title("±5% 漂移 vs 整个频段宽度", fontsize=11)
    for sp in ["top", "right", "left"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig2-drift.svg"); plt.close(fig)

    # Fig3 PLL block diagram
    fig, ax = plt.subplots(figsize=(6.4, 2.9)); ax.set_xlim(0, 10); ax.set_ylim(0, 4.4); ax.axis("off")
    def box(x, y, w, h, label, sub=""):
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.06,rounding_size=0.12", fc="white", ec=INK, lw=1.2))
        ax.text(x + w / 2, y + h / 2 + (0.16 if sub else 0), label, ha="center", va="center", fontsize=10)
        if sub: ax.text(x + w / 2, y + h / 2 - 0.3, sub, ha="center", va="center", fontsize=8, color=MUT)
    def arr(x1, y1, x2, y2, label=""):
        ax.add_patch(FancyArrowPatch((x1, y1), (x2, y2), arrowstyle="->", mutation_scale=13, color=INK, lw=1.2))
        if label: ax.text((x1 + x2) / 2, (y1 + y2) / 2 + 0.22, label, ha="center", fontsize=8, color=MUT)
    box(0.2, 2.6, 1.7, 0.9, "晶振", "40 MHz")
    box(2.6, 2.6, 1.6, 0.9, "鉴相器", "比相位")
    box(4.9, 2.6, 1.7, 0.9, "环路滤波器", "平滑成 Vctrl")
    box(7.3, 2.6, 1.7, 0.9, "VCO", "2.4 GHz")
    box(4.9, 0.5, 1.7, 0.9, "分频器", "÷60")
    arr(1.9, 3.05, 2.6, 3.05, "f_ref")
    arr(4.2, 3.05, 4.9, 3.05, "误差")
    arr(6.6, 3.05, 7.3, 3.05)
    arr(9.0, 3.05, 9.7, 3.05, "输出")
    ax.plot([9.35, 9.35, 6.6], [3.05, 0.95, 0.95], color=INK, lw=1.2)
    arr(4.9, 0.95, 3.4, 0.95, "f_div")
    ax.plot([3.4, 3.4], [0.95, 2.6], color=INK, lw=1.2)
    ax.add_patch(FancyArrowPatch((3.4, 2.45), (3.4, 2.6), arrowstyle="->", mutation_scale=13, color=INK))
    ax.text(5, 4.15, "锁相环：盯相位，驯服高频振荡器", ha="center", fontsize=11)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig3-pll.svg"); plt.close(fig)

    # Fig4 phase noise skirt + BW division
    fig, ax = plt.subplots(figsize=(6.2, 2.8))
    f = np.logspace(3, 7.3, 400)
    ref = np.maximum(-85 - 18 * np.log10(f / 1e3), -150)
    vco = -55 - 28 * np.log10(f / 1e3)
    out = np.minimum(ref, vco) + 3 * np.exp(-((np.log10(f) - 5) ** 2) / 0.02)
    ax.semilogx(f, ref, color=MUT, lw=1.4, ls="--", label="参考（+35.6 dB 后）")
    ax.semilogx(f, vco, color=MUT, lw=1.4, ls=":", label="VCO 自由运行")
    ax.semilogx(f, out, color=ACC, lw=2.2, label="PLL 输出")
    ax.axvline(1e5, color=INK, lw=1)
    ax.text(1.15e5, -62, "环路带宽\n100 kHz", fontsize=8)
    ax.text(3e3, -70, "内带：跟参考", fontsize=9, color=ACC)
    ax.text(2e6, -70, "外带：靠 VCO", fontsize=9, color=ACC)
    ax.set_xlabel("频偏 Δf (Hz)"); ax.set_ylabel("相位噪声 (dBc/Hz)")
    ax.set_title("相位噪声裙摆与环路带宽分工（示意）", fontsize=11)
    ax.legend(fontsize=8, frameon=False, loc="lower left"); ax.grid(alpha=0.25, which="both")
    for sp in ["top", "right"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig4-noise.svg"); plt.close(fig)

    # Fig5 PFD+CP timing
    fig, axes = plt.subplots(3, 1, figsize=(6.2, 3.0), sharex=True)
    t = np.linspace(0, 3, 900)
    sq = lambda ph: ((t + ph) % 1 < 0.5).astype(float)
    axes[0].plot(t, sq(0), color=INK, lw=1.6); axes[0].set_ylabel("参考", fontsize=9)
    axes[1].plot(t, sq(0.18), color=MUT, lw=1.6); axes[1].set_ylabel("反馈(滞后)", fontsize=9)
    up = np.zeros_like(t)
    for k in range(3): up[(t >= k) & (t < k + 0.18)] = 1
    axes[2].plot(t, up, color=ACC, lw=1.8); axes[2].set_ylabel("UP 脉冲", fontsize=9)
    axes[2].set_xlabel("时间（参考周期）")
    for ax in axes:
        ax.set_ylim(-0.15, 1.25); ax.set_yticks([])
        for sp in ["top", "right", "left"]: ax.spines[sp].set_visible(False)
    axes[0].set_title("PFD：相位差变成脉冲宽度", fontsize=11)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig5-pfd.svg"); plt.close(fig)

    # Fig6 Bode with zero
    fig, (a1, a2) = plt.subplots(2, 1, figsize=(6.2, 3.4), sharex=True)
    w = np.logspace(4, 7.5, 400); wz = 2 * np.pi * 8e4
    H = (1 + 1j * w / wz) / (1j * w) ** 2
    H = H / np.abs(H[np.argmin(abs(w - 2 * np.pi * 3e5))])
    a1.semilogx(w / 2 / np.pi, 20 * np.log10(np.abs(H)), color=ACC, lw=2)
    a1.axhline(0, color=MUT, lw=0.8); a1.set_ylabel("增益 dB"); a1.grid(alpha=0.25, which="both")
    a2.semilogx(w / 2 / np.pi, np.angle(H, deg=True), color=INK, lw=2)
    a2.axhline(-180, color=MUT, lw=0.8, ls="--"); a2.set_ylabel("相位 °")
    a2.set_xlabel("频率 Hz"); a2.grid(alpha=0.25, which="both")
    a1.set_title("串联零点把相位从 -180° 拉回来", fontsize=11)
    for ax in (a1, a2):
        for sp in ["top", "right"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig6-bode.svg"); plt.close(fig)

    # Fig7 ripple with/without C2
    fig, ax = plt.subplots(figsize=(6.2, 2.6))
    tt = np.linspace(0, 2, 800); pulse = ((tt % 1) < 0.06).astype(float)
    ax.plot(tt, pulse * 0.8, color=ACC, lw=1.8, label="无 C2：电阻跳变纹波")
    smooth = np.convolve(pulse, np.ones(60) / 60, mode="same") * 2.2
    ax.plot(tt, smooth, color=INK, lw=1.8, label="加 C2 后平滑")
    ax.set_xlabel("时间（参考周期）"); ax.set_ylabel("Vctrl 纹波（示意）")
    ax.set_title("并联小电容抑制控制电压纹波", fontsize=11)
    ax.legend(fontsize=8, frameon=False)
    for sp in ["top", "right"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig7-ripple.svg"); plt.close(fig)

    # Fig8 Leeson regions
    fig, ax = plt.subplots(figsize=(6.2, 2.8))
    f = np.logspace(3, 7, 400)
    L = np.where(f > 3e5, -60 - 30 * np.log10(3e2) - 20 * np.log10(f / 3e5), -60 - 30 * np.log10(f / 1e3))
    L = np.maximum(L, -155)
    ax.semilogx(f, L, color=ACC, lw=2.2)
    ax.text(2e3, -85, "1/f³ 区\n闪烁上变频", fontsize=9)
    ax.text(2e5, -105, "1/f² 区", fontsize=9)
    ax.text(5e6, -140, "噪声底", fontsize=9)
    ax.set_xlabel("频偏 Hz"); ax.set_ylabel("相位噪声 dBc/Hz")
    ax.set_title("振荡器相位噪声的三个区域（示意）", fontsize=11)
    ax.grid(alpha=0.25, which="both")
    for sp in ["top", "right"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig8-leeson.svg"); plt.close(fig)

    # Fig9 fractional-N averaging
    fig, ax = plt.subplots(figsize=(6.2, 2.6))
    seq = [60, 60, 60, 60, 61] * 4
    ax.step(range(len(seq)), seq, where="mid", color=ACC, lw=2)
    ax.axhline(60.2, color=INK, ls="--", lw=1.2)
    ax.text(19, 60.23, "平均 60.2", ha="right", fontsize=9)
    ax.set_ylim(59.7, 61.4); ax.set_yticks([60, 61])
    ax.set_xlabel("参考周期"); ax.set_ylabel("瞬时分频比")
    ax.set_title("小数分频：60 与 61 交替，平均出小数", fontsize=11)
    for sp in ["top", "right"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig9-fracn.svg"); plt.close(fig)

    # Fig10 DCO cap array
    fig, ax = plt.subplots(figsize=(6.2, 2.6))
    codes = np.arange(0, 64)
    freq = 2.4e3 - 2.5 * codes + np.random.default_rng(1).normal(0, 0.35, 64)
    ax.plot(codes, freq, "o-", ms=3, color=ACC, lw=1.4)
    ax.set_xlabel("电容阵列控制字"); ax.set_ylabel("频率 MHz")
    ax.set_title("DCO：控制字阶梯调频（示意）", fontsize=11)
    ax.grid(alpha=0.25)
    for sp in ["top", "right"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig10-dco.svg"); plt.close(fig)

    # Fig11 injection locking range
    fig, ax = plt.subplots(figsize=(6.2, 2.6))
    df = np.linspace(-60, 60, 400); lock = 25
    phase = np.where(np.abs(df) < lock, np.arcsin(df / lock) * 180 / np.pi, np.nan)
    ax.plot(df, phase, color=ACC, lw=2.2)
    ax.axvspan(-lock, lock, color="#e7e5e4")
    ax.text(0, 55, "锁定区", ha="center", fontsize=9)
    ax.set_xlabel("注入频率偏移 MHz"); ax.set_ylabel("稳态相位差 °")
    ax.set_title("注入锁定范围（Adler 直觉，示意）", fontsize=11)
    ax.grid(alpha=0.25)
    for sp in ["top", "right"]: ax.spines[sp].set_visible(False)
    fig.tight_layout(); fig.savefig(FIGS_DIR / "fig11-injection.svg"); plt.close(fig)


def _halo_text(x, y, s, size=9.2, color=INK, anchor="start", weight="normal"):
    """Draw readable label over curves using a crisp translucent white backing pill."""
    est_w = sum(size * (0.98 if ord(ch) > 127 else 0.58) for ch in s) + 6
    rx = x - 3 if anchor == "start" else (x - est_w / 2 if anchor == "middle" else x - est_w + 3)
    return (
        f'<rect x="{rx:.1f}" y="{y - size + 0.5:.1f}" width="{est_w:.1f}" height="{size + 4:.1f}" '
        f'rx="2.5" fill="#ffffff" fill-opacity="0.90"/>'
        + _text(x, y, s, size=size, color=color, anchor=anchor, weight=weight)
    )


def _nmos_sym(cx, cy, label="", flip=False):
    """Minimal textbook NMOS symbol centered around gate-channel x=cx, mid-height y=cy."""
    d = -1 if flip else 1
    parts = [
        # Gate lead & bar
        f'<line x1="{cx - 22*d}" y1="{cy}" x2="{cx - 7*d}" y2="{cy}" stroke="{INK}" stroke-width="1.5"/>',
        f'<line x1="{cx - 7*d}" y1="{cy - 15}" x2="{cx - 7*d}" y2="{cy + 15}" stroke="{INK}" stroke-width="1.9"/>',
        # Channel bar
        f'<line x1="{cx - 2*d}" y1="{cy - 15}" x2="{cx - 2*d}" y2="{cy + 15}" stroke="{INK}" stroke-width="2.1"/>',
        # Drain & Source horizontal arms + vertical leads
        f'<line x1="{cx - 2*d}" y1="{cy - 11}" x2="{cx + 12*d}" y2="{cy - 11}" stroke="{INK}" stroke-width="1.5"/>',
        f'<line x1="{cx + 12*d}" y1="{cy - 11}" x2="{cx + 12*d}" y2="{cy - 26}" stroke="{INK}" stroke-width="1.5"/>',
        f'<line x1="{cx - 2*d}" y1="{cy + 11}" x2="{cx + 12*d}" y2="{cy + 11}" stroke="{INK}" stroke-width="1.5"/>',
        f'<line x1="{cx + 12*d}" y1="{cy + 11}" x2="{cx + 12*d}" y2="{cy + 26}" stroke="{INK}" stroke-width="1.5"/>',
    ]
    # Small outward arrow on source indicating NMOS
    ax = cx + 10 * d
    parts.append(
        f'<polygon points="{ax},{cy + 11} {ax - 5*d},{cy + 8} {ax - 5*d},{cy + 14}" fill="{INK}"/>'
    )
    if label:
        parts.append(_text(cx + 18 * d, cy + 4, label, size=9.8, color=INK, anchor="start" if not flip else "end", weight="bold"))
    return parts


def _gnd_sym(x, y):
    return [
        f'<line x1="{x}" y1="{y}" x2="{x}" y2="{y+10}" stroke="{INK}" stroke-width="1.4"/>',
        f'<line x1="{x-11}" y1="{y+10}" x2="{x+11}" y2="{y+10}" stroke="{INK}" stroke-width="1.6"/>',
        f'<line x1="{x-7}" y1="{y+14}" x2="{x+7}" y2="{y+14}" stroke="{INK}" stroke-width="1.4"/>',
        f'<line x1="{x-3}" y1="{y+18}" x2="{x+3}" y2="{y+18}" stroke="{INK}" stroke-width="1.2"/>',
    ]


def _res_v(x, y1, y2, label=""):
    """Vertical resistor rectangle between y1 and y2."""
    ym = (y1 + y2) / 2
    rh = 32
    parts = [
        f'<line x1="{x}" y1="{y1}" x2="{x}" y2="{ym - rh/2}" stroke="{INK}" stroke-width="1.5"/>',
        f'<rect x="{x-7}" y="{ym - rh/2}" width="14" height="{rh}" fill="#fff" stroke="{INK}" stroke-width="1.5"/>',
        f'<line x1="{x}" y1="{ym + rh/2}" x2="{x}" y2="{y2}" stroke="{INK}" stroke-width="1.5"/>',
    ]
    if label:
        parts.append(_text(x + 12, ym + 4, label, size=9.6, color=INK, anchor="start", weight="bold"))
    return parts


def make_fig_v1_1_mos_iv():
    """NMOS ID-VDS family of curves with saturation boundary VDS=Vov."""
    W, H = 680, 265
    s = _svg_open(W, H, "NMOS 输出特性曲线与工作区划分")
    s.append(_text(W / 2, 22, "NMOS 输出特性曲线（教学长沟道模型：μnCox=200 μA/V², W/L=50, λ=0.10 V⁻¹）", size=12, weight="bold"))

    ox, oy, pw, ph = 72, 218, 550, 174
    vds_max, id_max = 1.2, 1.0  # mA
    mx = lambda v: ox + (v / vds_max) * pw
    my = lambda i: oy - (i / id_max) * ph

    # Triode shading under parabola I_D = 0.5 * k * Vds^2 = 0.5 * 10 * Vds^2 (mA)
    k = 0.5 * 200e-6 * 50 * 1e3  # 5 mA/V^2
    v_par = np.linspace(0, 0.44, 60)
    i_par = k * (v_par ** 2)
    poly_pts = [(mx(0), my(0))] + [(mx(v), my(min(i, id_max))) for v, i in zip(v_par, i_par)] + [(mx(0), my(id_max))]
    pts_str = " ".join(f"{x:.1f},{y:.1f}" for x, y in poly_pts)
    s.append(f'<polygon points="{pts_str}" fill="{ACC_SOFT}"/>')

    # Grid
    for v in np.arange(0.2, 1.21, 0.2):
        s.append(f'<line x1="{mx(v):.1f}" y1="{oy-ph}" x2="{mx(v):.1f}" y2="{oy}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(mx(v), oy + 16, f"{v:.1f}", size=9.2, color=MUT))
    for i in np.arange(0.2, 1.01, 0.2):
        s.append(f'<line x1="{ox}" y1="{my(i):.1f}" x2="{ox+pw}" y2="{my(i):.1f}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(ox - 8, my(i) + 3, f"{i:.1f}", size=9.2, color=MUT, anchor="end"))
    s.append(_text(ox - 8, oy + 3, "0", size=9.2, color=MUT, anchor="end"))
    s.append(f'<line x1="{ox}" y1="{oy}" x2="{ox+pw+12}" y2="{oy}" stroke="{INK}" stroke-width="1.2" marker-end="url(#arr-ink)"/>')
    s.append(f'<line x1="{ox}" y1="{oy}" x2="{ox}" y2="{oy-ph-12}" stroke="{INK}" stroke-width="1.2" marker-end="url(#arr-ink)"/>')
    s.append(_text(ox + pw / 2, oy + 34, "漏源电压 VDS (V)", size=10.5, color=INK))
    s.append(_text(22, oy - ph / 2, "ID (mA)", size=10.5, color=INK))

    # Curves for Vov = 0.1, 0.2, 0.3, 0.4 V
    vds = np.linspace(0, 1.2, 160)
    lam = 0.10
    for vov, col, sw in [(0.1, "#9ca3af", 1.5), (0.2, ACC, 2.4), (0.3, BLUE, 1.8), (0.4, INK, 1.6)]:
        ids = np.where(
            vds < vov,
            2 * k * (vov * vds - 0.5 * vds ** 2),
            k * (vov ** 2) * (1 + lam * vds),
        )
        s.append(_polyline([(mx(v), my(i)) for v, i in zip(vds, ids) if i <= id_max], color=col, sw=sw))
        i_end = k * (vov ** 2) * (1 + lam * 1.15)
        if i_end <= 0.96:
            s.append(_text(mx(1.18), my(i_end) - 6, f"Vov={vov:.1f} V", size=9, color=col, anchor="end", weight="bold" if vov == 0.2 else "normal"))

    # Parabolic boundary VDS = Vov
    s.append(_polyline([(mx(v), my(i)) for v, i in zip(v_par, i_par) if i <= id_max], color=ACC, sw=1.5, dash="5 3"))
    s.append(_halo_text(mx(0.32), my(0.84), "饱和边界 VDS = Vov", size=9.0, color=ACC, anchor="start", weight="bold"))
    s.append(_halo_text(mx(0.08), my(0.62), "线性区", size=9.5, color=ACC, anchor="middle", weight="bold"))
    s.append(_halo_text(mx(0.75), my(0.68), "饱和区（放大工作区）", size=9.8, color=BLUE, anchor="middle", weight="bold"))

    # Operating point dot for Ex 1.1 (Vov=0.2, Vds=0.6, Id=0.212 mA incl CLM / ~0.2 mA nominal)
    qx, qy = mx(0.6), my(k * 0.04 * (1 + lam * 0.6))
    s.append(f'<circle cx="{qx:.1f}" cy="{qy:.1f}" r="4.8" fill="{ACC}" stroke="#fff" stroke-width="1.4"/>')
    s.append(_halo_text(qx, qy - 10, "例 1.1 静态点 Q (0.6 V, ~200 μA)", size=8.8, color=ACC, anchor="middle", weight="bold"))

    s.append("</svg>")
    (FIGS_DIR / "fig_v1_1-mos-iv.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig_v1_2_cs_loadline():
    """Common-source amplifier schematic + resistive vs active load-line comparison."""
    W, H = 680, 260
    s = _svg_open(W, H, "共源放大器电路与电阻/有源负载对比")
    s.append(_text(W / 2, 22, "共源放大器（CS）：电阻负载 vs 有源电流源负载的摆幅与增益", size=12.5, weight="bold"))

    # Left: CS schematic
    s.append(_text(122, 46, "基本共源放大器", size=10.5, color=MUT))
    s.append(f'<line x1="90" y1="62" x2="154" y2="62" stroke="{INK}" stroke-width="1.6"/>')
    s.append(_text(122, 56, "VDD = 1.2 V", size=9.5, color=ACC, weight="bold"))
    s.extend(_res_v(122, 62, 118, "RD = 3 kΩ"))
    s.extend(_nmos_sym(110, 152, "M1"))
    s.extend(_gnd_sym(122, 178))
    s.append(f'<line x1="122" y1="118" x2="122" y2="126" stroke="{INK}" stroke-width="1.5"/>')
    # Input/Output ports
    s.append(f'<circle cx="72" cy="152" r="3" fill="#fff" stroke="{INK}" stroke-width="1.4"/>')
    s.append(f'<line x1="75" y1="152" x2="88" y2="152" stroke="{INK}" stroke-width="1.5"/>')
    s.append(_text(66, 156, "vin", size=9.8, color=BLUE, anchor="end", weight="bold"))
    s.append(f'<line x1="122" y1="118" x2="168" y2="118" stroke="{INK}" stroke-width="1.5"/>')
    s.append(f'<circle cx="171" cy="118" r="3" fill="#fff" stroke="{INK}" stroke-width="1.4"/>')
    s.append(_text(178, 122, "vout", size=9.8, color=ACC, anchor="start", weight="bold"))
    s.append(_text(122, 232, "Av = −gm (RD || ro)", size=9.8, color=INK, weight="bold"))
    s.append(_text(122, 248, "电阻负载：Av = −5.66 (15.1 dB)", size=8.8, color=MUT))

    # Divider
    s.append(f'<line x1="238" y1="42" x2="238" y2="246" stroke="{GRID}" stroke-width="1.3" stroke-dasharray="4 3"/>')

    # Right: Load-line plane ID-VOUT
    ox, oy, pw, ph = 292, 212, 344, 152
    mx = lambda v: ox + (v / 1.2) * pw
    my = lambda i: oy - (i / 0.45) * ph
    s.append(_text(ox + pw / 2, 46, "ID–VOUT 负载线对比（同一 M1，静态点 Q = 0.6 V, 0.2 mA）", size=10.2, color=MUT))

    for v in [0.2, 0.4, 0.6, 0.8, 1.0, 1.2]:
        s.append(f'<line x1="{mx(v):.1f}" y1="{oy-ph}" x2="{mx(v):.1f}" y2="{oy}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(mx(v), oy + 15, f"{v:.1f}", size=8.8, color=MUT))
    for i in [0.1, 0.2, 0.3, 0.4]:
        s.append(f'<line x1="{ox}" y1="{my(i):.1f}" x2="{ox+pw}" y2="{my(i):.1f}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(ox - 6, my(i) + 3, f"{i:.1f}", size=8.8, color=MUT, anchor="end"))
    s.append(f'<line x1="{ox}" y1="{oy}" x2="{ox+pw+10}" y2="{oy}" stroke="{INK}" stroke-width="1.2" marker-end="url(#arr-ink)"/>')
    s.append(f'<line x1="{ox}" y1="{oy}" x2="{ox}" y2="{oy-ph-10}" stroke="{INK}" stroke-width="1.2" marker-end="url(#arr-ink)"/>')
    s.append(_text(ox + pw / 2, oy + 32, "输出电压 VOUT (V)", size=10, color=INK))
    s.append(_text(255, oy - ph / 2, "ID(mA)", size=9.5, color=INK))

    # M1 curve Vov=0.2V
    vds = np.linspace(0, 1.2, 120)
    k = 5.0
    ids_m1 = np.where(vds < 0.2, 2 * k * (0.2 * vds - 0.5 * vds ** 2), k * 0.04 * (1 + 0.1 * (vds - 0.6)))
    s.append(_polyline([(mx(v), my(i)) for v, i in zip(vds, ids_m1) if i <= 0.45], color=INK, sw=1.8))

    # Resistive load line RD = 3 kOhm -> ID = (1.2 - Vout)/3k
    s.append(_polyline([(mx(0.0), my(0.4)), (mx(1.2), my(0.0))], color=BLUE, sw=2.1))
    s.append(_halo_text(mx(0.28), my(0.32), "电阻 RD = 3 kΩ（斜率 −1/3k）", size=8.5, color=BLUE, anchor="start", weight="bold"))

    # Active load line rop = 50 kOhm through (0.6, 0.2)
    s.append(_polyline([(mx(0.0), my(0.2 + 0.6 / 50)), (mx(1.2), my(0.2 - 0.6 / 50))], color=ACC, sw=2.2, dash="6 3"))
    s.append(_halo_text(mx(0.84), my(0.23), "有源 PMOS 负载 rop = 50 kΩ", size=8.5, color=ACC, anchor="middle", weight="bold"))
    s.append(_halo_text(mx(0.84), my(0.28), "几乎水平 → Av = −50 (34 dB)", size=8.3, color=ACC, anchor="middle"))

    # Q point
    s.append(f'<circle cx="{mx(0.6):.1f}" cy="{my(0.2):.1f}" r="4.5" fill="{ACC}" stroke="#fff" stroke-width="1.3"/>')
    s.append(_halo_text(mx(0.6), my(0.15), "Q (0.6 V, 0.2 mA)", size=8.4, color=INK, anchor="middle", weight="bold"))

    s.append("</svg>")
    (FIGS_DIR / "fig_v1_2-cs-loadline.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig_v1_3_cs_degen_cascode():
    """Side-by-side source degeneration CS and telescopic cascode with headroom bars."""
    W, H = 680, 260
    s = _svg_open(W, H, "源极退化与共源共栅结构及电压裕量")
    s.append(_text(W / 2, 22, "提升线性度与增益的两板斧：源极退化 vs Cascode（共源共栅）", size=12.5, weight="bold"))

    # Left: Source-degenerated CS
    s.append(_text(146, 46, "(a) 源极退化共源放大器", size=10.5, color=MUT, weight="bold"))
    s.append(f'<line x1="118" y1="60" x2="174" y2="60" stroke="{INK}" stroke-width="1.5"/>')
    s.append(_text(146, 55, "VDD", size=9, color=ACC, weight="bold"))
    s.extend(_res_v(146, 60, 104, "RD"))
    s.extend(_nmos_sym(134, 130, "M1"))
    s.extend(_res_v(146, 156, 202, "RS = 500 Ω"))
    s.extend(_gnd_sym(146, 202))
    s.append(f'<line x1="146" y1="104" x2="192" y2="104" stroke="{INK}" stroke-width="1.4"/>')
    s.append(_text(197, 108, "vout", size=9.2, color=ACC, anchor="start", weight="bold"))
    s.append(_text(106, 134, "vin", size=9.2, color=BLUE, anchor="end", weight="bold"))
    s.append(_text(146, 234, "Gm = gm / (1 + gmRS) = 1.0 mS", size=9.0, color=BLUE))
    s.append(_text(146, 249, "Rout ≈ ro + (1 + gmro)RS = 100.5 kΩ", size=9.0, color=INK))

    # Divider
    s.append(f'<line x1="286" y1="42" x2="286" y2="248" stroke="{GRID}" stroke-width="1.3" stroke-dasharray="4 3"/>')

    # Middle: Telescopic Cascode
    s.append(_text(398, 46, "(b) Cascode（共源共栅）", size=10.5, color=MUT, weight="bold"))
    s.append(f'<line x1="370" y1="60" x2="426" y2="60" stroke="{INK}" stroke-width="1.5"/>')
    s.append(_text(398, 55, "VDD = 1.2 V", size=9, color=ACC, weight="bold"))
    s.append(f'<line x1="398" y1="60" x2="398" y2="86" stroke="{INK}" stroke-width="1.5" stroke-dasharray="3 2"/>')
    s.append(_text(406, 76, "PMOS Cascode 负载", size=8.3, color=MUT, anchor="start"))
    s.extend(_nmos_sym(386, 118, "M2 (CG)"))
    s.append(_text(358, 122, "Vb", size=9.2, color=ACC, anchor="end", weight="bold"))
    s.append(f'<line x1="398" y1="144" x2="398" y2="152" stroke="{INK}" stroke-width="1.5"/>')
    s.extend(_nmos_sym(386, 178, "M1 (CS)"))
    s.append(_text(358, 182, "vin", size=9.2, color=BLUE, anchor="end", weight="bold"))
    s.extend(_gnd_sym(398, 204))
    s.append(f'<line x1="398" y1="88" x2="444" y2="88" stroke="{INK}" stroke-width="1.4"/>')
    s.append(_text(449, 92, "vout", size=9.2, color=ACC, anchor="start", weight="bold"))
    s.append(_text(398, 234, "Rout ≈ gm2 ro2 ro1 = 5.10 MΩ", size=9.0, color=ACC, weight="bold"))
    s.append(_text(398, 249, "配匹配 PMOS 负载 → |Av| = 74.2 dB", size=8.8, color=INK))

    # Divider
    s.append(f'<line x1="518" y1="42" x2="518" y2="248" stroke="{GRID}" stroke-width="1.3" stroke-dasharray="4 3"/>')

    # Right: 1.2 V headroom bars comparing CS vs Cascode
    s.append(_text(598, 46, "(c) 1.2 V 裕量分配", size=10.2, color=MUT, weight="bold"))
    bx1, bx2, bw, by0, bh = 548, 614, 34, 68, 150
    s.append(_text(bx1 + bw/2, 62, "单管", size=8.8, color=INK))
    s.append(_text(bx2 + bw/2, 62, "Cascode", size=8.8, color=INK))
    # Single stage: Vov_p (0.2), Swing (0.8), Vov_n (0.2)
    h_unit = bh / 1.2
    s.append(f'<rect x="{bx1}" y="{by0}" width="{bw}" height="{0.2*h_unit:.1f}" fill="#cbd5e1" stroke="{INK}" stroke-width="0.9"/>')
    s.append(f'<rect x="{bx1}" y="{by0+0.2*h_unit:.1f}" width="{bw}" height="{0.8*h_unit:.1f}" fill="{ACC_SOFT}" stroke="{ACC}" stroke-width="1.1"/>')
    s.append(f'<rect x="{bx1}" y="{by0+1.0*h_unit:.1f}" width="{bw}" height="{0.2*h_unit:.1f}" fill="#cbd5e1" stroke="{INK}" stroke-width="0.9"/>')
    s.append(_text(bx1 + bw/2, by0 + 0.62*h_unit, "0.8V", size=8.8, color=ACC, weight="bold"))
    s.append(_text(bx1 + bw/2, by0 + 0.14*h_unit, "Vov", size=7.2, color=INK))
    s.append(_text(bx1 + bw/2, by0 + 1.14*h_unit, "Vov", size=7.2, color=INK))
    # Cascode: 2*Vov_p (0.4), Swing (0.4), 2*Vov_n (0.4)
    s.append(f'<rect x="{bx2}" y="{by0}" width="{bw}" height="{0.4*h_unit:.1f}" fill="#cbd5e1" stroke="{INK}" stroke-width="0.9"/>')
    s.append(f'<rect x="{bx2}" y="{by0+0.4*h_unit:.1f}" width="{bw}" height="{0.4*h_unit:.1f}" fill="#eaf3fd" stroke="{BLUE}" stroke-width="1.1"/>')
    s.append(f'<rect x="{bx2}" y="{by0+0.8*h_unit:.1f}" width="{bw}" height="{0.4*h_unit:.1f}" fill="#cbd5e1" stroke="{INK}" stroke-width="0.9"/>')
    s.append(_text(bx2 + bw/2, by0 + 0.62*h_unit, "0.4V", size=8.8, color=BLUE, weight="bold"))
    s.append(_text(bx2 + bw/2, by0 + 0.24*h_unit, "2Vov", size=7.4, color=INK))
    s.append(_text(bx2 + bw/2, by0 + 1.04*h_unit, "2Vov", size=7.4, color=INK))
    s.append(_text(598, 236, "每管留 0.2 V Vov", size=8.5, color=MUT))
    s.append(_text(598, 249, "增益↑，但摆幅减半", size=8.5, color=ACC, weight="bold"))

    s.append("</svg>")
    (FIGS_DIR / "fig_v1_3-cs-degen-cascode.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig_v1_4_three_topologies():
    """Unified comparison of CS / CG / Source Follower topologies."""
    W, H = 680, 240
    s = _svg_open(W, H, "三大单级放大拓扑对比：CS / CG / Source Follower")
    s.append(_text(W / 2, 22, "单级放大三兄弟：固定哪一端，决定输入/输出阻抗与反相性", size=12.5, weight="bold"))

    cards = [
        (24, "共源 (CS)", "源极交流接地", "vin → G    D → vout", "Rin = 高 (∞) · Rout = 中/高", "反相放大电压（主力增益级）", ACC),
        (246, "共栅 (CG)", "栅极交流接地", "vin → S    D → vout", "Rin ≈ 1/gm · Rout = 高", "同相电流缓冲（抗密勒/宽带）", BLUE),
        (468, "源随 (SF/CD)", "漏极交流接地", "vin → G    S → vout", "Rin = 高 · Rout ≈ 1/gm", "同相电压缓冲（|Av| ≈ 0.83）", INK),
    ]
    for x, title, sub, io, zinfo, role, col in cards:
        s.append(f'<rect x="{x}" y="44" width="188" height="178" rx="10" fill="#fff" stroke="{col}" stroke-width="1.6"/>')
        s.append(f'<rect x="{x}" y="44" width="188" height="32" rx="9" fill="{ACC_SOFT if col==ACC else ("#eaf3fd" if col==BLUE else "#f5f5f4")}"/>')
        s.append(_text(x + 94, 65, title, size=12, color=col, weight="bold"))
        s.append(_text(x + 94, 91, sub, size=9.2, color=MUT))
        # Mini NMOS block inside each card
        cx, cy = x + 88, 126
        s.extend(_nmos_sym(cx, cy))
        if "CS" in title:
            s.append(_text(cx - 28, cy + 4, "in", size=8.6, color=BLUE, anchor="end", weight="bold"))
            s.append(_text(cx + 18, cy - 20, "out", size=8.6, color=ACC, anchor="start", weight="bold"))
            s.append(_text(cx + 18, cy + 28, "AC GND", size=7.8, color=MUT, anchor="start"))
        elif "CG" in title:
            s.append(_text(cx - 28, cy + 4, "Vb", size=8.4, color=MUT, anchor="end", weight="bold"))
            s.append(_text(cx + 18, cy - 20, "out", size=8.6, color=ACC, anchor="start", weight="bold"))
            s.append(_text(cx + 18, cy + 28, "in", size=8.6, color=BLUE, anchor="start", weight="bold"))
        else:
            s.append(_text(cx - 28, cy + 4, "in", size=8.6, color=BLUE, anchor="end", weight="bold"))
            s.append(_text(cx + 18, cy - 20, "VDD", size=7.8, color=MUT, anchor="start"))
            s.append(_text(cx + 18, cy + 28, "out", size=8.6, color=ACC, anchor="start", weight="bold"))
        s.append(_text(x + 94, 178, io, size=8.6, color=INK, weight="bold"))
        s.append(_text(x + 94, 195, zinfo, size=8.4, color=col))
        s.append(_text(x + 94, 212, role, size=8.2, color=MUT))

    s.append("</svg>")
    (FIGS_DIR / "fig_v1_4-three-topologies.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig_v1_5_current_mirror():
    """Basic vs wide-swing cascode current mirror + IOUT vs VOUT compliance."""
    W, H = 680, 260
    s = _svg_open(W, H, "基本电流镜与宽摆幅 Cascode Current Mirror对比")
    s.append(_text(W / 2, 22, "电流镜精度：基本结构（CLM 误差 3.77%）vs 宽摆幅 Cascode（0.039%）", size=12, weight="bold"))

    # Left: Basic mirror schematic
    s.append(_text(146, 46, "基本电流镜（共用 VGS）", size=10.2, color=MUT, weight="bold"))
    # Reference source IREF
    s.append(f'<line x1="92" y1="62" x2="92" y2="118" stroke="{BLUE}" stroke-width="1.6" marker-end="url(#arr-ink)"/>')
    s.append(_text(92, 56, "IREF = 200 μA", size=8.8, color=BLUE, weight="bold"))
    s.extend(_nmos_sym(104, 152, "M1", flip=True))
    # Diode connect M1 drain to gate
    s.append(f'<line x1="92" y1="126" x2="92" y2="118" stroke="{INK}" stroke-width="1.4"/>')
    s.append(f'<line x1="92" y1="120" x2="126" y2="120" stroke="{INK}" stroke-width="1.4"/>')
    s.append(f'<line x1="126" y1="120" x2="126" y2="152" stroke="{INK}" stroke-width="1.4"/>')
    s.extend(_nmos_sym(186, 152, "M2"))
    # Shared gate
    s.append(f'<line x1="126" y1="152" x2="164" y2="152" stroke="{INK}" stroke-width="1.5"/>')
    s.append(f'<circle cx="126" cy="152" r="2.6" fill="{INK}"/>')
    s.append(f'<line x1="92" y1="178" x2="92" y2="196" stroke="{INK}" stroke-width="1.5"/>')
    s.append(f'<line x1="198" y1="178" x2="198" y2="196" stroke="{INK}" stroke-width="1.5"/>')
    s.append(f'<line x1="92" y1="196" x2="198" y2="196" stroke="{INK}" stroke-width="1.5"/>')
    s.extend(_gnd_sym(145, 196))
    s.append(f'<line x1="198" y1="126" x2="198" y2="74" stroke="{ACC}" stroke-width="1.6"/>')
    s.append(_text(198, 68, "IOUT", size=9.2, color=ACC, weight="bold"))
    s.append(_text(146, 234, "VDS1=0.6 V, VDS2=1.0 V", size=8.6, color=MUT))
    s.append(_text(146, 249, "斜率 ≈ 1/ro = 20 μS → 误差 +3.77%", size=8.6, color=ACC, weight="bold"))

    # Divider
    s.append(f'<line x1="256" y1="42" x2="256" y2="248" stroke="{GRID}" stroke-width="1.3" stroke-dasharray="4 3"/>')

    # Right: IOUT vs VOUT compliance curve
    ox, oy, pw, ph = 312, 212, 330, 152
    mx = lambda v: ox + (v / 1.2) * pw
    my = lambda i: oy - ((i - 0.0) / 0.25) * ph
    s.append(_text(ox + pw / 2, 46, "输出电流 IOUT 随输出端电压 VOUT 变化（例 1.5）", size=10.2, color=MUT))

    for v in [0.2, 0.4, 0.6, 0.8, 1.0, 1.2]:
        s.append(f'<line x1="{mx(v):.1f}" y1="{oy-ph}" x2="{mx(v):.1f}" y2="{oy}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(mx(v), oy + 15, f"{v:.1f}", size=8.8, color=MUT))
    for i in [0.05, 0.10, 0.15, 0.20, 0.25]:
        s.append(f'<line x1="{ox}" y1="{my(i):.1f}" x2="{ox+pw}" y2="{my(i):.1f}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(ox - 6, my(i) + 3, f"{int(i*1000)}", size=8.8, color=MUT, anchor="end"))
    s.append(f'<line x1="{ox}" y1="{oy}" x2="{ox+pw+10}" y2="{oy}" stroke="{INK}" stroke-width="1.2" marker-end="url(#arr-ink)"/>')
    s.append(f'<line x1="{ox}" y1="{oy}" x2="{ox}" y2="{oy-ph-10}" stroke="{INK}" stroke-width="1.2" marker-end="url(#arr-ink)"/>')
    s.append(_text(ox + pw / 2, oy + 32, "输出电压 VOUT (V)", size=10, color=INK))
    s.append(_text(274, oy - ph / 2, "μA", size=9.5, color=INK))

    vs = np.linspace(0, 1.2, 160)
    # Basic mirror: knee at 0.2V, CLM slope 0.2 * (1+0.1*v)/(1+0.06)
    i_base = np.where(vs < 0.2, 0.2 * (2 * (vs / 0.2) - (vs / 0.2) ** 2), 0.2 * (1 + 0.1 * vs) / 1.06)
    # Wide-swing cascode: knee at 0.4V, almost dead flat (Rout = 5.1 MOhm)
    i_cas = np.where(vs < 0.4, 0.2 * (2 * (vs / 0.4) - (vs / 0.4) ** 2), 0.2 * (1 + (vs - 0.6) / (5.1e6 * 200e-6)))
    s.append(_polyline([(mx(v), my(i)) for v, i in zip(vs, i_base)], color=ACC, sw=2.1))
    s.append(_polyline([(mx(v), my(i)) for v, i in zip(vs, i_cas)], color=BLUE, sw=2.2))

    # Reference dashed 200 uA
    s.append(f'<line x1="{ox}" y1="{my(0.2):.1f}" x2="{ox+pw}" y2="{my(0.2):.1f}" stroke="{MUT}" stroke-width="1.0" stroke-dasharray="4 3"/>')
    s.append(_halo_text(mx(0.90), my(0.222), "基本镜：爬升 +3.77%", size=8.4, color=ACC, anchor="middle", weight="bold"))
    s.append(_halo_text(mx(0.90), my(0.172), "宽摆幅 Cascode：仅 +0.039%", size=8.4, color=BLUE, anchor="middle", weight="bold"))
    # Vertical compliance markers
    s.append(f'<line x1="{mx(0.2):.1f}" y1="{oy}" x2="{mx(0.2):.1f}" y2="{my(0.2):.1f}" stroke="{ACC}" stroke-width="0.9" stroke-dasharray="2 3"/>')
    s.append(f'<line x1="{mx(0.4):.1f}" y1="{oy}" x2="{mx(0.4):.1f}" y2="{my(0.2):.1f}" stroke="{BLUE}" stroke-width="0.9" stroke-dasharray="2 3"/>')
    s.append(_halo_text(mx(0.2), oy - 24, "Vov", size=7.8, color=ACC, anchor="middle"))
    s.append(_halo_text(mx(0.4), oy - 42, "2Vov", size=7.8, color=BLUE, anchor="middle"))

    s.append("</svg>")
    (FIGS_DIR / "fig_v1_5-current-mirror.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig_v1_6_gmid_tradeoff():
    """Dual-panel gm/Id tradeoff curves (pedagogical normalized trends)."""
    W, H = 680, 258
    s = _svg_open(W, H, "gm/Id 方法学：效率 vs 本征增益与特征频率")
    s.append(_text(W / 2, 22, "gm/Id 查找表直觉：选定效率，一步读出增益、电流密度与速度（趋势示意）", size=12, weight="bold"))

    gmid = np.linspace(5, 25, 120)
    # Pedagogical smooth trend curves (explicitly illustrative, not a foundry PDK)
    gain = 22 + 92 * (1 - np.exp(-(gmid - 4) / 8.5))  # rises toward ~114 in weak inv
    ft = 88 * np.exp(-(gmid - 5) / 6.2) + 4  # drops sharply toward weak inv (GHz illustrative)

    # Left panel: intrinsic gain gm*ro
    ox1, oy, pw, ph = 64, 198, 256, 140
    mx1 = lambda g: ox1 + ((g - 5) / 20) * pw
    my_g = lambda a: oy - (a / 130) * ph
    s.append(_text(ox1 + pw / 2, 46, "本征增益 gm·ro 随 gm/Id 增大", size=10.2, color=MUT))
    # Sweet spot band 10-15 V^-1
    s.append(f'<rect x="{mx1(10):.1f}" y="{oy-ph}" width="{mx1(15)-mx1(10):.1f}" height="{ph}" fill="{ACC_SOFT}"/>')
    for g in [5, 10, 15, 20, 25]:
        s.append(f'<line x1="{mx1(g):.1f}" y1="{oy-ph}" x2="{mx1(g):.1f}" y2="{oy}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(mx1(g), oy + 15, f"{g}", size=8.8, color=MUT))
    for a in [40, 80, 120]:
        s.append(f'<line x1="{ox1}" y1="{my_g(a):.1f}" x2="{ox1+pw}" y2="{my_g(a):.1f}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(ox1 - 6, my_g(a) + 3, f"{a}", size=8.8, color=MUT, anchor="end"))
    s.append(f'<line x1="{ox1}" y1="{oy}" x2="{ox1+pw+8}" y2="{oy}" stroke="{INK}" stroke-width="1.1" marker-end="url(#arr-ink)"/>')
    s.append(f'<line x1="{ox1}" y1="{oy}" x2="{ox1}" y2="{oy-ph-8}" stroke="{INK}" stroke-width="1.1" marker-end="url(#arr-ink)"/>')
    s.append(_polyline([(mx1(g), my_g(a)) for g, a in zip(gmid, gain)], color=BLUE, sw=2.3))
    s.append(_halo_text(mx1(12.5), oy - 122, "中反型甜点区", size=8.2, color=ACC, anchor="middle", weight="bold"))
    s.append(_text(ox1 + pw / 2, oy + 32, "gm / ID (V⁻¹)", size=9.8, color=INK))
    s.append(_text(24, oy - ph / 2, "gm·ro", size=9.5, color=BLUE, weight="bold"))

    # Right panel: transit frequency fT
    ox2 = 388
    mx2 = lambda g: ox2 + ((g - 5) / 20) * pw
    my_f = lambda f: oy - (f / 100) * ph
    s.append(_text(ox2 + pw / 2, 46, "本征速度 fT 随 gm/Id 急剧下降", size=10.2, color=MUT))
    s.append(f'<rect x="{mx2(10):.1f}" y="{oy-ph}" width="{mx2(15)-mx2(10):.1f}" height="{ph}" fill="{ACC_SOFT}"/>')
    for g in [5, 10, 15, 20, 25]:
        s.append(f'<line x1="{mx2(g):.1f}" y1="{oy-ph}" x2="{mx2(g):.1f}" y2="{oy}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(mx2(g), oy + 15, f"{g}", size=8.8, color=MUT))
    for f in [20, 40, 60, 80]:
        s.append(f'<line x1="{ox2}" y1="{my_f(f):.1f}" x2="{ox2+pw}" y2="{my_f(f):.1f}" stroke="{GRID}" stroke-width="0.9"/>')
        s.append(_text(ox2 - 6, my_f(f) + 3, f"{f}", size=8.8, color=MUT, anchor="end"))
    s.append(f'<line x1="{ox2}" y1="{oy}" x2="{ox2+pw+8}" y2="{oy}" stroke="{INK}" stroke-width="1.1" marker-end="url(#arr-ink)"/>')
    s.append(f'<line x1="{ox2}" y1="{oy}" x2="{ox2}" y2="{oy-ph-8}" stroke="{INK}" stroke-width="1.1" marker-end="url(#arr-ink)"/>')
    s.append(_polyline([(mx2(g), my_f(f)) for g, f in zip(gmid, ft)], color=ACC, sw=2.3))
    s.append(_halo_text(mx2(7.5), oy - 96, "强反型：快/费电", size=8.0, color=INK, anchor="middle"))
    s.append(_halo_text(mx2(21.5), oy - 40, "弱反型：省电/慢", size=8.0, color=MUT, anchor="middle"))
    s.append(_text(ox2 + pw / 2, oy + 32, "gm / ID (V⁻¹)", size=9.8, color=INK))
    s.append(_text(350, oy - ph / 2, "fT (GHz)", size=9.2, color=ACC, weight="bold"))

    s.append(_text(W / 2, 250, "注：趋势曲线为教学示意；真实 Sizing须从目标工艺 PDK 仿真查表提取。", size=8.5, color=MUT))
    s.append("</svg>")
    (FIGS_DIR / "fig_v1_6-gmid-tradeoff.svg").write_text("\n".join(s), encoding="utf-8")


def _axes2(s, ox, oy, pw, ph, xlabel, ylabel):
    s.append(f'<rect x="{ox}" y="{oy}" width="{pw}" height="{ph}" fill="none" stroke="{INK}" stroke-width="1.1"/>')
    s.append(_text(ox + pw / 2, oy + ph + 30, xlabel, size=10.5))
    s.append(f'<text x="{ox-38}" y="{oy+ph/2}" font-size="10.5" fill="{INK}" text-anchor="middle" transform="rotate(-90 {ox-38} {oy+ph/2})">{ylabel}</text>')

def make_fig_v1_7_diff_transfer():
    W,H=680,270; s=_svg_open(W,H,"差分对转移曲线")
    s.append(_text(W/2,22,"差分对大信号：尾电流在两管间转向（示意）",size=12.5,weight="bold"))
    ox,oy,pw,ph=80,44,520,178; _axes2(s,ox,oy,pw,ph,"差分输入 vid (V)","支路电流 / ISS")
    v=np.linspace(-0.6,0.6,160)
    for sign,col,lab in [(1,ACC,"ID1/ISS"),(-1,BLUE,"ID2/ISS")]:
        y=0.5*(1+np.tanh(sign*v/0.18))
        s.append(_polyline([(ox+(x+0.6)/1.2*pw,oy+ph-yy*ph) for x,yy in zip(v,y)],color=col,sw=2.3))
        s.append(_text(ox+pw-40,oy+30 if sign>0 else oy+ph-16,lab,size=10.5,color=col,weight="bold"))
    s.append(_text(ox+pw/2,oy+ph-16,"平衡点 vid=0",size=9.5,color=MUT))
    s.append("</svg>"); (FIGS_DIR/"fig_v1_7-diff-transfer.svg").write_text("\n".join(s),encoding="utf-8")

def make_fig_v1_8_cmrr():
    W,H=680,270; s=_svg_open(W,H,"差模与共模增益")
    s.append(_text(W/2,22,"差模被放大、共模被尾阻抗压制（示意，dB）",size=12.5,weight="bold"))
    ox,oy,pw,ph=80,44,520,178; _axes2(s,ox,oy,pw,ph,"频率（对数，示意）","增益 (dB)")
    x=np.linspace(0,1,120)
    s.append(_polyline([(ox+xx*pw,oy+40+90/(1+np.exp(-(xx-0.72)*14))) for xx in x],color=ACC,sw=2.3))
    s.append(_polyline([(ox+xx*pw,oy+150-70/(1+np.exp(-(xx-0.55)*10))) for xx in x],color=BLUE,sw=2.3))
    s.append(_text(ox+120,oy+30,"差模增益",size=10.5,color=ACC,weight="bold"))
    s.append(_text(ox+120,oy+165,"共模增益（低频）",size=10.5,color=BLUE,weight="bold"))
    s.append(_text(ox+pw-90,oy+80,"尾电容使 CMRR 高频下降",size=9.5,color=MUT))
    s.append("</svg>"); (FIGS_DIR/"fig_v1_8-cmrr.svg").write_text("\n".join(s),encoding="utf-8")

def make_fig_v1_9_noise_psd():
    W,H=680,270; s=_svg_open(W,H,"输入等效噪声谱")
    s.append(_text(W/2,22,"输入等效噪声：闪烁 1/f + 热噪声白底（示意）",size=12.5,weight="bold"))
    ox,oy,pw,ph=80,44,520,178; _axes2(s,ox,oy,pw,ph,"频率（对数，示意）","噪声密度 (nV/√Hz)")
    x=np.linspace(0,1,160); y=4.7+30*np.exp(-x*7)
    s.append(_polyline([(ox+xx*pw,oy+ph-min(yy,38)/40*ph) for xx,yy in zip(x,y)],color=ACC,sw=2.3))
    s.append(f'<line x1="{ox}" y1="{oy+ph-4.7/40*ph}" x2="{ox+pw}" y2="{oy+ph-4.7/40*ph}" stroke="{BLUE}" stroke-dasharray="5 3"/>')
    s.append(_text(ox+pw-110,oy+ph-34,"热噪声底 4.7 nV/√Hz（例题 2.4）",size=9.5,color=BLUE))
    s.append(_text(ox+90,oy+36,"闪烁噪声 1/f",size=10.5,color=ACC,weight="bold"))
    s.append("</svg>"); (FIGS_DIR/"fig_v1_9-noise-psd.svg").write_text("\n".join(s),encoding="utf-8")

def make_fig_v1_10_pelgrom():
    W,H=680,270; s=_svg_open(W,H,"Pelgrom 失配")
    s.append(_text(W/2,22,"Pelgrom 定律：失调随面积平方根下降（示意）",size=12.5,weight="bold"))
    ox,oy,pw,ph=80,44,520,178; _axes2(s,ox,oy,pw,ph,"器件面积 WL (um^2)","sigma_Vth (mV)")
    a=np.linspace(1,40,140); y=3/np.sqrt(a)
    s.append(_polyline([(ox+(xx-1)/39*pw,oy+ph-yy/3.4*ph) for xx,yy in zip(a,y)],color=ACC,sw=2.3))
    for av in [10]:
        xx=ox+(av-1)/39*pw; yy=oy+ph-(3/np.sqrt(av))/3.4*ph
        s.append(f'<circle cx="{xx}" cy="{yy}" r="4" fill="{BLUE}"/>')
        s.append(_text(xx+8,yy-8,"WL=10, sigma=0.95 mV（例题 2.5）",size=9.5,color=BLUE,anchor="start"))
    s.append("</svg>"); (FIGS_DIR/"fig_v1_10-pelgrom.svg").write_text("\n".join(s),encoding="utf-8")


def make_fig24_swing_wall():
    """Swing vs phase noise: current-limited slope, then voltage-limited wall."""
    W, H = 680, 270
    s = _svg_open(W, H, "摆幅与相位噪声：电流受限与电压受限")
    s.append(_text(W / 2, 22, "摆幅是最便宜的相噪货币——直到撞上电压墙（示意）", size=12.5, weight="bold"))
    ox, oy, pw, ph = 80, 44, 520, 178
    _axes2(s, ox, oy, pw, ph, "尾电流 Itail（对数，示意）", "1/f^2 区相位噪声 (dBc/Hz)")
    x = np.linspace(0, 1, 200)
    # current-limited: -20log10(I) slope; voltage-limited: flatten then worsen
    y = np.where(x < 0.62, -116 - 14 * x / 0.62, -130 + 9 * (x - 0.62) ** 2 / 0.38 ** 2 * 0.38)
    ymin, ymax = -134, -112
    s.append(_polyline([(ox + xx * pw, oy + ph - (yy - ymin) / (ymax - ymin) * ph) for xx, yy in zip(x, y)], color=ACC, sw=2.4))
    xk = ox + 0.62 * pw
    s.append(f'<line x1="{xk}" y1="{oy}" x2="{xk}" y2="{oy+ph}" stroke="{BLUE}" stroke-dasharray="5 3"/>')
    s.append(_text(ox + 0.30 * pw, oy + 34, "电流受限区：加电流换摆幅", size=10.5, color=ACC, weight="bold"))
    s.append(_text(ox + 0.30 * pw, oy + 52, "摆幅翻倍 → 相噪改善约 6 dB", size=9.5, color=MUT))
    s.append(_text(ox + 0.82 * pw, oy + 34, "电压受限区", size=10.5, color=BLUE, weight="bold"))
    s.append(_text(ox + 0.82 * pw, oy + 52, "摆幅封顶，Q 与 F 恶化", size=9.5, color=MUT))
    s.append(_text(xk, oy + ph - 8, "撞墙点", size=9.5, color=BLUE))
    s.append("</svg>")
    (FIGS_DIR / "fig24-swing-wall.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig25_harmonic_isf():
    """Sine vs pseudo-square waveform with ISF sensitivity shading."""
    W, H = 680, 270
    s = _svg_open(W, H, "谐波整形：伪方波与 ISF")
    s.append(_text(W / 2, 22, "谐波整形把波形捏向方波：过零陡、波峰平（示意）", size=12.5, weight="bold"))
    ox, oy, pw, ph = 80, 44, 520, 178
    _axes2(s, ox, oy, pw, ph, "相位（一个周期）", "谐振腔电压（归一化）")
    mid = oy + ph / 2
    s.append(f'<line x1="{ox}" y1="{mid}" x2="{ox+pw}" y2="{mid}" stroke="{GRID}" stroke-width="1.2"/>')
    t = np.linspace(0, 2 * np.pi, 240)
    sine = np.sin(t)
    pseudo = np.sin(t) + np.sin(3 * t) / 6.0
    pseudo = pseudo / np.max(np.abs(pseudo)) * 1.12
    for yy, col, lab, ly in [(sine, MUT, "正弦（class-B）", oy + 30), (pseudo, ACC, "伪方波（class-F，三次谐波峰）", oy + 48)]:
        s.append(_polyline([(ox + tt / (2 * np.pi) * pw, mid - vv * ph * 0.40) for tt, vv in zip(t, yy)], color=col, sw=2.3))
        s.append(_text(ox + pw - 130, ly, lab, size=10, color=col, weight="bold"))
    for frac, lab in [(0.0, "过零：ISF 最大"), (0.25, "波峰：ISF≈0"), (0.5, "过零：ISF 最大")]:
        xx = ox + frac * pw
        s.append(f'<line x1="{xx}" y1="{oy}" x2="{xx}" y2="{oy+ph}" stroke="{BLUE}" stroke-dasharray="4 3" opacity="0.6"/>')
        s.append(_text(xx + (34 if frac == 0 else 0), oy + ph - 8, lab, size=9.5, color=BLUE))
    s.append("</svg>")
    (FIGS_DIR / "fig25-harmonic-isf.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig26_integer_boundary():
    """Fractional spur offset vs alpha: danger zones near integer boundary."""
    W, H = 680, 270
    s = _svg_open(W, H, "整数边界：分数杂散频偏与环路带宽")
    s.append(_text(W / 2, 22, "越靠近整数边界，分数杂散越钻进环路带宽（示意）", size=12.5, weight="bold"))
    ox, oy, pw, ph = 80, 44, 520, 178
    _axes2(s, ox, oy, pw, ph, "小数部分 α（0 到 1）", "杂散频偏 f_spur / f_ref")
    a = np.linspace(0, 1, 240)
    y = np.minimum(a, 1 - a)
    s.append(_polyline([(ox + aa * pw, oy + ph - yy / 0.55 * ph) for aa, yy in zip(a, y)], color=ACC, sw=2.4))
    bw = 0.0075  # 300kHz / 40MHz
    ybw = oy + ph - bw / 0.55 * ph
    s.append(f'<line x1="{ox}" y1="{ybw}" x2="{ox+pw}" y2="{ybw}" stroke="{BLUE}" stroke-dasharray="5 3"/>')
    s.append(_text(ox + pw / 2, ybw - 8, "环路带宽（例：300 kHz / 40 MHz）", size=9.5, color=BLUE))
    for frac, lab in [(0.0, "α→0 危险区"), (1.0, "α→1 危险区")]:
        xx = ox + frac * pw
        s.append(f'<rect x="{xx if frac == 0 else xx - 26}" y="{oy}" width="26" height="{ph}" fill="{ACC}" opacity="0.10"/>')
        s.append(_text(xx + (40 if frac == 0 else -40), oy + 30, lab, size=10, color=ACC, weight="bold"))
    s.append(_text(ox + pw / 2, oy + 30, "α=0.5：杂散最远（f_ref/2）", size=10, color=MUT))
    s.append("</svg>")
    (FIGS_DIR / "fig26-integer-boundary.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig27_folding_dtc():
    """Nonlinear folding and DTC residual: high-freq quantization energy back in-band."""
    W, H = 680, 270
    s = _svg_open(W, H, "非线性折叠与 DTC 残差频谱")
    s.append(_text(W / 2, 22, "ΣΔ 把噪声推向高频，非线性与 DTC 残差又把它折回带内（示意）", size=12.5, weight="bold"))
    ox, oy, pw, ph = 80, 44, 520, 178
    _axes2(s, ox, oy, pw, ph, "频偏（对数，示意）", "相位噪声 / 杂散 (dBc/Hz 或 dBc)")
    x = np.linspace(0, 1, 240)
    shaped = -128 + 52 * x ** 2.2            # shaped quantization noise rising
    folded = -104 - 10 * x                    # folded floor, roughly flat in-band
    def pts(yy):
        return [(ox + xx * pw, oy + ph - (v + 140) / 70 * ph) for xx, v in zip(x, yy)]
    s.append(_polyline(pts(shaped), color=BLUE, sw=2.2))
    s.append(_polyline(pts(folded), color=ACC, sw=2.2))
    for fx, lab in [(0.10, "分数杂散"), (0.22, "整数边界杂散")]:
        xx = ox + fx * pw
        top = oy + ph - (-72 + 140) / 70 * ph
        s.append(f'<line x1="{xx}" y1="{oy + ph}" x2="{xx}" y2="{top}" stroke="{ACC}" stroke-width="2.4"/>')
        s.append(_text(xx, top - 6, lab, size=9.5, color=ACC, weight="bold"))
    s.append(_text(ox + 0.72 * pw, oy + 40, "整形量化噪声（带外）", size=10, color=BLUE, weight="bold"))
    s.append(_text(ox + 0.30 * pw, oy + ph - 44, "折叠回带内的噪声底", size=10, color=ACC, weight="bold"))
    s.append("</svg>")
    (FIGS_DIR / "fig27-folding-dtc.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig28_latency_pm():
    """Phase-margin loss from loop latency vs bandwidth (f_ref=48 MHz)."""
    W, H = 680, 270
    s = _svg_open(W, H, "环路延迟吃掉相位裕度")
    s.append(_text(W / 2, 22, "延迟固定时，带宽越宽、相位裕度被吃掉越多（f_ref=48 MHz）", size=12.5, weight="bold"))
    ox, oy, pw, ph = 80, 44, 520, 178
    _axes2(s, ox, oy, pw, ph, "环路带宽 f_BW (MHz)", "相位裕度损失 ΔPM (°)")
    bw = np.linspace(0, 4.8, 200)  # MHz, up to f_ref/10
    for cycles, col, lab in [(1.0, BLUE, "T_d=1 周期"), (1.5, ACC, "T_d=1.5 周期"), (2.0, MUT, "T_d=2 周期")]:
        dpm = 360 * bw * cycles / 48.0
        s.append(_polyline([(ox + b / 4.8 * pw, oy + ph - d / 80 * ph) for b, d in zip(bw, dpm)], color=col, sw=2.3))
        s.append(_text(ox + pw - 70, oy + ph - (360 * 4.8 * cycles / 48.0) / 80 * ph - 6, lab, size=10, color=col, weight="bold"))
    # example point: 2 MHz, 1.5 cycles -> 22.5 deg
    ex, ey = ox + 2.0 / 4.8 * pw, oy + ph - 22.5 / 80 * ph
    s.append(f'<circle cx="{ex}" cy="{ey}" r="4.5" fill="{ACC}"/>')
    s.append(_text(ex + 86, ey + 4, "例 10.1：2 MHz → 22.5°", size=10, color=ACC, weight="bold"))
    s.append(_text(ox + pw - 44, oy + ph + 16, "f_ref/10", size=9.5, color=MUT))
    s.append("</svg>")
    (FIGS_DIR / "fig28-latency-pm.svg").write_text("\n".join(s), encoding="utf-8")


def make_fig29_oversample_bb():
    """Left: oversampling lowers in-band quant noise; right: BB gain vs jitter."""
    W, H = 680, 270
    s = _svg_open(W, H, "过采样降噪与 bang-bang 增益")
    s.append(_text(W / 2, 22, "过采样把噪声底压低；bang-bang 增益随抖动变小（示意）", size=12.5, weight="bold"))
    ox, oy, pw, ph = 70, 44, 240, 178
    _axes2(s, ox, oy, pw, ph, "过采样倍数", "带内量化噪声底 (相对 dB)")
    for k, lab in [(1, "1×"), (2, "2×"), (4, "4×"), (8, "8×")]:
        x = ox + (np.log2(k) / 3) * pw
        y = oy + 30 + (10 * np.log10(k)) / 12 * (ph - 50)
        s.append(f'<rect x="{x-16}" y="{oy+ph-((ph-30)-(y-oy))}" width="32" height="{(ph-30)-(y-oy)}" fill="{BLUE}" opacity="0.75"/>')
        s.append(_text(x, oy + ph + 16, lab, size=10))
    s.append(_text(ox + pw / 2, oy + 18, "4× → −6.02 dB", size=10.5, color=BLUE, weight="bold"))
    ox2 = 400
    _axes2(s, ox2, oy, pw, ph, "抖动 σ_t (ps)", "等效增益 (1/ps)")
    sig = np.linspace(1, 20, 200)
    g = np.sqrt(2 / np.pi) / sig
    s.append(_polyline([(ox2 + (v - 1) / 19 * pw, oy + ph - gg / 0.85 * ph) for v, gg in zip(sig, g)], color=ACC, sw=2.3))
    ex, ey = ox2 + 4 / 19 * pw, oy + ph - 0.1596 / 0.85 * ph
    s.append(f'<circle cx="{ex}" cy="{ey}" r="4.5" fill="{ACC}"/>')
    s.append(_text(ex + 92, ey - 8, "σ=5 ps → 0.160 /ps", size=10, color=ACC, weight="bold"))
    s.append("</svg>")
    (FIGS_DIR / "fig29-oversample-bb.svg").write_text("\n".join(s), encoding="utf-8")


def main():
    try:
        generate_matplotlib_figs()
        print("fig1-fig11 regenerated via matplotlib")
    except ImportError:
        print("matplotlib not installed; keeping existing fig1-fig11 SVGs")
    make_fig12_vco_startup()
    make_fig13_isf()
    make_fig14_sdm_shaping()
    make_fig15_adpll_arch()
    make_fig16_afc_bands()
    print("fig12-fig16 generated as pure vector SVGs")
    make_fig_v1_1_mos_iv()
    make_fig_v1_2_cs_loadline()
    make_fig_v1_3_cs_degen_cascode()
    make_fig_v1_4_three_topologies()
    make_fig_v1_5_current_mirror()
    make_fig_v1_6_gmid_tradeoff()
    make_fig_v1_7_diff_transfer(); make_fig_v1_8_cmrr(); make_fig_v1_9_noise_psd(); make_fig_v1_10_pelgrom()
    print("fig_v1_1-fig_v1_10 generated as pure vector SVGs")
    make_fig24_swing_wall(); make_fig25_harmonic_isf()
    print("fig24-fig25 generated as pure vector SVGs")
    make_fig26_integer_boundary(); make_fig27_folding_dtc()
    print("fig26-fig27 generated as pure vector SVGs")
    make_fig28_latency_pm(); make_fig29_oversample_bb()
    print("fig28-fig29 generated as pure vector SVGs")


if __name__ == "__main__":
    main()
