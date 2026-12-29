#set page(
  paper: "a4",
  margin: (x: 2.75cm, top: 2.65cm, bottom: 2.65cm),
  header-ascent: 34%,
  footer-descent: 34%,
  header: context {
    if counter(page).get().first() > 2 [
      #set text(size: 8.5pt, fill: rgb("#78716c"))
      SiliconPath 教材 · 卷一 模拟集成电路基础
      #h(1fr)
      从器件物理到核心模块与版图签核
      #v(-3pt)
      #line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))
    ]
  },
  footer: context {
    let p = counter(page).get().first()
    if p > 1 [
      #align(center)[#text(size: 9pt, fill: rgb("#78716c"))[— #p —]]
    ]
  }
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
#show outline.entry.where(level: 1): it => {
  v(0.75em, weak: true)
  strong(it)
}

#align(center)[
  #v(5.2cm)
  #box(fill: rgb("#fff7ed"), stroke: 0.6pt + rgb("#fdba74"), inset: (x: 12pt, y: 5pt), radius: 99pt)[
    #text(size: 10pt, fill: rgb("#c2410c"), weight: "bold", tracking: 0.8pt)[SILICONPATH TEXTBOOK · VOLUME I]
  ]
  #v(0.9cm)
  #text(size: 27pt, weight: "bold", fill: rgb("#0f172a"))[模拟集成电路基础]
  #v(0.65cm)
  #text(size: 13.5pt, fill: rgb("#57534e"))[从 MOS 器件物理到核心模块与版图签核 · 全 5 章]
  #v(1.4cm)
  #line(length: 36%, stroke: 1pt + rgb("#c2410c"))
  #v(0.9cm)
  #text(size: 10.5pt, fill: rgb("#78716c"))[问题驱动 · 物理直觉 · 慢镜头推导 · 例题精讲 · 梯度练习]
]
#pagebreak()
#outline(title: [目录], depth: 2, indent: 1.2em)
#pagebreak()
= 第 1 章 从一根 MOS 管到单级放大器与电流镜


#context [#metadata((id: "analog.landscape", vol: "vol1", volume: "卷一 模拟基础", chapter: "第 1 章 从一根 MOS 管到单级放大器与电流镜", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "analog.mos-physics-biasing", vol: "vol1", volume: "卷一 模拟基础", chapter: "第 1 章 从一根 MOS 管到单级放大器与电流镜", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.landscape")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.landscape ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/analog.mos-physics-biasing")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.mos-physics-biasing ↗]]]]
一颗 MEMS 麦克风在安静房间里输出的电信号，幅值往往只有 $1 "mV"$；一根蓝牙天线接到的远端射频电压，甚至只有几十微伏。而芯片里的模数转换器（ADC）满摆幅却是 $1 "V"$——如果直接把微弱信号扔进数字化链路，它会连量化器的半格刻度（LSB）都掀不动，彻底淹没在底噪里。

模拟集成电路（Analog IC）的使命，就是在噪声、功耗、速度、线性度和有限电源电压（如 $V_( "DD" ) = 1.2 "V"$）构成的六角形约束里，把信号*干净地放大、稳定地偏置、精确地传递*。在真正搭出运算放大器、Bandgap 基准和锁相环之前，我们只需要吃透一块最基础的乐高积木：*一根工作在饱和区的 MOS 晶体管*。

== 1.1 问题先于公式：怎样让电压“控制”电流？

如果把电路比作一套水利系统，电阻就像一段固定粗细的水管，电压和电流被死死锁在欧姆定律 $I = V \/ R$ 上，谁也无法放大谁。我们需要的是一个*阀门*：手指轻轻扭动旋钮（输入小电压 $Delta V_( "GS" )$），就能调度主管道里强劲的水流（输出大电流 $Delta I_D$）。

这就是 MOSFET 的本质——一个压控电流源。栅源电压 $V_( "GS" )$ 决定沟道开得多宽，漏源电压 $V_( "DS" )$ 决定水流被推得多急。为全章定量讨论方便，我们约定一组*教学用长沟道参考工艺参数*（明确标注：以下为帮助建立物理直觉的平方律示意模型，而非先进工艺实测或 BSIM 仿真数据）：

- 电源电压 $V_( "DD" ) = 1.2 "V"$，阈值电压 $V_( "th" ) = 0.40 "V"$，工作温度 $T = 300 "K"$；
- 跨导工艺常数 $mu _n C_( "ox" ) = 200 "μA/V" ^2$，在沟长 $L = 0.25 "μm"$ 下沟长调制系数 $lambda = 0.10 "V" ^(-1)$。

记过驱动电压 $V_( "ov" ) = V_( "GS" ) - V_( "th" )$。根据漏源电压 $V_( "DS" )$ 的高低，NMOS 有三个截然不同的工作区：

1. *截止区（$V_( "GS" ) < V_( "th" )$）*：理想模型认为 $I_D = 0$。但真实硅片存在亚阈值指数漏电（室温约每降低 $60 "–" 90 "mV"$ 下降十倍），超低功耗芯片甚至专门把管子偏置在这一区（弱反型）榨取最高电流效率。
2. *线性区 / 三极管区（$V_( "DS" ) < V_( "ov" )$）*：沟道从源到漏全程导通，MOS 管表现得像一只压控电阻：
$ I_D = mu _n C_( "ox" ) frac(W, L) ( V_( "ov" ) V_( "DS" ) - frac(V_( "DS" )^2, 2) ) $
3. *饱和区（$V_( "DS" ) >= V_( "ov" )$）*：漏端发生夹断，电流几乎不再随 $V_( "DS" )$ 大幅变化，只听命于 $V_( "GS" )$。计入沟长调制效应（有效沟长随 $V_( "DS" )$ 略微缩短）：
$ I_D = frac(1, 2) mu _n C_( "ox" ) frac(W, L) V_( "ov" )^2 (1 + lambda V_( "DS" )) $

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_1-mos-iv.svg", width: 98%),
    caption: [NMOS 输出特性曲线与工作区划分（长沟道模型）]
  )
]


如图 1 所示，抛物线 $V_( "DS" ) = V_( "ov" )$ 把平面一分为二。左侧斜坡陡峭，电流受 $V_( "DS" )$ 牵制，适合做模拟开关；右侧曲线几乎水平，才是*放大器的黄金工作区*。在工程设计里，为抵抗工艺、电压与温度（PVT）波动，我们通常要求留出 $V_( "DS" ) - V_( "ov" ) >= 50 "–" 80 "mV"$ 的饱和裕量。

=== 小信号模型：一根管子的“增益天花板”

我们在某个安静的直流偏置点 $Q$ 附近施加微小扰动 $v_( "gs" )$ 和 $v_( "ds" )$，把曲线局部当成直线（泰勒一阶展开），得到两个最核心的小信号参数：

- *跨导 $g_m$*：把输入电压变化翻译成输出电流变化的能力：
$ g_m = frac( partial I_D, partial V_( "GS" )) = frac(2 I_D, V_( "ov" )) = sqrt(2 mu _n C_( "ox" ) frac(W, L) I_D) $
- *小信号输出电阻 $r_o$*：饱和区曲线并不绝对水平，其微弱斜率的倒数即为有限内阻：
$ r_o = ( frac( partial I_D, partial V_( "DS" )) )^(-1) approx frac(1, lambda I_D) $

把这两项相乘，就得到了单管在理想无穷大负载下所能挤出的最大电压增益——*本征增益（Intrinsic Gain）*：

$ g_m r_o approx frac(2, lambda V_( "ov" )) $

这个简洁的公式揭示了一个深刻折中：在固定工艺 $lambda$ 下，*想提高单管增益就必须压低 $V_( "ov" )$（或加长沟道 $L$ 以减小 $lambda$）*，而压低 $V_( "ov" )$ 往往意味着管子面积暴增、工作频率下降。

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *钓鱼时刻：检查饱和区，到底看 $V_( "DS" ) > V_( "GS" )$ 还是 $V_( "DS" ) >= V_( "ov" )$？*]

新手最常犯的错误是要求“漏极电压必须高于栅极电压”才算饱和。错！判断条件是 $V_( "DS" ) >= V_( "GS" ) - V_( "th" ) = V_( "ov" )$。在 $V_( "DD" ) = 1.2 "V"$ 的低压设计里，栅压比漏压高出一个阈值 $V_( "th" )$（$0.4 "V"$）依然稳稳饱和；白白浪费这 $0.4 "V"$，你的电路就根本叠不下第二层管子！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.2 共源放大器（CS）：把电流变回电压
#context [#metadata((id: "analog.single-stage-amplifiers", vol: "vol1", volume: "卷一 模拟基础", chapter: "1.2 共源放大器（CS）：把电流变回电压", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.single-stage-amplifiers")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.single-stage-amplifiers ↗]]]]

单靠 MOSFET 本身只能输出电流 $i_d = g_m v_( "gs" )$。想获得电压增益，最直觉的办法是在漏极与电源 $V_( "DD" )$ 之间串接一只负载电阻 $R_D$——这就是*共源放大器（Common-Source, CS）*。源极接地，输入接栅极，输出从漏极取出。

输入电压 $v_( "in" )$ 稍微升高，电流 $i_d$ 增加，电阻 $R_D$ 上的压降 $i_d R_D$ 随之增大，于是输出电压 $v_( "out" ) = V_( "DD" ) - I_D R_D$ *下降*——因此 CS 是反相放大器：

$ A_v = frac(v_( "out" ), v_( "in" )) = -g_m (R_D || r_o) $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.1 · 电阻负载 vs 有源负载的摆幅死锁]]

使用本章教学参考工艺，把 $M_1$ 偏置在 $I_D = 200 "μA"$、$V_( "ov" ) = 0.20 "V"$（$V_( "GS" ) = 0.60 "V"$）。(a) 求所需的宽长比 $W\/L$、跨导 $g_m$、输出电阻 $r_o$ 与本征增益 $g_m r_o$；(b) 若接电阻负载 $R_D = 3.0 "kΩ"$，求静态输出电压 $V_( "OUT,dc" )$ 与小信号增益；(c) 若改用输出电阻同样为 $r_(o,p) = 50.0 "kΩ"$ 的 PMOS 有源电流源负载，增益能提升多少？

*解：*

(a) 由平方律饱和公式反解尺寸与小信号参数：

$ frac(W, L) = frac(2 I_D, mu _n C_( "ox" ) V_( "ov" )^2) = frac(400 "μA" , 200 "μA/V" ^2 times 0.04 "V" ^2) = 50 quad (W = 12.5 "μm" ) $

$ g_m = frac(2 I_D, V_( "ov" )) = 2.00 "mS" , wide r_o = frac(1, lambda I_D) = frac(1, 0.10 times 200 "μA" ) = 50.0 "kΩ" $

$ g_m r_o = 2.00 "mS" times 50.0 "kΩ" = 100 quad (40.0 "dB" ) $

(b) 接电阻 $R_D = 3.0 "kΩ"$ 时：

$ V_( "OUT,dc" ) = 1.2 "V" - 0.2 "mA" times 3.0 "kΩ" = 0.60 "V" $

此时 $V_( "DS" ) = 0.60 "V" >> V_( "ov" ) = 0.20 "V"$，饱和裕量高达 $400 "mV"$！小信号电压增益为：

$ A_(v, "res" ) = -2.00 "mS" times (3.0 "kΩ" || 50.0 "kΩ" ) = -2.00 times 2.83 = -5.66 "V/V" quad (15.1 "dB" ) $

(c) 换用匹配的有源电流源负载（$r_(o,p) = 50.0 "kΩ"$），交流等效负载瞬间跃升至 $r_o || r_(o,p) = 25.0 "kΩ"$：

$ A_(v, "act" ) = -2.00 "mS" times 25.0 "kΩ" = -50.0 "V/V" quad (34.0 "dB" ) $

*工程点评：* 为什么我们不直接把电阻 $R_D$ 换大到 $50 "kΩ"$ 去冲刺更高增益？算一笔账就明白了：$200 "μA" times 50 "kΩ" = 10 "V"$！在 $1.2 "V"$ 电源上，这只大电阻会把 $M_1$ 直接压进深线性区甚至彻底截止。*电阻负载把“直流压降”和“交流斜率”死死绑在了一起，而 PMOS 有源负载则像一根近乎水平的负载线：直流只吃掉一个 $V_( "ov" )$（$0.2 "V"$），交流却给出 $50 "kΩ"$ 的高阻抗！* 这正是片上模拟电路几乎清一色采用有源负载的根本原因。
]


#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_2-cs-loadline.svg", width: 98%),
    caption: [共源放大器电路与电阻/有源负载线对比]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.3 源极退化与 Cascode：线性度与高增益的两板斧

=== 源极退化：牺牲一点增益，换回线性度与高内阻

基本 CS 放大器有一个软肋：当输入摆幅稍大时，$g_m$ 随 $V_( "GS" )$ 剧烈变化，输出波形会产生严重失真。一个极其优雅的补救办法是在源极与地之间插入一只小电阻 $R_S$——输入电压升高时，源极电位跟着抬高，反过来*抵消*一部分 $V_( "GS" )$ 增量。这就是局部串联-串联负反馈。

忽略体效应建立直觉，等效跨导 $G_m$ 与输出电阻 $R_( "out" )$ 分别变为：

$ G_m = frac(g_m, 1 + g_m R_S) , wide R_( "out" ) = r_o + R_S + g_m r_o R_S $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.2 · 给源极串一只 $500 Omega$ 电阻]]

在例题 1.1 的参考 NMOS（$g_m = 2.00 "mS" , r_o = 50.0 "kΩ"$）源极串联 $R_S = 500 Omega$。求反馈因子 $g_m R_S$、等效跨导 $G_m$ 与输出电阻 $R_( "out" )$。

*解：*

$ g_m R_S = 2.00 "mS" times 500 Omega = 1.00 $

$ G_m = frac(2.00 "mS" , 1 + 1.00) = 1.00 "mS" , wide R_( "out" ) = 50.0 "kΩ" + 0.5 "kΩ" + 100 times 0.5 "kΩ" = 100.5 "kΩ" $

*工程点评：* 注意这个美妙的对称性：$1 + g_m R_S = 2$ 把跨导压成一半，却同时把输出电阻*翻了一倍*！而且在 $R_S$ 上消耗的直流压降仅 $200 "μA" times 500 Omega = 0.10 "V"$。当电阻 $R_S >> 1\/g_m$ 时，跨导几乎退化成精确的 $G_m approx 1\/R_S$，不再畏惧硅片上晶体管漂移。
]


=== Cascode（共源共栅）：把 $R_S$ 换成另一根晶体管！

顺着上面的式子想下去：既然输出电阻能被 $g_m r_o$ 倍地放大，为什么不干脆把底下的小电阻 $R_S$ 换成*另一根 NMOS 管 $M_1$（输出电阻 $r_("o1")$）*，让上面再叠一根栅极接恒压偏置的 $M_2$？这就是模拟电路史上最经典的结构——*Cascode（共源共栅）*。

$M_2$ 像一面盾牌，死死托住 $M_1$ 的漏极电位，让 $M_1$ 几乎感受不到输出端 $v_( "out" )$ 的大幅摆动；从上往下看，等效输出电阻暴涨为：

$ R_( "out" ) = r_("o1") + r_("o2") + g_("m2") r_("o2") r_("o1") approx g_("m2") r_("o2") r_("o1") $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.3 · 一层 Cascode 能把增益拔高多少 dB？]]

若 Telescopic Cascode 的 $M_1$ 与 $M_2$ 参数完全相同（$g_m = 2.00 "mS" , r_o = 50.0 "kΩ"$），求 NMOS 支路输出电阻 $R_( "out,cas" )$；若顶部配同样阻抗的 PMOS Cascode 有源负载，求理论电压增益 $|A_v|$。

*解：*

$ R_( "out,cas" ) = 50 "kΩ" + 50 "kΩ" + 2.00 "mS" times (50 "kΩ" )^2 = 5.10 "MΩ" $

配匹配 PMOS Cascode 负载后，输出等效并联阻抗为 $R_( "out,cas" ) \/ 2 = 2.55 "MΩ"$，于是：

$ |A_(v, "cas" )| approx g_("m1") dot frac(R_( "out,cas" ), 2) = 2.00 "mS" times 2.55 "MΩ" = 5100 "V/V" quad (74.2 "dB" ) $

*工程点评：* 相比单管有源负载的 $34.0 "dB"$，只多叠了一层管子，增益就暴增 *$40.2 "dB"$（100 倍）*！但天下没有免费的午餐：如图 3(c) 所示，上下两对 Cascode 共吃掉 $4 V_( "ov" ) = 0.80 "V"$，在 $1.2 "V"$ 电源里留给输出摆幅的窗口被猛砍到仅剩 $0.40 "V"$。当先进工艺 $V_( "DD" )$ 降到 $0.8 "V"$ 以下时，传统套筒式结构几乎喘不过气，设计师不得不转向折叠式 Cascode 或两级放大器。
]


#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_3-cs-degen-cascode.svg", width: 98%),
    caption: [源极退化与Cascode（共源共栅）结构及 1.2 V 裕量分配]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.4 共栅极与 Source Follower：三大单级拓扑全家福

MOS 管有栅、源、漏三个信号端。轮流把其中一端交流接地，我们就得到了单级放大的完整家族：

- *共栅放大器（CG）*：栅极接直流偏置（交流地），信号从*源极*灌入、从漏极流出。它输入阻抗很低（约 $1\/g_m$），天然适合做高速电流缓冲器或射频低噪声放大器的 $50 Omega$ 阻抗匹配端，而且因为栅极静止，几乎消除了讨厌的 Miller 电容倍增效应。
- *Source Follower（SF / 共漏 CD）*：漏极接电源（交流地），信号从栅极进、从*源极*出。它电压增益略低于 $1$，却拥有无穷大直流输入阻抗和极低的输出阻抗（约 $1\/g_m$），是驱动大电容负载或片外引脚的绝佳“缓冲垫”。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_4-three-topologies.svg", width: 98%),
    caption: [三大单级放大拓扑对比：共源 / 共栅 / Source Follower]
  )
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.4 · 为什么 Source Follower 的增益总是到不了 $1.00$？]]

用我们的参考 NMOS（$g_m = 2.00 "mS" , r_o = 50.0 "kΩ"$）搭一只 Source Follower，设衬底体效应比例 $chi = g_("mb") \/ g_m = 0.20$。求空载电压增益、输出电阻 $R_( "out,sf" )$ 以及接入 $R_L = 5.0 "kΩ"$ 负载后的实际增益。

*解：*

由于源极电压随信号上下浮动，而衬底电位固定在 GND，$V_( "SB" )$ 变化会通过体效应反向调节阈值电压 $V_( "th" )$，相当于多了一个并联跨导 $g_("mb")$：

$ A_(v, "nl" ) = frac(g_m, g_m + g_("mb")) = frac(1, 1 + chi ) = frac(1, 1.20) = 0.833 $

$ R_( "out,sf" ) = frac(1, g_m (1 + chi ) + 1\/r_o) = frac(1, 2.40 "mS" + 0.02 "mS" ) = 413.2 Omega $

接入负载 $R_L = 5.0 "kΩ"$ 后，相当于再做一次分压（等效并联负载 $R_L || r_o = 4.545 "kΩ"$）：

$ A_(v, "load" ) = frac(g_m (R_L || r_o), 1 + g_m (1 + chi )(R_L || r_o)) = frac(9.09, 1 + 10.91) = 0.763 $

*工程点评：* 哪怕完全空载，体效应也会把 NMOS Source Follower 的增益钉死在 $0.83$ 左右，而且随着输入共模上升，非线性阈值变化还会悄悄注入二次谐波失真。若工艺提供深 N 阱（Deep N-Well）或使用独立 N 阱 PMOS Source Follower，把源极与体端短接即可根治体效应。
]


下面用一张总表把四种核心单级拓扑收拢在一处，方便随时速查：

#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto, auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*拓扑*], [*输入 / 输出端*], [*输入阻抗 $R_( "in" )$*], [*输出阻抗 $R_( "out" )$*], [*增益量级与极性*], [*核心应用场景*],
      [共源（CS）], [G / D], [高（$infinity$）], [$R_D || r_o$], [高，反相], [主力电压增益级],
      [退化共源], [G / D], [高（$infinity$）], [$r_o + (1+g_m r_o)R_S$], [中，反相（高线性）], [低失真跨导放大],
      [共源共栅], [G / D], [高（$infinity$）], [$approx g_m r_o^2$], [极高，反相], [高增益 OTA、电流源],
      [共栅（CG）], [S / D], [低（$approx 1\/g_m$）], [高（$approx g_m r_o R_S$）], [中/高，同相], [电流缓冲 / RF 匹配],
      [源随（SF）], [G / S], [高（$infinity$）], [低（$approx 1\/g_m$）], [$< 1$，同相], [电压缓冲 / 电平移位],
    )
  )
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.5 电流镜与偏置网络：怎么精准“复印”电流？
#context [#metadata((id: "analog.current-mirrors", vol: "vol1", volume: "卷一 模拟基础", chapter: "1.5 电流镜与偏置网络：怎么精准“复印”电流？", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.current-mirrors")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.current-mirrors ↗]]]]

放大器离不开精准的偏置电流 $I_D$。如果给芯片里几百个晶体管各配一只独立电阻去分压定流，既占面积又会随电源电压剧烈漂移。聪明的做法是*集中生产一份黄金基准电流 $I_( "REF" )$*，让它流进一只漏栅短接的二极管连接管 $M_1$——$M_1$ 会自动“自洽”出一个恰好维持该电流的栅压 $V_( "GS" )$；再把这根栅压总线连到任意多只尺寸按比例排布的 $M_2, M_3, dots$ 上，就能把电流干净地复印到全芯片各处。

然而实际“复印件”和“原件”之间存在两类误差：

1. *系统性沟长调制误差（CLM）*：$M_1$ 的漏压被强行锁在 $V_( "DS1" ) = V_( "GS" )$，但 $M_2$ 的漏极却连着后面的工作电路，$V_( "DS2" )$ 可能高出一大截：
$ frac(I_( "OUT" ), I_( "REF" )) = frac((W\/L)_2, (W\/L)_1) dot frac(1 + lambda V_( "DS2" ), 1 + lambda V_( "DS1" )) $
2. *随机失配（Pelgrom 定律）*：硅片上掺杂原子数和氧化层厚度的微观起伏，会让完全相同版图的两根管子产生阈值电压随机偏差：
$ sigma (V_( "th" )) = frac(A_("VT"), sqrt(W L) ) , wide sigma ( frac( Delta I, I) ) approx frac(g_m, I_D) sigma (V_( "th" )) $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.5 · 算清基本电流镜 vs Cascode 的“复印精度账”]]

设 $1:1$ 电流镜两管尺寸均为 $W = 12.5 "μm" , L = 0.25 "μm"$，$I_( "REF" ) = 200 "μA"$，$V_( "ov" ) = 0.20 "V"$，$V_( "th" ) = 0.40 "V"$，$lambda = 0.10 "V" ^(-1)$，且 Pelgrom 失配系数 $A_("VT") = 4 "mV" dot "μm"$（教学示意值）。当 $V_( "DS2" ) = 1.00 "V"$ 而 $V_( "DS1" ) = V_( "GS" ) = 0.60 "V"$ 时，求：(a) 基本电流镜的 CLM 误差；(b) 改用 Cascode 电流镜（$R_( "out" ) = 5.10 "MΩ"$）后的误差；(c) 单管随机阈值失配导致的电流标准差。

*解：*

(a) 基本电流镜的相对电流误差为：

$ frac(I_( "OUT" ) - I_( "REF" ), I_( "REF" )) = frac(1 + 0.10 times 1.00, 1 + 0.10 times 0.60) - 1 = frac(1.10, 1.06) - 1 = +3.77% quad (+7.5 "μA" ) $

(b) 加上 Cascode 屏蔽管后，$0.40 "V"$ 的漏压跃迁仅造成：

