#set page(
  paper: "a4",
  margin: (x: 2.75cm, top: 2.65cm, bottom: 2.65cm),
  header-ascent: 34%,
  footer-descent: 34%,
  header: context {
    if counter(page).get().first() > 2 [
      #set text(size: 8.5pt, fill: rgb("#78716c"))
      SiliconPath 教材 · 卷二 锁相环与频率综合
      #h(1fr)
      从石英晶振到小数分频与 ADPLL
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
    #text(size: 10pt, fill: rgb("#c2410c"), weight: "bold", tracking: 0.8pt)[SILICONPATH TEXTBOOK · VOLUME II]
  ]
  #v(0.9cm)
  #text(size: 27pt, weight: "bold", fill: rgb("#0f172a"))[锁相环与频率综合]
  #v(0.65cm)
  #text(size: 13.5pt, fill: rgb("#57534e"))[从石英晶振到小数分频与 ADPLL · 全 10 章]
  #v(1.4cm)
  #line(length: 36%, stroke: 1pt + rgb("#c2410c"))
  #v(0.9cm)
  #text(size: 10.5pt, fill: rgb("#78716c"))[问题驱动 · 物理直觉 · 慢镜头推导 · 例题精讲 · 梯度练习]
]
#pagebreak()
#outline(title: [目录], depth: 2, indent: 1.2em)
#pagebreak()
= 第一章 为什么需要锁相环
#context [#metadata((id: "pll.landscape", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "第一章 为什么需要锁相环", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "pll.what-is-a-pll", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "第一章 为什么需要锁相环", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.landscape")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.landscape ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/pll.what-is-a-pll")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.what-is-a-pll ↗]]]]

在现代无线收发机与高速数字系统中，精确且纯净的周期性时钟或本振（Local Oscillator, LO）信号是一切信号处理的基石。无论是在射频前端将微弱的天线信号下变频至基带，还是在每秒数十吉比特的串行链路中判决数据比特，系统都要求振荡信号同时具备极高的绝对频率精度与极低的随机时序抖动。本章将从这一基本系统需求出发，探讨开环频率生成方案在物理实现上的根本局限，从而自然地引出闭环频率综合——即锁相环（Phase-Locked Loop, PLL）——的工程必然性。

== 1.1 系统需求：高频载波与低频基准的鸿沟

考虑一个工作在 2.4 GHz 工业、科学与医疗（ISM）频段的典型无线通信收发机。假设该频段覆盖 2.40 GHz 至 2.48 GHz（总带宽 80 MHz），并被划分为若干信道间隔为 5 MHz 的独立频道。为了使发射机与接收机准确对准目标频道而不干扰相邻用户，本振信号的中心频率误差通常必须控制在几十 ppm 以内；以 2.4 GHz 为例，若假设系统允许的频率偏差为 $plus.minus 20 "ppm"$，则绝对频率误差不得超过 $plus.minus 48 "kHz"$。

在电子学中，能够直接提供如此高频率稳定度的无源谐振器件首推石英晶体（Quartz Crystal）。利用石英晶体的压电效应，我们可以构建品质因数（$Q$ 值）高达 $10^4$ 至 $10^6$ 量级的机电谐振器，其随温度与老化的频率漂移可轻易控制在几十 ppm 之内。

*一个自然的疑问是*：我们能否直接制造一颗基频为 2.4 GHz 的石英晶体振荡器，从而一劳永逸地解决射频本振的生成问题？

答案是否定的，其阻碍源于基础的机械物理极限。对于厚度切变模式（如 AT 切）石英晶体，其基模谐振频率 $f_( "xtal" )$ 与石英晶片的物理厚度 $d$ 成反比，工程上可近似表示为 $f_( "xtal" ) approx K \/ d$，其中频率常数 $K approx 1.66 "MHz" dot "mm"$。对于一颗常见的 40 MHz 晶振，由此估算出的石英晶片厚度约为 41.5 μm（约 40 微米量级），这一厚度在机械切割、抛光以及封装抗震性上均处于成熟的工业制造范围之内。然而，倘若我们试图将该物理机制直接推向 2.4 GHz——即频率提高 60 倍——所需的石英晶片厚度将骤降至 0.7 μm 左右（不足 1 微米）。如此纤薄的石英薄片在机械加工中极易碎裂，且根本无法承受常规工作环境下的机械振动与热应力冲击。因此，廉价且高可靠的商用基频石英晶振，其工作频率上限通常被限制在几十兆赫兹的量级（例如 40 MHz）。

至此，我们面临着一道横亘在系统需求与物理器件之间的鸿沟：无线信道需要 2.4 GHz 的高频载波，而物理世界最可靠的频率基准却停留在 40 MHz。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.2 两种直观的尝试

为了跨越从 40 MHz 到 2.4 GHz 的频率鸿沟，在引入复杂的反馈控制系统之前，我们不妨先沿着开环电路的思路，审视两种最为直观的候选方案。

第一种方案是*非线性谐波提取（谐波倍频）*。既然我们已经拥有极其精准的 40 MHz 晶振信号，我们可以将其送入一个强非线性电路（例如高速硬限幅器或窄脉冲发生器）。根据傅里叶级数展开，周期为 $T_0 = 25 "ns"$（对应 40 MHz）的陡峭脉冲序列在频域上包含丰富的整数倍谐波分量 $n f_( "ref" )$。只要我们在非线性电路之后级联一个中心频率调谐在 $60 times 40 "MHz" = 2.4 "GHz"$ 的高选择性带通滤波器，滤除第 60 次谐波以外的所有频率成分，并将选出的微弱信号加以放大，似乎就能获得频率精准度与晶振完全一致的 2.4 GHz 载波。

第二种方案则是完全抛弃低频基准在高频路径上的直接参与，转而在硅片上直接构建一个工作于 2.4 GHz 的*片上 LC 自由振荡器*。现代 CMOS 工艺提供了多层顶层厚金属互连线，允许我们在芯片内部制造平面螺旋电感与金属-氧化物-金属（MOM）电容。通过交叉耦合晶体管对提供负阻以补偿谐振腔损耗，电路便可自发维持在谐振频率 $f_0 = 1\/(2 pi sqrt(L C) )$ 处的持续振荡。为了对这类片上无源器件的物理尺寸建立直观的量级概念，我们来考察下面的例题。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 1.1* 假设我们在 CMOS 芯片上设计一个工作频率为 $f_0 = 2.4 "GHz"$ 的 LC 振荡器。受限于芯片面积与自谐振频率，片上平面螺旋电感的典型电感量选为 $L = 1 "nH"$。试计算所需的总谐振电容 $C$。]

*解：* 由并联 LC 谐振腔的中心频率公式 $f_0 = frac(1, 2 pi sqrt(L C) )$，反解出总电容：

$ C = frac(1, (2 pi f_0)^2 L) approx 4.40 "pF" $

*值得注意的是*，例题 1.1 算出的 $4.4 "pF"$ 电容与 $1 "nH"$ 电感在现代 CMOS 工艺中具有极佳的物理可实现性：$1 "nH"$ 的螺旋电感大约仅需占据 150 μm × 150 μm 的芯片面积，而 $4.4 "pF"$ 的电容（包含有源晶体管的寄生电容在内）占用的面积更是微乎其微。这意味着，直接产生 2.4 GHz 振荡信号在片上集成度与功耗方面并不存在障碍。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.3 定量审视：开环方案的物理死结

既然上述两种直观方案在概念与器件尺寸上均看似可行，它们为何未能成为现代射频收发机的标准本振架构？*仔细观察*这两种开环电路在实际非理想物理参数下的表现，我们将看到它们各自面临着无法逾越的定量死结。

首先审视第一种方案——60 倍频谐波滤波。在非线性电路的输出频谱中，目标分量位于第 60 次谐波（2400 MHz），而距离它最近的无用分量则是第 59 次谐波（2360 MHz）与第 61 次谐波（2440 MHz）。这两根紧邻谱线与目标载波的频率间隔仅为 $Delta f = plus.minus 40 "MHz"$，换算为相对频率偏移，仅为：

$ frac(| Delta f|, f_0) = frac(40 "MHz" , 2400 "MHz" ) approx 1.67% $

这就要求后续的片上带通滤波器必须在偏离中心频率仅 1.67% 的极窄过渡带内，提供高达数十 dB 的陡峭衰减。然而，在硅基 CMOS 工艺中，受限于金属互连线的趋肤效应串联电阻以及有耗硅衬底中的涡流损耗，2.4 GHz 片上螺旋电感的品质因数 $Q$ 通常仅在 $10 tilde.op 15$ 之间。若假设谐振腔的等效有载品质因数为 $Q = 12$，则该二阶带通滤波器的 $-3 "dB"$ 带宽高达 $"BW" = f_0 \/ Q = 200 "MHz"$。显然，偏离中心仅 40 MHz 的第 59 次与第 61 次谐波完全落在了滤波器的通带内部；滤波器在 $plus.minus 40 "MHz"$ 处提供的衰减甚至不足 1 dB。其直接后果是，在输出的 2.4 GHz 载波两侧，将伴随出现幅度极高的离散非期望谱线——在射频工程中，我们将这种确定性的残余谐波离散谱线称为*杂散（Spurs）*。强杂散一旦进入混频器，便会将邻近频段的强干扰信号直接下变频至基带，彻底摧毁接收机的信噪比。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig1-comb.svg", width: 98%),
    caption: [谐波倍频的杂散梳齿]
  )
]


谐波倍频方案还潜藏着另一重更为隐蔽的物理恶化机制。任何实际的 40 MHz 晶振输出信号都并非理想的正弦波，由于器件内部热噪声与闪烁噪声的扰动，其过零点时刻存在着微小的随机起伏，反映在波形的瞬时相位上，即叠加了一个随机波动的相位误差项 $phi _n(t)$。当我们将频率为 $f_( "ref" )$ 的信号通过非线性倍频提取第 $N$ 次谐波时，信号的瞬时总相位被严格乘以了倍数 $N$。我们看到，在中心频率被放大 $N = 60$ 倍的同时，伴随的随机相位波动幅度也被不可避免地放大了 60 倍。在频域上，这种微小的随机相位起伏表现为紧贴在理想载波谱线两侧的连续噪声裙边；工程上，我们将其定义为*相位噪声（Phase Noise）*。由于边带噪声功率与相位起伏的均方值成正比，相位幅度放大 $N$ 倍意味着噪声边带功率相对于载波功率恶化了 $N^2$ 倍。以分贝为单位度量，60 倍频带来的相位噪声恶化量高达：

$ 20 log _(10)(60) approx 35.6 "dB" $

值得注意的是，35.6 dB 的恶化并非源自倍频器内部电路不够理想，而是频率倍乘运算本身的数学与物理必然——即便使用完全无噪声的理想倍频器，这一代价也分毫无法减免。

既然谐波滤波倍频在片上滤波选择度上走入了死胡同，我们再将目光转向第二种方案——片上 LC 自由振荡器。自由振荡器没有 40 MHz 谐波的激励，自然不存在 $plus.minus 40 "MHz"$ 处的强杂散问题。然而，它的致命缺陷在于中心频率的巨大不确定性。在集成电路制造与运行过程中，无源电感与电容的数值以及有源器件的寄生电容会受到工艺偏差（Process）、电源电压波动（Voltage）以及环境温度变化（Temperature）——合称 PVT 变化——的显著影响。假设在典型的 CMOS 工艺角分布与常规工作环境下，总谐振参数 $L C$ 的综合偏差导致振荡频率产生 $plus.minus 5%$ 的漂移（这一假设在无校准片上 LC 振荡器中已属相当保守）。对于 2.4 GHz 的标称中心频率，$plus.minus 5%$ 的频率漂移意味着实际振荡频率将在 2.28 GHz 至 2.52 GHz 之间随机游走，其绝对偏差高达 $plus.minus 120 "MHz"$。让我们将这一数字与 1.1 节锚定的系统指标加以对比：整个 2.4 GHz ISM 频段的总宽度不过 80 MHz，而单个信道的间隔更是只有 5 MHz。高达 $plus.minus 120 "MHz"$ 的频率漂移不仅远远超出了单个信道的边界，甚至直接逸出了整个法定通信频段之外。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig2-drift.svg", width: 98%),
    caption: [自由振荡器漂移与 Wi-Fi 频段]
  )
]


*初看起来似乎*我们可以通过芯片出厂前的一次性校准（Trimming）来挽救片上自由振荡器：例如，在晶圆测试阶段测量振荡频率，并通过熔丝（Fuse）或非易失性存储器永久性地切入或切出若干微小的二进制加权电容阵列，从而将中心频率精确拉回至 2.400 GHz。*然而*，这种静态纠偏手段只能消除制造环节引入的固定工艺偏差（P），对于芯片交付用户后实时发生的电压（V）与温度（T）扰动却完全束手无策。具体而言，假设片上谐振腔与有源寄生电容的综合温度系数仅为 $-50 "ppm/" degree "C"$，当设备从室温 $25 degree "C"$ 升温至满载工作时的 $85 degree "C"$（温升 $60 degree "C"$）时，振荡频率仍将漂移 $-3000 "ppm"$，即在 2.4 GHz 下偏移高达 7.2 MHz——这依然超过了 5 MHz 的信道间隔；若再叠加供电网络上几十毫伏的动态压降所引起的变容特性牵引，频率失锁更是顷刻之间便会发生。

综合以上定量分析，我们清晰地看到了两类开环方案的互补长短：低频石英晶振拥有极高的长期频率精准度与极低的近端噪声，却无法直接工作于吉赫兹频段，且开环谐波提取受困于片上低 $Q$ 值电感无法滤除邻近杂散；片上 LC 振荡器能够轻易在 2.4 GHz 产生无邻道强杂散的纯净振荡，但其中心频率却在 PVT 扰动下剧烈漂移。这一鲜明的物理矛盾自然地将我们引向了反馈控制的思想：倘若我们保留片上 2.4 GHz LC 振荡器作为高频信号发生核心，同时引入一个持续工作的实时闭环检测机制，不断将其输出频率（经适当比例缩放后）与 40 MHz 石英晶振基准进行比对，并利用误差信号动态调节 LC 谐振腔的可变电容——我们便有望兼具晶振的绝对频率精度与片上 LC 谐振腔的高频纯净频谱。这正是锁相环得以诞生的根本原因。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.4 锁相环的基本结构

前半章的分析已将我们推至一处清晰的分水岭：自由振荡器具备充沛的功率与良好的远端频谱纯度，却在工艺、电压与温度变化下产生高达 $plus.minus 120 "MHz"$ 的频率漂移；晶体参考源拥有 $plus.minus 10 "ppm"$ 的极高准确度，却受限于 40 MHz 的低基频。既然一次性出厂校准无法对抗环境的持续扰动，唯一的出路便是引入连续工作的负反馈——实时监测高频振荡器的漂移，并借由晶体参考源不断予以修正。

循此思路，我们来逐步搭建这一反馈系统。首先，原先自由运行的 2.4 GHz 振荡器必须具备一个电学“调谐旋钮”，使其输出频率能够随某一控制电压 $V_( "ctrl" )$ 单调变化；我们将这一模块称为*压控振荡器*（Voltage-Controlled Oscillator, VCO）。其次，为了将 2.4 GHz 的输出与 40 MHz 的参考源置于同一尺度下比较，我们需要按固定比例将高频信号“降速”——每隔 60 个输入周期仅输出 1 个周期脉冲；执行这一操作的数字计数电路称为*分频器*（Frequency Divider，此处分频比 $N=60$）。接下来，系统需要一个比较单元，用以提取参考信号与分频后信号之间的时间对齐误差，并输出正比于该误差的电压或电流脉冲；这便是*鉴相器*（Phase Detector, PD）。最后，鉴相器输出的误差信号不可避免地携带 40 MHz 比较周期的高频纹波，若直接馈入 VCO，将导致输出频率剧烈抖动；因此，必须在鉴相器与 VCO 之间插入一个低通网络，滤除高频分量、仅保留反映慢速漂移的平均直流控制电压，该模块称为*环路滤波器*（Loop Filter, LF）。这四个核心模块首尾相接，便构成了*锁相环*（Phase-Locked Loop, PLL）的基本拓扑（图 3）。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig3-pll.svg", width: 98%),
    caption: [锁相环基本框图]
  )
]


当负反馈环路进入稳态（我们称之为“锁定”状态）时，鉴相器的两个输入端必须保持严格的步调一致，这意味着分频器的输出频率精确等于参考频率，即 $f_( "out" )\/N = f_( "ref" )$，或写为：

$ f_( "out" ) = N dot f_( "ref" ) $

这一看似简单的乘积关系蕴含着惊人的工程价值。由于 $N$ 是由数字逻辑严格确定的整数（$N=60$），输出频率的相对误差与晶体参考源完全一致。当 40 MHz 晶振在全温区内漂移 $plus.minus 10 "ppm"$（即 $plus.minus 400 "Hz"$）时，2.4 GHz 输出的频率偏差被严格锁定在 $plus.minus 10 "ppm" times 2.4 "GHz" = plus.minus 24 "kHz"$ 以内。与自由振荡器 $plus.minus 120 "MHz"$ 的失控漂移相比，反馈环路将频率不确定度压缩了整整 5000 倍。

至此，读者或许会产生一个自然的疑问：既然我们的目标是锁定“频率”，为何比较单元不采用“鉴频器”直接对比两个信号的频率，而要大费周章地比较“相位”？乍看之下，直接锁定频率似乎更为直截了当。然而，任何实际的模拟鉴频环路都仅具有有限的环路增益，这就如同用比例控制器调节水温，稳态下必然残留一个非零的静态频率误差才能维持所需的控制电压 $V_( "ctrl" )$。反之，相位是频率对时间的积分：$phi (t) = integral 2 pi f(t) thin d t$。只要分频信号与参考信号之间存在哪怕 $0.001 "Hz"$ 的微小频差，相位误差就会随时间无休止地累积，直至推动 $V_( "ctrl" )$ 彻底消除这一频差为止。为了建立直觉，不妨想象跑道上并排奔跑的两名选手：倘若后方选手仅凭肉眼估计并模仿前者的瞬时速度，微小的速度偏差终将使二人越拉越远；但若后方选手死死盯住前者的脚后跟，始终将间距维持在半步之内，那么在任意足够长的时间段内，二者的平均步频必然*绝对相等*。对频率而言，比较相位天然引入了一个理想积分器，从而实现了零稳态频差。

这一积分反馈机制同时引出了“环路带宽”的直觉概念。环路滤波器的截止频率决定了反馈系统响应外部扰动的快慢：对于温度变化或电源慢漂（通常在数赫兹至数千赫兹量级），环路能够从容追踪并及时修正 $V_( "ctrl" )$；而对于远快于环路响应速度的瞬态扰动，环路滤波器未来得及改变控制电压，扰动便已过去。我们马上就会看到，这一“快慢分界线”在噪声抑制中扮演着决定性角色。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.5 相位噪声与抖动
#context [#metadata((id: "pll.phase-noise-and-jitter", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "1.5 相位噪声与抖动", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.phase-noise-and-jitter")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.phase-noise-and-jitter ↗]]]]

即便锁相环实现了零平均频差，其输出也绝非教科书上绝对纯净的正弦波。若将 2.4 GHz 振荡器的输出接入一台理想示波器并开启余辉模式，我们会观察到：波形的过零点并非严丝合缝地落在周期 $T_0$ 的整数倍时刻，而是在理想位置附近随机地前后晃动。时域中这种过零点时刻的随机偏差，称为时钟*抖动*（Jitter），通常以其均方根（RMS）值量化。同一物理现象映射到频域，则表现为原本无限尖锐的载波谱线向两侧塌陷出连续的噪声“裙边”。为了与载波绝对功率解耦，工程上在偏离载波频率 $Delta f$ 处取 1 Hz 带宽测量噪声功率，并将其归一化至载波总功率，这一比值定义为*相位噪声*（Phase Noise），记作 $cal(L) ( Delta f)$，单位为 dBc/Hz。

时域的皮秒级晃动与频域的噪声裙边只是同一随机相位起伏的两副面孔。下面的例题将帮助我们锚定它们在 2.4 GHz 射频系统中的具体量级。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 1.2* 某 2.4 GHz 锁相环输出本振信号的周期约为 417 ps。假设在标准通信积分带宽（12 kHz ~ 20 MHz）内，测得该时钟的均方根抖动 $Delta t_( "rms" ) = 1 "ps"$。试计算该抖动占信号周期的百分比与对应的均方根相位误差。]

*解：* 信号精确周期 $T_0 = 1 \/ (2.4 times 10^9 "Hz" ) approx 416.7 "ps"$。因此 $1 "ps"$ 抖动占周期的百分比为 $1\/416.7 approx 0.24%$；一个完整周期对应 $360 degree$，故均方根相位误差 $sigma _ phi approx 0.24% times 360 degree approx 0.86 degree$（即 0.0151 rad）。值得注意的是，此处必须注明积分上下限（12 kHz 与 20 MHz），因为脱离积分带宽谈论总抖动毫无物理意义。

初看计算结果，读者极易掉入一个直觉陷阱：不足周期千分之二点五、仅仅 $0.86 degree$ 的晃动，在日常经验中几乎微不可察，似乎足以应付绝大多数电路了。遗憾的是，现代高阶无线通信对此极为苛刻。以 Wi-Fi 常用的 256-QAM 调制为例，星座图上相邻符号的相位夹角在最外圈尚不足 $4 degree$；本振 $0.86 degree$ 的均方根相位抖动会直接将星座点涂抹成圆弧，仅此一项便会消耗掉约 $-36.4 "dB"$ 的误差矢量幅度（EVM）预算，留给射频前端放大器与混频器的非线性余量将所剩无几。

那么，锁相环内部究竟由谁来为这 1 ps 的抖动负责？答案取决于我们观察的频偏 $Delta f$ 位于环路带宽之内还是之外。在*环路带宽以内*（低频偏处），反馈环路反应敏捷，迫使 VCO 紧紧跟随参考晶振的相位起伏；然而，由于反馈路径中插有 $div 60$ 的分频器，参考端的任何微小相位波动在输出端都会被忠实放大 $N=60$ 倍，表现为带内相位噪声比晶振恶化 $20 log _(10)60 = 35.6 "dB"$（读者不妨回顾 1.3 节，这一数字恰与谐波倍频的噪声恶化代价如出一辙）。反之，在*环路带宽以外*（高频偏处），环路滤波器重重衰减了误差信号，反馈来不及响应快速的相位抖动，VCO 形同自由运行，输出端直接呈现出 VCO 自身优良的远端低噪声裙边。换言之，锁相环巧妙地实施了频域分工：*带内靠参考源锚定近端纯度，带外靠 VCO 兜底远端噪声*，而环路带宽正是权衡二者噪声贡献的交界线（图 4）。

]

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig4-noise.svg", width: 98%),
    caption: [相位噪声与环路带宽分工]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.6 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.1]] #h(5pt) *（错误方案推演：鉴频环路的死穴）* 某工程师试图用“鉴频器”替代鉴相器构建 2.4 GHz 锁频环（$N=60$，$f_( "ref" )=40 "MHz"$）。假设鉴频器与滤波器构成的直流增益为 $A_( "FD" ) "(V/Hz)"$，VCO 调谐增益 $K_( "VCO" ) = 2 pi times 200 "MHz/V"$（即调谐斜率 $K_( "VCO" )\/(2 pi ) = 200 "MHz/V"$）。若环境温度变化导致 VCO 自由振荡频率漂移了 120 MHz（即需产生 $Delta V_( "ctrl" ) = 0.6 "V"$ 予以抵消），为使输出稳态频偏不超过晶振级别的 $plus.minus 24 "kHz"$，前向增益 $A_( "FD" )$ 至少需要多大？若鉴频器存在 1 mV 的输入等效直流失调电压，该失调又会在 2.4 GHz 输出端造成多大的静态频偏？由此说明鉴频方案为何不可行。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.2]] #h(5pt) *（非理想效应：占空比失真与参考杂散）* 在图 3 所示的锁相环中，假设 40 MHz 参考时钟的占空比因缓冲器失配变为 45%（而非理想的 50%）。某设计师为了将比较速率翻倍以拓宽环路带宽，令鉴相器同时在参考时钟与分频时钟的上升沿和下降沿进行比较。试定性分析锁定后 $V_( "ctrl" )$ 上会出现何种周期性纹波，并指出 2.4 GHz 输出频谱上将在何处浮现杂散谱线。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.3]] #h(5pt) *（指标折中：$K_( "VCO" )$ 的两难选择）* 某 1.2 V 供电的 CMOS 锁相环中，环路滤波器输出电压的有效线性范围为 $0.2 "V" tilde.op 1.0 "V"$。为了覆盖 $plus.minus 120 "MHz"$ 的工艺与温度极限漂移，VCO 的最小调谐增益 $K_( "VCO,min" )$（单位：$"rad/(s" dot "V)"$）应设为多少？若为留出充足余量，设计师贸然将 $K_( "VCO" )$ 增大至 $2 pi times 800 "MHz/V"$，当电源耦合在 $V_( "ctrl" )$ 上引入幅度为 $0.5 "μV"$、频率为 $1 "MHz"$ 的正弦纹波时（窄带调频近似下，$beta << 1$，单边带相对载波幅度约为 $frac(K_( "VCO" ) V_m, 2 omega _m) = frac(K_( "VCO" ) V_m, 4 pi f_m)$），输出端的杂散电平将恶化多少 dBc？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.4]] #h(5pt) *（环路带宽与噪声折中）* 已知 40 MHz 晶振的相位噪声底为 $-152 "dBc/Hz"$（暂忽略鉴相器附加噪声），2.4 GHz VCO 的相位噪声在 $Delta f >= 10 "kHz"$ 处服从 $cal(L) _( "VCO" )( Delta f) = -110 - 20 log _(10)( Delta f \/ 1 "MHz" ) "(dBc/Hz)"$。当分频比 $N=60$ 时，为使总积分抖动最小，环路带宽应设置在何处以使带内参考折算噪声与 VCO 噪声恰好相等？若将带宽盲目展宽至 5 MHz，输出抖动将如何变化？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.5]] #h(5pt) *（系统预算反推抖动上限）* 某 5 GHz 频段（$f_( "out" ) = 5.0 "GHz"$）无线收发机要求总 EVM 不劣于 $-38 "dB"$（对应均方根矢量误差 1.26%）。系统架构师将总误差功率的一半分配给本振相位噪声。试求该 5.0 GHz 锁相环允许的最大均方根相位误差（度）以及最大均方根时间抖动（飞秒，fs）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.6]] #h(5pt) *（实验室排障）* 一块刚流片回来的 2.4 GHz 锁相环芯片（$f_( "ref" )=40 "MHz"$，预设 $N=60$，电源电压 1.2 V）在实验室测试时失锁：频谱仪显示输出频率死死停在 2.21 GHz，同时万用表测得 $V_( "ctrl" )$ 钉死在 1.2 V 满量程处（已知该 VCO 具有正调谐极性）。在不拆封芯片的前提下，请给出两种截然不同的潜在故障原因，并设计对应的外部验证步骤。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.1]] #h(5pt) 抵消漂移需 $A_( "FD" ) >= 0.6 "V" \/ (24 "kHz" \/60) = 1.5 times 10^(-3) "V/Hz"$。1 mV 失调折算至参考端等效频差为 667 Hz，乘以 $N=60$ 后在输出端产生 40 kHz 静态频偏，已超出 $plus.minus 24 "kHz"$ 容限；增大增益对输入失调无能为力。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.2]] #h(5pt) 上升沿对齐时参考下降沿提前 $0.05 T_( "ref" ) = 1.25 "ns"$，鉴相器每隔半周期交替输出不对称纠偏脉冲，在 $V_( "ctrl" )$ 上形成基频 40 MHz 的强周期纹波，进而在 $2.4 "GHz" plus.minus 40 "MHz"$ 处诱发显著的参考杂散。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.3]] #h(5pt) 总需覆盖 240 MHz，可用电压摆幅 0.8 V，故 $K_( "VCO,min" ) = 2 pi times 300 "MHz/V"$。在 $V_m = 0.5 "μV"$、$f_m = 1 "MHz"$ 下调制指数 $beta <= 4 times 10^(-4) << 1$，窄带调频近似成立，杂散由 $-82.5 "dBc"$ 升至 $-74.0 "dBc"$，恶化 $20 log _(10)(800\/300) approx 8.5 "dB"$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.4]] #h(5pt) 晶振折算至 2.4 GHz 的带内噪底为 $-152 + 35.6 = -116.4 "dBc/Hz"$。令 VCO 噪声等于该值，解得最优交界带宽约 2.09 MHz。展宽至 5 MHz 会在 2.09–5 MHz 区间强行用较高的参考倍频噪底取代更干净的 VCO 噪声，总抖动显著恶化。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.5]] #h(5pt) 最大均方根相位误差约 $0.51 degree$（0.0089 rad）；5.0 GHz 周期 200 ps，最大时间抖动约 283 fs。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.6]] #h(5pt) 现象表明环路已将 $V_( "ctrl" )$ 推至最高，但 VCO 最高频率仍够不到目标。原因一：工艺慢角导致 VCO 中心频率偏低——下调 $f_( "ref" )$ 至 35 MHz 看能否在 2.1 GHz 恢复锁定。原因二：分频比配置错误（如误设 $N=64$）——锁定后精确测量 $f_( "out" )\/f_( "ref" )$ 的实际比值以核验 $N$。]



#pagebreak()

= 第二章 环路动力学与电荷泵锁相环

在第一章中，我们已经建立起锁相环的基本图像：通过负反馈迫使 VCO 的输出相位追踪参考时钟，并在锁定状态下实现 $f_( "out" ) = N f_( "ref" )$。我们还凭直觉认识到，环路带宽决定了过滤噪声与响应频率跳变的速度。然而，直觉无法替代定量分析。静态相位误差能否彻底消除？环路能容忍多大的初始频差？负反馈会不会演变为失控的振荡器？本章深入锁相环的动态特性，并由此引出当代集成电路中最核心的拓扑结构。

== 2.1 从鉴相器到电荷泵
#context [#metadata((id: "pll.divider-and-pfd", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "2.1 从鉴相器到电荷泵", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.divider-and-pfd")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.divider-and-pfd ↗]]]]

让我们回到第一章的简单锁相环：异或门（或模拟乘法器）鉴相器、无源一阶 $R C$ 低通滤波器与 VCO。初看之下结构简洁优雅，然而仔细审视便会发现两个严重缺陷。

第一个缺陷源于有限的环路直流增益。假设 1.0 V 电源下 VCO 标称控制电压为 0.5 V，而锁定到 2.4 GHz 需要控制电压攀升至 0.8 V。简单鉴相器加 $R C$ 滤波器仅传递输出脉冲的平均值；为了维持 0.8 V，参考时钟与反馈时钟之间必须保持恒定的相位差。换言之，只要所需控制电压偏离中心值，系统就存在不可避免的*静态相位误差*，且随 PVT 漂移。

第二个缺陷更为致命。假设上电瞬间分频反馈频率与参考频率相差 20%，简单鉴相器输出频率等于频差的拍频信号。若拍频远高于 $R C$ 截止频率，信号将被大幅衰减，控制电压仅在均值附近微弱摆动，无法将 VCO 拉向目标频率。这种能够使环路从失锁牵引至锁定的频率窗口称为*捕获范围*（Acquisition Range）；在简单鉴相器结构中，捕获范围与环路带宽被死死捆绑。

要消除静态相位误差，意味着即使相位差趋近于零，控制电压仍能维持任意直流电平——什么样的元件能在零输入时“记住”电压？答案是理想积分器，例如电流源驱动的纯电容。另一方面，要扩大捕获范围，鉴相电路不仅应感知相位超前或滞后，还应辨识频率偏高或偏低。

循着这一思路：用两组边沿触发状态机分别监测参考与反馈上升沿。参考沿先到，产生正脉冲闭合顶部开关，向滤波电容注入恒定电流 $I_( "CP" )$ 抬高控制电压；反馈沿先到，闭合底部开关抽取电流拉低电压；两沿对齐，开关均断开，电荷封存、电压纹丝不动。若参考频率更高，参考沿频繁“跑赢”，电路持续注入电荷强行推向锁定点，捕获范围仅受 VCO 调谐范围限制。这种同时响应相位差与频率差的逻辑电路称为*鉴频鉴相器*（Phase-Frequency Detector, PFD），受其控制的一对开关电流源称为*电荷泵*（Charge Pump, CP）。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig5-pfd.svg", width: 98%),
    caption: [PFD 时序：相位差变成脉冲宽度]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.2 环路的线性模型
