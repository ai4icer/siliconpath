#!/usr/bin/env python3
"""Generate 13 additional pure-Python vector SVGs for web lessons (site/figs/*.svg),
bringing web lesson figure coverage to 72/72 (100%).
"""
import html
import math
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "site" / "figs"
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
FONT = "-apple-system, BlinkMacSystemFont, 'Noto Sans CJK SC', 'PingFang SC', sans-serif"


def esc(s):
    return html.escape(str(s), quote=True)


def tx(x, y, s, size=11, color=INK, weight="400", anchor="start"):
    return f'<text x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}" font-size="{size}" font-weight="{weight}" fill="{color}">{esc(s)}</text>'


def ln(x1, y1, x2, y2, color=INK2, sw=1.6, dash="", mk=""):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    m = f' marker-end="url(#{mk})"' if mk else ""
    return f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{color}" stroke-width="{sw}"{d}{m}/>'


def poly(pts, color=BLUE, sw=2.1, dash="", fill="none"):
    p = " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<polyline points="{p}" fill="{fill}" stroke="{color}" stroke-width="{sw}"{d} stroke-linejoin="round" stroke-linecap="round"/>'


def dot(x, y, r=3.5, fill=INK):
    return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{fill}"/>'


def box(x, y, w, h, title, sub="", fill=CARD, stroke=BLUE, tc=INK):
    out = [f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="7" fill="{fill}" stroke="{stroke}" stroke-width="1.5"/>']
    if sub:
        out.append(tx(x + w / 2, y + h / 2 - 3, title, 11.2, tc, "700", "middle"))
        out.append(tx(x + w / 2, y + h / 2 + 12, sub, 9.4, MUT, "400", "middle"))
    else:
        out.append(tx(x + w / 2, y + h / 2 + 4, title, 11.2, tc, "700", "middle"))
    return "\n".join(out)


def panel(x, y, w, h, heading, col=BLUE):
    return "\n".join([
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="{CARD}" stroke="{GRID}" stroke-width="1.2"/>',
        f'<rect x="{x+12}" y="{y+11}" width="3.5" height="13" rx="1.5" fill="{col}"/>',
        tx(x + 21, y + 22, heading, 11.2, INK, "700"),
    ])


def axes(ox, oy, pw, ph, xl, yl):
    return "\n".join([
        ln(ox, oy, ox + pw, oy, MUT, 1.3, mk="aK"),
        ln(ox, oy, ox, oy - ph, MUT, 1.3, mk="aK"),
        tx(ox + pw, oy + 14, xl, 9.2, MUT, "600", "end"),
        tx(ox - 4, oy - ph - 6, yl, 9.2, MUT, "600", "start"),
    ])


def wrap(w, h, title, sub, parts):
    head = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-label="{esc(title)}" style="font-family:{FONT};background:{CARD}">',
        "<defs>",
        f'  <marker id="aK" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{INK2}"/></marker>',
        f'  <marker id="aB" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{BLUE}"/></marker>',
        f'  <marker id="aO" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{ORG}"/></marker>',
        f'  <marker id="aG" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{GRN}"/></marker>',
        f'  <marker id="aR" viewBox="0 0 10 8" refX="8.5" refY="4" markerWidth="6.2" markerHeight="5.2" orient="auto"><path d="M0,0 L10,4 L0,8 Z" fill="{RED}"/></marker>',
        "</defs>",
        f'<rect x="0.75" y="0.75" width="{w-1.5}" height="{h-1.5}" rx="10" fill="{BG}" stroke="{LINE}" stroke-width="1.2"/>',
        tx(20, 25, title, 13.5, INK, "700"),
        tx(20, 43, sub, 10.5, MUT),
    ]
    return "\n".join(head + parts + ["</svg>\n"])


def save(name, svg):
    p = OUT / f"{name}.svg"
    p.write_text(svg, encoding="utf-8")
    ET.parse(p)


