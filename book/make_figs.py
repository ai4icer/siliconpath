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
    s = _svg_open(W, H, "冲激灵敏度函数 ISF 与注入时刻")
    s.append(_text(W / 2, 22, "脉冲注入时刻与冲激灵敏度函数 ISF（示意）", size=13, weight="bold"))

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


if __name__ == "__main__":
    main()