#context [#metadata((id: "pll.loop-dynamics-stability", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "2.2 环路的线性模型", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.loop-dynamics-stability")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.loop-dynamics-stability ↗]]]]

敏锐的读者可能会质疑：电荷泵每周期仅在极短脉宽内导通，是离散非线性开关过程，凭什么用连续时间拉普拉斯变换分析？答案在于时间尺度分离：只要环路带宽远小于参考频率（工程上低一个数量级以上），便可用每周期平均注入电流替代离散脉冲，这称为连续时间近似。设相位差为 $Delta phi$，脉宽 $Delta t = ( Delta phi \/2 pi )T_( "ref" )$，平均电流为：

$ overline(I_( "out" )) = frac(I_( "CP" ), 2 pi ) Delta phi $

由此 PFD 与电荷泵在相位域退化为线性增益 $K_( "PD" ) = I_( "CP" )\/(2 pi )$（A/rad）。若负载仅为电容 $C_1$，相位差到控制电压的传递函数为 $I_( "CP" )\/(2 pi C_1 s)$——分母中的 $s$ 正是我们梦寐以求的理想积分作用。

接下来考察 VCO。初学者常犯的错误是将 VCO 视为比例环节。事实上控制电压改变的是角频率 $omega _( "out" ) = omega _0 + K_( "VCO" )V_( "ctrl" )$，而相位是角频率的积分，故 $Phi _( "out" )(s)\/V_( "ctrl" )(s) = K_( "VCO" )\/s$：*VCO 在相位域天生就是理想积分器*。值得注意量纲陷阱：$K_( "VCO" )$ 须以 rad/(s·V) 计，工艺文档若给 Hz/V 须乘 $2 pi$。分频器在相位域仅为衰减因子 $1\/N$。

将各模块串联，仅含单个滤波电容 $C_1$ 时开环传递函数为：

$ H_( "open" )(s) = frac(I_( "CP" ) K_( "VCO" ), 2 pi N C_1 s^2) $

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么 VCO 在相位域里天生是一只理想积分器 $K_( "VCO" )\/s$，而不是比例放大器？*]

这是初学者学锁相环最容易绕晕的第一个弯：控制电压 $V_( "ctrl" )$ 调的明明是频率，分母里怎么凭空冒出一个 $s$？
1. *写出瞬时角频率*：控制电压抬高 $Delta V_( "ctrl" )$，VCO 每秒多转的角速度是 $Delta omega _( "out" )(t) = K_( "VCO" ) Delta V_( "ctrl" )(t)$（比例关系，没有积分）。
2. *但后级鉴相器比较的是“累积跑了多少圈相位”，而不是瞬时速度！* 就像两辆赛车并排跑：哪怕你的车速只比参考车恒定快 $1 "m/s"$，只要一直不减速，两车之间的距离（相位差）就会随时间一秒秒*无限累加*：
   $ Delta phi _( "out" )(t) = integral _0^t Delta omega _( "out" )( tau ) thin d tau = K_( "VCO" ) integral _0^t Delta V_( "ctrl" )( tau ) thin d tau $
3. *翻译到拉普拉斯频域*：时域对时间积分 $integral ( dot ) thin d t$，在 $s$ 域严格等价于除以 $s$（贡献 $-90 degree$ 恒定相移）：
   $ frac( Phi _( "out" )(s), V_( "ctrl" )(s)) = frac(K_( "VCO" ), s) $
- *量纲自检*：分子 $K_( "VCO" )$ 单位是 $"rad/(s" dot "V)"$，乘以输入 $"V"$ 再除以分母 $s$（单位 $"s" ^(-1)$），恰好得到纯净的相位单位 $"rad"$！正因为电荷泵灌纯电容 $C_1$ 给了一个 $1\/s$（$-90 degree$），VCO 自己又自带一个 $1\/s$（$-90 degree$），两者一乘变成 $1\/s^2$（$-180 degree$），不串电阻救场就必死无疑！
]


闭环分母与标准二阶形式 $s^2 + 2 zeta omega _n s + omega _n^2$ 比对，得到自然频率 $omega _n = sqrt(I_( "CP" ) K_( "VCO" )\/(2 pi N C_1))$，而阻尼系数 $zeta = 0$。这一结果令人警觉，但在剖析隐患之前，先用算例锚定量级。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 2.1* 整数分频 PLL 产生 2.4 GHz 本振，$N=60$（$f_( "ref" )=40 "MHz"$），电荷泵电流 $I_( "CP" )=100 "μA"$，VCO 增益 $K_( "VCO" ) = 2 pi times 200 "MHz/V"$，滤波电容 $C_1=100 "pF"$。估算环路带宽量级。]

*解：* $K_( "VCO" ) = 2 pi times 200 times 10^6$ rad/(s·V)，代入得 $omega _n approx 1.83 times 10^6$ rad/s，即 $f_n approx 291 "kHz"$，带宽处于约 300 kHz 量级。

*工程点评：* 第一，291 kHz 远小于 40 MHz 参考频率（约 1/137），验证了连续时间近似的合理性。第二，为把带宽压至数百千赫兹动用了 100 pF 电容；按单位面积电容密度约 2 fF/μm² 估算，仅此电容就占约 50,000 μm² 硅片面积——环路滤波器往往是面积大户，原因正在于此。第三，也是最紧迫的一点：$zeta =0$ 意味着该环路根本无法稳定工作，291 kHz 目前只是“振荡频率”。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.3 稳定性

为什么第一章的简单 $R C$ 环路尚能稳定，换用电荷泵驱动纯电容后却失去阻尼？从频域看：VCO 贡献原点极点（$-90 degree$），电荷泵加纯电容构成第二个积分器（再 $-90 degree$），开环相位死死钉在 $-180 degree$，增益以 $-40$ dB/dec 下降。单位增益交越处*相位裕度*恰好为 $0 degree$，闭环极点位于虚轴 $plus.minus j omega _n$，任何扰动都会使控制电压以 $omega _n$ 无休止摆动——锁相环退化为调制振荡器。

直觉上的冲动是在电容两端*并联*电阻引入阻尼。遗憾的是，这种钓鱼式修补代价惨痛：并联电阻使低频阻抗受限于 $R$，锁定电压 0.8 V 将持续泄放 $0.8\/R$ 的直流电流，PFD 必须每周期重新张开固定相位差窗口补充电荷——费尽心机消灭的静态相位误差卷土重来。

正确的出路是既在直流保留纯电容的无穷大阻抗，又在交越频率附近把相位拉回：将电阻 $R_1$ 与电容 $C_1$ *串联*，滤波器阻抗 $Z_F(s) = R_1 + 1\/(C_1 s) = (R_1 C_1 s + 1)\/(C_1 s)$，开环传递函数变为：

$ H_( "open" )(s) = frac(I_( "CP" ) K_( "VCO" ), 2 pi N C_1) dot frac(R_1 C_1 s + 1, s^2) $

仔细观察：极低频处环路保持双积分特性；频率越过左半平面零点 $omega _z = 1\/(R_1 C_1)$ 后，电容近似短路，阻抗由 $R_1$ 主导，幅频斜率减缓至 $-20$ dB/dec，零点注入正相移（最高 $+90 degree$），总相位从 $-180 degree$ 抬升趋向 $-90 degree$。只要令 $omega _z approx omega _c\/3$ 至 $omega _c\/4$（$omega _c$ 为单位增益交越频率），交越处便可获得 $60 degree$ 以上相位裕度。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig6-bode.svg", width: 98%),
    caption: [串联零点将相位从 −180° 拉回]
  )
]


至此界定术语：系统的*“型”*指开环原点极点（积分器）个数，*“阶”*指闭环分母最高次数。第一章的异或门加 $R C$ 环路是一型二阶；本节串联零点电阻后的电荷泵环路开环拥有两个原点极点、闭环分母二次，称为*二型二阶锁相环*。凭借零静态相位误差与 PFD 的宽广捕获范围，它成为现代片上时钟生成与频率综合的绝对主力。然而串联电阻果真毫无副作用吗？观察每周期电荷泵开关瞬间电阻上的电压跳变，新的麻烦即将浮出水面。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.4 三阶环路与控制电压纹波
#context [#metadata((id: "pll.cp-pll-architecture", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "2.4 三阶环路与控制电压纹波", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "pll.reference-spurs", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "2.4 三阶环路与控制电压纹波", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.cp-pll-architecture")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.cp-pll-architecture ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/pll.reference-spurs")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.reference-spurs ↗]]]]

考察电荷泵注入电流脉冲的瞬态：环路接近锁定时，因失配或泄漏，每周期电荷泵仍开启极短时间注入峰值电流 $I_( "CP" )$。在 $R_1$-$C_1$ 串联支路中，电流突变直接在电阻两端产生瞬时电压跳变 $Delta V_( "ctrl" ) = I_( "CP" ) R_1$，脉冲结束时又瞬间回落。这种周期性矩形纹波直接调制 VCO，在输出频谱载波两侧 $plus.minus f_( "ref" )$ 处产生边带，称为*参考杂散*（Reference Spurs），会混频邻道强干扰、恶化接收机灵敏度。

自然的想法是在 $R_1$-$C_1$ 支路两端再并联小电容 $C_2$：脉冲瞬间高频电流优先流入低阻抗的 $C_2$，电压跳变被平滑为斜坡。但天下没有免费的午餐，滤波器阻抗变为：

$ Z_F(s) = frac(s R_1 C_1 + 1, s^2 R_1 C_1 C_2 + s(C_1 + C_2)) $

系统演变为*二型三阶锁相环*：保留零点 $omega _z = 1\/(R_1C_1)$，高频新增极点 $omega _("p3") = (C_1+C_2)\/(R_1C_1C_2) approx 1\/(R_1C_2)$（当 $C_1 >> C_2$）。新增极点带来负相移侵蚀相位裕度，构成三阶设计的核心折中：$C_2$ 越大纹波抑制越强、杂散越低，但 $omega _("p3")$ 向低频移动、相位裕度恶化。开环相位为 $-180 degree + arctan ( omega \/ omega _z) - arctan ( omega \/ omega _("p3"))$，在几何均值频率处相位裕度最大，故最优设计将交越频率置于 $omega _c = sqrt( omega _z omega _("p3"))$。工程上通常取 $C_2 approx C_1\/10 tilde.op C_1\/5$，保证 $50 degree tilde.op 60 degree$ 相位裕度的同时有效滤除纹波。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig7-ripple.svg", width: 98%),
    caption: [并联小电容抑制控制电压纹波]
  )
]


不仅电阻 $R_1$ 的阶跃会产生纹波，哪怕锁定在稳态平均零电荷点，*真实电荷泵的上下电流失配（$I_( "UP" ) != I_( "DN" )$）、开关时钟馈通与沟道电荷注入*同样会在每个参考周期 $T_( "ref" )$ 制造一正一负抵消的短脉冲电流，在控制电压上留下周期为 $T_( "ref" )$ 的小波纹（振幅记为 $V_m$），如图 17 所示。根据窄带调频理论，控制线上的正弦纹波 $V_m cos ( omega _( "ref" ) t)$ 调制 VCO 后，在载波两侧 $plus.minus f_( "ref" )$ 处激起的参考杂散相对载波幅度近似为：

$ "Spur" ( plus.minus f_( "ref" )) approx 20 log _(10)( frac(K_( "VCO" ) V_m, 2 omega _( "ref" )) ) quad ( "dBc" ) $

由此一眼看清压低参考杂散的四条杠杆：*提高参考频率 $omega _( "ref" )$、压低模拟调谐增益 $K_( "VCO" )$、提高电荷泵上下电流匹配精度、以及靠三阶极点电容 $C_2$ 压低纹波幅度 $V_m$*。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig17-cp-nonideal.svg", width: 98%),
    caption: [电荷泵电流失配与窄脉冲补偿产生控制电压纹波及参考杂散]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.5 锁定时间估算

除频谱纯度与稳定性外，频率跳变后的*锁定时间*在跳频系统中同样至关重要。尽管三阶环路精确响应涉及三次方程求根，但在合理设计（$C_1 >> C_2$、相位裕度约 $60 degree$）下瞬态包络由阻尼二阶系统主导，衰减率约 $zeta omega _n approx omega _c\/2$。锁定时间可近似估算为：

$ t_( "lock" ) approx frac(2, omega _c) ln ( frac( Delta f_( "step" ), f_( "tol" )) ) $

其中 $Delta f_( "step" )$ 为频率跳变步长，$f_( "tol" )$ 为允许残余误差。注意此式仅考虑线性小信号跟踪；跳变过大导致周期滑脱时实际锁定时间显著延长。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 2.2* 2.4 GHz 三阶 PLL，交越带宽 $f_c=300 "kHz"$，相位裕度约 $60 degree$。信道切换跳变 20 MHz，估算稳定至 $plus.minus 1$ ppm 以内的时间。]

*解：* 容差 $f_( "tol" ) = 2.4 times 10^9 times 10^(-6) = 2.4 "kHz"$；$omega _c = 2 pi times 300 "kHz" approx 1.885 times 10^6$ rad/s。代入得 $t_( "lock" ) approx frac(2, omega _c) ln ( frac(20 "MHz" , 2.4 "kHz" ) ) approx 9.6 "μs"$。

*点评：* 300 kHz 带宽约 10 μs 完成 1 ppm 锁定；若为压低杂散将带宽缩至 30 kHz，锁定时间恶化至近 100 μs，在高速时分双工系统中往往不可接受。带宽选择始终受制于杂散、相位噪声与锁定速度三者的博弈。

]

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.6 设计流程小结

二型三阶电荷泵 PLL 的参数可通过自顶向下流程反推。假定已给定参考频率、分频比 $N$ 与 VCO 增益 $K_( "VCO" )$：

1. *确定环路带宽 $omega _c$*：满足连续时间近似（$omega _c <= omega _( "ref" )\/10$，Gardner 极限），并在噪声、杂散与锁定速度间折中。
2. *选电容比 $b=C_1\/C_2$ 定相位裕度*：零点 $omega _z=1\/(R_1C_1)$、极点 $omega _p=(1+b) omega _z$，令 $omega _c= sqrt( omega _z omega _p)$，则 $sin ( "PM" ) = b\/(b+2)$。目标 PM 约 $60 degree$ 时 $b approx 13$；工程折中常取 $b$ 在 4–8（PM 约 $48 degree$–$53 degree$）。
3. *反推主电容 $C_1$*：由单位增益条件 $|T(j omega _c)|=1$ 得 $C_1 = frac(I_( "CP" )K_( "VCO" ), 2 pi N omega _c^2) dot frac(b, sqrt(1+b) )$。
4. *顺次确定 $C_2=C_1\/b$ 与 $R_1= sqrt(1+b) \/( omega _c C_1)$*。
5. *复核*：带宽与参考频率之比、纹波极点位置、电容面积与电荷泵电流功耗。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.7 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.1]] #h(5pt) 要求相位裕度 $60 degree$，纯三阶无源滤波器理论下电容比 $b=C_1\/C_2$ 最小应为多少？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.2]] #h(5pt) 设计 2.4 GHz 电荷泵 PLL：$f_( "ref" )=20 "MHz"$，$I_( "CP" )=100 "μA"$，$K_( "VCO" )=2 pi times 400 "MHz/V"$，目标带宽 $f_c=1 "MHz"$，$b=8$。求 $C_1$、$C_2$、$R_1$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.3]] #h(5pt) 习题 2.2 中工艺角偏移使实际 $K_( "VCO" )$ 增大 2 倍，无源网络与 $I_( "CP" )$ 不变。定量评估交越频率与相位裕度的变化趋势。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.4]] #h(5pt) 工程师为省面积移除 $C_2$（令 $C_2=0$）。分析对控制电压与输出频谱的致命后果。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.5]] #h(5pt) 将 $I_( "CP" )$ 与 $N$ 同时扩大 4 倍，带宽与无源元件不变。相位裕度是否改变？电荷泵带内相位噪声如何变化？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.6]] #h(5pt) 阻尼比 $zeta =0.707$ 的 PLL，$f_c=500 "kHz"$，频率误差需衰减至原先 1%，估算锁定时间。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.1]] #h(5pt) 由 $sin ( "PM" )=b\/(b+2)$，PM$=60 degree$ 得 $b approx 12.93$，至少取 13。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.2]] #h(5pt) $N=120$，$omega _c=2 pi times 10^6$ rad/s。$C_1 approx 22.5 "pF"$，$C_2 approx 2.81 "pF"$，$R_1 approx 21.2 "kΩ"$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.3]] #h(5pt) 开环增益与 $K_( "VCO" )$ 成正比，交越频率约增大至 $2 omega _c$，更靠近高频极点，相位裕度明显下降，瞬态出现过冲振铃。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.4]] #h(5pt) 滤波器退化为 $R_1$ 串 $C_1$，电荷泵阶跃电流在 $V_( "ctrl" )$ 上产生不可消除的电压跳变 $Delta V=I_( "CP" )R_1$，每周期纹波调制 VCO，在 $f_( "out" ) plus.minus f_( "ref" )$ 处产生极强参考杂散。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.5]] #h(5pt) 环路增益正比于 $I_( "CP" )\/N$，比值不变故带宽与相位裕度不变。在过驱动电压 $V_( "ov" )$ 恒定时，电荷泵输入等效带内相位噪声功率谱密度 $S_( phi , "in,CP" ) prop 1\/I_( "CP" )$，$I_( "CP" )$ 扩大 4 倍时输入等效噪声下降约 6 dB；但折算至 PLL 输出端时还需乘以 $N^2$（即 $prop N^2\/I_( "CP" )$），故 $N$ 与 $I_( "CP" )$ 同步扩大 4 倍后，*输出端电荷泵噪声反而恶化 $+6 "dB"$*（$+12 "dB" - 6 "dB"$），而参考源、PFD 与分频器折算至输出的噪声则恶化 $+12 "dB"$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.6]] #h(5pt) 衰减率 $zeta omega _n approx omega _c\/2 approx 1.57 times 10^6 "s" ^(-1)$，$T_( "lock" ) approx ln (100)\/(1.57 times 10^6) approx 2.93 "μs"$。]



#pagebreak()

= 第三章 VCO 与相位噪声

前两章已经把电荷泵锁相环的闭环骨架搭了起来：借助 PFD 与无源滤波器，我们既消除了静态相位误差，又通过串联零点与并联小电容驯服了稳定性与纹波。然而，在 1.5 节我们曾经说过一句颇具分工意味的话——*带内靠参考，带外靠 VCO*。无论环路设计得多么精致，一旦频偏跨过环路带宽，输出时钟的频谱纯度几乎完全取决于 VCO 自身。本章回到这颗高速心脏：LC 振荡器究竟如何从一团热噪声中自行“长”出正弦波？为什么它的频谱不是一根细针而是拖着长长的裙边？又该如何决定环路带宽，让参考源与 VCO 的噪声总和降到最低？

== 3.1 LC 振荡器如何起振
#context [#metadata((id: "pll.vco-phase-noise", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "3.1 LC 振荡器如何起振", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.vco-phase-noise")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.vco-phase-noise ↗]]]]

考察一个由理想电感 $L$ 和理想电容 $C$ 并联组成的回路。若在 $t=0$ 时刻向电容注入初始电荷，回路将在角频率 $omega _0 = 1\/ sqrt(L C)$ 处维持等幅余弦振荡。然而，现实中的片上电感存在不可忽略的金属寄生电阻和衬底欧姆损耗，这些损耗在宏观上等效为一个与 $L$、$C$ 并联的有耗电导 $G_p$（或并联等效电阻 $R_p = 1\/G_p$）。一旦初始激励结束，储存在电场与磁场中的能量每周期都将被 $R_p$ 转化为热能，两端电压表现为指数衰减的振荡：

$ v(t) = V_0 exp (- frac(t, 2 R_p C) ) cos ( omega _0 t) $

要抵消这种衰减，必须在物理上构造一个瞬时补充能量的电路网络。最直接的思路是将一个能够提供能量的有源网络（例如交叉耦合 MOS 对管）并联在谐振腔两端，该网络在小信号扰动下的等效输入导纳呈现负实部，即所谓“负阻” $-R_N$。对于单管跨导为 $g_m$ 的差分交叉耦合对，从谐振腔两端看进去的等效负电导为 $-g_m\/2$（即 $G_( "active" ) = g_m\/2$）。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig12-vco-startup.svg", width: 98%),
    caption: [LC 振荡器负阻模型与起振极限环包络]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *两只普通的 NMOS 管交叉连一下栅漏，怎么就变出了违背直觉的“负电阻 $-2\/g_m$”？*]

普通电阻流进正电流一定消耗能量（$v\/i > 0$）；所谓“负电阻”，只是小信号下*端口电压升高时，有源管反而往外吐电流（$i_( "in" )\/v_( "test" ) < 0$）*，把直流电源的能量泵进 LC 谐振腔！三步就能算明白：
1. 在交叉耦合对 $M_1, M_2$ 的差分漏极端施加测试小电压 $v_( "test" ) = v_X - v_Y$（令左端 $v_X = +v_( "test" )\/2$，右端 $v_Y = -v_( "test" )\/2$）。
2. 因为栅漏交叉互连，$M_1$ 的栅极接在右端 $v_("g1") = v_Y = -v_( "test" )\/2$，而 $M_2$ 的栅极接在左端 $v_("g2") = v_X = +v_( "test" )\/2$（对称虚地源极 $v_s = 0$）。
3. 看流入左端节点 $X$ 的小信号电流：$i_X = i_("d1") = g_m v_("gs1") = g_m (-v_( "test" )\/2) = - frac(g_m, 2) v_( "test" )$！
   电压是正的 $+v_( "test" )$，吸进去的电流却是负的 $- frac(g_m, 2) v_( "test" )$（实际在往外泵能！），故差分端口等效电阻精确等于：
   $ R_( "in,diff" ) = frac(v_( "test" ), i_X) = - frac(2, g_m) => G_( "active" ) = frac(g_m, 2) $
只要这股泵能电导 $g_m\/2$ 大于电感损耗电导 $1\/R_p$（工程留 $2.5 tilde.op 3$ 倍安全裕量），微弱的热噪声涟漪就会每晃一周期长大一圈，直到大信号开关限幅稳在等幅极限环上！
]


从反馈控制系统的经典视角切入，振荡可以被视为正反馈放大器在特定频率下的不稳定现象。若开环传递函数为 $H(s)$，闭环传递函数为：

$ frac(Y(s), X(s)) = frac(H(s), 1 - H(s)) $

巴克豪森判据指出，系统在 $omega _0$ 维持等幅自激振荡的稳态条件是：

$ |H(j omega _0)| = 1 quad "且" quad angle H(j omega _0) = 0 degree mod (360 degree ) $

很多初学者容易在此陷入思维陷阱：如果芯片上电初始状态下环路增益严格等于 1，振荡器实际上无法可靠启动。片上电路在通电初瞬没有正弦信号输入，驱动起振的唯一源动力是晶体管沟道的热噪声或电源上电时的瞬态阶跃扰动。为了使随机热噪声中微弱的 $omega _0$ 分量能够按指数规律迅速建立为可观的摆幅，闭环极点必须在初始阶段被推入复平面的右半开平面（RHP）。这意味着在小信号工作点处，设计必须满足：

$ |H(j omega _0)|_( "small-signal" ) > 1 quad <=> quad |-R_N| < R_p quad ( "即" G_( "active" ) > G_p) $

在实际工程设计中，为抵消工艺角（Corner）、电源电压和温度（PVT）波动对晶体管跨导以及电感 $Q$ 值的削弱，起振安全裕量（Start-up Factor）通常取：

$ alpha = frac(G_( "active" ), G_p) = frac(g_m R_p, 2) >= 2.5 tilde.op 3 $

极点一旦进入右半平面，信号幅度按 $exp ( sigma t)$ 发散，为何振幅不会最终烧毁芯片？

答案在于大信号非线性限幅。随着差分电压摆幅增大，交叉耦合对管的偏置电流开始出现硬开关截断，或者晶体管在波峰处进入深线性区（深三极管区）。利用一阶描述函数法（Describing Function）定义基波等效跨导 $G_m(A)$，它会随振幅 $A$ 的增大而单调收缩。振荡回路最终自适应地稳定在平衡点 $A_0$：

$ G_m(A_0) R_p = 1 $

此时闭环复极点从右半平面退回虚轴，精确锚定在 $plus.minus j omega _0$ 上，形成稳定的周期极限环（Limit Cycle）。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.2 相位噪声的物理来源

将一个自由振荡的 VCO 输出接至高动态范围频谱分析仪，屏幕上出现的绝不是一条理想的狄拉克 $delta$ 脉冲，而是一个中心在 $omega _0$、向两翼延伸并逐渐落入平底的连续扩散谱。时域中由随机热扰动引起的过零点晃动（Jitter），在频域直接表现为载波邻近的相位噪声 $cal(L) ( Delta omega )$。

相位噪声的标准定义为：在偏离载波中心角频率 $Delta omega$（或频偏 $Delta f$）处的 $1 "Hz"$ 测量带宽内，单边带（SSB）噪声功率与载波总功率之比，单位为 $"dBc/Hz"$：

$ cal(L) ( Delta omega ) = 10 log _(10) [ frac(P_( "sideband" )( omega _0 + Delta omega , 1 "Hz" ), P_( "carrier" )) ] $

=== Leeson 经验模型与物理图景

振荡器内部不可避免地存在白噪声（热噪声、散粒噪声）。并联谐振回路在谐振点附近的导纳近似为：

$ Y(j omega _0 + j Delta omega ) approx G_p + j 2 C Delta omega = frac(1, R_p) ( 1 + j 2 Q frac( Delta omega , omega _0) ) $

其中谐振腔有载品质因数 $Q = R_p C omega _0 = R_p \/ ( omega _0 L)$。当频偏远超出谐振半带宽（$Delta omega >> omega _0\/(2 Q)$）时，电感与电容形成低阻抗分流通道，腔体阻抗模值平方按 $1\/ Delta omega ^2$ 滚降：

$ |Z(j omega _0 + j Delta omega )|^2 approx R_p^2 dot frac(1, 4 Q^2 ( frac( Delta omega , omega _0) )^2) $

白噪声电流注入该选频阻抗后转化为电压扰动。在幅度限幅机制的作用下，幅度扰动被迅速拉回极限环，而正交的相位扰动没有任何恢复力约束，表现为随机游走（维纳积分过程）。Leeson 据此给出了经典的相位噪声唯象模型：

$ cal(L) ( Delta omega ) = 10 log _(10) [ frac(2 F k T, P_( "sig" )) ( 1 + ( frac( omega _0, 2 Q Delta omega ) )^2 ) ( 1 + frac( Delta omega _(1\/f^3), | Delta omega |) ) ] $

式中 $F >= 1$ 为考虑有源器件噪声与周期时变效应的经验噪声因子，$k$ 为玻尔兹曼常数，$T$ 为绝对温度，$P_( "sig" ) = V_( "rms" )^2 \/ R_p$ 为谐振腔内消耗在等效损耗电阻上的基波信号功率（对于差分峰值为 $V_p$ 的正弦摆幅，$P_( "sig" ) = V_p^2 \/ (2 R_p)$），$Delta omega _(1\/f^3)$ 为 $1\/f^3$ 转折角频率。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig8-leeson.svg", width: 98%),
    caption: [振荡器相位噪声的三个区域]
  )
]


整条频谱呈现出鲜明的三段式渐近特征：
1. *$1\/f^3$ 滚降区（近端频偏）*：器件低频闪烁噪声（$1\/f$ 噪声）经开关非线性上变频至载波附近，再被谐振腔积分，以 $-30 "dB/dec"$ 斜率陡峭下降；
2. *$1\/f^2$ 滚降区（中频偏）*：由谐振腔电阻与晶体管沟道热噪声主导，白噪声经相位积分滤波后以 $-20 "dB/dec"$ 下降；
3. *平坦宽带噪声底（远端频偏）*：远离谐振腔带宽后，输出缓冲器（Buffer）自身的热噪声直接叠加到输出端，不再随频偏滚降。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.3 闪烁噪声上变频与波形对称性

Leeson 模型把微观物理压缩进了经验常数 $F$，却没有回答一个至关重要的问题：*同样大小的噪声电流，在振荡周期的不同时刻注入，造成的相位破坏相同吗？* Hajimiri 提出的 ISF（Impulse Sensitivity Function, ISF，记为 $Gamma ( omega _0 t)$）从时域给出了清晰答案。

观察一个正弦电容电压波形。如果在波形到达*波峰或波谷*（$d v\/ d t = 0$）的瞬间注入一束脉冲电荷 $Delta q$，电压瞬间被抬高或压低一点，随后被振幅限幅拉回，但*过零点几乎不动*——此时对相位的灵敏度接近零。相反，如果在电压*穿过零点*（$| d v\/ d t|$ 最大）的瞬间注入同样的电荷 $Delta q$，波形必须立即横向平移，过零点被永久推前或推后——此时相位灵敏度达到最大值。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig13-isf.svg", width: 98%),
    caption: [脉冲注入时刻与ISF（Impulse Sensitivity Function）]
  )
]


将无量纲周期函数 $Gamma ( omega _0 t)$ 展开为傅里叶级数：

$ Gamma ( omega _0 t) = frac(c_0, 2) + sum _(n=1)^( infinity ) c_n cos (n omega _0 t + theta _n) $

低频器件噪声电流经过与 $Gamma ( omega _0 t)$ 的时变加权后积分转化为相位误差。其中直流分量 $c_0$ 直接决定了器件低频 $1\/f$ 噪声是否会被搬移到载波近端形成 $1\/f^3$ 相位噪声：

$ cal(L) ( Delta omega )_(1\/f^3) prop ( frac(c_0, Delta omega ) )^2 S_(i,1\/f) $

由此得到一条极为实用的版图与电路设计准则：*若振荡波形满足半波奇对称性 $v(t + T_0\/2) = -v(t)$，其 ISF 函数的正负半周面积恰好抵消，直流系数 $c_0 equiv 0$。* 在传统纯 NMOS 交叉耦合对中，波形上升与下降的斜率与非线性电容变化不对称，$c_0$ 明显非零；采用互补型（NMOS + PMOS）推挽交叉耦合结构并对寄生电容做对称匹配，可以显著压低 $c_0$，将 $1\/f^3$ 转折频偏压低数倍至一个数量级。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.4 环形振荡器与 LC 振荡器的权衡

在片上系统（SoC）中，设计师常常面对一个现实抉择：是选用面积极小的环形振荡器，还是占据大片顶层金属的 LC 振荡器？环形振荡器依靠反相器链累计 $180 degree$（单端奇数级）或差分交叉反相满足自激条件，每级翻转都将电容储能彻底耗散为焦耳热，缺乏无源电抗元件的往返储能机制，等效品质因数 $Q approx 1$。而 2.4 GHz 片上厚金属螺旋电感构成的 LC 谐振腔，$Q$ 值通常在 $10 tilde.op 15$ 之间。下表汇总了两者的核心工程差异：

#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*对比维度*], [*LC 谐振振荡器*], [*环形振荡器（Ring VCO）*],
      [等效品质因数 $Q$], [约 $10 tilde.op 15$（2.4 GHz 片上电感）], [约 $1$（无储能回流）],
      [典型硅片面积], [$0.1 tilde.op 0.3 "mm" ^2$（电感主导）], [$0.002 tilde.op 0.01 "mm" ^2$（极紧凑）],
      [连续调谐范围], [较窄（约 $plus.minus 10% tilde.op plus.minus 20%$，需开关电容阵列）], [极宽（可达数倍频程）],
      [相位噪声与 FoM], [优（典型 $180 tilde.op 190 "dBc/Hz"$）], [差约 $20 tilde.op 30 "dB"$（典型 $150 tilde.op 160 "dBc/Hz"$）],
      [典型应用场景], [射频收发机本振、高速 SerDes 主时钟], [数字时钟倍频、低成本 CDR、片上辅助时钟],
    )
  )
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 3.1* 某 65 nm CMOS 蓝牙/ZigBee 收发机工作在载波 $f_0 = 2.4 "GHz"$。评估两款功耗相同的候选 VCO（假设电源电压 $V_( "DD" ) = 1.2 "V"$、核心偏置电流 $I_( "core" ) = 2.5 "mA"$，均为仿真估算值）：]
- *方案 A（LC 振荡器）*：片上差分电感 $Q = 12$，面积 $0.18 "mm" ^2$，在 $Delta f = 1 "MHz"$ 频偏处相位噪声为 $-120 "dBc/Hz"$；
- *方案 B（四级差分环形振荡器）*：面积 $0.003 "mm" ^2$，在 $Delta f = 1 "MHz"$ 频偏处相位噪声为 $-92 "dBc/Hz"$。