$ frac( Delta I_( "OUT" ), I_( "REF" )) = frac(0.40 "V" , 5.10 "MΩ" times 200 "μA" ) = +0.039% $

误差被狠狠压低了将近 *$100$ 倍*！同时，若采用宽摆幅（Sooch / Low-Voltage）Cascode 偏置，只需把屏蔽管栅压定在 $V_b approx V_( "th" ) + 2 V_( "ov" )$，输出端最低顺从电压就能压到 $2 V_( "ov" ) = 0.40 "V"$，而不必白白损失一个 $V_( "th" )$。

(c) 随机失配方面，栅极面积 $W L = 12.5 times 0.25 = 3.125 "μm" ^2$：

$ sigma (V_( "th" )) = frac(4 "mV" dot "μm" , sqrt(3.125 "μm" ^2) ) = 2.26 "mV" $

在 $g_m \/ I_D = 2 \/ V_( "ov" ) = 10 "V" ^(-1)$ 下，电流相对标准差为：

$ sigma ( frac( Delta I, I) ) = 10 "V" ^(-1) times 2.26 "mV" = 2.26% $

*工程点评：* 看到这里你就会明白一个反直觉的实战秘诀：*放大器输入对喜欢高 $g_m \/ I_D$（省电、高增益），而电流镜恰恰喜欢低 $g_m \/ I_D$（大 $V_( "ov" )$）和更长的沟道 $L$*——因为大 $V_( "ov" )$ 直接把相同的阈值失配翻译成更小的相对电流误差！同时，要做出 $1:8$ 电流镜，必须摆放 $8$ 个完全相同的单元管并联，切忌只把单个管的宽度拉宽 $8$ 倍。
]


#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_5-current-mirror.svg", width: 98%),
    caption: [基本电流镜与宽摆幅 Cascode Current Mirror精度对比]
  )
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.6 超越平方律：gm/ID 方法学与噪声效率
#context [#metadata((id: "analog.gmid-methodology", vol: "vol1", volume: "卷一 模拟基础", chapter: "1.6 超越平方律：gm/ID 方法学与噪声效率", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.gmid-methodology")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.gmid-methodology ↗]]]]

前面我们一直用平方律公式培养物理直觉。但到了 28 nm、7 nm 甚至 FinFET 时代，速度饱和、DIBL 和短沟道效应会把公式里的常数扭曲得面目全非。工业界真正依赖的武器是 *gm/ID 设计方法学*：与其猜一个 $W\/L$ 去套失效的公式，不如先在仿真器里把单管按沟长 $L$ 扫一遍，画出一组无量纲查找表——以*跨导效率 gm/ID* 为横轴，直接读出：

1. 本征增益 $g_m r_o$（越往弱反型越高）；
2. 本征速度 $f_T approx g_m \/ (2 pi C_( "gg" ))$（越往强反型越快）；
3. 归一化电流密度 $I_D \/ W$（决定所需晶体管宽度）。

Sizing 过程从此变成无需反复试错的两步除法：由噪声或带宽目标敲定 $g_m$，选好 gm/ID，立刻算出 $I_D = g_m div (g_m \/ I_D)$ 和 $W = I_D div (I_D \/ W)$！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_6-gmid-tradeoff.svg", width: 98%),
    caption: [gm/Id 方法学：本征增益与特征频率权衡]
  )
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.6 · 同样的热噪声底，怎样白省 $44%$ 静态功耗？]]

室温 $T = 300 "K"$（$k T approx 4.142 times 10^(-21) "J"$），参考长沟道噪声系数 $gamma = 2\/3$。设某放大器要求输入折算热噪声电压谱密度达到 $v_(n, "in" ) = sqrt(4 k T gamma \/ g_m) approx 2.35 "nV" \/ sqrt( "Hz" )$（对应 $g_m = 2.00 "mS"$）。比较在强反型（$g_m\/I_D = 10 "V" ^(-1)$）与中反型（$g_m\/I_D = 18 "V" ^(-1)$）下的所需偏置电流与功耗变化。

*解：*

先复核 $g_m = 2.00 "mS"$ 下的输入折算热噪声：

$ v_(n, "in" ) = sqrt( frac(4 times 4.142 times 10^(-21) times (2\/3), 2.00 times 10^(-3)) ) = 2.35 "nV" \/ sqrt( "Hz" ) $

保持 $g_m = 2.00 "mS"$ 不变，切换工作区：
- 强反型（$g_m\/I_D = 10 "V" ^(-1)$）：$I_D = 2.00 "mS" \/ 10 = 200.0 "μA"$（$1.2 "V"$ 下耗电 $240 "μW"$）；
- 中反型（$g_m\/I_D = 18 "V" ^(-1)$）：$I_D = 2.00 "mS" \/ 18 = 111.1 "μA"$（耗电 $133.3 "μW"$）。

*静态功耗骤降 $(200.0 - 111.1)\/200.0 = 44.4%$！*

*工程点评：* 代价是什么？查图 6 可知，向右迈入中反型甚至弱反型时，电流密度 $I_D \/ W$ 骤降，管子宽度 $W$ 和栅电容 $C_( "gg" )$ 必然成倍膨胀，特征频率 $f_T$ 随之下坠。因此低频传感器/生物电前端爱用 $g_m\/I_D = 18 "–" 25 "V" ^(-1)$ 极致省电，射频高速放大器偏爱 $6 "–" 10 "V" ^(-1)$ 追逐速度，而绝大多数通用模拟模块则稳稳停在 *$10 "–" 15 "V" ^(-1)$ 的中反型甜点区*。
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *钓鱼时刻：把所有管子都推进弱反型（$g_m\/I_D > 20$）是不是最优解？*]

绝对不是！弱反型只适合作为“把电压变成电流”的*输入放大管*；电流镜和有源负载偏偏相反——它们的噪声贡献与自身 $g_m$ 成正比，失配也与 $g_m\/I_D$ 成正比。把负载管推进弱反型，只会让输出噪声和失配同时雪崩！
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.7 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.1]] #h(5pt) *（直觉：饱和裕量）* 在 $V_( "DD" ) = 1.2 "V"$ 的共源放大器里，若 $V_( "th" ) = 0.40 "V"$、$V_( "GS" ) = 0.60 "V"$，而漏极直流电压为 $V_( "DS" ) = 0.35 "V"$，该管子是否工作在饱和区？它离退出饱和还有多少裕量？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.2]] #h(5pt) *（直觉：电阻负载的局限）* 请用一句话解释，为什么我们在片上很少用一只很大的无源多晶硅电阻直接充当高增益放大器的负载？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.3]] #h(5pt) *（直觉：电流镜选型）* 同样是 $1.2 "V"$ 工艺，为什么输入放大对通常选较大的 $g_m\/I_D$（如 $15 "V" ^(-1)$），而给它提供尾电流的电流镜却往往选较小的 $g_m\/I_D$（如 $8 "V" ^(-1)$）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.4]] #h(5pt) *（数值计算：电流翻倍缩放）* 在长沟道平方律模型下，保持晶体管宽长比 $W\/L$ 不变，将漏极偏置电流 $I_D$ 提高到原来的 $2$ 倍。求过驱动电压 $V_( "ov" )$、跨导 $g_m$、输出电阻 $r_o$ 和本征增益 $g_m r_o$ 各自变为原来的多少倍？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.5]] #h(5pt) *（数值计算：失配面积预算）* 某 $1:1$ 电流镜在 $W = 12.5 "μm" , L = 0.25 "μm"$ 下测得（教学模型）电流失配标准差 $sigma ( Delta I \/ I) = 2.26%$。若保持 $g_m \/ I_D$ 与宽长比 $W\/L$ 比例不变，为了将 $sigma ( Delta I \/ I)$ 压缩到 $1.13%$，需要把晶体管宽度 $W$ 和沟长 $L$ 各自放大到原来的多少倍？总面积变成原来的几倍？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.6]] #h(5pt) *（排障分析：低增益与失调）* 某位同学搭建了一只 $1:4$ 的 Cascode 电流镜并仿真其输出曲线，却发现：(a) 当 $V_( "OUT" ) = 0.5 "V"$ 时输出电流陡降到目标值的 $70%$；(b) 把 $M_2$ 直接画成一个单管宽为 $M_1$ 四倍的矩形版图后，流片抽检发现镜像比长期偏离 $1:4$ 达 $6%$。请分别定位两个问题的根因并给出修正方案。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.1]] #h(5pt) 工作在饱和区。判断基准是 $V_( "ov" ) = V_( "GS" ) - V_( "th" ) = 0.20 "V"$（不是 $V_( "GS" ) = 0.60 "V"$），当前 $V_( "DS" ) - V_( "ov" ) = 0.35 - 0.20 = 0.15 "V"$（$150 "mV"$ 裕量，满足 $50 "–" 80 "mV"$ 安全线）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.2]] #h(5pt) 因为电阻负载把直流压降 $I_D R_D$ 和交流增益阻抗 $R_D$ 强绑定在一起，低压电源（$1.2 "V"$）根本承受不了高增益大电阻所需的数伏直流压降。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.3]] #h(5pt) 输入对追求高跨导效率（省电、低热噪声、高本征增益）；电流镜的电流失配 $sigma ( Delta I\/I) approx (g_m\/I_D) sigma (V_( "th" ))$ 且作为有源负载时的热噪声贡献正比于自身 $g_m$，故小 $g_m\/I_D$（大 $V_( "ov" )$）反而能同时压低失配与噪声。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.4]] #h(5pt) $V_( "ov" ) prop sqrt(I_D) => sqrt(2)$ 倍；$g_m prop sqrt(I_D) => sqrt(2)$ 倍；$r_o prop 1\/I_D => 1\/2$ 倍；$g_m r_o => 1\/ sqrt(2) approx 0.707$ 倍。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.5]] #h(5pt) 根据 Pelgrom 定律 $sigma prop 1\/ sqrt(W L)$，想把失配减半必须将总面积 $W L$ 扩大到原来的 $4$ 倍；保持 $W\/L$ 不变，即把 $W$ 与 $L$ 各自放大到原来的 $2$ 倍（$W = 25 "μm" , L = 0.50 "μm"$）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.6]] #h(5pt) (a) 普通（非宽摆幅）Cascode 偏置电压 $V_b = V_( "th" ) + 2 V_( "ov" )$ 偏高或底管进入线性区，输出最低顺从电压超过 $0.5 "V"$；改用宽摆幅（Sooch）Cascode 偏置（使 $V_( "DS1" ) approx V_( "ov" )$），并核查每管 $V_( "DS" ) - V_( "dsat" ) >= 50 "mV"$。(b) 非单元管缩放引入刻蚀边缘效应、STI 应力与梯度失配；应拆分为 $4$ 个完全相同的单元管并联，采用共质心/插指排布、一致栅极方向并加外围哑管（Dummy）。]



#pagebreak()

= 第 2 章 差分对与噪声：拒绝共模，听见微伏
#context [#metadata((id: "analog.differential-pairs", vol: "vol1", volume: "卷一 模拟基础", chapter: "第 2 章 差分对与噪声：拒绝共模，听见微伏", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.differential-pairs")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.differential-pairs ↗]]]]

在第 1 章中，我们研究了单管共源极放大器。它的拓扑结构简洁明了：一个输入栅极，一个漏极负载电阻，一个接地的源极。如果在纸面上分析，只要给出足够大的负载电阻 $R_D$ 和跨导 $g_m$，就能获得看似令人满意的电压增益。

然而，一旦将单端共源极电路置于真实的片上系统（SoC）中，工程师就会遭遇当头一棒。现实环境中的“地”绝非绝对静止的零电位参考面，电源线也充斥着高频纹波。当你试图用单端电路去放大一段来自传感器或天线的前端微伏级信号时，微弱的有用信号瞬间就会被淹没在数毫伏的电源纹波与衬底噪声之中。单端架构的脆弱性，倒逼我们改变模拟信号的表征形式与放大拓扑。

== 2.1 为什么单端放大不够：共模干扰

考察一个工作在 $V_("DD")=1.2 "V"$ 下的典型单端共源极放大器。其输出节点电压表达式为：

$ V_("OUT") = V_("DD") - I_D R_D $

如果数字开关电路在电源线上诱发了幅度为 $20 "mV"$ 的高频噪声 $Delta v_("DD")$，这个扰动将毫无衰减地通过漏极负载电阻 $R_D$ 直接投射到输出端。对单端输出而言，电源抑制比（PSRR）极差，外界噪声与有用信号在同一个端口上直接叠加。

干扰不仅来自电源轨。在现代深亚微米互补金属氧化物半导体（CMOS）工艺中，成千上万个晶体管共享同一个导电衬底。数字逻辑门翻转时向衬底注入的瞬态电流，会导致局部衬底电位剧烈震荡。单管的体效应会调制阈值电压 $V_("th")$：

$ V_("th") = V_("th0") + gamma ( sqrt(2 Phi _F + V_("SB")) - sqrt(2 Phi _F) ) $

衬底电位波动改变了源-衬底电压 $V_("SB")$，进而引起阈值电压的动态漂移。对于单端晶体管而言，这等效于在栅极直接串联了一个不可控的噪声源。此外，芯片内部紧邻的高速走线通过寄生电容向信号线耦合串扰，其量级往往远超微弱的输入信号。

这些环境干扰存在一个关键物理特征：由于物理布局上的空间对称性或紧密相邻性，电源噪声、衬底扰动和邻近电磁串扰通常以几乎相等的幅度和相位，同时轰击电路的两个对称走线或节点。换言之，*环境干扰在绝大多数情况下表现为共模信号（Common-Mode Signal）*。

解决干扰的突破口在于重新定义信号的承载维度：我们不再依赖某单一节点相对于“大地”的绝对电位，而是利用两根导线之间的*相对电位差*来承载信息。定义两个输入节点的瞬时电压分别为 $v_("in1")$ 与 $v_("in2")$，则差模输入信号 $v_("id")$ 与共模输入信号 $v_("ic")$ 分别表述为：

$ v_("id") = v_("in1") - v_("in2") $

$ v_("ic") = frac(v_("in1") + v_("in2"), 2) $

反之，单端输入电压可写为共模基底与对称差模扰动的合成：

$ v_("in1") = v_("ic") + frac(v_("id"), 2) $

$ v_("in2") = v_("ic") - frac(v_("id"), 2) $

若放大器拥有完全对称的结构，使得共模干扰在两条支路上产生完全相同的响应，那么在测量两路输出之差 $v_("od") = v_("out1") - v_("out2")$ 时，共模噪声项就会在代数相减中彻底抵消。要实现这一构想，核心挑战在于：如何设计一个对输入共模电位“视而不见”，却对差模电位极其敏感的放大核心？答案就是引入尾电流源。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.2 差分对大信号：电流转向

构造差分对的第一步是将两个参数完全对称的输入管 $M_1$ 和 $M_2$ 的源极相连，并挂接一个提供恒定偏置的尾电流源 $I_("SS")$。

如果两个输入管的栅极施加完全相等的共模电压，即 $v_("in1") = v_("in2") = v_("ic")$，由于拓扑与器件完全对称，尾电流 $I_("SS")$ 被两管均匀平分：

$ I_("D1") = I_("D2") = frac(I_("SS"), 2) $

此时公共源极节点的直流电位被自适应地“垫高”到：

$ V_S = v_("ic") - V_("GS") = v_("ic") - (V_("th") + V_("ov")) $

其中 $V_("ov")$ 为单管在偏置电流 $I_("SS")\/2$ 下对应的过驱动电压。

现在观察共模电压变化时的物理过程：当输入共模电平 $v_("ic")$ 在一定范围内上下浮动时，只要尾电流源两端保持足够的压降使其工作在饱和区，节点电位 $V_S$ 就会像影子一样跟随 $v_("ic")$ 同步升降。两管的栅源电压 $V_("GS1")$ 和 $V_("GS2")$ 维持不变，每条支路的偏置电流依然死死锁定在 $I_("SS")\/2$。漏极输出电压 $V_("out1") = V_("DD") - frac(I_("SS"), 2) R_D$ 与 $V_("out2") = V_("DD") - frac(I_("SS"), 2) R_D$ 纹丝不动。尾电流源的引入，从根本上剥夺了输入共模电压控制漏极电流的权力。

当引入差模输入信号 $v_("id")$ 时，对称性被打破，电路进入*电流转向（Current Steering）*模式。

设定 $v_("in1")$ 相对 $v_("in2")$ 升高。$M_1$ 的栅极电位上升，试图抽取更多漏极电流。然而，两管源极紧绑在同一节点上，受到基尔霍夫电流定律的强制约束：

$ I_("D1") + I_("D2") = I_("SS") $

总电流的配额是恒定的。$M_1$ 想要扩张电流，唯一的途径就是从 $M_2$ 手中掠夺份额。随着 $v_("id") = v_("in1") - v_("in2")$ 持续增大，$I_("D1")$ 不断攀升，迫使公共源极节点电位 $V_S$ 被抬高，导致 $M_2$ 的栅源压差 $V_("GS2") = v_("in2") - V_S$ 被动压缩，使 $I_("D2")$ 相应萎缩。

当差模输入电压 $|v_("id")|$ 达到某一阈值时，$M_1$ 吞噬了尾电流源提供的全部电流，即 $I_("D1") = I_("SS")$；此时 $M_2$ 的 $V_("GS2")$ 被压缩至阈值电压 $V_("th")$ 以下，彻底关断，退出放大状态，$I_("D2") = 0$。在定性物理图像上，电流完全转向所需的差动输入电压差大约在数倍过驱动电压 $V_("ov")$ 的量级。一旦超过该范围，输出差动电压不再随输入增加而变化，差分对发生硬截割。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_7-diff-transfer.svg", width: 98%),
    caption: [差分对大信号电流转向特性]
  )
]


从大信号转移特性曲线 图 7 可以清晰看到：当 $v_("id") = 0$ 时，曲线斜率最大，系统呈现最高的跨导增益；随着 $|v_("id")|$ 增大，曲线逐渐弯曲并最终进入饱和平台区，这揭示了大信号输入下必然伴随的非线性失真。

将工作点锁定在 $v_("id")=0$ 附近的线性区，我们可以建立极具直觉美感的小信号分析方法：*差模半边电路（Half-Circuit）*。

当在两端施加反相对称的小信号时：

$ v_("in1") = + frac(v_("id"), 2) , quad v_("in2") = - frac(v_("id"), 2) $

$M_1$ 管漏极电流增加 $Delta i_D = g_m frac(v_("id"), 2)$，而 $M_2$ 管漏极电流必然减少相同的份额 $Delta i_D = -g_m frac(v_("id"), 2)$。流入公共源极节点的总交流小信号电流为：

$ i_(s,"total") = Delta i_("D1") + Delta i_("D2") = 0 $

既然流过公共源极节点的交流电流恒等于零，那么无论该节点对地连接的是理想恒流源还是带有寄生电容的实际电流源，该节点的小信号交流电位波动恒为零：

$ v_s = 0 $

这是一个关键的物理推论：在严格对称的纯差模驱动下，公共源极节点等效为*交流虚拟地（Virtual Ground）*。既然源极节点被交流接地锁定，左右两侧电路便完全解耦。我们可以将差分对直接劈开，只提取单边进行分析：输入为 $+v_("id")\/2$，源极直接接地，漏极挂接负载电阻 $R_D$。


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 2.1：差分对工作点与增益计算]]

电路工作在 $V_("DD")=1.2 "V"$，工艺参数为 $V_("th")=0.4 "V"$，$mu _n C_("ox")=200 thin "μA/V" ^2$，沟道长度调制系数 $lambda =0.1 "V" ^(-1)$。

设计差分对满足：尾电流 $I_("SS") = 200 thin "μA"$，平衡态下每边支路偏置电流 $I_("D1") = I_("D2") = 100 thin "μA"$。设定平衡状态下输入管的过驱动电压 $V_("ov") = 0.2 "V"$。漏极负载电阻取 $R_D = 5 "kΩ"$。忽略沟道长度调制效应（$lambda$ 仅供输出阻抗参考，在此例直流与小信号跨导计算中暂略）。

(1) 验证输入管跨导 $g_m$；
(2) 计算单端输出增益与差分输出增益，并解释增益表达式中“因子 2”的物理来源。

*解：*

根据平方律饱和特性，MOS 管跨导与偏置电流、过驱动电压的关系为：

$ g_m = frac(2 I_D, V_("ov")) = frac(2 times 100 thin "μA" , 0.2 "V" ) = 1 "mS" $

*(工程核验：若采用长沟道公式校核管子宽长比，$(W\/L) = frac(2 I_D, mu _n C_("ox") V_("ov")^2) = frac(2 times 100, 200 times 0.04) = 25$。在给定参数下物理尺寸合理。)*

利用半边电路法，源极节点视为小信号虚地。对于正端支路，其输入幅度为 $+v_("id")\/2$。单端漏极小信号输出电压 $v_("out1")$ 为：

$ v_("out1") = -g_m R_D (+ frac(v_("id"), 2) ) = -g_m R_D frac(v_("id"), 2) $

因此，从差模输入到单端漏极输出的电压增益（单端增益）为：

$ A_(v,"se") = frac(v_("out1"), v_("id")) = - frac(1, 2) g_m R_D = - frac(1, 2) times 1 "mS" times 5 "kΩ" = -2.5 $

同理，负端输入管栅极施加 $-v_("id")\/2$ 的电压，其漏极单端输出为：

$ v_("out2") = -g_m R_D (- frac(v_("id"), 2) ) = +g_m R_D frac(v_("id"), 2) $

全差分输出电压定义为两漏极节点电位之差：

$ v_("od") = v_("out1") - v_("out2") = (-g_m R_D frac(v_("id"), 2) ) - (g_m R_D frac(v_("id"), 2) ) = -g_m R_D v_("id") $

差分输出电压增益为：

$ A_(v,"diff") = frac(v_("od"), v_("id")) = -g_m R_D = -1 "mS" times 5 "kΩ" = -5 $

*关于“因子 2”来源的物理机制：*

单端增益中的分母因子 2，本质上是因为差分输入电压 $v_("id")$ 被劈成两半，对称分配到两只管子的栅-源端口上（即每管的栅源小信号压差仅为 $v_("id")\/2$）。单管能够贡献的漏极单端摆幅自然只有 $frac(1, 2) g_m R_D v_("id")$。

然而，在差动提取输出时，由于两管处于反相工作状态，一侧漏极电压向下压降多少，另一侧漏极电压就向上跃升相同的幅度。两路反相摆动的单端信号在空间上进行差分相减：

$ v_("od") = v_("out1") - v_("out2") = -2.5 v_("id") - (+2.5 v_("id")) = -5 v_("id") $

相减运算不仅消除了偶数阶失真与共模漂移，更将两边的有效动态摆幅合二为一，使整体差分增益相比单端增益整整翻了一倍（即提升了 $6 "dB"$）。

]


#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
\#\#\# 钓鱼纠偏：差分增益比单端高 6 dB，天下真有免费的午餐？

*初学者常犯的误区：*
“差分对的输出增益 $A_(v,"diff") = -g_m R_D$ 是单端输出增益 $-0.5 g_m R_D$ 的整整两倍。那我们是不是在没有付出任何代价的前提下，白白赚取了 $6 "dB"$ 的电压增益？”

*工程师的冷眼审视：*
模拟集成电路设计中没有任何免费的午餐。如果你认为自己白赚了增益，那是因为你算错了账本。

让我们把这组差分对与第 1 章中的单管共源极放大器进行真正平等的对比：
1. *功耗代价翻倍*：单管共源极要获得 $g_m = 1 "mS"$，只需消耗 $I_D = 100 thin "μA"$ 的偏置电流；而差分对为了让两个支路均工作在 $100 thin "μA"$，尾电流源必须提供 $I_("SS") = 200 thin "μA"$。整个核心的静态功耗整整增加了一倍（$2.4 "mW"$ 对比单端单管的 $1.2 "mW"$）。
2. *芯片面积翻倍*：你需要绘制两只完全对称的输入管、两套完全相同的漏极电阻负载，以及一个结构复杂的尾电流源电路。不仅无源元件占据宝贵的硅片面积，对称布线（Common-Centroid 布局）所耗费的设计成本和互连电容亦远超单管。
3. *效率并未提高*：如果在单管共源极电路上同样狠下心投入 $200 thin "μA"$ 的总电流，其跨导完全可以通过提升栅极宽度与降低过驱动电压扩展到接近 $2 "mS"$，在相同的负载电阻下，单端单管能爆发出更大的增益。

