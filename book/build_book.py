#!/usr/bin/env python3
"""Compile SiliconPath PLL textbook chapters into Typst PDF.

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
    "4": ("fig4-noise", "相位噪声与环路带宽分工（示意）"),
    "5": ("fig5-pfd", "PFD 时序：相位差变成脉冲宽度"),
    "6": ("fig6-bode", "串联零点将相位从 −180° 拉回"),
    "7": ("fig7-ripple", "并联小电容抑制控制电压纹波"),
    "8": ("fig8-leeson", "振荡器相位噪声的三个区域（示意）"),
    "9": ("fig9-fracn", "小数分频示意（以平均分频比 60.2 为例）：60 与 61 交替平均出小数"),
    "10": ("fig10-dco", "LC 型 DCO 开关电容阵列调频（示意）"),
    "11": ("fig11-injection", "注入锁定范围（Adler 模型示意）"),
    "12": ("fig12-vco-startup", "LC 振荡器负阻模型与起振极限环包络（示意）"),
    "13": ("fig13-isf", "脉冲注入时刻与冲激灵敏度函数 ISF（示意）"),
    "14": ("fig14-sdm-shaping", "ΣΔ 量化相位噪声整形与环路低通配合"),
    "15": ("fig15-adpll-arch", "CP-PLL 与 ADPLL 架构模块映射"),
    "16": ("fig16-afc-bands", "开关电容阵列多频带重叠与温度漂移（示意）"),
    "17": ("fig17-cp-nonideal", "电荷泵电流失配与窄脉冲补偿产生控制电压纹波及参考杂散"),
    "18": ("fig18-loop-bw-opt", "带内参考/电荷泵噪声与带外 VCO 噪声交点决定最优环路带宽"),
    "19": ("fig19-tdc-vernier", "反相器链 TDC 与游标（Vernier）TDC 时间量化原理对比"),
    "20": ("fig20-pll-verify-hierarchy", "锁相环多层次建模与验证金字塔：相位域、事件驱动与晶体管级"),
}

FIGS_VOL1 = {
    "1": ("fig_v1_1-mos-iv", "NMOS 输出特性曲线与工作区划分（教学长沟道模型）"),
    "2": ("fig_v1_2-cs-loadline", "共源放大器电路与电阻/有源负载线对比"),
    "3": ("fig_v1_3-cs-degen-cascode", "源极退化与共源共栅（Cascode）结构及 1.2 V 裕量分配"),
    "4": ("fig_v1_4-three-topologies", "三大单级放大拓扑对比：共源 / 共栅 / 源极跟随器"),
    "5": ("fig_v1_5-current-mirror", "基本电流镜与宽摆幅共源共栅电流镜精度对比"),
    "6": ("fig_v1_6-gmid-tradeoff", "gm/Id 方法学：本征增益与特征频率权衡（趋势示意）"),
    "7": ("fig_v1_7-diff-transfer", "差分对大信号电流转向（示意）"),
    "8": ("fig_v1_8-cmrr", "差模与共模增益及 CMRR 频率特性（示意）"),
    "9": ("fig_v1_9-noise-psd", "输入等效噪声谱：闪烁噪声与热噪声底（示意）"),
    "10": ("fig_v1_10-pelgrom", "Pelgrom 失配定律（示意）"),
    "11": ("fig_v1_11-feedback-loop", "负反馈闭环框图、环路断开测量（STB）与稳定相位裕度定义"),
    "12": ("fig_v1_12-miller-split", "两级运放米勒电容极点分裂、右半平面零点成因与消零电阻 Rz 机制"),
    "13": ("fig_v1_13-folded-vs-twostage", "折叠式共源共栅（Folded-Cascode）OTA 与两级米勒运放拓扑及摆幅对比"),
    "14": ("fig_v1_14-bandgap-ptat-ctat", "CTAT 与 PTAT 温度系数互补合成零温漂 1.20 V 带隙基准及启动电路"),
    "15": ("fig_v1_15-ldo-loop-psrr", "低压差稳压器（LDO）双极点环路、负载阶跃瞬态跌落与全频段 PSRR 分区"),
    "16": ("fig_v1_16-common-centroid-pvt", "模拟版图共质心（ABBA）阵列、哑元保护环与多角 PVT / 蒙特卡洛签核"),
}

FIGS_VOL3 = {
    "1": ("fig_v3_1-nyquist-aliasing", "采样定理、频谱周期延拓、欠采样混叠折叠与量化误差均匀分布"),
    "2": ("fig_v3_2-fft-snr-enob", "相干采样 FFT 频谱拆解：基波、谐波失真（THD）、无杂散动态范围（SFDR）与噪底"),
    "3": ("fig_v3_3-bootstrapped-sh", "底板采样关断时序与栅源恒压自举开关（Bootstrapped Switch）导通电阻线性化"),
    "4": ("fig_v3_4-flash-strongarm", "Flash 温度计码气泡误码与 StrongARM 动态锁存比较器四相再生过程"),
    "5": ("fig_v3_5-sar-cdac-flow", "二进制权重电容阵列（CDAC）电荷守恒再分配与逐次逼近搜索轨迹"),
    "6": ("fig_v3_6-dnl-inl-transfer", "ADC 阶梯转移曲线：微分非线性（DNL）、积分非线性（INL）与丢码判据"),
    "7": ("fig_v3_7-pipeline-1p5bit", "1.5-bit/级流水线子级电路、MDAC 残差放大与 ±Vref/4 比较器失调冗余"),
    "8": ("fig_v3_8-ti-adc-spurs", "M 通道时间交织（TI-ADC）失调、增益与采样时刻偏斜杂散频谱位置"),
    "9": ("fig_v3_9-sdm-ntf-orders", "过采样与一阶 / 二阶 / 三阶 ΣΔ 噪声传递函数 NTF 高通整形对比"),
    "10": ("fig_v3_10-walden-schreier-fom", "ADC 架构速度-精度版图与 Walden / Schreier 能效优值分水岭"),
}

FIGS_VOL4 = {
    "1": ("fig_v4_1-lmatch-smith", "50 Ω 功率匹配物理直觉、L 型阻抗变换网络与史密斯圆图轨迹"),
    "2": ("fig_v4_2-onchip-spiral-q", "片上螺旋电感物理损耗模型、衬底涡流与品质因数 Q(f) 峰值曲线"),
    "3": ("fig_v4_3-friis-iip3-twotone", "级联接收链 Friis 噪声系数压制与双音测试 1:1 / 3:1 三阶交调外推"),
    "4": ("fig_v4_4-lna-inductive-degen", "源极电感退化 Cascode LNA：虚部谐振相消与零热噪声 50 Ω 实部推导"),
    "5": ("fig_v4_5-gilbert-reciprocal", "无源/吉尔伯特混频器频谱搬移与本振相位噪声倒易混频（Reciprocal Mixing）"),
    "6": ("fig_v4_6-pa-classes-backoff", "A / B / AB / E 类功放导通角波形与高 PAPR 信号回退效率塌陷及 Doherty 架构"),
    "7": ("fig_v4_7-zeroif-link-phased", "零中频/低中频 IQ 收发架构、链路预算瀑布图与毫米波相控阵波束赋形"),
}

FIGS_VOL5 = {
    "1": ("fig_v5_1-cmos-vtc-delay", "CMOS 反相器电压传输特性（VTC）、翻转短路电流与 RC 充放电延迟"),
    "2": ("fig_v5_2-elmore-repeater", "片上互连分布式 RC 延迟平方增长、中继器分段线性化与邻线耦合串扰"),
    "3": ("fig_v5_3-sta-setup-hold", "静态时序分析（STA）发射/捕获双路径：下一拍 Setup 与同一拍 Hold 时间窗"),
    "4": ("fig_v5_4-cdc-metastability-fifo", "跨时钟域（CDC）亚稳态双稳势垒、双触发器同步器与格雷码异步 FIFO"),
    "5": ("fig_v5_5-pdn-irdrop-decap", "芯片供电网络（PDN）静态 IR 压降、L·di/dt 动态弹跳与多级去耦目标阻抗"),
    "6": ("fig_v5_6-sram-6t-margins", "6T SRAM 存储单元读干扰 vs 写翻转尺寸博弈与静态噪声容限蝴蝶曲线"),
    "7": ("fig_v5_7-serdes-ctle-dfe-cdr", "高速信道码间串扰（ISI）、CTLE + DFE 联合张开眼图与 Bang-Bang CDR 锁相"),
    "8": ("fig_v5_8-rtl-gds-ams-soc", "RTL-to-GDSII 物理实现签核闭环与数模混合 SoC 实数建模（RNM）协同验证"),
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
    # Replace \text{}, \mathrm{}, \operatorname{} with protected placeholders
    text_lits = []

    def stash_text(arg):
        clean = arg.strip().replace("\\", "").replace('"', '\\"')
        idx = len(text_lits)
        text_lits.append(f'"{clean}"')
        return f" __TXT{idx}__ "

    def fmt_bold(a):
        if "," not in a:
            return f" bold({a}) "
        # Split top-level commas so Typst bold(...) never sees multiple arguments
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
    # Protect bare 'in' inside subscripts (e.g. V_{in}, v_{n,in}, V_{in,cm}) from Typst's 'in' (∈) keyword
    s = re.sub(r"_\{([^{}]*?)\bin\b([^{}]*?)\}", lambda m: "_{" + m.group(1) + stash_text("in") + m.group(2) + "}", s)
    s = re.sub(r"_in(?![A-Za-z0-9])", lambda _: "_" + stash_text("in"), s)

    # Special commands
    s = s.replace(r"\mathcal{L}", " cal(L) ")
    s = s.replace(r"\left", "").replace(r"\right", "")
    s = s.replace(r"\displaystyle", "").replace(r"\limits", "").replace(r"\big", "")
    s = s.replace(r"\pmod", " mod ")
    s = _replace_cmd_arg(s, r"\tag", lambda a: "")
    s = _replace_cmd_arg(s, r"\overline", lambda a: f" overline({a}) ")
    s = _replace_cmd_arg(s, r"\hat", lambda a: f" hat({a}) ")
    s = _replace_cmd_arg(s, r"\bar", lambda a: f" macron({a}) ")
    s = _replace_cmd_arg(s, r"\sqrt", lambda a: f" sqrt({a}) ")
    # Convert \underbrace{A}_{B} -> underbrace(A, B)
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

    # Symbols & operators (longer names first)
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

    # Subscripts & superscripts with braces -> parens
    for _ in range(3):
        s = re.sub(r"_\{([^{}]+)\}", r"_(\1)", s)
        s = re.sub(r"\^\{([^{}]+)\}", r"^(\1)", s)

    # Convert simple multi-letter math identifiers in subscripts cleanly
    s = s.replace("{", "(").replace("}", ")")
    # Ensure common two-symbol products and trailing backslash-free units stay clean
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
    # Escape bare inline '/' outside __TXT placeholders so LaTeX inline 'a/b' stays flat 'a \/ b'
    # while explicit \frac{a}{b} (already converted to frac(a, b)) renders vertical 2D fractions!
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

    # Typst requires spaces around slash in some cases and hates double spaces inside quotes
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

    # Preserve display $$math$$ (e.g. inside blockquotes or list items) then inline $math$
    line = re.sub(r"\$\$([^$]+)\$\$", stash_display_math, line)
    line = re.sub(r"\$([^$]+)\$", stash_math, line)
    # Strip inline HTML comments (e.g. <!-- @node: ... -->)
    line = re.sub(r"<!--.*?-->", "", line)
    # Bold **...** -> stash so asterisks aren't touched
    bold_spans = []

    def stash_bold(m):
        idx = len(bold_spans)
        bold_spans.append("*" + escape_plain(m.group(1)) + "*")
        return f"\x00B{idx}\x00"

    # Handle bold that may contain math placeholders
    def stash_bold_raw(m):
        inner = m.group(1)
        idx = len(bold_spans)
        bold_spans.append("*" + escape_plain(inner) + "*")
        return f"\x00B{idx}\x00"

    line = re.sub(r"\*\*([^*]+)\*\*", stash_bold_raw, line)
    line = escape_plain(line)
    # Restore bold then math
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
        f"#figure(",
        f"  table(",
        f"    columns: ({col_spec}),",
        f"    inset: (x: 7pt, y: 5pt),",
        f'    stroke: 0.5pt + rgb("#d6d3d1"),',
        f'    fill: (_, y) => if y == 0 {{ rgb("#f5f5f4") }} else {{ white }},',
    ]
    out.append("    " + ", ".join(f"[*{render_inline(c)}*]" for c in header) + ",")
    for row in body:
        padded = row + [""] * max(0, ncols - len(row))
        out.append("    " + ", ".join(f"[{render_inline(c)}]" for c in padded[:ncols]) + ",")
    out.append("  )")
    out.append(")")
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
            f'stroke: 0.45pt + rgb("#fdba74"), inset: (x: 5pt, y: 1.6pt), radius: 8pt)'
            f'[#text(fill: rgb("#c2410c"), weight: "bold")[{nid} ↗]]]'
        )
    lines.append(
        '#block(above: -0.25em, below: 0.48em, sticky: true)['
        '#set text(size: 7.4pt)\n'
        '#text(fill: rgb("#78716c"))[互动课锚点：] '
        + " #h(3pt) ".join(pills)
        + "]"
    )
    return lines


def convert_markdown(md, figs_map=FIGS, vol_meta=None):
    lines = md.splitlines()
    out = []
    i = 0
    ch_fig_idx = 0
    pending_nodes = []
    current_h1 = ""
    current_h2 = ""
    while i < len(lines):
        raw = lines[i]
        stripped = raw.strip()

        # Parse <!-- @node: domain.id --> markers before skipping generic HTML comments
        mnode = re.fullmatch(r"<!--\s*@node:\s*([a-z0-9-]+(?:\.[a-z0-9-]+)+)\s*-->", stripped)
        if mnode:
            pending_nodes.append(mnode.group(1))
            i += 1
            continue
        if stripped.startswith("<!--") and stripped.endswith("-->"):
            i += 1
            continue
        if stripped in ("---", "***", "___"):
            i += 1
            continue
        if stripped == "#pagebreak()":
            if pending_nodes:
                out.extend(emit_node_block(pending_nodes, current_h2 or current_h1, vol_meta))
                pending_nodes = []
            out.append("#pagebreak()")
            i += 1
            continue

        # Standalone @FIGn
        mfig = re.fullmatch(r"@FIG(\d+)", stripped)
        if mfig:
            num = mfig.group(1)
            if num not in figs_map:
                raise ValueError(f"Unknown figure placeholder: @FIG{num}")
            fname, cap = figs_map[num]
            fpath = ROOT / "figs" / f"{fname}.svg"
            if not fpath.exists():
                raise FileNotFoundError(f"Missing figure file: {fpath}")
            ch_fig_idx += 1
            placement = "bottom" if ch_fig_idx == 1 else "auto"
            out.append(
                f'#figure(placement: {placement}, image("figs/{fname}.svg", width: 86%), '
                f"caption: [{escape_plain(cap)}])"
            )
            i += 1
            continue

        # Display math $$...$$ (single or multi-line)
        if stripped.startswith("$$"):
            if pending_nodes:
                out.extend(emit_node_block(pending_nodes, current_h2 or current_h1, vol_meta))
                pending_nodes = []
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

        # Blockquote -> blue barrier-breaker box (破障/慢镜头) or warm Razavi callout box
        if stripped.startswith(">"):
            if pending_nodes:
                out.extend(emit_node_block(pending_nodes, current_h2 or current_h1, vol_meta))
                pending_nodes = []
            q_lines = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                q_lines.append(re.sub(r"^>\s?", "", lines[i].strip()))
                i += 1
            first_q = next((x for x in q_lines if x.strip()), "")
            is_bridge = any(k in first_q for k in ("破障", "慢镜头", "卡壳", "为什么公式", "直觉拆解"))
            bg_hex = "#eff6ff" if is_bridge else "#fff7ed"
            bd_hex = "#2563eb" if is_bridge else "#c2410c"
            breakable = "true" if len(q_lines) > 10 else "false"
            inner_parts = []
            for ql in q_lines:
                if ql == "":
                    inner_parts.append("")
                else:
                    inner_parts.append(render_inline(ql))
            inner = "\n".join(inner_parts)
            out.append(
                f'#block(fill: rgb("{bg_hex}"), stroke: (left: 2.5pt + rgb("{bd_hex}")), '
                f'inset: (x: 11pt, y: 8pt), radius: 3pt, width: 100%, breakable: {breakable})[\n'
                + inner
                + "\n]"
            )
            continue

        # Pipe table
        if stripped.startswith("|") and stripped.endswith("|") and i + 1 < len(lines) and re.match(r"^\|[\s\-:|]+\|$", lines[i + 1].strip()):
            t_rows = []
            while i < len(lines) and lines[i].strip().startswith("|") and lines[i].strip().endswith("|"):
                t_rows.append(lines[i])
                i += 1
            out.extend(render_table(t_rows))
            continue

        # Headings
        if stripped.startswith("#### "):
            out.append("==== " + render_inline(stripped[5:]))
        elif stripped.startswith("### "):
            out.append("=== " + render_inline(stripped[4:]))
            if pending_nodes:
                lbl = _strip_md_label(stripped[4:])
                out.extend(emit_node_block(pending_nodes, lbl, vol_meta))
                pending_nodes = []
        elif stripped.startswith("## "):
            current_h2 = _strip_md_label(stripped[3:])
            out.append("== " + render_inline(stripped[3:]))
            if pending_nodes:
                out.extend(emit_node_block(pending_nodes, current_h2, vol_meta))
                pending_nodes = []
        elif stripped.startswith("# "):
            ch_fig_idx = 0
            current_h1 = _strip_md_label(stripped[2:])
            current_h2 = ""
            out.append("= " + render_inline(stripped[2:]))
            if pending_nodes:
                out.extend(emit_node_block(pending_nodes, current_h1, vol_meta))
                pending_nodes = []
        elif stripped.startswith("- ") or stripped.startswith("* "):
            if pending_nodes:
                out.extend(emit_node_block(pending_nodes, current_h2 or current_h1, vol_meta))
                pending_nodes = []
            out.append("- " + render_inline(stripped[2:]))
        elif re.match(r"^\d+\.\s+", stripped):
            if pending_nodes:
                out.extend(emit_node_block(pending_nodes, current_h2 or current_h1, vol_meta))
                pending_nodes = []
            m = re.match(r"^(\d+)\.\s+(.*)$", stripped)
            out.append(f"{m.group(1)}. {render_inline(m.group(2))}")
        elif stripped == "":
            out.append("")
        else:
            if pending_nodes:
                out.extend(emit_node_block(pending_nodes, current_h2 or current_h1, vol_meta))
                pending_nodes = []
            out.append(render_inline(stripped))
        i += 1
    if pending_nodes:
        out.extend(emit_node_block(pending_nodes, current_h2 or current_h1, vol_meta))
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
    # Also catch any generic raw LaTeX command inside math or broken quote-escaped macro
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
    # Remove stale entries for this volume, then write fresh queried entries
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
  margin: (x: 1.92cm, y: 1.78cm),
  numbering: "1",
  header: context {{
    if counter(page).get().first() > 2 [
      #set text(size: 8.5pt, fill: rgb("#78716c"))
      {header_label}
      #h(1fr)
      {header_title}
      #v(-4pt)
      #line(length: 100%, stroke: 0.4pt + rgb("#e7e5e4"))
    ]
  }}
)
#set text(font: ("Noto Serif CJK SC", "Noto Sans CJK SC"), size: 10pt, lang: "zh")
#set par(justify: true, leading: 0.72em, spacing: 0.76em)
#show heading: set block(sticky: true)
#show heading.where(level: 1): it => block(above: 1.0em, below: 0.7em)[
  #text(size: 19pt, weight: "bold")[#it.body]
  #v(-2pt)
  #line(length: 100%, stroke: 1.2pt + rgb("#c2410c"))
]
#show heading.where(level: 2): it => block(above: 1.05em, below: 0.45em)[
  #text(size: 13.5pt, weight: "bold", fill: rgb("#1c1917"))[#it.body]
]
#show heading.where(level: 3): it => block(above: 0.8em, below: 0.35em)[
  #text(size: 11.2pt, weight: "bold", fill: rgb("#292524"))[#it.body]
]
#set figure(gap: 0.55em)
#show figure.caption: set text(size: 9pt, fill: rgb("#57534e"))

#align(center)[
  #v(5.5cm)
  #text(size: 12pt, fill: rgb("#c2410c"), weight: "bold")[{vol_tag}]
  #v(0.5cm)
  #text(size: 26pt, weight: "bold")[{title}]
  #v(0.6cm)
  #text(size: 13.5pt, fill: rgb("#78716c"))[{subtitle}]
  #v(1.2cm)
  #line(length: 40%, stroke: 1pt + rgb("#c2410c"))
  #v(0.8cm)
  #text(size: 10.5pt, fill: rgb("#57534e"))[问题驱动 · 现象先行 · 例题嵌入 · 钓鱼纠偏 · 梯度练习]
]
#pagebreak()
#outline(title: [目录], depth: 2)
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
            header_label="SiliconPath 教材 · 卷一 模拟基础（草稿，未经人工终审）",
            header_title="模拟集成电路基础：从器件到核心模块与签核",
            vol_tag="SILICONPATH TEXTBOOK · VOLUME I",
            title="模拟集成电路基础：从器件到核心模块",
            subtitle=f"SiliconPath 教材 · 卷一 全 {len(files)} 章（草稿，未经人工终审）",
            vol_key="vol1",
            vol_label="卷一 模拟基础（草稿）",
        )

    if args.vol in ("pll", "all"):
        files = sorted(glob.glob(str(ROOT / "chapters/ch0[1-6]-*.md")))
        files = [f for f in files if "v1" not in f]
        if len(files) != 6:
            raise RuntimeError(f"Expected 6 PLL chapters, found {len(files)}: {files}")
        build_volume(
            files=files,
            figs_map=FIGS,
            typ_name="book.typ",
            pdf_name="siliconpath-pll-book.pdf",
            header_label="SiliconPath 教材 · 卷二 PLL（草稿，未经人工终审）",
            header_title="锁相环：从晶振到前沿频率综合",
            vol_tag="SILICONPATH TEXTBOOK · VOLUME II",
            title="锁相环：从晶振到前沿",
            subtitle="SiliconPath 教材 · 卷二 PLL 全 6 章（草稿，精修扩充版，未经人工终审）",
            vol_key="pll",
            vol_label="卷二 PLL（草稿）",
        )

    vol_defs = [
        (
            "vol3", "chapters-vol3/ch*.md", FIGS_VOL3, "book-vol3.typ", "siliconpath-vol3-adc.pdf",
            "SiliconPath 教材 · 卷三 数据转换器（草稿，未经人工终审）",
            "数据转换器：从采样定理到混合架构",
            "SILICONPATH TEXTBOOK · VOLUME III",
            "数据转换器：从采样定理到混合架构",
            "卷三 ADC/DAC（草稿）",
        ),
        (
            "vol4", "chapters-vol4/ch*.md", FIGS_VOL4, "book-vol4.typ", "siliconpath-vol4-rf.pdf",
            "SiliconPath 教材 · 卷四 射频前端（草稿，未经人工终审）",
            "射频集成电路：从阻抗匹配到毫米波收发机",
            "SILICONPATH TEXTBOOK · VOLUME IV",
            "射频集成电路：从阻抗匹配到毫米波收发机",
            "卷四 RF 前端（草稿）",
        ),
        (
            "vol5", "chapters-vol5/ch*.md", FIGS_VOL5, "book-vol5.typ", "siliconpath-vol5-digital.pdf",
            "SiliconPath 教材 · 卷五 数字与系统（草稿，未经人工终审）",
            "数字与混合信号系统：从反相器到高速互连与签核",
            "SILICONPATH TEXTBOOK · VOLUME V",
            "数字与混合信号系统：从反相器到高速互连与签核",
            "卷五 数字与系统（草稿）",
        ),
    ]
    for vk, pat, fmap, tname, pname, hlabel, htitle, vtag, vtitle, vlabel in vol_defs:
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
                subtitle=f"SiliconPath 教材 · {vlabel.replace('（草稿）', '')} 全 {len(files)} 章（草稿，未经人工终审）",
                vol_key=vk,
                vol_label=vlabel,
            )


if __name__ == "__main__":
    main()