试计算两者的优值（Figure of Merit, FoM），并结合前两章 $f_( "BW" ) = 300 "kHz"$ 的锁相环系统做工程点评。

*解：* 振荡器通用归一化优值定义为：

$ "FoM" = - cal(L) ( Delta f) + 20 log _(10)( frac(f_0, Delta f) ) - 10 log _(10)( frac(P_( "diss" ), 1 "mW" ) ) $

两者直流功耗均为 $P_( "diss" ) = 1.2 "V" times 2.5 "mA" = 3.0 "mW"$。频率与功耗归一化项分别为：

$ 20 log _(10)( frac(2.4 "GHz" , 1 "MHz" ) ) approx 67.60 "dB" , quad 10 log _(10)(3.0) approx 4.77 "dB" $

于是得到：

$ "FoM" _A = 120 + 67.60 - 4.77 approx 182.8 "dBc/Hz" $

$ "FoM" _B = 92 + 67.60 - 4.77 approx 154.8 "dBc/Hz" $

*工程点评：* 方案 A 在相同功耗下领先整整 $28 "dB"$。回到前两章设计的 $300 "kHz"$ 带宽 PLL（$f_( "ref" ) = 40 "MHz" , N = 60$），环路在 $1 "MHz"$ 处早已失去对 VCO 噪声的抑制能力。若强行采用方案 B，$-92 "dBc/Hz"$ 的带外相噪在接收机面对邻道强干扰时会引发灾难性的倒混频（Reciprocal Mixing），将干扰信号直接搬移进基带（典型蓝牙接收机本振在 $1 "MHz"$ 处通常要求优于 $-112 "dBc/Hz"$）。因此，尽管环形振荡器省下了约 $98%$ 的面积，在低噪声射频合成中仍难以取代 LC 振荡器。
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *钓鱼时刻*：既然 Leeson 公式告诉我们相位噪声与信号功率 $P_( "sig" )$ 成反比，那只要一直加大尾电流 $I_( "core" )$ 把摆幅做大，相位噪声是不是就能无限变好？]

*陷阱纠偏*：不会。LC 振荡器存在*电流受限区*与*电压受限区*两个阶段。在电流受限区，加大电流确实能线性增大摆幅 $V_p approx frac(2, pi ) I_( "core" ) R_p$，信号功率上升使相噪按预期改善。然而一旦摆幅触及电源轨 $V_( "DD" )$（电压受限区），尾电流源管会被迫进入线性区甚至失去高输出阻抗，不仅摆幅无法继续抬升，谐振腔还会被导通的开关管并联拖低等效 $Q$ 值，同时把尾电流源噪声更直接地耦合进输出——结果往往是功耗翻倍，相位噪声反而停滞甚至恶化。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.5 环路带宽的噪声最优
#context [#metadata((id: "pll.loop-bandwidth-tradeoff", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "3.5 环路带宽的噪声最优", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.loop-bandwidth-tradeoff")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.loop-bandwidth-tradeoff ↗]]]]

在闭环 PLL 中，输出相位噪声是多个独立噪声源经过各自噪声传递函数（NTF）塑形后的功率叠加。若把晶振、PFD、电荷泵与分频器的噪声统一折算为参考输入端等效相位噪声功率谱密度 $cal(L) _( "in,eq" )( Delta f)$，再计入 VCO 自身的自由振荡相位噪声 $cal(L) _( "VCO" )( Delta f)$，则闭环输出为（参见第一章图 4）：

$ cal(L) _( "out" )( Delta f) = N^2 dot cal(L) _( "in,eq" )( Delta f) dot | frac(H_( "open" )("j2" pi Delta f), 1 + H_( "open" )("j2" pi Delta f)) |^2 + cal(L) _( "VCO" )( Delta f) dot | frac(1, 1 + H_( "open" )("j2" pi Delta f)) |^2 $

该式揭示了经典分工：
- *带内（$Delta f < f_( "BW" )$）*：环路对参考与 PFD/CP 等效噪声呈现低通特性（直流增益为 $N$，功率放大 $N^2$ 倍即 $20 log _(10)N "dB"$）；
- *带外（$Delta f > f_( "BW" )$）*：环路对 VCO 噪声呈现高通特性（高于 $f_( "BW" )$ 后增益趋于 1，输出退化为自由振荡 VCO 频谱）。

当带内折算噪底近似平坦、且 VCO 相位噪声在交越区按 $-20 "dB/dec"$ 滚降时，总积分抖动最小的最优环路带宽恰好位于*两条渐近线的交点* $f_( "BW,opt" )$（如图 18 几何所示）：

$ N^2 dot cal(L) _( "in,eq" )(f_( "BW,opt" )) = cal(L) _( "VCO" )(f_( "BW,opt" )) $

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig18-loop-bw-opt.svg", width: 98%),
    caption: [带内参考/电荷泵噪声与带外 VCO 噪声交点决定最优环路带宽]
  )
]


从输出相位噪声到时域均方根抖动（RMS Jitter）的积分换算为（*必须注明积分上下限 $[f_1, f_2]$*）：

$ sigma _t = frac(1, 2 pi f_0) sqrt(2 integral _(f_1)^(f_2) cal(L) _( "out" )( Delta f) thin d ( Delta f)) $

注意根号内的因子 2 来自双边带（上、下边带）功率合成：单边带相噪 $cal(L) ( Delta f)$ 只积分正频偏一侧，故须乘 2 才等于总相位方差 $sigma _ phi ^2$。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 3.2* 某 2.4 GHz 整数分频 PLL（$f_( "ref" ) = 40 "MHz" , N = 60$）的参考与 PFD/CP 综合输入等效噪底为 $-150 "dBc/Hz"$（假设带内平坦）。VCO 自由振荡相位噪声在关注频段内满足 $-20 "dB/dec"$ 滚降，且在 $1 "MHz"$ 处为 $-120 "dBc/Hz"$。在理想砖墙交越近似下，求最优环路带宽 $f_( "BW,opt" )$，并比较 $f_( "BW" ) = 100 "kHz"$、$f_( "BW,opt" )$ 与 $2 "MHz"$ 三种设定在 $10 "kHz" tilde.op 20 "MHz"$ 积分带内的均方根抖动（理论估算值）。]

*解：* 首先将输入等效噪底折算到 2.4 GHz 输出端：

$ cal(L) _( "in,out" ) = -150 + 20 log _(10)(60) approx -150 + 35.56 = -114.44 "dBc/Hz" $

令 VCO 相位噪声等于该值：

$ -120 - 20 log _(10)( frac(f_( "BW,opt" ), 1 "MHz" ) ) = -114.44 => f_( "BW,opt" ) = 1 "MHz" times 10^(-5.56\/20) approx 527 "kHz" $

在砖墙近似下，积分相位方差分为带内（常数积分）与带外（$1\/ Delta f^2$ 解析积分）两段：

$ sigma _ phi ^2 = 2[ cal(L) _( "in,out" )(f_( "BW" ) - f_1) + cal(L) _( "VCO" )(1 "MHz" ) thin (1 "MHz" )^2( frac(1, f_( "BW" )) - frac(1, f_2) ) ] $

代入 $f_1 = 10 "kHz"$、$f_2 = 20 "MHz"$ 与 $f_0 = 2.4 "GHz"$ 计算可得：
- $f_( "BW" ) = 100 "kHz"$：VCO 低频噪声未能被充分抑制，$sigma _t approx 300.6 "fs"$（相位误差 $0.260 degree$）；
- $f_( "BW" ) = 527 "kHz"$（最优）：$sigma _t approx 180.6 "fs"$（相位误差 $0.156 degree$）；
- $f_( "BW" ) = 2 "MHz"$：过多放大了带内参考/PFD 噪声，$sigma _t approx 258.8 "fs"$（相位误差 $0.224 degree$）。

*工程点评：* 相比偏窄的 $100 "kHz"$ 或偏宽的 $2 "MHz"$，对准交点可将积分抖动降低 $30% tilde.op 40%$。实际二型三阶环路在交越处还存在数 dB 的噪声隆起（Peaking），故工程上常把目标带宽放在交点略偏下一点，同时复核参考杂散与锁定时间预算。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.6 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.1]] #h(5pt) *（直觉：起振条件）* 某 LC 振荡器小信号环路增益恰好设计为 $|H(j omega _0)| = 1.00$。请解释它在真实芯片上为何无法稳定起振，以及工程中为何要留出 $alpha >= 2.5 tilde.op 3$ 的负阻裕量。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.2]] #h(5pt) *（直觉：波形对称性与 $1\/f^3$ 拐角）* 与纯 NMOS 交叉耦合 LC 振荡器相比，互补型 NMOS-PMOS 交叉耦合结构为何能显著降低载波近端的 $1\/f^3$ 相位噪声？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.3]] #h(5pt) *（直觉：电流受限 vs 电压受限）* 设计师将一颗 LC VCO 的尾电流从 $3 "mA"$ 提高到 $6 "mA"$，却发现 $1 "MHz"$ 处相位噪声仅改善 $0.4 "dB"$ 甚至略有恶化。请指出最可能的工作区原因，并给出两条排查或改进方向。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.4]] #h(5pt) *（数值计算：起振跨导估算）* 一个 2.4 GHz 差分 LC 谐振腔采用 $L = 1.5 "nH"$、总电容 $C = 2.93 "pF"$，并联等效损耗电阻 $R_p = 270 Omega$。求谐振频率 $f_0$、品质因数 $Q$，以及为满足 $3 times$ 起振安全裕量所需的单管最小小信号跨导 $g_m$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.5]] #h(5pt) *（数值计算：电感 $Q$ 值收益）* 若保持工作频率、信号功率 $P_( "sig" )$ 与噪声因子 $F$ 不变，通过工艺改用顶层厚铜电感将 $1\/f^2$ 区的谐振腔品质因数从 $Q = 10$ 提升到 $Q = 15$，远小于谐振半带宽内的相位噪声理论上能改善多少 dB？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.6]] #h(5pt) *（实验排障：双模振荡与起振异常）* 一颗宽带 LC VCO 流片测试时偶尔停振，或在高于设计频率数倍处出现微弱寄生振荡；将电源电压从 $1.0 "V"$ 抬到 $1.2 "V"$ 后主振荡频率可恢复，但相位噪声远劣于预期。请提出两种可能原因及对应的验证方法。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.1]] #h(5pt) $|H|=1$ 只能维持既有等幅波，无法从微弱热噪声中按指数放大建立摆幅，且工艺/温度波动极易使实际 $|H|<1$ 导致停振。留出 $alpha >= 2.5 tilde.op 3$ 可保证全 PVT 角下初始极点位于右半平面并实现快速起振。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.2]] #h(5pt) 互补推挽结构平衡了上下半周充放电斜率，使振荡波形更接近半波奇对称，从而压低 ISF 函数的直流系数 $c_0$，切断低频 $1\/f$ 噪声直接上变频为 $1\/f^3$ 相噪的主要通路。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.3]] #h(5pt) VCO 已进入电压受限区，摆幅受 $V_( "DD" )$ 钳制、尾电流管可能进入线性区，并拉低谐振腔有效 $Q$ 值。可考虑：改用低损耗高 $Q$ 电感与更高 $R_p$ 以在较低电流下获得同等摆幅，或增大电源裕量/优化偏置采用尾滤波电感技术抑制二次谐波噪声。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.4]] #h(5pt) $omega _0 = 1\/ sqrt(1.5 times 10^(-9) times 2.93 times 10^(-12)) approx 1.508 times 10^(10) "rad/s"$，故 $f_0 approx 2.40 "GHz"$；$omega _0 L approx 22.63 Omega$，得 $Q = 270 \/ 22.63 approx 11.9$。临界起振需 $g_(m, min ) = 2\/R_p approx 7.41 "mS"$，满足 $3 times$ 安全裕量需 $g_m >= 22.2 "mS"$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.5]] #h(5pt) 在 $1\/f^2$ 区 $cal(L) prop 1\/Q^2$，改善量为 $20 log _(10)(15\/10) approx 3.52 "dB"$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.6]] #h(5pt) 原因一：主谐振腔 $Q$ 值低于仿真或有源跨导偏小（低温/慢角余量不足），抬升 $V_( "DD" )$ 勉强起振但管子工作点劣化——可测量启动电流与各温度角下的起振阈值。原因二：电源走线或电感耦合形成寄生高频谐振腔（自谐振或封装寄生），引发高频寄生振荡——可扫描供电去耦并借助频谱仪宽带观测确认是否存在额外谱峰。]



#pagebreak()

= 第四章 小数分频与 Sigma-Delta 调制
#context [#metadata((id: "pll.fractional-n-sigma-delta", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "第四章 小数分频与 Sigma-Delta 调制", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.fractional-n-sigma-delta")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.fractional-n-sigma-delta ↗]]]]

在前三章中，锁相环被视为一个纯粹的整数倍频系统：输出频率严格锁定在参考频率的整数倍上，即 $f_( "out" ) = N f_( "ref" )$。这一约束在电路结构上最为直观，却在现代无线通信与高速频率合成中制造了一对尖锐的矛盾：*细频率步进*要求极低的参考频率，而*低相位噪声与快速锁定*却渴望极高的参考频率。本章将正面拆解这一困局，并展示小数分频与 Sigma-Delta（$Sigma Delta$）调制如何打破频率分辨率、环路带宽与相位噪声之间的死锁。

== 4.1 整数分频的困境回顾

考察一个工作在 2.4 GHz ISM 频段的低功耗蓝牙（BLE）收发机，其信道间隔为 $2 "MHz"$。若坚持采用整数分频锁相环，频率步进等于参考频率，这意味着参考频率最高只能取 $f_( "ref" ) = 2 "MHz"$。为了合成首个信道 $f_( "out" ) = 2402 "MHz"$，分频比必须设为：

$ N = frac(2402 "MHz" , 2 "MHz" ) = 1201 $

如此巨大的分频比会同时带来两个严重后果：

1. *带内相位噪声被剧烈放大*：参考源、鉴频鉴相器（PFD）及电荷泵（CP）折算至输入端的等效带内相位噪声，传递到输出端时功率放大 $N^2$ 倍：
$ 20 log _(10)(N) = 20 log _(10)(1201) approx 61.6 "dB" $
即便一个表现相当优秀的 $-152 "dBc/Hz"$ 输入等效噪底（与第一章例题 1.4 同一量级），抬升到 2.4 GHz 输出端后也会恶化至 $-90.4 "dBc/Hz"$，足以吞噬高阶调制所需的信噪比预算。
2. *环路带宽被压得很窄*：根据离散时间采样的稳定性经验极限（Gardner 极限），为了使连续时间近似成立并保证闭环稳定，环路带宽通常须控制在参考频率的十分之一以内：
$ f_( "BW" ) <= frac(f_( "ref" ), 10) = frac(2 "MHz" , 10) = 200 "kHz" $
如此狭窄的带宽既无法充分压制片上 LC-VCO 的近端噪声，又使跳频锁定时间拉长到数十至数百微秒。

现在反过来思考：若把参考时钟提升至 $f_( "ref" ) = 40 "MHz"$，分频比骤降至 $N approx 60$，带内噪声放大倍数降为 $20 log _(10)(60) approx 35.6 "dB"$——*直接赚回 $26 "dB"$ 的带内噪声余量*（输出端噪底降至 $-116.4 "dBc/Hz"$），同时环路带宽与锁定速度也获得了广阔的调节空间。

可新难题随之而来：$frac(2402 "MHz" , 40 "MHz" ) = 60.05$。数字计数器只能按整数个 VCO 周期触发翻转，它怎么可能“除以 60.05”？

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.2 小数分频的直觉

既然分频器无法在单个参考周期内完成非整数计数，一个极其自然的替代思路是：*在连续多个周期的时间窗口内，让平均分频比精确等于 $60.05$*。

将 $60.05$ 写成有理数：

$ N_( "avg" ) = 60 + frac(1, 20) = frac(19 times 60 + 1 times 61, 20) $

只要在每 20 个参考周期构成的“超周期”里，控制双模分频器执行 19 次 $div 60$、1 次 $div 61$，总计吞吐的 VCO 周期数为：

$ 19 times 60 + 1 times 61 = 1201 $

从统计平均意义看，输出频率便精确锁定在 $60.05 times 40 "MHz" = 2402 "MHz"$。图 11 用更紧凑的 5 周期示例（$alpha = 0.2$，即 4 次 $div 60$ 与 1 次 $div 61$ 平均出 $60.2$）直观展示了这种交替分频机制。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig9-fracn.svg", width: 98%),
    caption: [小数分频原理（以平均分频比 60.2 为例）：60 与 61 交替平均出小数]
  )
]


硬件上，只需一个位宽为 $m$（模数 $M = 2^m$）的*数字累加器*即可自动完成切换：每个参考周期将小数控制字 $K$（$0 <= K < M$）累加一次，若未溢出则输出 $div N$，若产生进位（Carry = 1）则输出 $div (N+1)$。累加器的长期平均溢出率恰好为 $K\/M$，因此：

$ N_( "avg" ) = N + frac(K, M) , wide Delta f_( "step" ) = frac(f_( "ref" ), M) $

只要选 $m = 24$，在 $f_( "ref" ) = 40 "MHz"$ 下频率步进便可精细至 $frac(40 "MHz" , 2^(24)) approx 2.38 "Hz"$——分辨率瓶颈被彻底打破。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.3 量化噪声与分数杂散

然而，物理世界很少白白送礼。上述交替分频虽然保证了“平均频率”准确，却在每个周期里破坏了“瞬时相位”的对齐。

回到 BLE 信道 $2402 "MHz"$（$alpha = 0.05$）的例子。理想情况下，反馈边沿应该每经过 $60.05 thin T_( "VCO" )$ 抵达一次。实际电路却只能先走整数个周期：
- 第 1 个参考周期结束时，实际分频器只走了 $60$ 个 VCO 周期，边沿比理想时刻*早到了* $0.05 thin T_( "VCO" )$；
- 第 2 个周期结束时，累积早到了 $0.10 thin T_( "VCO" )$；
- 到第 19 个周期，累积相位误差达到 $0.95 thin T_( "VCO" )$；
- 第 20 个周期，分频器执行 $div 61$，把边沿强行向后拉回 $1.0 thin T_( "VCO" )$，误差归零并进入下一轮循环。

由于 PFD 比较的是边沿的瞬时到达时间，上述周期性误差在时间轴上形成一条斜率恒定的*锯齿波*，其重复周期 $T_( "spur" ) = 20 thin T_( "ref" )$，基波频率为：

$ f_( "spur" ) = alpha f_( "ref" ) = 0.05 times 40 "MHz" = 2 "MHz" $

在频域中，周期性锯齿波必然分解为一系列离散谐波谱线，调制 VCO 控制电压后便在载波两侧 $f_0 plus.minus k f_( "spur" )$ 处长出尖锐的*分数杂散（Fractional Spurs）*。如果小数 $alpha$ 很小（例如目标频点恰好紧挨着整数倍 $40 "MHz"$ 处，$f_( "spur" )$ 只有数十千赫兹），这些杂散将直接落入环路通带内部，滤波器毫无衰减能力，杂散电平甚至可能高达 $-20 tilde.op -30 "dBc"$，令接收机无法正常工作。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.4 Sigma-Delta 调制与噪声整形

既然分数杂散来自瞬时分频比序列的*严格周期性*，直觉上可以加入随机序列打乱周期。但简单随机化会把锯齿波能量打平为带内白噪声，抬高近端相位噪声底。真正优雅的解法是采用 *Sigma-Delta（$Sigma Delta$）调制器*：既打破周期性，又把量化误差推向*高频带外*，交给 PLL 自身的低通特性一并滤除。

=== 1. 噪声整形的差分直觉

设目标小数输入为 $x[n]$（$0 < x[n] < 1$），调制器瞬时整数输出为 $y[n]$，量化误差为 $e[n] = y[n] - x[n]$。最简单的一阶误差反馈调制器在下一拍减去上一拍的误差：

$ y[n] = x[n] + e[n] - e[n-1] $

取 $z$ 变换得：

$ Y(z) = X(z) + (1 - z^(-1)) E(z) $

其信号传递函数（STF）为 $1$，噪声传递函数（NTF）为 $H_e(z) = 1 - z^(-1)$。代入 $z = e^("j2" pi f \/ f_( "ref" ))$ 得幅频响应：

$ |H_e(f)| = |1 - e^(-"j2" pi f \/ f_( "ref" ))| = 2 sin ( frac( pi f, f_( "ref" )) ) approx frac(2 pi f, f_( "ref" )) quad (f << f_( "ref" )) $

当 $f -> 0$ 时 $|H_e(f)| -> 0$：低频带内的量化误差被强力压低，能量被推到接近 $f_( "ref" )\/2$ 的高频区。

=== 2. 阶数与环路滤波器的配合

推广到 $L$ 阶 $Sigma Delta$ 调制器，其噪声传递函数为 $H_e(z) = (1 - z^(-1))^L$。需要特别小心分频比折算时的 $N^2$ 关系：分频器输入端每拍的瞬时分频比误差首先经过频率→相位的离散积分（贡献一阶 $1\/|1-z^(-1)|$ 衰减），折算到*PLL 输出端（经环路滤波前）*的单边带量化相位噪声功率谱密度为：

$ cal(L) _( Sigma Delta , "open" )(f) = frac((2 pi )^2, 12 f_( "ref" )) [ 2 sin ( frac( pi f, f_( "ref" )) ) ]^(2(L-1)) quad ( "rad" ^2\/ "Hz" ) $

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *易错提醒*：某些资料把上式写成“分频器输出相位噪声”，此时实际上应额外乘以 $1\/N^2$；而环路从分频器输出到 PLL 输出的带内增益恰好为 $N$，两者 $N^2$ 与 $1\/N^2$ 严格抵消。因此计算最终输出量化相噪时，只需将上式乘以*直流增益为 1 的归一化闭环低通函数* $|H_( "LP,u" )("j2" pi f)|^2 = | frac(H_( "open" ), 1+H_( "open" )) |^2$，切忌再次乘以 $N^2$。]
]


#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig14-sdm-shaping.svg", width: 98%),
    caption: [ΣΔ 量化相位噪声整形与环路低通配合]
  )
]


从上式可以看出两个关键趋势：
- 在 $f << f_( "ref" )$ 时，量化相噪随频率按 $f^(2(L-1))$ 变化，即斜率为 *每十倍频程 $+20(L-1) "dB"$*（低频带内抑制越深，高频带外抬升越猛）；
- 闭环输出 $cal(L) _( Sigma Delta , "out" )(f) = cal(L) _( Sigma Delta , "open" )(f) dot |H_( "LP,u" )("j2" pi f)|^2$ 必须让高频衰减斜率*严格大于*量化噪声的上升斜率，否则积分抖动将在 $f_( "ref" )\/2$ 附近发散。工程准则为：环路总阶数至少取 $L+1$。例如常用的三阶 MASH 1-1-1（$L=3$），量化相噪按 $+40 "dB/dec"$ 上升，因此闭环低通响应在高频段必须至少提供 $-60 "dB/dec"$ 滚降（即采用至少三阶无源滤波器构成的*四阶 PLL*，比二阶滤波器的 $-40 "dB/dec"$ 多出额外衰减极点）。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 4.1* 某小数分频 PLL 采用 $f_( "ref" ) = 40 "MHz"$ 与三阶 MASH 1-1-1 调制器（$L=3$），闭环交越带宽 $f_c = 300 "kHz"$。假设高于交越频率后，二型三阶环路（二阶无源滤波器）提供 $-40 "dB/dec"$ 渐近衰减，二型四阶环路（额外加一级 RC 极点）提供 $-60 "dB/dec"$ 渐近衰减（忽略转折极点附近相位裕度微调，按理想渐近线估算）。试求 $f = 500 "kHz"$ 与 $f = 5 "MHz"$ 处的开环与闭环 $Sigma Delta$ 量化相噪。]

*解：* 代入 $L = 3$ 与 $f_( "ref" ) = 40 "MHz"$：
- 在 $f = 500 "kHz"$ 处：
$ 2 sin ( frac( pi times 0.5, 40) ) approx 0.0785, quad cal(L) _( Sigma Delta , "open" ) = 10 log _(10)[ frac((2 pi )^2, 12 times 40 times 10^6) dot 0.0785^4] approx -115.1 "dBc/Hz" $
经 $f_c = 300 "kHz"$ 衰减后，三阶环路约衰减 $-40 log _(10)(0.5\/0.3) = -8.9 "dB"$（至 $-123.9 "dBc/Hz"$），四阶环路约衰减 $-13.3 "dB"$（至 $-128.4 "dBc/Hz"$）。
- 在 $f = 5 "MHz"$ 处：
$ 2 sin ( frac( pi times 5, 40) ) approx 0.7654, quad cal(L) _( Sigma Delta , "open" ) approx -75.5 "dBc/Hz" $
经衰减后：
- 三阶环路（$-40 "dB/dec"$）：$-40 log _(10)(5\/0.3) approx -48.9 "dB" => bold(-124.4 "dBc/Hz" )$（注意从 $500 "kHz"$ 到 $5 "MHz"$ 竟然毫无下降！）；
- 四阶环路（$-60 "dB/dec"$）：$-60 log _(10)(5\/0.3) approx -73.3 "dB" => bold(-148.8 "dBc/Hz" )$（继续向下迅速压低）。

*工程点评：* 这一对比直观地说明了为什么 $L=3$ 的 MASH 调制器几乎必须配四阶或更高阶 PLL——三阶环路的 $-40 "dB/dec"$ 刚好被 $+40 "dB/dec"$ 的量化噪声抵消，导致整个带外出现一条危险的高噪声平台，不仅毁掉积分抖动，还会违背射频发射模板（Spectral Mask）。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.5 MASH 1-1-1 与电荷泵非线性折叠

工业界最常用的三阶调制器是*多级噪声整形级联结构 MASH 1-1-1*（Multi-stAge noise SHaping）。它由三个始终稳定的一阶累加器级联而成，上一级的量化误差作为下一级的输入，再经过数字差分网络抵消前两级误差，最终只留下三阶整形误差 $(1-z^(-1))^3 E_3(z)$。其瞬时输出分频比不再只取 $N$ 和 $N+1$，而是在 $brace.l N-3, N-2, dots , N+4 brace.r$（共 8 个整数，范围约 $[-3, +4]$）间跳动——因此反馈多模分频器必须留出足够的分频比覆盖范围。

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *钓鱼时刻*：既然三阶 MASH 调制器已经把低频带内量化噪声几乎清零，且四阶环路又把带外高频噪声压到 $-150 "dBc/Hz"$ 以下，实际流片测到的带内噪声和杂散是不是一定能达到理论下限？]

*陷阱纠偏*：往往达不到，罪魁祸首是*电荷泵非线性折叠（Noise Folding）*。MASH 把大量量化噪声推到了高频，但 PFD/CP 处于高频量化误差的最前端。如果电荷泵 UP 电流与 DN 电流存在哪怕 $2%$ 的失配，其鉴相增益在零相位差附近就会出现“折线拐点”（Kink）——相当于一个微弱的二次非线性整流器，把高频量化噪声*拍频折叠*回低频带内，同时把残留周期性变成强分数杂散。工程上常用两种互补手段破解：① 在电荷泵输出叠加微小的静态偏置电流（Bleed Current），人为把稳态工作点偏离零相位差拐点，使 UP/DN 落在同一线性斜率区；② 向累加器最低位注入伪随机抖动（LSB Dithering），彻底打碎短周期极限环。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.6 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.1]] #h(5pt) *（直觉：高参考频率的双重收益）* 将 2.4 GHz BLE 频率合成器的参考频率从 $2 "MHz"$ 提高到 $40 "MHz"$ 并引入小数分频，除了让带内噪声下降 $26 "dB"$ 外，还对环路动态性能带来哪两项直接好处？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.2]] #h(5pt) *（直觉：噪声整形 vs 伪随机化）* 同样是消除分数杂散，为什么射频 PLL 普遍使用 $Sigma Delta$ 调制器而不是直接用伪随机数打乱分频比序列？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.3]] #h(5pt) *（直觉：静态偏置电流的作用）* 在小数分频 CP-PLL 中，工程师故意给电荷泵加入几微安的静态漏电流（Bleed Current）让 PFD 稳态下存在微小固定相位差。这种“看似变差”的做法为什么反而能大幅改善带内噪声和分数杂散？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.4]] #h(5pt) *（数值计算：频率分辨率）* 某小数分频 PLL 采用 $f_( "ref" ) = 40 "MHz"$ 的参考时钟。若累加器位宽分别为 $m = 20$ 和 $m = 24$，求各自对应的最小输出频率步进（假设不计外部晶振漂移）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.5]] #h(5pt) *（数值计算：BLE 信道与杂散位置）* 当 $f_( "ref" ) = 40 "MHz"$ 时，若用简单单阶溢出累加器（无 $Sigma Delta$ 整形与抖动）合成 $2402 "MHz"$ 与 $2401 "MHz"$ 两个频点，分别求平均分频比 $N_( "avg" )$ 以及最靠近载波的基波分数杂散频偏 $f_( "spur" )$。哪个频点对 $f_c = 1.5 "MHz"$ 的环路更危险？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.6]] #h(5pt) *（排查：整数边界杂散）* 某小数分频 PLL 在 $2402 "MHz"$ 测得杂散优于 $-70 "dBc"$，但在把信道切到 $2400.1 "MHz"$（$f_( "ref" ) = 40 "MHz" , f_c = 300 "kHz"$）时，载波两侧 $plus.minus 100 "kHz"$ 处冒出 $-38 "dBc"$ 的巨型杂散。请诊断这一“整数边界杂散（Integer-Boundary Spur）”的成因，并给出两条工程缓解方案。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.1]] #h(5pt) 一是突破 Gardner 极限对带宽的束缚，可将环路带宽从 $<= 200 "kHz"$ 放宽到数 MHz 以更有效地压制 VCO 近端噪声；二是带宽增大使信道切换的锁定时间按 $1\/ omega _c$ 成倍缩短。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.2]] #h(5pt) 单纯伪随机化把离散杂散能量均匀散落为带内平坦白噪声，恶化近端相噪底；$Sigma Delta$ 调制通过反馈将量化噪声能量推向高频带外，再由 PLL 自身的低通特性滤除，同时兼顾低带内噪声与低杂散。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.3]] #h(5pt) 静态偏置电流让 PFD/CP 在稳态时固定在单侧（例如仅 UP 或仅 DN 开启）的线性区工作，避开零相位差处由 UP/DN 失配造成的斜率拐点，从而切断高频 $Sigma Delta$ 量化噪声通过非线性整流折叠回带内的路径。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.4]] #h(5pt) $m = 20$ 时 $Delta f = frac(40 "MHz" , 2^(20)) approx 38.15 "Hz"$；$m = 24$ 时 $Delta f = frac(40 "MHz" , 2^(24)) approx 2.38 "Hz"$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.5]] #h(5pt) $2402 "MHz"$：$N_( "avg" ) = 60.05$，$alpha = 0.05$，$f_( "spur" ) = 2.00 "MHz"$；$2401 "MHz"$：$N_( "avg" ) = 60.025$，$alpha = 0.025$，$f_( "spur" ) = 1.00 "MHz"$。对 $f_c = 1.5 "MHz"$ 环路而言，$2401 "MHz"$ 更危险，因为 $1.00 "MHz"$ 杂散直接落入环路通带内部，几乎得不到滤波衰减。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.6]] #h(5pt) $2400.1 \/ 40 = 60.0025$，小数部分极小，其主杂散频偏 $0.0025 times 40 "MHz" = 100 "kHz"$ 直接落在 $300 "kHz"$ 环路带宽内，且极易被 PFD/CP 非线性放大。缓解方法：① 规划参考频点（例如微调或双参考倍频切换）避开敏感业务信道的整数边界；② 采用高线性度/数字校准电荷泵（或静态偏置电流）配合更高阶随机抖动，必要时在特定信道动态收窄环路带宽。]