*结论：*
差分对从单端到差分输出获得的这倍增的 $6 "dB"$，完全是用*双倍的功耗*和*两倍以上的硅片面积*真金白银换来的。我们之所以愿意在实际工程中全面拥抱差分结构，其核心诉求从不在于“压榨增益”，而在于它所构筑的*坚不可摧的共模排斥能力、抗共模噪声特性以及对偶数阶谐波失真的天然消除*。这才是模拟电路为“听见微伏”所必须支付的入场券。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.3 共模抑制与输入共模范围

在理想的对称世界中，差分放大器对两端同时出现的共模扰动完全免疫。然而，芯片制造的随机涨落与非理想器件特性很快就会打破这种真空环境中的理论假设。一个设计优良的差分对，不仅要能精准提取毫伏级的差模微弱信号，更要在数十倍于信号幅度的电源纹波、衬底噪声以及输入直流偏置漂移中保持岿然不动。

=== 2.3.1 共模半边等效与尾阻抗的物理现实

考察一个由尾电流源偏置的典型差分对。当两个输入端施加完全相同的共模电压变化量 $Delta V_( "in" ,"cm")$ 时，由于电路结构左右对称，两管漏极电流的变化量完全相同，即 $Delta I_("D1") = Delta I_("D2")$。此时，尾节点的总电流变化为 $Delta I_("SS") = 2 Delta I_("D1")$。

如果尾电流源是理想的，其输出阻抗为无穷大，则 $Delta I_("SS")$ 被强行约束为零。这意味着输入共模电压的上下滑动完全无法改变漏极电流，差分管的栅源电压 $V_("GS")$ 保持恒定，尾节点电位以 $1:1$ 的斜率完全跟随输入共模电压变化。此时，两端漏极输出电压纹丝不动，共模增益严格为零。

然而，物理现实中不存在无限大的阻抗。真实的尾电流源由工作在饱和区的 MOS 管实现，受沟道长度调制效应制约，其输出阻抗呈现为有限值 $R_("tail")$。

为了求解有限尾阻抗下的共模增益，我们利用对称性沿中心线切开电路。由于流过尾节点的共模电流在两侧完全对分，属于两边的并联通路，因此在单侧半边等效电路中，尾阻抗必须等效为 $2 R_("tail")$。

将输入晶体管 $M_1$ 视作带有源极退化电阻的共源级，源极退化阻抗即为 $2 R_("tail")$。忽略输入管自身的沟道长度调制效应（即假设 $r_("o1") >> R_D$ 且 $r_("o1") >> 2 R_("tail")$），单端共模小信号增益可直接写出：

$ A_(v,"cm") = frac(v_("out","cm"), v_( "in" ,"cm")) = - frac(g_m R_D, 1 + 2 g_m R_("tail")) $

当尾管提供足够的退化深度，即满足工程上常见的强退化条件 $2 g_m R_("tail") >> 1$（或 $g_m R_("tail") >> 1$）时，分母中的常数 1 可以被安全忽略。此时表达式退化为一个极为优雅且直观的近似式：

$ A_(v,"cm") approx - frac(g_m R_D, 2 g_m R_("tail")) = - frac(R_D, 2 R_("tail")) $

这个近似揭示了一个核心本质：共模电压增益完全由负载电阻与尾管阻抗的比值决定，而与输入管的跨导 $g_m$ 近似无关。

==== 钓鱼与纠偏：差分输出真的能“免疫”共模增益吗？

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *常见误区*：“即使 $R_("tail")$ 有限，使得 $A_(v,"cm") approx -R_D\/(2 R_("tail"))$ 不为零，但由于两端对称，$v_("out1")$ 和 $v_("out2")$ 的共模波动完全一样。只要我取全差分输出 $v_("out","diff") = v_("out1") - v_("out2")$，共模增益依然是严格为零的！因此，我们在设计中无需过分在意 $R_("tail")$ 的大小。”]
]


*纠偏*：这是模拟设计初学者最容易陷入的理想主义陷阱。上述推论成立的绝对前提是“完全对称”。

在实际工艺中，负载电阻存在失配 $Delta R_D = R_("D1") - R_("D2")$，晶体管跨导存在失配 $Delta g_m = g_("m1") - g_("m2")$。一旦对称性被打破，两端的共模增益便不再相等：

$ A_(v,"cm1") = - frac(R_("D1"), 2 R_("tail")) , quad A_(v,"cm2") = - frac(R_("D2"), 2 R_("tail")) $

此时，纯共模输入将直接在输出端产生差模信号：

$ v_("out","diff") = v_("out1") - v_("out2") = (A_(v,"cm1") - A_(v,"cm2"))v_( "in" ,"cm") approx - frac( Delta R_D, 2 R_("tail")) v_( "in" ,"cm") $

这就是可怕的*共模-差模转换*。尾阻抗 $R_("tail")$ 越小，由器件失配泄露到差分输出端的虚假差模信号就越庞大。这会彻底污染后续级联电路所要处理的真实信号。因此，共模抑制比（CMRR）通常定义为差模增益与共模增益的模值之比：

$ "CMRR" = | frac(A_(v,"dm"), A_(v,"cm")) | $

对于单端输出系统，该定义直接衡量单端提取信号的能力；对于差分输出系统，该指标则代表失配存在时电路抑制共模干扰的坚固程度。


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[2.3.2 例题 2.2：尾电流阻抗与共模抑制比量化]]

==== 设计指标与已知参数
考虑一个阻性负载差分对，电源电压 $V_("DD") = 1.2 "V"$。
- 输入对管偏置于总尾电流 $I_("SS") = 200 "μA"$，每管分得 $I_("D1") = I_("D2") = 100 "μA"$。
- 负载电阻 $R_D = 5 "kΩ"$。
- 尾电流源管处于饱和区，沟道长度调制系数 $lambda = 0.1 "V" ^(-1)$。
- 输入对管在当前偏置下的单端差模电压增益实测为 $A_(v,"dm","se") = 2.5$。

==== 参数求解与推导
1. *求解尾管输出阻抗 $R_("tail")$*：
尾电流管承受的总电流为 $I_("SS") = 200 "μA"$。根据沟道阻抗公式：
$ R_("tail") = r_(o,"tail") = frac(1, lambda I_("SS")) = frac(1, 0.1 "V" ^(-1) times 200 "μA" ) = 50 "kΩ" $

2. *验证 $g_m R_("tail") >> 1$ 假设*：
单端差模增益大小为 $A_(v,"dm","se") = frac(1, 2) g_m R_D = 2.5$。
代入 $R_D = 5 "kΩ"$，解得输入管跨导：
$ g_m = frac(2 times 2.5, 5 "kΩ" ) = 1 "mS" $
检查退化因子：
$ g_m R_("tail") = 1 "mS" times 50 "kΩ" = 50 >> 1 $
这表明利用近似公式计算共模增益具备高度准确性。

3. *计算单端共模增益 $A_(v,"cm")$*：
$ A_(v,"cm") approx - frac(R_D, 2 R_("tail")) = - frac(5 "kΩ" , 2 times 50 "kΩ" ) = -0.05 $

4. *计算共模抑制比 $"CMRR"$*：
基于单端差模增益与单端共模增益求取 CMRR：
$ "CMRR" = | frac(A_(v,"dm","se"), A_(v,"cm")) | = frac(2.5, 0.05) = 50 $
将其转换为分贝表示：
$ "CMRR" _( "dB" ) = 20 log _(10)(50) approx 34 "dB" $

==== 工程点评
34 dB 的 CMRR 在精密模拟系统中是无法令人满意的。这意味着如果输入端出现 $100 "mV"$ 的共模噪声，输出端就会产生 $5 "mV"$ 的波动，与差模信号发生严重混叠。欲提高 CMRR，必须增大 $R_("tail")$。在不牺牲压摆幅度的情况下，最有效的工程手段是采用 Cascode（共源共栅）电流源作为尾部偏置，将尾阻抗提升数倍至数十倍。

]


=== 2.3.3 输入共模范围（ICMR）的物理边界

差分放大器能够维持正常放大特性的前提，是内部所有晶体管必须严格工作在饱和区。输入共模电压 $V_("ic")$ 既不能太低，也不能太高。这就构成了输入共模范围（Input Common-Mode Range, ICMR）的上下硬边界。

==== 1. 共模输入下限 $V_("ic",min)$
当 $V_("ic")$ 向下移动时，输入管的源极电位 $V_P$ 被迫一同向下牵引（$V_P = V_("ic") - V_("GS1")$）。然而，$V_P$ 同时又是尾电流源管的漏极节点。
为了保证尾电流源晶体管维持在饱和区，必须满足其漏源电压不小于过驱动电压：
$ V_P >= V_("dsat","tail") $
因此，可以推导出共模输入下限的绝对硬边界：
$ V_("ic",min) = V_("dsat","tail") + V_("GS1") $

如果输入共模电压跌破此值，尾管将被推入深三极管区，其输出阻抗 $R_("tail")$ 断崖式下跌，偏置电流急剧缩水，整个放大器的增益与 CMRR 瞬间崩塌。

==== 2. 共模输入上限 $V_("ic",max)$
当 $V_("ic")$ 向上爬升时，尾管的漏源电压拉大，始终处于安全的饱和区。然而，输入管 $M_1\/M_2$ 的栅极电位不断逼近其漏极电位 $V_("out")$。
输入晶体管维持饱和区的临界条件是漏源电压大于过驱动电压，即 $V_("DS1") >= V_("GS1") - V_("th1")$，等价于：
$ V_("GD1") <= V_("th1") => V_("ic") - V_("out") <= V_("th1") $
由此得到输入共模电压上限：
$ V_("ic",max) = V_("out") + V_("th1") = (V_("DD") - I_("D1")R_D) + V_("th1") $

==== 参数实例推演
沿用教学参数体系：$V_("DD") = 1.2 "V"$，$V_("th") = 0.4 "V"$。
- 设定尾电流管的过驱动电压 $V_("dsat","tail") = 0.2 "V"$。
- 设定输入管偏置于 $V_("GS1") = 0.6 "V"$。
- 电阻负载静态压降 $I_("D1") R_D = 100 "μA" times 5 "kΩ" = 0.5 "V"$，静态输出共模电平为：
$ V_("out","cm") = V_("DD") - I_("D1")R_D = 1.2 "V" - 0.5 "V" = 0.7 "V" $

根据上述边界公式计算：
$ V_("ic",min) = 0.2 "V" + 0.6 "V" = 0.8 "V" $
$ V_("ic",max) = 0.7 "V" + 0.4 "V" = 1.1 "V" $

==== 工程点评：低压设计的窄范围困境
请注意计算得到的可行区间：
$ Delta V_("ic") = V_("ic",max) - V_("ic",min) = 1.1 "V" - 0.8 "V" = 0.3 "V" $

在 $1.2 "V"$ 的电源轨下，留给输入共模电平安全摆动的窗口仅仅只有 $300 "mV"$！这揭示了现代低压纳米级 CMOS 设计的核心痛苦：阈值电压 $V_("th")$ 无法随电源电压等比例缩小，导致晶体管栅源电压 $V_("GS")$ 吞噬了绝大部分的电压裕度（Headroom）。如果系统前端传感器输出的直流共模电平偏移了区区 $150 "mV"$，差分对就会直接进入瘫痪状态。这正是后续轨到轨（Rail-to-Rail）折叠式差分结构诞生的根本动力。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.4 有源负载差分对

阻性负载差分对存在一个不可调和的矛盾：若要追求高差模增益，就必须增大负载电阻 $R_D$；但在给定偏置电流下，增大 $R_D$ 将导致极大的直流压降 $I_D R_D$，从而剧烈压缩输出动态范围并使 $V_("ic",max)$ 急速恶化。为了在不牺牲电压裕度（压降仅受晶体管过驱动电压约束）的前提下获得高达数十甚至上百的开环增益，必须引入具有高交流输出阻抗的晶体管作为负载，即*有源负载*。

更重要的是，大部分后续信号处理单元只需要单端输入信号。如果仅从阻性差分对的一个漏极引出单端信号，我们将白白扔掉一半的小信号增益（损失 6 dB）。而由 PMOS 电流镜构成的有源负载能够以极其巧妙的方式完成“差分-单端转换”，同时将另一侧晶体管的交流电流无损拼接至输出端。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_8-cmrr.svg", width: 98%),
    caption: [差模与共模增益及 CMRR 频率特性]
  )
]


=== 2.4.1 电流镜有源负载的电流合成机制

差分输入对 $M_1$ 与 $M_2$ 为 NMOS 管，负载由 PMOS 管 $M_3$ 和 $M_4$ 构成的电流镜承担。其中 $M_3$ 的栅漏短接，形成二极管连接方式，单端输出从 $M_2$ 与 $M_4$ 的漏极节点取出。

我们来追踪纯差模小信号电压输入时的电流流动：
设在栅极施加差分电压，即 $v_("in1") = + frac(v_( "in" ,"diff"), 2)$，$v_("in2") = - frac(v_( "in" ,"diff"), 2)$。

1. *输入跨导转换*：
$M_1$ 的漏极交流电流为：
$ i_("d1") = g_("m1",2) frac(v_( "in" ,"diff"), 2) $
方向由上至下（抽电流）。同理，$M_2$ 的漏极交流电流为：
$ i_("d2") = -g_("m1",2) frac(v_( "in" ,"diff"), 2) $
方向由下至上（灌电流）。

2. *电流镜镜像作用*：
交流电流 $i_("d1")$ 必须全数流过二极管连接的 $M_3$。$M_3$ 的栅源小信号电压变化量为 $v_("gs3") approx -i_("d1") \/ g_("m3")$。
由于 $M_4$ 的栅极与 $M_3$ 相连，且源极均接在交流地 $V_("DD")$ 上，因此 $v_("gs4") = v_("gs3")$。假设 $M_3$ 与 $M_4$ 尺寸完全匹配，则 $M_4$ 漏极将被迫复制出一模一样的交流电流：
$ i_("d4") = i_("d1") = g_("m1",2) frac(v_( "in" ,"diff"), 2) $
这个电流从 $M_4$ 漏极向输出节点注入。

3. *输出节点相长叠加*：
在输出节点，应用基尔霍夫电流定律（KCL），总流向高阻输出节点的短路跨导电流 $i_("out")$ 为：
$ i_("out") = i_("d4") - i_("d2") = g_("m1",2) frac(v_( "in" ,"diff"), 2) - ( -g_("m1",2) frac(v_( "in" ,"diff"), 2) ) = g_("m1",2) v_( "in" ,"diff") $

*物理直觉升华*：二极管连接管 $M_3$ 并非单纯的无用分流电阻，它感知了左侧分支的信号波动，并通过电流镜将这部分能量“倒灌”进右侧输出节点，使得单端输出的等效跨导全额恢复到了 $G_m = g_("m1",2)$！

输出节点的交流阻抗则由 NMOS 漏端阻抗与 PMOS 漏端阻抗并联而成：
$ R_("out") = r_("o2") || r_("o4") $

因此，该有源负载差分对的小信号低频电压增益为：
$ A_v = G_m R_("out") = g_("m1") (r_("o2") || r_("o4")) $


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[2.4.2 例题 2.3：有源负载差分对增益计算]]

==== 设计指标与已知参数
- 电路为电流镜有源负载差分对，电源电压 $V_("DD") = 1.2 "V"$。
- 输入 NMOS 对管偏置于 $I_("D1") = I_("D2") = 100 "μA"$，且已知其跨导 $g_("m1",2) = 1 "mS"$。
- 晶体管沟道长度调制系数均为 $lambda = 0.1 "V" ^(-1)$。

==== 参数求解与推导
1. *求解晶体管本征小信号输出阻抗*：
由于电流镜理想平衡，PMOS 管同样承载 $100 "μA"$ 的静态偏置电流。
输入管 $M_2$ 的输出阻抗为：
$ r_("o2") = frac(1, lambda I_D) = frac(1, 0.1 "V" ^(-1) times 100 "μA" ) = 100 "kΩ" $
负载管 $M_4$ 的输出阻抗为：
$ r_("o4") = frac(1, lambda I_D) = frac(1, 0.1 "V" ^(-1) times 100 "μA" ) = 100 "kΩ" $

2. *求解输出节点等效总电阻 $R_("out")$*：
$ R_("out") = r_("o2") || r_("o4") = 100 "kΩ" || 100 "kΩ" = 50 "kΩ" $

3. *计算低频小信号电压增益 $A_v$*：
$ A_v = g_("m1") R_("out") = 1 "mS" times 50 "kΩ" = 50 $
转换为分贝：
$ A_(v, "dB" ) = 20 log _(10)(50) approx 34 "dB" $

==== 工程点评
对比例题 2.2 中的阻性负载，若要在静态电流 $100 "μA"$ 下获得 $50 "kΩ"$ 的等效负载，阻性负载需要产生高达 $100 "μA" times 50 "kΩ" = 5 "V"$ 的直流压降，这在 $1.2 "V"$ 的供电系统中根本无法实现。有源负载通过晶体管小信号输出阻抗 $r_o$ 替代物理电阻，用极小的饱和压降（$V_("dsat") approx 0.1 tilde.op 0.2 "V"$）换取了巨大的交流电阻，是集成电路拓扑的经典范例。

]


=== 2.4.3 隐藏的暗礁：系统失调与镜像极点

尽管电流镜负载差分对展现出出色的增益性能与结构精简性，但在高精度与高频信号链设计中，工程师必须直面其固有的物理缺陷。

==== 1. 系统性输入失调电压（Systematic Input Offset Voltage）
在理想对称分析中，我们假设在没有差模输入信号时输出电压恰好维持在预设的中间电平。然而，审视电路两边的直流工作点：
- $M_1$ 的漏极节点直接被二极管接法的 $M_3$ 钳位在 $V_("DD") - |V_("GS3")|$。
- $M_2$ 的漏极节点是输出端 $V_("out")$，它的静态电平取决于后级放大级或系统反馈网络的直流要求。

在大多数情况下，$V_("out") != V_("DD") - |V_("GS3")|$。
这意味着尽管 $M_1$ 与 $M_2$、以及 $M_3$ 与 $M_4$ 具备完全相同的几何尺寸，但 $M_1$ 和 $M_2$ 的漏源电压不相等（$V_("DS1") != V_("DS2")$），$M_3$ 和 $M_4$ 的漏源电压同样不相等（$V_("DS3") != V_("DS4")$）。受沟道长度调制效应（$lambda$）驱动，漏极电位的不匹配强制引入了直流电流失配：

$ Delta I_D approx I_(D,"ideal") dot lambda Delta V_("DS") $

为了在输出端强行建立所需的静态偏置，输入端必须施加一个微小的反向直流差模电压来平衡这个静态电流差。这个即使器件尺寸绝对完全匹配也必然存在的偏差，被称为*系统性失调电压*。系统性失调与器件随机失配叠加，将直接限制运算放大器的直流精度。

==== 2. 镜像极点与高频相位滞后（Mirror Pole & Phase Lag）
仔细观察交流信号从输入到输出的传递路径：
- *路径一*：输入信号经过 $M_2$ 的跨导转换直接在输出节点生成小信号电流。这条路径只经历了一个高阻主极点（位于输出节点），响应极快。
- *路径二*：输入信号先经 $M_1$ 转换为电流，流入 $M_3$ 的低阻二极管节点，驱动由 $C_("GS3")$、$C_("GS4")$ 和连线寄生电容构成的节点电容，最后由 $M_4$ 的漏极镜像至输出节点。

$M_3$ 的栅漏相连节点对应一个阻抗量级为 $1\/g_("m3")$ 的非主极点，该极点频率通常由下式估算：

$ omega _(p,"mirror") approx frac(g_("m3"), C_("GS3") + C_("GS4") + C_("DB1") + C_("DB3")) $

在低频段，路径二的镜像倍率严格为 1，两路电流同相相长叠加；
但是在高频段，当工作频率逼近甚至超过 $omega _(p,"mirror")$ 时，二极管节点的大寄生电容会导致路径二的电流发生严重的幅值衰减与相位滞后。此时，从 $M_4$ 注入输出节点的电流已经不再与 $M_2$ 的电流同步，甚至在极高频演变为反相相消！

这在放大器的频率响应中产生了一对极其致命的“零极点对”（Pole-Zero Doublet），会急剧蚕食运放负反馈闭环系统的高频相位裕度（Phase Margin），极易引发闭环阶跃响应振铃乃至高频自激振荡。因此，电流镜负载对管的沟道长度 $L$ 通常不宜取得过大，以在输出阻抗（增益）与镜像极点寄生电容（速度与稳定性）之间取得审慎的工程折中。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.5 噪声：热噪声与闪烁噪声
#context [#metadata((id: "analog.noise-in-analog", vol: "vol1", volume: "卷一 模拟基础", chapter: "2.5 噪声：热噪声与闪烁噪声", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.noise-in-analog")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.noise-in-analog ↗]]]]

在前面的分析中，电路对微弱信号的处理能力似乎仅受限于晶体管的本征增益与供电电压。然而，若将一个微伏级的射频信号或生物电信号送入共源极放大器，输出端往往会被一层随机起伏的“毛刺”完全淹没。这种限制电路检测极限的物理现象即为噪声。与可以通过屏蔽和良好布局消除的外部干扰（如衬底耦合、电源纹波）不同，器件内部的电噪声源自载流子的微观随机热运动以及半导体晶格界面的随机俘获效应，属于不可消除但可被工程优化的随机过程。

在模拟集成电路中，噪声无法用确定性的时域波形描述，其瞬时值不可预测。我们转而采用统计学参数——功率谱密度（Power Spectral Density, PSD）来定量表征其在单位频率带宽内的平均功率。

=== 2.5.1 电阻与 MOS 管的热噪声

热噪声源于处于热平衡状态下的载流子的布朗运动。对于一个阻值为 $R$ 的理想物理电阻，根据奈奎斯特理论，其在开路两端产生的单边热噪声电压功率谱密度为：

$ S_(v,R)(f) = 4 k T R quad ( "V" ^2\/ "Hz" ) $

其中 $k = 1.38 times 10^(-23) "J/K"$ 为玻尔兹曼常数，$T$ 为绝对温度（单位为开尔文，$"K"$）。若将其等效为并联的电流源，其短路噪声电流功率谱密度则由欧姆定律变换得到：

$ S_(i,R)(f) = frac(4 k T, R) quad ( "A" ^2\/ "Hz" ) $

值得注意的是，该谱密度在极宽的频带内（直至太赫兹量级）均呈现平坦分布，工程上称之为“白噪声”。

在饱和区工作的 MOS 管中，反型沟道本质上是一段电导受栅源电压调控的非均匀电阻。将整个沟道沿源漏方向积分，并在漏端收集其热起伏电流，可将 MOS 管的沟道热噪声等效为连接在漏源之间的一个随机电流源，其功率谱密度表示为：

$ S_(i, "MOS" )(f) = 4 k T gamma g_m quad ( "A" ^2\/ "Hz" ) $

在此表达式中，$g_m$ 为器件的跨导，而 $gamma$ 是与工艺相关的无量纲过剩噪声系数。对于长沟道器件，在饱和区积分推导出的理论值为 $gamma = 2\/3$；而在深亚微米器件中，由于速度饱和效应以及热载流子效应，$gamma$ 的实际测量值可能会上升至 $1$ 甚至更高。在本教程的教学体系中，如无特殊说明，均采用长沟道经典假设 $gamma = 2\/3$。

