#!/usr/bin/env python3
"""Compile SiliconPath 5-volume textbook chapters into Typst PDFs.

Supports either the `typst` Python package or the `typst` CLI binary
(via TYPST_BIN env var or PATH).
"""
import argparse
import glob
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent

FIGS = {
    "1": ("fig1-comb", "谐波倍频的杂散梳齿"),
    "2": ("fig2-drift", "自由振荡器漂移与 Wi-Fi 频段"),
    "3": ("fig3-pll", "锁相环基本框图"),
    "4": ("fig4-noise", "相位噪声与环路带宽分工"),
    "5": ("fig5-pfd", "PFD 时序：相位差变成脉冲宽度"),
    "6": ("fig6-bode", "串联零点将相位从 −180° 拉回"),
    "7": ("fig7-ripple", "并联小电容抑制控制电压纹波"),
    "8": ("fig8-leeson", "振荡器相位噪声的三个区域"),
    "9": ("fig9-fracn", "小数分频原理（以平均分频比 60.2 为例）：60 与 61 交替平均出小数"),
    "10": ("fig10-dco", "LC 型 DCO 开关电容阵列调频"),
    "11": ("fig11-injection", "注入锁定范围（Adler 模型）"),
    "12": ("fig12-vco-startup", "LC 振荡器负阻模型与起振极限环包络"),
    "13": ("fig13-isf", "脉冲注入时刻与ISF（Impulse Sensitivity Function）"),
    "14": ("fig14-sdm-shaping", "ΣΔ 量化相位噪声整形与环路低通配合"),
    "15": ("fig15-adpll-arch", "CP-PLL 与 ADPLL 架构模块映射"),
    "16": ("fig16-afc-bands", "开关电容阵列多频带重叠与温度漂移"),
    "17": ("fig17-cp-nonideal", "电荷泵电流失配与窄脉冲补偿产生控制电压纹波及参考杂散"),
    "18": ("fig18-loop-bw-opt", "带内参考/电荷泵噪声与带外 VCO 噪声交点决定最优环路带宽"),
    "19": ("fig19-tdc-vernier", "反相器链 TDC 与Vernier TDC 时间量化原理对比"),
    "20": ("fig20-pll-verify-hierarchy", "锁相环多层次建模与验证金字塔：相位域、事件驱动与晶体管级"),
    "21": ("fig21-pfd-deadzone", "PFD 死区传输特性：相位差小于死区宽度时增益塌陷为零"),
    "22": ("fig22-cp-mismatch-ripple", "电荷泵电流失配净脉冲与控制电压纹波"),
    "23": ("fig23-ripple-fm-spur", "控制电压纹波经 FM 调制成为载波两侧参考杂散边带"),
    "24": ("fig24-swing-wall", "摆幅与相位噪声：电流受限区加电流换摆幅，电压受限区摆幅封顶"),
    "25": ("fig25-harmonic-isf", "谐波整形伪方波：过零陡峭钉住相位、波峰平坦降低 ISF 敏感度"),
    "26": ("fig26-integer-boundary", "整数边界：小数部分越靠近 0 或 1，分数杂散频偏越小、越钻进环路带宽"),
    "27": ("fig27-folding-dtc", "非线性折叠与 DTC 残差：整形到带外的量化噪声被折回带内并重建离散杂散"),
    "28": ("fig28-latency-pm", "环路延迟吃掉相位裕度：延迟固定时带宽越宽损失越大（f_ref=48 MHz）"),
    "29": ("fig29-oversample-bb", "过采样压低带内量化噪声底与 bang-bang 鉴相增益随抖动减小"),
}

FIGS_VOL1 = {
    "1": ("fig_v1_1-mos-iv", "NMOS 输出特性曲线与工作区划分（长沟道模型）"),
    "2": ("fig_v1_2-cs-loadline", "共源放大器电路与电阻/有源负载线对比"),
    "3": ("fig_v1_3-cs-degen-cascode", "源极退化与Cascode（共源共栅）结构及 1.2 V 裕量分配"),
    "4": ("fig_v1_4-three-topologies", "三大单级放大拓扑对比：共源 / 共栅 / Source Follower"),
    "5": ("fig_v1_5-current-mirror", "基本电流镜与宽摆幅 Cascode Current Mirror精度对比"),
    "6": ("fig_v1_6-gmid-tradeoff", "gm/Id 方法学：本征增益与特征频率权衡"),
    "7": ("fig_v1_7-diff-transfer", "差分对大信号电流转向特性"),
    "8": ("fig_v1_8-cmrr", "差模与共模增益及 CMRR 频率特性"),
    "9": ("fig_v1_9-noise-psd", "输入等效噪声谱：闪烁噪声与热噪声底"),
    "10": ("fig_v1_10-pelgrom", "Pelgrom 面积失配缩放定律"),
    "11": ("fig_v1_11-feedback-loop", "负反馈闭环框图、环路断开测量（STB）与稳定相位裕度定义"),
    "12": ("fig_v1_12-miller-split", "两级运放Miller 电容极点分裂、RHP Zero成因与Nulling Resistor Rz 机制"),
    "13": ("fig_v1_13-folded-vs-twostage", "Folded-Cascode OTA 与两级 Miller Op-Amp拓扑及摆幅对比"),
    "14": ("fig_v1_14-bandgap-ptat-ctat", "CTAT 与 PTAT 温度系数互补合成零温漂 1.20 V Bandgap 基准及启动电路"),
    "15": ("fig_v1_15-ldo-loop-psrr", "LDO（Low-Dropout Regulator）双极点环路、负载阶跃瞬态跌落与全频段 PSRR 分区"),
    "16": ("fig_v1_16-common-centroid-pvt", "模拟版图Common-Centroid (ABBA)阵列、Dummy 与 Guard Ring与多角 PVT / Monte Carlo签核"),
}