#pagebreak()

= 第五章 ADPLL

在过去的几十年里，基于电荷泵和模拟无源环路滤波器的锁相环（CP-PLL）一直是射频与高速时钟生成的主力。然而，随着 CMOS 工艺进入深亚微米乃至 FinFET 节点，模拟电路的设计空间受到越来越严峻的物理挤压。本章将探讨 ADPLL（All-Digital PLL, ADPLL）：它如何用数字字和离散算法替代电容、电阻与模拟电压，又带来了哪些全新的量化噪声瓶颈。

== 5.1 为什么数字化
#context [#metadata((id: "pll.adpll-architecture", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "5.1 为什么数字化", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.adpll-architecture")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.adpll-architecture ↗]]]]

当晶体管栅长缩减至数十纳米甚至几纳米时，电源电压 $V_( "DD" )$ 从传统的 $3.3 "V"$、$1.8 "V"$ 降至 $0.9 "V"$ 甚至 $0.7 "V"$，但受漏电流限制，阈值电压 $V_( "th" )$ 并未同比例降低。结果是模拟电压裕量（Headroom）被急剧压缩，电荷泵电流源很难在低电源下维持高输出阻抗与宽摆幅线性区。

与此同时，传统 CP-PLL 的无源环路滤波器在先进工艺下面临两难：为了压低环路带宽并滤除纹波，主积分电容 $C_1$ 往往需要数百乃至上千皮法（pF）。若改用薄栅氧 MOS 电容节省面积，剧烈的栅极隧穿漏电流会直接流过电荷泵输出端，造成静态相位偏移与参考杂散；若坚持使用低漏电的 MIM/MOM 电容（典型密度 $1 tilde.op 2 "fF" dot "μm" ^(-2)$），一颗 $1 "nF"$ 的电容将吞噬接近 $1 "mm" ^2$ 的硅片面积，在先进工艺下成本高昂。

此外，工艺、电压与温度（PVT）波动使电荷泵电流 $I_( "CP" )$ 与压控增益 $K_( "VCO" )$ 随工艺角漂移可达 $plus.minus 30% tilde.op plus.minus 50%$，环路带宽与阻尼因子随之大幅晃动。图 13 给出了 CP-PLL 向 ADPLL 的模块一一映射：鉴频鉴相器加电荷泵演变为*TDC（Time-to-Digital Converter）*，无源电阻电容滤波器替换为*DLF（Digital Loop Filter）*，压控振荡器替换为*DCO（Digitally Controlled Oscillator）*，整个环路在数字域里完成计算、编程与自校准。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig15-adpll-arch.svg", width: 98%),
    caption: [CP-PLL 与 ADPLL 架构模块映射]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 5.2 TDC（Time-to-Digital Converter）
#context [#metadata((id: "pll.tdc-fundamentals", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "5.2 TDC（Time-to-Digital Converter）", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.tdc-fundamentals")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.tdc-fundamentals ↗]]]]

=== 5.2.1 相位差的量化与基本架构

在 ADPLL 中，参考时钟与反馈时钟之间的相位误差首先表现为两沿之间的时间差 $Delta t$。TDC 的任务是把这一连续时间量转换为数字输出码字。

最基础的 TDC 是基于反相器延迟链的 Flash 型并行架构：参考时钟沿反相器链逐级传播，每个反相器固有延迟为 $t_( "inv" )$；反馈时钟触发一排并行 D 触发器（DFF）同时采样各级输出，所得温度计码再经译码器转为二进制数。此时 TDC 的最小时间量化步长为：

$ Delta t_( "res" ) = t_( "inv" ) $

在典型 $28 "nm"$ CMOS 工艺下，单个反相器延迟约为 $15 tilde.op 25 "ps"$。要想突破单级门延迟的物理硬上限，工程界最经典的巧思是*Vernier TDC*：如图 19 所示，让早到的边沿走延迟略大的慢反相器链（单级 $tau _1 = 15 "ps"$），让晚到的边沿走延迟略小的快反相器链（单级 $tau _2 = 13 "ps"$）。每往前跑一级，快链就追回 $Delta t_( "res" ) = tau _1 - tau _2 = 2 "ps"$，就像机械游标卡尺借助主副尺格距微差量出 $0.02 "mm"$ 一样，把时间量化刻度一举推进到 $1 tilde.op 2 "ps"$ 量级！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig19-tdc-vernier.svg", width: 98%),
    caption: [反相器链 TDC 与Vernier TDC 时间量化原理对比]
  )
]


=== 5.2.2 量化噪声与相位噪声折算

与模数转换器（ADC）类似，TDC 在时间域引入量化误差 $epsilon _t$。假设输入相位误差足够丰富、量化误差在 $[- Delta t_( "res" )\/2, + Delta t_( "res" )\/2]$ 内近似均匀分布，其方差为：

$ sigma _t^2 = frac( Delta t_( "res" )^2, 12) $

该时间误差折算到 DCO 输出端（频率 $f_0$，角频率 $omega _0 = 2 pi f_0$）的相位误差方差为：

$ sigma _ phi ^2 = omega _0^2 sigma _t^2 = frac((2 pi f_0)^2 Delta t_( "res" )^2, 12) $

TDC 在每个参考周期 $T_( "ref" ) = 1\/f_( "ref" )$ 采样更新一次。假设量化噪声在 $[-f_( "ref" )\/2, +f_( "ref" )\/2]$ 内均匀白化，则必须严格区分三种频谱表示：
- *双边带相位功率谱密度*（在 $[-f_( "ref" )\/2, +f_( "ref" )\/2]$ 上积分等于 $sigma _ phi ^2$）：$S_( phi , "2s" )(f) = frac( sigma _ phi ^2, f_( "ref" ))$；
- *单边带总相位功率谱密度*（在 $[0, f_( "ref" )\/2]$ 上积分等于 $sigma _ phi ^2$）：$S_( phi , "1s" )(f) = frac(2 sigma _ phi ^2, f_( "ref" ))$；
- *IEEE 标准单边带相位噪声*（定义 $cal(L) (f) equiv S_( phi , "1s" )(f)\/2 = S_( phi , "2s" )(f)$）：

$ cal(L) _( "TDC" )(f) = 10 log _(10)[ frac( sigma _ phi ^2, f_( "ref" )) ] = 10 log _(10)[ frac((2 pi f_0)^2 Delta t_( "res" )^2, 12 f_( "ref" )) ] $

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *常见 3 dB 陷阱*：不少入门资料误把双边带谱密度 $S_( phi , "2s" ) = sigma _ phi ^2\/f_( "ref" )$ 又除以了一次 2，写成 $sigma _ phi ^2\/(2 f_( "ref" ))$（分母变成 $24 f_( "ref" )$），这会导致算出的 TDC 带内相噪凭空乐观 $3 "dB"$。做链路预算时务必核对分母是 $12 f_( "ref" )$ 而非 $24 f_( "ref" )$。]
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 5.1* 某 ADPLL 输出频率 $f_0 = 2.4 "GHz"$，参考频率 $f_( "ref" ) = 40 "MHz"$。若采用单级反相器延迟链 TDC，分辨率 $Delta t_( "res" ) = 20 "ps"$，试求其带内等效相位噪声基底，以及若要压低到 $-108 "dBc/Hz"$ 需要多大分辨率（理论估算值）。]

*解：* 计算输出角频率 $omega _0 = 2 pi times 2.4 times 10^9 approx 1.508 times 10^(10) "rad/s"$，相位方差为：

$ sigma _ phi ^2 = frac((1.508 times 10^(10))^2 times (20 times 10^(-12))^2, 12) approx 7.580 times 10^(-3) "rad" ^2 $

代入单边带相位噪声公式（分母为 $12 f_( "ref" )$，而非 $24 f_( "ref" )$）：

$ cal(L) _( "TDC" ) = 10 log _(10)( frac(7.580 times 10^(-3), 40 times 10^6) ) approx bold(-97.2 "dBc/Hz" ) $

若要达到 $-108 "dBc/Hz"$，需再降低 $10.8 "dB"$，即分辨率按功率平方根比例缩小：

$ Delta t_( "res,req" ) = frac( sqrt(12 times 40 times 10^6 times 10^(-10.8)) , 2 pi times 2.4 times 10^9) approx bold(5.78 "ps" ) $

*工程点评：* $-97.2 "dBc/Hz"$ 远无法满足蜂窝通信或高阶 Wi-Fi 的带内相噪要求。该数值清楚地证明：*仅靠单级反相器门延迟无法支撑高性能射频 ADPLL*。工程上必须借助 Vernier 延迟链、时间放大器（Time Amplifier）或亚采样鉴相/噪声整形 TDC，将等效时间分辨率推至皮秒甚至亚皮秒量级。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 5.3 DCO（Digitally Controlled Oscillator）
#context [#metadata((id: "pll.dco-design", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "5.3 DCO（Digitally Controlled Oscillator）", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.dco-design")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.dco-design ↗]]]]

=== 5.3.1 开关电容阵列与频段划分

DCO 是带有数字控制界面的振荡器。在射频频段，片上螺旋电感 $L$ 固定不变，频率调节完全依靠可切换电容阵列完成，其振荡频率为：

$ f_( "DCO" ) = frac(1, 2 pi sqrt(L(C_0 + Delta C(D))) ) $

其中 $C_0$ 为固定寄生与静态电容，$Delta C(D)$ 为随数字控制字 $D$ 变化的离散电容。为了同时满足宽调谐范围与精细频率步进，硬件上通常划分为三级阵列：
1. *PVT 粗调阵列（Coarse Bank）*：补偿工艺与温度偏差，电容步进最大；
2. *捕获调谐阵列（Acquisition/Medium Bank）*：覆盖信道切换范围，步进中等；
3. *跟踪调谐阵列（Tracking/Fine Bank）*：闭环锁定时执行相位跟踪，具有最小单元电容步进 $Delta C_( min )$。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig10-dco.svg", width: 98%),
    caption: [LC 型 DCO 开关电容阵列调频]
  )
]


=== 5.3.2 物理分辨率极限与 $Sigma Delta$ 抖动

利用全微分近似，当 $Delta C_( min ) << C_( "tot" )$ 时，DCO 的最小物理频率阶跃为：

$ Delta f_( "res" ) approx | frac( partial f_( "DCO" ), partial C) | Delta C_( min ) = frac(f_0, 2 C_( "tot" )) Delta C_( min ) $

在深亚微米工艺中，最小可稳定匹配的开关电容单元（如定制微小 MOM 电容或 MOS 变容对）通常在 $Delta C_( min ) tilde.op 10 tilde.op 50 "aF"$ 量级，对应的物理频率分辨率仍在 $10 tilde.op 50 "kHz"$ 级别——如果直接用来跟踪频率，输出相位将在阶梯跳变间不断产生剧烈杂散与量化相噪。

解决这一极限的关键手法是*高速 $Sigma Delta$ 抖动（Dithering）*：用由 DCO 本身除以小整数得到的高速时钟 $f_( "dither" )$（例如 $f_0\/4 = 600 "MHz"$）驱动数字 $Sigma Delta$ 调制器，高速切换跟踪阵列的最低有效位（LSB），使*平均*电容精细度突破物理最小尺寸限制，并把量化噪声推向数百兆赫兹之外。此时偏离载波 $Delta f$ 处的单边带 DCO 量化相位噪声为：

$ cal(L) _( "DCO,q" )( Delta f) = frac(1, 12) ( frac( Delta f_( "res" ), Delta f) )^2 frac(1, f_( "dither" )) dot | "NTF" ( Delta f)|^2 $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 5.2* 某 2.4 GHz LC-DCO 的电感 $L = 1 "nH"$、总谐振电容 $C_( "tot" ) = 4.4 "pF"$，最小跟踪单元电容 $Delta C_( min ) = 50 "aF"$。若采用 $f_( "dither" ) = 600 "MHz"$ 的抖动时钟（仿真模型估算），分别计算无整形均匀抖动与一阶 $Sigma Delta$ 抖动在 $Delta f = 1 "MHz"$ 频偏处的量化相位噪声贡献。]

*解：* 先求物理频率步进：

$ Delta f_( "res" ) = frac(2.4 times 10^9, 2 times 4.4 times 10^(-12)) times 50 times 10^(-18) approx 13.64 "kHz" $

在 $Delta f = 1 "MHz"$ 处：
- 若为无整形白抖动（$| "NTF" | = 1$）：
$ cal(L) _( "DCO,flat" ) = 10 log _(10)[ frac(1, 12) ( frac(13.64 times 10^3, 1 times 10^6) )^2 frac(1, 600 times 10^6) ] approx bold(-135.9 "dBc/Hz" ) $
- 若采用一阶 $Sigma Delta$ 抖动（$| "NTF" | = 2 sin ( pi Delta f \/ f_( "dither" )) approx 0.01047$）：
$ cal(L) _( "DCO," Sigma Delta 1) approx -135.9 + 20 log _(10)(0.01047) approx bold(-175.5 "dBc/Hz" ) $

*工程点评：* 借助 $600 "MHz"$ 高速一阶抖动，$1 "MHz"$ 处的 DCO 量化噪声被压至远低于 LC 谐振腔自身热噪声底（约 $-120 "dBc/Hz"$）的水平，几乎不再成为系统瓶颈。代价是数字开关本身消耗动态功耗，且必须警惕高频抖动时钟耦合进敏感模拟节点产生毛刺。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 5.4 DLF（Digital Loop Filter）
#context [#metadata((id: "pll.digital-loop-filter", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "5.4 DLF（Digital Loop Filter）", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.digital-loop-filter")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.digital-loop-filter ↗]]]]

在 ADPLL 中，传统由 $R_1$ 与 $C_1$ 构成的二型环路比例-积分网络被几行极简的定点数字算术完全取代：

$ H_( "DLF" )(z) = alpha + frac( rho , 1 - z^(-1)) $

其中 $alpha$ 为比例路径增益（对应 $R_1$，决定环路交越带宽与相位裕度），$rho$ 为积分路径增益（对应 $1\/C_1$，在直流处提供无穷大增益以消除静态相位误差）。为了进一步压制带外 $Sigma Delta$ 或 TDC 量化噪声，工程上通常在比例-积分后级再串接一到多级可编程一阶数字 IIR 低通滤波器（对应模拟环路里的 $C_2$ 高频极点）。

DLF 的巨大优势在于*无漏电、零面积惩罚且实时可重构*：可以在锁定初期瞬时调大 $alpha$ 与 $rho$ 实现宽带宽“Gear-Shifting”快速捕获，锁定后平滑切至窄带宽低噪声跟踪模式。

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *钓鱼时刻*：数字滤波器既然没有电容漏电，是不是只要 $alpha$ 和 $rho$ 算对了，小数位宽随便留几比特就够用了？]

*陷阱纠偏*：小数位宽不足会引发*数字极限环杂散（Limit-Cycle Spurs）*。如果积分累加器或 DCO 跟踪字的截断位宽过粗，在环路接近零误差时数字控制字会在相邻两个码值之间来回周期振荡，形成与模拟纹波如出一辙的强离散杂散。通常跟踪积分器需保留充足的小数保护位，并配合高频率 $Sigma Delta$ 截断噪声整形才能压低杂散。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 5.5 CP-PLL 与 ADPLL 架构权衡

#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*对比维度*], [*电荷泵模拟 PLL（CP-PLL）*], [*ADPLL*],
      [低电源电压适应性], [受限于 $V_( "DD" ) - V_( "th" )$ 裕量], [极佳，核心控制随工艺缩放受益],
      [环路滤波器面积与漏电], [大（pF–nF 电容），易受栅极漏电影响], [极小（逻辑门/寄存器），零漏电],
      [PVT 敏感度与可编程性], [$I_( "CP" ), K_( "VCO" )$ 易漂移 $plus.minus 30 tilde.op 50%$], [滤波系数纯数字可控，易实现带宽重构与校准],
      [主要固有噪声瓶颈], [CP 电流失配/非线性、电阻热噪声], [TDC 时间量化噪声、DCO 频率量化噪声],
      [典型适用定位], [成熟工艺超低抖动模拟合成], [先进工艺（28 nm 以下）高集成度射频 SoC],
    )
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 5.6 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.1]] #h(5pt) *（直觉：数字化动因）* 先进工艺下电源电压降到 $0.8 "V"$ 以下时，为什么传统 CP-PLL 的环路滤波器与电荷泵会越做越困难？请指出两项具体物理约束。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.2]] #h(5pt) *（直觉：DCO 高速抖动）* DCO 最小物理电容步进已经受光刻限制固定在几十 aF，为什么引入高速 $Sigma Delta$ 抖动后，有效频率分辨率却能提升几个数量级？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.3]] #h(5pt) *（直觉：DLF Gear-Shifting）* 相比固定无源 RC 滤波器，DLF 如何在跳频锁定时间与稳态相位噪声之间打破“鱼与熊掌”的矛盾？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.4]] #h(5pt) *（数值计算：TDC 分辨率预算）* 某 5 GHz 射频 ADPLL 的参考频率为 $f_( "ref" ) = 50 "MHz"$。若规定 TDC 量化噪声贡献的带内相位噪声基底不得高于 $-112 "dBc/Hz"$，试求 TDC 所需的最大允许时间分辨率 $Delta t_( "res" )$（提示：务必使用 $12 f_( "ref" )$ 正确公式）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.5]] #h(5pt) *（数值计算：DCO 物理步进）* 一颗 $5 "GHz"$ LC-DCO 的总谐振电容为 $C_( "tot" ) = 1.0 "pF"$，最小开关电容单胞 $Delta C_( min ) = 20 "aF"$。试估算其最小物理频率阶跃 $Delta f_( "res" )$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 5.6]] #h(5pt) *（排查：带内基底异常偏高）* 某 2.4 GHz ADPLL（$f_( "ref" ) = 40 "MHz"$）实测带内相噪平底为 $-97 "dBc/Hz"$，比设计指标 $-107 "dBc/Hz"$ 整整差了 $10 "dB"$，且随电源温度变化有缓慢起伏。请结合本章分析两个可能根源并提出测试定位方法。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.1]] #h(5pt) 一是电压裕量受压缩，电荷泵电流源管难维持饱和区高阻抗与宽线性摆幅；二是大电容若用薄栅氧 MOS 管会有严重栅极隧穿漏电导致失调与杂散，若改用 MIM/MOM 电容则面积极其昂贵。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.2]] #h(5pt) 在高于环路带宽的高速时钟下动态切换相邻电容码值，使时间平均电容取到两档之间的任意小数；同时 $Sigma Delta$ 反馈把切换产生的量化噪声推向高频，由环路与振荡器自然平滑滤除。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.3]] #h(5pt) DLF 增益参数 $alpha$ 与 $rho$ 是数字寄存器值，可在频跳初始瞬态切至大带宽快速拉锁，进入稳态后再平滑切至窄带宽压低带内噪声与杂散。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.4]] #h(5pt) $Delta t_( "res" ) <= frac( sqrt(12 times 50 times 10^6 times 10^(-11.2)) , 2 pi times 5 times 10^9) approx 1.96 "ps"$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.5]] #h(5pt) $Delta f_( "res" ) = frac(5 times 10^9, 2 times 1.0 times 10^(-12)) times 20 times 10^(-18) = 50.0 "kHz"$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 5.6]] #h(5pt) 原因一：公式估算误用 $24 f_( "ref" )$ 少算了 $3 "dB"$，加之工艺慢角使反相器本征延迟 $t_( "inv" )$ 变大，TDC 实际量化噪声抬升——可切换参考频率或输入固定小频偏扫描 TDC 传输曲线实测 $Delta t_( "res" )$。原因二：DLF 截断或 DCO 跟踪字存在量化噪声/非线性失配折叠——可临时冻结 DCO 控制字测自由相噪，并逐步增大 DLF 小数位宽与改变 TDC 增益系数观察带内底噪变化。]



#pagebreak()

= 第六章 校准、注入锁定与前沿

前面五章把锁相环从基本反馈结构一路推到了小数分频与全数字架构。但要把一颗芯片真正送到量产测试台上，工程师还必须跨过最后几道现实门槛：宽调谐范围与低 $K_( "VCO" )$ 如何兼得？当外来干扰（或有意注入的时钟）闯进振荡器谐振腔时，会发生什么非线性牵引？面对横跨多个数量级的时间尺度，如何高效仿真并避开实验室测量陷阱？本章将依次拆解自动校准、注入锁定、建模与测量方法论，并在末尾俯瞰前沿时钟综合架构的演进脉络。

== 6.1 Background Calibration（后台校准）
#context [#metadata((id: "pll.background-calibration", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "6.1 Background Calibration（后台校准）", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.background-calibration")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.background-calibration ↗]]]]

=== 6.1.1 为什么需要校准：连续调谐的物理极限

考虑一颗工作在 $5 "GHz"$ 的互补交叉耦合 LC-VCO。为了覆盖工艺偏差（电感约 $plus.minus 3%$、电容约 $plus.minus 10%$）以及 $-40 degree "C" tilde.op 125 degree "C"$ 温度漂移，振荡器至少需要覆盖 $plus.minus 20%$ 的总调谐窗口，即 $4.0 "GHz" tilde.op 6.0 "GHz"$。

倘若完全依赖一对 MOS 变容二极管进行纯模拟连续调谐，在电荷泵线性输出电压摆幅仅 $0.8 "V"$ 的约束下，所需的 VCO 增益高达：

$ K_( "VCO" ) = frac(2 pi times (6.0 - 4.0) times 10^9 "rad/s" , 0.8 "V" ) = 2 pi times 2.5 "GHz/V" $

如此巨大的 $K_( "VCO" )$ 会带来两个严重恶果：
1. *控制线噪声被剧烈放大*：环路滤波器电阻热噪声或电源耦合到 $V_( "ctrl" )$ 上的噪声电压谱密度 $S_(v, "ctrl" )(f)$，会通过调频机制转化为单边带相位噪声：
$ cal(L) _( "ctrl" )( Delta f) = frac(1, 2) ( frac(K_( "VCO" ), 2 pi Delta f) )^2 S_(v, "ctrl" )( Delta f) $
以典型白噪声电压密度 $v_n = 10 "nV" \/ sqrt( "Hz" )$（$S_(v, "ctrl" ) = 10^(-16) "V" ^2\/ "Hz"$，约等价于 $300 "K"$ 下一个 $6 "kΩ"$ 电阻的热噪声）为例：在 $Delta f = 1 "MHz"$ 处，当 $K_( "VCO" ) = 2 pi times 2.5 "GHz/V"$ 时，单是这一项就激起 *$-95.1 "dBc/Hz"$* 的恶劣相位噪声；而如果把局域模拟增益降到 $K_( "VCO" ) = 2 pi times 100 "MHz/V"$，噪声骤降至 *$-123.0 "dBc/Hz"$*——直接改善 *$28 "dB"$*！
2. *调谐曲线严重非线性*：MOS 变容管的 $C-V$ 曲线呈 S 形，局域斜率在中间陡峭、两端平坦，不同偏置下 $K_( "VCO" )$ 可相差数倍。由于三阶 CP-PLL 交越带宽近似满足 $omega _c approx frac(I_( "CP" ) K_( "VCO" ) R_1, 2 pi N)$，增益剧烈波动会直接破坏环路带宽与相位裕度。

=== 6.1.2 VCO 频段校准（自动频率校准，AFC）

工程标准解法是把宽调谐范围解耦为*粗调（离散）*与*细调（连续）*两层：用 $M$ 位开关电容阵列（SCA）把一整条陡峭曲线切分成 $2^M$ 条相互重叠的平缓子频带（如图 15），每条子频带内只需一颗小变容管负责细调，将局域 $K_( "VCO" )$ 压低至 $2 pi times (50 tilde.op 150) "MHz/V"$。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig16-afc-bands.svg", width: 98%),
    caption: [开关电容阵列多频带重叠与温度漂移]
  )
]


片上自动频率校准（AFC）通常在上电或切换信道瞬间执行：
1. 断开模拟闭环，将变容管控制电压 $V_( "ctrl" )$ 强制钳位在中间偏置（如 $V_( "DD" )\/2$）；
2. 在固定基准窗口 $T_( "win" ) = N_( "ref" )\/f_( "ref" )$ 内，用高速计数器测量 VCO 脉冲数 $N_( "VCO" )$；
3. 比较 $f_( "meas" ) = N_( "VCO" )\/T_( "win" )$ 与目标频率 $f_( "target" )$，经二分搜索（SAR）在 $M$ 步内选出最贴近目标的电容挡位；
4. 锁定数字频段编码，重新闭合模拟环路，由小变容管完成精细锁定与温度跟踪。

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *钓鱼时刻*：只要把 64 条子频带设计得首尾刚好相接（比如相邻频带重叠 $5%$），是不是就能保证芯片在所有工况下稳稳锁住？]

*陷阱纠偏*：绝对不行，最容易忽略的是*实时温度漂移*。若芯片在 $-40 degree "C"$ 完成 AFC 选带并锁在中心，设备满载升温到 $100 degree "C"$ 后寄生参数变化会使整条调谐曲线下移上百 MHz。若子频带重叠度不足，细调变容管会迅速撞向电源轨（$V_( "DD" )$ 或地）导致失锁。因此工程上通常要求相邻子频带至少预留 *$30% tilde.op 50%$ 的频率重叠度*。
]


=== 6.1.3 $K_( "VCO" )$ 校准直觉

即便切成多条子频带，$K_( "VCO" )$ 仍会随频段编码系统性漂移。对 LC 振荡频率 $omega _0 = 1\/ sqrt(L(C_( "fix" ) + C_( "SCA" ) + C_( "var" )(V_( "ctrl" ))))$ 求导：

$ K_( "VCO" ) = | frac( d omega _0, d V_( "ctrl" )) | = frac( omega _0^3 L, 2) | frac( d C_( "var" ), d V_( "ctrl" )) | $

可见在固定变容管下 *$K_( "VCO" )$ 与振荡角频率的三次方成正比*（例如 $4 "GHz" -> 6 "GHz"$ 时理论增幅达 $(6\/4)^3 = 3.375$ 倍）。为此，工程上常通过数字查找表（LUT）或片上测频微步激励，动态调节可编程电荷泵电流 $I_( "CP" )$，使乘积 $I_( "CP" ) dot K_( "VCO" )$ 在全频段保持近似恒定，从而稳定环路带宽与阻尼。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 6.2 注入锁定
#context [#metadata((id: "pll.injection-locking", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "6.2 注入锁定", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.injection-locking")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.injection-locking ↗]]]]

=== 6.2.1 物理直觉与 Adler 方程

自由振荡器在幅度方向拥有强恢复力（极限环），在相位方向却呈“中性平衡”。当一个弱周期性外信号被注入谐振腔时，如果注入角频率 $omega _( "inj" )$ 足够接近本征频率 $omega _0$，外信号每周期注入的电荷会强行修正过零点时刻，迫使振荡器放弃自由频率、与外信号严格同步——这就是*注入锁定（Injection Locking）*。

将注入基波电流 $I_( "inj" )$ 分解为与振荡电压同相和正交两个分量：同相分量微调幅度（很快被限幅吸收），正交分量直接等效为附加的电抗电流，持续拉快或拖慢振荡瞬时相位。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig11-injection.svg", width: 98%),
    caption: [注入锁定范围（Adler 模型）]
  )
]


Robert Adler 于 1946 年在弱注入近似下建立了一阶非线性微分方程：

$ frac( d theta (t), d t) = omega _0 - omega _( "inj" ) - frac( omega _0, 2 Q) dot frac(I_( "inj" ), I_( "osc" )) sin theta (t) $

式中 $theta (t) = phi _( "osc" )(t) - phi _( "inj" )(t)$ 为振荡器输出相对于注入信号的瞬时相位差，$Q$ 为有载品质因数，$I_( "osc" )$ 为谐振腔主干基波电流幅度。

=== 6.2.2 锁定范围的推导

进入稳态锁定时 $d theta \/ d t = 0$，于是：

$ omega _0 - omega _( "inj" ) = frac( omega _0, 2 Q) dot frac(I_( "inj" ), I_( "osc" )) sin theta _( "ss" ) $

由于 $| sin theta _( "ss" )| <= 1$，能够维持锁定的最大单边频偏（单边锁定范围）为：

$ omega _L = frac( omega _0, 2 Q) dot frac(I_( "inj" ), I_( "osc" )) , wide f_L = frac(f_0, 2 Q) dot frac(I_( "inj" ), I_( "osc" )) $

双边锁定总带宽为 $2 omega _L$。该式揭示了三条核心物理规律：
1. *注入比 $I_( "inj" )\/I_( "osc" )$*：注入越强，锁定范围越宽；但当 $I_( "inj" )\/I_( "osc" ) > 0.3$ 时弱注入假设失效，需借助大信号仿真校核。
2. *品质因数 $Q$*：高 $Q$ 谐振腔相频斜率陡峭（$d phi \/ d omega = -2 Q\/ omega _0$），阻抗选频极强，因此*高 $Q$ 振荡器更难被拉偏*，锁定带更窄。
3. *稳态相位差 $theta _( "ss" )$*：当 $omega _( "inj" ) = omega _0$ 时 $theta _( "ss" ) = 0$，注入电流与振荡电压*严格同相*（不产生频率拉偏）；当失谐量逼近 $plus.minus omega _L$ 边界时，$theta _( "ss" ) -> plus.minus pi \/2$，注入电流与振荡电压趋向正交以提供最大频率拉偏能力。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 6.1（注入锁定二分频器 ILFD）* 某差分 $20 "GHz"$ LC 振荡器电感 $L = 200 "pH"$、有载品质因数 $Q = 8$，谐振腔基波电流 $I_( "osc" ) = 2.5 "mA"$。将 $40 "GHz"$ 时钟经尾管混频注入，在腔体节点产生等效基频注入电流 $I_( "inj" ) = 250 "μA"$。求：(a) 单边锁定带宽 $f_L$；(b) 若输入时钟漂移导致二分频目标落在 $20.08 "GHz"$，求稳态相位差 $theta _( "ss" )$。]

*解：*
- (a) $f_L = frac(20 times 10^9, 2 times 8) times frac(250 times 10^(-6), 2.5 times 10^(-3)) = bold(125 "MHz" )$，双边锁定范围覆盖 $19.875 tilde.op 20.125 "GHz"$。
- (b) 失谐量 $f_0 - f_( "inj" ) = 20.00 - 20.08 = -80 "MHz"$，满足 $|-80| < 125 "MHz"$ 故仍处于锁定区。代入：
$ sin theta _( "ss" ) = frac(-80, 125) = -0.64 => theta _( "ss" ) approx bold(-39.8 degree ( "或" -0.694 "rad" )) $

*工程点评：* ILFD 无需传统 D 触发器的高速开关功耗即可在毫米波频段高效分频，但频偏失谐会直接映射为静态相位差 $theta _( "ss" )$（幅度 $39.8 degree$）；在多相时钟分配网络中，这种随 PVT 变化的相位漂移会演变为通道间偏斜（Skew），通常需配合注入频率校准。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 6.3 建模与验证
#context [#metadata((id: "pll.modeling-verification", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "6.3 建模与验证", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.modeling-verification")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.modeling-verification ↗]]]]

=== 6.3.1 跨层次行为级建模

对于一颗 $5 "GHz"$ 输出、$f_( "ref" ) = 50 "MHz"$、环路带宽 $1 "MHz"$ 的 CP-PLL，载波周期仅 $200 "ps"$，而环路锁定建立时间长达约 $5 "μs"$。若全程跑晶体管级 SPICE 瞬态仿真，步长取 $5 "ps"$ 就需要百万级时间步，计算开销极不现实。因此工程界依赖分层建模：
- *相位域线性模型*：在锁定附近把各模块抽象为线性传递函数（PFD/CP 增益 $I_( "CP" )\/(2 pi )$，VCO 为 $K_( "VCO" )\/s$），用 Python 或 MATLAB 在秒级验证带宽、相位裕度与闭环噪声传递函数。
- *事件驱动行为模型*：用 SystemVerilog 或 Verilog-A 在时钟过零沿触发更新（\@(cross)），VCO 核心用离散相位累加表达为：
$ phi [k] = phi [k-1] + 2 pi f_( "VCO" )(V_( "ctrl" )) thin Delta t_k $
在保证仿真速度比 SPICE 快 $3 tilde.op 4$ 个数量级的同时，完整保留了电荷泵失配、复位脉冲死区、分频器延迟与 $Sigma Delta$ 序列等非线性动态（三级建模金字塔分工对照见图 20）。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig20-pll-verify-hierarchy.svg", width: 98%),
    caption: [锁相环多层次建模与验证金字塔：相位域、事件驱动与晶体管级]
  )
]


