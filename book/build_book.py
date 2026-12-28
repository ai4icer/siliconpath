import re, pathlib, typst
root = pathlib.Path(__file__).parent
import glob
files = sorted(glob.glob(str(root/'chapters/ch0[1-6]-*.md')))
files = [f for f in files if 'v1' not in f]
md = '\n\n#pagebreak()\n\n'.join(pathlib.Path(f).read_text() for f in files)

def math(s):
    s = s.replace(r'\infty',' infinity ').replace(r'\pmod', ' mod ')
    s = s.replace(r'\frac{1}{2\pi\sqrt{LC}}', '1/(2 pi sqrt(L C))')
    s = re.sub(r'\\text\{\s*([^{}]*)\}', r'"\1"', s)
    s = s.replace(r'\mathrm{d}', 'd')
    s = s.replace('LC','L C').replace('RC','R C')

    s = re.sub(r'\\overline', '', s)
    s = re.sub(r'\\tag\{[^{}]+\}', '', s)
    for w in ['angle','arctan','ln','zeta','omega','alpha','beta','epsilon','parallel','exp','sin','cos','tan','max','min','theta','lambda','gamma','delta','tau','rho','eta','kappa','nu','xi','psi','chi','Omega','Gamma','Sigma','Pi','Phi','Psi','Lambda','Theta','partial','nabla','mod','gcd','det','lim','sup','inf','arg','deg','dim','ker','Pr','hom','sum','prod']:
        s = s.replace('\\'+w, ' '+w+' ')
    for a,b in [(r'\left',''),(r'\right',''),(r'\to','→'),(r'\gg','≫'),(r'\ll','≪'),(r'\iff','<=>'),(r'\qquad',' '),(r'\displaystyle',''),(r'\limits',''),(r'\;',' '),(r'\:',' '),(r'\!','')]:
        s = s.replace(a,b)
    s = re.sub(r'\\frac\{((?:[^{}]|\{[^{}]*\})*)\}\{((?:[^{}]|\{[^{}]*\})*)\}', r'(\1)/(\2)', s)
    s = re.sub(r'\\frac\{((?:[^{}]|\{[^{}]*\})*)\}\{((?:[^{}]|\{[^{}]*\})*)\}', r'(\1)/(\2)', s)
    s = re.sub(r'\\frac\{((?:[^{}]|\{[^{}]*\})*)\}\{((?:[^{}]|\{[^{}]*\})*)\}', r'(\1)/(\2)', s)
    s = re.sub(r'\\sqrt\{([^{}]+)\}', r'sqrt(\1)', s)
    for a,b in [(r'\times',' times '),(r'\approx',' approx '),(r'\pm',' plus.minus '),
                (r'\Delta',' Delta '),(r'\phi',' phi '),(r'\int',' integral '),
                (r'\log',' log '),(r'\cdot',' dot '),(r'\pi',' pi '),(r'\%','%'),
                (r'\,',' '),(r'\mathcal{L}','L'),(r'\sigma',' sigma '),(r'\mu',' mu '),(r'\quad',' '),(r'\implies',' => '),(r'\big',''),(r'\le',' <= '),(r'\ge',' >= '),(r'\propto',' prop '),(r'\infty',' infinity '),(r'\pmod',' mod '),(r'\sim',' tilde '),(r'^\circ',' degree '),(r'\div',' div '),('dt','d t'),('dv','d v'),('dx','d x'),('dy','d y'),('df','d f'),('dq','d q')]:
        s = s.replace(a,b)
    s = re.sub(r'_\{([^{}]+)\}', r'_(\1)', s)
    s = re.sub(r'\^\{([^{}]+)\}', r'^(\1)', s)
    s = s.replace('"}','"').replace('{','').replace('}','')
    for _ in range(3):
        s = re.sub(r'([a-z])([A-Z])', r'\1 \2', s)
        s = re.sub(r'([A-Z])([A-Z][a-z])', r'\1 \2', s)
        s = re.sub(r'([0-9])([A-Za-z])', r'\1 \2', s)
        s = re.sub(r'([A-Z])([A-Z])', r'\1 \2', s)
    s = re.sub(r'_\(([^()]*[a-zA-Z][a-zA-Z0-9]+[^()]*)\)', lambda m: '_"'+m.group(1).replace('"','')+'"', s)
    s = re.sub(r'\\[a-zA-Z]+', ' ', s)
    return s

out = []
for line in md.splitlines():
    line = line.lstrip('> ') if line.startswith('>') else line
    line = line.strip()
    if line.startswith('@FIG'):
        n = line[4:].strip().strip('`')
        names = {'1':'fig1-comb','2':'fig2-drift','3':'fig3-pll','4':'fig4-noise',
                 '5':'fig5-pfd','6':'fig6-bode','7':'fig7-ripple','8':'fig8-leeson',
                 '9':'fig9-fracn','10':'fig10-dco','11':'fig11-injection'}
        caps = {'1':'谐波倍频的杂散梳齿','2':'自由振荡器漂移与 Wi-Fi 频段',
                '3':'锁相环框图','4':'相位噪声与环路带宽分工（示意）',
                '5':'PFD 时序：相位差变成脉冲宽度','6':'串联零点的波特图',
                '7':'并联小电容抑制纹波','8':'相位噪声的三个区域（示意）',
                '9':'小数分频平均','10':'DCO 阶梯调频（示意）','11':'注入锁定范围（示意）'}
        out.append(f'#figure(image("figs/{names[n]}.svg", width: 92%), caption: [{caps[n]}])')
        continue
    if line.startswith('$$') and line.endswith('$$'):
        out.append('$ ' + math(line[2:-2]) + ' $'); continue
    line = re.sub(r'\$([^$]+)\$', lambda m: '$'+math(m.group(1))+'$', line)
    line = re.sub(r'\*\*([^*]+)\*\*', r'*\1*', line)
    if line.startswith('* '): line = '- ' + line[2:]
    if line.startswith('# '): line = '= ' + line[2:]
    elif line.startswith('## '): line = '== ' + line[3:]
    elif line.startswith('#### '): line = '==== ' + line[5:]
    elif line.startswith('### '): line = '=== ' + line[4:]
    line = line.replace('[','\\[').replace(']','\\]').replace('`','').replace('#','\\#').replace('^','\\^').replace('@','\@').replace('<','\u003c').replace('>','\u003e') if not line.startswith(('=','#')) else line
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
#align(center)[
  #v(6cm)
  #text(size: 30pt, weight: "bold")[锁相环：从晶振到前沿]
  #v(0.6cm)
  #text(size: 14pt, fill: rgb("#78716c"))[SiliconPath 教材 · PLL 卷（草稿，未经人工终审）]
  #v(1cm)
  #text(size: 11pt)[问题驱动 · 例题嵌入 · 图文并茂 · 梯度练习]
]
#pagebreak()
#outline(title: [目录], depth: 2)
#pagebreak()
'''
src = template + '\n'.join(out)
(root/'book.typ').write_text(src)
typst.compile(str(root/'book.typ'), output=str(root/'siliconpath-pll-book.pdf'))
print('pdf done')