MOS 管还存在由栅极多晶硅本征电阻引入的栅电阻热噪声，以及衬底体电阻噪声。在深亚微米低噪声放大器的设计中，通常通过合理的晶体管版图叉指化（fingering）技术，将栅电阻减小至远小于沟道等效热噪声阻抗的程度，因而在初级核心架构分析中，沟道热噪声 $4 k T gamma g_m$ 占据主导地位。

=== 2.5.2 闪烁噪声（$1\/f$ 噪声）

当我们将频谱分析仪的起始频率调低至数十赫兹时，会观察到 MOS 管漏极电流噪声谱急剧翘尾。这种低频噪声的主要来源是硅与二氧化硅界面处存在的未饱和悬挂键（界面态陷阱）。载流子在反型层沟道中运动时，会被这些界面陷阱随机捕获并在一定延迟后释放，引起表面载流子浓度和表面势能的局部随机起伏。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_9-noise-psd.svg", width: 98%),
    caption: [输入等效噪声谱：闪烁噪声与热噪声底]
  )
]


微观捕获-释放过程在宏观上表现为一个在极低频带处功率极高的噪声谱，其漏极等效输入电压噪声谱密度经验公式为：

$ S_(v,1\/f)(f) = frac(K, C_("ox")"WL") dot frac(1, f) $

式中，$K$ 是取决于工艺和器件类型的工艺常数，$C_("ox")$ 为单位面积栅氧化层电容，$W$ 与 $L$ 分别为 MOS 管的沟道宽度与长度。由上式可提炼出两个至关重要的物理定性结论：
1. *几何尺寸依赖性*：$1\/f$ 噪声与晶体管的栅极面积 $"WL"$ 成反比。若要压制基带电路（如运算放大器输入级、音频处理链路）的低频噪声，最直接的手段是成比例放大器件的长和宽，通过统计平均作用抹平微观界面态的随机涨落。
2. *极性差异*：在绝大多数互补 MOS 工艺中，PMOS 管的闪烁噪声显著低于同尺寸的 NMOS 管（通常低一到两个数量级）。其物理原因在于，PMOS 的空穴导电沟道属于埋沟道或离 $"Si-SiO" _2$ 界面较远，空穴受表面缺陷陷阱的捕获概率远低于贴近界面运动的 NMOS 电子。因此，低频低噪前置放大器的输入管通常优先选择 PMOS。

如图 9 所示，闪烁噪声谱线以 $-10 "dB/dec"$ 的斜率下降，直至与白噪声基底相交，该交点对应的频率被称为“$1\/f$ 拐角频率”（$1\/f$ corner frequency, $f_c$）。在 $f > f_c$ 的区域，白噪声（热噪声）成为限制系统性能的核心因素。

=== 2.5.3 噪声带宽概念

系统输出端的总噪声均方值是谱密度在整个频域上的连续积分：

$ overline(v_(n, "out" )^2) = integral _(0)^( infinity ) S_(v, "out" )(f) thin d f = integral _(0)^( infinity ) S_(v, "in" )(f) |H("j2" pi f)|^2 thin d f $

若输入端为一平坦的白噪声 $S_0$，经由一个具有单极点低通响应（直流增益为 $A_0$，$-3 "dB"$ 转折频率为 $f_(-3 "dB" )$）的放大网络滤波：

$ |H("j2" pi f)|^2 = frac(A_0^2, 1 + (f \/ f_(-3 "dB" ))^2) $

对其求闭合积分可得：

$ overline(v_(n, "out" )^2) = S_0 A_0^2 integral _(0)^( infinity ) frac(d f, 1 + (f \/ f_(-3 "dB" ))^2) = S_0 A_0^2 dot [ f_(-3 "dB" ) dot frac( pi , 2) ] $

这表明，具有渐进衰减特性的实际滤波器所接纳的白噪声总量，等效于一个具有陡峭矩形传输特性的理想砖墙滤波器所透过的噪声量。该等效矩形滤波器的通带上限被称为*等效噪声带宽*（Noise Equivalent Bandwidth, NEB）：

$ f_n = frac( pi , 2) f_(-3 "dB" ) approx 1.57 f_(-3 "dB" ) $

在设计高速取样系统或积分放大器时，必须谨记电路的有效噪声带宽高出其小信号交流带宽近 $57%$，高频噪声会通过极点滚降区“渗入”带内。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.6 输入等效噪声预算

放大电路输出端的总噪声是由各级、各器件内部相互独立的噪声源共同作用的结果。然而，若仅用输出噪声电压来衡量电路优劣，会引入增益带来的歧义：一个增益极小、性能极其劣质的放大器，其输出噪声电压也可能极小。为了横向对比不同拓扑的噪声性能，并将电路噪声直接与输入有用信号进行信噪比比较，引入了*输入等效噪声*的概念。

输入等效噪声是一个纯理论构想：假设放大器本身被完全“静音”（无噪声的理想网络），而在其差分输入端串联一个等效噪声电压发生器 $overline(v_(n, "in" )^2)$，并（在需要时）并联一个等效噪声电流发生器 $overline(i_(n, "in" )^2)$，使其在输出端产生的随机起伏与真实带噪电路的输出完全一致。

在纯 MOS 差分对电路的低频与中频分析中，由于 MOS 管的栅极输入阻抗极高，输入等效噪声电流的影响在非极高源阻抗下通常可以忽略，电路的设计预算核心集中于输入等效噪声电压谱密度 $S_(v, "in" )(f)$。

=== 2.6.1 差分对的输入等效热噪声推导

考虑图2.1所示的由 NMOS 管 $M_1, M_2$ 及纯电阻负载 $R_D$ 构成的基本对称差分放大器。设尾电流源具有极高交流阻抗，电路工作在教学设定的标称偏置条件下：$V_("DD") = 1.2 "V"$，$V_("th") = 0.4 "V"$，$mu _n C_("ox") = 200 "" "μA/V" ^2$，$lambda = 0.1 "V" ^(-1)$。

输入管 $M_1$ 和 $M_2$ 分别贡献互不相关的漏极热噪声电流源 $overline(i_(n,"d1")^2) = 4 k T gamma g_m Delta f$ 与 $overline(i_(n,"d2")^2) = 4 k T gamma g_m Delta f$。负载电阻 $R_D$ 产生自身的热噪声电流 $overline(i_(n,"RD")^2) = (4 k T\/R_D) Delta f$。

计算输入等效噪声电压的标准微小信号分析步骤如下：
1. *短路输入端*，计算输出两端的总短路噪声电流或总开路差分噪声电压。
2. 每一个晶体管和电阻产生的噪声物理机制独立，故其*互相关系数为零*，必须在线性网络的输出端按*功率（均方值）直接相加*，严禁将未平方的噪声电压代数相加。
3. 将输出差分总噪声电压均方值 $overline(v_(n, "out" )^2)$ 除以差分对电压增益的平方 $A_v^2 = (g_m R_D)^2$，折算回输入端。

输入管 $M_1$ 与 $M_2$ 的漏极噪声电流在差分输出端产生无关联叠加。经由跨导转换，$M_1$ 和 $M_2$ 折算到输入栅极的等效噪声电压分别为：

$ overline(v_(n, "in" ,"M1")^2) = frac( overline(i_(n,"d1")^2) , g_("m1")^2) = frac(4 k T gamma g_m Delta f, g_m^2) = frac(4 k T gamma , g_m) Delta f $

同理：

$ overline(v_(n, "in" ,"M2")^2) = frac( overline(i_(n,"d2")^2) , g_("m2")^2) = frac(4 k T gamma , g_m) Delta f $

两管引入的输入等效噪声功率谱密度为二者之和：

$ S_(v, "in" , "input pairs" )(f) = frac(4 k T gamma , g_m) + frac(4 k T gamma , g_m) = frac(8 k T gamma , g_m) quad ( "V" ^2\/ "Hz" ) $

接着考虑两个负载电阻 $R_D$ 的贡献。两电阻产生的输出差分噪声电压谱密度为：

$ S_(v, "out" ,"RD")(f) = 4 k T R_D + 4 k T R_D = 8 k T R_D $

将该项除以增益平方 $(g_m R_D)^2$，得到由负载电阻引入的输入等效噪声功率谱密度：

$ S_(v, "in" ,"RD")(f) = frac(8 k T R_D, (g_m R_D)^2) = frac(8 k T, g_m^2 R_D) quad ( "V" ^2\/ "Hz" ) $

将所有非相干源折算至输入端后的总输入等效噪声电压功率谱密度为：

$ S_(v, "in" , "tot" )(f) = frac(8 k T gamma , g_m) + frac(8 k T, g_m^2 R_D) = frac(8 k T, g_m) ( gamma + frac(1, g_m R_D) ) quad ( "V" ^2\/ "Hz" ) $

对上式开根号，即可得到工程上常用的输入等效噪声电压线谱密度（单位为 $"V" \/ sqrt( "Hz" )$ 或 $"nV" \/ sqrt( "Hz" )$）。


=== 2.6.2 钓鱼纠偏：噪声的相加法则

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *陷阱（钓鱼提问）*：]
差分对的拓扑完全对称，$M_1$ 的栅极输入一个小信号 $+v_( "in" )\/2$，$M_2$ 的栅极输入 $-v_( "in" )\/2$。既然差分输出电压为 $v_( "out" ) = A_v(v_( "in" 1) - v_( "in" 2))$，那么两只输入管内部产生的噪声电压在输出端是否也以相位相反的形式出现？我们能否将两管的噪声源等效为 $v_("n1")$ 与 $v_("n2")$，并利用小信号差分反对称性推导得出 $overline(v_(n, "out" )) = A_v (v_("n1") - v_("n2"))$，从而因二者幅度统计均等而相互抵消？
]


*物理纠偏*：
这是刚接触随机信号的工程师最常陷入的致命概念错误。
确定性小信号的相位具有确定关系，在差分对中由外部激励强制锁定为差模（$180 degree$ 反相）或共模（同相）。然而，微观热噪声是由各器件内部数以亿计载流子完全无序的碰撞散射激发的，*两只物理上独立的晶体管，其载流子的微观随机起伏完全不相关（相关系数 $rho = 0$）*。

数学上，两个互不相关的零均值随机变量 $X$ 和 $Y$ 满足：

$ E[(X plus.minus Y)^2] = E[X^2] + E[Y^2] plus.minus 2 E["XY"] = E[X^2] + E[Y^2] $

由于其互相关项 $E["XY"] = 0$，无论在拓扑上将两个源置于同向相加还是反向相减的位置，其均方值（功率谱）永远是*绝对正向相加*。差分对称结构不仅*不能*抵消差分对管本身的热噪声，反倒因为同时引入了两个输入放大器件，使得总输入热噪声功率谱直接翻倍（单端单管输入为 $4 k T gamma \/g_m$，对称差分对管则为 $8 k T gamma \/g_m$）。差分架构能够抑制的是来自电源和衬底的*共模确定性扰动及共模相关噪声*，绝非独立器件的本征随机热噪声。


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[2.6.3 综合设计例题与工程点评]]

==== 例题 2.4
在室温 $T = 300 "K"$ 的环境条件下，玻尔兹曼常数取 $k = 1.38 times 10^(-23) "J/K"$。
设计一个对称电阻负载差分对，教学参数给定 NMOS 长沟道因子 $gamma = 2\/3$。已知两输入晶体管偏置于饱和区，静态跨导设计为 $g_m = 1 "mS"$，负载电阻选定为 $R_D = 5 "kΩ"$。
1. 计算仅由两只输入管 $M_1, M_2$ 贡献的输入等效噪声电压谱密度（以 $"nV" \/ sqrt( "Hz" )$ 为单位）。
2. 计算计入负载电阻 $R_D$ 热噪声影响后的系统总输入等效噪声电压谱密度。

==== 解：
首先计算室温下的基础热能标尺：
$ 4 k T = 4 times (1.38 times 10^(-23) "J/K" ) times 300 "K" = 1.656 times 10^(-20) "J" quad ( "或" "V" dot "A" dot "s" ) $

*步骤 1：仅输入管的噪声贡献*
代入输入管贡献的等效噪声功率谱密度公式：
$ S_(v, "in" , "input pairs" )(f) = frac(8 k T gamma , g_m) = frac(2 times (1.656 times 10^(-20)) times (2\/3), 1 times 10^(-3) "S" ) $
$ S_(v, "in" , "input pairs" )(f) = frac(2.208 times 10^(-20), 1 times 10^(-3)) = 2.208 times 10^(-17) "V" ^2\/ "Hz" $

对其开平方以提取线谱密度：
$ sqrt(S_(v, "in" , "input pairs" )(f)) = sqrt(2.208 times 10^(-17) "V" ^2\/ "Hz" ) approx 4.6989 times 10^(-9) "V" \/ sqrt( "Hz" ) approx 4.70 "nV" \/ sqrt( "Hz" ) $

*步骤 2：计入负载电阻后的总输入等效噪声*
计算负载电阻贡献项：
$ S_(v, "in" ,"RD")(f) = frac(8 k T, g_m^2 R_D) = frac(2 times (1.656 times 10^(-20)), (1 times 10^(-3) "S" )^2 times (5000 "Ω" )) $
$ S_(v, "in" ,"RD")(f) = frac(3.312 times 10^(-20), (1 times 10^(-6)) times 5000) = frac(3.312 times 10^(-20), 5 times 10^(-3)) = 6.624 times 10^(-18) "V" ^2\/ "Hz" $

将两个互不相关的功率谱密度相加，求得系统的总输入等效噪声功率谱密度：
$ S_(v, "in" , "tot" )(f) = S_(v, "in" , "input pairs" )(f) + S_(v, "in" ,"RD")(f) $
$ S_(v, "in" , "tot" )(f) = 2.208 times 10^(-17) + 0.6624 times 10^(-17) = 2.8704 times 10^(-17) "V" ^2\/ "Hz" $

开平方求取系统总输入等效噪声线谱密度：
$ sqrt(S_(v, "in" , "tot" )(f)) = sqrt(2.8704 times 10^(-17) "V" ^2\/ "Hz" ) approx 5.3576 times 10^(-9) "V" \/ sqrt( "Hz" ) approx 5.36 "nV" \/ sqrt( "Hz" ) $

]


==== 模拟设计工程点评

1. *跨导 $g_m$ 是模拟低噪设计的绝对货币*
观察输入管的噪声项 $8 k T gamma \/g_m$，噪声谱与跨导 $g_m$ 严格成反比。若要将输入等效噪声降低一半（$-6 "dB"$），跨导 $g_m$ 必须提升至原来的 $4$ 倍。
根据基础平方律公式 $g_m = sqrt(2 mu C_("ox") (W\/L) I_D)$，在管子尺寸比值保持平衡的假设下，这意味着必须付出尾电流 $I_D$ 增大至 $4$ 倍甚至 $16$ 倍的功耗代价。因此在模拟前端设计中，“低噪声”与“低功耗”是直接尖锐对立的指标，跨导是以电流与面积兑换噪声性能的核心货币。

2. *增益对后级噪声的强力压制机制*
在此例题中，输入级自身的内在电压增益为：
$ |A_v| = g_m R_D = (1 "mS" ) times (5 "kΩ" ) = 5 $
负载电阻 $R_D = 5 "kΩ"$ 单体产生的开路热噪声本身相当可观（$sqrt(4 k T R_D) approx 9.1 "nV" \/ sqrt( "Hz" )$），但在输入端审视时，其等效功率谱被增益的平方 $A_v^2 = 25$ 进行除法压缩。最终，负载电阻对总等效噪声的贡献仅从 $4.70 "nV" \/ sqrt( "Hz" )$ 向上轻微推移至 $5.36 "nV" \/ sqrt( "Hz" )$。

该现象直接印证了弗里斯公式（Friis' formula）所表达的系统级降噪哲学：*在信号链路的最前端必须确立尽可能高的无噪或低噪电压增益*。只要第一级（输入差分对）提供了充足的转换跨导与增益，负载级及其后续处理电路所固有的热噪声，折算到整个系统的输入端时都会被该增益平方强烈压制。模拟工程师在分配噪声预算时，应将主要功耗和版图面积资源果断投入到第一级差分对管的跨导构建中。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.7 失调与失配

如果一个差分对在物理实现上绝对对称，当输入端短接并接入共模电压 $V_("in1") = V_("in2") = V_("ic")$ 时，差分输出电压必定严格为零。然而，在硅片上流片后测试，即使将差分输入端完全短接接地，输出端往往仍然测量到一个不为零的静态直流电压差；若要强制差分输出归零，必须在输入端人为施加一个反向的直流偏置补偿。这个迫使静态输出差归零所必需的等效直流输入电压，即为*输入参考失调电压*（Input-Referred Offset Voltage, $V_("OS")$）。

失调破坏了精密模拟电路的静态工作点，在仪表放大器中会直接累加到微弱直流传感器信号上，在开环比较器中则直接劣化翻转阈值。失调主要源于两大机制：元器件微观物理涨落引起的*随机失配*，以及版图几何不对称、热梯度或偏置电路不对称引起的*系统失配*。

=== 随机失配与 Pelgrom 定律

集成电路制造中的随机失配是由微观掺杂原子数的离散统计涨落（Random Dopant Fluctuation, RDF）以及栅极氧化层厚度、晶格边缘线宽的随机粗糙度决定的。对于两个名义几何尺寸完全相同的 MOS 管，其阈值电压差 $Delta V_("th") = V_("th1") - V_("th2")$ 是一个均值为零的随机高斯变量。根据 Pelgrom 模型，其标准差与有效沟道面积的平方根成反比：

$ sigma ( Delta V_("th")) = frac(A_("Vth"), sqrt(W L) ) $

式中，$A_("Vth")$ 是由工艺决定的失配系数（单位通常为 $"mV" dot "μm"$）。类似地，栅氧电容与载流子迁移率的微观涨落导致电流增益因子 $beta = mu C_("ox")(W\/L)$ 产生相对失配：

$ frac( sigma ( Delta beta ), beta ) = frac(A_ beta , sqrt(W L) ) $

考察由阻性负载构成的差分放大器，负载电阻本身亦存在失配 $Delta R_D = R_("D1") - R_("D2")$。由小信号增益关系可推导，折合到输入端的总均方根输入失调电压为：

$ V_("OS", "in" ) = Delta V_("th") + frac(V_("ov"), 2) ( frac( Delta R_D, R_D) - frac( Delta beta , beta ) ) $

上式展示了一个极其重要的物理事实：*阈值电压失配是直接叠加入输入的，而尺寸与负载电阻的不对称性所引发的失调，则按过驱动电压的一半 $V_("ov")\/2$ 进行加权缩减。*

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_10-pelgrom.svg", width: 98%),
    caption: [Pelgrom 面积失配缩放定律]
  )
]


==== 例题 2.5
某差分对输入管工作在饱和区，采用工艺失配常数 $A_("Vth") = 3 "mV" dot "μm"$。设版图设计中晶体管有效沟道面积 $W L = 10 "μm" ^2$。忽略负载电阻与迁移率失配，求阈值电压失配的标准差。若要求将该失调标准差降低到 $0.5 "mV"$ 以下，沟道面积应如何调整？

*【解】*
直接代入 Pelgrom 经验公式计算阈值电压失配的标准差：
$ sigma ( Delta V_("th")) = frac(3 "mV" dot "μm" , sqrt(10 "μm" ^2) ) approx frac(3, 3.162) "mV" approx 0.95 "mV" $
若要求 $sigma ( Delta V_("th")) <= 0.5 "mV"$，则有：
$ sqrt(W L) >= frac(3 "mV" dot "μm" , 0.5 "mV" ) = 6 "μm" => W L >= 36 "μm" ^2 $

*【工程点评】*
很多初学者在此处掉入陷阱：为了消除直流失调，盲目将晶体管的 $W$ 和 $L$ 成倍放大。增大面积固然压低了失调，但也线性增加了管子的寄生电容（$C_("gs")$ 与 $C_("gd")$），导致输入极点频率急剧下降，严重压缩了电路的闭环带宽与翻转速率。降低失调从来不是免费的午餐，它的代价是吞噬面积与高频响应。

=== 系统失配与版图对称性

与随机失配不同，系统失配通常由宏观环境变量或电路架构拓扑不对称引入。
1. *热梯度与机械应力：* 芯片表面的大功率输出级（例如驱动负载的推挽管）会产生局部热源，热量通过硅基底向外扩散，在芯片表面形成温度梯度。由于 MOS 管的 $V_("th")$ 具有约 $-1 "到" -2 "mV" \/ degree "C"$ 的温度系数，若差分对中的两管到功率管的物理距离不同，两管之间形成的静态温差将直接化为输入失调电压。
2. *光刻阴影效应与邻近效应：* 多晶硅栅在光刻和离子注入过程中，由于注入角度或周围图形密度不同，若两管的方向相互垂直或边缘无哑元（Dummy）环绕，其有效沟道长度 $L_("eff")$ 必然存在系统性偏差。

为抑制系统失配，在版图实现中必须严格执行*共质心版图（Common-Centroid Layout）*。将晶体管 $M_1$ 和 $M_2$ 各自拆分为偶数个并联子管（如各拆分为两个子管 $A_1, A_2$ 与 $B_1, B_2$），以交叉对角线方式（如采用类似棋盘阵列或一维交叉 $A_1 - B_1 - B_2 - A_2$）排列，使得两个输入管的几何形心在空间上完全重合，从而一阶抵消线性热梯度与工艺注入角度偏差。此外，在阵列外围必须放置名义尺寸相同的 Dummy 栅，确保刻蚀微环境一致。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.8 设计例与常见误解

=== 差分放大器折衷设计综合

在实际模拟集成电路设计中，差分对绝不仅是放大器，它还是增益、共模输入范围（ICMR）、线性度、噪声以及功耗之间剧烈冲突的博弈场。

#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*设计考量*], [*增大尾电流 $I_("SS")$*], [*增大负载电阻 $R_D$*], [*增大沟道宽度 $W$*], [*增大沟道长度 $L$*],
      [小信号差分增益 $], [A_v], [$], [增加（$prop sqrt(I_("SS"))$）], [线性增加（$prop R_D$）],
      [*输入共模上限 $V_("ic", max )$*], [恶化（$R_D$ 静态压降变大）], [严重恶化（静态压降增大）], [不变], [不变],
      [*输入共模下限 $V_("ic", min )$*], [恶化（尾电流源压降增加）], [不变], [改善（$V_("ov")$ 降低）], [恶化（$V_("ov")$ 增大）],
      [*输入折合热噪声*], [降低（$g_m$ 增大）], [降低（抑制相对比重）], [降低（$g_m$ 增大）], [不变],
      [*随机失配 $sigma (V_("OS"))$*], [影响微弱（主要取决于 $V_("ov")$）], [改善电流失配贡献], [改善（$prop 1\/ sqrt("WL")$）], [显著改善（$prop 1\/ sqrt("WL")$）],
      [*输入截止频率/带宽*], [增加（跨导增大，带载能力强）], [降低（输出节点时间常数增大）], [降低（栅寄生电容增大）], [严重降低（栅电容剧增）],
    )
  )
]


=== 常见误解与陷阱

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *误解 1：只要差分放大器的共模抑制比（CMRR）极高，电路就能完全免疫电源轨上的纹波与噪声。*]
]


这是工程初学者最易混淆的概念之一。CMRR 衡量的是*输入共模信号*转化为*差分输出信号*的抑制能力，其定义为：
$ "CMRR" = | frac(A_("dm"), A_("cm"-"dm")) | $
而电源轨噪声向差分输出的泄漏，由*电源抑制比（PSRR）*刻画：
$ "PSRR" = | frac(A_("dm"), A_("dd"-"dm")) | = | frac( Delta V_("out","diff") \/ Delta V_( "in" ,"diff"), Delta V_("out","diff") \/ Delta V_("DD")) | $
在单端输出的差分放大器中，即使差分输入端对共模信号做到了完美的差分对称（CMRR 趋近于无穷大），电源电压 $V_("DD")$ 上的纹波仍然会直接通过负载电阻 $R_D$ 几乎无衰减地耦合到输出节点。此时 CMRR 极高，但负电源抑制比（PSRR）极其低下。切勿将共模输入抑制与电源纹波抑制混为一谈。

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *误解 2：在噪声受限的设计中，只要一味加大尾电流 $I_("SS")$，就一定能单调降低放大器的总等效输入噪声。*]
]