=== 6.3.2 相位噪声仿真方法

自激振荡器不存在常规直流小信号工作点，不能直接运行 AC 噪声分析。标准做法是对单模块使用*周期稳态分析（PSS）加周期噪声分析（PNOISE）*，自动捕获大信号开关下的周期时变（Cyclostationary）噪声注入效率（即 ISF 权重）。

对于包含多级分频的闭环整机，通常采用*分块提取 + 闭环叠加法*：分别提取 VCO 相位噪声、参考源噪声、分频器附加噪声以及电荷泵的*单边电流*噪声功率谱密度 $S_(i, "CP" )(f)$（单位 $"A" ^2\/ "Hz"$，如 MOS 热噪声 $4 k T gamma g_m$），再通过归一化闭环传递函数叠加（注意参考与电荷泵均乘以 $N^2 |H_( "LP,u" )|^2$，与第三章 3.5 节完全一致）：

$ cal(L) _( "out" )(f) = cal(L) _( "VCO" )(f) dot |H_( "HP" )(f)|^2 + N^2[ cal(L) _( "ref" )(f) + frac(1, 2) S_(i, "CP" )(f)( frac(2 pi , I_( "CP" )) )^2] dot |H_( "LP,u" )(f)|^2 $

=== 6.3.3 测量陷阱

流片回来后在信号源分析仪（SSA）或频谱仪上做测试时，三条最常见的陷阱如下：
- *陷阱 1：频谱仪直接测近端相噪*：频谱仪读取的是 AM 与 FM 噪声之和，幅度波动会严重污染近端读数；精准测量须借助具备双通道互相关（Cross-Correlation）解调的 SSA 来压低仪器本底噪声。
- *陷阱 2：输出驱动级的 AM-to-PM 转换*：若测试板供电去耦谐振在输出缓冲器上诱发幅度纹波，缓冲链动态阈值偏移会将其转换为额外相位噪声，让人误以为是 PLL 核心劣化。
- *陷阱 3：混频器输入过载制造假杂散*：强时钟信号未经适当衰减直接进入仪表混频器时，仪器内部的三阶互调失真（IM3）会在载波附近激起虚假杂散。快速鉴别法是在仪表输入端串联一只 $6 tilde.op 10 "dB"$ 外部衰减器：真实杂散随载波 *$1:1$ 同比例下降*，而仪表过载产生的 IM3 假杂散会以 *$3:1$ 的陡峭幅度骤降*。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 6.4 前沿时钟综合架构
#context [#metadata((id: "pll.frontier-clocking", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "6.4 前沿时钟综合架构", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.frontier-clocking")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.frontier-clocking ↗]]]]

理解了经典 CP-PLL、小数分频与 ADPLL 的天花板后，便能一眼看懂近十余年顶会（ISSCC/JSSC 等）前沿架构都在攻击哪一项瓶颈：
- *Sub-Sampling PLL (SSPLL)*：直接用高压摆率参考边沿去采样 VCO 高频正弦波的过零点，把鉴相增益放大数个数量级并从相位路径上拿掉分频器，从而*根除 PFD/CP 噪声的 $N^2$ 倍放大*。代价是鉴相捕获范围极窄（仅约半个高频周期），必须并联一路辅助 FLL（锁频环）负责上电拉锁。
- *砰砰 PLL（Bang-Bang PLL, BBPLL）*：用一位判决触发器替代高功耗多比特 TDC，面积与功耗极低，但呈现强非线性——工程上往往依赖自动增益控制与数字校准维持稳健锁定。
- *注入锁定倍频器（ILCM）与毫米波综合*：借助周期脉冲直接注入 LC-VCO 形成等效超宽带抑制，大幅压低带内抖动，成为 5G/6G 毫米波与超高速 SerDes 时钟的热门方案；同时引入*抖动-功耗综合优值*横向对标不同方案（注意必须标注积分带宽，且严格区分仿真数据与硅测结果）：
$ "FoM" _( "jitter" ) = 10 log _(10)[( frac( sigma _t, 1 "s" ) )^2 ( frac(P_( "diss" ), 1 "mW" ) )] quad ( "dB，越负越优" ) $

在公开的千余条硅测 PLL 调研统计中，前沿超低抖动架构的 $"FoM" _( "jitter" )$ 已推进至 $-250 "dB"$ 以下（视积分带与架构而异）。读者走完本卷六章后，便已具备读懂这些前沿文献、拆解模块噪声预算与评估架构折中的核心工具箱。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 6.5 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 6.1]] #h(5pt) *（直觉：为什么不单靠变容管调频）* 为什么宽带射频 VCO 普遍采用“开关电容阵列粗调 + 小变容管细调”，而不是用一颗大变容管一次调完整个频段？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 6.2]] #h(5pt) *（直觉：Adler 稳态相位）* 在注入锁定中，当注入频率恰好等于振荡器自由频率时，注入电流与振荡电压是什么相位关系？为什么偏离中心频率越远，相位差越接近 $plus.minus 90 degree$？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 6.3]] #h(5pt) *（直觉：SSPLL 的取舍）* SSPLL 为什么能大幅降低带内相位噪声，同时为什么必须额外配一条辅助 FLL（锁频环）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 6.4]] #h(5pt) *（数值计算：$K_( "VCO" )$ 三次方规律）* 一颗采用同一组变容管的宽带 LC-VCO 在 $4 "GHz"$ 与 $6 "GHz"$ 两档频段切换。假设 $frac( d C_( "var" ), d V_( "ctrl" ))$ 近似不变，理论计算高频档 $K_( "VCO" )$ 相对于低频档增大了多少倍？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 6.5]] #h(5pt) *（数值计算：毫米波 ILFD 锁定带）* 某 $28 "GHz"$ 注入锁定振荡器的有载品质因数 $Q = 10$，等效注入比 $I_( "inj" )\/I_( "osc" ) = 0.08$。求单边锁定范围 $f_L$，以及失谐 $+60 "MHz"$ 时的稳态相位差幅度。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 6.6]] #h(5pt) *（数值计算：抖动-功耗优值与测量排障）* 某 PLL 仿真估算在 $12 "kHz" tilde.op 20 "MHz"$ 积分带内均方根抖动 $sigma _t = 150 "fs"$，总功耗 $P_( "diss" ) = 8 "mW"$，求其 $"FoM" _( "jitter" )$。另外，实验室测试时在载波旁发现一根 $-45 "dBc"$ 杂散，接入 $10 "dB"$ 外部衰减器后杂散电平相对载波骤降了 $20 "dB"$——这是芯片真实杂散还是仪器假象？]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 6.1]] #h(5pt) 大变容管单段覆盖宽范围会导致 $K_( "VCO" )$ 极高（剧烈放大控制节点噪声与纹波）且曲线严重非线性（破坏环路带宽与相位裕度）；拆分粗/细调可把局域 $K_( "VCO" )$ 降一个数量级以上。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 6.2]] #h(5pt) 中心频率重合时 $theta _( "ss" ) = 0$，注入电流与振荡电压同相（仅微调幅度）；失谐增大时需要更大的正交电抗电流分量把瞬时频率拉过去，因此 $sin theta _( "ss" )$ 增大，极限处趋近 $plus.minus 90 degree$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 6.3]] #h(5pt) SSPLL 移除了相位检测路径中的分频器并利用高压摆率直接采样获得极高鉴相增益，从而避免 PFD/CP 噪声被放大 $N^2$ 倍；但鉴相线性窗口仅覆盖约半个 VCO 周期，易锁到错误的 $N$ 倍谐波上，需 FLL 先将频率拉近目标。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 6.4]] #h(5pt) 由 $K_( "VCO" ) prop omega _0^3$ 得增大倍数为 $(6\/4)^3 = 3.375$ 倍。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 6.5]] #h(5pt) $f_L = frac(28 times 10^9, 2 times 10) times 0.08 = 112.0 "MHz"$；$| theta _( "ss" )| = arcsin (60\/112) approx 32.4 degree$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 6.6]] #h(5pt) $"FoM" _( "jitter" ) = 10 log _(10)[(150 times 10^(-15))^2 times 8] approx -247.5 "dB"$（注：该数为仿真估算示例，非硅测数据）。接入 $10 "dB"$ 衰减器后杂散相对载波再降 $20 "dB"$（绝对功率降 $30 "dB"$），符合三阶互调 $3:1$ 衰减规律，因此属于测量仪表前端混频器过载产生的*假杂散*。]



#pagebreak()

= 第七章 PFD 与电荷泵的非理想性：死区、失配与参考杂散

在前几章的讨论中，我们沉浸在线性连续时间模型的优雅之中：相位频率检测器（PFD）与电荷泵（CP）被抽象为一个完美的压控电流源，其输出平均电流严格正比于输入相位差 $Delta phi$，比例常数为 $I_( "CP" )\/(2 pi )$。在这个理想世界里，当锁相环（PLL）达到锁定状态时，输入参考信号与反馈时钟的上升沿分秒不差地重合，$Delta phi = 0$，电荷泵彻底静默，没有哪怕一个电子流入或流出环路滤波器。此时，控制电压 $V_( "ctrl" )$ 是一条纯净的直流电平，压控振荡器（VCO）吐出一条毫无杂质的单频谱线。

然而，如果带着这个美好的信念走进射频测试暗室，频谱仪上呈现的画面会瞬间击碎这种幻象：在振荡载波的两侧，往往突兀地矗立着一对或数对距离载波恰好为参考频率 $f_( "ref" )$ 整数倍的尖峰——我们称之为参考杂散（Reference Spurs）；若是将示波器探头切到交流耦合挡并紧密贴在 $V_( "ctrl" )$ 节点上，你会发现该电压并非水平直线，而是每个参考周期都在周期性地跳跃、跌落、振荡。

本章的任务就是撕开理想连续时间模型的平滑外衣，直面CMOS开关电路中残酷的物理现实。我们将看到，正是为了克服纳米级CMOS工艺下的速度瓶颈而引入的微小设计权衡，引发了一连串连锁反应，最终在VCO的频谱上烙下难以磨灭的副瓣印记。


== 7.1 理想模型的裂缝：锁定后控制电压为什么还在抖

#context [#metadata((id: "pll.divider-and-pfd", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "7.1 理想模型的裂缝：锁定后控制电压为什么还在抖", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.divider-and-pfd")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.divider-and-pfd ↗]]]]
让我们先从一个直觉驱动的疑问开始：既然环路已经“锁定”，为什么 $V_( "ctrl" )$ 上还会存在周期性的纹波？

回顾电荷泵的物理结构。它本质上是由参考时钟 $f_( "ref" )$ 和分频时钟 $f_( "div" )$ 驱动的离散电荷搬运机构。电荷泵不是连续工作的受控电流源，它的电流输出状态只能在三个离散值之间切换：$+I_( "CP" )$（充电）、$-I_( "CP" )$（放电）以及 $0$（高阻态）。

在前几章推导环路传递函数时，我们做了一个至关重要的数学近似：将每一个参考周期内瞬时泵入的电流脉冲 $i_( "CP" )(t)$ 在时间轴上抹平，取其周期平均值：

$ macron(i) _( "CP" ) = frac(1, T_( "ref" )) integral _0^(T_( "ref" )) i_( "CP" )(t) d t = I_( "CP" ) frac( Delta t, T_( "ref" )) = I_( "CP" ) frac( Delta phi , 2 pi ) $

这个平均化操作的成立前提是：环路带宽 $omega _n$ 远小于参考角频率 $omega _( "ref" )$（通常要求 $omega _( "ref" )\/ omega _n >= 10$）。在这种条件下，低通特性的环路滤波器确实能够滤除电流脉冲的大部分高频谐波。

但是，“滤除大部分”并不等于“完全消失”。

当电流脉冲 $i_( "CP" )(t)$ 注入由电阻 $R$ 和电容 $C_1$ 构成的环路滤波器时，电流在电阻 $R$ 上瞬间建立起电压跃变 $Delta V = i_( "CP" )(t) dot R$；随之，电荷在积分电容 $C_1$ 上积累，产生斜坡式的电压爬升。即便随后开关断开，电荷停止注入，电容两端的电荷也已经被重塑。

更致命的现实是：在真实的模拟集成电路中，*完全没有电流脉冲流出的绝对静默状态根本不可能存在*。

即便参考信号与分频信号在宏观时间尺度上严格同步，电路内部的寄生效应、晶体管阈值不匹配、寄生电容充放电以及为了克服“死区”而刻意注入的电流，都会在每个参考周期的特定瞬间向控制节点倾泻电荷。

控制电压 $V_( "ctrl" )$ 上的这种周期性纹波具有基频 $omega _( "ref" )$ 及其高次谐波。根据调频（FM）理论，当一个小幅度正弦纹波 $V_m cos ( omega _( "ref" ) t)$ 调制VCO时，输出信号可以表示为：

$ V_( "VCO" )(t) = A cos ( omega _0 t + K_( "VCO" ) integral V_m cos ( omega _( "ref" ) tau ) d tau ) = A cos ( omega _0 t + frac(K_( "VCO" ) V_m, omega _( "ref" )) sin ( omega _( "ref" ) t) ) $

利用贝塞尔函数展开，在窄带调频近似下（即调制指数 $beta = K_( "VCO" ) V_m \/ omega _( "ref" ) << 1$），频谱中除载波外，会在 $omega _0 plus.minus omega _( "ref" )$ 处产生一对边带：

$ frac(P_( "spur" ), P_( "carrier" )) approx 20 log _(10) ( frac(K_( "VCO" ) V_m, 2 omega _( "ref" )) ) $

如果系统的 $K_( "VCO" ) = 100 thin "MHz/V" = 2 pi times 10^8 thin "rad/(s" dot "V)"$，参考频率为 $25 thin "MHz"$，而 $V_( "ctrl" )$ 上的基波纹波幅度仅有区区 $1 thin "mV"$，则带内参考杂散将高达：

$ 20 log _(10) ( frac(2 pi times 10^8 times 10^(-3), 2 times 2 pi times 25 times 10^6) ) = 20 log _(10)(0.002) approx -54 thin "dBc" $

对于现代无线通信标准（如5G NR或Wi-Fi 7）动辄要求参考杂散低于 $-70 thin "dBc"$ 甚至 $-80 thin "dBc"$ 的严苛指标，微伏级别的纹波就足以宣判芯片流片的失败。

因此，要降服参考杂散，我们必须深入PFD与电荷泵的晶体管底层，审视理想模型究竟在哪些地方出现了裂缝。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 7.2 PFD死区与复位延迟

=== 死区成因：晶体管开关的有限摆率

我们熟知的经典三态PFD由两个带复位端的D触发器（DFF）和一个与门（AND gate）构成。输入信号为参考时钟 $"CK" _( "ref" )$ 与反馈时钟 $"CK" _( "div" )$，其D端均接高电平 $V_( "DD" )$。输出分别为充电子脉冲 $"UP"$ 与放电子脉冲 $"DN"$。

在纸面分析时，我们假设逻辑门在时钟边沿到达的瞬间立刻翻转。然而在深亚微米工艺中，逻辑门的输出节点不可避免地挂载着寄生电容（包括走线电容、负载管栅电容以及自身的结电容）。驱动这些寄生电容需要有限的时间，这意味着 $"UP"$ 和 $"DN"$ 脉冲具有有限的上升时间 $t_r$ 和下降时间 $t_f$。

现在设想一种极限工况：当环路极其接近锁定，参考时钟与分频时钟的到达时间差 $| Delta t| = | Delta phi | \/ omega _( "ref" )$ 极小，例如只有 $10 thin "ps"$。

此时，$"CK" _( "ref" )$ 的上升沿到达，触发器内部电路开始为 $"UP"$ 输出节点的电容充电。电压刚开始往上爬，还没有跨越后续电荷泵开关管的阈值电压 $V_( "TH" )$；紧接着，仅 $10 thin "ps"$ 之后，$"CK" _( "div" )$ 的上升沿也到达了，第二个触发器试图拉高 $"DN"$。

然而，一旦两个信号都呈现微弱的高电平逻辑趋势，复位与门被触发，复位信号瞬间爆发，强行将两个触发器的内部节点清零！

其灾难性的结果是：$"UP"$ 节点的电压可能只爬升到了 $0.2 V_( "DD" )$，就被复位信号直接腰斩拉回地电平。对于后级的电荷泵开关晶体管而言，这个幅度低、脉宽极窄的残缺脉冲根本无法将其开启。电荷泵开关管的栅极甚至还没形成导电沟道，整个导通事件就已经结束了。

由此，PFD在极小相位差区间内，输出的有效驱动电荷彻底归零。这一现象被称为*死区（Dead Zone）*。

=== 增益塌陷的系统级代价：极限环与相噪恶化

死区绝非仅仅是小信号响应变慢那么简单，它对整个闭环系统的线性度带来了毁灭性的破坏。

在输入相位差 $| Delta phi | < Delta phi _( "dead" )$ 的区间内，PFD的平均输出电流恒等于零：

$ K_( "PFD" ) = . frac(d macron(i) _( "CP" ), d Delta phi ) |_(| Delta phi | < Delta phi _( "dead" )) = 0 $

环路增益直接塌陷为零！此时此刻，环路实质上被“开环”了。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig21-pfd-deadzone.svg", width: 98%),
    caption: [PFD 死区传输特性：相位差小于死区宽度时增益塌陷为零]
  )
]


在死区范围内，由于PFD对极小的相位漂移完全“失明”，电荷泵既不抽电流也不灌电流。VCO完全处于脱缰状态，任由衬底噪声、电源纹波以及晶体管自身的闪烁噪声和热噪声驱动其相位任意漂移。

这种相位漂移会持续累积，直到相位误差增大到终于突破死区边界 $Delta phi _( "dead" )$。此时，PFD突然“惊醒”，电荷泵开关骤然导通，以巨大的开环纠偏力量将相位猛拉回死区内部。

进入死区后，环路再次失去控制，VCO重新开始漫无目的的自由漂移，漂出另一侧边界后再次被猛拉回来。

这种在死区内自由漂移、在边界处遭受非线性强力反弹的周期性行为，在非线性控制理论中被称为*极限环（Limit Cycle）振荡*。在频域上，它直接摧毁了PLL在载波近端的低相位噪声表现，使带内本底噪声发生数十个分贝的抬升，并在低频段激发起显著的杂散侧峰。

=== 消除死区：引入复位延迟

既然死区的本质是“复位信号来得太快，以至于短脉冲还没来得及有效打开电荷泵开关就被掐死”，那么物理直觉直接指明了救治方案：*强行延缓复位的发生*。

我们在复位与门的输出路径上，人为串入一串反相器延迟链（Delay Cell），提供确定的物理延迟时间 $tau _( "delay" )$。

现在我们重新追踪电路动作：
1. 先到达的边沿（假设为 $"CK" _( "ref" )$）触发 $"UP"$ 跳变为高，电荷泵充电开关稳稳打开。
2. 经历极小的时差 $Delta t$ 之后，后到达的边沿（$"CK" _( "div" )$）将 $"DN"$ 同样拉为高电平。
3. 此时复位与门确实输出了高电平，但由于延迟链的存在，这个复位信号被卡在半路上，需要经历 $tau _( "delay" )$ 的时间才能轰击到触发器的清零端。
4. 在这宝贵的 $tau _( "delay" )$ 期间，$"UP"$ 和 $"DN"$ *同时保持为稳固的高电平*！电荷泵的充电管和放电管同时处于完全导通状态。
5. 最终，延迟后的复位脉冲抵达，将两个触发器同时复位。

通过这种设计，即使 $Delta t -> 0$，$"UP"$ 和 $"DN"$ 脉冲的最窄宽度也被锚定在 $tau _( "delay" )$。电荷泵开关管不仅能完全开启，而且开启时间足够长，使其完全越过开关瞬态区，进入深饱和导通状态。死区被彻底消除，$K_( "PFD" )$ 在原点附近的增益恢复为一条笔直的斜线。

=== 消除死区的代价格局

天下没有免费的午餐。为了消灭死区而引入的复位延迟，迫使电荷泵在锁定时付出了沉重的代价：*并发导通时间（Turn-On Time，$t_( "on" )$）*。

在理想锁定时，尽管输入相位差为零，但为了防止死区，每个参考周期开始时，充电电流源和放电电流源都必须*同时导通*长达 $t_( "on" ) approx tau _( "delay" )$ 的时间。

如果这是一个完全对称且理想的世界，两个大小相等、方向相反的电流在电荷泵输出节点精确对冲，$I_( "net" ) = I_( "UP" ) - I_( "DN" ) = 0$，进入滤波器的电荷依然为零。

然而，一旦这扇“同时开启”的大门被推开，所有深藏在CMOS工艺底层的不对称性与寄生效应，都将顺着这条通道倾泻到控制节点上，直接催生了我们在下一节将要剖析的恶魔——静态相位误差与参考杂散。


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 7.1*]
某锁相环采用TSMC 65nm工艺设计，电荷泵开关管的有效输入栅极电容与连线电容总和为 $C_( "in" ) = 20 thin "fF"$。驱动它的前级反相器等效导通电阻为 $R_( "drv" ) = 2 thin "kΩ"$。开关管的阈值电压为 $V_( "TH" ) = 0.35 thin "V"$，工作电压 $V_( "DD" ) = 1.2 thin "V"$。
(1) 若不加复位延迟，脉冲从零上升到必须能够完全打开开关管（要求栅极达到 $0.9 V_( "DD" )$），计算所需的最小脉宽 $t_( "min" )$。
(2) 若复位逻辑固有延迟仅为 $40 thin "ps"$，问是否存在死区？死区对应的时间窗口有多大？
(3) 若参考频率为 $100 thin "MHz"$，为了留出至少 $2$ 倍的安全裕量以确保全温全工艺角（PVT）下彻底消除死区，复位延迟链应设计为多大？

*解：*
(1) 将驱动节点简化为一阶RC充放电响应。脉冲上升沿轨迹满足：

$ V(t) = V_( "DD" ) ( 1 - e^(-t \/ (R_( "drv" ) C_( "in" ))) ) $

RC时间常数为：

$ tau _( "RC" ) = 2 thin "kΩ" times 20 thin "fF" = 40 thin "ps" $

要求栅极电压达到 $0.9 V_( "DD" )$，则：

$ 1 - e^(-t_( "min" ) \/ tau _( "RC" )) = 0.9 => t_( "min" ) = tau _( "RC" ) ln (10) approx 40 thin "ps" times 2.303 approx 92.1 thin "ps" $

(2) 电路固有的复位延迟仅有 $40 thin "ps"$，远小于 $t_( "min" ) = 92.1 thin "ps"$。
当两时钟相位差 $Delta t < t_( "min" ) - tau _( "intrinsic" ) = 92.1 thin "ps" - 40 thin "ps" = 52.1 thin "ps"$ 时，脉冲根本无法爬升至使开关管深导通的电压，电荷泵无法有效输出电荷。因此系统存在严重的死区，死区的时间宽度约为 $[-52.1 thin "ps" , thin +52.1 thin "ps" ]$。

(3) 为确保在最恶劣工艺角下开关管都能彻底打开，需要令最小导通时间为理论阈值的 $2$ 倍裕量：

$ t_( "on, target" ) >= 2 times t_( "min" ) approx 2 times 92.1 thin "ps" approx 184.2 thin "ps" $

扣除逻辑与门原有的 $40 thin "ps"$ 内部延迟，外部反相器延迟链需要额外贡献：

$ Delta tau _( "delay" ) = 184.2 thin "ps" - 40 thin "ps" approx 144.2 thin "ps" $

在工程上，通常取一个稍大的安全值，例如设计延迟链为 $150 thin "ps" tilde.op 200 thin "ps"$。

*工程点评：*
]

初学者往往认为“延迟链加得越长越稳妥，死区消得越干净”。但千万警惕：复位延迟直接决定了锁定时充电管与放电管*重叠导通*的硬性时间 $t_( "on" )$。在 $100 thin "MHz"$ 参考频率下，$T_( "ref" ) = 10 thin "ns"$，如果 $t_( "on" )$ 取到 $500 thin "ps"$，意味着每个周期的 $5%$ 时间里，电荷泵都处于上下晶体管直通的微短路状态。这不仅徒增功耗，更会将电流失配的恶果放大数倍。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 7.3 电荷泵电流失配与静态相位误差

为了彻底消除鉴相死区（dead zone），电荷泵锁相环在鉴频鉴相器（PFD）的复位路径中引入了固定的延迟时间。其直接结果是：即使在锁相环处于理想锁定的状态下，每个参考周期 $T_( "ref" )$ 内，UP与DN脉冲仍会同时变高，维持一段微小而有限的重叠导通时间，记为 $t_( "on" )$。在这一时间窗口内，充电电流源与放电电流源同时开启。

设电荷泵的标称工作电流为 $I_( "CP" )$。在理想制造工艺和理想偏置条件下，上拉PMOS电流源提供的充电电流 $I_( "UP" )$ 与下拉NMOS电流源提供的放电电流 $I_( "DN" )$ 严格相等，即 $I_( "UP" ) = I_( "DN" ) = I_( "CP" )$。此时，在 $t_( "on" )$ 期间注入环路滤波器（LPF）的电荷与抽走的电荷完全抵消，输出节点的控制电压 $V_( "ctrl" )$ 保持恒定。

然而，在实际的深亚微米集成电路中，PMOS与NMOS器件存在固有的沟道长度调制效应、阈值电压失配以及工艺角漂移。当电荷泵输出电压 $V_( "ctrl" )$ 偏离其理想中心电平时，$I_( "UP" )$ 与 $I_( "DN" )$ 不可避免地出现失配。定义电流失配量为 $Delta I = I_( "UP" ) - I_( "DN" )$。若在锁定时鉴相器的两个输入端相位严格对齐，那么在每个重叠导通窗口 $t_( "on" )$ 内，流入环路滤波器的净电荷将为：

$ Delta Q_( "net" ) = (I_( "UP" ) - I_( "DN" )) t_( "on" ) = Delta I dot t_( "on" ) $

如果 $Delta I != 0$，环路滤波器上的净电荷在每个周期都有盈余或亏损，这将迫使控制电压 $V_( "ctrl" )$ 沿单一方向阶梯式漂移，进而使压控振荡器（VCO）的瞬时频率偏离标称值。显然，锁相环在闭环负反馈的支配下不允许这种单向漂移持续发生。系统必须建立一个新的动态平衡状态。

在稳态锁定下，环路滤波器在每一个参考周期 $T_( "ref" )$ 内积累的净电荷必须严格为零：

$ integral _( "one period" ) i_( "CP" )(t) thin d t = 0 $

为满足这一基本守恒条件，PFD必须在两个输入信号之间主动引入一个恒定的时间偏差 $Delta t$（对应静态相位误差 $Delta phi$），使得电流较小的一方导通时间略微延长，或者电流较大的一方导通时间略微缩短，从而通过非对称的导通时长补偿电流强度的差异。

假设在电流失配情况下，UP脉冲的有效导通时间为 $t_( "UP" )$，DN脉冲的有效导通时间为 $t_( "DN" )$。根据净电荷平衡原理，有：

$ I_( "UP" ) t_( "UP" ) - I_( "DN" ) t_( "DN" ) = 0 $

若取 $I_( "UP" ) > I_( "DN" )$（即 $Delta I > 0$），为了抵消过量的充电电流，下拉开关必须导通更长时间。此时DN的脉冲宽度扩展为 $t_( "DN" ) = t_( "on" ) + Delta t$，而UP的脉冲宽度保持为复位延迟所决定的 $t_( "UP" ) = t_( "on" )$。将此关系代入电荷平衡方程式：

$ I_( "UP" ) t_( "on" ) - I_( "DN" ) (t_( "on" ) + Delta t) = 0 $

展开并整理上式：

$ (I_( "UP" ) - I_( "DN" )) t_( "on" ) = I_( "DN" ) Delta t $

进而求得等效时间偏差 $Delta t$ 为：

$ Delta t = frac( Delta I, I_( "DN" )) t_( "on" ) approx frac( Delta I, I_( "CP" )) t_( "on" ) $

根据鉴相器相位差与时间偏差的映射关系 $Delta phi = 2 pi ( Delta t \/ T_( "ref" ))$，将 $Delta t$ 的表达式代入，即可得到电荷泵锁相环由于电流失配引起的静态相位误差：

$ Delta phi approx 2 pi ( frac( Delta I, I_( "CP" )) ) ( frac(t_( "on" ), T_( "ref" )) ) $

有必要对该推导中的符号定义与核心物理假设进行深入说明：
第一，关于符号与极性。这里 $Delta I$ 定义为 $I_( "UP" ) - I_( "DN" )$。当 $Delta I > 0$ 时，求得的 $Delta t > 0$，表明反馈信号的分频时钟边沿必须落后于参考时钟边沿，迫使DN产生额外的脉宽以抽走多余的电荷；反之，若 $Delta I < 0$（充电电流小于放电电流），则UP脉冲导通时间需要延长，反馈时钟边沿超前于参考时钟边沿，$Delta phi$ 呈现相反符号。
第二，弱失配与小信号近似。推导中假设电流失配较小，即 $| Delta I| << I_( "CP" )$，因此分母中的实际电流（如 $I_( "DN" )$）可以直接用标称电流 $I_( "CP" )$ 近似替代，忽略高阶微量。
第三，开关瞬态与电容漏电假设。推导假定开关的开启与关断过程均为理想阶跃，忽略了有限转换速率（slew rate）所导致的非线性过渡区；同时假定环路滤波器的并联绝缘电阻无穷大，即无泄漏电流（leakage current）。在先进纳米工艺中，如果电容漏电不可忽略，电荷平衡方程还必须计入静态漏电项 $I_( "leak" ) T_( "ref" )$。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 7.2*]
一个工作于 $f_( "ref" ) = 40 "MHz"$ 的整数分频电荷泵锁相环中，标称电荷泵电流 $I_( "CP" ) = 200 "μA"$。由于工艺偏差及有限的输出阻抗，在当前的控制电压工作点处，UP电流与DN电流之间存在 $2%$ 的失配（即 $Delta I \/ I_( "CP" ) = 0.02$）。为了消除死区，PFD设计的内部复位延迟使重叠导通时间 $t_( "on" ) = 200 "ps"$。试求闭环锁定状态下的静态相位误差 $Delta phi$（分别用弧度和角度表示）以及参考输入端与分频器输出端之间的等效时间偏差 $Delta t$。

*解：*
参考时钟的周期为：

$ T_( "ref" ) = frac(1, f_( "ref" )) = frac(1, 40 "MHz" ) = 25 "ns" $

根据静态时间偏差公式：

$ Delta t = ( frac( Delta I, I_( "CP" )) ) t_( "on" ) = 0.02 times 200 "ps" = 4 "ps" $

进而计算静态相位误差 $Delta phi$：

$ Delta phi = 2 pi ( frac( Delta t, T_( "ref" )) ) = 2 pi ( frac(4 "ps" , 25 "ns" ) ) = 2 pi times (1.6 times 10^(-4)) approx 1.005 times 10^(-3) "rad" $

将其转换为角度表示：

$ Delta phi = 1.005 times 10^(-3) times frac(180 degree , pi ) approx 0.0576 degree $

*工程点评：*
]

初看起来，仅仅 $4 "ps"$ 的时间偏差或不到 $0.06 degree$ 的静态相位误差在绝大多数数字时钟产生系统中是完全微不足道的。然而，射频与通信集成电路工程师绝不能被这看似微小的数值所蒙蔽。这一推导背后隐藏着严重的频域劣化现象。

静态相位误差的物理本质并非仅仅是时域波形的平移，它意味着在每个参考周期内，电荷泵不再以对称的方式注入和抽取电荷。由于电流强度与导通时间的不匹配，流入滤波器的瞬时电流不再是在 $t_( "on" )$ 内幅值严格平衡的极窄双极性脉冲，而是在时域上分裂为一个宽度为 $t_( "on" )$、高度为 $Delta I$ 的矩形波，以及一个由非对称边沿产生的残留电流脉冲。这种在参考周期基频上周期性重复的非零电荷脉冲，会在环路滤波器的控制节点上激发严重的纹波电压（ripple）。