FIGS_VOL3 = {
    "1": ("fig_v3_1-nyquist-aliasing", "采样定理、频谱周期延拓、欠采样混叠折叠与量化误差均匀分布"),
    "2": ("fig_v3_2-fft-snr-enob", "相干采样 FFT 频谱拆解：基波、谐波失真（THD）、无杂散动态范围（SFDR）与噪底"),
    "3": ("fig_v3_3-bootstrapped-sh", "底板采样关断时序与Bootstrapped Switch（栅源恒压Bootstrapped Switch）导通电阻线性化"),
    "4": ("fig_v3_4-flash-strongarm", "Flash 温度计码Bubble Error与 StrongARM 动态锁存比较器四相再生过程"),
    "5": ("fig_v3_5-sar-cdac-flow", "二进制权重电容阵列（CDAC）电荷守恒再分配与逐次逼近搜索轨迹"),
    "6": ("fig_v3_6-dnl-inl-transfer", "ADC 阶梯转移曲线：微分非线性（DNL）、积分非线性（INL）与丢码判据"),
    "7": ("fig_v3_7-pipeline-1p5bit", "1.5-bit/级Pipeline 子级电路、MDAC 残差放大与 ±Vref/4 比较器失调冗余"),
    "8": ("fig_v3_8-ti-adc-spurs", "M 通道Time-Interleaved ADC (TI-ADC)失调、增益与采样时刻偏斜杂散频谱位置"),
    "9": ("fig_v3_9-sdm-ntf-orders", "过采样与一阶 / 二阶 / 三阶 ΣΔ 噪声传递函数 NTF 高通整形对比"),
    "10": ("fig_v3_10-walden-schreier-fom", "ADC 架构速度-精度版图与 Walden / Schreier 能效优值分水岭"),
}

FIGS_VOL4 = {
    "1": ("fig_v4_1-lmatch-smith", "50 Ω 功率匹配物理直觉、L 型阻抗变换网络与Smith Chart轨迹"),
    "2": ("fig_v4_2-onchip-spiral-q", "片上螺旋电感物理损耗模型、衬底涡流与品质因数 Q(f) 峰值曲线"),
    "3": ("fig_v4_3-friis-iip3-twotone", "级联接收链 Friis 噪声系数压制与双音测试 1:1 / 3:1 三阶交调外推"),
    "4": ("fig_v4_4-lna-inductive-degen", "源极电感退化 Cascode LNA：虚部谐振相消与零热噪声 50 Ω 实部推导"),
    "5": ("fig_v4_5-gilbert-reciprocal", "无源/Gilbert Mixer频谱搬移与本振相位噪声Reciprocal Mixing"),
    "6": ("fig_v4_6-pa-classes-backoff", "A / B / AB / E 类功放导通角波形与高 PAPR 信号回退效率塌陷及 Doherty 架构"),
    "7": ("fig_v4_7-zeroif-link-phased", "Zero-IF / Low-IF IQ 收发架构、链路预算瀑布图与毫米波相控阵波束赋形"),
}

FIGS_VOL5 = {
    "1": ("fig_v5_1-cmos-vtc-delay", "CMOS 反相器电压传输特性（VTC）、翻转短路电流与 RC 充放电延迟"),
    "2": ("fig_v5_2-elmore-repeater", "片上互连分布式 RC 延迟平方增长、Repeater 分段线性化与邻线耦合串扰"),
    "3": ("fig_v5_3-sta-setup-hold", "STA（Static Timing Analysis）发射/捕获双路径：下一拍 Setup 与同一拍 Hold 时间窗"),
    "4": ("fig_v5_4-cdc-metastability-fifo", "CDC（Clock-Domain Crossing）亚稳态双稳势垒、双触发器同步器与格雷码异步 FIFO"),
    "5": ("fig_v5_5-pdn-irdrop-decap", "芯片PDN（Power Delivery Network）静态 IR 压降、L·di/dt 动态弹跳与多级去耦目标阻抗"),
    "6": ("fig_v5_6-sram-6t-margins", "6T SRAM 存储单元读干扰 vs 写翻转尺寸博弈与静态噪声容限蝴蝶曲线"),
    "7": ("fig_v5_7-serdes-ctle-dfe-cdr", "高速信道ISI（Inter-Symbol Interference）、CTLE + DFE 联合张开眼图与 Bang-Bang CDR 锁相"),
    "8": ("fig_v5_8-rtl-gds-ams-soc", "RTL-to-GDSII 物理实现签核闭环与数模混合 SoC SV-RNM协同验证"),
}


def _extract_balanced(s, start, open_ch="{", close_ch="}"):
    if start >= len(s) or s[start] != open_ch:
        return None, start
    depth = 0
    for i in range(start, len(s)):
        if s[i] == open_ch:
            depth += 1
        elif s[i] == close_ch:
            depth -= 1
            if depth == 0:
                return s[start + 1 : i], i + 1
    return None, start


def _replace_frac(s):
    out = []
    i = 0
    while i < len(s):
        if s.startswith(r"\frac", i):
            j = i + 5
            while j < len(s) and s[j] == " ":
                j += 1
            num, j2 = _extract_balanced(s, j)
            if num is not None:
                k = j2
                while k < len(s) and s[k] == " ":
                    k += 1
                den, k2 = _extract_balanced(s, k)
                if den is not None:
                    out.append(f" frac({_replace_frac(num)}, {_replace_frac(den)}) ")
                    i = k2
                    continue
        out.append(s[i])
        i += 1
    return "".join(out)


def _replace_cmd_arg(s, cmd, fmt):
    out = []
    i = 0
    clen = len(cmd)
    while i < len(s):
        if s.startswith(cmd, i) and (i + clen == len(s) or not s[i + clen].isalpha()):
            j = i + clen
            while j < len(s) and s[j] == " ":
                j += 1
            arg, j2 = _extract_balanced(s, j)
            if arg is not None:
                out.append(fmt(arg))
                i = j2
                continue
        out.append(s[i])
        i += 1
    return "".join(out)