def generate_all():
    # 1. ana_hexagon_map.svg (analog.landscape)
    cx, cy, R = 178, 162, 68
    labels = ["增益", "带宽/速度", "低噪声", "线性度", "低功耗", "输出摆幅"]
    pts_outer = [(cx + R * math.cos(math.radians(-90 + 60 * i)), cy + R * math.sin(math.radians(-90 + 60 * i))) for i in range(6)]
    pts_inner = [(cx + R * r * math.cos(math.radians(-90 + 60 * i)), cy + R * r * math.sin(math.radians(-90 + 60 * i))) for i, r in enumerate([0.85, 0.72, 0.80, 0.65, 0.75, 0.68])]
    p = [
        panel(16, 54, 326, 210, "(a) 模拟设计六角形铁律（按下葫芦浮起瓢）", ORG),
        poly(pts_outer + [pts_outer[0]], GRID, 1.4),
        *[ln(cx, cy, x, y, GRID, 1.0) for x, y in pts_outer],
        poly(pts_inner + [pts_inner[0]], ORG, 2.2, fill=ORG_BG),
    ]
    for (x, y), lb in zip(pts_outer, labels):
        dx = 0 if abs(x - cx) < 6 else (28 if x > cx else -28)
        dy = -10 if y < cy - 30 else (16 if y > cy + 30 else 4)
        p.append(tx(x + dx, y + dy, lb, 9.8, INK, "700", "middle"))
    p += [
        panel(356, 54, 348, 210, "(b) 真实芯片前端模拟信号链全景", BLUE),
        box(372, 102, 92, 48, "Bandgap+LDO", "零温漂基准/干净电", PURP_BG, PURP, PURP),
        box(372, 174, 92, 48, "微弱传感器", "μV~mV 差分信号", TEAL_BG, TEAL, TEAL),
        ln(464, 198, 490, 198, TEAL, 1.8, mk="aB"),
        box(492, 174, 96, 48, "低噪差分 OTA", "负反馈精密放大", BLUE_BG, BLUE, BLUE),
        ln(464, 126, 540, 126, PURP, 1.5),
        ln(540, 126, 540, 174, PURP, 1.5, mk="aK"),
        ln(588, 198, 612, 198, BLUE, 1.8, mk="aO"),
        box(614, 174, 76, 48, "ADC 输入", "满摆幅量化", ORG_BG, ORG, ORG),
    ]
    save("ana_hexagon_map", wrap(720, 276, "模拟集成电路全景地图：六角折中与信号链角色", "所有复杂模拟模块都由饱和区 MOS 管、电流镜、差分对与负反馈这四块积木搭成", p))

    # 2. adc_staircase_quant.svg (adc.what-is-an-adc)
    p = [
        panel(16, 54, 356, 210, "(a) 时间离散化（采样）+ 幅度离散化（量化）", BLUE),
        box(32, 122, 86, 48, "连续信号 x(t)", "无限时间/幅度", TEAL_BG, TEAL),
        ln(118, 146, 144, 146, INK2, 1.7, mk="aK"),
        box(146, 122, 92, 48, "采样保持 S/H", "每隔 Ts 定格电压", BLUE_BG, BLUE),
        ln(238, 146, 264, 146, BLUE, 1.7, mk="aB"),
        box(266, 122, 92, 48, "N-bit 量化器", "四舍五入归入 2^N 格", ORG_BG, ORG),
        tx(194, 212, "最小刻度 1 LSB = Δ = V_FS / 2^N", 10.2, INK, "700", "middle"),
        tx(194, 234, "例：1.0 V 满量程 10-bit → Δ ≈ 0.977 mV", 9.6, MUT, "600", "middle"),

        panel(386, 54, 318, 210, "(b) 3-bit 量化阶梯与 ±Δ/2 锯齿残差", TEAL),
        axes(426, 212, 252, 118, "输入 V_in", "数字码字"),
        ln(426, 212, 662, 98, MUT, 1.3, "4 3"),
        poly([pt for k in range(8) for pt in ([(426 + k * 29.5, 212 - k * 14.2), (426 + (k + 1) * 29.5, 212 - k * 14.2)] + ([(426 + (k + 1) * 29.5, 212 - (k + 1) * 14.2)] if k < 7 else []))], TEAL, 2.3),
        poly([(426 + i * 7.4, 238 + (8 if i % 2 else -8)) for i in range(32)], RED, 1.6),
        tx(552, 256, "下方红线：四舍五入量化误差 e ∈ [-Δ/2, +Δ/2]", 9.1, RED, "700", "middle"),
    ]
    save("adc_staircase_quant", wrap(720, 276, "ADC 的两步翻译：采样管“横轴时间”，量化管“纵轴幅度”", "采样不丢幅度但有混叠风险；量化必然引入不可逆的 ±0.5 LSB 舍入误差（量化噪声）", p))

    # 3. adc_strongarm_phases.svg (adc.comparator-design)
    p = [
        panel(16, 54, 336, 210, "(a) StrongARM 动态锁存器晶体管叠层结构", BLUE),
        box(106, 86, 156, 36, "背靠背反相器交叉耦合锁存对", "正反馈再生 Gm/C → 轨到轨 0/1", GRN_BG, GRN, GRN),
        box(106, 134, 156, 38, "NMOS 差分输入对 M1/M2", "把微伏 ΔV_in 转成放电电流差", BLUE_BG, BLUE, BLUE),
        box(126, 184, 116, 32, "尾时钟开关管 M_tail (CLK)", "CLK=0 零静态电流!", ORG_BG, ORG, ORG),
        ln(184, 122, 184, 134, INK, 1.6),
        ln(184, 172, 184, 184, INK, 1.6),
        tx(184, 240, "Kickback Noise：再生大摆幅经 C_gd 反踢输入端!", 9.2, RED, "700", "middle"),

        panel(366, 54, 338, 210, "(b) 再生时间与亚稳态概率指数规律", ORG),
        axes(412, 220, 266, 126, "输入压差 lg(|ΔV_in|)", "判决耗时 t_reg"),
        poly([(422, 104), (492, 138), (576, 178), (664, 210)], ORG, 2.4),
        ln(412, 128, 672, 128, RED, 1.4, "4 3"),
        tx(584, 120, "允许最大时钟窗口 T_latch", 9.2, RED, "700", "middle"),
        tx(464, 104, "亚稳超区!", 9.2, RED, "700"),
        tx(546, 244, "t_reg = (C_L/g_m)·ln(V_DD / |ΔV_in|) → ΔV 越小判决越慢", 9.2, INK, "700", "middle"),
    ]
    save("adc_strongarm_phases", wrap(720, 276, "高速 ADC 的判决心脏：StrongARM 动态比较器再生动力学与Kickback Noise", "输入电压差每缩小 e 倍，正反馈锁存器就需要多花一个再生时间常数 τ_reg = C_L/g_m 才能分出胜负", p))

    # 4. adc_cdac_ref_droop.svg (adc.dac-and-reference)
    p = [
        panel(16, 54, 344, 210, "(a) 分段式 DAC：高 M 位温度计码 + 低 L 位二进制码", BLUE),
        box(32, 98, 146, 56, "高 4 位：15 路温度计单元", "每次仅多开 1 路 → 天然单调!", GRN_BG, GRN, GRN),
        box(196, 98, 148, 56, "低 6 位：二进制权重电容", "元件少、省译码面积", BLUE_BG, BLUE, BLUE),
        tx(188, 186, "• 彻底消除纯二进制在半量程 0111...→1000... 的巨型毛刺与 DNL 尖峰", 9.3, INK2, "600", "middle"),
        tx(188, 210, "• 动态元件匹配（DEM）轮换失配单元 → 谐波失真打散成平滑噪底!", 9.3, TEAL, "700", "middle"),

        panel(374, 54, 330, 210, "(b) 基准源 V_ref 抽流瞬态跌落：必须在当拍内回稳!", ORG),
        axes(416, 220, 266, 124, "单拍判决时间 t", "V_ref(t)"),
        ln(416, 122, 676, 122, GRN, 1.3, "4 3"),
        tx(670, 115, "理想 V_ref ± 0.5 LSB 容差带", 8.9, GRN, "700", "end"),
        # Fast recovered vs slow unrecovered droop
        poly([(420, 122), (452, 122), (458, 184), (496, 134), (546, 123), (668, 122)], BLUE, 2.3),
        poly([(458, 184), (526, 166), (610, 150), (668, 144)], RED, 1.8, "4 2"),
        ln(632, 98, 632, 224, ORG, 1.5, "3 3"),
        tx(628, 106, "比较采样死线!", 9.0, ORG, "700", "end"),
        tx(558, 174, "慢缓冲未回稳 → 码间相关失真!", 9.0, RED, "700"),
    ]
    save("adc_cdac_ref_droop", wrap(720, 276, "DAC 分段架构与基准源（Reference）动态回弹建立死线", "尺子自己不能晃：MSB 电容切换瞬间从 V_ref 猛抽电荷，必须在比较器锁存前恢复到 0.5 LSB 以内", p))

    # 5. adc_gsps_jitter_aperture.svg (adc.high-speed-gsps)
    p = [
        panel(16, 54, 344, 210, "(a) 为什么输入频率越高，同样的时钟抖动越致命？", RED),
        axes(52, 214, 282, 120, "时间 t ± σ_t", "v(t)"),
        poly([(58 + i * 5, 158 - 44 * math.sin(i * 0.14)) for i in range(52)], BLUE, 1.9),
        poly([(58 + i * 5, 158 - 44 * math.sin(i * 0.48)) for i in range(52)], ORG, 2.1),
        tx(120, 106, "低频慢斜率：ΔV 极小", 9.3, BLUE, "700"),
        tx(236, 106, "高频陡斜率 2π·f_in·A：ΔV 暴增!", 9.3, RED, "700"),
        tx(188, 242, "过零点斜率 dv/dt = 2π·f_in·A → 电压误差 Δv_rms = √2·π·f_in·A·σ_t", 9.0, INK, "700", "middle"),

        panel(374, 54, 330, 210, "(b) 孔径抖动极限天花板 SNR_jit = -20·lg(2π·f_in·σ_t)", BLUE),
        axes(416, 220, 266, 124, "log10(f_in): 10M → 10G", "上限 SNR (dB)"),
        poly([(424, 104), (546, 156), (668, 208)], TEAL, 2.2),
        tx(582, 152, "σ_t = 100 fs (飞秒级 PLL)", 9.2, TEAL, "700"),
        poly([(424, 134), (546, 186), (636, 220)], RED, 2.2, "4 2"),
        tx(536, 204, "σ_t = 1 ps (普通时钟)", 9.2, RED, "700"),
        tx(546, 244, "f_in 每翻 10 倍，抖动限 SNR 铁定跌落 20 dB (约丢 3.3 bit)!", 9.0, ORG, "700", "middle"),
    ]
    save("adc_gsps_jitter_aperture", wrap(720, 276, "GSPS 超高速 ADC 的终极天花板：Aperture Jitter（孔径抖动）", "在数 GHz 输入下，哪怕 ADC 本身零热噪声、无限位数，100 fs 时钟抖动也会把 ENOB 锁死在 10 bit 左右", p))

    # 6. adc_ktc_energy_scaling.svg (adc.low-power-iot)
    p = [
        panel(16, 54, 344, 210, "(a) kT/C 热噪声定理：为什么大电阻 R 从公式里消失了？", BLUE),
        tx(32, 108, "R 变大 → 热噪声谱密度 4kTR 变大 (↑)", 9.8, ORG, "700"),
        tx(32, 132, "R 变大 → RC 低通等效噪声带宽 1/(4RC) 同比例缩窄 (↓)", 9.8, TEAL, "700"),
        box(32, 152, 312, 46, "两者完美抵消! 总积分噪声方差：", "v_n,rms² = (4kTR) × [1 / (4RC)] = kT / C_S", BLUE_BG, BLUE, BLUE),
        tx(188, 226, "室温 T=300 K：C_S=1 pF → √(kT/C) ≈ 64 μV_rms", 9.6, INK, "700", "middle"),
        tx(188, 246, "想把热噪声压半(-6 dB / +1 bit) → 采样电容 C_S 必须 ×4!", 9.4, RED, "700", "middle"),

        panel(374, 54, 330, 210, "(b) 低位数开关支配 vs 高位数热噪声支配能耗墙", ORG),
        axes(416, 220, 266, 124, "有效位数 ENOB (6 → 18 bit)", "log10(单次转换能耗)"),
        poly([(424, 206), (484, 198), (536, 184), (588, 146), (656, 96)], ORG, 2.5),
        ln(536, 98, 536, 220, GRID, 1.3, "3 3"),
        tx(478, 166, "≤10 bit 工艺电容限", 9.2, TEAL, "700", "middle"),
        tx(478, 181, "(每 +1 bit 约 ×2)", 8.8, MUT, "600", "middle"),
        tx(608, 176, "≥12 bit kT/C 热噪限!", 9.2, RED, "700", "middle"),
        tx(608, 191, "(每 +1 bit 严酷 ×4!)", 9.0, RED, "700", "middle"),
    ]
    save("adc_ktc_energy_scaling", wrap(720, 276, "低功耗 IoT 转换器物理边界：kT/C 热噪声抵消奇迹与 4× 能耗陡墙", "电阻只决定采样快慢，不决定采样总热噪声；跨过 11~12 bit 分水岭后，每多要 1 位精度就得付 4 倍电容与能耗", p))

    # 7. adc_ns_sar_pipelined.svg (adc.hybrid-architectures)
    p = [
        panel(16, 54, 344, 210, "(a) Noise-Shaping SAR (NS-SAR)（NS-SAR）：不丢弃顶板残余误差!", TEAL),
        box(30, 102, 134, 50, "N-bit CDAC + SAR", "转换完顶板留残差 V_res", TEAL_BG, TEAL),
        ln(164, 127, 196, 127, TEAL, 1.8, mk="aG"),
        box(198, 102, 146, 50, "无源/动态残差积分器", "下拍注入 z⁻¹ 整形量化噪!", BLUE_BG, BLUE),
        ln(270, 152, 270, 192, BLUE, 1.6),
        ln(270, 192, 96, 192, BLUE, 1.6),
        ln(96, 192, 96, 152, BLUE, 1.6, mk="aB"),
        tx(188, 224, "既有 SAR 的无静态运放低功耗，又白赚 ΣΔ 的带内噪声整形!", 9.2, GRN, "700", "middle"),

        panel(374, 54, 330, 210, "(b) Pipelined-SAR（Pipelined-SAR）：两级接力破百 MS/s 高精度", BLUE),
        box(390, 108, 114, 52, "第一级 6-bit SAR", "粗量化快、电容小", BLUE_BG, BLUE),
        ln(504, 134, 526, 134, ORG, 1.8, mk="aO"),
        box(528, 108, 62, 52, "动态RA", "×16 放大", ORG_BG, ORG),
        ln(590, 134, 610, 134, ORG, 1.8, mk="aO"),
        box(612, 108, 78, 52, "第二级 SAR", "细量化 8-bit", GRN_BG, GRN),
        tx(539, 198, "• 免去 14-bit 单级 SAR 的 16384C 巨型电容阵列与 14 拍串行等待", 9.1, INK2, "600", "middle"),
        tx(539, 220, "• 动态残差放大器（Dynamic Amplifier / 环形放大器）仅在放大窗耗电", 9.1, BLUE, "700", "middle"),
    ]
    save("adc_ns_sar_pipelined", wrap(720, 276, "前沿混合架构 ADC：强强联手的Noise-Shaping SAR (NS-SAR) 与Pipelined-SAR", "当代 ISSCC 高能效纪录几乎全由混合架构包揽：把 SAR 的开关电容高能效嫁接到 ΣΔ 整形或流水线并发上", p))

    # 8. adc_coherent_fft_leak.svg (adc.modeling-verification)
    p = [
        panel(16, 54, 336, 210, "(a) 非相干截断：首尾相位断裂 → 频谱裙边泄漏淹没噪底!", RED),
        axes(54, 220, 276, 124, "FFT 频点 k", "幅度 (dB)"),
        poly([(62, 198), (118, 184), (156, 146), (172, 98), (188, 146), (232, 186), (318, 202)], RED, 2.2, fill=RED_BG),
        tx(184, 242, "宽阔 sinc 裙边把 -80 dB 谐波与真实热噪底彻底盖住!", 9.2, RED, "700", "middle"),

        panel(366, 54, 338, 210, "(b) 相干采样 f_in/fs = M_prime/N_FFT：能量钉死在单根谱线!", GRN),
        axes(408, 220, 274, 124, "FFT 频点 k", "幅度 (dB)"),
        poly([(414 + i * 5, 212 + (2 if i % 2 else -2)) for i in range(52)], MUT, 1.3),
        ln(516, 220, 516, 98, GRN, 2.8, mk="aG"),
        tx(516, 91, "单根针尖基波 (零泄漏!)", 9.3, GRN, "700", "middle"),
        ln(596, 220, 596, 172, BLUE, 2.2, mk="aB"),
        tx(596, 165, "HD3 清晰可见", 9.0, BLUE, "700", "middle"),
        tx(536, 242, "黄金公式：周期数 M 取奇素数（如 M=127, N_FFT=4096），免加窗!", 9.1, INK, "700", "middle"),
    ]
    save("adc_coherent_fft_leak", wrap(720, 276, "ADC 仿真与测试第一铁律：Coherent Sampling（相干采样）防频谱泄漏", "若采样窗口内未包含互质整数个正弦周期，矩形截断引发的频谱泄漏会让 14-bit 好芯片测出 7-bit 的假烂成绩", p))

    # 9. adc_vco_tdc_quant.svg (adc.frontier-converters)
    p = [
        panel(16, 54, 688, 210, "电压域萎缩，时间域崛起：VCO-Based 时域 ADC 天然自带一阶 ΣΔ 噪声整形!", BLUE),
        tx(30, 140, "V_in(t)", 10.5, INK, "700"),
        ln(72, 136, 102, 136, INK, 1.8, mk="aK"),
        box(104, 106, 142, 60, "环形压控振荡器 VCO", "f=f0+Kv·Vin, φ=∫2πf dt", PURP_BG, PURP, PURP),
        ln(246, 136, 282, 136, PURP, 1.8, mk="aB"),
        box(284, 106, 136, 60, "多相采样量化器", "在 fs 时刻读相位 Φ[n]", BLUE_BG, BLUE, BLUE),
        ln(420, 136, 456, 136, BLUE, 1.8, mk="aG"),
        box(458, 106, 224, 60, "数字一阶差分 (1 - z⁻¹)", "信号还原，量化噪被乘 (1-z⁻¹)!", GRN_BG, GRN, GRN),
        tx(360, 206, "• 0.8 V 先进工艺下电压摆幅紧缩，但晶体管开关更快 → 时间/相位分辨率反而随工艺演进越做越细!", 9.6, INK2, "600", "middle"),
        tx(360, 232, "• 全程几乎纯数字反相器与寄存器，无需高增益模拟运放，天然免疫运放摆幅危机", 9.6, TEAL, "700", "middle"),
    ]
    save("adc_vco_tdc_quant", wrap(720, 276, "前沿时域转换器（VCO-Based ADC）：把模拟电压翻译成环形振荡器相位", "相位是频率的连续积分，后级数字差分还原频率的同时，自动对相位量化误差施加 (1 - z⁻¹) 一阶高通噪声整形", p))

    # 10. rf_reciprocal_mixing.svg (rf.lo-phase-noise-mixing)
    p = [
        panel(16, 54, 336, 210, "(a) 混频前射频端：微弱有用信号紧邻强阻塞台", BLUE),
        axes(54, 216, 276, 122, "RF 频率 f", "功率"),
        ln(132, 216, 132, 162, GRN, 2.6, mk="aG"),
        tx(132, 153, "微弱信号 (-90 dBm)", 9.1, GRN, "700", "middle"),
        ln(236, 216, 236, 98, RED, 3.0, mk="aR"),
        tx(236, 91, "邻道强干扰 (-30 dBm)", 9.1, RED, "700", "middle"),
        ln(136, 194, 232, 194, ORG, 1.4),
        tx(184, 188, "间隔 Δf", 9.2, ORG, "700", "middle"),

        panel(366, 54, 338, 210, "(b) 肮脏本振混频后：阻塞台复制 LO 裙边直接盖住中频!", RED),
        axes(408, 216, 274, 122, "IF 中频 f", "功率"),
        ln(482, 216, 482, 162, GRN, 2.6, mk="aG"),
        ln(588, 216, 588, 98, RED, 3.0, mk="aR"),
        poly([(436, 192), (482, 144), (546, 114), (588, 102), (632, 118), (668, 168)], RED, 2.0, "4 2", fill=RED_BG),
        tx(482, 134, "信号被裙边淹没!", 9.3, RED, "700", "middle"),
        tx(536, 242, "要求公式：L(Δf) ≤ P_sig - P_blocker - SNR_min - 10·lg(BW)", 9.1, INK, "700", "middle"),
    ]
    save("rf_reciprocal_mixing", wrap(720, 276, "Reciprocal Mixing定量图解：为什么接收机怕本振远端相噪？", "邻道干扰比目标信号强 60 dB 时，本振在 Δf 频偏处的相噪裙边就会被强干扰原样搬移进目标中频通带", p))

    # 11. rf_link_waterfall.svg (rf.link-budget-system)
    pts_sig = [(92, 192), (196, 198), (318, 156), (442, 140), (564, 116), (652, 116)]
    pts_nf = [(92, 216), (196, 216), (318, 179), (442, 165), (564, 142), (652, 142)]
    p = [
        panel(16, 54, 688, 210, "无线接收链路预算电平走廊：上有非线性饱和天花板（IIP3），下有热噪底地板（MDS）", BLUE),
        axes(66, 224, 610, 130, "信号链位置：天线 → 滤波 → LNA → 混频器 → 基带 PGA → ADC", "功率电平 (dBm)"),
        poly(pts_sig, BLUE, 2.6),
        poly(pts_nf, RED, 2.0, "4 3"),
        poly([(92, 126), (196, 126), (318, 114), (442, 106), (564, 98), (652, 98)], ORG, 1.8, "5 3"),
        *[f'<circle cx="{x}" cy="{y}" r="3.8" fill="{BLUE}"/>' for x, y in pts_sig],
        *[tx(x, y - 9, lb, 8.8, BLUE, "700", "middle") for (x, y), lb in zip(pts_sig, ["天线 -85", "滤波 -86.5", "LNA -70.5", "混频 -64.5", "PGA -10", "ADC 满幅前"])],
        tx(248, 110, "1-dB 压缩 / IIP3 阻塞天花板 (防大信号削顶)", 9.2, ORG, "700"),
        tx(396, 186, "累积热噪声地板 (-174 + 10lgBW + NF_tot)", 9.2, RED, "700"),
        ln(652, 141, 652, 118, GRN, 2.0, mk="aG"),
        tx(604, 133, "解调输出 SNR ≥ SNR_min!", 9.3, GRN, "700", "end"),
    ]
    save("rf_link_waterfall", wrap(720, 276, "无线收发系统链路预算（Link Budget）瀑布走廊图", "灵敏度决定最远能听多轻（看 NF 与带宽），无杂散动态范围 SFDR 决定强干扰在场时还不被震聋（看 IIP3）", p))

    # 12. rf_mmwave_beamforming.svg (rf.frontier-mmwave)
    p = [
        panel(16, 54, 344, 210, "(a) 波前斜入射的路径程差 Δd = d·sin θ", PURP),
        *[f'<circle cx="156" cy="{yy}" r="5" fill="{PURP}"/>' for yy in [102, 146, 190]],
        *[ln(156, yy, 224, yy, PURP, 1.7) for yy in [102, 146, 190]],
        *[box(224, yy - 13, 94, 26, f"移相 -{i}·k·d·sinθ", "", PURP_BG, PURP, PURP) for i, yy in enumerate([102, 146, 190])],
        # Incoming angled rays
        ln(56, 76, 156, 102, ORG, 1.7, mk="aO"),
        ln(56, 120, 156, 146, ORG, 1.7, mk="aO"),
        ln(56, 164, 156, 190, ORG, 1.7, mk="aO"),
        ln(156, 102, 138, 170, BLUE, 1.4, "3 3"),
        tx(184, 236, "间距 d = λ/2 (28 GHz 下仅 5.3 mm! 可片上/封装集成阵列)", 9.1, INK, "700", "middle"),

        panel(374, 54, 330, 210, "(b) 空间方向图：目标角 θ 同相相加，干扰方向相消归零", GRN),
        ln(430, 214, 650, 214, MUT, 1.3),
        ln(540, 214, 540, 96, MUT, 1.2, "3 3"),
        # Main lobe tilted right + two small side lobes
        f'<path d="M 540 214 C 556 154, 616 94, 634 108 C 648 120, 584 182, 540 214 Z" fill="{GRN_BG}" stroke="{GRN}" stroke-width="2.3"/>',
        f'<path d="M 540 214 C 510 186, 482 182, 476 194 C 472 204, 512 212, 540 214 Z" fill="{ORG_BG}" stroke="{ORG}" stroke-width="1.4"/>',
        tx(626, 98, "主瓣指向 θ (窄波束高增益)", 9.3, GRN, "700", "middle"),
        tx(474, 178, "旁瓣抑制干扰", 8.9, ORG, "700", "middle"),
        tx(540, 242, "N 路发射总 EIRP 提升 N² 倍 (+20·lg N dB)，救活毫米波链路!", 9.0, INK, "700", "middle"),
    ]
    save("rf_mmwave_beamforming", wrap(720, 276, "mmWave Phased Array（毫米波相控阵）波束赋形：不转动天线，靠电调相位转动电磁波束", "波长缩至毫米级虽让单天线接收面积骤减，却允许在方寸间排布数十阵元把能量聚成激光般窄波束", p))

    # 13. dig_channel_isi_pulse.svg (digital.high-speed-io-channels)
    p = [
        panel(16, 54, 336, 210, "(a) PCB 走线趋肤效应(√f) + 介质损耗(f) 低通滚降", BLUE),
        axes(56, 218, 274, 124, "频率 f (GHz)", "|S21(f)| (dB)"),
        poly([(60, 102), (124, 114), (196, 146), (264, 184), (318, 214)], BLUE, 2.4),
        ln(236, 96, 236, 218, RED, 1.4, "3 3"),
        dot(236, 168, 4.2, RED),
        tx(232, 108, "奈奎斯特频点 f_N = R_b/2", 9.1, RED, "700", "end"),
        tx(232, 124, "(28 Gb/s 在 14 GHz 衰减 -18 dB!)", 8.8, RED, "600", "end"),

        panel(366, 54, 338, 210, "(b) 时域后果：1 UI 方波变成跨越多拍的拖尾脉冲", ORG),
        axes(408, 218, 274, 124, "时间 (以 UI 为格)", "接收电压"),
        poly([(420, 216), (452, 216), (452, 112), (484, 112), (484, 216), (664, 216)], MUT, 1.5, "4 2"),
        tx(468, 103, "发送 1 UI", 8.9, MUT, "700", "middle"),
        poly([(436, 216), (464, 206), (496, 134), (528, 174), (560, 196), (592, 208), (648, 216)], ORG, 2.4),
        *[ln(xx, 218, xx, 130 if lb == "h_0" else 170, GRID, 1.0, "2 2") for xx, lb, _ in [(464, "h_{-1}", PURP), (496, "h_0", GRN), (528, "h_{+1}", RED), (560, "h_{+2}", RED)]],
        *[tx(xx, 234, lb, 9.0, col, "700", "middle") for xx, lb, col in [(464, "h_{-1}", PURP), (496, "h_0", GRN), (528, "h_{+1}", RED), (560, "h_{+2}", RED)]],
        tx(584, 152, "最坏码型眼高 = h_0 - Σ|h_{k≠0}|", 9.2, RED, "700", "middle"),
    ]
    save("dig_channel_isi_pulse", wrap(720, 276, "高速互连信道衰减与ISI（Inter-Symbol Interference）：为什么 28 Gb/s 信号走过铜线会面目全非？", "高频分量被铜线趋肤电阻与板材介质吸收后，单个 '1' 脉冲向前后相邻比特溢出，当 Σ|h_{k≠0}| ≥ h_0 时眼图彻底闭死", p))


if __name__ == "__main__":
    generate_all()
    print(f"OK: generated 13 additional web SVGs in {OUT} (total site/figs SVGs: {len(list(OUT.glob('*.svg')))}).")