该纹波以 $f_( "ref" )$ 为基频周期性调制VCO，使得锁相环输出频谱在载波两侧 $f_0 plus.minus k f_( "ref" )$ 处产生强烈的参考杂散（reference spur）。如果上述结构用于直接上变频发射机，该参考杂散将直接转变为发射机邻道功率比（ACLR）的恶化；若用于接收机本振，它将通过互易混频（reciprocal mixing）将邻道强干扰下变频至中频带内，严重降低接收机灵敏度。因此，在低杂散PLL设计中，工程师通常不得不采用共源共栅结构提高电荷泵输出阻抗以减小 $Delta I$，或者采用有源放大器构建增益提升（gain-boosting）环路，甚至引入动态元件匹配（DEM）与相位校准技术，力求将电流失配抑制在 $0.1%$ 以下。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig22-cp-mismatch-ripple.svg", width: 98%),
    caption: [电荷泵电流失配净脉冲与控制电压纹波]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 7.4 电荷注入、时钟馈通与开关时序

在前述分析中，MOS开关被理想化为由逻辑电平控制的无质量、无电荷的通断元件。然而在深亚微米CMOS工艺中，开关管本质上是工作在深线性区或截止区的MOSFET。当它们在开启和关断之间高速切换时，其固有的物理寄生效应会严重扰动电荷泵的输出节点。这些非理想效应主要包括：沟道电荷注入（charge injection）和时钟馈通（clock feedthrough）。

当开关MOS管处于开启状态时，栅极电压维持强反型，在栅氧层下方的反型层中积累了大量的可动移动载流子。对于一个尺寸为 $W\/L$ 的开关器件，当其过驱动电压为 $V_( "GS" ) - V_( "TH" )$ 时，沟道中储存的总电荷量可近似表示为：

$ Q_( "ch" ) = W L C_( "ox" ) (V_( "GS" ) - V_( "TH" )) $

其中 $C_( "ox" ) = epsilon.alt _( "ox" ) \/ t_( "ox" )$ 为单位面积的栅氧化层电容。当开关接收到关断指令、栅极电平急速反向跳变时，该反型层电荷必须从沟道中迅速撤出。这些电荷将通过源极和漏极两个方向流出并进入外部电路，此过程即为沟道电荷注入。

流向各侧的电荷分配比例取决于源端和漏端所呈现的相对交流对地阻抗以及栅极控制信号的下降斜率。在快速关断（fast-off）的极限情形下，沟道电荷通常各以约一半的

在快速关断的极限情形下，沟道电荷约一半注入源端、一半注入漏端；慢速关断时，电荷更倾向于流向低阻抗一侧。注入漏端的那一半直接落在控制节点上，与电流失配一样以参考频率周期性重复，成为纹波的又一来源。时钟馈通则是另一条耦合路径：栅极跳变经栅漏交叠电容 $C_( "ov" )$ 以电容分压方式耦合到控制节点，跳变量级约为 $Delta V approx Delta V_( "clk" ) C_( "ov" )\/(C_( "ov" )+C_2)$。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 7.3* 开关管 $W=10 "μm"$、$L=60 "nm"$，$C_( "ox" )=15 "fF" \/ "μm" ^2$，过驱动电压 $0.5 "V"$。估算沟道电荷及半数注入 $C_2=5 "pF"$ 引起的电压跳变。]

*解：* $Q_( "ch" )=W L C_( "ox" )(V_( "GS" )-V_( "TH" ))=10 times 0.06 times 15 times 0.5 approx 4.5 "fC"$。半数 $2.25 "fC"$ 注入 $5 "pF"$ 得 $Delta V approx 0.45 "mV"$。

*工程点评：* 对照 7.5 节的预算，$0.45 "mV"$ 纹波已足以产生约 $-59 "dBc"$ 量级的杂散（假设纹波近似正弦、$K_( "VCO" )=200 "MHz/V"$、$f_( "ref" )=40 "MHz"$）。常用对策有三：其一，dummy 开关以反相时钟吸收注入电荷；其二，源极开关把开关移离控制节点，注入先被电流源输出阻抗隔离；其三，差分电荷泵让注入成为共模量。代价分别是面积与时钟负载、开关速度、以及双倍功耗——没有免费的午餐，只有预算分配。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 7.5 控制电压纹波到参考杂散的定量链
#context [#metadata((id: "pll.reference-spurs", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "7.5 控制电压纹波到参考杂散的定量链", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.reference-spurs")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.reference-spurs ↗]]]]

在前面的讨论中，我们直观地看到死区消除脉冲、电荷注入失配以及漏电流会在环路滤波器的控制节点 $V_( "ctrl" )$ 上留下周期性的充放电扰动。直觉告诉我们，这个周期恰好等于参考时钟周期 $T_( "ref" ) = 1\/f_( "ref" )$ 的微小电压波动，必然会周期性地推拉压控振荡器（VCO）的瞬时输出频率。但在射频收发机或精密时钟发生器的频谱仪屏幕上，这种时域的“抽搐”究竟会转化为多高的参考杂散（Reference Spur）？如果控制电压上存在仅仅 $1 "mV"$ 的周期性纹波，它会成为射频指标的终结者吗？

要回答这些问题，我们必须建立从时域控制电压微弱纹波到频域杂散抑制度（单位为 $"dBc"$）之间严谨的定量物理数学链条。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig23-ripple-fm-spur.svg", width: 98%),
    caption: [控制电压纹波经 FM 调制成为载波两侧参考杂散边带]
  )
]


=== 7.5.1 纹波到调频调制的映射

假设锁相环已经进入稳态锁定，除去了平均静态偏置电压后，控制电压节点叠加了一个基频等于参考频率 $f_( "ref" )$ 的微小正弦交流纹波（实际纹波往往包含更高次谐波，但基频成分通常占据主导且离载波最近，因而危害最大）：

$ v_( "ctrl" )(t) = V_( "DD_nom" ) + V_m cos (2 pi f_( "ref" ) t) $

其中 $V_m$ 代表该周期性纹波的单峰幅度（Peak Amplitude）。

VCO 本质上是一个理想的电压-频率转换器件。当控制电压发生变动时，输出信号的瞬时角频率 $omega _( "out" )(t)$ 可以表示为：

$ omega _( "out" )(t) = omega _0 + K_( "VCO-rad" ) dot v_( "ctrl" )(t) = omega _0 + 2 pi K_( "VCO" ) dot V_m cos (2 pi f_( "ref" ) t) $

在这里，我们必须对增益常数的物理单位保持高度警惕。在电路设计实践中，教科书推导常使用弧度制增益 $K_( "VCO-rad" )$，其量纲为 $"rad" \/( "s" dot "V" )$；而芯片数据手册、仿真器及系统工程师的口语交流中，普遍采用频率增益 $K_( "VCO" )$，其量纲为 $"Hz" \/ "V"$（或更常用的 $"MHz" \/ "V"$）。两者的绝对换算关系为：

$ K_( "VCO-rad" ) = 2 pi dot K_( "VCO" ) $

若忽视这一个 $2 pi$，杂散功率的估算将直接出现高达 $4 pi ^2 approx 39.5$ 倍（即约 $16 "dB"$）的严重偏差。

瞬时角频率是相位的时间导数，反之，VCO 输出的总相位 $Phi _( "out" )(t)$ 是瞬时角频率对时间的积分：

$ Phi _( "out" )(t) = integral omega _( "out" )(t) thin d t = omega _0 t + frac(2 pi K_( "VCO" ) V_m, 2 pi f_( "ref" )) sin (2 pi f_( "ref" ) t) + theta _0 $

定义频率偏移峰值 $Delta f = K_( "VCO" ) V_m$。我们定义窄带调频的调制指数（Modulation Index）为 $beta$：

$ beta = frac( Delta f, f_( "ref" )) = frac(K_( "VCO" ) V_m, f_( "ref" )) $

注意观察 $beta$ 的物理表达式：调频所累积的最大相位偏移，等于瞬时频率偏移峰值除以调制频率。调制频率 $f_( "ref" )$ 越高，纹波变向越快，控制电压在一个半周期内来不及将 VCO 的相位“推得太远”，相位累积量就越小；反之，若参考频率较低，即使极微小的电压跳变，也会因积分时间较长而酿成巨大的相位摆幅。

=== 7.5.2 贝塞尔展开与窄带近似

将积分得到的总相位代入 VCO 的输出时域波形（假设载波幅度为 $A$）：

$ V_( "out" )(t) = A cos ( omega _0 t + beta sin (2 pi f_( "ref" ) t) ) $

利用第一类贝塞尔函数展开，输出可以严格表示为无穷多离散边带的叠加：

$ V_( "out" )(t) = A sum _(n=- infinity )^(+ infinity ) J_n( beta ) cos ( ( omega _0 + 2 pi n f_( "ref" )) t ) $

在绝大多数性能尚可的锁相环中，控制电压纹波 $V_m$ 都处于毫伏级甚至微伏级，调制指数 $beta << 1$（通常小于 $0.05$）。在此窄带调频（Narrowband FM）前提下，贝塞尔函数呈现出极其简洁的高阶截断特性：

$ J_0( beta ) approx 1 $

$ J_1( beta ) approx frac( beta , 2) $

$ J_n( beta ) approx 0 quad (|n| >= 2) $

将此近似代入波形展开式，可得：

$ V_( "out" )(t) approx A cos ( omega _0 t) - frac(A beta , 2) cos (( omega _0 - 2 pi f_( "ref" ))t) + frac(A beta , 2) cos (( omega _0 + 2 pi f_( "ref" ))t) $

这意味着，在距离中心载波偏移 $plus.minus f_( "ref" )$ 的位置，对称地立起了一对参考杂散边带。杂散边带的单峰电压幅度为 $A_( "spur" ) = A beta \/ 2$，而中心载波的电压幅度近似保持为 $A$。

在频域中，参考杂散水平被定义为单边带杂散功率与中心载波功率的比值，以对数单位 $"dBc"$（分贝相对于载波）标定：

$ P_( "spur" ) = 10 log _(10) ( frac(P_( "sideband" ), P_( "carrier" )) ) = 10 log _(10) ( frac( frac(1, 2) (A beta \/ 2)^2, frac(1, 2) A^2) ) = 20 log _(10)( frac( beta , 2) ) $

将 $beta = frac(K_( "VCO" ) V_m, f_( "ref" ))$ 代入，得到将电路底层参数与系统级频域指标直接锚定的核心计算公式：

$ P_( "spur" ) = 20 log _(10)( frac(K_( "VCO" ) V_m, 2 f_( "ref" )) ) quad ( "dBc" ) $

这个公式构成了锁相环杂散分析的基石。它揭示了三个无可辩驳的工程权衡：杂散分贝数与纹波幅度 $V_m$ 成 $20 "dB/十倍频"$ 的正比关系；与 VCO 调谐灵敏度 $K_( "VCO" )$ 成正比；与参考频率 $f_( "ref" )$ 成反比。


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 7.4*]

某 $5 "GHz"$ 无线局域网频综器中，参考时钟频率 $f_( "ref" ) = 40 "MHz"$。为了覆盖工艺拐角和温度漂移带来的电容槽变化，LC-VCO 设计了较宽的调谐范围，测得其模拟微调增益 $K_( "VCO" ) = 200 "MHz/V"$。
(1) 若在锁定时，环路滤波器输出端由于电荷泵充放电脉冲的残余影响，存在峰值为 $1 "mV"$ 的 $40 "MHz"$ 正弦等效纹波，计算此时的参考杂散水平。
(2) 若系统的接收机邻信道选择性规范要求参考杂散必须压低至 $-70 "dBc"$ 以下，反推控制节点允许的最大纹波电压单峰值 $V_(m, max )$。

*解：*

(1) 首先辨析量纲并提取参数：
$f_( "ref" ) = 40 "MHz" = 40 times 10^6 "Hz"$
$K_( "VCO" ) = 200 "MHz/V" = 200 times 10^6 "Hz/V"$
此处增益已经是以 $"Hz/V"$ 为单位，不需要再除以 $2 pi$。

当纹波峰值 $V_m = 1 "mV" = 10^(-3) "V"$ 时，瞬时频偏峰值为：
$ Delta f = K_( "VCO" ) dot V_m = (200 times 10^6 "Hz/V" ) times (1 times 10^(-3) "V" ) = 200 "kHz" $

对应的调频调制指数为：
$ beta = frac( Delta f, f_( "ref" )) = frac(200 "kHz" , 40 "MHz" ) = 5 times 10^(-3) $

验证窄带条件：$beta = 0.005 << 1$，窄带 FM 近似高度成立。代入杂散计算式：
$ P_( "spur" ) = 20 log _(10)( frac( beta , 2) ) = 20 log _(10)(2.5 times 10^(-3)) $
$ P_( "spur" ) = 20 times (-2.602) approx -52.04 "dBc" $

(2) 需求杂散 $P_( "spur" ) <= -70 "dBc"$。
由 $20 log _(10)( beta \/ 2) <= -70$，可得：
$ frac( beta , 2) <= 10^(-70 \/ 20) = 10^(-3.5) approx 3.162 times 10^(-4) $
$ beta <= 6.325 times 10^(-4) $

将 $beta$ 的定义展开反推最大瞬时频偏：
$ Delta f_( max ) = beta _( max ) dot f_( "ref" ) = (6.325 times 10^(-4)) times (40 times 10^6 "Hz" ) approx 25.3 "kHz" $

进而推导控制电压纹波容限：
$ V_(m, max ) = frac( Delta f_( max ), K_( "VCO" )) = frac(25.3 times 10^3 "Hz" , 200 times 10^6 "Hz/V" ) approx 1.265 times 10^(-4) "V" = 126.5 "" "μV" $

*工程点评：*
]

请仔细品味这个量级：要达到通信标准中并不苛刻的 $-70 "dBc"$ 杂散要求，在具有 $200 "MHz/V"$ 增益的 VCO 控制线上，允许的纹波幅度仅仅只有区区 $126.5 "" "μV"$！如果电源电压是 $1.2 "V"$，这意味着纹波相对满摆幅的比例须压低至约万分之一（$1.05 times 10^(-4)$）。许多初学者试图单纯依靠仿真器看时域波形来评估杂散，但瞬态噪声分析在几十微伏的尺度上往往充斥着数值计算噪声与步长截断误差。理解了这一严苛的量级要求，你就会明白为什么资深模拟工程师宁可牺牲芯片面积采用多调谐字电容阵列（Digitally Controlled Capacitive Array）将模拟连续调谐的 $K_( "VCO" )$ 压至极小（例如 $20 tilde.op 30 "MHz/V"$），也不愿在系统级背负这根 $126.5 "" "μV"$ 的控制线钢丝绳。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 7.6 抑制工具箱

既然毫伏级的纹波就能引发灾难性的频谱杂散，而电荷泵由于器件物理特性的不完美（电荷注入、时钟馈通、有限输出阻抗及寄生电容）不可避免地在每个比较周期产生电流尖峰，我们就必须建立一套系统化的抑制工具箱。从无源网络滤波到有源自适应校准，解决这一问题的思路展示了模拟集成电路设计的深邃美感。

=== 7.6.1 并联小电容 $C_2$ 及其极点代价

最直接、成本最低的抑制手段是在标准二阶无源环路滤波器的串联支路（$R_1$ 与 $C_1$）两端，直接并联一个较小的电容 $C_2$。

直觉非常显然：电荷泵在开关动作瞬间，输出电流表现为纳秒级宽度的陡峭电流脉冲。若仅有 $R_1-C_1$ 串联支路，脉冲电流流过电阻 $R_1$ 的瞬间，根据欧姆定律，控制节点电压将发生台阶跳跃 $Delta V = I_( "CP" ) R_1$。这个突跳是形成巨大纹波的元凶。而一旦并联了 $C_2$，由于电容两端电压不能突变，这股冲激电流将首先为 $C_2$ 充电，将锐利的方波脉冲积分并平滑为缓慢变化的连续波形。

从频域传递函数来看，$C_2$ 的引入为阻抗变换函数引入了一个高频极点 $omega _("p2")$：

$ Z_( "LF" )(s) = frac(1 + s R_1 C_1, s (C_1 + C_2) (1 + s R_1 frac(C_1 C_2, C_1 + C_2) )) $

通常 $C_1 >> C_2$（设计常取 $C_1 approx 5 tilde.op 10 C_2$），因此：

$ omega _z = frac(1, R_1 C_1) , quad omega _("p2") approx frac(1, R_1 C_2) $

该极点 $omega _("p2")$ 对高于其截止频率的高频开关谐波提供了以 $-20 "dB/dec"$ 速率衰减的低通滤波能力。

然而，天下没有免费的午餐。引入 $C_2$ 会付出明确的环路稳定性代价。在开环传递函数中，极点 $omega _("p2")$ 必然带来负相移。为了保证锁相环拥有足够的相位裕度（Phase Margin，通常要求 $"PM" >= 60 degree$），开环单位增益带宽 $omega _( "ugf" )$ 必须位于零点 $omega _z$ 与第二极点 $omega _("p2")$ 之间。经验设计准则通常限定：

$ omega _("p2") >= 3 tilde.op 5 thin omega _( "ugf" ) $

同时，为了使第二极点对参考频率处的纹波具备有效的抑制深度，$omega _("p2")$ 又不能太高，最好满足：

$ omega _("p2") <= frac(1, 10) omega _( "ref" ) $

联合上述两个不等式，我们赫然发现环路带宽受到了极其严苛的双向挤压：

$ omega _( "ugf" ) <= frac(1, 3) omega _("p2") <= frac(1, 30) omega _( "ref" ) $

这意味着，如果你试图单纯依靠增大 $C_2$ 来消灭参考杂散，就必须将环路带宽压缩得极小。其直接恶果是：PLL 锁定时间成倍拉长，且对 VCO 本身固有的闪烁噪声和白噪声的低通抑制能力断崖式下跌，恶化了积分相位抖动（Integrated Jitter，如 $12 "kHz" tilde.op 20 "MHz"$ 积分带内的抖动）。

在高端低杂散频综中，设计者往往还会引入额外的片上三阶 RC 甚至四阶 LC 极点，但这些无源滤波网络无一例外都会侵蚀开环相位裕度。设计必须在杂散衰减量与瞬态阻尼因数之间反复折中。

=== 7.6.2 失配动态消除与校准技术

既然无源滤波有其物理极限，我们能否从源头断绝控制电压纹波的产生？如果上拉电流 $I_( "up" )$ 与下拉电流 $I_( "dn" )$ 能够做到百分之百的绝对相等，且开关开启持续时间精确对称，那么在稳态锁定时，注入环路滤波器的净电荷将严格为零，控制电压在理论上将是一条绝对光滑的水平直线。

但在实际深亚微米 CMOS 工艺中，由于阈值电压失配、沟道长度调制效应（$V_( "DS" )$ 不同导致输出电流偏差）以及寄生电容引起的非对称时钟馈通，$I_( "up" )$ 与 $I_( "dn" )$ 之间天然存在 $2% tilde.op 5%$ 的静态失配。

为了压制这种失配，学术界与工业界发展出三类主流架构：

1. *动态元件匹配（DEM）与时钟斩波（Chopping）：*
在鉴频鉴相器（PFD）输出端与电荷泵之间插入一个交叉置换开关阵列。在奇数参考时钟周期，UP 脉冲控制电流源 $P_1$，DN 脉冲控制电流源 $N_1$；在偶数周期，开关反转，UP 脉冲改换控制电流源 $N_1$ 的极性镜像通路，DN 脉冲控制 $P_1$ 通路。通过将失配电流在时间轴上交替取反，原本集中在 $f_( "ref" )$ 处的能量被调制搬移至 $f_( "ref" )\/2$ 处。尽管产生了一个半参考频率的伪杂散，但结合基带滤波，可以将基频杂散大幅压低 $20 "dB"$ 以上。

2. *带复制支路的自适应伺服环路（Replica-OpAmp Calibration）：*
利用一个单位增益运放，强制构建一个反馈环路。运放的同相输入端紧密跟踪主环路的控制电压 $V_( "ctrl" )$，反相输入端连接到一个与实际电荷泵完全复制（Replica）的虚拟节点上。运放通过自适应调节上拉 PMOS 管的衬底偏置（Body Bias）或者级联管（Cascode）的栅极电压，强迫复制管的输出电流在全工作电压范围内精密跟踪下拉 NMOS 管的电流。这种方法能够将全摆幅范围内的静态电流失配降低至 $0.1%$ 以下。

3. *双通道脉冲注入消除：*
在 PFD 发生复位翻转瞬间，控制逻辑产生极性相反但电荷量相等的辅助电荷脉冲，直接注入控制节点，用于中和主电荷泵开关管断开瞬间释放的沟道电荷注入（Channel Charge Injection）。

=== 7.6.3 电荷泵线性化架构

电荷泵引发纹波最凶狠的区域，是控制电压 $V_( "ctrl" )$ 偏离电源中间电位（$V_( "DD" )\/2$）、靠近电源轨或地轨的工况。此时，负责上拉的 PMOS 饱和度可能严重不足，而负责下拉的 NMOS 处于深度饱和；两管的漏-源电压 $V_( "DS" )$ 出现巨大不对称，沟道长度调制效应（$lambda$ 参数）将使两路电流差值急剧恶化。

为解决这一问题，现代高性能电荷泵广泛采用运放钳位的电流舵（Current-Steering）线性化架构。

在电流舵结构中，电流源阵列始终处于常开（Always-on）导通状态，电流不再被周期性地关断和开启，而是利用高速差分对开关，将恒定电流在“真实环路滤波器节点”与一个“伪节点（Dummy Node）”之间高速切换。更为关键的是，设计者引入一个高增益宽带运算放大器，将伪节点电位动态钳制在与真实控制电压 $V_( "ctrl" )$ 绝对相等的电平上。

这样，无论差分开关如何拨动，充当电流源的核心 MOS 管的漏端电压永远保持不变。这带来两个决定性的物理优势：
- 彻底消除了电流源管在开关瞬间因漏端充放电导致的位移电流（Displacement Current）；
- 彻底消除了由于开关管动作引起的 $V_( "DS" )$ 波动，从而切断了沟道长度调制导致充放电电流严重失配的通路。

=== 7.6.4 PFD 变体与设计选择逻辑

消除死区的传统做法是在 PFD 的复位通路中插入延迟单元 $tau _( "delay" )$，保证即使在相位严格锁定时，UP 和 DN 仍同时开启一段微小的时间 $Delta t_( "on" )$。然而，这个同时开启的窗口正是参考杂散的滋生地：在 $Delta t_( "on" )$ 内，任何微小的电流失配都将化作周期性脉冲注入滤波器。

为了缩减甚至摒弃传统复位延迟，出现了一系列 PFD 变体架构：
- *预充电动态逻辑 PFD（Precharge TSPC PFD）：* 采用真单相时钟（TSPC）结构，将触发器内部的传输门级联延迟压缩到物理极限，使得复位动作在几个晶体管的固有延迟内完成，从而在不出现死区的前提下，将死区消除脉宽从数十皮秒压缩到十几皮秒，直接按比例减少了注入滤波器的失配总电荷量。
- *单端无死区边沿鉴相器：* 在数字鉴相逻辑中引入前馈判断，当相位差处于极小窗口内时，抑制大电流主泵动作，改由辅助极小电流源做微弱修正。

面对五花八门的抑制技术，架构师不应盲目堆叠复杂度：指标宽松时标准三态 PFD 加并联小电容即可；指标严苛时才值得引入失配校准与线性化电荷泵。先算纹波预算，再决定复杂度花在哪里。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 7.7 误区纠偏

*误区一：死区越大，锁定时电荷泵越安静，噪声越低。* 初看起来似乎成立：死区内泵不动作，自然不注入噪声。然而死区内环路增益塌陷为零，VCO 相位在死区宽度内自由漂移，直到撞到死区边缘才被猛然纠正，形成极限环抖动。带内相位噪声反而恶化。正确做法是加复位延迟消除死区，再用失配校准压低并发导通的代价。

*误区二：电流失配只造成静态相位误差，与杂散无关。* 静态相位误差只是时域表象。失配意味着每周期有一段非零净电流脉冲注入滤波器，在控制节点上激起以 $f_( "ref" )$ 为基频的纹波，经 VCO 调频后即成为参考杂散。两者是同一物理过程的时域与频域两面。

*误区三：加大 $I_( "CP" )$ 总能降低杂散。* 加大 $I_( "CP" )$ 若同时按比例加大滤波电容以保持带宽，纹波电压确实下降；但失配比例、注入电荷与开关尺寸往往随电流一同放大，功耗与面积代价陡增，且环路带宽若不重新整定还会恶化稳定性。杂散预算应先分配给 $K_( "VCO" )$ 压缩、$C_2$ 与校准，再谈电流。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 7.8 本章小结与练习

- 死区使 PFD 增益在原点附近塌陷，复位延迟以并发导通为代价消除死区。
- 电流失配经电荷平衡转化为静态相位误差 $Delta phi approx 2 pi ( Delta I\/I_( "CP" ))(t_( "on" )\/T_( "ref" ))$。
- 电荷注入与时钟馈通以参考频率周期性扰动控制节点，与失配同源产生纹波。
- 纹波经 FM 调制成为参考杂散，边带电平约 $20 log _(10)(K_( "VCO" )V_m\/(2 f_( "ref" )))$ dBc。
- 抑制顺序：先算纹波预算，再选 $C_2$、校准与线性化，避免盲目堆叠复杂度。

*练习 7.1* $f_( "ref" )=26 "MHz"$，$K_( "VCO" )=100 "MHz/V"$，纹波峰值 $0.5 "mV"$，求参考杂散。答案要点：$Delta f=50 "kHz"$，边带约 $20 log _(10)(50 "k" \/52 "M" ) approx -60.3 "dBc"$。

*练习 7.2* 失配 $1%$、$t_( "on" )=300 "ps"$、$T_( "ref" )=20 "ns"$，求静态相位误差。答案要点：$Delta t=3 "ps"$，$Delta phi approx 9.4 times 10^(-4) "rad"$。

*练习 7.3* 为什么复位延迟不能无限加大？答案要点：并发导通时间拉长，失配净电荷与注入扰动按比例放大，功耗与杂散同步恶化。

*练习 7.4* 目标杂散 $-75 "dBc"$、$f_( "ref" )=40 "MHz"$、$K_( "VCO" )=50 "MHz/V"$，求允许纹波。答案要点：$beta \/2=10^(-75\/20)$，$Delta f approx 14.2 "kHz"$，$V_m approx 0.28 "mV"$。


#pagebreak()

= 第八章 VCO 深挖：摆幅、谐波整形与多核耦合
#context [#metadata((id: "pll.vco-phase-noise", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "第八章 VCO 深挖：摆幅、谐波整形与多核耦合", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.vco-phase-noise")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.vco-phase-noise ↗]]]]

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
草稿标注：本章为每日写作草稿，未经人工终审，不称定稿。
]


第三章我们认识了 LC 振荡器的相位噪声：Leeson 模型把频谱分成 $1\/f^3$、$1\/f^2$ 与平坦噪声底三段，ISF 告诉我们噪声注入的时刻决定它对相位的破坏程度。但那一章留下一个没有正面回答的问题：*如果相位噪声不够好，设计师手里最便宜的一张牌是什么？* 答案听起来几乎不像电路设计，更像一句大白话——让波形晃得更大一点。本章就来算清这笔账：摆幅为什么值钱、摆幅被什么卡住、谐波整形如何同时改摆幅与 ISF、把两个振荡器核耦合起来为什么能突破单核的极限，以及调谐范围与 $K_( "VCO" )$ 怎样和前面几章的噪声预算互相牵制。

== 8.1 摆幅为什么是最便宜的相噪货币

回忆 Leeson 模型在 $1\/f^2$ 区的骨架：

$ cal(L) ( Delta omega ) approx 10 log _(10)[ frac(2 "FkT", P_( "sig" )) ( frac( omega _0, 2 Q Delta omega ) )^2] $

其中 $P_( "sig" ) = V_p^2\/(2 R_p)$ 是谐振腔内基波信号功率，$V_p$ 是差分峰值摆幅。注意噪声功率由 $"FkT"$ 决定，与摆幅无关；而载波功率随 $V_p^2$ 增长。相位噪声是「噪声除以载波」的比值，所以*摆幅每翻一倍，$1\/f^2$ 区相位噪声改善 $20 log _(10)2 approx 6.0 "dB"$*，前提是 $Q$ 与噪声因子 $F$ 不随摆幅恶化。这个前提正是本章后面要逐条审查的。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig24-swing-wall.svg", width: 98%),
    caption: [摆幅与相位噪声：电流受限区加电流换摆幅，电压受限区摆幅封顶]
  )
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 8.1* 某 2.4 GHz LC-VCO（仿真估算值）：$Q=12$，$R_p=400 Omega$，$F=3$（约 4.8 dB），差分峰值摆幅 $V_p=0.6 "V"$。求 $Delta f=1 "MHz"$ 处 $1\/f^2$ 区相位噪声；若摆幅提高到 $1.2 "V"$ 且 $Q$、$F$ 不变，结果如何？]

*解：* 先算信号功率 $P_( "sig" )=0.6^2\/(2 times 400)=4.5 times 10^(-4) "W"$。代入 $T=300 "K"$、$k T=4.14 times 10^(-21) "J"$：

$ cal(L) = 10 log _(10)[ frac(2 times 3 times 4.14 times 10^(-21), 4.5 times 10^(-4)) ( frac(2.4 times 10^9, 2 times 12 times 10^6) )^2] = 10 log _(10)[5.52 times 10^(-17) times 100^2] approx -122.6 "dBc/Hz" $

摆幅翻倍后 $P_( "sig" )$ 变为 4 倍，相位噪声改善约 $6.0 "dB"$，至约 $-128.6 "dBc/Hz"$。

*工程点评：* 6 dB 是很大的数字——它相当于把电感 $Q$ 从 12 提高到 24（片上几乎做不到），或把功耗在 FoM 不变的前提下翻两番。所以资深设计师对摆幅的态度是：*能晃多大晃多大，直到撞上某堵墙为止*。接下来三节就是逐堵墙检查：电源与限幅、器件可靠性、以及噪声注入时刻的 ISF 形状。
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *钓鱼时刻*：既然摆幅翻倍白赚 6 dB，为什么不把尾电流加到十倍，让摆幅冲到 5 V？]

*陷阱纠偏*：因为摆幅先撞上电源这堵墙。差分摆幅的峰值被电源电压与器件耐压封顶，尾电流再大，波形也只是被削平、晶体管被推进深三极管区去加载谐振腔，$Q$ 与 $F$ 同时恶化，6 dB 不但拿不到，还会倒亏。摆幅的账必须和限幅方式一起算，这正是下一节的主题。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 8.2 电流受限与电压受限：摆幅的两堵墙

交叉耦合 LC 振荡器的稳态摆幅由两种机制之一决定，取决于尾电流 $I_( "tail" )$ 的大小：

- *电流受限区（current-limited）*：尾电流较小时，差分对近似把尾电流方波式地换向注入谐振腔，基波电流幅度约为 $(2\/ pi )I_( "tail" )$ 量级，摆幅 $V_p approx frac(2, pi ) I_( "tail" )R_p$（系数随拓扑与波形而变，此处为量级估算）。此时加电流近似线性地换摆幅，相位噪声随电流增加而改善，是设计师愿意待的区域。
- *电压受限区（voltage-limited）*：尾电流继续加大，摆幅逼近电源电压，晶体管在波峰附近进入三极管区，谐振腔被低阻通道周期性加载，等效 $Q$ 下降、噪声因子 $F$ 上升。摆幅基本不再增长，相位噪声甚至随电流增加而变差——多花的功耗只买到发热与可靠性风险。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 8.2* 沿用例 8.1 的 $R_p=400 Omega$，电源 $V_( "DD" )=1.2 "V"$。估算进入电压受限区的大致尾电流，并比较电流受限区末端与摆幅减半时的功耗—相噪交换。]