加大尾电流 $I_("SS")$ 确实会按 $sqrt(I_("SS"))$ 提高输入对管的跨导 $g_m$，使得输入晶体管的通道热噪声谱密度 $4 k T gamma \/ g_m$ 减小。然而：
1. 若要保持输入共模上限不恶化，必然要同比例缩减负载电阻 $R_D$ 的阻值，导致差模增益下降，使得后级电路折合到输入端的噪声急剧恶化。
2. 增大 $I_("SS")$ 会迫使管子在固定尺寸下工作在更深的强反型区，过驱动电压 $V_("ov")$ 增加。若为了维持 $V_("ov")$ 不变而同步增大晶体管面积，输入栅极电容将大幅上升，导致源阻抗带来的输入电流噪声在宽带系统中转变为严重的等效电压噪声。
3. 纯粹增加电流对闪烁噪声（$1\/f$ 噪声）毫无改善作用，因为闪烁噪声主要受栅极物理面积 $W L$ 控制（$overline(v_(n,1\/f)^2) prop frac(K, C_("ox") W L f)$）。在低频生物医疗或精密传感场景下，盲目加大尾电流只是徒增功耗，对主导的低频 $1\/f$ 噪声无济于事。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.9 练习

以下题目均基于前述教学基准工艺参数：$V_("DD") = 1.2 "V"$，$V_("th") = 0.4 "V"$，$mu _n C_("ox") = 200 "μA/V" ^2$，$lambda = 0.1 "V" ^(-1)$（除题中另有专门补充假设外）。

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.1]] #h(5pt) 考虑一个由阻性负载构成的对称 NMOS 差分对。已知尾电流源 $I_("SS") = 400 "μA"$，两管静态过驱动电压设计为 $V_("ov") = 0.2 "V"$，负载电阻 $R_D = 2.5 "kΩ"$。忽略沟长调制效应，计算：（1）静态时单管漏极电流 $I_D$ 及输入管跨导 $g_m$；（2）差分输入、差分输出时的小信号差模电压增益 $A_(v,"diff")$；（3）差分输入、单端输出时的小信号电压增益 $A_(v,"se")$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.2]] #h(5pt) 设一差分对采用电流镜有源负载，输入晶体管跨导为 $g_m = 2 "mS"$。已知该工艺下有源负载管与输入管的沟长调制系数均退化为 $lambda = 0.05 "V" ^(-1)$。若静态工作电流为每管 $I_D = 200 "μA"$，计算单管小信号输出阻抗 $r_o$ 以及该放大器的差模电压增益（给出绝对数值及 $"dB"$ 数）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.3]] #h(5pt) 一阻性负载差分对中，$R_D = 5 "kΩ"$。由于非理想偏置，其实际尾电流源内阻为有限值 $R_("tail") = 25 "kΩ"$。若测得该电路的单端差模增益为 $|A_("dm","se")| = 2.5$。计算该放大器的单端共模增益 $A_("cm","se")$，并由此求出此时单端输出下的共模抑制比 $"CMRR"$（给出数值与 $"dB"$ 值）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.4]] #h(5pt) 考虑一个对称 NMOS 差分对，已知输入管跨导 $g_m = 2 "mS"$，热噪声系数 $gamma = 2\/3$，工作温度取室温 $T = 300 "K"$（已知玻尔兹曼常数 $k approx 1.38 times 10^(-23) "J/K"$，室温热电压对应 $4 k T approx 1.66 times 10^(-20) "J"$）。忽略负载电阻的热噪声，求该差分对由两输入管构成的等效输入热噪声电压谱密度（单位为 $"nV" \/ sqrt( "Hz" )$）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.5]] #h(5pt) 某工艺的阈值电压失配常数假设为 $A_("Vth") = 4 "mV" dot "μm"$。比较两种不同版图面积下输入对管阈值电压失配的标准差：（1）$W L = 4 "μm" ^2$；（2）$W L = 16 "μm" ^2$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.6]] #h(5pt) 考虑一个由理想阻性负载构成的 NMOS 差分放大器，已知 $V_("DD") = 1.2 "V"$，$V_("th") = 0.4 "V"$。输入晶体管偏置在过驱动电压 $V_("ov") = 0.2 "V"$，要求尾电流源管能够正常饱和工作所需的最小两端压降为 $V_("dsat") = 0.2 "V"$，且负载电阻上的静态直流压降为 $0.3 "V"$。求为了保证所有晶体管均维持在饱和区，输入共模电压 $V_("ic")$ 的允许摆动范围（即 $V_("ic", min )$ 与 $V_("ic", max )$）。]



=== 答案要点

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.1]] #h(5pt) ]

- 静态电流平分：每管流过 $I_D = I_("SS")\/2 = 200 "μA"$。
- 输入管跨导：$g_m = frac(2 I_D, V_("ov")) = frac(2 times 200 "μA" , 0.2 "V" ) = 2 "mS"$。
- 差分增益：$A_(v,"diff") = -g_m R_D = -2 "mS" times 2.5 "kΩ" = -5$。
- 单端输出增益为差分增益的一半：$A_(v,"se") = - frac(1, 2) g_m R_D = -2.5$。

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.2]] #h(5pt) ]

- 单管内阻：$r_o = frac(1, lambda I_D) = frac(1, 0.05 "V" ^(-1) times 200 "μA" ) = 100 "kΩ"$。
- 有源负载差模增益由输出端并联阻抗决定：$R_("out") = r_("on") || r_(op) = 50 "kΩ"$。
- 差模增益：$|A_v| = g_m (r_("on") || r_(op)) = 2 "mS" times 50 "kΩ" = 100$。
- 转换为分贝值：$20 log _(10)(100) = 40 "dB"$。

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.3]] #h(5pt) ]

- 单端共模增益公式：$A_("cm","se") approx - frac(R_D, 2 R_("tail") + 1\/g_m)$。在常规强反型弱衰减条件下，忽略 $1\/g_m$（此时 $1\/g_m = 1 "kΩ" << 2 R_("tail") = 50 "kΩ"$），有：
$ A_("cm","se") approx - frac(R_D, 2 R_("tail")) = - frac(5 "kΩ" , 2 times 25 "kΩ" ) = -0.1 $
- 共模抑制比：
$ "CMRR" = | frac(A_("dm","se"), A_("cm","se")) | = frac(2.5, 0.1) = 25 $
- 转换为分贝：$20 log _(10)(25) approx 28 "dB"$。

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.4]] #h(5pt) ]

- 单个 NMOS 沟道热噪声电流谱密度为 $frac( overline(i_n^2) , Delta f) = 4 k T gamma g_m$。
- 两个无关的输入管噪声折合至输入端，噪声功率直接相加：
$ frac( overline(v_(n, "in" )^2) , Delta f) = frac(2 times (4 k T gamma g_m), g_m^2) = frac(8 k T gamma , g_m) $
- 代入数值：
$ frac( overline(v_(n, "in" )^2) , Delta f) = frac(2 times (1.66 times 10^(-20) "J" ) times (2\/3), 2 times 10^(-3) "S" ) = frac(2.213 times 10^(-20), 2 times 10^(-3)) approx 1.107 times 10^(-17) frac( "V" ^2, "Hz" ) $
- 开方得到输入等效电压谱密度：
$ v_(n, "in" ) = sqrt(1.107 times 10^(-17)) approx 3.32 times 10^(-9) frac( "V" , sqrt( "Hz" ) ) = 3.32 frac( "nV" , sqrt( "Hz" ) ) $

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.5]] #h(5pt) ]

- 当 $W L = 4 "μm" ^2$ 时：
$ sigma ( Delta V_("th")) = frac(4 "mV" dot "μm" , sqrt(4 "μm" ^2) ) = frac(4, 2) "mV" = 2 "mV" $
- 当 $W L = 16 "μm" ^2$ 时：
$ sigma ( Delta V_("th")) = frac(4 "mV" dot "μm" , sqrt(16 "μm" ^2) ) = frac(4, 4) "mV" = 1 "mV" $

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.6]] #h(5pt) ]

- 输入共模下限：必须保证尾电流管处于饱和区，且输入管自身满足开启偏置：
$ V_("ic", min ) = V_("tail","sat") + V_("GS1") = V_("dsat") + V_("th") + V_("ov") = 0.2 "V" + 0.4 "V" + 0.2 "V" = 0.8 "V" $
- 输入共模上限：要求输入管漏源电压满足 $V_("DS1") >= V_("ov")$，即 $V_D - V_( "in" ) >= -V_("th") => V_( "in" ) <= V_D + V_("th")$。
已知输出端直流电平为 $V_D = V_("DD") - I_D R_D = 1.2 "V" - 0.3 "V" = 0.9 "V"$。
根据饱和条件计算的理论上限为：
$ V_("ic", max ) = V_D + V_("th") = 0.9 "V" + 0.4 "V" = 1.3 "V" $
但因为整个电路的物理供电电源轨为 $V_("DD") = 1.2 "V"$，输入信号电压不可能超出电源轨自身，因此输入共模上限受到电源轨的硬截断限制为 $1.2 "V"$。
结论：$V_("ic", min ) = 0.8 "V"$，理论上限为 $1.3 "V"$（受电源轨限制为 $1.2 "V"$）。


#pagebreak()

= 第 3 章 负反馈、频率补偿与运算放大器


#context [#metadata((id: "analog.feedback-stability", vol: "vol1", volume: "卷一 模拟基础", chapter: "第 3 章 负反馈、频率补偿与运算放大器", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.feedback-stability")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.feedback-stability ↗]]]]
在前两章里，我们已经学会用单管 Cascode（共源共栅）挤出 $70 "dB"$ 以上的开环电压增益，也学会用差分对把环境共模干扰拒之门外。读到这里，很多初学者会兴冲冲地把一只增益为 $A_0 = 3000$ 的差分放大器直接接进传感器链路，指望把 $0.1 "mV"$ 的输入精确放大成 $300 "mV"$。

遗憾的是，这颗开环放大器一旦流片上电，几乎立刻沦为废品：芯片从室温升到 $100 degree "C"$，或者换一片慢工艺角（SS）晶圆，晶体管跨导 $g_m$ 与输出阻抗 $r_o$ 轻松漂移 $plus.minus 30% tilde.op plus.minus 50%$，你的增益可能瞬间跌到 $1600$ 或飙到 $4500$；更糟的是，输入只要偏离平衡点几毫伏，输出就会一头撞死在电源轨上。

*开环晶体管放大器是一匹力气巨大却毫无准头的野马；只有套上“负反馈（Negative Feedback）”的缰绳，它才能变成精密可靠的测量仪器。* 但天下没有白吃的午餐——负反馈在驯服增益漂移的同时，也埋下了一颗定时炸弹：如果信号绕环路跑一圈攒够了 $180 degree$ 相位滞后，温顺的放大器会当场变脸成失控的自激振荡器。本章我们就把“反馈稳定性—米勒极点分裂—OTA 与两级运放拓扑选择”这条模拟电路最核心的脊梁骨彻底打通。

== 3.1 负反馈的交易：用多余增益换精准度，却怕相位倒戈

考察图 11(a) 所示的标准负反馈闭环。前向通道是一只高增益但参数粗糙的开环放大器 $A(s)$，反馈网络 $beta$ 则由硅片上极度精准的无源电容比（如 $beta = C_1 \/ (C_1 + C_2)$，匹配精度轻松优于 $0.1%$）或电阻比构成。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_11-feedback-loop.svg", width: 98%),
    caption: [负反馈闭环框图、环路断开测量（STB）与稳定相位裕度定义]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么闭环增益只听反馈系数 $beta$ 的话，不再怕晶体管乱飘？*]

许多教材直接抛出闭环公式，让我们用三行最朴素的加减法把它慢镜头推出来：
1. *写出减法器误差电压*：送到放大器门口的净输入不再是 $V_( "in" )$，而是输入与反馈抽样的差值：$V_e(s) = V_( "in" )(s) - beta V_( "out" )(s)$。
2. *乘上前向开环增益*：输出电压等于误差乘开环增益：$V_( "out" )(s) = A(s) V_e(s) = A(s)[V_( "in" )(s) - beta V_( "out" )(s)]$。
3. *移项合并 $V_( "out" )$*：把含 $V_( "out" )$ 的项移到左边得 $[1 + A(s) beta ] thin V_( "out" )(s) = A(s) V_( "in" )(s)$，两边同除即得负反馈第一公式：
$ A_( "cl" )(s) = frac(V_( "out" )(s), V_( "in" )(s)) = frac(A(s), 1 + A(s) beta ) = frac(1, beta ) dot frac(T(s), 1 + T(s)) $
这里 $T(s) equiv A(s) beta$ 叫做*环路增益（Loop Gain）*，即信号绕整个闭合环路跑一整圈所经历的净放大倍数。
- *极限自检*：当 $|T(s)| >> 1$ 时（例如 $A_0 = 1000, beta = 0.5 => T_0 = 500$），因子 $frac(T, 1+T) = frac(500, 501) approx 0.998$！哪怕温度变化让开环增益 $A_0$ 腰斩到 $500$（$T_0 = 250$），$frac(250, 251) approx 0.996$，闭环增益仅仅微动了 *$0.2%$*！这正是负反馈的本质：*挥霍廉价的高开环增益，换取由无源比值 $1\/ beta$ 锁死的超高确定性与高线性度。*
]


=== 相位倒戈与相位裕度（Phase Margin）

仔细盯着上面闭环公式的分母 $1 + T(j omega )$。在低频段，$T(j omega )$ 是正实数，$1 + T$ 比 $1$ 大得多，反馈确实在“帮倒忙式地削弱误差”（负反馈）。

然而放大器内部每一个高阻节点都挂着寄生电容 $C$，构成低通极点 $frac(1, 1 + s R C)$。每跨过一个极点频率，不仅增益按 $-20 "dB/dec"$ 下滑，还会累积最高 *$-90 degree$ 的相位滞后*。如果有两个或三个极点凑在交越频率之前，某个角频率 $omega _(180)$ 处的总相移就会恰好攒够 $-180 degree$！

记住欧拉公式 $e^(-j 180 degree ) = -1$：一旦 $angle T(j omega ) = -180 degree$，减法器门口原本用来“相减抵消”的负号，跟环路滞后半周期带来的负号*负负得正*，负反馈当场叛变成*正反馈*！如果在此时环路增益的模值 $|T(j omega _(180))| >= 1$，分母 $1 + (-1) = 0$，不需要任何外部输入，一丁点热噪声就会在环路里越滚越大，放大器彻底失控自激。

要保住性命，唯一准则是在*相位跌到 $-180 degree$ 之前，先把环路增益 $|T(j omega )|$ 压到 $1$（$0 "dB"$）以下*。定义 $|T(j omega _u)| = 1$ 的频点为单位增益交越角频率 $omega _u$（对于 $beta = 1$ 的单位增益缓冲，即为运放的 $"UGBW"$），则此时距离 $-180 degree$ 自激红线的安全角度余量就是*相位裕度（Phase Margin, PM）*：

$ "PM" = 180 degree + angle T(j omega _u) $

#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*相位裕度 PM*], [*二阶闭环等效阻尼比 $zeta$*], [*单位阶跃过冲（Overshoot）*], [*工程评价与适用边界*],
      [$<= 0 degree$], [$<= 0$], [持续等幅或发散振荡], [完全失稳，电路报废],
      [$30 degree$], [$approx 0.28$], [$approx 40%$（剧烈多拍振铃）], [建立极慢，严禁用于精密链路],
      [$45 degree$], [$approx 0.42$], [$approx 23%$（明显过冲回摆）], [教科书底线，量产裕量严重不足],
      [*$60 degree$*], [*$approx 0.59$*], [*$approx 8.5%$（快且干净）*], [*工业界黄金目标：速度与稳定最佳甜点*],
      [$75 degree$], [$approx 0.80$], [$< 2%$（几乎无过冲）], [最差工艺角保底安全舒适区],
    )
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *把运放接成闭环跟随器，直接跑一次 AC 扫频看 $V_( "out" )\/V_( "in" )$ 的相位，就能读出相位裕度 PM？*]

*错得离谱！* 这是仿真新手十有八九会踩的第一大坑。相位裕度定义在*开环环路增益 $T(j omega ) = A(j omega ) beta$* 上，而不是闭环传递函数 $A_( "cl" )(j omega )$ 上！一旦接成闭环直接测输入到输出，在直流处相位是 $0 degree$，在交越频率附近读到的根本不是 $angle T(j omega )$。正确做法是在保持真实直流偏置工作点不断开的前提下，在反馈环路中插入理想交流断点探针（如 Spectre 的 iprobe / Middlebrook STB 稳定性分析），直接绘制开环 $T(j omega )$ 的幅频与相频曲线来读取 PM。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.2 Miller 频率补偿：一只小电容如何让两个极点“反向分家”？

为什么单级放大器天然稳定，而一上两级运放就十有八九振荡？

算一笔简单的极点账就清楚了。单级运放只有输出端一个高阻节点，哪怕极点把相位拉到极限也只滞后 $-90 degree$，永远到不了 $-180 degree$（天然 $"PM" >= 90 degree$）。而两级运放（第一级高增益差分级 + 第二级大摆幅共源级）天生拥有*两个高阻节点*：
- 第一级输出节点：$R_1 approx 100 "kΩ"$，寄生电容 $C_1 approx 0.2 "pF"$，未补偿极点 $f_("p1", "raw" ) = frac(1, 2 pi R_1 C_1) approx 8.0 "MHz"$；
- 第二级输出节点：$R_2 approx 20 "kΩ"$，外部负载电容 $C_L = 10 "pF"$，未补偿极点 $f_("p2", "raw" ) = frac(1, 2 pi R_2 C_L) approx 0.80 "MHz"$。

假定两级总直流增益为 $A_0 = A_1 A_2 = 50 times 40 = 2000$（$66 "dB"$）。在增益还没跌完这 $66 "dB"$ 之前，两个都在几兆赫兹以内的极点早已合力把相位踹到了 $-175 degree$ 附近——一旦接成 $beta = 1$ 单位反馈，相位裕度不到 $5 degree$，上电即狂振！

最笨的办法是在输出端硬挂一只几百皮法的巨型电容强压主极点，既浪费芯片面积又把带宽拖成蜗牛。1960 年代集成运放先驱发现了一个四两拨千斤的妙招：*在第二级高增益反相放大管的输入（节点 1）与输出（节点 2）之间，跨接一只仅几皮法的 Miller 补偿电容 $C_c$*，如图 12 所示。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_12-miller-split.svg", width: 98%),
    caption: [两级运放Miller 电容极点分裂、RHP Zero成因与Nulling Resistor Rz 机制]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么加了一只电容 $C_c$，主极点 $f_("p1")$ 往低频跑，次极点 $f_("p2")$ 反而往高频跑（极点分裂）？*]

直觉上“加电容应该让所有节点变慢”，为什么第二级极点反而变快了？分低频和高频两帧慢镜头看，谜底瞬间揭晓：
1. *低频镜头（为什么 $f_("p1")$ 暴跌）*：第二级是一只增益为 $-g_("m2") R_2$ 的反相放大器。当节点 1 电压上升 $+ Delta v_1$ 时，节点 2 电压反向暴跌 $-(g_("m2") R_2) Delta v_1$。跨在两点之间的电容 $C_c$ 两端承受的总压差高达 $(1 + g_("m2") R_2) Delta v_1$！从第一级往外看，$C_c$ 抽取的充电电流被放大了 $(1 + g_("m2") R_2)$ 倍——仿佛并联了一只容量高达 $C_( "eq" ) approx g_("m2") R_2 C_c$ 的巨无霸电容（*Miller 倍增效应*）。于是主极点被狠狠压低到：
$ omega _("p1") approx frac(1, R_1 (g_("m2") R_2 C_c)) , wide "UGBW" = frac(A_0 omega _("p1"), 2 pi ) approx frac((g_("m1") R_1)(g_("m2") R_2), 2 pi R_1 g_("m2") R_2 C_c) = frac(g_("m1"), 2 pi C_c) $
看！$R_1$、$R_2$、$g_("m2")$ 全都在约分中干净利落地消掉了，单位增益带宽只由第一级跨导 $g_("m1")$ 和 Miller 电容 $C_c$ 决定！
2. *高频镜头（为什么 $f_("p2")$ 反而飙升）*：当频率一路升高越过主极点、来到交越频率 $omega _u$ 附近时，Miller 电容 $C_c$ 的容抗 $1\/( omega C_c)$ 已经变得很小，*近似于一根交流短路线，直接把第二级放大管 $M_2$ 的栅极和漏极绑在了一起*！我们在第 1 章学过：栅漏短接的 MOS 管就是一只“二极管连接管”，从漏极看进去的等效小信号电阻不再是高阻 $R_2$（几十 $"kΩ"$），而是骤降为低阻 *$1\/g_("m2")$*（仅百欧姆量级）！输出负载电容 $C_L$ 面对的驱动内阻从 $R_2$ 缩水成 $1\/g_("m2")$，因此次极点非但没变慢，反而一飞冲天推高到了：
$ omega _("p2") approx frac(g_("m2"), C_L) quad ( "当" C_c >> C_1 "且" C_L >> C_1) $
这就是让无数初学者啧啧称奇的*Pole Splitting（极点分裂）*：一只小小 $C_c$，把原本挤在一团的两个极点一左一右强行劈开！
]


=== RHP Zero 偷袭与 Nulling Resistor $R_z$

Miller 电容虽然神勇，却附赠了一条暗道：在极高频率下，第一级输出的交流电流不仅驱动 $M_2$ 栅极产生正常反相电流 $-g_("m2") v_1$，还会*顺着电容 $C_c$ 直接前馈漏到输出端*，产生同相电流 $+s C_c v_1$。

令输出净驱动电流为零：

$ s C_c v_1 - g_("m2") v_1 = 0 => s_z = + frac(g_("m2"), C_c) $

注意这个致命的*正号*！它落在复平面右侧，叫做*RHP Zero*。普通左半平面零点（$1 + s\/ omega _z$）在抬高增益斜率的同时贡献 $+90 degree$ 超前正相移（帮我们稳住环路，就像第 2 卷 PLL 环路滤波器的串联电阻零点）；而 RHP Zero（$1 - s\/ omega _z$）幅频特性一模一样（把斜率抬平、推迟增益跌破 $0 "dB"$ 的时刻），相频却是反过来的 $angle (1 - j omega \/ omega _z) = - arctan ( omega \/ omega _z)$——*既抬高高频增益又额外倒扣负相移*，双重恶化相位裕度！

破敌之策异常简洁：在 Miller 电容 $C_c$ 支路上串联一只*Nulling Resistor（调零电阻）$R_z$*。列写节点电流平衡方程，零点位置立即变为：

$ s_z = frac(1, C_c ( frac(1, g_("m2")) - R_z)) $

- 若选 *$R_z = frac(1, g_("m2"))$*：括号归零，$s_z -> infinity$，讨厌的前馈 RHP Zero 被直接轰到无穷远处彻底消灭！
- 若选 *$R_z > frac(1, g_("m2"))$*（例如取 $R_z = frac(1, g_("m2")) (1 + frac(C_L, C_c) )$）：分母变负，零点翻身跳进*LHP（左半平面）*，甚至能精准对消次极点 $omega _("p2")$，额外白赚 $15 degree tilde.op 25 degree$ 相位裕度！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 3.1 · 两级 Miller Op-Amp 的补偿电容与 Nulling Resistor 手算]]