def math_to_typst(s):
    """Convert LaTeX math expression into clean Typst math syntax."""
    s = s.strip()
    # Normalize compound SI micro / ohm units so Typst never puts spaces inside "μA", "μm", "kΩ"
    s = re.sub(r"\\mu\s*\\text\{([^{}]+)\}", r"\\text{μ\1}", s)
    s = re.sub(r"\\text\{([^{}]+)\}\s*\\Omega(?![A-Za-z])", r"\\text{\1Ω}", s)

    text_lits = []

    def stash_text(arg):
        clean = arg.strip().replace("\\", "").replace('"', '\\"')
        idx = len(text_lits)
        text_lits.append(f'"{clean}"')
        return f" __TXT{idx}__ "

    def fmt_bold(a):
        if "," not in a:
            return f" bold({a}) "
        parts, buf, depth = [], [], 0
        for idx_c, ch in enumerate(a):
            if ch in "{(":
                depth += 1
            elif ch in "})":
                depth = max(0, depth - 1)
            if ch == "," and depth == 0 and (idx_c == 0 or a[idx_c - 1] != "\\"):
                parts.append("".join(buf))
                buf = []
            else:
                buf.append(ch)
        parts.append("".join(buf))
        return " , ".join(f"bold({p.strip()})" for p in parts if p.strip())

    s = _replace_cmd_arg(s, r"\text", stash_text)
    s = _replace_cmd_arg(s, r"\operatorname", stash_text)
    s = _replace_cmd_arg(s, r"\mathbf", fmt_bold)
    s = _replace_cmd_arg(s, r"\boldsymbol", fmt_bold)
    s = _replace_cmd_arg(s, r"\mathrm", lambda a: stash_text(a) if len(a.strip()) > 1 else f" {a.strip()} ")
    # Protect bare 'in' inside subscripts (e.g. V_{in}, v_{n,in}) from Typst's 'in' (∈) keyword
    s = re.sub(r"_\{([^{}]*?)\bin\b([^{}]*?)\}", lambda m: "_{" + m.group(1) + stash_text("in") + m.group(2) + "}", s)
    s = re.sub(r"_in(?![A-Za-z0-9])", lambda _: "_" + stash_text("in"), s)

    s = s.replace(r"\mathcal{L}", " cal(L) ")
    s = s.replace(r"\left", "").replace(r"\right", "")
    s = s.replace(r"\displaystyle", "").replace(r"\limits", "").replace(r"\big", "")
    s = s.replace(r"\pmod", " mod ")
    s = _replace_cmd_arg(s, r"\tag", lambda a: "")
    s = _replace_cmd_arg(s, r"\overline", lambda a: f" overline({a}) ")
    s = _replace_cmd_arg(s, r"\hat", lambda a: f" hat({a}) ")
    s = _replace_cmd_arg(s, r"\bar", lambda a: f" macron({a}) ")
    s = _replace_cmd_arg(s, r"\sqrt", lambda a: f" sqrt({a}) ")
    while r"\underbrace" in s:
        idx = s.find(r"\underbrace")
        j = idx + len(r"\underbrace")
        while j < len(s) and s[j] == " ":
            j += 1
        a1, j2 = _extract_balanced(s, j)
        if a1 is None:
            s = s[:idx] + " underbrace " + s[j:]
            continue
        k = j2
        while k < len(s) and s[k] == " ":
            k += 1
        if k < len(s) and s[k] == "_":
            k += 1
            while k < len(s) and s[k] == " ":
                k += 1
            a2, k2 = _extract_balanced(s, k)
            if a2 is not None:
                s = s[:idx] + f" underbrace({a1}, {a2}) " + s[k2:]
                continue
        s = s[:idx] + f" underbrace({a1}) " + s[j2:]
    s = _replace_frac(s)

    repls = [
        (r"\uparrow", " arrow.t "),
        (r"\downarrow", " arrow.b "),
        (r"\lfloor", " floor.l "),
        (r"\rfloor", " floor.r "),
        (r"\lceil", " ceil.l "),
        (r"\rceil", " ceil.r "),
        (r"\lesssim", " lt.tilde "),
        (r"\gtrsim", " gt.tilde "),
        (r"\lg", " lg "),
        (r"\implies", " => "),
        (r"\approx", " approx "),
        (r"\propto", " prop "),
        (r"\infty", " infinity "),
        (r"\equiv", " equiv "),
        (r"\times", " times "),
        (r"\cdot", " dot "),
        (r"\angle", " angle "),
        (r"\arctan", " arctan "),
        (r"\arcsin", " arcsin "),
        (r"\arccos", " arccos "),
        (r"\partial", " partial "),
        (r"\nabla", " nabla "),
        (r"\integral", " integral "),
        (r"\int", " integral "),
        (r"\sum", " sum "),
        (r"\prod", " product "),
        (r"\lim", " lim "),
        (r"\log", " log "),
        (r"\ln", " ln "),
        (r"\sin", " sin "),
        (r"\cos", " cos "),
        (r"\tan", " tan "),
        (r"\exp", " exp "),
        (r"\max", " max "),
        (r"\min", " min "),
        (r"\iff", " <=> "),
        (r"\neq", " != "),
        (r"\leq", " <= "),
        (r"\geq", " >= "),
        (r"\le", " <= "),
        (r"\ge", " >= "),
        (r"\ll", " << "),
        (r"\gg", " >> "),
        (r"\pm", " plus.minus "),
        (r"\mp", " minus.plus "),
        (r"\div", " div "),
        (r"\sim", " tilde.op "),
        (r"\to", " -> "),
        (r"\dots", " dots "),
        (r"\cdots", " dots.c "),
        (r"\quad", " quad "),
        (r"\qquad", " wide "),
        (r"\,", " thin "),
        (r"\;", " med "),
        (r"\:", " med "),
        (r"\ ", " "),
        (r"\!", ""),
        (r"\%", "%"),
        (r"\{", " brace.l "),
        (r"\}", " brace.r "),
        (r"^\circ", " degree "),
        (r"\Delta", " Delta "),
        (r"\Omega", " Omega "),
        (r"\Gamma", " Gamma "),
        (r"\Sigma", " Sigma "),
        (r"\Phi", " Phi "),
        (r"\Psi", " Psi "),
        (r"\Lambda", " Lambda "),
        (r"\Theta", " Theta "),
        (r"\Pi", " Pi "),
        (r"\omega", " omega "),
        (r"\alpha", " alpha "),
        (r"\beta", " beta "),
        (r"\gamma", " gamma "),
        (r"\delta", " delta "),
        (r"\epsilon", " epsilon "),
        (r"\varepsilon", " epsilon.alt "),
        (r"\zeta", " zeta "),
        (r"\eta", " eta "),
        (r"\theta", " theta "),
        (r"\kappa", " kappa "),
        (r"\lambda", " lambda "),
        (r"\mu", " mu "),
        (r"\nu", " nu "),
        (r"\xi", " xi "),
        (r"\pi", " pi "),
        (r"\rho", " rho "),
        (r"\sigma", " sigma "),
        (r"\tau", " tau "),
        (r"\phi", " phi "),
        (r"\varphi", " phi.alt "),
        (r"\psi", " psi "),
        (r"\chi", " chi "),
        (r"\parallel", " || "),
        (r"\in", " in "),
    ]
    for a, b in repls:
        if a.startswith("\\") and a[1:].isalpha():
            s = re.sub(re.escape(a) + r"(?![a-zA-Z])", b, s)
        else:
            s = s.replace(a, b)

    for _ in range(3):
        s = re.sub(r"_\{([^{}]+)\}", r"_(\1)", s)
        s = re.sub(r"\^\{([^{}]+)\}", r"^(\1)", s)

    s = s.replace("{", "(").replace("}", ")")
    s = re.sub(r"\\(?=\s|$)", " ", s)
    s = re.sub(r"\bLC\b", "L C", s)
    s = re.sub(r"\bRC\b", "R C", s)
    s = re.sub(r"(?<![A-Za-z_])(\d+)([A-Za-z])", r"\1 \2", s)
    s = re.sub(r"(?<![A-Za-z])kT(?=[A-Z_]|$)", "k T ", s)
    s = re.sub(r"\bkTR\b", "k T R", s)
    s = re.sub(r"\bkTB\b", "k T B", s)
    s = re.sub(r"\bkT\b", "k T", s)
    s = re.sub(r"\bdt\b", "d t", s)
    s = re.sub(r"\bdv\b", "d v", s)
    s = re.sub(r"\bdf\b", "d f", s)
    s = re.sub(r"\bdq\b", "d q", s)
    s = s.replace("/", r"\/")
    known = {
        "frac", "sqrt", "overline", "hat", "macron", "cal", "approx", "prop", "infinity",
        "equiv", "times", "dot", "angle", "arctan", "arcsin", "arccos", "partial", "nabla",
        "integral", "sum", "product", "lim", "log", "ln", "lg", "sin", "cos", "tan", "exp",
        "max", "min", "plus", "minus", "div", "tilde", "op", "dots", "quad", "wide",
        "thin", "med", "brace", "l", "r", "t", "b", "degree", "Delta", "Omega", "Gamma", "Sigma",
        "Phi", "Psi", "Lambda", "Theta", "Pi", "omega", "alpha", "beta", "gamma", "delta",
        "epsilon", "alt", "zeta", "eta", "theta", "kappa", "lambda", "mu", "nu", "xi",
        "pi", "rho", "sigma", "tau", "phi", "psi", "chi", "mod", "in", "abs", "norm",
        "mat", "vec", "cases", "serif", "bold", "italic", "upright",
        "underbrace", "overbrace", "arrow", "floor", "ceil", "lt", "gt",
    }

    def quote_unknown(m):
        tok = m.group(0)
        if tok in known or tok.startswith("__TXT"):
            return tok
        return f'"{tok}"'

    s = re.sub(r"\b[A-Za-z][A-Za-z0-9]{1,}\b", quote_unknown, s)
    for idx, lit in enumerate(text_lits):
        s = s.replace(f"__TXT{idx}__", lit)

    s = re.sub(r"[ \t]+", " ", s).strip()
    return s


