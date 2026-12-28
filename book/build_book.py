#!/usr/bin/env python3
"""Compile SiliconPath PLL textbook chapters into Typst PDF.

Supports either the `typst` Python package or the `typst` CLI binary
(via TYPST_BIN env var or PATH).
"""
import argparse
import glob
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

    s = _replace_cmd_arg(s, r"\text", stash_text)
    s = _replace_cmd_arg(s, r"\operatorname", stash_text)
    s = _replace_cmd_arg(s, r"\mathbf", lambda a: f" bold({a}) ")
    s = _replace_cmd_arg(s, r"\boldsymbol", lambda a: f" bold({a}) ")
    s = _replace_cmd_arg(s, r"\mathrm", lambda a: stash_text(a) if len(a.strip()) > 1 else f" {a.strip()} ")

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
    s = _replace_frac(s)

    # Symbols & operators (longer names first)
    repls = [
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
    s = re.sub(r"\bdt\b", "d t", s)
    s = re.sub(r"\bdv\b", "d v", s)
    s = re.sub(r"\bdf\b", "d f", s)
    s = re.sub(r"\bdq\b", "d q", s)
    # Avoid Typst '/' tight binding on differential ratios
    s = re.sub(r"d\s*v\s*/\s*d\s*t", "(d v)/(d t)", s)
    s = re.sub(r"d\s*theta\s*/\s*d\s*t", "(d theta)/(d t)", s)
    s = re.sub(r"d\s*phi\s*/\s*d\s*omega", "(d phi)/(d omega)", s)
    s = re.sub(r"d\s*C_\(var\)\s*/\s*d\s*V_\(ctrl\)", "(d C_(var))/(d V_(ctrl))", s)
    # Restore literal text strings
    # Guard against Typst treating multi-char bare words like 'fref' or 'Vctrl' as unknown symbols
    # Wrap bare multi-char identifiers that aren't known Typst math symbols
    known = {
        "frac", "sqrt", "overline", "hat", "macron", "cal", "approx", "prop", "infinity",
        "equiv", "times", "dot", "angle", "arctan", "arcsin", "arccos", "partial", "nabla",
        "integral", "sum", "product", "lim", "log", "ln", "sin", "cos", "tan", "exp",
        "max", "min", "plus", "minus", "div", "tilde", "op", "dots", "quad", "wide",
        "thin", "med", "brace", "l", "r", "degree", "Delta", "Omega", "Gamma", "Sigma",
        "Phi", "Psi", "Lambda", "Theta", "Pi", "omega", "alpha", "beta", "gamma", "delta",
        "epsilon", "alt", "zeta", "eta", "theta", "kappa", "lambda", "mu", "nu", "xi",
        "pi", "rho", "sigma", "tau", "phi", "psi", "chi", "mod", "in", "abs", "norm",
        "mat", "vec", "cases", "serif", "bold", "italic", "upright",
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

    def stash_math(m):
        idx = len(math_spans)
        math_spans.append("$" + math_to_typst(m.group(1)) + "$")
        return f"\x00M{idx}\x00"

    # Preserve inline math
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


def convert_markdown(md, figs_map=FIGS):
    lines = md.splitlines()
    out = []
    i = 0
    ch_fig_idx = 0
    while i < len(lines):
        raw = lines[i]
        stripped = raw.strip()

        # Skip HTML comments & horizontal rules
        if stripped.startswith("<!--") and stripped.endswith("-->"):
            i += 1
            continue
        if stripped in ("---", "***", "___"):
            i += 1
            continue
        if stripped == "#pagebreak()":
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
                f'#figure(placement: {placement}, image("figs/{fname}.svg", width: 78%), '
                f"caption: [{escape_plain(cap)}])"
            )
            i += 1
            continue

        # Display math $$...$$ (single or multi-line)
        if stripped.startswith("$$"):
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

        # Blockquote -> warm Razavi callout box
        if stripped.startswith(">"):
            q_lines = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                q_lines.append(re.sub(r"^>\s?", "", lines[i].strip()))
                i += 1
            inner_parts = []
            for ql in q_lines:
                if ql == "":
                    inner_parts.append("")
                else:
                    inner_parts.append(render_inline(ql))
            inner = "\n".join(inner_parts)
            out.append(
                '#block(fill: rgb("#fff7ed"), stroke: (left: 2.5pt + rgb("#c2410c")), '
                'inset: (x: 11pt, y: 8pt), radius: 3pt, width: 100%, breakable: false)[\n'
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
        elif stripped.startswith("## "):
            out.append("== " + render_inline(stripped[3:]))
        elif stripped.startswith("# "):
            ch_fig_idx = 0
            out.append("= " + render_inline(stripped[2:]))
        elif stripped.startswith("- ") or stripped.startswith("* "):
            out.append("- " + render_inline(stripped[2:]))
        elif re.match(r"^\d+\.\s+", stripped):
            m = re.match(r"^(\d+)\.\s+(.*)$", stripped)
            out.append(f"{m.group(1)}. {render_inline(m.group(2))}")
        elif stripped == "":
            out.append("")
        else:
            out.append(render_inline(stripped))
        i += 1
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


def build_volume(files, figs_map, typ_name, pdf_name, header_label, header_title, vol_tag, title, subtitle):
    raw_md = "\n\n#pagebreak()\n\n".join(pathlib.Path(f).read_text(encoding="utf-8") for f in files)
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
    body = convert_markdown(raw_md, figs_map=figs_map)
    src = template + body + "\n"
    self_check(src, raw_md)

    typ_path = ROOT / typ_name
    pdf_path = ROOT / pdf_name
    typ_path.write_text(src, encoding="utf-8")
    compile_pdf(typ_path, pdf_path)
    print(f"OK: compiled {pdf_path.name} ({pdf_path.stat().st_size} bytes)")


def main():
    parser = argparse.ArgumentParser(description="Compile SiliconPath textbook volumes to PDF.")
    parser.add_argument("--vol", choices=["pll", "vol1", "all"], default="pll")
    args = parser.parse_args()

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
            header_label="SiliconPath 教材 · PLL 卷（草稿，未经人工终审）",
            header_title="锁相环：从晶振到前沿",
            vol_tag="SILICONPATH TEXTBOOK · VOLUME II",
            title="锁相环：从晶振到前沿",
            subtitle="SiliconPath 教材 · PLL 卷（草稿，M0 精修版，未经人工终审）",
        )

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
            header_title="模拟集成电路基础：从器件到核心模块",
            vol_tag="SILICONPATH TEXTBOOK · VOLUME I",
            title="模拟集成电路基础：从器件到核心模块",
            subtitle="SiliconPath 教材 · 卷一 第 1–2 章（草稿，未经人工终审）",
        )


if __name__ == "__main__":
    main()
