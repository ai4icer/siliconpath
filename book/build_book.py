import re, pathlib, typst
root = pathlib.Path(__file__).parent
md = (root/'chapters/ch01-pll.md').read_text()

def math(s):
    s = s.replace(r'\frac{1}{2\pi\sqrt{LC}}', '1/(2 pi sqrt(L C))')
    s = re.sub(r'\\text\{\s*([^{}]*)\}', r'"\1"', s)
    s = s.replace(r'\mathrm{d}', 'd')
    s = s.replace('LC','L C')
    s = re.sub(r'\\frac\{([^{}]+)\}\{([^{}]+)\}', r'(\1)/(\2)', s)
    s = re.sub(r'\\sqrt\{([^{}]+)\}', r'sqrt(\1)', s)
    for a,b in [(r'\times',' times '),(r'\approx',' approx '),(r'\pm',' plus.minus '),
                (r'\Delta',' Delta '),(r'\phi',' phi '),(r'\int',' integral '),
                (r'\log',' log '),(r'\cdot',' dot '),(r'\pi',' pi '),(r'\%','%'),
                (r'\,',' '),(r'\mathcal{L}','L'),(r'\sigma','sigma'),(r'\mu','mu'),(r'\quad',' '),(r'\implies','=>'),(r'\big',''),(r'\le','<='),(r'\ge','>='),(r'\propto','prop'),(r'\sim','tilde'),(r'^\circ',' degree '),(r'\div',' div '),('dt','d t')]:
        s = s.replace(a,b)
    s = re.sub(r'_\{([^{}]+)\}', r'_(\1)', s)
    s = re.sub(r'\^\{([^{}]+)\}', r'^(\1)', s)
    s = s.replace('"}','"').replace('{','').replace('}','')
    return s

out = []
for line in md.splitlines():
    line = line.lstrip('> ') if line.startswith('>') else line
    line = line.rstrip()
    if line.startswith('@FIG'):
        n = line[4]
        names = {'1':'fig1-comb','2':'fig2-drift','3':'fig3-pll','4':'fig4-noise'}
        caps = {'1':'谐波倍频的杂散梳齿','2':'自由振荡器漂移与 Wi-Fi 频段',
                '3':'锁相环框图','4':'相位噪声与环路带宽分工（示意）'}
        out.append(f'#figure(image("figs/{names[n]}.svg", width: 92%), caption: [{caps[n]}])')
        continue
    if line.startswith('$$') and line.endswith('$$'):
        out.append('$ ' + math(line[2:-2]) + ' $'); continue
    line = re.sub(r'\$([^$]+)\$', lambda m: '$'+math(m.group(1))+'$', line)
    line = re.sub(r'\*\*([^*]+)\*\*', r'*\1*', line)
    if line.startswith('# '): line = '= ' + line[2:]
    elif line.startswith('## '): line = '== ' + line[3:]
    elif line.startswith('### '): line = '=== ' + line[4:]
    line = line.replace('@','\@').replace('<','\u003c').replace('>','\u003e') if not line.startswith(('=','#')) else line
    out.append(line)

template = '''#set page(paper: "a4", margin: (x: 2.2cm, y: 2.4cm), numbering: "1")
#set text(font: ("Noto Serif CJK SC", "Noto Sans CJK SC"), size: 11pt, lang: "zh")
#set par(justify: true, leading: 0.9em, spacing: 1.1em)
#show heading.where(level: 1): it => block(above: 1.2em, below: 0.8em)[
  #text(size: 20pt, weight: "bold")[#it.body]
  #line(length: 100%, stroke: 1.2pt + rgb("#c2410c"))]
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.5em)[
  #text(size: 14pt, weight: "bold")[#it.body]]
#show heading.where(level: 3): it => block(above: 0.9em, below: 0.4em)[
  #text(size: 12pt, weight: "bold")[#it.body]]
#align(center)[#text(size: 11pt, fill: rgb("#78716c"))[SiliconPath 教材 · 样章（草稿，未经人工终审）]]
'''
src = template + '\n'.join(out)
(root/'ch01.typ').write_text(src)
typst.compile(str(root/'ch01.typ'), output=str(root/'siliconpath-ch01-sample.pdf'))
print('pdf done')