def escape_plain(s):
    """Escape plain-text Markdown characters for Typst outside math spans."""
    s = s.replace("\\", "\\\\")
    for ch in ["[", "]", "#", "@", "<", ">"]:
        s = s.replace(ch, "\\" + ch)
    s = s.replace("`", "")
    return s


def render_inline(line):
    """Convert inline Markdown + $math$ safely without mangling math spans."""
    math_spans = []

    def stash_display_math(m):
        idx = len(math_spans)
        math_spans.append("$ " + math_to_typst(m.group(1)) + " $")
        return f"\x00M{idx}\x00"

    def stash_math(m):
        idx = len(math_spans)
        math_spans.append("$" + math_to_typst(m.group(1)) + "$")
        return f"\x00M{idx}\x00"

    line = re.sub(r"\$\$([^$]+)\$\$", stash_display_math, line)
    line = re.sub(r"\$([^$]+)\$", stash_math, line)
    line = re.sub(r"<!--.*?-->", "", line)
    bold_spans = []

    def stash_bold_raw(m):
        inner = m.group(1)
        idx = len(bold_spans)
        bold_spans.append("*" + escape_plain(inner) + "*")
        return f"\x00B{idx}\x00"

    line = re.sub(r"\*\*([^*]+)\*\*", stash_bold_raw, line)
    line = escape_plain(line)
    for idx, b in enumerate(bold_spans):
        line = line.replace(f"\x00B{idx}\x00", b)
    for idx, m in enumerate(math_spans):
        line = line.replace(f"\x00M{idx}\x00", m)
    return line


def render_table(rows):
    parsed = []
    for r in rows:
        cells = [c.strip() for c in r.strip().strip("|").split("|")]
        parsed.append(cells)
    if len(parsed) < 2:
        return []
    header = parsed[0]
    body = [r for r in parsed[2:] if any(c for c in r)]
    ncols = len(header)
    col_spec = ", ".join(["auto"] * ncols)
    out = [
        "#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[",
        "  #figure(",
        "    table(",
        f"      columns: ({col_spec}),",
        "      inset: (x: 9pt, y: 7pt),",
        '      stroke: 0.5pt + rgb("#e2e8f0"),',
        '      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },',
    ]
    out.append("      " + ", ".join(f"[*{render_inline(c)}*]" for c in header) + ",")
    for row in body:
        padded = row + [""] * max(0, ncols - len(row))
        out.append("      " + ", ".join(f"[{render_inline(c)}]" for c in padded[:ncols]) + ",")
    out.append("    )")
    out.append("  )")
    out.append("]")
    return out


SITE_BASE = "https://ai4icer.github.io/siliconpath/"
ANCHORS_FILE = ROOT / "anchors.json"