*解：* 摆幅上限量级取 $V_p tilde.op V_( "DD" )=1.2 "V"$（差分峰值；此为互补拓扑的量级，带尾电流源的单极性拓扑单端可冲至约 $2 V_( "DD" )$ 减裕量、差分峰值上限更高，最终由器件耐压封顶——本例取保守上限估算）。由 $V_p approx frac(2, pi ) I_( "tail" )R_p$ 反推 $I_( "tail" ) approx frac( pi , 2) times frac(1.2, 400) approx 4.7 "mA"$，核心功耗约 $1.2 times 4.7 approx 5.7 "mW"$。若把尾电流减半到约 2.4 mA，摆幅约减半、相位噪声恶化约 6 dB，而功耗只减半（$-3 "dB"$），所以 FoM 下降约 3 dB。反过来说，电流受限区内每翻倍尾电流，相位噪声改善约 6 dB、FoM 提高约 3 dB——FoM 沿电流受限区单调上升，直到进入电压受限区才掉头向下。这也解释了为什么设计师总想把工作点推到撞墙边缘：墙内每一步都在赚效率，墙外每一步都在亏。

*工程点评：* 由此得到一条可执行的设计检查：*在目标摆幅下确认振荡器仍工作在电流受限区边缘，而不是电压受限区深处*。仿真里看两个信号就够：谐振腔电压波形是否被削顶、交叉耦合管在一个周期内有多少时间落在三极管区。后者占比越小，$Q$ 被加载得越轻。
]


可靠性是第二堵墙。摆幅超过电源意味着器件端电压周期性冲到电源之上，栅氧承受的峰值电场随之上升。已发表的 class-F2 振荡器工作（Babaie 与 Staszewski，IEEE JSSC 2015）在其 65 nm 厚氧器件语境下估算：交流峰值应力容限仅比直流情形高约 6%——换句话说，*不能指望「只是短暂冲一下」就大幅放宽耐压*。摆幅预算必须把十年寿命的电压加速因子算进去，而不是只看仿真波形好不好看。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 8.3 谐波整形：同时改摆幅与 ISF

第三章说过，ISF 在过零点附近最大、在波峰附近接近零。于是理想的振荡波形应该长这样：*在过零点附近陡峭穿越（相位被牢牢钉住），在波峰附近平坦停留（噪声注入也无所谓）*——这正是方波的形状。谐波整形就是用谐振腔的阻抗峰去「捏」波形：

#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*拓扑*], [*导通方式*], [*波形特征*], [*主要收益*], [*主要代价*],
      [class-B], [每管约半周期导通，尾电流在两支路间换向], [近正弦], [简单、鲁棒、易起振], [摆幅与 ISF 都不占优],
      [class-C], [栅极偏置压低、窄脉冲导通], [近正弦、电流脉冲窄], [电流效率高，同尾电流下基波摆幅更大], [需动态偏置与辅助起振，PVT 鲁棒性差],
      [class-F], [三次谐波阻抗峰], [伪方波], [摆幅与 ISF 同时改善], [变压器/谐波谐振设计复杂],
      [class-F2], [二次谐波阻抗峰], [软削波], [尾电流管噪声贡献降低], [共模谐振须精确对准 $2 f_0$],
    )
  )
]


#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig25-harmonic-isf.svg", width: 98%),
    caption: [谐波整形伪方波：过零陡峭钉住相位、波峰平坦降低 ISF 敏感度]
  )
]


class-F 的经典实现（Babaie 与 Staszewski，IEEE JSSC 2013）用变压器耦合绕组在三次谐波处制造第二个阻抗峰，让三次谐波电压与基波叠加成伪方波。其 65 nm CMOS 原型实测较传统商用振荡器相位噪声改善约 5 dB、FoM 改善约 7 dB（调谐范围近似相同；具体频偏与功耗条件以原文为准，此处不外推）。class-F2（同作者，IEEE JSSC 2015）改在二次谐波处设阻抗峰形成软削波波形，重点压低尾电流管的噪声贡献，报道 FoM 为 191 dBc/Hz（频偏条件 NR，引用时不可跨条件比较）。

闪烁噪声一侧，教程文献（Hu 等，IEEE TCAS-II 2020）提醒：$1\/f^3$ 上变频与二次、三次谐波的行为都有关，纯 NMOS 结构与互补结构的主导谐波并不相同。也就是说，第三章「半波对称使 $c_0=0$」是必要直觉而非全部故事——谐波阻抗峰的位置选错，可能一边压低热噪声区、一边放行闪烁上变频。*谐波整形必须同时看 $1\/f^2$ 区与 $1\/f^3$ 转角，只报一个频偏点的 FoM 是不完整的。*

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *误区纠偏*：「FoM 191 比 FoM 185 好，所以前者电路全面胜出。」FoM 把频偏、载波与功耗归一化，却不归一化调谐范围、$1\/f^3$ 转角、面积与可靠性裕量。两个 FoM 数字只有在频偏区段相同、调谐范围可比时才构成公平比较；缺条件时标 NR，而不是默认可比。]
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 8.4 多核耦合：用面积与功耗换单核极限

单核摆幅撞墙之后，还有一条路：把 $M$ 个相同的振荡器核耦合在一起同相振荡。信号电压相干叠加，幅度按 $M$ 倍增长；各核噪声互不相关，功率只按 $M$ 倍增长。于是理想情况下相位噪声改善 $10 log _(10)M$ dB——双核 3 dB、四核 6 dB。代价同样直白：功耗与面积近似按 $M$ 倍增长，所以 *FoM 理想情况下不变，多核买的是绝对相位噪声，不是效率*。这在基站本振这类「功耗可以花、相噪必须达标」的场景里是合理交换，在电池供电的终端里则通常不划算。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 8.3* 单核 VCO 在 1 MHz 频偏处相位噪声 $-128 "dBc/Hz"$、功耗 6 mW（仿真估算）。指标要求 $-133 "dBc/Hz"$。比较「双核耦合」与「单核加倍功耗」两条路（假设仍在电流受限区、耦合无损耗）。]

*解：* 双核理想改善 $10 log _(10)2=3.0 "dB"$，到 $-131 "dBc/Hz"$，功耗 12 mW，仍差 2 dB；四核改善 6.0 dB 到 $-134 "dBc/Hz"$，功耗 24 mW。单核加倍功耗（尾电流翻倍、摆幅翻倍）改善约 6 dB 到 $-134 "dBc/Hz"$，功耗只 12 mW——*只要还没撞电压墙，单核加电流比多核便宜一倍功耗*。多核的价值恰恰在撞墙之后：摆幅封顶时，耦合是少数还能继续压低绝对相噪的手段。

已发表的双核高摆幅 class-C 振荡器（Ahmadi-Mehr 等，IEEE TCAS-I 2016）是这一交换的实测样本：65 nm CMOS，调谐 4.07–4.91 GHz，2.15 V 电源下电流 39–59 mA（核心功耗约 84–127 mW），目标直指蜂窝基站接收机的严苛相噪要求。该工作还指出核间互连电阻在合理大值内对相噪不敏感，但须受双核失配约束——*耦合网络的失配会让两核相位不完全对齐，3 dB 的理想收益随之打折*，版图对称性因此从「好看」变成指标项。

]

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 8.5 调谐范围、$K_( "VCO" )$ 与噪声预算的牵制

摆幅与谐波整形管的是「晃多大、晃成什么形状」，调谐管的是「晃多快」。谐振频率 $f_0=1\/(2 pi sqrt(L C) )$，调谐靠改变电容：开关电容阵列做粗调（离散台阶、$Q$ 较高），变容管做细调（连续、但 $Q$ 与线性度较差）。总调谐范围须覆盖工艺偏差、温度漂移与目标频段，通常留 20%–30% 量级（具体以工艺与频段为准）。

细调增益 $K_( "VCO" )= partial f_0\/ partial V_( "ctrl" )$ 是双刃剑：太小则锁不住漂移，太大则控制线上的任何纹波与噪声都被放大成频率噪声——第七章的定量链已经算过，杂散电平正比于 $K_( "VCO" )V_m\/f_( "ref" )$。所以现代设计普遍用开关电容阵列承担大部分调谐范围，把变容细调的 $K_( "VCO" )$ 压到只够覆盖一个粗调台阶加漂移裕量。*调谐架构的本质，是把频率覆盖的任务从模拟电压手里夺过来，交给数字开关字。*

前沿实例：自注入 LC 振荡器（Jafari 等，IEEE JSSC 2025）实测调谐 4.6–6.0 GHz（约 26%），1 V 电源下功耗 1.4–1.6 mW，全调谐范围内 $1\/f^3$ 转角 5–35 kHz，FoM 190.1–193 dB，4.64 GHz 时 10 kHz 频偏相位噪声 $-78.6 "dBc/Hz"$（功耗 1.45 mW）。这个例子值得注意的不是单个 FoM 数字，而是*宽调谐、低功耗与低 $1\/f^3$ 转角在同一颗芯片上同时成立*——三者平时互相拉扯，能同时报出来且带全条件，才是完整的工程证据。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 8.6 本章小结与练习

- 摆幅翻倍 → $1\/f^2$ 区相噪改善约 6 dB（$Q$、$F$ 不变时）；摆幅是最便宜的相噪货币，直到撞墙。
- 电流受限区加电流：摆幅线性增长，相噪每倍电流改善约 6 dB、FoM 每倍电流提高约 3 dB；电压受限区摆幅封顶、$Q$ 与 $F$ 恶化，FoM 掉头。可靠性按交流峰值应力算，不能靠「短暂冲一下」放宽。
- 谐波整形用谐波阻抗峰改波形：class-F 三次谐波峰捏向伪方波（摆幅与 ISF 同时改善），class-F2 二次谐波峰软削波（主压尾电流管噪声）；须同时审查 $1\/f^3$ 转角，FoM 缺条件标 NR。
- 多核耦合理想改善 $10 log _(10)M$ dB，FoM 不变；价值在单核撞墙之后，代价是功耗、面积与耦合失配。
- 调谐范围交给开关电容阵列，$K_( "VCO" )$ 压小以保护控制线噪声预算（接第七章）。

*练习 8.1* 某 VCO 摆幅从 0.5 V 提高到 0.8 V（其余不变），$1\/f^2$ 区相位噪声改善多少 dB？若同时 $F$ 从 2.5 升到 3.5，净改善多少？

*练习 8.2* 双核耦合实测只改善 2.2 dB 而非理想 3.0 dB，列出至少两个可能原因，并各给一个仿真或版图检查方法。

*练习 8.3* 目标频段 5.15–5.85 GHz，工艺与温度漂移合计 ±8%。估算所需总调谐范围（百分比），并说明粗调台阶数与细调 $K_( "VCO" )$ 的分工原则。

*参考答案要点*：8.1：$20 log _(10)(0.8\/0.5) approx 4.1 "dB"$；$F$ 恶化 $10 log _(10)(3.5\/2.5) approx 1.5 "dB"$，净改善约 $2.6 "dB"$。8.2：核间相位失配（查耦合网络版图对称与互连电阻）、两核频率失配导致锁定相位差（查电容阵列失配与蒙特卡洛）、耦合器件自身噪声注入（查耦合管噪声贡献占比）。8.3：频段本身约 $(5.85-5.15)\/5.5 approx 12.7%$，叠加漂移 ±8% 后总范围量级约 29%（中心频率口径、乘法叠加估算，以实际频段规划为准）；粗调台阶覆盖全范围且相邻台阶重叠，细调只覆盖一个台阶加裕量以压低 $K_( "VCO" )$。

*本章引用（书目）*：Babaie & Staszewski, “A Class-F CMOS Oscillator,” IEEE JSSC, 2013；Babaie & Staszewski, “An Ultra-Low Phase Noise Class-F2 CMOS Oscillator With 191 dBc/Hz FoM and Long-Term Reliability,” IEEE JSSC, 2015；Hu et al., “Oscillator Flicker Phase Noise: A Tutorial,” IEEE TCAS-II, 2020；Ahmadi-Mehr et al., “Analysis and Design of a Multi-Core Oscillator for Ultra-Low Phase Noise,” IEEE TCAS-I, 2016；Jafari et al., “A Self-Injection LC Oscillator for Flicker Noise Reduction,” IEEE JSSC, 2025。


#pagebreak()

#context [#metadata((id: "pll.fractional-n-sigma-delta", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "8.6 本章小结与练习", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.fractional-n-sigma-delta")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.fractional-n-sigma-delta ↗]]]]
#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
草稿标注：本章为每日写作草稿，未经人工终审，不称定稿。
]


= 第九章 分数杂散深挖：四条来源与抑制工具箱

前面第4章我们学会了用 ΣΔ 调制器把小数分频的量化误差推上高频，再用环路滤波器把它滤干净；第7章又仔细解剖了 PFD/CP 的非理想效应，得出了参考杂散的定量链条。读到那里，你也许会产生一个错觉：只要把 ΣΔ 阶数加高、把电荷泵匹配做好，小数分频 PLL 的频谱是不是就干净如整数分频了？你亲手做一下实验，或者认真跑一次 Spectre/RF 仿真，大概率会被一个残酷的事实教育——即使整数分频 PLL 在 2.4 GHz 输出时参考杂散只有 −60 dBc，切换到小数模式，同一频点 2400.1 MHz（分频比 60.0025）立刻在偏移 100 kHz 处冒出一个 −40 dBc 的“钉子”。这个钉子是什么？它为什么会出现在这里？为什么它的幅度与传统参考杂散不是一回事？

这就是分数杂散（fractional spurs）。它不是 PFD 三相态翻转不对称产生的整数边界参考馈通，而是小数分频机制内建的、与输出频率相近的一种离散噪声。更让人头疼的是，它的来源不止一个：有时候是数字量化器在作怪，有时候是电荷泵的非线性把高频 ΣΔ 噪声拍回了带内，有时候是你用来抵消量化误差的 DTC 自己产生的残差，甚至还有版图上的一小段走线耦合让自干扰钻了进来。分数杂散讨厌就讨厌在它会直接落在离载波很近的地方——往往就在你的环路带宽以内——滤波器对它毫无办法。

本章的目的是把分数杂散的来源一张地图讲清楚，给出几条实际设计中能救你一命的“抑制工具”，并顺手纠正几个流传甚广的错误观念。我们尽量用直觉说话，公式只在非用不可时才会出现。

== 9.1 四条来源地图

让我们先站到高处，看看小数分频 PLL 里到底有哪些机制会生成分数杂散。我把它们整理成一张来源地图，分为四条彼此独立的路径。

=== 来源 1：量化误差的周期性（累加器锯齿波）
这是最原始的分数杂散起源，也是最容易理解的一个。想象一个简单的一阶小数分频器：没有 ΣΔ 噪声整形，只是用累加器控制双模分频器在 N 和 N+1 之间切换。小数部分 α = 0.1 意味着每 10 个参考周期里，有 9 个 N 分频和 1 个 N+1 分频。相位误差会累积成一个周期为 10 个参考周期的锯齿波，锯齿的斜率由 α 决定。在 PLL 锁定后，这个锯齿波会直接调制 VCO，产生频率为 $f_( "spur" ) = min ( alpha , 1- alpha ) dot f_( "ref" )$ 的离散杂散。例如 α = 0.1，$f_( "spur" ) = 0.1 f_( "ref" )$。之所以要取 min，是因为如果 α = 0.9，就等价于 1−0.1，分频序列以 N+1 为主，锯齿方向反转，但杂散频率仍是 0.1 f_ref。早期的 GSM 收发机中，如果 f_ref = 13 MHz，α = 0.1 对应 f_spur = 1.3 MHz，正好落在可听的声音频带之外，所以还能容忍。但如果需要精细的频率步进，α 就会非常接近 0 或 1，杂散会掉进环路带宽内，那就必须用 ΣΔ 整形了。

=== 来源 2：非线性折叠（ΣΔ 高频噪声被 PFD/CP/DTC 非线性拍回带内）
ΣΔ 调制器把量化噪声推到了高频，但前提是后面的电路必须严格线性。可真实世界里的 PFD 有死区，电荷泵有失配，DTC 有积分非线性（INL），这些非线性就像一台“混频器”，把高频处的宽带量化噪声部分能量搬回到直流附近并折叠成杂散。即使调制器是三阶 Mash1-1-1，理论上可以把低频噪声压得很低，但只要 CP 的上升电流和下降电流相差 2%，非线性折叠就会自发地在某些频偏位置重构出离散杂散。这就是为什么很多人误以为“只要 ΣΔ 阶数够高，小数杂散就能彻底消失”——实际上，非线性会把被赶走的鬼魂又拽回来。

这种折叠还有一种更阴险的变体：由于 ΣΔ 调制器是有限状态机，它的输出序列可能存在极限环（limit cycle），这些周期性分量本身就是离散的，再遇上非线性，就会出现比随机噪声折叠还强的“固定型”杂散。所以设计者总是要加入 dither，打破极限环，但 dither 本身又会增加噪底，代价和收益需要仔细权衡。

=== 来源 3：DTC 抵消残差（DQI 杂散与整数边界杂散）
为了解决来源 2 的折叠问题，人们想到一个绝妙的主意：与其让 ΣΔ 的量化误差去调制分频器，不如把量化误差的等效相位提前算出来，然后用一个数字-时间转换器（DTC）在参考边沿插入一个合适的延迟，把量化误差精确抵消掉，让 PFD 看到的相位差跟整数分频模式一样。理想情况下，电荷泵看到净相位差为零，非线性效应就当场失效。

但现实中的 DTC 永远存在两个问题。第一，DTC 的延迟控制的步长是有限的，也就是分辨率不足，这会产生类似量化阶梯的残余误差，称为 DQI（DTC quantization induced）杂散。第二，DTC 的转移函数不是理想的直线，有积分非线性（INL）。当小数 α 很接近 0 或 1 时，DTC 的跨度会非常小，INL 的影响相对突出，会产生强能量的*整数边界杂散*。这些杂散是 DTC 抵消方案特有的“残留指纹”。

=== 来源 4：寄生耦合自干扰
即便电路本身完美无缺，版图上参考时钟缓冲器的输出走线是 MHz 级的大摆幅数字信号，其边沿包含丰富的谐波，可能会通过衬底、电源、电磁耦合等方式侵入 VCO 的谐振腔或变容管，产生与输出相位同步的正弦扰动。这种扰动也是一个固定频率的杂散，频率等于 $f_( "ref" )$ 或其谐波，但落在偏移 $f_( "ref" )$ 的位置上。在小数分频模式下，输出频率往往不是参考频率的整数倍，这种自干扰产生的参考杂散可能恰好落在离载波很近的地方——注意这根杂散固定落在频偏 $f_( "ref" )$ 处（例如 40 MHz），不随 α 移动；它威胁的是邻道与带外阻塞指标，而 ΣΔ 翻转噪声经电源耦合进 VCO 时，才会在载波附近形成随调制谱分布的杂散群。这四个来源叠在一起，导致小数分频 PLL 的频谱干净程度远不如你的纸面推导。

这张地图我们记住了。接下来逐个放大看几个最要命的情况。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 9.2 整数边界为什么最毒

前面提到，当 α 很小或很接近 1 时，杂散频率 $f_( "spur" )= min ( alpha ,1- alpha )f_( "ref" )$ 会变成非常低的一个数值。比如 f_ref=40 MHz，α=0.0025，则 f_spur=100 kHz；α=0.05 时 f_spur=2 MHz。通常我们的 PLL 带宽选取在几百 kHz，以便过滤 ΣΔ 噪声又保证锁定速度。如果 f_spur 只有 100 kHz，而你的环路带宽是 300 kHz，那么这颗杂散正好落在带内，PLL 的闭环传递函数对它几乎无抑制作用，它会直接被打到输出频谱上，强度甚高。这就是所谓的“整数边界”效应：因为 α=0 或 1 意味着输出频率正好是参考频率的整数倍（例如 2400 MHz 是 40 MHz×60），整数边界本身（α=0 或 1）对应 $f_( "spur" ) -> 0$；刚离开边界一点点，$f_( "spur" )$ 虽不为零，却小到落入环路带宽内，闭环对它几乎无衰减——这正是它最毒的原因。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 9.1*]
设 f_ref=40 MHz，PLL 闭环带宽约为 300 kHz。比较两种情况：
（a）期望输出 f_out=2400.1 MHz，α=0.0025；
（b）f_out=2402 MHz，α=0.05。
求两种情况下产生的量化误差周期杂散频率 f_spur，并指出哪个情况更危险。

*解*
（a）α=0.0025，f_spur=0.0025×40 MHz=100 kHz。
（b）α=0.05，f_spur=0.05×40 MHz=2 MHz。
情况（a）的 100 kHz 杂散明显在 300 kHz 带宽内，衰减极小；而情况（b）的 2 MHz 杂散在带外，会被滤波器抑制。因此（a）的整数边界情况更毒。

这个简单的例子已经揭示了频点规划的重要性。如果设计者可以选择参考频率和输出频率的组合，应尽量让 $min ( alpha ,1- alpha )$ 大于 $f_( "BW" )\/f_( "ref" )$，即杂散频偏落在环路带宽之外，避开两个极端。在无线收发机中，通常 VCO 频率由标准决定，不一定能让 α 那么理想；那时的救命稻草就是后文会介绍的 DTC 抵消和双 PLL 级联架构。

]

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig26-integer-boundary.svg", width: 98%),
    caption: [整数边界：小数部分越靠近 0 或 1，分数杂散频偏越小、越钻进环路带宽]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 9.3 非线性折叠定量直觉

现在我们来看来源 2——非线性折叠。为了让直觉站住脚，我们做一个工程味很浓的简化模型。

假设某个电路有一个弱二次非线性，其输入输出关系为
$ y = x + epsilon.alt x^2 $
其中 $epsilon.alt$ 是一个很小的系数（单位为 V⁻¹ 量级，具体取决于工作点）。假设输入 x 包含两个高频正弦分量：$x = A_1 cos ( omega _1 t) + A_2 cos ( omega _2 t)$。输出 y 中的二次项会产生交叉乘积：
$ epsilon.alt (A_1 A_2) cos [( omega _1 - omega _2)t] + dots.c $
也就是说，两个高频信号的*差频*被非线性搬到了低频。在我们的 PLL 里，$omega _1$ 和 $omega _2$ 可以是 ΣΔ 噪声谱中的两个高频分量，它们的差值恰好落在 PLL 带宽内，带内就无处可逃了。很多杂散并不是单纯的某个频率，而是大量噪声分量任意差频后的“集体涌现”。但如果 ΣΔ 调制器存在极限环，那么 $x$ 就会含有较强的周期成分，折叠出来的杂散便会以离散谱线的形式出现，这就是极限环杂散。

非线性到底有多“强”呢？我们可以用 CP 失配举例。考虑电荷泵 Up 和 Down 电流不相等，比如 I_up 比 I_down 大 1%。这种情况下，PFD-CP 的等效传递函数会对净相位误差信号引入一个偏移，或者说，二次项系数 ε 与失配百分比直接相关。在实际电路中，失配引起的 ε 量级可以做如下估算。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 9.2*]
一个 2.4 GHz ΔΣ 小数分频 PLL，电荷泵 I_up = 100 μA，I_down = 99 μA（失配 1%）。PFD 的增益模型可以用死区修正过的线性区描述。假设 CP 线性区输出的电流 $I_( "out" )$ 与相位误差 $Delta phi$ 的关系可近似为
$ I_( "out" ) = I_( "cp" ) frac( Delta phi , 2 pi ) ( 1 + beta frac( Delta phi , 2 pi ) ) $
其中失配引起的二次系数 $beta$ 的数量级如何估计？

*解*
当 Up 和 Down 电流不等，平均电流的偏移可以写为：当相位误差为正（Up 作用大）和负（Down 作用大）时斜率不同，这导致整体的 $I_( "out" )( Delta phi )$ 是一个非奇对称函数，必然含有偶次非线性。简单估算：若失配为 1%，正负相位误差下的斜率不对称度约为 1%；把这种分段线性不对称粗略折算成二次项系数，$beta$ 的量级也在 0.01 左右（这是阶数估计，二次项实际幅度还取决于归一化相位摆幅的平方与具体非线性机理）。若 I_cp=100 μA，相位误差峰-峰值约 0.1·2π 量级（取决于 ΣΔ 量化范围），则二次非线性输出的误差电流在 μA 量级以下，被滤波后就能产生可观的杂散。

值得注意的是，已发表的文献中报道过一种提高 CP 线性度的技术：*动态电流匹配电荷泵 + gated-offset 线性化*，用于 2.4 GHz ΔΣ 小数分频 PLL。结果显示，参考杂散从 −44.18 dBc 改善到 −52.42 dBc（改善约 8.2 dB）。代价是增加的偏置电路引入了额外的电流噪声，底噪略有上升，设计者需要在参考杂散和底噪之间权衡。这个经典实例告诉我们，即使是 8 dB 的改善也来之不易，非线性折叠的顽劣可见一斑。

]

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 9.4 DTC 抵消与残差

来源 2 的非线性折叠可以通过 DTC 抵消量化误差来彻底避免吗？理论上可以。原理不复杂：我们预先根据 ΣΔ 调制器的输出序列计算出每个参考周期结束时累积的相位误差（通常以分数时钟周期为单位），然后用 DTC 给参考时钟边沿插入一个等量的延迟，使得分频反馈边沿和参考边沿在 PFD 输入处再次对齐，净相位差为零。这样一来，电荷泵几乎没有净电流脉冲，CP 的非线性就被“蒙住了眼睛”。

但在工程实现上，DTC 给自己的两道难题正是来源 3 的两个子问题。

=== DQI 杂散
DTC 是通过一串数字控制字来切换延迟单元的，控制字量化步长决定了它能抵消的最小相位差。如果量化步长太大（比如 5 ps），而实际需要的抵消量在 0 和 5 ps 之间时，DTC 只能取其近似值，就会留下一个周期性锯齿状的残余相位误差，频率依然等于 $f_( "spur" ) = min ( alpha , 1- alpha ) f_( "ref" )$，这就是 DQI 杂散。它与来源 1 的量化误差周期性异曲同工，只不过此时锯齿的振幅是 DTC 的量化步长。

=== INL 与整数边界杂散
DTC 的延迟-控制字关系不是理想的直线，有积分非线性（INL）。当小数部分 α 很小时，DTC 实际使用的延迟跨度也非常小，只用到转移曲线的一小段。假设这段局部曲线的斜率偏离理想值 0.05%，那么即使没有 DQI，也会产生一个残余误差，这个误差会被 CP 放大并产生整数边界杂散。这就是为什么很多前沿设计在整数边界附近分数杂散会突然恶化，即使 DTC 分辨率已经做得很高了。

*前沿实例*：在 65 nm CMOS 工艺中实现的一款 6.5–8 GHz 双小数分频级联 DPLL，采用 14-bit 分段 DTC 并辅以背景校准，将 DTC 的 INL 校准到 0.05% 水平。在整数模式下，该 PLL 的积分抖动仅为 154.4 fs（积分带宽未注明，NR），而在分数模式下分数杂散压制到 −52.79 dBc。这个结果展示了高分辨 DTC 加 INL 校准的威力，然而代价是额外的数字校准引擎功耗和面积。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig27-folding-dtc.svg", width: 98%),
    caption: [非线性折叠与 DTC 残差：整形到带外的量化噪声被折回带内并重建离散杂散]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 9.5 抑制工具箱与频点规划

搞清楚了四条来源，我们就可以有针对性地建立抑制工具箱。对照来源地图，给每条来源分配对应的工具，并实话实说其代价。

（1）*对来源 1（量化误差周期性）*
- *高阶 ΣΔ 噪声整形*：将低频量化噪声推高，但无法消灭极限环杂散，且对整数边界附近的 f_spur 无效——它本身就是低频的，整形起不了作用。
- *dither（抖动）*：在量化器输入端加入伪随机序列，打破周期性和极限环，使杂散能量弥散成噪声。代价：底层噪底抬高（shape 后带内噪底增加）。
- *频点规划*：尽量避免 α 接近 0 或 1，如迫不得已，换用 DTC 或级联结构。

（2）*对来源 2（非线性折叠）*
- *CP 线性化*：采用动态电流匹配、gated-offset、或者使用采样保持型的无死区 CP。代价：功耗、噪声、设计复杂度。
- *更高阶 ΣΔ 调制器*：降低量化噪声总功率，减少可被折叠的能量。但代价是调制器输出的位数变多（分频比序列的跨度变大），对 DTC 或分频器线性度要求更高。
- *dither*：减少极限环导致的强烈折叠杂散。
- *DTC 抵消（从根源上消除量化误差）*：如果 DTC 足够理想，可使电荷泵看到的净相位差极小，折叠自然瓦解。代价：DTC 自身消耗功耗，需要校准。

（3）*对来源 3（DTC 残差）*
- *提高 DTC 分辨率*：使用分段结构、游标 TDC 型 DTC 等，降低 DQI。代价：面积和功耗。
- *DTC 背景校准*：用 LMS 算法实时补偿 INL，能使 DTC INL 降到 0.05% 以下。代价：数字电路功耗、校准收敛时间。
- *双 PLL 级联*：第一级 PLL 输出一个粗调频率，第二级小数分频的 FCW 可以设置在远离整数边界的位置。两级的小数控制字（FCW）都选在远离整数的位置，乘积仍精确等于目标频率，从而同时满足输出频率和低杂散。代价：两颗 VCO、两颗环路滤波器，面积和功耗翻倍。

（4）*对来源 4（自干扰）*
- *版图隔离*：深 N 阱、保护环、差分 VCO 布局、远离数字缓冲器。
- *数字自干扰抵消*：在数字域估算耦合过来的已知频率分量的幅度和相位，然后在调制输入端用 DTC 或辅助 DAC 产生反相扰动抵消。设数字抵消后的残余幅度误差为 $A_k$（文献中以 $2 pi$ 周期相位为单位；小信号相位调制下单边带杂散与载波之比约为调制指数一半的平方），文献给出的残余杂散估算式为
$ P_( "spur" ) thin "[dBc]" approx 20 log _(10) ( frac(A_k, 2) ) $
#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 9.3*：若抵消后残余误差 Ak=0.01（即幅度误差为 1% 个 2π 相位），求残余杂散电平。]
*解*：$20 log _(10)(0.01\/2) = 20 log _(10)(0.005) approx -46 "dBc"$。
若目标杂散要压到 −60 dBc 以下，$A_k$ 必须降到 0.002 以下（由同一公式反解），可见自干扰抵消精度的苛刻。
- *频点规划*隔绝参考耦合：如果耦合是固定的 f_ref 频率，而输出频率不是参考整数倍，那么杂散可能离载波较远（偏移 f_ref），如果在系统指标容忍范围内，可暂不处理。但如果恰好落在接收频带内，就必须用上述方法抑制。

下表总结了各项工具的源头对应关系和代价：

]

#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*工具*], [*治疗来源*], [*典型代价*],
      [高阶 ΣΔ + dither], [1, 2], [量化噪声升高，极限环打碎不完全可能残留杂散],
      [CP 线性化], [2], [功耗、噪声增加，电路复杂度],
      [DTC 抵消+校准], [2 (并引入3)], [面积、功耗、数字校准开销],
      [分段高分辨 DTC + 背景校准], [3], [面积大，数字功耗高],
      [双 PLL 级联], [1, 2, 3], [双倍硬件，环路稳定性设计复杂],
      [数字自干扰抵消], [4], [精度难以达到，增益误差敏感],
      [频点规划], [1, 2, 3, 4], [频率合成灵活性受限],
    )
  )
]


这就像医生开药方，必须对症，但又不能把肝吃坏——你的面积、功耗、设计周期就是肝脏。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 9.6 误区纠偏

*误区一：“只要 ΣΔ 阶数足够高，分数杂散就能彻底消失。”*
真相是，高阶整形只能压低带内量化噪声，但 PFD/CP 的非线性会把高频噪声折回带内并聚集成杂散。整形越好，高频噪声越大，折叠可能更严重。如果不用线性化手段或 DTC 抵消，三阶调制器在某些频点产生的杂散可能比二阶还高。这解释了许多工程师的困惑：“为什么我改成了 MASH 1-1-1，杂散反而变多了？”

*误区二：“dither 是解决分数杂散毒瘤的万能药。”*
Dither 只能打碎由 ΣΔ 极限环产生的周期性结构，对于 CP 非线性折叠所产生的固定频率杂散几乎无能为力，因为非线性本身是确定性的。更糟的是，加入 dither 会提高底层噪底，可能恶化积分相位噪声。所以 dither 要谨慎注入，强度需仿真优化。