设计一颗工作在 $V_( "DD" ) = 1.2 "V"$、驱动片上电容负载 $C_L = 10.0 "pF"$ 的两级 Miller Op-Amp（教学手算模型，忽略寄生 $C_1$）。指标要求：单位增益负反馈（$beta = 1$）下 $"UGBW" = 80.0 "MHz"$，相位裕度 $"PM" >= 65 degree$，且输出大信号压摆率 $"SR" >= 50 "V" \/ "μs"$。试确定：(a) Miller 电容 $C_c$ 与第一级尾电流 $I_( "SS" )$、输入管跨导 $g_("m1")$；(b) 消除 RHP 零点后，为达 $"PM" >= 65 degree$ 所需的第二级跨导 $g_("m2")$ 与 Nulling Resistor $R_z$；(c) 若漏装 $R_z$，相位裕度会被偷走多少度？

*解：*

(a) 先从负载与噪声确定补偿电容：工程经验通常取 $C_c >= 0.2 thin C_L$ 以保证良好极点分裂，此处选 *$C_c = 2.0 "pF"$*。
由大信号压摆率约束（当输入大阶跃使差分对完全转向时，全部尾电流 $I_( "SS" )$ 给 $C_c$ 充电）：

$ "SR" = frac(I_( "SS" ), C_c) >= 50 "V" \/ "μs" => I_( "SS" ) >= 50 "V" \/ "μs" times 2.0 "pF" = 100 "μA" $

留出余量取 *$I_( "SS" ) = 120 "μA"$*（实际 $"SR" = 60 "V" \/ "μs"$，每边支路 $I_("D1",2) = 60 "μA"$）。
由 $"UGBW" = frac(g_("m1"), 2 pi C_c) = 80.0 "MHz"$ 反解第一级跨导：

$ g_("m1") = 2 pi times 80.0 times 10^6 times 2.0 times 10^(-12) = bold(1.005 "mS" ) $

对应跨导效率 $g_("m1")\/I_("D1") = 1.005 "mS" \/ 60 "μA" = 16.8 "V" ^(-1)$（中弱反型区，合情合理）。

(b) 装上 $R_z = 1\/g_("m2")$ 消除 RHP Zero 后，交越处相位裕度近似由次极点决定：

$ "PM" approx 90 degree - arctan ( frac( "UGBW" , f_("p2")) ) >= 65 degree => arctan ( frac( "UGBW" , f_("p2")) ) <= 25 degree $

故要求次极点与交越带宽之比满足 $frac(f_("p2"), "UGBW" ) >= frac(1, tan 25 degree ) approx 2.145$，即 $f_("p2") >= 171.6 "MHz"$。代入 $f_("p2") approx frac(g_("m2"), 2 pi C_L)$：

$ g_("m2") >= 2 pi times 171.6 times 10^6 times 10.0 times 10^(-12) = bold(10.78 "mS" ) $

取整选 *$g_("m2") = 11.0 "mS"$*（$f_("p2") = 175.1 "MHz"$，$"PM" = 90 degree - arctan (80\/175.1) = bold(65.5 degree )$），对应 Nulling Resistor：

$ R_z = frac(1, g_("m2")) = frac(1, 11.0 "mS" ) = bold(90.9 Omega ) $

(c) 若忘记加 $R_z$，RHP Zero 落在 $f_z = frac(g_("m2"), 2 pi C_c) = frac(11.0 "mS" , 2 pi times 2.0 "pF" ) = 875.4 "MHz"$，在 $80 "MHz"$ 交越处白白扣掉：

$ Delta phi _( "RHP" ) = - arctan ( frac(80.0, 875.4) ) approx bold(-5.2 degree ) $

直接把原本达标的 $65.5 degree$ 拉低到 $60.3 degree$；若在慢角高温下 $g_("m2")$ 再下滑 $25%$，PM 将跌破 $55 degree$！

*工程点评：* 注意第二级跨导 $g_("m2") = 11.0 "mS"$ 几乎是第一级 $g_("m1") = 1.0 "mS"$ 的 *$11$ 倍*！这意味着两级 Miller Op-Amp 的绝大部分静态电流都花在第二级“推负载把次极点踢出去”上。另外硅片上多晶硅电阻随工艺漂移 $plus.minus 20%$，而 $1\/g_("m2")$ 随温度漂移方向未必一致；实战中常把 $R_z$ 换成一只*偏置在深线性区的同种沟道 MOS 管*（其导通电阻 $R_( "on" )$ 天然跟踪 $1\/g_("m2")$ 的 PVT 漂移！），实现全工艺角零点精准跟踪。
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.3 OTA 与运算放大器：Folded-Cascode vs 两级 Miller 怎么选？
#context [#metadata((id: "analog.ota-and-opamp", vol: "vol1", volume: "卷一 模拟基础", chapter: "3.3 OTA 与运算放大器：Folded-Cascode vs 两级 Miller 怎么选？", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.ota-and-opamp")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.ota-and-opamp ↗]]]]

初学者阅读论文时常常困惑：为什么有的地方叫 *OTA（Operational Transconductance Amplifier，跨导运算放大器）*，有的地方叫 *Op-Amp（运算放大器）*？两者到底有什么本质区别？

一句话就能切中要害：*看它的输出级怕不怕接电阻负载！*
- *OTA* 的本质是“压控电流源”，靠极高的输出阻抗 $R_( "out" )$（数 $"MΩ"$）换取高电压增益 $A_v = G_m R_( "out" )$。它只适合驱动*片上纯电容负载*（例如开关电容采样级、积分器）；一旦你在输出端并上一只 $2 "kΩ"$ 的低阻负载，高输出阻抗瞬间被短路成 $2 "kΩ"$，增益当场归零崩盘！
- *通用 Op-Amp* 则在后端加了大摆幅或低输出阻抗推挽缓冲级（Class-AB 输出级），哪怕驱动片外电阻或传输线也能维持高开环增益。

在现代低压片上系统（$V_( "DD" ) = 1.0 tilde.op 1.2 "V"$）内部，90% 的负载都是纯电容，出镜率最高的两大主力拓扑正是图 13 对比的*Folded-Cascode OTA*与*两级 Miller Op-Amp*。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_13-folded-vs-twostage.svg", width: 98%),
    caption: [Folded-Cascode OTA 与两级 Miller Op-Amp拓扑及摆幅对比]
  )
]


=== 1. Folded-Cascode OTA：为什么负载电容越大越稳？

在第 1 章例题 1.3 里，Telescopic Cascode 虽然能用单级拿到 $74 "dB"$ 高增益，但在同一条垂直支路上硬叠了 5 层晶体管（尾电流管 + 输入对 + NMOS Cascode + PMOS Cascode 负载），输入共模范围与输出摆幅被挤得喘不过气。

*折叠式 Cascode* 的巧思是“借道折返”：让 NMOS 差分输入对管的漏极电流不再往上串接 NMOS，而是拐弯灌进上方偏置电流更大的 PMOS 共栅管源极，把信号电流*向下折叠*进高阻输出支路。它带来了两大绝活：
1. *输入与输出支路解耦*：输入端只叠 2 层管子，允许极宽的输入共模范围（甚至用 PMOS 输入对直达地电位 GND）；输出端只叠 4 层管子，摆幅提升至 $V_( "DD" ) - 4 V_( "ov" )$。
2. *天然“自补偿”特性*：整颗 OTA 只有*输出端唯一一个高阻节点*（内部折叠节点阻抗约为 $1\/g_(m, "cas" )$，极点远在数百兆赫兹至数 GHz 之外）。因此主极点就是输出节点本身：
$ omega _("p1") = frac(1, R_( "out" ) C_L) , wide "UGBW" = frac(G_m, 2 pi C_L) $
注意分母里的 $C_L$！在两级 Miller Op-Amp 中，$C_L$ 在次极点分母里（*$C_L$ 越大越容易振荡*）；而在单级 Folded-Cascode OTA 中，$C_L$ 自己就是主补偿电容——*外部负载电容 $C_L$ 越大，交越带宽自动内缩，相位裕度反而越高、越稳定！*

=== 2. 全差分放大器的隐形保镖：共模反馈（CMFB）

在高速高精度芯片中，单端输出几乎绝迹，清一色采用*全差分输出*（同时输出 $V_( "out" +)$ 和 $V_( "out" -)$）。此时初学者最容易漏掉一个攸关生死的模块——*共模反馈（Common-Mode Feedback, CMFB）*。

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *差模负反馈已经连好了，为什么没有 CMFB 运放上电必撞轨死机？*]

想象全差分 OTA 的输出节点：上面顶着一只高阻抗 PMOS 恒流源负载 $I_P = 100.0 "μA"$，下面拽着一只高阻抗 NMOS 尾电流支路 $I_N = 100.0 "μA"$。
- 外部主反馈环路只检测两路之差 $(V_( "out" +) - V_( "out" -))$，对两路平均值 $V_( "out,cm" ) = frac(V_( "out" +) + V_( "out" -), 2)$ *完全失明*！
- 真实硅片上上下电流镜哪怕只有 $0.5%$ 失配（比如 $I_P = 100.5 "μA"$，而 $I_N = 100.0 "μA"$），多出来的 $Delta I = 0.5 "μA"$ 无处可去，只能灌进数 $"MΩ"$ 的输出节点阻抗 $R_( "out" ) = 2 "MΩ"$：
  $ Delta V_( "out,cm" ) = Delta I times R_( "out" ) = 0.5 "μA" times 2 "MΩ" = +1.0 "V" ！ $
  在 $1.2 "V"$ 电源下，两边输出同时一头撞死在 $V_( "DD" )$ 天花板上，PMOS 管全部跌入深线性区，差模增益瞬间清零！
- *CMFB 就是专门管住共模水位的第二套独立负反馈环路*：用一对高阻平均电阻（或开关电容平均网络）实时测量 $frac(V_( "out" +) + V_( "out" -), 2)$，与目标参考电压 $V_( "CM,ref" ) = 0.60 "V"$ 比较后，动态微调顶部 PMOS 电流源栅压，强迫上下电流精确到皮安级相等！记住：*CMFB 自己也是一个闭环负反馈系统，同样必须做 STB 检查确保共模环路 $"PM" _( "cm" ) >= 60 degree$！*
]


=== 架构选型速查表

#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*维度*], [*Telescopic CascodeOTA*], [*折叠式（Folded-Cascode）OTA*], [*两级 Miller（Two-Stage Miller）*],
      [直流增益量级], [高（$tilde.op g_m^2 r_o^2$，$65 tilde.op 75 "dB"$）], [中高（$60 tilde.op 70 "dB"$）], [极高（$70 tilde.op 90 "dB"$）],
      [最大单端输出摆幅], [窄（$V_( "DD" ) - 5 V_( "ov" )$）], [中（$V_( "DD" ) - 4 V_( "ov" )$）], [*宽（$V_( "DD" ) - 2 V_( "ov" )$）*],
      [补偿电容角色], [负载 $C_L$ 自补偿], [负载 $C_L$ 自补偿], [额外加 $C_c + R_z$ 米勒补偿],
      [电流效率与噪声], [*最高*（无额外折叠支路）], [中（折叠支路多耗一倍电流与噪声）], [中高（第二级耗大电流推 $f_("p2")$）],
      [最擅长战场], [摆幅要求不高的高速开关电容中间级], [宽输入共模的高速采样/积分缓冲], [*低压宽摆幅输出、LDO 误差放大器*],
    )
  )
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 3.2 · Folded-Cascode OTA 与两级运放在 $1.0 "V"$ 低压下的摆幅与功耗对决]]

设先进工艺电源电压降至 $V_( "DD" ) = 1.00 "V"$，所有饱和晶体管均要求保留最小过驱动及裕量 $V_( "dsat" ) = 0.16 "V"$，负载电容 $C_L = 8.0 "pF"$，目标单位增益带宽 $"UGBW" = 100 "MHz"$。(a) 对比单级折叠式 Cascode OTA 与两级 Miller Op-Amp 的全差分峰峰值最大不失真输出摆幅；(b) 求 Folded-Cascode OTA 所需的输入跨导 $g_("m1")$。

*解：*

(a) 单端不失真摆幅 = $V_( "DD" ) - N_( "stack" ) V_( "dsat" )$，全差分峰峰值摆幅为单端的 $2$ 倍：
- *折叠式 Cascode（输出支路叠 4 层饱和管）*：
$ V_( "swing,se" ) = 1.00 - 4 times 0.16 = 0.36 "V" => V_( "swing,diff,pp" ) = 2 times 0.36 = bold(0.72 "V" _( "pp" )) $
- *两级 Miller Op-Amp（第二级共源输出支路仅叠 2 层饱和管）*：
$ V_( "swing,se" ) = 1.00 - 2 times 0.16 = 0.68 "V" => V_( "swing,diff,pp" ) = 2 times 0.68 = bold(1.36 "V" _( "pp" )) $

(b) Folded-Cascode OTA 由负载 $C_L$ 直接设定主极点，$"UGBW" = frac(g_("m1"), 2 pi C_L)$：

$ g_("m1") = 2 pi times 100 times 10^6 times 8.0 times 10^(-12) = bold(5.03 "mS" ) $

*工程点评：* 这道算例一针见血地说明了低压时代的选型铁律：在 $1.0 "V"$ 电源下，两级运放能给出几乎翻倍的满量程信号摆幅（$1.36 "V" _( "pp" )$ vs $0.72 "V" _( "pp" )$），而信号摆幅翻倍意味着信噪比直接白赚 *$+6 "dB"$*！相反，若输入后级是摆幅只需 $0.5 "V" _( "pp" )$ 的超高速流水线残差级，Folded-Cascode OTA 免掉 Miller 电容、结构干净紧凑，速度上限更高。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.4 本章小结与梯度练习

- *负反馈契约*：闭环增益 $A_( "cl" ) = frac(A, 1+A beta ) approx frac(1, beta )$，增益误差约为 $frac(1, |T|)$；稳定性必须在断开环路的 $T(j omega )$ 上核查，确保最差角 $"PM" >= 60 degree$。
- *米勒极点分裂*：跨接 $C_c$ 借密勒倍增将主极点压低（$"UGBW" approx g_("m1")\/(2 pi C_c)$），并在高频将第二级栅漏短接成 $1\/g_("m2")$ 低阻把次极点推高至 $g_("m2")\/(2 pi C_L)$；串联 $R_z = 1\/g_("m2")$ 消除前馈 RHP Zero。
- *拓扑与 CMFB*：单级折叠 OTA 由 $C_L$ 自补偿（$C_L$ 越大越稳），两级 Miller Op-Amp 摆幅高达 $V_( "DD" ) - 2 V_( "ov" )$（$C_L$ 越大越险）；一切全差分高阻输出级必须配备独立稳定的共模反馈（CMFB）。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.1]] #h(5pt) *（直觉：闭环增益精度）* 某开关电容放大器目标闭环增益为 $1\/ beta = 4.000$，要求由开环增益有限引起的闭环静态增益误差不超过 $0.1%$。开环直流电压增益 $A_0$ 至少需要多少 dB？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.2]] #h(5pt) *（直觉：谁怕大电容负载？）* 实验室测试台上，工程师误把输出探头从 $1 "pF"$ 有源探头换成了 $15 "pF"$ 普通无源探头。请问：单级折叠式 Cascode OTA 和两级 Miller 补偿运放中，哪一颗会出现剧烈阶跃振铃甚至起振？为什么？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.3]] #h(5pt) *（直觉：全差分缺 CMFB 的症状）* 某全差分 Folded-Cascode OTA 原理图左右严格对称，但忘记连接 CMFB 控制线（顶部 PMOS 电流源栅极改接固定偏置镜像）。流片后芯片输出端最可能测到什么现象？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.4]] #h(5pt) *（数值计算：米勒补偿参数设计）* 两级 Miller Op-Amp 给定 $g_("m1") = 1.5 "mS"$，$C_c = 3.0 "pF"$，负载 $C_L = 12.0 "pF"$，尾电流 $I_( "SS" ) = 180 "μA"$。求：(a) 单位增益带宽 $"UGBW"$ 与大信号压摆率 $"SR"$；(b) 采用 $R_z = 1\/g_("m2")$ 消零后，若要求单位反馈下 $"PM" = 63.4 degree$（提示：$tan 26.6 degree approx 0.50$），求所需的 $g_("m2")$ 与 $R_z$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.5]] #h(5pt) *（数值计算：调大 $R_z$ 造左半平面零点对消次极点）* 在习题 3.4 的参数（$C_c = 3.0 "pF" , C_L = 12.0 "pF" , g_("m2") = 12.0 "mS"$）下，若故意增大 Nulling Resistor 使生成的*左半平面零点*恰好对消次极点 $omega _("p2") = g_("m2")\/C_L$，此时 $R_z$ 应取多少欧姆？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.6]] #h(5pt) *（实验排障：阶跃响应的前快后慢“双斜率拖尾”）* 一颗采用调大 $R_z$ 产生左半平面零点补偿的两级运放，STB 仿真显示相位裕度高达 $72 degree$；然而跑瞬态阶跃建立仿真时，输出先迅速冲到目标值的 $98%$，随后剩下的 $2%$ 却像蜗牛一样拖了上百纳秒才爬完（Doublet 极零偶极子拖尾）。请解释原因并给出工程对策。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.1]] #h(5pt) 闭环相对误差 $approx frac(1, 1 + A_0 beta ) <= 0.001 => A_0 beta >= 999$。因 $beta = 0.25$，故 $A_0 >= 3996 "V/V"$，换算成对数至少需要 $20 log _(10)(3996) approx bold(72.0 "dB" )$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.2]] #h(5pt) *两级 Miller Op-Amp*会剧烈振铃或起振。因为两级运放的 $"UGBW" approx g_("m1")\/(2 pi C_c)$ 不变，而负载暴增使次极点 $f_("p2") = g_("m2")\/(2 pi C_L)$ 剧烈内缩逼近甚至跌破 $"UGBW"$，吞噬相位裕度；反观单级 Folded-Cascode OTA 的主极点就在输出端，$C_L$ 增大使 $"UGBW" = g_("m1")\/(2 pi C_L)$ 同比例内缩，离高频内部极点更远，反而*更加稳定*。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.3]] #h(5pt) 上下高阻恒流源任何微小工艺/温度电流失配 $Delta I$ 乘以数 $"MΩ"$ 输出阻抗后，都会把两路输出共模电位同时推向 $V_( "DD" )$ 或 GND 饱和撞轨，导致差模小信号增益几乎跌为零。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.4]] #h(5pt) (a) $"UGBW" = frac(1.5 "mS" , 2 pi times 3.0 "pF" ) approx bold(79.6 "MHz" )$；$"SR" = frac(180 "μA" , 3.0 "pF" ) = bold(60.0 "V" \/ "μs" )$。(b) 要求 $90 degree - arctan ( "UGBW" \/f_("p2")) = 63.4 degree => f_("p2") = 2.0 times "UGBW" = 159.2 "MHz"$，故 $g_("m2") = 2 pi f_("p2") C_L = 2 pi times 159.2 times 10^6 times 12 times 10^(-12) = bold(12.0 "mS" )$，Nulling Resistor $R_z = 1\/12.0 "mS" = bold(83.3 Omega )$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.5]] #h(5pt) 令左半平面零点频率 $|s_z| = frac(1, C_c(R_z - 1\/g_("m2"))) = frac(g_("m2"), C_L)$，解得 $R_z = frac(1, g_("m2")) (1 + frac(C_L, C_c) ) = 83.3 Omega times (1 + frac(12, 3) ) = 5 times 83.3 Omega = bold(416.7 Omega )$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.6]] #h(5pt) 工艺与寄生偏差使左半平面零点未能与次极点 $100%$ 重合，在频域形成一对紧挨但不重合的*极零偶极子（Pole-Zero Doublet）*。虽然在波特图上相位小幅鼓包后很快抹平、PM 看似高达 $72 degree$，但在时域拉普拉斯反变换中会残留一项幅值约正比于 $( omega _p - omega _z)\/ omega _p$、衰减时间常数为 $1\/ omega _z$ 的慢指数尾巴，严重毒害 12-bit 以上高精度 ADC 采样建立。对策：高精度快速建立场景优先用 $R_z = 1\/g_("m2")$（或 Cascode 电流缓冲 Ahuja 补偿）把零点推向远高频，避免在带内或交越附近制造低频极零对消。]



#pagebreak()

= 第 4 章 Bandgap 基准与 LDO（Low-Dropout Regulator）：打造芯片里的定海神针


#context [#metadata((id: "analog.bandgap-reference", vol: "vol1", volume: "卷一 模拟基础", chapter: "第 4 章 Bandgap 基准与 LDO（Low-Dropout Regulator）：打造芯片里的定海神针", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.bandgap-reference")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.bandgap-reference ↗]]]]
如果把整颗芯片比作一座精密运转的城市，模数转换器（ADC）是磅秤，锁相环（PLL）是钟楼，运算放大器是加工车间。可再精密的磅秤，如果它手里的“一千克标准砝码”冬天变重、夏天变轻，或者车间电压一开空调就跌掉 $15%$，所有测量数字都将沦为笑话。

在真实的硅片内部，*没有任何一种天然元件是恒定不变的*：外部电池电压会从 $4.2 "V"$ 一路掉到 $3.0 "V"$；环境温度横跨 $-40 degree "C" tilde.op 125 degree "C"$；多晶硅电阻每升温 $100 degree "C"$ 可漂移 $10% tilde.op 20%$；MOS 管阈值电压与迁移率更随温度剧烈下滑。本章我们要解决芯片供电与偏置体系最迷人的两个终极问题：
1. *Bandgap 基准（Bandgap Reference, BGR）*：怎么用两样各自随温度剧烈漂移的元件，“以毒攻毒”拼出一把横跨 $165 degree "C"$ 纹丝不动的 *$1.20 "V"$ 黄金电压标尺*？
2. *LDO（Low-Dropout Regulator, LDO）*：怎么拿着这把微安级基准标尺，在脏乱差的电池/开关电源输入下，为全芯片隔出一片低纹波、负载突变也不塌陷的*干净供电绿洲*？

== 4.1 Bandgap 基准：正温漂与负温漂的精妙对冲

既然单一物理量都会随温度 $T$ 变化，破局之道只能是寻找一个*随温度下降的电压（负温度系数，CTAT）*，再寻找一个*随温度上升的电压（正温度系数，PTAT）*，按恰当权重把它们加在一起，令斜率一正一负精确归零！

幸运的是，在任何标准 CMOS 工艺的衬底和阱之间，都天然寄生着垂直 PNP 双极型晶体管（BJT，连接成基极-集电极接地二极管即可使用），它一个人就同时揣着这两把钥匙。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_14-bandgap-ptat-ctat.svg", width: 98%),
    caption: [CTAT 与 PTAT 温度系数互补合成零温漂 1.20 V Bandgap 基准及启动电路]
  )
]


=== 1. 负温度系数项（CTAT）：PN 结正向导通压降 $V_( "BE" )$

由半导体 PN 结指数方程 $I_C = I_S exp (V_( "BE" ) \/ V_T)$ 反解基射极电压（其中热电压 $V_T = k T\/q$，在室温 $T = 300 "K"$ 下精确等于 $25.85 "mV"$）：

$ V_( "BE" ) = V_T ln ( frac(I_C, I_S) ) $

很多初学者一看公式前头乘着 $V_T prop T$，会误以为 $V_( "BE" )$ 随温度升高而增大。*恰恰相反！* 分母里的反向饱和电流 $I_S prop T^(3+m) exp (- frac(E_g, k T) )$ 受硅带隙能量 $E_g$ 支配，温度每升高一点，本征载流子浓度呈指数级暴增，$ln (I_C\/I_S)$ 的急剧缩水远远压倒了前面 $V_T$ 的线性增长。结果在恒流偏置下，室温附近 $V_( "BE" ) approx 0.72 "V"$ 呈现出非常稳定的*负温度系数*：

$ frac( partial V_( "BE" ), partial T) approx -1.6 "mV/K" quad ( "典型范围" -1.5 tilde.op -1.8 "mV/K" ) $

=== 2. 正温度系数项（PTAT）：两个不同电流密度 PN 结的电压差 $Delta V_( "BE" )$