def _typ_str(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def _strip_md_label(s):
    s = re.sub(r"\$([^$]+)\$", r"\1", s)
    s = s.replace("**", "").replace("`", "").strip()
    return s


def emit_node_block(node_ids, chapter_label, vol_meta):
    if not node_ids or not vol_meta:
        return []
    lines = []
    vol_key = vol_meta["vol"]
    vol_label = vol_meta["label"]
    pdf_rel = vol_meta["pdf"]
    for nid in node_ids:
        lines.append(
            f"#context [#metadata((id: {_typ_str(nid)}, vol: {_typ_str(vol_key)}, "
            f"volume: {_typ_str(vol_label)}, chapter: {_typ_str(chapter_label)}, "
            f"pdf: {_typ_str(pdf_rel)}, page: counter(page).get().first())) <sp-node>]"
        )
    pills = []
    for nid in node_ids:
        url = f"{SITE_BASE}#lesson/{nid}"
        pills.append(
            f'#link({_typ_str(url)})[#box(fill: rgb("#fff7ed"), '
            f'stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)'
            f'[#text(fill: rgb("#c2410c"), weight: "bold")[{nid} ↗]]]'
        )
    lines.append(
        '#block(above: 0.2em, below: 1.0em, sticky: true)['
        '#set text(size: 7.8pt)\n'
        '#text(fill: rgb("#78716c"))[对应互动课：] '
        + " #h(4pt) ".join(pills)
        + "]"
    )
    return lines


def _is_exercise_heading(title_plain):
    return any(k in title_plain for k in ("练习", "小结与梯度练习", "收官小结"))


def _is_answer_heading(title_plain):
    return any(k in title_plain for k in ("答案要点", "参考答案"))


def convert_markdown(md, figs_map=FIGS, vol_meta=None):
    lines = md.splitlines()
    out = []
    i = 0
    h2_count_in_ch = 0
    weight_since_break = 0
    in_exercises = False
    in_example_card = False
    pending_nodes = []
    current_h1 = ""
    current_h2 = ""

    def close_example_card():
        nonlocal in_example_card
        if in_example_card:
            out.append("]")
            out.append("")
            in_example_card = False

    def flush_nodes(lbl=None):
        nonlocal pending_nodes
        if pending_nodes:
            out.extend(emit_node_block(pending_nodes, lbl or current_h2 or current_h1, vol_meta))
            pending_nodes = []

    while i < len(lines):
        raw = lines[i]
        stripped = raw.strip()

        mnode = re.fullmatch(r"<!--\s*@node:\s*([a-z0-9-]+(?:\.[a-z0-9-]+)+)\s*-->", stripped)
        if mnode:
            close_example_card()
            pending_nodes.append(mnode.group(1))
            i += 1
            continue
        if stripped.startswith("<!--") and stripped.endswith("-->"):
            i += 1
            continue
        if stripped in ("---", "***", "___"):
            close_example_card()
            i += 1
            continue
        if stripped == "#pagebreak()":
            close_example_card()
            flush_nodes()
            out.append("#pagebreak()")
            weight_since_break = 0
            i += 1
            continue

        # Standalone @FIGn — always inline (non-floating) with generous vertical cushion
        mfig = re.fullmatch(r"@FIG(\d+)", stripped)
        if mfig:
            close_example_card()
            flush_nodes()
            num = mfig.group(1)
            if num not in figs_map:
                raise ValueError(f"Unknown figure placeholder: @FIG{num}")
            fname, cap = figs_map[num]
            fpath = ROOT / "figs" / f"{fname}.svg"
            if not fpath.exists():
                raise FileNotFoundError(f"Missing figure file: {fpath}")
            out.append(
                "#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[\n"
                "  #figure(\n"
                "    placement: none,\n"
                f'    image("figs/{fname}.svg", width: 98%),\n'
                f"    caption: [{escape_plain(cap)}]\n"
                "  )\n"
                "]"
            )
            out.append("")
            weight_since_break += 420
            i += 1
            continue

        # Display math $$...$$
        if stripped.startswith("$$"):
            flush_nodes()
            if stripped.endswith("$$") and len(stripped) > 4:
                expr = stripped[2:-2]
                out.append("$ " + math_to_typst(expr) + " $")
                i += 1
                continue
            buf = [stripped[2:]]
            i += 1
            while i < len(lines) and "$$" not in lines[i]:
                buf.append(lines[i])
                i += 1
            if i < len(lines):
                buf.append(lines[i].split("$$")[0])
                i += 1
            out.append("$ " + math_to_typst(" ".join(buf)) + " $")
            continue

        # Blockquote -> spacious Barrier-Breaker (破障慢镜头) or Misconception (钓鱼纠偏) card
        if stripped.startswith(">"):
            close_example_card()
            flush_nodes()
            q_lines = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                q_lines.append(re.sub(r"^>\s?", "", lines[i].strip()))
                i += 1
            first_q = next((x for x in q_lines if x.strip()), "")
            is_bridge = any(k in first_q for k in ("破障", "慢镜头", "卡壳", "为什么公式", "直觉拆解"))
            bg_hex = "#f4f7ff" if is_bridge else "#fff8f1"
            bd_hex = "#2563eb" if is_bridge else "#c2410c"
            ring_hex = "#dbeafe" if is_bridge else "#fed7aa"
            badge_lbl = "破障慢镜头" if is_bridge else "误区纠偏"

            inner_parts = []
            used_first = False
            for ql in q_lines:
                if ql == "":
                    inner_parts.append("")
                    continue
                if not used_first and ql.startswith("**") and "**" in ql[2:]:
                    used_first = True
                    cleaned_t = re.sub(r"^\*\*(?:破障慢镜头|钓鱼纠偏)[：:·\s]*", "**", ql)
                    inner_parts.append(
                        f'#block(below: 0.65em, sticky: true)['
                        f'#box(fill: rgb("{bd_hex}"), inset: (x: 6pt, y: 2pt), radius: 4pt)'
                        f'[#text(size: 8.5pt, fill: white, weight: "bold")[{badge_lbl}]] '
                        f'#h(5pt) {render_inline(cleaned_t)}]'
                    )
                    continue
                used_first = True
                if ql.startswith("· ") or ql.startswith("• "):
                    inner_parts.append("- " + render_inline(ql[2:]))
                else:
                    inner_parts.append(render_inline(ql))
            inner = "\n".join(inner_parts)
            out.append(
                f'#block(above: 1.9em, below: 1.9em, fill: rgb("{bg_hex}"), '
                f'stroke: (left: 3pt + rgb("{bd_hex}"), top: 0.45pt + rgb("{ring_hex}"), '
                f'right: 0.45pt + rgb("{ring_hex}"), bottom: 0.45pt + rgb("{ring_hex}")), '
                f'inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[\n'
                '#set text(size: 10.2pt)\n'
                + inner
                + "\n]"
            )
            out.append("")
            continue

        # Pipe table
        if stripped.startswith("|") and stripped.endswith("|") and i + 1 < len(lines) and re.match(r"^\|[\s\-:|]+\|$", lines[i + 1].strip()):
            close_example_card()
            flush_nodes()
            t_rows = []
            while i < len(lines) and lines[i].strip().startswith("|") and lines[i].strip().endswith("|"):
                t_rows.append(lines[i])
                i += 1
            out.extend(render_table(t_rows))
            out.append("")
            continue

        # Headings
        if stripped.startswith("#### "):
            h4_txt = stripped[5:].strip()
            out.append("==== " + render_inline(h4_txt))
        elif stripped.startswith("### "):
            close_example_card()
            h3_raw = stripped[4:].strip()
            lbl = _strip_md_label(h3_raw)
            if "例题" in lbl:
                flush_nodes(lbl)
                out.append(
                    '#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), '
                    'stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), '
                    'right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), '
                    'inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[\n'
                    '#set text(size: 10.2pt)'
                )
                out.append(
                    '#block(below: 0.7em, sticky: true)['
                    '#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)'
                    '[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] '
                    f'#h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[{render_inline(h3_raw)}]]'
                )
                in_example_card = True
            else:
                if _is_answer_heading(lbl):
                    in_exercises = True
                elif "练习" in lbl:
                    in_exercises = True
                out.append("=== " + render_inline(h3_raw))
                flush_nodes(lbl)
        elif stripped.startswith("## "):
            close_example_card()
            h2_count_in_ch += 1
            current_h2 = _strip_md_label(stripped[3:])
            in_exercises = _is_exercise_heading(current_h2)
            if h2_count_in_ch >= 2:
                out.append('#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]')
            out.append("== " + render_inline(stripped[3:]))
            flush_nodes(current_h2)
        elif stripped.startswith("# "):
            close_example_card()
            h2_count_in_ch = 0
            in_exercises = False
            current_h1 = _strip_md_label(stripped[2:])
            current_h2 = ""
            out.append("= " + render_inline(stripped[2:]))
            flush_nodes(current_h1)
        elif re.match(r"^\*\*例题\s*\d+\.\d+", stripped):
            # Vol 2 inline **例题 X.Y** style -> wrap in Worked Example Card until next section/figure/blank-after-remark
            close_example_card()
            flush_nodes()
            out.append(
                '#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), '
                'stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), '
                'right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), '
                'inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[\n'
                '#set text(size: 10.2pt)'
            )
            out.append(
                '#block(below: 0.5em)['
                '#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)'
                '[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] '
                f'#h(6pt) {render_inline(stripped)}]'
            )
            in_example_card = True
        elif stripped.startswith("- ") or stripped.startswith("* ") or stripped.startswith("· ") or stripped.startswith("• "):
            flush_nodes()
            out.append("- " + render_inline(stripped[2:].strip()))
        elif re.match(r"^\d+\.\s+", stripped):
            flush_nodes()
            m = re.match(r"^(\d+)\.\s+(.*)$", stripped)
            out.append(f"{m.group(1)}. {render_inline(m.group(2))}")
        elif in_exercises and re.match(r"^\*\*(\d+\.\d+)([^*]*)\*\*\s*(.*)$", stripped):
            close_example_card()
            flush_nodes()
            m = re.match(r"^\*\*(\d+\.\d+)([^*]*)\*\*\s*(.*)$", stripped)
            num_badge, sub_t, rest = m.group(1), m.group(2).strip(), m.group(3).strip()
            head_t = (render_inline(f"**{sub_t}**") + " ") if sub_t else ""
            out.append(
                '#block(above: 1.15em, below: 1.15em, width: 100%)['
                f'#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)'
                f'[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 {num_badge}]] '
                f'#h(5pt) {head_t}{render_inline(rest)}]'
            )
            out.append("")
        elif in_exercises and re.match(r"^(\d+\.\d+)\s+(.*)$", stripped):
            close_example_card()
            flush_nodes()
            m = re.match(r"^(\d+\.\d+)\s+(.*)$", stripped)
            num_badge, rest = m.group(1), m.group(2).strip()
            out.append(
                '#block(above: 1.05em, below: 1.05em, width: 100%)['
                f'#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)'
                f'[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 {num_badge}]] '
                f'#h(5pt) {render_inline(rest)}]'
            )
            out.append("")
        elif stripped == "":
            out.append("")
        else:
            flush_nodes()
            # If we're inside a Vol 2 inline **例题 X.Y** card and we already emitted solution/remark,
            # close the card before regular narrative paragraphs that don't start with 解 / 工程点评 / 值得注意的是 / (a) / (b)
            if in_example_card and not any(
                stripped.startswith(p)
                for p in ("**解", "解：", "**工程点评", "**值得注意的是", "*(工程", "(a)", "(b)", "(c)", "**步骤", "首先", "由", "取", "留出", "因此", "代入", "相比")
            ):
                # Check if previous lines already contained **解
                recent = "\n".join(out[-12:])
                if "*解" in recent and ("*工程点评" in recent or "*值得注意的是" in recent):
                    close_example_card()
            out.append(render_inline(stripped))
            if in_example_card and (stripped.startswith("**工程点评") or stripped.startswith("**值得注意的是")):
                close_example_card()
        weight_since_break += len(stripped)
        i += 1

    close_example_card()
    flush_nodes()
    return "\n".join(out)


def self_check(typ_src, raw_md):
    errors = []
    if "示意图见正文配图" in raw_md:
        errors.append("found unreplaced '示意图见正文配图'")
    if "占位标记" in raw_md:
        errors.append("found unreplaced '占位标记'")
    if "```" in raw_md:
        errors.append("found raw code fence in chapters")
    for bad in [
        r"\frac", r"\text{", r"\mathrm{", r"\mathcal{", r"\sqrt{",
        r"\sin", r"\cos", r"\log", r"\ln", r"\Delta", r"\omega", r"\phi", r"\Sigma",
    ]:
        if bad in typ_src:
            errors.append(f"raw LaTeX leaked into book.typ: {bad}")
    if re.search(r"\\[a-zA-Z]{2,}", typ_src):
        found = sorted(set(re.findall(r"\\[a-zA-Z]{2,}", typ_src)))
        errors.append(f"raw LaTeX commands leaked into book.typ: {found}")
    if '\\"' in typ_src:
        errors.append('broken quote-escaped token (\\") found in book.typ')
    if re.search(r"@FIG\d+", typ_src):
        errors.append("unreplaced @FIG placeholder leaked into book.typ")
    if errors:
        print("BUILD SELF-CHECK FAIL:", file=sys.stderr)
        for e in errors:
            print(" -", e, file=sys.stderr)
        sys.exit(1)


def compile_pdf(typ_path, pdf_path):
    try:
        import typst  # type: ignore
        typst.compile(str(typ_path), output=str(pdf_path))
        return
    except ImportError:
        pass
    typst_bin = os.environ.get("TYPST_BIN") or shutil.which("typst")
    if not typst_bin:
        raise RuntimeError("Neither python `typst` package nor `typst` binary found (set TYPST_BIN).")
    subprocess.run([typst_bin, "compile", str(typ_path), str(pdf_path)], check=True)


def query_typst(typ_path, selector):
    try:
        import typst  # type: ignore
        raw = typst.query(str(typ_path), selector)
        return json.loads(raw) if isinstance(raw, (str, bytes)) else raw
    except (ImportError, AttributeError):
        pass
    typst_bin = os.environ.get("TYPST_BIN") or shutil.which("typst")
    if not typst_bin:
        raise RuntimeError("Neither python `typst` package nor `typst` binary found (set TYPST_BIN).")
    res = subprocess.run(
        [typst_bin, "query", str(typ_path), selector],
        capture_output=True, text=True, check=True,
    )
    return json.loads(res.stdout)


def merge_anchors_json(vol_key, vol_meta, node_entries, page_count):
    if ANCHORS_FILE.exists():
        data = json.loads(ANCHORS_FILE.read_text(encoding="utf-8"))
    else:
        data = {"schema_version": 1, "site_base": SITE_BASE, "volumes": {}, "anchors": {}}
    data["schema_version"] = 1
    data["site_base"] = SITE_BASE
    volumes = data.setdefault("volumes", {})
    volumes[vol_key] = {
        "label": vol_meta["label"],
        "pdf": vol_meta["pdf"],
        "pages": int(page_count),
    }
    anchors = data.setdefault("anchors", {})
    for k in [k for k, v in anchors.items() if v.get("vol") == vol_key]:
        del anchors[k]
    for entry in node_entries:
        val = entry["value"]
        anchors[val["id"]] = {
            "id": val["id"],
            "vol": val["vol"],
            "volume": val["volume"],
            "chapter": val["chapter"],
            "pdf": val["pdf"],
            "page": int(val["page"]),
        }
    data["volumes"] = {k: volumes[k] for k in sorted(volumes)}
    data["anchors"] = {k: anchors[k] for k in sorted(anchors)}
    ANCHORS_FILE.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return len(node_entries), len(data["anchors"])


def build_volume(files, figs_map, typ_name, pdf_name, header_label, header_title, vol_tag, title, subtitle, vol_key, vol_label):
    raw_md = "\n\n#pagebreak()\n\n".join(pathlib.Path(f).read_text(encoding="utf-8") for f in files)
    vol_meta = {"vol": vol_key, "label": vol_label, "pdf": f"book/{pdf_name}"}
    template = f'''#set page(
  paper: "a4",
  margin: (x: 2.75cm, top: 2.65cm, bottom: 2.65cm),
  header-ascent: 34%,
  footer-descent: 34%,
  header: context {{
    if counter(page).get().first() > 2 [
      #set text(size: 8.5pt, fill: rgb("#78716c"))
      {header_label}
      #h(1fr)
      {header_title}
      #v(-3pt)
      #line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))
    ]
  }},
  footer: context {{
    let p = counter(page).get().first()
    if p > 1 [
      #align(center)[#text(size: 9pt, fill: rgb("#78716c"))[— #p —]]
    ]
  }}
)
#set text(font: ("Noto Serif CJK SC", "Noto Sans CJK SC"), size: 10.8pt, fill: rgb("#1c1917"), lang: "zh")
#set par(justify: true, leading: 1.12em, spacing: 1.62em)
#set list(tight: false, spacing: 1.2em, indent: 0.35em, body-indent: 0.55em, marker: text(fill: rgb("#c2410c"), weight: "bold")[•])
#set enum(tight: false, spacing: 1.2em, indent: 0.35em, body-indent: 0.55em)
#show math.equation.where(block: true): set block(above: 1.55em, below: 1.55em)
#show heading: set block(sticky: true)
#show heading.where(level: 1): it => block(above: 0.6em, below: 1.45em)[
  #text(size: 20pt, weight: "bold", fill: rgb("#0f172a"))[#it.body]
  #v(2pt)
  #line(length: 100%, stroke: 1.3pt + rgb("#c2410c"))
]
#show heading.where(level: 2): it => block(above: 2.1em, below: 0.9em)[
  #box(width: 3.5pt, height: 0.92em, fill: rgb("#c2410c"), radius: 1.5pt, baseline: 12%)
  #h(7pt)
  #text(size: 14pt, weight: "bold", fill: rgb("#0f172a"))[#it.body]
]
#show heading.where(level: 3): it => block(above: 1.55em, below: 0.65em)[
  #text(size: 11.6pt, weight: "bold", fill: rgb("#1e293b"))[#it.body]
]
#show heading.where(level: 4): it => block(above: 1.2em, below: 0.5em)[
  #text(size: 10.8pt, weight: "bold", fill: rgb("#334155"))[#it.body]
]
#set figure(gap: 0.8em)
#show figure.caption: set text(size: 9.2pt, fill: rgb("#57534e"))
#show outline.entry.where(level: 1): it => {{
  v(0.75em, weak: true)
  strong(it)
}}

#align(center)[
  #v(5.2cm)
  #box(fill: rgb("#fff7ed"), stroke: 0.6pt + rgb("#fdba74"), inset: (x: 12pt, y: 5pt), radius: 99pt)[
    #text(size: 10pt, fill: rgb("#c2410c"), weight: "bold", tracking: 0.8pt)[{vol_tag}]
  ]
  #v(0.9cm)
  #text(size: 27pt, weight: "bold", fill: rgb("#0f172a"))[{title}]
  #v(0.65cm)
  #text(size: 13.5pt, fill: rgb("#57534e"))[{subtitle}]
  #v(1.4cm)
  #line(length: 36%, stroke: 1pt + rgb("#c2410c"))
  #v(0.9cm)
  #text(size: 10.5pt, fill: rgb("#78716c"))[问题驱动 · 物理直觉 · 慢镜头推导 · 例题精讲 · 梯度练习]
]
#pagebreak()
#outline(title: [目录], depth: 2, indent: 1.2em)
#pagebreak()
'''
    body = convert_markdown(raw_md, figs_map=figs_map, vol_meta=vol_meta)
    end_meta = (
        f'\n#context [#metadata((vol: {_typ_str(vol_key)}, '
        f'pages: counter(page).final().first(), pdf: {_typ_str(vol_meta["pdf"])}, '
        f'volume: {_typ_str(vol_label)})) <sp-vol-meta>]\n'
    )
    src = template + body + end_meta
    self_check(src, raw_md)

    typ_path = ROOT / typ_name
    pdf_path = ROOT / pdf_name
    typ_path.write_text(src, encoding="utf-8")
    compile_pdf(typ_path, pdf_path)

    vol_entries = query_typst(typ_path, "<sp-vol-meta>")
    page_count = vol_entries[0]["value"]["pages"] if vol_entries else 0
    node_entries = query_typst(typ_path, "<sp-node>")
    n_vol, n_total = merge_anchors_json(vol_key, vol_meta, node_entries, page_count)
    print(
        f"OK: compiled {pdf_path.name} ({pdf_path.stat().st_size} bytes, {page_count} pp); "
        f"anchors: {n_vol} in {vol_key}, {n_total} total -> {ANCHORS_FILE.name}"
    )


def main():
    parser = argparse.ArgumentParser(description="Compile SiliconPath textbook volumes to PDF.")
    parser.add_argument("--vol", choices=["pll", "vol1", "vol3", "vol4", "vol5", "all"], default="pll")
    args = parser.parse_args()

    if args.vol in ("vol1", "all"):
        files = sorted(glob.glob(str(ROOT / "chapters-vol1/ch*.md")))
        if not files:
            raise RuntimeError("No Volume I chapters found under book/chapters-vol1/")
        build_volume(
            files=files,
            figs_map=FIGS_VOL1,
            typ_name="book-vol1.typ",
            pdf_name="siliconpath-vol1-analog.pdf",
            header_label="SiliconPath 教材 · 卷一 模拟集成电路基础",
            header_title="从器件物理到核心模块与版图签核",
            vol_tag="SILICONPATH TEXTBOOK · VOLUME I",
            title="模拟集成电路基础",
            subtitle=f"从 MOS 器件物理到核心模块与版图签核 · 全 {len(files)} 章",
            vol_key="vol1",
            vol_label="卷一 模拟基础",
        )

    if args.vol in ("pll", "all"):
        files = sorted(glob.glob(str(ROOT / "chapters/ch[0-9][0-9]-*.md")))
        files = [f for f in files if "v1" not in f]
        if len(files) < 6:
            raise RuntimeError(f"Expected >=6 PLL chapters, found {len(files)}: {files}")
        build_volume(
            files=files,
            figs_map=FIGS,
            typ_name="book.typ",
            pdf_name="siliconpath-pll-book.pdf",
            header_label="SiliconPath 教材 · 卷二 锁相环与频率综合",
            header_title="从石英晶振到小数分频与 ADPLL",
            vol_tag="SILICONPATH TEXTBOOK · VOLUME II",
            title="锁相环与频率综合",
            subtitle=f"从石英晶振到小数分频与 ADPLL · 全 {len(files)} 章",
            vol_key="pll",
            vol_label="卷二 锁相环 PLL",
        )

    vol_defs = [
        (
            "vol3", "chapters-vol3/ch*.md", FIGS_VOL3, "book-vol3.typ", "siliconpath-vol3-adc.pdf",
            "SiliconPath 教材 · 卷三 数据转换器",
            "从采样定理到 SAR、流水线与噪声整形架构",
            "SILICONPATH TEXTBOOK · VOLUME III",
            "数据转换器 ADC / DAC",
            "从采样定理到 SAR、流水线与噪声整形架构",
            "卷三 数据转换器",
        ),
        (
            "vol4", "chapters-vol4/ch*.md", FIGS_VOL4, "book-vol4.typ", "siliconpath-vol4-rf.pdf",
            "SiliconPath 教材 · 卷四 射频集成电路",
            "从阻抗匹配到收发机与毫米波相控阵",
            "SILICONPATH TEXTBOOK · VOLUME IV",
            "射频集成电路设计",
            "从阻抗匹配到收发机与毫米波相控阵",
            "卷四 射频前端",
        ),
        (
            "vol5", "chapters-vol5/ch*.md", FIGS_VOL5, "book-vol5.typ", "siliconpath-vol5-digital.pdf",
            "SiliconPath 教材 · 卷五 数字与混合信号系统",
            "从 CMOS 反相器到高速互连与全芯片签核",
            "SILICONPATH TEXTBOOK · VOLUME V",
            "数字与混合信号系统",
            "从 CMOS 反相器到高速互连与全芯片签核",
            "卷五 数字与系统",
        ),
    ]
    for vk, pat, fmap, tname, pname, hlabel, htitle, vtag, vtitle, vsub, vlabel in vol_defs:
        if args.vol in (vk, "all"):
            files = sorted(glob.glob(str(ROOT / pat)))
            if not files:
                if args.vol == vk:
                    raise RuntimeError(f"No chapters found for {vk} under book/{pat}")
                continue
            build_volume(
                files=files,
                figs_map=fmap,
                typ_name=tname,
                pdf_name=pname,
                header_label=hlabel,
                header_title=htitle,
                vol_tag=vtag,
                title=vtitle,
                subtitle=f"{vsub} · 全 {len(files)} 章",
                vol_key=vk,
                vol_label=vlabel,
            )


if __name__ == "__main__":
    main()