*误区三：“整数边界杂散只与来源 1 的量化误差有关。”*
其实 DTC 的 INL 也会在整数边界处产生强大的杂散，甚至可能比量化误差本身更强。所以 DTC 校准对整数边界的抑制效果极大，别以为加了 DTC 就一劳永逸——不去校准 INL，边界杂散照样教你做人。

*误区四（附加）：“只要我测量到的参考杂散很低，分数杂散就一定好。”*
参考杂散和分数杂散是两个不同的现象。参考杂散主要来自 PFD/CP 的周期开关瞬态耦合，分数杂散则是分频调制所致。两者频率位置不同，优化方法也不同，不能相互代表。很多设计在整数模式下参考杂散做到了 −70 dBc，一切换到小数模式就暴露出 −40 dBc 的分数杂散，原因正在于此。

=== 本章小结

分数杂散的四条来源：量化误差周期性（f_spur 位置由 α 决定）、非线性折叠（CP/DTC 非线性把高频量化噪声搬回带内）、DTC 抵消残差（DQI 和 INL 边界杂散）、寄生耦合自干扰。整数边界附近因 f_spur 落入环路带宽内而最为危险。非线性折叠可通过简单的二次模型理解差频产生。DTC 抵消在理想情况下可根除折叠，但自身会产生新杂散，需用校准和分段解决。抑制工具箱里每种药都有代价，设计就是不断权衡和频点规划的过程。

=== 练习

*题 1（直觉）*
一个 ΣΔ 小数分频 PLL，参考频率 f_ref=50 MHz，输出 2450.2 MHz，α=0.004。在不采用任何分数杂散抑制技术的情况下，试估算其整数边界杂散频率，并判断如果 PLL 带宽 500 kHz，该杂散是否构成威胁。

*题 2（数值）*
某设计者发现小数分频输出在偏移 200 kHz 处有一 −38 dBc 的杂散。他怀疑是来源 2 的折叠造成的。他给 CP 增加了 6 dB 的线性度改善（即二次非线性系数 ε 减半）。假设杂散幅度正比于 ε，试求改善后的杂散电平约为多少 dBc。

*题 3（数值）*
采用 DTC 抵消方案后，由于 DTC INL 未校准，在 α=0.001、f_ref=40 MHz 时产生 −42 dBc 的整数边界杂散。经背景校准后 INL 降低为原来的 1/5，问杂散改善多少 dB？新杂散大约是多少？

*题 4（排查）*
你在实验室测试一个小数分频 PLL，f_ref=40 MHz，输出 2400.4 MHz 时在偏移 400 kHz 处测到 −45 dBc 杂散；把输出改到 2404 MHz 后，该杂散移到偏移 4 MHz 处且幅度大降。同时偏移 40 MHz 处始终有一根 −65 dBc 的杂散不随信道变化。请分析两根杂散各可能来自哪条来源，应如何验证？

*题 5（综合）*
设计一个频率综合器，要求输出 2.4–2.5 GHz，步进 100 kHz，参考频率 32 MHz，积分相位噪声 \<0.5° rms，最差分数杂散 \<−55 dBc。现有工艺提供功耗约束，不能使用双环级联。请根据工具箱，提出初步方案，并说明你需要特别小心的风险点。

*答案要点*
题1：α=0.004→ f_spur=0.004×50 MHz=200 kHz，在500 kHz带宽内，威胁大。
题2：ε减半→杂散幅度减少为一半，对应 dBc 改善 20log10(0.5)≈−6 dB，新杂散约为 −44 dBc。
题3：INL 降低至 1/5→杂散电压幅度降为 1/5，改善 20log10(1/5)≈−14 dB，新杂散 −56 dBc。
题4：400 kHz 杂散随 α 移动（α=0.01→400 kHz，α=0.1→4 MHz），是分数杂散（来源 1/2/3 之一），扫 α 看频偏是否按 min(α,1-α)·f_ref 移动即可确认；40 MHz 处不随信道变化的是参考馈通/自干扰（来源 4）。进一步区分：关 ΣΔ 改简单累加器看是否增强（来源 1）、改 CP 偏置看幅度变化（来源 2）、关 DTC 校准看是否恶化（来源 3）。
题5：方案可选单环 3 阶 ΣΔ + DTC 抵消 + 背景校准 CP 线性化，频点规划使 α 避开 0/1 附近，重点防范 DTC INL 引起边界杂散和自干扰耦合。

本章的练习希望你亲手算一算，因为分数杂散的世界没有模拟器给你直观感受，公式背后的简单比例关系就是最好的导航仪。



#pagebreak()

#context [#metadata((id: "pll.adpll-architecture", vol: "pll", volume: "卷二 锁相环 PLL", chapter: "9.6 误区纠偏", pdf: "book/siliconpath-pll-book.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/pll.adpll-architecture")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[pll.adpll-architecture ↗]]]]
#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
草稿标注：本章为每日写作草稿，未经人工终审，不称定稿。
]


= 第十章 ADPLL 深挖：增益校准、延迟与过采样鉴相

*开篇问题：全数字 = 全精确？*

第五章把 ADPLL 拆成三块积木：TDC 把时间差变成数字码，DLF 用几个系数做滤波，DCO 把数字码变回频率。初学者很容易在这里产生一种安全感：DLF 的系数是二进制数，写多少就是多少，一位都不会飘——“全数字”嘛。

本章先把这份安全感戳破。系数确实不会飘，但环路行为并不由系数单独决定。回忆信号在环路里的旅程：相位误差先被 TDC 乘上 $K_( "TDC" )$（单位：码/秒，数值上就是 $1\/ Delta t_( "res" )$），再被 DLF 乘上系数 $alpha , rho$，最后被 DCO 乘上 $K_( "DCO" )$（Hz/码）变回频率。环路带宽正比于这条链上所有增益的乘积。系数是数字的，$K_( "TDC" )$ 和 $K_( "DCO" )$ 却是如假包换的模拟量：跟着工艺角、电压、温度（PVT）漂，跟着批次漂。于是出现第五章没讲的现象：同一颗芯片，冷机启动和热机运行的环路带宽能差百分之几十；同一批芯片，这颗和那颗也不一样。

“数字精确”只精确在系数那一层，物理增益仍要测、要校。本章围绕这句话深挖五件事：增益归一化与校准（10.1）；环路延迟给带宽画的天花板（10.2）；鉴相的三种活法（10.3）；两点调制与数字抵消（10.4）；边界扩张（10.6），中间用两个已发表设计（10.5）检验我们的直觉。

== 10.1 增益归一化：数字环路的物理软肋

*直觉先行。* 把环路想成每个参考周期纠正一次的数字伺服：参考沿到来，TDC 报出误差 $Delta t$ 秒，换算成 $K_( "TDC" ) Delta t$ 个码；DLF 比例支路给出 $alpha K_( "TDC" ) Delta t$ 个码的修正；DCO 把它变成 $K_( "DCO" ) dot alpha K_( "TDC" ) Delta t$ 的频率步进。要让这个修正“刚好”在一拍内追回合适的误差比例，$K_( "DCO" )K_( "TDC" )$ 必须与系数配套。一阶近似下（假设：比例支路主导，DLF 极点固定，无 gear-shifting 突变）：

$ f_( "BW" ) med prop med alpha thin K_( "TDC" ) thin K_( "DCO" ) thin T_( "ref" ) $

量纲核对：码/秒 × Hz/码 × 秒 = 1/秒，正是带宽的量纲；比例系数含 $2 pi$、分频比与环路结构细节）。

这条比例式的全部价值在推论：*任何一个物理增益漂多少，带宽就按同比例漂。*

*量级例（一阶近似）。* 设某小 DCO 标称 $K_( "DCO" )=100$ kHz/码（假设值，MHz 频段小 DCO 的典型量级），设计带宽 500 kHz。高温低压下 $K_( "DCO" )$ 漂到 130 kHz/码（+30%），系数一个没动，带宽约变为 $500 times 1.3=650$ kHz。带宽变宽听起来像好事？注意两件事：其一，10.2 将讲延迟造成的相位裕度损失与 $f_( "BW" )$ 成正比，带宽 +30%，延迟吃的裕度也 +30%；其二，带宽越宽，放进环内的 TDC/参考噪声越多、DCO 噪声压得越狠，整条噪声曲线随带宽重排。带宽漂移绝不是无害的标尺漂移。

*增益到底多大？* 例：$Delta t_( "res" )=10$ ps 的 TDC，$K_( "TDC" )=1\/ Delta t_( "res" )=10^(11)$ 码/秒。量级如此巨大，恰恰说明“码”不是物理单位——下游系数若直接对着“码”设计，换一颗芯片、换一个温度就全变了。所以校准之后要做*归一化*：把 TDC 输出除以估计增益 $K_( "TDC,est" )$，让下游所有系数处理的是以秒/弧度为单位的有效相位。

*校准怎么做。* 两条路：

- *前台校准*（开机做一次）：给 DCO 突加已知码步进 $Delta u$，计数器量出频率步进 $Delta f$，则 $K_( "DCO" )= Delta f\/ Delta u$。TDC 增益可用已知时间步进或统计直方图测斜率。简单快，但只代表开机那一点 PVT。
- *后台校准（LMS 思想）*：让校准跟着温度电压一直跑。核心直觉是*相关性*：拿实际送进 DCO 的控制量 $u[n]$ 与归一化后剩下的相位误差 $e[n]$ 做相关。若归一化增益取得正好，控制量已被“用干净”，残差与它不相关；若 $K_( "DCO,est" )$ 偏小、补偿不足，残差里就残留与 $u$ 同向的成分。按相关符号微调估计值：

$ K_( "DCO,est" )[n+1]=K_( "DCO,est" )[n]+ mu thin e[n] thin u[n], $

符号按上文 $e$ 与 $u$ 同向的定义；换误差符号定义则整体反号）。

$mu$ 越小越稳也越慢；相关归零即收敛。一句话：*数字精确是买来的，代价是先把模拟增益测准。*

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 10.2 环路延迟：带宽的天花板

*现象先行。* 你按连续时间公式把带宽设到几 MHz，仿真一跑（老实带上采样与流水线），环路在锁住与振荡之间发抖；带宽一降，立刻安分。差在哪儿？差在延迟。

数字环路里每一步都花时间：等参考采样窗口（最多一个周期）、TDC 转换、DLF 流水线计算、DCO 码更新对齐（含 ΣΔ 抖动序列）。从“参考沿”到“修正真正落到振荡器上”，总延迟记为 $T_d$。反馈系统里，延迟在频率 $f$ 处贡献相位滞后 $360 degree dot f dot T_d$，而在环路最敏感的带宽处，这份滞后直接从相位裕度里扣：

$ Delta "PM" med = med 360 degree dot f_( "BW" ) dot T_d . $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 10.1（手算）。* $f_( "ref" )=48$ MHz，$f_( "BW" )=2$ MHz，总延迟 $T_d=1.5$ 个参考周期（采样等待 + 转换 + 计算的合计，工程上现实）。求延迟吃掉的相位裕度。]

解：$T_( "ref" )=1\/48 thin "MHz" =20.83$ ns，故 $T_d=1.5 times 20.83=31.25$ ns。代入：

$ Delta "PM"=360 degree times 2 times 10^(6) times 31.25 times 10^(-9)=360 degree times 0.0625=22.5 degree . $

在带宽处，延迟一项就吃掉 22.5°。典型设计总裕度预算约 45°–60°（还要分给 DLF 零极点），延迟一项已花掉近半。□

*为什么带宽不能无限制逼近 $f_( "ref" )$？* 三层理由。第一，采样系统一拍只纠一次：两次更新之间环路实质开环，输出相位由 DCO 自由漂，带宽再高也纠不过来。第二，看延迟公式：若 $f_( "BW" )=f_( "ref" )$，一拍延迟就贡献 $360 degree times f_( "ref" ) times T_( "ref" )=360 degree$，仅延迟一项裕度即被扣光。第三，带宽越宽，参考噪声与量化噪声直通带内越多（第五章分母逻辑的另一面）。三条合起来，工程上有一条经验规则：*$f_( "BW" )$ 取 $f_( "ref" )\/10$ 以下量级才稳妥，延迟超过一两个周期还要再压。* 注意这是经验规则，不是定理——它是三条物理约束加裕度分配习惯的粗略总结。

图 28 把 $Delta "PM"$–$f_( "BW" )$ 的直线关系画出来：带宽每上推一步，延迟的“账单”线性上涨，直到裕度花光。

]

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig28-latency-pm.svg", width: 98%),
    caption: [环路延迟吃掉相位裕度：延迟固定时带宽越宽损失越大（f_ref=48 MHz）]
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 10.3 鉴相的三种活法

第五章默认鉴相就是 TDC。其实“把两个沿的时间差变成数字”至少有三条路线，脾气各不相同。

*(a) 延迟链 TDC：造尺子量时间。* 让信号穿过一串门，看它停在哪一格。分辨率受门延迟限制——典型工艺单门延迟约 10–20 ps 量级（量级假设，随工艺缩改进步），vernier/多相技巧能再细，但匹配成了新瓶颈。更要紧的是非线性：各级延迟不均 → INL；当这种非线性是周期性的，杂散会被“折叠”进带内——与第九章 DTC 残差同源，此处不展开。

*(b) 参考波形采样：借波形。* 换个思路：不造尺子，把时间差“印”在现成波形上。参考支路不再是方波，而是正弦；DCO 沿到达时对这条正弦采样。采样点若在过零点附近，正弦近似线性，时间差变成电压差：

$ Delta V med approx med A thin omega _( "ref" ) thin Delta t, wide omega _( "ref" )=2 pi f_( "ref" ), $

再用 SAR ADC 数字化。分辨率由 ADC 与噪声决定，不受门延迟束缚。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.5em)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) *例题 10.2（手算）。* $A=0.4$ V，$f_( "ref" )=48$ MHz，$Delta t=10$ ps。求电压差。]

解：$omega _( "ref" )=2 pi times 48 times 10^6=3.02 times 10^8$ rad/s，

$ Delta V=0.4 times 3.02 times 10^(8) times 10 times 10^(-12) approx 1.21 thin "mV" . $

顺带查线性假设：相位角 $x= omega _( "ref" ) Delta t=3.02 times 10^(-3)$ rad ≪ 1，$sin x approx x$ 的相对误差约 $x^2\/6 approx 1.5 times 10^(-6)$，可忽略。□

这条路线的第二个好处是*过采样*：鉴相速率不是每参考周期一次而是 4 次（有效速率 48→192 MHz）。第五章 TDC 量化噪声密度的分母里带鉴相速率（$1\/12 f$ 的形式）：速率×4，带内量化噪声底 ÷4，即

$ 10 log _(10)4=6.02 "dB" . $

这是*模型估算*，前提要说清：量化噪声近似白噪、每个样本分辨率不因提速变差、后级抽取不另加噪声。若 ADC 提速后自身噪声变差，或噪声本由 DCO 主导，收益打折。

*(c) bang-bang 鉴相：只看符号。* 最省的做法：不报数字，只报符号——超前或滞后，一位输出。几乎不耗功耗、能跑到极高频率（CDR 里常见），但输出对误差是硬阶跃，环路高度非线性。好在“小信号”下有个漂亮的等效：设真实误差 $delta$，比较瞬间带高斯抖动 $n tilde.op N(0, sigma _t^2)$，则输出均值

$ y_( "avg" )( delta )=2 Phi ( frac( delta , sigma _t) )-1= "erf" ( frac( delta , sqrt(2) thin sigma _t) ), $

其中 $Phi$ 是正态累积分布，erf 是它的近亲。直觉：抖动像“判断时手在抖”，抖得越厉害，对微小误差越不敏感——硬阶跃被磨成了斜坡。零点斜率即小信号等效增益：

$ K_( "bb" )= frac( sqrt(2\/ pi ) , sigma _t) approx frac(0.798, sigma _t) . $

代入 $sigma _t=5$ ps：$K_( "bb" )=0.798\/5 approx 0.160 "/ps"$——输入平均 1 ps 的偏移，输出均值只动 0.16 位。

关键在分母：*增益由抖动决定*。抖动变大 → 增益变小 → 等效带宽自动变窄：环路把噪声“吃”进自己的动力学，带宽随条件自适应漂移；加之增益随误差增大而下降的软非线性，某些条件下还会出现第五章那种极限环——输出在两个纠正方向间来回摆出固定周期的纹波。

图 29 汇总两件事：左，过采样倍数与带内量化噪声底下移的关系（模型估算，白噪假设）；右，bang-bang 等效增益随 $sigma _t$ 增大而减小。

]

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig29-oversample-bb.svg", width: 98%),
    caption: [过采样压低带内量化噪声底与 bang-bang 鉴相增益随抖动减小]
  )
]


#block(above: 1.75em, below: 1.75em, width: 100%, breakable: true)[
  #figure(
    table(
      columns: (auto, auto, auto, auto),
      inset: (x: 9pt, y: 7pt),
      stroke: 0.5pt + rgb("#e2e8f0"),
      fill: (_, y) => if y == 0 { rgb("#f8fafc") } else { white },
      [*活法*], [*分辨率来源*], [*强项*], [*弱点*],
      [延迟链 TDC], [门延迟/匹配], [直接直观], [INL、折叠杂散、面积功耗],
      [参考波形采样], [ADC + 参考斜率], [免门延迟限制、可过采样], [需干净正弦、ADC 功耗],
      [bang-bang], [1 位符号], [极简极快], [增益随抖动漂、易极限环],
    )
  )
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 10.4 两点调制与数字抵消

*问题。* 无线发射常要载波携带相位调制（如 GFSK）。从 DLF 输入端注入调制，它经 DLF 到 DCO——DLF 对调制呈*低通*，数据一宽就跟不上。直接从 DCO 注入呢？负反馈把低频分量当误差“纠掉”，只剩高频通过——*高通*。任一单点只覆盖半边频谱。

*两点方案。* 两路同注：低通路 $G_( "LP" )(f)$ 加高通路 $G_( "HP" )(f)$。环路互补性保证理想时 $G_( "LP" )+G_( "HP" )=1$，合成*全通*，调制从直流到高频全保真。但“1”的前提是两路增益严格匹配。设直达路增益偏了 $epsilon.alt$：

$ H(f)=G_( "LP" )(f)+(1+ epsilon.alt ) thin G_( "HP" )(f)=1+ epsilon.alt thin G_( "HP" )(f), $

频响误差 $|H-1|=| epsilon.alt | thin |G_( "HP" )|$；无峰化、$|G_( "HP" )| <= 1$ 时才有 $|H-1| <= | epsilon.alt |$，高频段（$G_( "HP" ) -> 1$）最坏。量级例（假设）：$epsilon.alt =5%$ → 最坏 5% 单向幅度偏差，即 $20 log _(10)1.05 approx 0.42$ dB（若指 $plus.minus 5%$ 峰峰纹波则约 0.89 dB）——对高阶调制的 EVM 不可忽略。匹配靠什么？靠 10.1：先把 $K_( "DCO" )$ 归一化测准，再用同一套 LMS 思想微调两路增益比。

*数字抵消：把串音学出来减掉。* DCO 的开关电容动作、片上数字翻转，会经电源/衬底耦合回振荡器，在频谱上打出与 $f_( "ref" )$ 及分数栅格相关的杂散与拉扯。数字域对策：保留一个已知扰动源（如 ΣΔ 抖动序列），在相位误差里观察它的“回声”，用 LMS 自适应出耦合路径的数字模型，再在 DCO 输入端反相注入抵掉回声。这是多来源共识的方向，但代价要说清三条：*校准收敛要时间*（耦合路径温漂时还需持续跟踪）；*额外数字功耗*（相关器与滤波器常开）；*模型失配*——真实耦合路径带非线性与时变性，模型对不上就留残渣，抵消过头反而抬噪声底。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 10.5 前沿实例与 FoM 复算

比较振荡器/合成器有个常用尺子——抖动品质因数：

$ "FoM" _j=10 log _(10)[( frac( sigma _t, 1 thin s ) )^(2) times frac(P, 1 thin "mW" ) ], $

越负越好：抖动减半贡献 −6 dB，功耗减半贡献 −3 dB，可跨频段、跨功耗横比。用法提醒：不同论文口径可能有出入，看到 FoM 先用原文自给的 jitter 与功耗验一遍。

*前沿实例 1（单篇结果，条件如下）。* Du 等（JSSC 2021）：参考波形过采样（ROS）分数 ADPLL，28 nm LP CMOS，输出 2.0–2.3 GHz，48 MHz 参考 4× 过采样（正是 10.3(b) 路线）；rms jitter 414 fs（积分带 NR），功耗 1.15 mW，分数模式 FoM −247 dB；70 MHz 频步 3 µs 内建立。*复算*：$sigma _t=414$ fs $=4.14 times 10^(-13)$ s；$(4.14 times 10^(-13))^2=1.71 times 10^(-25)$；乘 1.15 得 $1.97 times 10^(-25)$；$log _(10)(1.97 times 10^(-25))=0.294-25=-24.71$；×10 → *−247.0 dB*，与自报一致（尾数差异来自取整）。

*前沿实例 2（单篇结果，条件如下）。* Tao 等（JSSC 2025）：电荷域分数 ADPLL，22 nm CMOS。整数模式：24 GHz、rms jitter 96 fs、参考杂散 −60 dBc；分数模式：约 24.5 GHz、167.8 fs、最差带内杂散 −47.8 dBc；面积 0.08 mm²（两处 jitter 积分带均 NR）。*点评*：同一颗芯片从整数切到分数，抖动从 96 fs 到 167.8 fs（约 +4.8 dB），整数模式参考杂散 −60 dBc、分数模式最差带内杂散 −47.8 dBc——抖动与杂散*同时*变差，与第九章“分数杂散四来源”互相印证：分数运转引入的周期性量化误差既抬噪声底也打杂散，不是免费的。

*教程锚点。* 想系统补课，可看 Chen（IEEE Solid-State Circuits Magazine，2021）、Ho & Chen（IEEE Microwave Magazine，2019）的教程，以及 Zhang、Xu & Okada 的 2024 年综述；书目见章末。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 10.6 边界扩张：这套玩法能推到多远

*全可综合 DPLL。* 连 TDC 都用标准单元拼（可综合反相器链），整个 PLL 走纯数字流程：自动布局布线、随工艺移植、与 SoC 一起签收。代价直白：可综合延迟链的失配与 PVT 散布比定制电路差得多——设计重心从“把电路画好”转移到“把校准做狠”，10.1 的后台校准从加分项变成生存条件。

*32 kHz 参考 + 过采样。* 一个省晶振的想象：只留手表晶振（32 kHz），GHz 载波全靠片上 DCO。代价先看倍频比：$2.4 thin "GHz" \/32 thin "kHz" =75 thin 000$，参考噪声经倍频抬升 $20 log _(10)(75 thin 000) approx 97.5$ dB，除非参考源相位噪声极低，否则压不过 DCO。更硬的限制是*控制更新率*：不做过采样时每 31.25 µs 才一次纠正机会；即便 4× 过采样把更新率提到 128 kHz（周期 7.8125 µs），按 10.2 的经验规则带宽仍只能做到 kHz 量级，建立毫秒级起步；分数杂散密排在 32 kHz 栅格上，难以滤除。过采样能缓解分辨率与更新率，但倍数有限，撼不动低参考本身的天花板——适合低速物联网，不是万能省晶振方案。

*gear-shifting 的两副面孔。* 第五章讲过 α/ρ 切换概念，这里补工程细节：建立期把 α 取大（带宽放大几十倍），几百个周期拉平大频差；锁定后切小 α 压噪声。切换要点：α 与 ρ *同乘同一因子*——DLF 零点位置 $rho \/ alpha$ 不动，只动带宽，阻尼不突变；且要等相位误差足够小时换挡，否则系数跳变会在输出频率上打出可见台阶。快建立与稳态噪声是同一组系数的两副面孔，gear-shifting 就是让芯片按时戴不同的面孔。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 误区纠偏

*误区一：「系数是 32 位定点数，环路增益就 32 位地精确。」* 带宽正比于 $alpha K_( "TDC" )K_( "DCO" )$，后两者是漂的模拟量。全数字只覆盖公式的抽象层，代入的物理增益照样要测、要校（10.1）。

*误区二：「bang-bang 鉴相增益是常数。」* $K_( "bb" )=0.798\/ sigma _t$，分母是抖动。抖动一动增益就动，带宽跟着漂，噪声通过增益反过来塑造环路动力学——bang-bang 环要按“自适应系统”分析，不能当定增益模块搬公式。

*误区三：「带宽越宽，抖动一定越小。」* 宽带宽压得住 DCO 噪声，却放进更多参考/量化噪声，还加重延迟的裕度损失。积分抖动随带宽是有谷底的曲线，最优带宽在两股噪声交接点附近，不是越大越好。

*误区四：「过采样 4× 就白捡 6 dB。」* 6.02 dB 是白噪模型估算，前提是量化噪声主导、提速后每样本分辨率不降；否则收益打折甚至归零（10.3(b)、练习 5）。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 本章小结

- ADPLL 的“数字精确”只精确在系数：$K_( "TDC" ),K_( "DCO" )$ 随 PVT 漂，带宽按比例漂（$K_( "DCO" )$ +30% → 带宽约 +30%，一阶近似）；增益要前台或后台（LMS，相关性归零）校准并归一化。
- 总延迟 $T_d$ 吃裕度 $Delta "PM"=360 degree f_( "BW" )T_d$（48 MHz 参考、2 MHz 带宽、1.5 周期 → 22.5°）；带宽宜在 $f_( "ref" )\/10$ 以下量级（经验规则非定理）。
- 鉴相三条路：延迟链 TDC（INL/折叠）；参考波形采样（$Delta V approx A omega _( "ref" ) Delta t$，4× 过采样带内噪声底约 −6 dB，模型估算）；bang-bang（$K_( "bb" )=0.798\/ sigma _t$，增益随抖动漂，可极限环）。
- 两点调制 = 低通 + 高通拼全通；失配 $epsilon.alt$ 留下 $| epsilon.alt | thin |G_( "HP" )|$ 的频响误差，匹配靠增益归一化。数字抵消用 LMS 学耦合路径反相注入，代价：收敛、功耗、模型失配。
- 边界：全可综合把复杂性从版图转给校准；32 kHz 参考受 75 000 倍频比与更新率限制；gear-shifting 用 α、ρ 同乘因子在快建立与低噪声间换挡。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 练习（附答案要点）

*练习 1（数值）* 某环路 $f_( "ref" )=40$ MHz，$f_( "BW" )=1$ MHz，总延迟 $T_d=2$ 个参考周期。延迟吃掉多少相位裕度？带宽提到 2 MHz 又如何？

*练习 2（数值）* 参考波形采样鉴相：$A=0.5$ V，$f_( "ref" )=40$ MHz，$Delta t=20$ ps。输出电压差多大？线性假设还成立吗？

*练习 3（数值）* bang-bang 鉴相器处时序抖动 $sigma _t=10$ ps。小信号等效增益多少？抖动恶化到 40 ps，增益变为原来的几分之几？环路带宽会怎样？

*练习 4（排查）*某 ADPLL 实测环路带宽比设计值宽约 30%，同时带内相位噪声底明显抬高。请给出至少两个可能的根源（如鉴相/环路增益未随工作点归一化、bang-bang 时序抖动或参考噪声变化等），并说明对应的定位与验证方法。

*练习 5（综合）*参考频率 $f_( "ref" ) = 48 "MHz"$，目标环路带宽 $f_( "BW" ) = 2 "MHz"$，环路总延迟 $T_d = 1.5$ 个参考周期。请判断延迟带来的相位裕度风险，并给出至少两种改进手段及其主要代价（如面积、功耗、锁定时间或噪声折中）。

=== 答案要点

- *练习1：* 参考周期 $T_( "ref" ) = 1\/40 "MHz" = 25 "ns"$，延迟 $T_d = 50 "ns"$。由 $Delta phi approx 360 degree dot f_( "BW" ) dot T_d$ 可得：$f_( "BW" ) = 1 "MHz"$ 时吃掉约 *$18 degree$* 相位裕度；提升至 $2 "MHz"$ 时吃掉约 *$36 degree$* 相位裕度，易导致裕度不足或 peaking 恶化。
- *练习2：* 角频率 $omega _( "ref" ) = 2 pi times 40 "MHz"$。相位步进 $omega _( "ref" ) Delta t = 2 pi times 40 times 10^6 times 20 times 10^(-12) approx 0.00503 "rad"$（约 *$0.005 "rad"$*）；过零点附近正弦采样电压差 $Delta V approx A omega _( "ref" ) Delta t approx 0.5 "V" times 0.00503 approx$ *2.51 mV*。因 $omega _( "ref" ) Delta t << 1 "rad"$，相对误差约 $( omega _( "ref" ) Delta t)^2\/6 approx 4.2 times 10^(-6)$，*线性假设成立*。
- *练习3：* 在常见归一化定义（如输出 $plus.minus 1$、高斯抖动下 $K_( "BBPD" ) = sqrt(2\/ pi ) \/ sigma _t$）中，$sigma _t = 10 "ps"$ 时小信号增益约为 *$0.080\/ "ps"$*。当 $sigma _t$ 恶化至 $40 "ps"$（扩大 4 倍）时，增益变为原来的 *$1\/4$*；在一阶环路近似下，环路带宽随开环增益同比例缩放，量级约为原来的 *$1\/4$*（实际受比例-积分支路与零极点位置影响会略有偏差）。
- *练习4：*
- *根源一（增益偏大 / 未归一化）：* DCO 增益（$K_( "DCO" )$）、TDC/BBPD 增益或数字环路滤波器比例系数偏高，导致开环增益高于设计值、带宽偏宽，并将量化/抖动噪声更多推入带内。*定位：* 扫频或闭环阶跃响应测实际带宽与 peaking，核对实测 $K_( "DCO" )$ 与环路增益字配置，关闭或固定增益校准环路对比测试。
- *根源二（时序抖动/参考或电源噪声恶化）：* BBPD 处等效抖动减小会使小信号增益上升（拉宽带宽），或参考/电源/衬底噪声抬升直接抬高带内噪底。*定位：* 分别观测参考时钟、供电轨与数字开关活动变化时的带内相噪与锁定行为，对比不同工作点或校准状态下的噪声斜率。
- *练习5：* $T_d = 1.5\/48 "MHz" approx 31.25 "ns"$；在 $f_( "BW" ) = 2 "MHz"$ 下，纯延迟附加相移 $Delta phi = 360 degree times 2 times 10^6 times 31.25 times 10^(-9) = 22.5 degree$。若原设计相位裕度仅约 $45 degree "--" 60 degree$，叠加后*相位裕度风险较高*，易出现振铃或稳定性余量不足。
- *改进手段一（降低环路延迟 / 流水线重定时）：* 精简 TDC/数字滤波器关键路径与同步级数，或采用并行/低延迟架构缩短 $T_d$。*代价：* 关键时序收敛难度上升，可能需要更高时钟频率或额外寄存器/逻辑功耗与面积。
- *改进手段二（适度下调环路带宽或增加超前补偿/零点调节）：* 略降 $f_( "BW" )$ 以减小 $2 pi f_( "BW" ) T_d$，或在环路滤波器中增加相位超前/零点调整以抵消部分相移。*代价：* 带宽降低会使 DCO 噪声被环路抑制的频段变窄、积分抖动贡献增大，并延长锁定时间；增加补偿网络会引入额外面积、设计复杂度与噪声折中。

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 本章锚点文献

- Chen, Trends and New Opportunities in Digital Phase-Locked Loop Design, IEEE Solid-State Circuits Magazine, 2021
- Ho & Chen, Smoothing the Way for Digital Phase-Locked Loops, IEEE Microwave Magazine, 2019
- Zhang, Xu & Okada, Digital Phase-Locked Loops: Exploring Different Boundaries, 2024
- Du et al., A Reference-Waveform Oversampling Technique in a Fractional-N ADPLL, IEEE JSSC, 2021
- Tao et al., A Charge-Domain Fractional-N ADPLL Based on Charge-Steering Sampling, IEEE JSSC, 2025
#context [#metadata((vol: "pll", pages: counter(page).final().first(), pdf: "book/siliconpath-pll-book.pdf", volume: "卷二 锁相环 PLL")) <sp-vol-meta>]