既然单个 $V_( "BE" )$ 里讨厌的工艺与温度敏感项全藏在饱和电流 $I_S$ 里，怎样才能把 $I_S$ 彻底消掉，只把干净的热电压 $V_T = k T\/q$ 提纯出来？

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么两只大小不同的二极管一相减，所有脏工艺常数瞬间归零？*]

摆放两只结构完全相同的寄生 PNP 二极管：$Q_1$ 只放 $1$ 个单位发射极面积，而 $Q_2$ 用 $m$ 个完全相同的单位管并联（常见取 $m = 8$，摆成 $3 times 3$ 中心放 $Q_1$、周围一圈 8 颗放 $Q_2$ 的完美共质心阵列！）。用顶部 1:1 匹配电流镜向两支路灌入相等电流 $I_1 = I_2 = I$：
1. *写出两管各自的结电压*：由于 $Q_2$ 面积是 $Q_1$ 的 $m$ 倍，其饱和电流严格满足 $I_("S2") = m dot I_("S1")$：
   $ V_( "BE1" ) = V_T ln ( frac(I, I_("S1")) ), wide V_( "BE2" ) = V_T ln ( frac(I, m I_("S1")) ) $
2. *两式相减*：利用高中对数法则 $ln A - ln B = ln (A\/B)$：
   $ Delta V_( "BE" ) = V_( "BE1" ) - V_( "BE2" ) = V_T ln ( frac(I \/ I_("S1"), I \/ (m I_("S1"))) ) = V_T ln (m) = frac(k T, q) ln (m) $
3. *惊叹这一刻的物理纯净度*：电流 $I$ 约掉了！与掺杂浓度和温度指数纠缠的饱和电流 $I_("S1")$ 也*连根约掉了*！剩下的三个字母里，$k$ 是玻尔兹曼常数，$q$ 是单个电子电荷，$m$ 是版图上数出来的整数个数（$8$）。它的温度斜率只由宇宙基本物理常数决定：
   $ frac( partial V_T, partial T) = + frac(k, q) approx +0.08617 "mV/K" $
- *极限自检*：当 $m = 1$（两管面积一模一样）时，$ln (1) = 0 => Delta V_( "BE" ) = 0$，合理；当 $T -> 0 "K"$ 绝对零度时，$Delta V_( "BE" ) -> 0$，纯粹正比于绝对温度（PTAT）！
]


=== 3. 拼出零温漂的神奇数字 $1.205 "V"$

现在账本一目了然：$V_( "BE" )$ 每开尔文跌 $-1.60 "mV"$，而裸热电压 $V_T$ 每开尔文只涨 $+0.0862 "mV"$（矮了约 $18.6$ 倍）。我们只需用无源电阻比值把 $Delta V_( "BE" )$ 放大 $M_( "gain" )$ 倍，再叠加上一个 $V_( "BE" )$：

$ V_( "REF" )(T) = V_( "BE" )(T) + K dot V_T(T), wide K = frac(R_2, R_1) ln (m) $

令室温 $T_0 = 300 "K"$ 处总温度导数为零：

$ frac( partial V_( "REF" ), partial T) = -1.60 "mV/K" + K times (+0.08617 "mV/K" ) = 0 => K approx bold(18.57) $

代回室温数值核算合成出的总电压：

$ V_( "REF" )(300 "K" ) approx 0.725 "V" + 18.57 times 0.02585 "V" approx 0.725 "V" + 0.480 "V" = bold(1.205 "V" ) $

这绝不是巧合——$1.205 "V"$ 恰好对应硅材料外推至绝对零度时的带隙宽度电压 $E_("g0")\/q$，“Bandgap Reference（Bandgap 基准）”正由此得名！由于 $V_( "BE" )(T)$ 还带有一点微弱的 $T ln T$ 高阶弯曲，一阶抵消后的图 14(a) 绿线呈现一条中心在室温拱起的极平缓抛物线，在 $-40 degree "C" tilde.op 125 degree "C"$ 全温区内总波动约 $2 tilde.op 4 "mV"$（温度系数约 $15 tilde.op 25 "ppm/" degree "C"$）。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.2 简并零电流死点（Startup）与低压 Sub-1V Bandgap 演进

读懂了 $1.205 "V"$ 的合成公式，如果你只画好核心环路就直接送去流片，回片上电后极大概率会测到 *$V_( "REF" ) = 0.00 "V"$*！

原因藏在图 14(b) 的自偏置再生曲线里：为了让基准电流完全摆脱外部电源 $V_( "DD" )$ 的波动，带隙核心用运算放大器把左右两个节点电位钳成相等（$V_X = V_Y$），迫使电阻 $R_1$ 上产生自举 PTAT 电流 $I_( "PTAT" ) = frac(V_T ln m, R_1)$。然而在 $I_1 = I_2 = 0$ 原点处，左右节点电压也严格相等（$0 = 0$），所有 MOS 管关断、所有二极管零电流——这也是一个*完全合法的稳定平衡死点*！

因此，*任何自偏置基准源与恒跨导偏置电路，都必须配备可靠的启动电路（Startup Circuit）*：
1. 上电瞬间检测到核心偏置电流为零，启动管强行向误差放大器或电流镜栅极拽走一股启动电流，把电路“踢”离原点死区；
2. *更关键的第二条铁律*：一旦核心正常建立起 $I_( "PTAT" )$，检测节点翻转，*必须把启动支路彻底关死（零残余注入电流）*——否则在高温或极端电压角下，关不干净的启动电流会直接污染黄金基准值！

此外，当先进工艺电源降到 $V_( "DD" ) = 0.9 "V"$ 时，连 $1.205 "V"$ 都比电源还高，传统电压相加型带隙根本摆不下！现代芯片普遍改用 *Banba 电流求和型亚 1 V Bandgap 基准*：不直接叠电压，而是先把负温漂电流 $I_( "CTAT" ) = V_( "BE" ) \/ R_a$ 与正温漂电流 $I_( "PTAT" ) = Delta V_( "BE" ) \/ R_b$ 在同一节点*按电流相加*，流过一只缩放输出电阻 $R_3$，就能自由定制出 $0.60 "V"$ 或 $0.50 "V"$ 的任意低压零温漂基准！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 4.1 · 经典运放钳位型 Bandgap 基准参数手算与失调敏感度]]

采用发射极面积比 $m = 8$ 的寄生 PNP 对管设计 Bandgap 基准。室温 $T = 300 "K"$ 下 $V_T = 25.85 "mV"$，单管偏置在 $10 "μA"$ 时 $V_( "BE1" ) = 0.725 "V"$，$partial V_( "BE" )\/ partial T = -1.60 "mV/K"$。(a) 求 $Delta V_( "BE" )$，以及为设定支路 PTAT 电流 $I = 10.0 "μA"$ 所需的电阻 $R_1$；(b) 求实现 $300 "K"$ 零温度斜率所需的串联电阻 $R_2$ 与输出电压 $V_( "REF" )$；(c) 若钳位运放存在 $V_( "os" ) = +2.0 "mV"$ 输入失调电压，输出基准会被打偏多少毫伏？

*解：*

(a) 面积比 $m = 8$，$ln (8) = 2.0794$：

$ Delta V_( "BE" ) = 25.85 "mV" times 2.0794 = bold(53.75 "mV" ) $

$ R_1 = frac( Delta V_( "BE" ), I) = frac(53.75 "mV" , 10.0 "μA" ) = bold(5.375 "kΩ" ) $

(b) 由零斜率权重 $K = frac(R_2, R_1) ln (8) = frac(1.60, 0.08617) = 18.568$ 解出电阻比与 $R_2$：

$ frac(R_2, R_1) = frac(18.568, 2.0794) = bold(8.930) => R_2 = 8.930 times 5.375 "kΩ" = bold(48.00 "kΩ" ) $

$ V_( "REF" ) = V_( "BE1" ) + I dot R_2 = 0.725 "V" + 10.0 "μA" times 48.00 "kΩ" = bold(1.205 "V" ) $

(c) *触目惊心的失调放大效应*：钳位运放的输入失调 $V_( "os" )$ 直接叠在原本仅 $53.75 "mV"$ 的小电压 $Delta V_( "BE" )$ 上，被相同的电阻比 $(1 + R_2\/R_1)$ 一并放大（严算支路：$V_( "REF" ) = V_( "BE1" ) + frac(R_2, R_1) ( Delta V_( "BE" ) + V_( "os" ))$）：

$ Delta V_( "REF,err" ) approx frac(R_2, R_1) V_( "os" ) = 8.93 times 2.0 "mV" = bold(+17.9 "mV" ) quad (+1.48%！) $

*工程点评：* 看到 (c) 的数字，你就彻底明白了带隙设计的第一大死穴：*区区 $2 "mV"$ 的运放随机失调，居然在基准输出端被放大了近 $9$ 倍，炸出 $18 "mV"$ 的巨型偏差（远超温度弯曲本身）！* 工程上克服它的三件法宝是：① 增大面积比 $m$（或串联两级结）抬高 $Delta V_( "BE" )$ 基数；② 放大器输入对管采用大沟长、大面积（遵循 Pelgrom 定律压低 $sigma (V_( "os" ))$）或引入斩波稳定（Chopper Stabilization）实时消失调；③ 出厂熔丝/寄存器单温点修调（Trimming）。
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.3 LDO（Low-Dropout Regulator）：移动的双极点与中频 PSRR 谷底
#context [#metadata((id: "analog.ldo-regulator", vol: "vol1", volume: "卷一 模拟基础", chapter: "4.3 LDO（Low-Dropout Regulator）：移动的双极点与中频 PSRR 谷底", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.ldo-regulator")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.ldo-regulator ↗]]]]

有了微安级、高内阻的带隙标尺 $V_( "REF" )$，我们还不能拿它直接给耗电几十毫安的射频 VCO 或 ADC 供电——只要被抽走 $1 "mA"$，基准电压就立刻塌陷。我们需要雇一名强壮的“水坝闸门工”：*LDO（Low-Dropout Regulator）*，如图 15(a) 所示。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_15-ldo-loop-psrr.svg", width: 98%),
    caption: [LDO（Low-Dropout Regulator）双极点环路、负载阶跃瞬态跌落与全频段 PSRR 分区]
  )
]


误差放大器（EA）盯紧分压采样点 $beta V_( "OUT" ) = frac(R_2, R_1 + R_2) V_( "OUT" )$ 与基准 $V_( "REF" )$ 的差值，动态调节顶部巨型 PMOS 功率调整管（Pass Transistor）$M_p$ 的栅极电压，在负载电流 $I_( "LOAD" )$ 剧烈变化时维持恒定输出：

$ V_( "OUT" ) = (1 + frac(R_1, R_2) ) V_( "REF" ) $

为节省功耗，输入与输出的压差（Dropout Voltage，$V_( "DO" ) = V_( "IN" ) - V_( "OUT" )$）往往被压缩到仅 *$100 tilde.op 200 "mV"$*。这意味着功率管 $M_p$ 的宽长比必须做得极其庞大（$W$ 常达数毫米！），栅极寄生电容 $C_( "gate" )$ 高达数十皮法。于是，一场凶险的稳定性危机悄然成形。

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么普通运放在满载时最难稳，而外接大电容型 LDO 偏偏在“零负载睡眠态”最容易自激振荡？*]

数一数图 15(a) 反馈环路里的两个低频极点：
1. *内部栅极极点 $omega _(p, "gate" ) = frac(1, R_( "ea" ) C_( "gate" ))$*：误差放大器输出阻抗 $R_( "ea" )$ 很大，功率管栅电容 $C_( "gate" )$ 也很大，这个极点常落在几十千赫兹到几兆赫兹。
2. *输出负载极点 $omega _(p, "out" ) = frac(1, R_( "out,pass" ) C_( "OUT" ))$*：这里功率管的小信号输出电阻 $R_( "out,pass" ) = r_(o,p) approx frac(1, lambda I_( "LOAD" ))$ 与负载电流成*反比*！
   - 当芯片全速运转（*重载 $I_( "LOAD" ) = 50 "mA"$*）时，$r_(o,p)$ 很小（仅数十欧姆），输出极点或内部极点拉得很开，环路安然无恙；
   - 一旦芯片切入待机休眠（*轻载 $I_( "LOAD" ) = 10 "μA"$，缩水 $5000$ 倍！*），$r_(o,p)$ 暴涨 $5000$ 倍，输出极点从远端一路狂奔内缩（或者在片外微法级大电容为主极点的传统 LDO 中，主极点随轻载左移的同时功率管跨导 $g_("mp") prop sqrt(I_( "LOAD" ))$ 衰减得比极点慢，或与内部栅极极点撞车）——*两个低频极点双双落进交越频率以内，相位直奔 $-180 degree$，LDO 在待机夜深人静时突然自激振荡！*
- *工程铁律*：验证任何一颗 LDO 的稳定性（STB），*绝不能只跑额定满载电流*，必须横扫从最小漏电极限（$I_( "LOAD" ) = 0 \/ 1 "μA"$）到峰值满载（$I_( "max" )$）的对数全电流网格，外加全 PVT 工艺角！
]


=== 电源抑制比（PSRR）的三段接力赛

给敏感的 VCO 或高精度 ADC 供电时，我们买 LDO 最看重的指标是它能把上游开关电源（DC-DC Buck）在 $1 "MHz" tilde.op 10 "MHz"$ 处的几十毫伏开关纹波挡掉多少分贝——这就是*电源抑制比（Power-Supply Rejection Ratio, PSRR）*。对照图 15(b)，全频段 PSRR 由三支队伍分段接力：

1. *低频段（DC $tilde.op$ 数十 kHz）：靠误差放大器高环路增益*。只要环路增益 $|T(j omega )|$ 高达 $60 "dB"$，任何试图漏到输出端的低频电源起伏都会被 EA 反向拧动功率管栅极强行抹平。
2. *中频危险谷底（数百 kHz $tilde.op$ 数 MHz）：最脆弱的交接棒真空期！* 频率越过 LDO 环路单位增益带宽 $omega _u$ 后，误差放大器已经反应不过来（$|T| < 1$），主动抑制能力清零；偏偏此时输出去耦电容 $C_( "OUT" )$ 的容抗 $1\/( omega C_( "OUT" ))$（加上封装寄生电感 ESL/电阻 ESR）还没低到足以把纹波旁路接地——结果在 $1 tilde.op 10 "MHz"$ 处出现深深的 *PSRR 劣化谷底*，恰好撞在前端 DC-DC 开关频率及其谐波上！
3. *远高频段（数十 MHz 以上）：靠片上/片外去耦电容 $C_( "OUT" )$ 无源分压旁路*。频率极高时低感去耦电容近似交流短路接地，但若选用了寄生串联电感（ESL）过大的片外电容，越过自谐振点后电容变电感，高频 PSRR 会再次反弹恶化。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 4.2 · 片上无片外电容（Capless）LDO 的负载阶跃跌落与压差核算]]

某片上 Capless LDO 直接为数字/混频模块供 $V_( "OUT" ) = 1.00 "V"$，输入电源 $V_( "IN" ) = 1.15 "V"$（允许最小压差 $V_( "DO" ) = 150 "mV"$），最大负载电流 $I_( max ) = 20.0 "mA"$。片上仅能集成 $C_( "OUT" ) = 100 "pF"$ 本地去耦电容，LDO 闭环带宽为 $f_u = 10.0 "MHz"$（近似环路响应死区时间 $t_( "resp" ) approx frac(1, 2 pi f_u)$）。(a) 为保证满载下 PMOS 功率管仍工作在饱和区（$V_( "SD" ) >= V_( "ov,p" )$），其最大允许过驱动电压 $V_( "ov,p" )$ 与最小等效导通内阻界限是多少？(b) 当负载在极短时间内从 $0 "mA"$ 阶跃跳变至 $20.0 "mA"$ 时，在环路来得及拧开功率管之前，输出电压瞬间跌落 $Delta V_( "droop" )$ 有多大？怎样补救？

*解：*

(a) 满载时功率管源漏压降仅为 $V_( "SD" ) = V_( "IN" ) - V_( "OUT" ) = 1.15 - 1.00 = 150 "mV"$。要维持饱和区高阻抗与有源 PSRR 隔离，必须满足：

$ V_( "ov,p" ) <= V_( "DO" ) - V_( "margin" ) approx 150 "mV" - 30 "mV" = bold(120 "mV" ) $

（对应跨导效率 $g_m\/I_D >= 16.7 "V" ^(-1)$，在 $20 "mA"$ 大电流下需要极宽的并联指状版图阵列，且金属连线寄生电阻压降必须严控在 $10 "mV"$ 以内！）

(b) 环路反应死区时间约为：

$ t_( "resp" ) approx frac(1, 2 pi times 10.0 "MHz" ) approx 15.9 "ns" $

在这 $15.9 "ns"$ 真空期内，误差放大器来不及拉低功率管栅压，$20.0 "mA"$ 突发电流只能全靠 $100 "pF"$ 电容“割肉吐电荷”硬撑：

$ Delta V_( "droop" ) approx frac( Delta I_( "LOAD" ) dot t_( "resp" ), C_( "OUT" )) = frac(20.0 "mA" times 15.9 "ns" , 100 "pF" ) = bold(3.18 "V" quad ( "彻底崩盘塌穿到地！" )) $

*工程点评：* 这组触目惊心的数字解释了为什么*片上无大电容（Capless）LDO 的瞬态响应是模拟电源设计最硬的骨头*！仅有 $100 "pF"$ 片上电容时，$10 "MHz"$ 常规模拟环路根本救不住 $20 "mA"$ 突发阶跃。工业界必须三管齐下：① 把片上电容加到 $0.5 tilde.op 2 "nF"$（或借封装硅电容至数十 $"nF"$）；② 采用*翻转电压跟随器（Flipped Voltage Follower, FVF）超级源随缓冲*把局域闭环响应推到 $100 "MHz"$ 以上（$t_( "resp" ) < 1.5 "ns"$）；③ 增加动态欠压尖峰检测快速充电支路，只在跌落超 $20 "mV"$ 瞬间猛抽功率管栅极电荷救急。
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *PMOS 功率管如果被压差挤进了线性区（三极管区），输出直流电压照样还是稳在 $1.00 "V"$，那让它在线性区工作不还能省面积吗？*]

*大错特错！* 一旦功率管跌入深线性区，它就从一只“高内阻隔离电流源”退化成了一根几欧姆的“直通导电阻丝”：$V_( "IN" )$ 上的高频开关电源纹波将不再受饱和沟道高阻阻拦，浩浩荡荡直接灌进 $V_( "OUT" )$，中高频 *PSRR 会瞬间暴跌 $25 tilde.op 40 "dB"$*，紧接着后端的 VCO 就长满电源杂散！
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.4 本章小结与梯度练习

- *Bandgap 基准核心*：利用 $V_( "BE" )$ 的负温漂（$approx -1.6 "mV/K"$）与面积比对管提纯出的 $Delta V_( "BE" ) = V_T ln m$ 正温漂相加，在约 $1.205 "V"$ 处达成一阶零温度系数；必须严防运放输入失调被放大 $(R_2\/R_1)$ 倍，并配备可靠的零残余启动电路。
- *LDO 双挑战*：输出极点与功率管跨导随负载电流横跨 $3 tilde.op 4$ 个数量级剧烈游移，必须全负载、全角扫描 STB；全频段 PSRR 在环路交越带宽附近存在最危险的中频谷底，瞬态跌落近似为 $Delta I dot t_( "resp" ) \/ C_( "OUT" )$。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.1]] #h(5pt) *（直觉：为什么带隙版图偏爱 $m=8$ 而不是 $m=7$ 或 $m=10$？）* 在绘制 Bandgap 基准的寄生 PNP 阵列版图时，几乎所有教科书和工业界 IP 都首选 $1:8$（共 9 颗单元管）或 $1:24$（共 25 颗单元管），很少选 $1:7$ 或 $1:10$。请从二维几何对称性说明原因。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.2]] #h(5pt) *（直觉：启动电路没关断的后果）* 某 Bandgap 基准在室温 TT 角仿真输出精准为 $1.204 "V"$，但在 FF 高温 $125 degree "C"$、高电源电压角下输出突然飙升至 $1.38 "V"$。最优先怀疑哪个子电路出了什么问题？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.3]] #h(5pt) *（直觉：LDO 输出电容的串联寄生电阻 ESR 是敌是友？）* 在使用片外陶瓷或钽电容做主极点的传统 LDO 中，输出电容自带一点微小的等效串联电阻 $R_( "ESR" )$ 会在环路里引入什么频域特征？过大或过小分别有什么隐患？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.4]] #h(5pt) *（数值计算：亚 1 V 电流求和型 Banba 带隙）* 在 $V_( "DD" ) = 0.90 "V"$ 下采用 Banba 电流求和结构：$I_( "REF" ) = frac(V_( "BE" ), R_a) + frac(V_T ln 8, R_b)$，再流过输出电阻 $R_3$ 得到 $V_( "REF" ) = I_( "REF" ) R_3$。设 $300 "K"$ 下 $V_( "BE" ) = 0.720 "V"$，$partial V_( "BE" )\/ partial T = -1.60 "mV/K"$，$V_T = 25.85 "mV"$。若选 $R_b = 5.375 "kΩ"$，求：(a) 实现零温漂电流所需的 $R_a$；(b) 若目标输出基准电压恰好为 $0.600 "V"$，求 $R_3$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.5]] #h(5pt) *（数值计算：LDO 瞬态跌落电容预算）* 某射频本振专用 LDO 环路等效响应时间为 $t_( "resp" ) = 40 "ns"$。当发射机突发开启产生 $Delta I_( "LOAD" ) = 15 "mA"$ 阶跃时，规定输出电压瞬态跌落不得超过 $25 "mV"$。输出端至少需要挂载多大的有效去耦电容 $C_( "OUT" )$？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.6]] #h(5pt) *（排查：VCO 频谱两侧出现 $plus.minus 2 "MHz"$ 杂散）* 一颗由前端 $2 "MHz"$ DC-DC 降压转换器经片上 LDO 供电的 $2.4 "GHz"$ PLL，在载波两侧 $plus.minus 2 "MHz"$ 处测到高达 $-42 "dBc"$ 的杂散。量测发现 DC-DC 输出在 $2 "MHz"$ 有 $20 "mV" _( "pp" )$ 纹波，而 LDO 数据手册封面标称“DC PSRR = $70 "dB"$”。请算一笔账揭穿问题真相，并给出两条改进措施。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.1]] #h(5pt) $1 + 8 = 9 = 3 times 3$、$1 + 24 = 25 = 5 times 5$ 恰好排成完美的正方形二维共质心矩阵：把单个核心管 $Q_1$ 放在正中央，外围环绕 8 颗（或 24 颗）完全相同的 $Q_2$ 单元（再加一圈虚设哑元），能同时在 $X$ 轴和 $Y$ 轴两个方向 $100%$ 抵消芯片线性温度梯度与工艺应力梯度。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.2]] #h(5pt) *启动电路（Startup）在高温高电压快角下未能彻底关断*（例如阈值下降导致关断检测反相器未翻转或漏电流直灌核心节点），持续向 PTAT 环路注入与电源相关的额外电流，抬高并破坏了基准电压。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.3]] #h(5pt) $R_( "ESR" )$ 与 $C_( "OUT" )$ 串联会生成一个*左半平面零点* $omega _(z, "ESR" ) = frac(1, R_( "ESR" ) C_( "OUT" ))$。恰当的小 ESR 零点可以抵消内部栅极次极点的负相移、拯救传统 LDO 稳定性；但如果换用极低 ESR 的多层陶瓷电容使零点推得太远，环路可能因缺少相位补偿而振荡；反之若 ESR 过大，不仅零点过早抬平增益使高频极点暴露，还会在负载阶跃瞬间直接产生 $Delta I dot R_( "ESR" )$ 的硬电压尖峰，并恶化高频旁路 PSRR。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.4]] #h(5pt) (a) 令 $frac( partial I_( "REF" ), partial T) = frac(-1.60 "mV/K" , R_a) + frac(0.08617 "mV/K" times ln 8, 5.375 "kΩ" ) = 0$，即 $frac(R_a, R_b) = frac(1.60, 0.1792) = 8.930 => R_a = bold(48.00 "kΩ" )$。(b) 室温下 $I_( "REF" ) = frac(0.720, 48.00 "kΩ" ) + frac(53.75 "mV" , 5.375 "kΩ" ) = 15.0 "μA" + 10.0 "μA" = 25.0 "μA"$（恰等于 $1.205 "V" \/ 48.00 "kΩ"$！），故输出 $0.600 "V"$ 需 $R_3 = frac(0.600 "V" , 25.0 "μA" ) = bold(24.0 "kΩ" )$（恰好是 $R_a$ 的一半，电阻比定值！）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.5]] #h(5pt) $C_( "OUT" ) >= frac( Delta I_( "LOAD" ) dot t_( "resp" ), Delta V_( max )) = frac(15 "mA" times 40 "ns" , 25 "mV" ) = bold(24.0 "nF" )$（必须依赖封装内或片外陶瓷电容，单靠百皮法片上电容无法硬扛）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.6]] #h(5pt) 数据手册封面的 $70 "dB"$ 只是*直流/低频 PSRR*！在 $2 "MHz"$ 频点处，LDO 往往正好掉进环路交越带宽附近的*中频 PSRR 谷底*（实际抑制可能仅剩 $15 tilde.op 20 "dB"$），仍有 $2 tilde.op 3 "mV" _( "pp" )$ 的 $2 "MHz"$ 纹波穿透到 VCO 电源轨，通过 VCO 电源灵敏度 $K_( "VDD" )$ 调频生成 $-42 "dBc"$ 强边带。改进：① 拓宽 LDO 误差放大器带宽或引入前馈纹波抵消（FFRC）抬高 $2 "MHz"$ 处 PSRR；② 在 LDO 与 VCO 之间加 RC/LC 无源滤波或增大低 ESL 本地去耦电容。]



#pagebreak()

= 第 5 章 模拟版图匹配、寄生提取与 PVT Sign-Off


#context [#metadata((id: "analog.layout-matching-pvt", vol: "vol1", volume: "卷一 模拟基础", chapter: "第 5 章 模拟版图匹配、寄生提取与 PVT Sign-Off", pdf: "book/siliconpath-vol1-analog.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/analog.layout-matching-pvt")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[analog.layout-matching-pvt ↗]]]]
走完前四章，你已经在仿真器里搭出了增益 $80 "dB"$ 的运放、温漂 $20 "ppm/" degree "C"$ 的 Bandgap 基准和噪声极低的差分前端。很多第一次参加流片（Tape-out）的同学会觉得大功告成：“原理图仿真全部绿灯通过，接下来把管子往版图画布上一摆、连线导通过完 DRC/LVS，坐等三个月后回片庆祝就行了！”

现实往往会给这种乐观迎头一盆冰水：*模拟集成电路里，原理图只完成了不到一半的工作；在硅片上，“怎么摆、怎么走线”本身就是电路的一部分。* 两根原理图参数一模一样的差分输入管，只要版图摆歪了方向或离浅沟槽隔离（STI）边缘远近不同，流片回来就会平白多出 $15 "mV"$ 失调；一条随手绕远了 $80 "μm"$ 的高阻节点走线，提取寄生电容后就能吃掉两级运放 $20 degree$ 相位裕度；一个只在典型角（TT，$27 degree "C"$）跑通的偏置环路，到了低温慢角（SS，$-40 degree "C"$）可能直接卡死不启动。

本章作为卷一的收官之章，带你走完从理想原理图通往量产硅片的最后三道铁闸：*共质心匹配版图与 Guard Ring → 后仿真寄生闭合（PEX） → 45 角 PVT 与 Monte Carlo 良率（$C_("pk")$）签核*。

== 5.1 硅片上的隐形梯度与 Common-Centroid（共质心）几何抵消

在第 2 章我们学过 Pelgrom 随机失配定律 $sigma ( Delta V_( "th" )) = A_("VT") \/ sqrt("WL")$：微观掺杂原子的泊松随机涨落只能靠*增大有效栅极面积 $"WL"$* 硬扛。但在整块晶圆与芯片尺度上，还潜伏着比随机涨落凶猛得多的*系统性空间梯度与邻近效应*：

1. *工艺与热空间梯度*：氧化层厚度、离子注入角度以及芯片一侧功率管发热，会在硅片表面拉出一道沿空间坐标 $(x,y)$ 缓慢倾斜的阈值/温度斜坡。
2. *浅沟槽隔离机械应力（LOD / STI Stress）*：有源区（OD）边缘受二氧化硅隔离槽挤压，离边缘越近的沟道电子迁移率变化越剧烈——若 $M_1$ 独占一块短有源区而 $M_2$ 嵌在长链中间，两管天生长得不一样！
3. *阱邻近效应（WPE）*：N 阱光刻胶边缘散射的高能离子会改变阱边 $1 tilde.op 2 "μm"$ 内晶体管的阈值电压。

如果我们傻傻地把差分对 $M_1$（记为 A）全摆在左边、$M_2$（记为 B）全摆在右边（AABB 排布），任何从左向右的线性斜坡都会直接转化为两管之间不可消除的固定系统失调。怎么不花一分钱功耗，单靠几何排列就把线性斜坡*数学清零*？答案是图 16(a) 所示的*共质心排布（Common-Centroid）*。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v1_16-common-centroid-pvt.svg", width: 98%),
    caption: [模拟版图Common-Centroid (ABBA)阵列、Dummy 与 Guard Ring与多角 PVT / Monte Carlo签核]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么把 AABB 改成 ABBA，任意斜率的线性梯度都能 $100%$ 归零？*]

让我们把四只等距排开的单位晶体管放在一维坐标轴 $x in brace.l -1.5 d, thin -0.5 d, thin +0.5 d, thin +1.5 d brace.r$ 上，假设芯片存在线性阈值漂移 $V_( "th" )(x) = V_( "th0" ) + g dot x$（$g$ 为梯度斜率，比如 $0.2 "mV/" "μm"$）：
1. *外行摆法 A1 A2 B1 B2*：
   - A 管平均阈值：$overline(V_( "th" ,A)) = V_( "th0" ) + g dot frac(-1.5 d + (-0.5 d), 2) = V_( "th0" ) - 1.0 thin g d$；
   - B 管平均阈值：$overline(V_( "th" ,B)) = V_( "th0" ) + g dot frac(+0.5 d + (+1.5 d), 2) = V_( "th0" ) + 1.0 thin g d$；
   - 净失调：*$Delta V_( "os" ) = 2.0 thin g d != 0$*（若 $d=10 "μm" , g=0.2 "mV/" "μm"$，白白吃进 *$4.0 "mV"$* 固定失调！）。
2. *内行共质心摆法 D · A1 · B1 · B2 · A2 · D*：
   - A 管放在最外两侧 $brace.l -1.5 d, +1.5 d brace.r$，质心坐标 $macron(x) _A = frac(-1.5 d + 1.5 d, 2) = bold(0)$；
   - B 管放在正中两格 $brace.l -0.5 d, +0.5 d brace.r$，质心坐标 $macron(x) _B = frac(-0.5 d + 0.5 d, 2) = bold(0)$；
   - 净失调：*$Delta V_( "os" ) = g( macron(x) _B - macron(x) _A) = g(0 - 0) equiv bold(0)$*！
- *四条缺一不可的模拟匹配戒律*：
  1. *共质心（Coincidence）*：匹配组 A 与 B 的几何重心必须严格重合在同一点；
  2. *同方向（Orientation）*：所有匹配管的源→漏电流方向必须完全一致（*严禁把一半旋转 $180 degree$ 摆成 R0 与 R180 混排*，因为离子注入存在固定倾角，反放立刻不对称！）；
  3. *两端 Dummy 器件（Perimeter Dummies）*：阵列最左和最右必须各补至少 $1 tilde.op 2$ 根栅源短接在固定电源/地轨上的虚设管（Dummy），让 A1 和 A2 看到的左右邻近刻蚀与 LOD 应力环境与内部 B1, B2 完全一致；
  4. *紧凑整数比（Unit-Cell Ratio）*：做 $1:4$ 或 $1:8$ 电流镜时，必须拆成完全相同的单位指（Unit Finger）按整数个并联交错，绝不能只改单根管的宽度 $W$。
]


=== 衬底噪声隔离与防 Latch-up 的 Guard Ring

在数模混合 SoC 上，几百微米外就是每秒翻转十亿次的数字逻辑海。数字门抽灌的尖峰电流顺着共用 P 型硅衬底四处流窜；更凶险的是，CMOS 体内的寄生 NPN 与 PNP 一旦被衬底大电流触发正反馈导通，就会在 $V_( "DD" )$ 与地之间烧穿一条低阻短路通道——这就是能直接烧毁芯片的*闩锁效应（Latch-Up）*。

模拟版图的标准装甲是在敏感模块四周画上*首尾完全闭合的 Guard Ring*：用密集打孔接地的重掺杂 P+ 扩散环包围 NMOS 区（吸走游荡衬底空穴电流、死死钉住本地衬底零电位），外围再套一圈接干净 $V_( "DD" )$ 的 N 阱 Guard Ring（双 Guard Ring 或深 N 阱 Deep N-Well 三重隔离），把数字开关噪声挡在护城河之外。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 5.2 全局 PVT 工艺角 vs 局部 Monte Carlo：两张网一个都不能少

原理图做完版图并通过物理验证（Calibre *DRC* 设计规则检查零违例 + *LVS* 版图与原理图一致性比对零不匹配）后，真正的签核大考才刚刚开始：提取真实金属连线电阻与耦合电容网表（*PEX / DSPF 后仿真*），并同时跑通两类截然不同的统计验证。

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *我已经跑完了 45 个 PVT 极端工艺角，为什么主管还逼我再跑 200 次 Monte Carlo？它们不是一回事吗？*]

*完全不是一回事！* 这是初级模拟工程师最常见的概念盲区：
- *PVT 工艺角（Process-Voltage-Temperature Corners）抓的是“整片晶圆一起快或一起慢”的全局偏移*：
  - 工艺五角：TT（典型）、FF（NMOS 快 / PMOS 快）、SS（双慢）、FS（N 快 P 慢，专杀偏置与反相器翻转点！）、SF（N 慢 P 快）；
  - 电压三角：$V_( "DD,nom" )$、$-10%$（专杀饱和裕量 $V_( "DS" ) - V_( "dsat" )$ 与增益！）、$+10%$（专杀栅氧耐压与漏电！）；
  - 温度三角：$-40 degree "C"$、$+27 degree "C"$、$+125 degree "C"$。
  - $5 times 3 times 3 = bold(45 "个全局角" )$！但注意：*在任何一个传统的全局 PVT 角里，同一电路内部的差分对左管 $M_1$ 和右管 $M_2$ 依然是 $100%$ 绝对相等的克隆双胞胎*！你在 45 个 PVT 角里测运放输入失调，测出来永远是荒谬的 $0.000 "μV"$！
- *Monte Carlo（Monte Carlo, MC）抓的正是同一芯片内相邻两管“长得不一样”的局部随机失配*：
  仿真器按 PDK 实测 Pelgrom 模型，在每一次抽样（Run $1 dots N$，量产签核通常 $N = 200$ 起步）里给每根管子独立掷骰子扰动 $Delta V_( "th" )$ 与 $Delta beta$，直接画出图 16(b) 所示的高斯钟形分布（均值 $mu$，标准差 $sigma$），算出失调、CMRR、电流镜误差与良率！
]


工程量产签核用*过程能力指数 $C_("pk")$* 来衡量指标分布离规格红线（上限 $"USL"$、下限 $"LSL"$）有多宽的安全垫：

$ C_("pk") = min ( frac( "USL" - mu , 3 sigma ) , med frac( mu - "LSL" , 3 sigma ) ) $

- $C_("pk") = 1.00$：规格线恰好卡在 $plus.minus 3 sigma$ 处，双边良率约 $99.73%$（每百万颗仍有 $2700$ 颗不良品，车规/大批量芯片绝不接受！）；
- *$C_("pk") >= 1.33$（工业界标准签核门线）*：规格线留足 *$plus.minus 4 sigma$* 安全余量，不良率压低至约 $63 "ppm"$（良率 $> 99.99%$）！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 5.1 · Monte Carlo $C_("pk")$ 签核核算与 Post-Sim（后仿）寄生退化闭环]]

某高精度 Bandgap 基准规格要求全量产室温输出落在 $[1.185 "V" , thin 1.225 "V" ]$（即 $1.205 "V" plus.minus 20 "mV"$）。跑完 $N = 200$ 次局部失配 + 工艺 Monte Carlo 仿真后，统计得样本均值 $mu = 1.208 "V"$，标准差 $sigma = 5.2 "mV"$。(a) 计算该设计的 $C_("pk")$，判断是否达到 $C_("pk") >= 1.33$ 量产签核线；(b) 若要不加出厂修调直接达标（并把均值重新居中到 $1.205 "V"$），钳位运放输入对管的栅面积 $"WL"$ 至少需放大多少倍（假设 $sigma$ 完全由输入对管 Pelgrom 阈值失配主导）？

*解：*

(a) 分别计算距离上规格限（$"USL" = 1.225 "V"$）与下规格限（$"LSL" = 1.185 "V"$）的能力指数：

$ C_("pu") = frac(1.225 - 1.208, 3 times 0.0052) = frac(17.0 "mV" , 15.6 "mV" ) = bold(1.09) $

$ C_("pl") = frac(1.208 - 1.185, 3 times 0.0052) = frac(23.0 "mV" , 15.6 "mV" ) = 1.47 $

取较短板得 *$C_("pk") = min (1.09, 1.47) = 1.09 < 1.33$（未通过量产签核！）*——均值偏高了 $3 "mV"$ 且随机标准差偏胖，上边界仅剩 $3.27 sigma$。

(b) 微调电阻比把均值重新对准中心 $mu ' = 1.205 "V"$ 后，上下对称余量均为 $20.0 "mV"$。要满足 $C_("pk") >= 1.33$（即 $4 sigma ' <= 20.0 "mV"$）：

$ sigma ' <= frac(20.0 "mV" , 3 times 1.33) = bold(5.01 "mV" ) $

由 Pelgrom 定律 $sigma prop 1\/ sqrt("WL")$，所需面积放大倍数为：

$ frac(("WL")', "WL") >= ( frac(5.20, 5.01) )^2 approx bold(1.08 "倍" ) $

（看！仅仅把均值居中 $3 "mV"$ 再把输入对面积微扩 $10%$，$C_("pk")$ 就立刻从不及格的 $1.09$ 跃升过关；而如果不居中强行靠砸面积硬扛 $17 "mV"$ 单边余量，则要求 $sigma '' <= 17\/4 = 4.25 "mV"$，面积就得白白扩大 $(5.2\/4.25)^2 = bold(1.50 "倍" )$！）

*工程点评：* 这就是工业界模拟签核的真实账本——*先在 PVT 角与前/后仿真对比表（Pre-Sim vs Post-Sim Delta Table）里把系统性均值偏移修回靶心，再用最小的面积代价压窄随机标准差 $sigma$*。同样，在 DSPF 后仿真中，如果发现两级运放的 $"UGBW"$ 从前仿真的 $80 "MHz"$ 掉到 $66 "MHz"$、相位裕度从 $65 degree$ 掉到 $51 degree$，切忌盲目猛加功耗：先定位哪一根敏感节点（往往是第一级高阻输出线或差分栅极交叉线）挂上了过大的走线耦合电容，缩短版图走线并拉开金属层间距，就能无功耗挽回退化。
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *DRC 过了、LVS 过了，甚至 PEX 后仿真在 TT 角也过了，是不是就能放心签字流片了？*]

*还差最后一道救命护栏：直流工作点裕量与电学断言（DCOP & SOA Sign-Off）！* 许多振荡、漏电和早期失效在 AC 小信号曲线上根本看不出来：必须在全部极端 PVT 角（尤其是 *SS 低压低温* 与 *FF 高压高温*）逐管自动审计：① 所有本该饱和的晶体管是否仍满足 $V_( "DS" ) - V_( "dsat" ) >= 50 tilde.op 80 "mV"$；② 关断态漏电流在 FF $125 degree "C"$ 下是否飙升百倍；③ 任何薄栅氧管栅源/栅漏电压是否超过工艺可靠度上限（SOA）；④ 金属线电流密度是否满足电迁移（EM）寿命规范。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 5.3 卷一收官小结与梯度练习

恭喜你走完了《卷一：模拟集成电路基础》全部五章、12 个核心概念节点！回望来路：我们从*一根饱和区 MOS 管的跨导 $g_m$ 与输出阻抗 $r_o$* 起步，搭出了共源/共栅/源随与 Cascode 单级积木、精准复印电流的电流镜（第 1 章），用对称差分对排斥共模噪声、核算折算到输入端的热噪声与 $1\/f$ 闪烁噪声（第 2 章），借负反馈与米勒极点分裂驯服高增益两级运放和 Folded-Cascode OTA（第 3 章），造出 $1.205 "V"$ 零温漂带隙标尺与稳健 LDO 电源（第 4 章），最后落地在共质心匹配版图、寄生后仿真与 PVT/MC 量产签核闭环上（第 5 章）。这套“物理直觉 → 慢镜头推导 → 量级手算 → 版图与全角签核”的思维框架，将一路支撑你攻克后续锁相环、数据转换器、射频与高速混合信号系统的每一座高峰。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.1]] #h(5pt) *（直觉：为什么严禁混放 R0 与 R180 方向？）* 版图新手为了省几微米绕线，把电流镜左管 $M_1$ 源极朝左、漏极朝右摆放（R0），把右管 $M_2$ 旋转 $180 degree$ 变成源极朝右、漏极朝左摆放（R180）。LVS 检查完全通过（0 错误），流片回来却测出 $8%$ 的系统性电流偏差。请解释硅片制造中的物理原因。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.2]] #h(5pt) *（直觉：哪一组指标抓不到失调？）* 一名工程师跑完了全部 45 个全局 PVT 工艺角（含 FS 与 SF 偏斜角），看到差分比较器的触发翻转点在 45 个角里都在 $0.0 "mV"$，于是向团队汇报“比较器失调为零”。他的结论错在哪里？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.3]] #h(5pt) *（直觉：前仿真 vs DSPF 后仿真落差定位）* 一颗折叠式 Cascode OTA 前仿真 $"PM" = 70 degree$，提完版图 rcc 寄生网表跑后仿真，$"UGBW"$ 几乎没变，但 $"PM"$ 骤降了 $18 degree$。你最优先去版图里检查哪一个内部节点的金属走线长度与交叉电容？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.4]] #h(5pt) *（数值计算：一维线性梯度下的排布对比）* 设硅片在水平方向存在 $g = 0.25 "mV/" "μm"$ 的阈值电压线性梯度，四只单位管中心间距均为 $d = 8.0 "μm"$（坐标依次为 $0, 8, 16, 24 "μm"$）。分别计算：(a) A1 A2 B1 B2 排布；(b) A1 B1 A2 B2 交指排布；(c) A1 B1 B2 A2 共质心排布下的两组平均阈值差 $| overline(V_( "th" ,A)) - overline(V_( "th" ,B)) |$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.5]] #h(5pt) *（数值计算：Monte Carlo 最少面积预算）* 某差分输入对采用长沟道尺寸 $W = 10 "μm" , L = 0.5 "μm"$，工艺差动对阈值失配常数 $A_( Delta "VT") = 5.0 "mV" dot "μm"$（即 $sigma (V_( "os" )) = frac(A_( Delta "VT"), sqrt("WL") )$，均值 $mu = 0$）。求当前 $sigma (V_( "os" ))$；若规格要求输入失调限制在 $plus.minus 3.5 "mV"$ 以内且达到 $C_("pk") >= 1.33$，每只输入管的面积 $"WL"$ 至少要扩大到多少 $"μm" ^2$？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.6]] #h(5pt) *（综合排障：高温慢角死锁与衬底串扰）* 一颗与高速数字核同片的低功耗带隙+LDO 模块出现两项回片故障：① 数字核一跑高频测试向量，LDO 输出就叠加几十毫伏低频毛刺；② 放进 $-40 degree "C"$ 低温箱将供电降到规格下限 $1.08 "V"$ 时，约 $15%$ 的样片上电后 LDO 输出恒为 $0 "V"$。请分别给出物理根源与改版修复清单。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.1]] #h(5pt) 晶圆离子注入为避免沟道效应通常带有 $7 degree$ 左右固定倾斜角，导致源漏两侧阴影不对称（栅极一侧交叠多、另一侧少）。R0 与 R180 混排使一管源极在阴影侧、另一管漏极在阴影侧，实际有效沟长与寄生源漏串联电阻出现系统性不对称，而常规 LVS 只认拓扑连接与标称 $W, L$，抓不出方向违例。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.2]] #h(5pt) 全局 PVT 角在同一单次仿真中对所有同类器件施加完全相同的全局参数偏移，左右对称管依然 $100%$ 相等，因此完全无法反映局部随机失配。必须运行局部失配 Monte Carlo（Mismatch Monte Carlo）仿真才能评估真实失调标准差 $sigma (V_( "os" ))$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.3]] #h(5pt) 最优先检查*折叠节点（输入管漏极与共栅管源极汇合处）*以及共栅偏置栅极线。折叠节点决定决定相位裕度的*第一个非主极点* $omega _("p2") approx g_(m, "cas" ) \/ C_( "fold" )$：输出大负载 $C_L$ 决定 $"UGBW"$（故 $"UGBW"$ 几乎不变），但折叠节点长走线平白增加了 $C_( "fold" )$，直接把次极点压向交越频率吞噬相位裕度。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.4]] #h(5pt) 设基准点在 $0 "μm"$，四管阈值增量为 $0, 2.0, 4.0, 6.0 "mV"$：(a) AABB：$macron(V) _A = 1.0 "mV" , macron(V) _B = 5.0 "mV" => Delta = bold(4.0 "mV" )$；(b) ABAB：$macron(V) _A = frac(0+4, 2) = 2.0 "mV" , macron(V) _B = frac(2+6, 2) = 4.0 "mV" => Delta = bold(2.0 "mV" )$（注意单纯交替 ABAB 只减半，并未归零！）；(c) ABBA：$macron(V) _A = frac(0+6, 2) = 3.0 "mV" , macron(V) _B = frac(2+4, 2) = 3.0 "mV" => Delta = bold(0.0 "mV" )$（严格清零！）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.5]] #h(5pt) 当前面积 $"WL" = 5.0 "μm" ^2$，$sigma (V_( "os" )) = frac(5.0, sqrt(5.0) ) approx bold(2.24 "mV" )$（$3 sigma = 6.7 "mV"$，远超 $plus.minus 3.5 "mV"$）。要求 $C_("pk") = frac(3.5, 3 sigma _( "req" )) >= 1.33 => sigma _( "req" ) <= frac(3.5, 3.99) approx 0.877 "mV"$，故最小单管面积 $("WL")_( min ) = ( frac(5.0, 0.877) )^2 approx bold(32.5 "μm" ^2)$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.6]] #h(5pt) 故障①：数字开关噪声经共用 P 衬底耦合进带隙高阻节点或误差放大器尾电流源——改版必须在模拟宏四周增设独立接干净地引脚的闭合双 Guard Ring（P+ 环 + N-well 环，条件允许将模拟 NMOS 置于深 N 阱内）。故障②：$-40 degree "C"$ 下 MOS 阈值电压 $|V_( "th" )|$ 显著升高，叠加 $1.08 "V"$ 低压角后，带隙启动电路或 Cascode 电流镜电压裕量耗尽（卡在 $I=0$ 死区）——改版须在 *SS / SF $-40 degree "C"$ 低压瞬态慢斜坡上电*条件下复验启动电流裕量，并改用宽摆幅低压 Cascode 偏置释放净空。]

#context [#metadata((vol: "vol1", pages: counter(page).final().first(), pdf: "book/siliconpath-vol1-analog.pdf", volume: "卷一 模拟基础")) <sp-vol-meta>]
