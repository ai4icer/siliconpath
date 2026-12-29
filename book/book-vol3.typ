#set page(
  paper: "a4",
  margin: (x: 2.75cm, top: 2.65cm, bottom: 2.65cm),
  header-ascent: 34%,
  footer-descent: 34%,
  header: context {
    if counter(page).get().first() > 2 [
      #set text(size: 8.5pt, fill: rgb("#78716c"))
      SiliconPath 教材 · 卷三 数据转换器
      #h(1fr)
      从采样定理到 SAR、流水线与噪声整形架构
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
    #text(size: 10pt, fill: rgb("#c2410c"), weight: "bold", tracking: 0.8pt)[SILICONPATH TEXTBOOK · VOLUME III]
  ]
  #v(0.9cm)
  #text(size: 27pt, weight: "bold", fill: rgb("#0f172a"))[数据转换器 ADC / DAC]
  #v(0.65cm)
  #text(size: 13.5pt, fill: rgb("#57534e"))[从采样定理到 SAR、流水线与噪声整形架构 · 全 4 章]
  #v(1.4cm)
  #line(length: 36%, stroke: 1pt + rgb("#c2410c"))
  #v(0.9cm)
  #text(size: 10.5pt, fill: rgb("#78716c"))[问题驱动 · 物理直觉 · 慢镜头推导 · 例题精讲 · 梯度练习]
]
#pagebreak()
#outline(title: [目录], depth: 2, indent: 1.2em)
#pagebreak()
= 第 1 章 从连续世界到数字码字：采样、量化、频谱指标与采样保持


#context [#metadata((id: "adc.landscape", vol: "vol3", volume: "卷三 数据转换器", chapter: "第 1 章 从连续世界到数字码字：采样、量化、频谱指标与采样保持", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "adc.what-is-an-adc", vol: "vol3", volume: "卷三 数据转换器", chapter: "第 1 章 从连续世界到数字码字：采样、量化、频谱指标与采样保持", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.landscape")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.landscape ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/adc.what-is-an-adc")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.what-is-an-adc ↗]]]]
自然界的一切物理信号——声波震动麦克风膜片激起的毫伏电压、激光雷达回波在光电二极管上打出的纳秒脉冲、无线电天线捕捉到的电磁波——在时间和幅度上都是*连续无限可分*的。然而现代芯片里算力最强大、抗干扰最顽强、能随摩尔定律不断缩小的数字信号处理器（DSP）与神经网络加速器，却只认得离散的 0 和 1。

横跨在连续模拟物理世界与离散数字算力世界之间的唯一咽喉桥梁，就是*模数转换器（Analog-to-Digital Converter, ADC）*。无论架构演变得多么眼花缭乱，任何一颗 ADC 在物理本质上都在做且只做两步不可逆的“翻译”：
1. *在横轴（时间轴）上切片——采样（Sampling）*：每隔固定周期 $T_s = 1\/f_s$ 按一次快门，把连续流动的波形 $x(t)$ 定格成一串离散时刻的电压序列 $x[n] = x(n T_s)$；
2. *在纵轴（幅度轴）上归格——量化（Quantization）*：拿一把刻着 $2^N$ 格刻度的满量程尺子 $V_( "FS" )$，把连续电压按“四舍五入”归入最近的整数刻度，输出 $N$ 位二进制码字（最小一格刻度即最低有效位 $"LSB" equiv Delta = frac(V_( "FS" ), 2^N)$）。

这两步看似像拍电影和量身高一样直白，却各自埋伏着一道一旦踩中就神仙难救的物理铁律：*采样快门按慢了，高频信号会伪装成假低频（混叠 Aliasing）；尺子刻度不够细，四舍五入的残差会铺成一片永远洗不掉的底噪（量化噪声）*。本章我们就把这两道铁律连同前端采样保持开关的电路物理一步步拆透。


== 1.1 采样定理与混叠：为什么电影里的马车轮子会倒着转？
#context [#metadata((id: "adc.sampling-quantization", vol: "vol3", volume: "卷三 数据转换器", chapter: "1.1 采样定理与混叠：为什么电影里的马车轮子会倒着转？", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.sampling-quantization")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.sampling-quantization ↗]]]]

先观察一个日常现象：电影摄像机每秒拍摄 $24$ 帧画面（$f_s = 24 "Hz"$）。当马车加速疾驰，车轮辐条每秒恰好转过 $22$ 格时，你在银幕上看到的车轮不仅没有飞速正转，反而在以每秒 $2$ 格的慢速度*诡异倒转*！如果辐条每秒恰好转过 $24$ 格，车轮甚至会在画面里*彻底静止*！

电路里的采样开关就是这台摄像机。假设采样率为 $f_s = 50 "MS/s"$（每 $20 "ns"$ 采一个点），你送入一个频率超出半采样率的 $f_( "in" ) = 62 "MHz"$ 纯正弦波 $cos (2 pi dot 62 "MHz" dot t)$。看看离散采样点 $t = n \/ f_s$ 上实际抓到的数值：

$ x[n] = cos (2 pi frac(62, 50) n) = cos (2 pi n + 2 pi frac(12, 50) n) = cos (2 pi frac(12 "MHz" , 50 "MS/s" ) n) $

由于余弦函数每转一整圈 $2 pi n$ 完全重合，在离散采样点上，*$62 "MHz"$ 的高频信号与 $12 "MHz"$ 的低频信号产出的每一个数字样本分毫不差*！这就是*混叠（Aliasing）*。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_1-nyquist-aliasing.svg", width: 98%),
    caption: [采样定理、频谱周期延拓、欠采样混叠折叠与量化误差均匀分布]
  )
]


从图 1(a) 的频域视角看，时域乘以周期冲激串（每隔 $T_s$ 采一点），严格等价于*把原始模拟频谱在频率轴上每隔 $f_s$ 无限复制粘贴一份*（中心分别落在 $0, plus.minus f_s, plus.minus 2 f_s, dots$）。只要输入信号最高频率满足*奈奎斯特采样准则*：

$ f_( max ) < frac(f_s, 2) equiv f_( "Nyquist" ) $

各份复制频谱之间就井水不犯河水；一旦有任何高频干扰或噪声越过 $f_s\/2$ 这堵奈奎斯特墙，镜像频谱的尾巴就会像折扇一样按 $|f_( "in" ) - k f_s|$ 折叠进 $[0, f_s\/2]$ 第一奈奎斯特基带内。

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *高频干扰混叠进来了不要紧，我在 ADC 后面接一个 128 阶超陡数字 FIR 低通滤波器把它滤掉不就行了？*]

*一丁点用都没有！* 一旦在采样开关闭合的瞬间发生了混叠，$62 "MHz"$ 干扰在数字域里*已经变成了真正的 $12 "MHz"$ 数据*，跟原本就在 $12 "MHz"$ 的有用信号长着同一张身份证，后端算力再强也绝无可能把两者拆开。唯一解法是在*模拟采样开关之前*先放一只连续时间模拟*抗混叠滤波器（Anti-Aliasing Filter, AAF）*，在进门前就把高于 $f_s\/2$ 的成分提前砍死！
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.2 量化噪声与黄金公式 $"SQNR" = 6.02 N + 1.76 "dB"$ 从哪来？

采样关过了，轮到纵轴量化。把满量程峰峰值 $V_( "FS" )$ 均分成 $2^N$ 个台阶，每个台阶宽 $Delta = V_( "FS" ) \/ 2^N$。只要输入信号足够活跃、跨越多个量化台阶，每次四舍五入留下的残余误差 $e = V_( "quant" ) - V_( "in" )$ 就会均匀散落在 $[- Delta \/2, + Delta \/2]$ 区间内，如图 1(b) 所示。

几乎每本芯片数据手册都会直接引用“每多 1 bit 信噪比提高 $6.02 "dB"$，理想上限 $6.02 N + 1.76 "dB"$”。很多同学背了三年也不知道 $1.76$ 是怎么蹦出来的，甚至在输入方波或非满幅正弦波时乱套公式栽跟头。我们用四步初等微积分把它彻底算穿！

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *亲手推出 $Delta ^2\/12$ 与 $6.02 N + 1.76 "dB"$ 的每一个常数*]

1. *算量化误差平均功率（方差 $sigma _q^2$）*：误差 $e$ 在 $[- Delta \/2, + Delta \/2]$ 上均匀分布，总面积为 $1$，所以概率密度高度恒为 $p(e) = 1\/ Delta$。求均方功率只需对 $e^2$ 做最简单的幂函数定积分：
   $ sigma _q^2 = integral _(- Delta \/2)^(+ Delta \/2) e^2 dot frac(1, Delta ) thin d e = frac(1, Delta ) [ frac(e^3, 3) ]_(- Delta \/2)^(+ Delta \/2) = frac(1, 3 Delta ) ( frac( Delta ^3, 8) - (- frac( Delta ^3, 8) )) = frac( Delta ^2, 12) $
   看！分母里的 *$12$* 就是 $3 times 8 div 2$ 这么自然地长出来的！对应的均方根量化噪声电压为 $v_(q, "rms" ) = Delta \/ sqrt(12) approx 0.289 thin "LSB"$。
2. *算满量程正弦波的平均信号功率 $P_( "sig" )$*：注意前提——*必须是刚好顶满 $V_( "FS" ) = 2^N Delta$ 峰峰值的纯正弦波*！其峰值振幅为 $A = frac(V_( "FS" ), 2) = frac(2^N Delta , 2) = 2^(N-1) Delta$，正弦波有效值等于峰值除以 $sqrt(2)$，故平均功率为：
   $ P_( "sig" ) = ( frac(A, sqrt(2) ) )^2 = frac(A^2, 2) = frac((2^N Delta )^2, 8) = frac(2^(2 N) Delta ^2, 8) $
3. *求功率之比*：信号功率除以量化噪声功率，$Delta ^2$ 完美约消：
   $ frac(P_( "sig" ), sigma _q^2) = frac(2^(2 N) Delta ^2 \/ 8, Delta ^2 \/ 12) = frac(12, 8) dot 2^(2 N) = 1.5 times 2^(2 N) $
4. *取 $10 log _(10)( dot )$ 换算成分贝（dB）*：
   $ "SQNR" _( "dB" ) = 10 log _(10)(1.5 times 2^(2 N)) = 20 N log _(10)(2) + 10 log _(10)(1.5) = bold(6.0206 thin N + 1.7609 "dB") $
- *假设边界自检*：看清第 2 步！*$1.76 "dB"$ 完全来自满幅正弦波的波峰因数（$10 log _(10)(12\/8)$）*！如果你输入的是峰均比高达 $10 "dB"$ 的 5G OFDM 调制波（为了不削顶，平均功率必须从满量程回退 $10 "dB"$），你的实际最高 SQNR 就会当场变成 $6.02 N + 1.76 - 10 "dB"$！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.3 动态频谱体检：SNR、THD、SFDR、SNDR 与诚实标尺 ENOB
#context [#metadata((id: "adc.snr-enob-metrics", vol: "vol3", volume: "卷三 数据转换器", chapter: "1.3 动态频谱体检：SNR、THD、SFDR、SNDR 与诚实标尺 ENOB", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.snr-enob-metrics")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.snr-enob-metrics ↗]]]]

真实流片回来的 12-bit ADC，面板引脚确实吐出 12 根 0/1 数据线，但后两三位往往只是随机乱跳的热噪声或被非线性扭曲的废码。工业界通过输入单频纯净正弦波、采集相干 FFT 频谱（如图 2），用五把手术刀精准解剖一颗 ADC 的真实健康度：

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_2-fft-snr-enob.svg", width: 98%),
    caption: [相干采样 FFT 频谱拆解：基波、谐波失真（THD）、无杂散动态范围（SFDR）与噪底]
  )
]


1. *信噪比（SNR）*：基波信号功率除以*纯随机噪声总功率*（故意把前 $2 tilde.op 5$ 次谐波谱线挖掉不算）。它专门揪出*前端 $k T\/C$ 热噪声、运放噪声与采样时钟抖动*。
2. *总谐波失真（THD）*：前若干次谐波（$2 f_( "in" ), 3 f_( "in" ), dots$）功率之和与基波功率之比。它专门揪出*输入采样开关非线性、放大器大信号摆幅压缩与电容电压系数*。
3. *无杂散动态范围（SFDR）*：基波峰值与全奈奎斯特带内*最高那一根刺*（无论它是谐波还是交织/时钟耦合杂散）的分贝差，是通信接收机防止弱信号误判为假台的关键。
4. *信纳比（SNDR 或 SINAD）*：最铁面无私的总账——基波功率除以*（全部随机噪声 + 全部谐波与杂散）之和*。若噪声功率与失真功率独立叠加，有 $"SNDR" = -10 log _(10)(10^(- "SNR" \/10) + 10^( "THD" \/10))$。
5. *有效位数（ENOB, Effective Number of Bits）*：把实测总账 $"SNDR"$ 代回上一节的理想公式反解出的“诚实位数”：

$ "ENOB" = frac( "SNDR" _( "dB" ) - 1.76, 6.02) $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.1 · 一颗标称 12-bit ADC 的有效位数诊断与短板定位]]

某标称 12-bit、$f_s = 100 "MS/s"$ 的 ADC 在输入 $f_( "in" ) = 49.1 "MHz"$（接近奈奎斯特边界）、幅度 $-1 "dBFS"$（比满幅低 $1 "dB"$）正弦波时，FFT 测得相对于该输入基波的 $"SNR" = 66.2 "dB"$，总谐波失真 $"THD" = -68.0 "dB"$。(a) 合成总 $"SNDR"$；(b) 折算满量程等效 $"ENOB"$（或按实测 $"SNDR"$ 直接算 $"ENOB"$），判断它损失了几位精度，并指出下一步改版该优先治噪声还是治失真？

*解：*

(a) 先把分贝还原成相对于基波的线性功率比求和：
- 随机噪声占比：$P_n \/ P_( "sig" ) = 10^(-66.2\/10) = 2.399 times 10^(-7)$；
- 谐波失真占比：$P_d \/ P_( "sig" ) = 10^(-68.0\/10) = 1.585 times 10^(-7)$；
- 噪声加失真总占比：$(2.399 + 1.585) times 10^(-7) = 3.984 times 10^(-7)$，取对数得：

$ "SNDR" = -10 log _(10)(3.984 times 10^(-7)) = bold(64.00 "dB" ) $

(b) 按 IEEE 标准定义直接代入实测 $"SNDR" = 64.00 "dB"$（若校正 $-1 "dBFS"$ 幅度回退则满幅等效 $"SNDR" _( "FS" ) approx 65.0 "dB"$）：

$ "ENOB" _( "meas" ) = frac(64.00 - 1.76, 6.02) = bold(10.34 "bit" ) quad ( "满幅折算约" 10.50 "bit" ) $

相比标称 12.00 bit 共损失了 *$1.66 "bit"$*（其中 $1 "dB"$ 幅度回退占 $0.17 "bit"$，电路噪声与失真吃掉约 $1.5 "bit"$）。

*工程点评：* 看清线性功率账本：随机噪声（$2.40 times 10^(-7)$）与谐波失真（$1.59 times 10^(-7)$）量级旗鼓相当，噪声略占大头（占总误差能量的 $60%$）。这意味着单改一头最多只能把 $"SNDR"$ 抬高 $2 tilde.op 4 "dB"$（不到 $0.6 "bit"$）；要冲上 11.2 bit 以上，必须同步排查高频 $49 "MHz"$ 处的采样时钟抖动/$k T\/C$ 热噪声（提 SNR）与前端采样开关线性度（压 THD）！同时请牢记硬规矩：*任何脱离了输入频率 $f_( "in" )$ 和输入幅度孤立报出的 ENOB 数字都是耍流氓*——很多芯片在 $1 "MHz"$ 低频能测出 $11.4 "bit"$，一到 $49 "MHz"$ 奈奎斯特边缘就会因孔径抖动与开关非线性掉到 $9.8 "bit"$。
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.4 采样保持前端（S/H）：$k T\/C$ 热噪声奇迹、Bootstrapped Switch与Bottom-Plate Sampling
#context [#metadata((id: "adc.sample-and-hold", vol: "vol3", volume: "卷三 数据转换器", chapter: "1.4 采样保持前端（S/H）：kT/C 热噪声奇迹、Bootstrapped Switch与Bottom-Plate Sampling", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.sample-and-hold")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.sample-and-hold ↗]]]]

在信号真正走进比较器和量化器之前，最门口那一只看似不起眼的 MOS 采样开关加采样电容 $C_S$，直接决定了整颗 ADC 永远不可能超越的精度与线性度天花板。它要同时跨过三道物理关卡：

=== 关卡一：$k T\/C$ 采样热噪声（为什么导通电阻 $R_( "on" )$ 神秘消失了？）

导通态 MOS 开关等效为一只串联导通电阻 $R_( "on" )$，其热噪声功率谱密度为 $4 k T R_( "on" )$。初学者往往直觉认为：“把开关管做小一点、电阻大一点，采样噪声肯定会变大！”

事实恰好打碎直觉——$R_( "on" )$ 与 $C_S$ 自身就构成了一阶 RC 低通滤波器，其单边等效噪声砖墙带宽精确等于 $Delta f_n = frac( pi , 2) dot frac(1, 2 pi R_( "on" ) C_S) = frac(1, 4 R_( "on" ) C_S)$。把谱密度乘以等效带宽：

$ overline(v_(n, "sample" )^2) = (4 k T R_( "on" )) times frac(1, 4 R_( "on" ) C_S) = frac(k T, C_S) $

*$R_( "on" )$ 分子分母连根抵消！* 开关断开瞬间冻结在电容上的总热噪声均方根值只取决于温度和电容大小（室温 $300 "K"$ 下记住这组救命锚定数：*$C_S = 1 "pF" => sqrt(k T\/C_S) approx 64.3 "μV" _( "rms" )$*；想让热噪声减半、SNR 提升 $+6 "dB"$ 即多拿 $+1 "bit"$，*采样电容 $C_S$ 必须翻 $4$ 倍*！）。

=== 关卡二：Bootstrapped Switch（栅源恒压Bootstrapped Switch）

既然 $R_( "on" )$ 不影响总热噪声，是不是随便拿一根单 NMOS 当采样开关就行？绝对不行！因为 $R_( "on" )$ 决定了跟踪建立时间常数 $tau = R_( "on" ) C_S$。更致命的是，单 NMOS 采样开关栅极接高电平 $V_( "DD" )$、源极接动态变化的输入信号 $V_( "in" )(t)$，其导通电阻：

$ R_( "on" )(t) = frac(1, mu _n C_( "ox" ) frac(W, L) (V_( "DD" ) - V_( "in" )(t) - V_( "th" ))) $

当输入正弦波爬向波峰时，$V_( "GS" ) = V_( "DD" ) - V_( "in" )(t)$ 急剧缩水，$R_( "on" )$ 飙升数倍甚至关断，把正弦波波峰生生削歪，炸出灾难性的三次谐波失真（THD）！

工程破局武器是图 3(a) 所示的*Bootstrapped Switch（栅源恒压Bootstrapped Switch）*：在断开保持相，先把一只小Flying Capacitor $C_( "boot" )$ 充饱到固定的 $V_( "DD" )$；到了闭合采样相，把这只充饱电的电池下板骑到输入源极 $V_( "in" )(t)$ 上、上板接采样管栅极——于是栅极电位被动态托举到 *$V_G(t) = V_( "in" )(t) + V_( "DD" )$*！无论输入怎么上下翻腾，栅源压差恒定锁死在 $V_( "GS" ) equiv V_( "DD" )$，导通电阻变成一条平坦直线，线性度轻松突破 $80 tilde.op 95 "dB"$！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_3-bootstrapped-sh.svg", width: 98%),
    caption: [底板采样关断时序与Bootstrapped Switch（栅源恒压Bootstrapped Switch）导通电阻线性化]
  )
]


=== 关卡三：Bottom-Plate Sampling（Bottom-Plate Sampling）根除非线性电荷注入

开关断开瞬间，沟道里反型层积攒的电子包 $Q_( "ch" ) approx -W L C_( "ox" )(V_( "GS" ) - V_( "th" ))$ 必须往源漏两端逃散。如果直接关断输入侧开关，注入采样电容的电荷随 $V_( "in" )$ 非线性变化，再次毁掉 THD。

图 3(b) 展示了模拟开关电容电路最优雅的时序戏法——*Bottom-Plate Sampling*：给电容右端（底板）对虚地/固定共模电平专门配一只接地开关 $S_2$，让控制它的时钟 $Phi _(1 e)$ 比输入侧开关 $S_1$ 的时钟 $Phi _1$ *提前 $100 tilde.op 200 "ps"$ 先断开*！
1. $S_2$ 断开瞬间，它两端始终处于固定不变的共模参考电位，吐进右板的沟道电荷是一个*与输入信号 $V_( "in" )$ 毫无关系的固定常数*（仅形成微不足道的固定直流失调，零谐波失真！）；
2. $150 "ps"$ 后轮到左端输入开关 $S_1$ 断开时，电容右板早已悬空开路——根据基尔霍夫电流定律，没有回路就无法改变电容两板间的净束缚电荷，$S_1$ 吐出的非线性脏电荷全被挡在门外，一粒电子也挤不进采样结果！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.2 · 12-bit $100 "MS/s"$ 采样前端的最小电容与最大导通电阻双预算]]

设计一颗满量程差分峰峰值 $V_( "FS,diff" ) = 2.0 "V" _( "pp" )$（正弦信号有效值 $V_( "sig,rms" ) = frac(2.0, 2 sqrt(2) ) = 0.7071 "V" _( "rms" )$）的 12-bit、$f_s = 100 "MS/s"$ 采样保持级，每周期分配一半时间 $T_( "track" ) = frac(T_s, 2) = 5.0 "ns"$ 用于跟踪充电。(a) 要求差分采样 $k T\/C$ 热噪声（双边电容总噪声功率 $overline(v_(n, "diff" )^2) = frac(2 k T, C_S)$，$T = 300 "K" , k T = 4.14 times 10^(-21) "J"$）比理想 12-bit 量化噪声功率再低 $6 "dB"$（即功率仅占 $1\/4$），单边采样电容 $C_S$ 至少取多大？(b) 若选定 $C_S = 2.0 "pF"$，要求 $5.0 "ns"$ 跟踪期末阶跃建立残差小于 $0.25 "LSB"$，Bootstrapped Switch导通电阻 $R_( "on" )$ 必须压在多少欧姆以内？

*解：*

(a) 先求 12-bit 最小刻度与量化噪声功率：

$ Delta = frac(2.0 "V" , 2^(12)) = frac(2.0, 4096) = 488.3 "μV" , wide sigma _q^2 = frac( Delta ^2, 12) = 1.987 times 10^(-8) "V" ^2 $

要求热噪声方差 $frac(2 k T, C_S) <= frac(1, 4) sigma _q^2 = 4.968 times 10^(-9) "V" ^2$：

$ C_S >= frac(2 times 4.14 times 10^(-21), 4.968 times 10^(-9)) = bold(1.67 "pF" ) $

工程留出其它电路噪声预算，选 *$C_S = 2.0 "pF"$* 恰到好处。

(b) 满量程阶跃跳变幅度为 $V_( "FS" )$, 建立至 $0.25 "LSB" = frac(V_( "FS" ), 4 times 2^(12)) = frac(V_( "FS" ), 16384)$ 以内所需的时间常数个数为：

$ e^(-T_( "track" ) \/ tau ) <= frac(1, 16384) => frac(T_( "track" ), tau ) >= ln (16384) = 14 ln 2 approx bold(9.70) $

因此最大允许时间常数 $tau _( max ) = R_( "on" ) C_S <= frac(5.0 "ns" , 9.70) = 515 "ps"$，在 $C_S = 2.0 "pF"$ 下：

$ R_( "on" ) <= frac(515 "ps" , 2.0 "pF" ) = bold(257.5 Omega ) $

*工程点评：* 记住 *$N$ 位建立大约需要 $0.693 times (N+2)$ 个 RC 时间常数*这条口算神技（12 bit 约需 $9.7 tau$，16 bit 约需 $12.5 tau$）！这就体现了 $k T\/C$ 噪声与速度的直接碰撞：为了压热噪声把 $C_S$ 做大 4 倍，要想在同样 $5 "ns"$ 内充饱电，开关导通电阻就必须砍到原来的 $1\/4$（开关管宽 $W$ 放大 4 倍，同时前级驱动缓冲器功耗也得翻 4 倍）！
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.5 本章小结与梯度练习

- *奈奎斯特边界*：采样把模拟频谱以 $f_s$ 为周期无限延拓；高于 $f_s\/2$ 的成分在开关处折叠成假低频，必须靠采样前的*模拟抗混叠滤波器*拦截。
- *量化与动态指标*：均匀量化误差方差为 $Delta ^2\/12$，满幅正弦理想上限 $"SQNR" = 6.02 N + 1.76 "dB"$；实测综合成绩单看 $"ENOB" = ( "SNDR" - 1.76)\/6.02$（必须注明 $f_( "in" )$ 与输入幅度）。
- *采样保持三大柱石*：采样总热噪声 $sqrt(k T\/C_S)$ 与 $R_( "on" )$ 无关；Bootstrapped Switch维持 $V_( "GS" ) = V_( "DD" )$ 恒定消除导通电阻非线性；底板提前关断阻断信号相关电荷注入。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.1]] #h(5pt) *（直觉：抗混叠滤波器的位置）* 某振动采集板在 $f_s = 10 "kS/s"$ 的 ADC 前未装任何模拟低通滤波器，结果电机上 $9.8 "kHz"$ 的高频啸叫在电脑软件里显示成了多少赫兹的振动峰？此时在电脑软件里加 $1 "kHz"$ 数字低通滤波器能滤掉这个假峰吗？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.2]] #h(5pt) *（直觉：为什么Bootstrapped Switch不会烧坏薄栅氧管？）* 在 $1.0 "V"$ 薄栅氧工艺中，晶体管任意两极间最大安全耐压为 $1.1 "V"$。当输入到达 $V_( "in" ) = 1.0 "V"$ 时，Bootstrapped Switch把采样管栅极抬到了 $V_G = 2.0 "V"$！请问这根采样管为什么没有发生栅氧击穿？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.3]] #h(5pt) *（直觉：SNR 很好但 SNDR 很差意味着什么？）* 某 ADC 测出 $"SNR" = 72.0 "dB"$，但 $"SNDR"$ 却只有 $56.0 "dB"$。请问瓶颈出在随机噪声还是非线性谐波失真？应优先检查前端哪两个模块？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.4]] #h(5pt) *（数值计算：欠采样有意变频）* 无线电软件定义接收机有时故意利用带通采样做“无混频器下变频”：若中频带通信号中心频率为 $f_( "IF" ) = 140 "MHz"$（带宽 $4 "MHz"$，前端已带通滤除其它频段噪声），用 $f_s = 60 "MS/s"$ 的 ADC 直接采样，信号中心会被折叠搬移到第一奈奎斯特区 $[0, 30 "MHz" ]$ 内的哪个频点？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.5]] #h(5pt) *（数值计算：+2 bit 热噪声电容代价）* 某传感器 ADC 当前由 $k T\/C$ 热噪声限制在 $"ENOB" = 13.0 "bit"$，单端采样电容为 $C_S = 4.0 "pF"$。若下一代产品满量程摆幅不变，想把热噪声限 $"ENOB"$ 推高 $2.0 "bit"$ 到 $15.0 "bit"$（即热噪声电压压低到 $1\/4$、热噪声功率压低 $12 "dB"$），新的采样电容至少要多大？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.6]] #h(5pt) *（排查：输入频率一高 ENOB 就跳水）* 一颗 12-bit ADC 在 $f_( "in" ) = 1 "MHz"$ 时测得 $"SNR" = 70 "dB"$、$"THD" = -82 "dB"$；保持采样率不变，仅将输入升至 $f_( "in" ) = 45 "MHz"$，发现 $"SNR"$ 仍维持 $68 "dB"$，但 $"THD"$ 恶化至 $-51 "dB"$（主要是奇次 HD3 暴涨）。请定位最可疑的物理故障点。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.1]] #h(5pt) 折叠频率 $f_( "alias" ) = |9.8 "kHz" - 1 times 10 "kHz" | = bold(200 "Hz" )$。软件里的 $1 "kHz"$ 数字低通滤波器*完全滤不掉*，因为 $200 "Hz"$ 稳稳落在 $1 "kHz"$ 通带之内！必须在 ADC 引脚前加模拟 RC/有源低通抗混叠滤波器。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.2]] #h(5pt) 栅氧击穿看的是栅极相对于源极、漏极、沟道/体端的*相对电位差*（$|V_( "GS" )|, |V_( "GD" )|$），而不是对地绝对电位！当 $V_G = 2.0 "V"$ 时，导通开关的源极和漏极电位都紧跟在 $V_S approx V_D = 1.0 "V"$，因此实际栅氧承受的相对压差依然是安全的 $V_( "GS" ) = V_( "GD" ) = 2.0 - 1.0 = bold(1.0 "V" )$！（设计自举辅助开关管时同样须注意各辅助节点的阱电位与跨接压差不超过 $V_( "DD" )$。）]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.3]] #h(5pt) 瓶颈完全出在*非线性谐波失真*（$"THD" approx -56.1 "dB"$ 比随机噪底高了 $16 "dB"$）。应优先检查前端输入驱动放大器的输出摆幅压缩，以及采样开关的自举电路是否失效或底板提前关断时序是否反接。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.4]] #h(5pt) 找最接近 $140 "MHz"$ 的 $f_s$ 整数倍：$2 f_s = 120 "MHz"$，故折叠中心落在 $|140 - 2 times 60| = bold(20.0 "MHz" )$（且整个 $138 tilde.op 142 "MHz"$ 通带无翻折重叠地落在 $18 tilde.op 22 "MHz"$，没有跨越 $0$ 或 $30 "MHz"$ 边界，可无损解调！）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.5]] #h(5pt) 每多 $1 "bit"$ 热噪声限精度采样电容必须 $times 4$，多 $2.0 "bit"$ 电容必须放大 $4^2 = bold(16 "倍" )$，故至少需要 $4.0 "pF" times 16 = bold(64.0 "pF" )$！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.6]] #h(5pt) 若是时钟抖动问题，恶化的会是宽带 $"SNR"$ 而非离散 HD3；既然 $"SNR"$ 几乎没掉而高频 *HD3 暴涨*，罪魁祸首是*前端跟踪带宽不足或与信号相关的非线性 RC 时间常数*（例如采样开关未加自举导致 $R_( "on" )(V_( "in" ))$ 随电压波动：低频时 $5 "ns"$ 充裕能追平，高频 $45 "MHz"$ 时动态跟踪跟不上，非线性相移与幅度压缩直接炸出强三次谐波）。]



#pagebreak()

= 第 2 章 并行冲刺与二分天平：Flash、动态比较器、SAR ADC 与静态校准


#context [#metadata((id: "adc.flash-architecture", vol: "vol3", volume: "卷三 数据转换器", chapter: "第 2 章 并行冲刺与二分天平：Flash、动态比较器、SAR ADC 与静态校准", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.flash-architecture")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.flash-architecture ↗]]]]
第一章把信号干净地采进了电容 $C_S$，接下来轮到核心灵魂问题：*怎么把手里的模拟电压最快、最省电地翻译成 $N$ 位二进制数字？*

人类在日常生活中量重量其实也就两种套路：
- *套路一（暴力排满标尺——Flash 架构）*：在墙上从 $1 "cm"$ 到 $200 "cm"$ 每隔 $1 "cm"$ 装一个光电探头，人往墙边一站，同一毫秒所有低于头顶的探头全亮、高于头顶的全灭，*一拍直接读数*！
- *套路二（天平二分法称重——SAR 架构）*：只用*一架天平*（1 个比较器），先放半量程大砝码看往哪边沉，重了拿掉、轻了留着，再依次试 $1\/4$、$1\/8$、$1\/16$ 小砝码，*花 $N$ 拍逼近真值*！

这两种朴素思想直接演化出了芯片史上对比最鲜明的两极架构：速度之王 *Flash ADC* 与能效霸主 *SAR（逐次逼近）ADC*。而在它们底下干脏活累活的共同心脏，正是那颗靠正反馈把微伏压差撕裂成 0/1 的*动态锁存比较器*。

== 2.1 Flash ADC：一拍出结果的极速神话与指数面积墙

要在一拍之内直接分出 $N$ 位二进制码（共 $2^N$ 个区间），最直接的做法是用一串 $2^N$ 只精密串联电阻把基准电压 $V_( "ref" )$ 均分成 $2^N - 1$ 个阶梯阈值，同时雇佣 *$2^N - 1$ 个并行比较器*在同一时钟沿一起判决，如图 4(a) 所示。

- 当 $N = 4 "bit"$ 时，只需 $2^4 - 1 = 15$ 个比较器，轻巧飞快（轻松跑上数 $"GS/s"$）；
- 当 $N = 6 "bit"$ 时，需要 $63$ 个比较器；
- 一旦你想硬做 *$N = 10 "bit"$ Flash*，比较器数量瞬间膨胀到 *$1023$ 个*！不仅静态功耗、芯片面积和输入端挂接的 $1023$ 对栅极输入电容全部按 $2^N$ 指数爆炸，更致命的是每个比较器的随机阈值失调必须压到 $0.5 "LSB" < 0.5 "mV"$ 以内——根据 Pelgrom 定律，每颗比较器面积还得再放大上百倍！因此，*纯 Flash 架构在工程上几乎被死死锁在 $4 tilde.op 6 "bit"$ 以内*，主要用作超高速光通信前端或流水线/ΣΔ 内部的粗量化子核。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_4-flash-strongarm.svg", width: 98%),
    caption: [Flash 温度计码Bubble Error与 StrongARM 动态锁存比较器四相再生过程]
  )
]


=== 温度计码“Bubble Error（温度计码气泡错误）”与Sparkle Code灾难

正常情况下，一排比较器从下往上输出的是整齐划一的*Thermometer Code（温度计码）*，例如 0001111（就像水银柱升到某格）。但在数 GHz 高速输入下，由于各比较器时钟到达微差或某一颗比较器失调/亚稳态慢了半拍，水银柱顶上会蹦出一颗“空心气泡”，变成 0010111！

如果简单粗暴地用“找 0→1 边界触发罗马线或或门译码”直接转二进制，两个同时出现的 0→1 边界会把高低码字按位相或，比如正常 0111（7）和 1000（8）撞在一起或出 1111（15）——输出波形上突然炸出一根横跨半个满量程的巨型毛刺，俗称*Sparkle Code（Sparkle Code）*！工程防线有两层：① 在温度计码前端加三输入多数表决器（如把夹在两个 1 中间的孤立 0 抹平）；② 先把温度计码译成相邻只翻一位的*格雷码（Gray Code）*，锁存稳定后再转二进制，即便留有单格气泡也顶多偏差 $1 "LSB"$。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.2 动态锁存比较器（StrongARM Latch）：零静态功耗的正反馈撕裂机
#context [#metadata((id: "adc.comparator-design", vol: "vol3", volume: "卷三 数据转换器", chapter: "2.2 动态锁存比较器（StrongARM Latch）：零静态功耗的正反馈撕裂机", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.comparator-design")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.comparator-design ↗]]]]

如果比较器只是把开环高增益运放不接反馈直接当判零器用，在 $1 "GS/s"$ 下要推动输出在 $200 "ps"$ 内摆满 $1.0 "V"$，每颗运放都得常驻几毫安静态直流电流——整颗 ADC 还没干活就先烫成烙铁。

现代中高速 ADC 清一色抛弃静态放大，改用小林（Kobayashi）与 Razavi 发扬光大的 *StrongARM 动态再生锁存比较器*，其四相工作波形见图 4(b)：

1. *复位预充相（$"CLK" = 0$）*：底部尾时钟管彻底关断（*静态直流通路电流严格等于 $0$！*），顶部预充 PMOS 开关把左右输出节点双双拉满到 $V_( "DD" )$。
2. *采样积分放大相（$"CLK" arrow.t 1$ 初段）*：尾管导通，差分输入对管 $M_1, M_2$ 按微小输入电压差 $Delta V_( "in" ) = V_( "in" +) - V_( "in" -)$ 以一快一慢的电流把上方节点往下抽放电，把微伏电压差先放大几倍。
3. *交叉耦合正反馈指数再生相（核心生死战！）*：当节点电压跌破阈值唤醒上方背靠背交叉耦合反相器对后，“左边越低 → 把右边往上推得越狠 → 右边越高又把左边往下摁得越死”的正反馈彻底接管！两路输出差压按*指数爆炸规律*迅速劈叉撞向 $V_( "DD" )$ 和 GND：

$ Delta V_( "out" )(t) = Delta V_0 dot exp (+ frac(t, tau _( "reg" )) ), wide tau _( "reg" ) approx frac(C_L, g_(m, "latch" )) $

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么比较器永远躲不开“亚稳态（Metastability）”与“Kickback Noise”？*]

反解上面的指数方程，把初始压差 $Delta V_0$ 放大到满摆幅 $V_( "DD" )$ 所需的判决时间是：
$ t_( "reg" ) = tau _( "reg" ) ln ( frac(V_( "DD" ), | Delta V_0|) ) $
- *看对数里面的分母 $| Delta V_0|$*！如果某一拍输入电压极其凑巧，离比较阈值只差 $0.001 "μV"$（$| Delta V_0| -> 0$），$ln (V_( "DD" ) \/ | Delta V_0|) -> infinity$！在留给它的半个时钟周期 $T_( "latch" )$ 结束时，比较器还僵在 $V_( "DD" )\/2$ 半空分不出 0 和 1，这就是*亚稳态误码（BER）*。加快再生唯一靠压小 $tau _( "reg" ) = C_L \/ g_m$（用更先进短沟道工艺提升特征频率 $f_T$）：每多给比较器留 $1$ 个 $tau _( "reg" )$ 的判决时间，误码率就下降 $e approx 2.72$ 倍；多留 $23 thin tau _( "reg" )$，误码率直降 $e^(-23) approx 10^(-10)$！
- *Kickback Noise（Kickback Noise）*：再生瞬间内部节点在几十皮秒内猛跳 $1.0 "V"$，这股陡峭的 $d V\/ d t$ 会顺着输入对管的栅漏寄生电容 $C_("gd")$ 反向把几十毫伏尖峰“踹”回前端高阻采样电容上！防护招数包括在锁存级前垫一级低增益隔离预放大器（Pre-amp）或中和交叉电容。
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 2.1 · $1 "GS/s"$ 动态比较器的亚稳态误码率（BER）核算]]

某 $1 "GS/s"$ 高速比较器每周期留给锁存正反馈再生的有效时间窗口为 $T_( "latch" ) = 250 "ps"$，锁存对有效负载电容 $C_L = 15 "fF"$、等效再生跨导 $g_m = 1.5 "mS"$。设满量程输入均匀覆盖 $plus.minus 0.5 "V"$（范围 $1.0 "V"$），前端积分相提供 $A_( "pre" ) = 2$ 倍预增益，判决有效需在 $T_( "latch" )$ 结束时撑开至少 $V_( "logic" ) = 0.8 "V"$。求再生时间常数 $tau _( "reg" )$ 与该比较器的亚稳态误码率 $"BER"$。

*解：*

先求再生时间常数与时间窗口包含的 $tau _( "reg" )$ 倍数：

$ tau _( "reg" ) = frac(C_L, g_m) = frac(15 times 10^(-15) "F" , 1.5 times 10^(-3) "S" ) = bold(10.0 "ps" ) , wide frac(T_( "latch" ), tau _( "reg" )) = frac(250 "ps" , 10.0 "ps" ) = 25.0 $

凡是落入死区 $| Delta V_( "in" )| < Delta V_( "crit" )$ 的采样点都会超时未决：

$ A_( "pre" ) Delta V_( "crit" ) dot e^(25.0) = 0.8 "V" => Delta V_( "crit" ) = frac(0.4 "V" , e^(25.0)) approx 5.55 times 10^(-12) "V" $

在 $1.0 "V"$ 输入窗口内双边死区宽度为 $2 Delta V_( "crit" )$，故每拍误码概率约为：

$ "BER" approx frac(2 Delta V_( "crit" ), 1.0 "V" ) approx bold(1.11 times 10^(-11) "errors/sample" ) $

*工程点评：* 在 $1 "GS/s"$ 下，$1.1 times 10^(-11)$ 意味着*大约每 $90$ 秒就会蹦出 1 次亚稳态错码*——对音频传感器毫无察觉，但对要求 $"BER" < 10^(-15)$ 的数据中心光模块 SerDes ADC 则是致命灾难！只要把再生跨导提高 $40%$ 让 $tau _( "reg" )$ 从 $10 "ps"$ 缩到 $7.1 "ps"$（$T_( "latch" )\/ tau _( "reg" ) = 35$），误码率就会瞬间暴跌近两万倍至 $5 times 10^(-16)$，这正是指数律的威力。
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.3 逐次逼近（SAR）ADC：电荷守恒再分配的无运放魔法
#context [#metadata((id: "adc.sar-architecture", vol: "vol3", volume: "卷三 数据转换器", chapter: "2.3 逐次逼近（SAR）ADC：电荷守恒再分配的无运放魔法", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.sar-architecture")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.sar-architecture ↗]]]]

在 $8 tilde.op 16 "bit"$、采样率从几 $"kS/s"$ 到上百 $"MS/s"$ 的广阔主战场上，统治当代芯片面积与功耗榜单的绝对王者是*电荷再分配型逐次逼近寄存器（Charge-Redistribution SAR）ADC*。它之所以省电到极致，是因为整颗核心只包含四样几乎不耗静态电流的东西：*一组二进制权重开关电容阵列（CDAC）+ 1 颗动态比较器 + 1 套纯数字二分状态机*——连一颗高增益模拟运算放大器都不需要！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_5-sar-cdac-flow.svg", width: 98%),
    caption: [二进制权重电容阵列（CDAC）电荷守恒再分配与逐次逼近搜索轨迹]
  )
]


初学者第一次看图 5(a) 的 CDAC 原理图，十有八九会在脑子里卡壳：“电容顶板开关断开后悬在半空，底板一会儿接地、一会儿接 $V_( "ref" )$，顶板电压 $V_X$ 到底是怎么算出来的？” 记住中学物理唯一一条铁律——*孤立导体板上总电荷量守恒（一粒电子也逃不出去，也钻不进来）*，三步加减法就能推完整个 N 位 SAR 过程！

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *手把手算清 4-bit CDAC 悬空顶板上的“电荷搬家账”*]

以图 5 的 4-bit 二进制电容阵列为例：电容从大到小依次为 $8 C, 4 C, 2 C, 1 C$，外加最右边一只永远陪跑凑整数的补齐哑元电容 $1 C$，*总电容恰好等于 $C_( "tot" ) = (8+4+2+1+1)C = 16 C$*！
1. *采样相（装满初始电荷）*：采用底板采样，令顶板先接共模地 $0 "V"$，所有电容底板统统接输入电压 $V_( "in" )$。此时顶板上吸住的总电荷为：
   $ Q_( "top" ) = C_( "tot" )(0 - V_( "in" )) = -16 C dot V_( "in" ) $
   随后顶板接地开关先断开（*从此 $Q_( "top" ) equiv -16 C V_( "in" )$ 被永久焊死！*）。
2. *第 1 拍（试探最高位 MSB = $8 C$）*：把最大的 $8 C$ 底板切到 $V_( "ref" )$，其余 $4 C+2 C+1 C+1 C = 8 C$ 底板统统接地 $0 "V"$。设此时悬空顶板的新电位为 $V_X$，对每一只电容用 $Q = C(V_( "top" ) - V_( "bot" ))$ 重新清点电荷总和：
   $ Q_( "top" ) = 8 C(V_X - V_( "ref" )) + 8 C(V_X - 0) = 16 C V_X - 8 C V_( "ref" ) $
3. *令前后电荷相等*：$16 C V_X - 8 C V_( "ref" ) = -16 C V_( "in" )$，两边同除 $16 C$，奇迹出现了：
   $ V_X = -V_( "in" ) + frac(8, 16) V_( "ref" ) = -V_( "in" ) + frac(1, 2) V_( "ref" ) $
   比较器根本不需要量 $V_X$ 具体是多少毫伏，*只需看 $V_X$ 的正负号（跟 $0 "V"$ 比）*：
   - 若 $V_X < 0$，说明 $V_( "in" ) > frac(1, 2) V_( "ref" )$（这颗半量程大砝码还不够重！），最高位判 $b_1 = 1$，$8 C$ 底板保留接 $V_( "ref" )$；
   - 若 $V_X > 0$，说明 $V_( "in" ) < frac(1, 2) V_( "ref" )$（超重了！），最高位判 $b_1 = 0$，把 $8 C$ 底板退回 GND；
   - 接着第 2 拍切 $4 C$（试探 $plus.minus frac(1, 4) V_( "ref" )$），第 $N$ 拍结束时顶板电压一步步逼近 $0 "V"$：
     $ V_X[N] = -V_( "in" ) + ( frac(b_1, 2) + frac(b_2, 4) + dots + frac(b_N, 2^N) ) V_( "ref" ) approx 0 $
- *极限自检*：若 $V_( "in" ) = 1.05 "V" , V_( "ref" ) = 1.60 "V"$，试探序列依次比对 $0.80 "V"$（留 1）$-> 1.20 "V"$（退 0）$-> 1.00 "V"$（留 1）$-> 1.10 "V"$（退 0），四拍吐出码字 1010（代表 $1.00 "V"$），残差仅 $0.05 "V" < Delta = 0.10 "V"$，分毫不差！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.4 内置 DAC、基准抽流建立与 DNL / INL 数字校准
#context [#metadata((id: "adc.dac-and-reference", vol: "vol3", volume: "卷三 数据转换器", chapter: "2.4 内置 DAC、基准抽流建立与 DNL / INL 数字校准", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "adc.calibration-dnl-inl", vol: "vol3", volume: "卷三 数据转换器", chapter: "2.4 内置 DAC、基准抽流建立与 DNL / INL 数字校准", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.dac-and-reference")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.dac-and-reference ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/adc.calibration-dnl-inl")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.calibration-dnl-inl ↗]]]]

SAR 和流水线越往高精度（$12 tilde.op 16 "bit"$）走，越会撞上两堵无源元件制造出来的硬墙：*电容阵列失配制造的台阶歪斜（DNL/INL）*，以及*开关切换瞬间从基准源 $V_( "ref" )$ 猛抽脉冲电荷引发的基准塌陷*。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_6-dnl-inl-transfer.svg", width: 98%),
    caption: [ADC 阶梯转移曲线：微分非线性（DNL）、积分非线性（INL）与丢码判据]
  )
]


=== 1. 静态刻度体检：DNL 管单格胖瘦，INL 管整尺弓背

把斜坡慢变电压送入 ADC，画出图 6(a) 的实际阶梯转移曲线。设第 $k$ 个数字码对应的实际输入台阶宽度为 $W[k]$，理想宽度为 $1 "LSB" = Delta$：
- *微分非线性（DNL）*：衡量*当前这一格台阶比标准宽度胖了还是瘦了多少 LSB*：
$ "DNL" [k] = frac(W[k] - Delta , Delta ) quad ( "单位：LSB" ) $
想一想极端情况：如果某一格台阶瘦到了宽度 $W[k] = 0$，意味着无论输入取什么电压，这个码字 $k$ 永远没机会出现！代入上式此时 $"DNL" [k] = frac(0 - Delta , Delta ) = bold(-1 "LSB" )$。因此记住这条铁律：*保证全量程绝不丢码（No Missing Codes）的充要条件是所有码字满足 $"DNL" [k] > -1 "LSB"$（注：$"DNL" = +1.2 "LSB"$ 只是某格台阶宽了 $2.2$ 倍，绝不会丢码！）*。
- *积分非线性（INL）*：当前码字跳变点偏离理想直线的累积总位移，数学上恰好是前面所有格 DNL 的累加和：
$ "INL" [k] = sum _(i=1)^(k) "DNL" [i] $
哪怕每一格的 DNL 都只有轻微的 $+0.03 "LSB"$，连续正偏累加 $200$ 格也会拱起 $+6 "LSB"$ 的大弓背（图 6(b)），直接把输入正弦波扭出严重的二次、三次谐波失真！

=== 2. 中点大跳变灾难、Segmented Thermometer DAC 与数字权重自校准

在纯二进制权重阵列中，最凶险的一刻发生在正中间码字 *0111...1 $->$ 1000...0*（半量程跳变）：原本全开着的低 $N-1$ 位电容同时关断，最高位 $2^(N-1)C$ 单独开启——所有电容的工艺失配在这一格集中总爆发，极易在此处炸出最恶劣的 DNL 尖峰甚至丢码！

现代 12~16 bit SAR 与高速电流舵 DAC 用三板斧彻底驯服它：
1. *高 $M$ 位温度计码 + 低 $L$ 位二进制分段架构（Segmented DAC）*：把最高 3~5 位拆成等权重的 $2^M - 1$ 路单元电容。码字每加 1 只是*多合上 1 只新单元，绝不关掉已开的旧单元*——从物理拓扑上保证了单调性，狠压中点 DNL 尖峰！
2. *数字权重校准（Digital Bit-Weight Calibration）*：不再强求最高位物理电容必须精准等于 $2^(N-1) C$！干脆把电容阵列故意设计成略小于 $2$ 的*Sub-radix冗余基数（Radix $< 2$，如 $1.85$ 倍递减，多加 1~2 拍冗余位防止大失配死区）*，在片上测出每一位的真实电容权重 $w_i$ 存入数字查找表，后端直接按 $D_( "cal" ) = sum b_i w_i$ 实数累加——哪怕电容制造歪了 $2%$，数字加权算出来的线性度照样突破 14~16 bit！
3. *基准电压 $V_( "ref" )$ 当拍回弹死线*：MSB 大电容切换瞬间会像抽水机一样从 $V_( "ref" )$ 抽走一团电荷脉冲。如果驱动 $V_( "ref" )$ 的片上缓冲器太慢（或未挂大储能去耦电容），在当拍比较器拍板锁存之前 $V_( "ref" )$ 还没回弹到 $plus.minus 0.5 "LSB"$ 以内，尺子自己就缩水了，必然造成严重的码间相关失真！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 2.2 · 二进制电容失配导致的半量程 DNL 跳变与丢码核查]]

某未校准的 10-bit 二进制权重 SAR ADC（共 $1024$ 码，理想 $1 "LSB" = C$ 权重），高四位标称电容依次为 $512 C, 256 C, 128 C, 64 C$。假设工艺梯度导致最高位电容偏小了 $-0.25%$（实际为 $512 C times 0.9975 = 510.72 C$），而其余低 9 位电容之和（标称 $511 C$）偏大了 $+0.10%$（实际之和为 $511.51 C$）。求该 ADC 在半量程中点 0111111111（511）$->$ 1000000000（512）跳变处的 $"DNL"$，并判断是否发生丢码！

*解：*

码字 511 对应的等效电容权重为低 9 位总和 $W_( "code" )(511) = 511.51 thin C$；
而码字 512 对应的等效电容权重为单独开启的最高位 $W_( "code" )(512) = 510.72 thin C$！
注意这一幕恐怖的反超：*码字 512 的实际比较阈值居然落在了码字 511 阈值的下边（往回倒退了 $0.79 thin C$）*！
正常相邻跳变应前进 $+1.00 thin C$，此处实际台阶宽度为：

$ W_( "step" ) = 510.72 thin C - 511.51 thin C = -0.79 thin C quad ( "负宽度，在" 0 "处截断为空集！" ) $

对应微分非线性恶化至极限下界：

$ "DNL" [511] = bold(-1.00 "LSB" quad ( "严重非单调 / 彻底丢码！" )) $

（哪怕最高位只偏小 $-0.15%$ 即 $511.23 C$，台阶也已被挤没！）

*工程点评：* 这道算题让所有初学者冷汗直冒：*在 10-bit 精度下，最高位电容仅仅 $0.25%$ 的微小失配，就足以在中点直接造成丢码！* 若是 14-bit（最高位 $8192 C$），对最高位的裸匹配要求更是严苛到万分之零点六（$0.006%$），任何裸硅工艺不加校准都极难企及。这正是高 4 位改温度计分段 + Sub-radix冗余数字权重校准在 12-bit 以上 SAR ADC 中成为标配的根本物理原因。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.5 本章小结与梯度练习

- *Flash vs SAR 两极折中*：Flash 用 $2^N-1$ 个比较器空间并行换 $1$ 拍极速（受限于指数面积/功耗墙，多用于 $<= 6 "bit"$）；SAR 用 $1$ 个比较器加 CDAC 电荷守恒时间串行换极高能效（需 $N$ 个内部比较节拍）。
- *StrongARM 动态锁存器*：零静态功耗，靠交叉耦合反相器 $exp (t\/ tau _( "reg" ))$ 指数再生；需严控 $tau _( "reg" ) = C_L\/g_m$ 压低亚稳态 BER，并防备 $C_("gd")$ Kickback Noise。
- *静态指标与分段校准*：$"DNL" > -1 "LSB"$ 确保不丢码，$"INL" = sum "DNL"$ 主导低频谐波失真；高位温度计分段、动态元件匹配（DEM）与Sub-radix数字权重校准是突破 12-bit 无源匹配极限的铁三角。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.1]] #h(5pt) *（直觉：为什么 SAR 天然比带运放的架构适合先进数字工艺缩放？）* 当工艺从 $180 "nm"$ 演进到 $28 "nm"$ 与 $7 "nm"$ 时，高增益模拟运放越做越痛苦，但 SAR ADC 的能效纪录却一路飙升。请从 SAR 内部三大组成模块的特征解释原因。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.2]] #h(5pt) *（直觉：DNL 正偏大 vs 负偏大）* 甲芯片全量程最差 $"DNL"$ 为 $+0.95 "LSB"$ 与 $-0.30 "LSB"$；乙芯片全量程最差 $"DNL"$ 为 $+0.40 "LSB"$ 与 $-1.00 "LSB"$。请问甲、乙哪颗芯片存在“丢码（Missing Code）”？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.3]] #h(5pt) *（直觉：基准缓冲器的两种死法）* 给 14-bit SAR ADC 供 $V_( "ref" )$ 通常有两种方案：① 高速宽带缓冲器配小片上电容（每拍内彻底恢复）；② 极低带宽缓冲器配片外 $10 "μF"$ 巨型陶瓷电容（靠电荷水库硬扛）。为什么最忌讳“带宽不高不低（闭环恢复时间恰好跨 $2 tilde.op 3$ 个 SAR 位周期）、电容又不够大”的夹生方案？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.4]] #h(5pt) *（数值计算：5-bit CDAC 前三拍节点电压追踪）* 一颗单端 5-bit 电荷再分配 SAR ADC（总电容 $32 C$），基准 $V_( "ref" ) = 1.60 "V"$，顶板采样固定在 $0 "V"$，底板采样输入 $V_( "in" ) = 0.55 "V"$。依次写出第 1 拍（试 $16 C$）、第 2 拍（试 $8 C$）、第 3 拍（试 $4 C$）时比较器输入端 $V_X$ 的电压值及前三位输出数字码 $b_1 b_2 b_3$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.5]] #h(5pt) *（数值计算：从 DNL 序列还原 INL 峰值）* 某 3-bit ADC 除首尾外中间 6 个有效台阶（码 1 至码 6）测得 $"DNL"$ 依次为：$[+0.4, med +0.5, med +0.3, med -0.4, med -0.5, med -0.3] "LSB"$。求各跳变点的累积 $"INL"$ 序列及最大 $| "INL" |_( max )$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.6]] #h(5pt) *（排查：偶数的“奇偶码交替宽窄”怪病）* 一颗高速异步 SAR ADC 回片做斜坡直方图测试，发现所有奇数码台阶统统偏窄（$"DNL" approx -0.45 "LSB"$），紧挨着的所有偶数码台阶统统偏宽（$"DNL" approx +0.45 "LSB"$），且在把采样率降低一半后该现象神奇消失！请定位真凶。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.1]] #h(5pt) SAR 核心仅含开关电容阵列（MOM 金属指状电容密度随工艺缩小而提升、寄生更小）、动态锁存比较器（无静态运放增益要求，$f_T$ 越高再生时间常数 $tau _( "reg" )$ 越小）和数字控制逻辑（开关速度与动态功耗直接享受摩尔定律红利），完美避开了低压下模拟高增益运放的摆幅危机。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.2]] #h(5pt) *乙芯片存在丢码*（$"DNL" = -1.00 "LSB"$ 意味着对应码字的台阶宽度已缩为零）；甲芯片虽然有 $+0.95 "LSB"$ 宽台阶，但最小宽度仍为 $1 - 0.30 = 0.70 "LSB" > 0$，全码字齐全无丢码。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.3]] #h(5pt) 夹生方案中，第 1 拍 MSB 是否抽流留下的基准电压残余跌落，恰好拖到第 3、第 4 拍比较时还没恢复完！这导致后续低位判决时的参考标尺取决于前面高位判的是 1 还是 0（严重非线性记忆效应），无法通过固定静态线性权重校准消除。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.4]] #h(5pt) 判据：若 $V_X = -V_( "in" ) + V_( "DAC" ) < 0$ 则留 1，否则退 0：]

- 第 1 拍：$V_( "DAC1" ) = 0.80 "V" => V_("X1") = -0.55 + 0.80 = bold(+0.25 "V" ) > 0$（超了，退回，b1 = 0）；
- 第 2 拍：$V_( "DAC2" ) = 0 + 0.40 = 0.40 "V" => V_("X2") = -0.55 + 0.40 = bold(-0.15 "V" ) < 0$（不够，保留，b2 = 1）；
- 第 3 拍：$V_( "DAC3" ) = 0.40 + 0.20 = 0.60 "V" => V_("X3") = -0.55 + 0.60 = bold(+0.05 "V" ) > 0$（超了，退回，b3 = 0）。前三位输出码为 *010*。

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.5]] #h(5pt) 逐项累加 $"INL" [k] = sum _(i=1)^k "DNL" [i]$ 得序列：$[+0.4, med +0.9, med bold(+1.2) , med +0.8, med +0.3, med 0.0] "LSB"$。虽然每单格 $| "DNL" | <= 0.5 "LSB"$ 看似优良，但同向累积使最大积分非线性高达 *$| "INL" |_( max ) = 1.2 "LSB"$*！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.6]] #h(5pt) 降频一半即消失，铁证指向*最后一位（LSB 前一位 $2 C$ 或基准回弹）动态建立时间不足*！当倒数第二位电容切换后，DAC 顶板或 $V_( "ref" )$ 在极短异步时钟间隔内尚未完全建立到位，最后一位比较器就抢先拍板锁存，导致偶数/奇数分支阈值系统性挤向一侧；降频拉长位周期（或在低位前加少量冗余位/延长建立延时）即可根治。]



#pagebreak()

= 第 3 章 流水线并发与超高速交织：Pipeline ADC、1.5-bit 冗余纠错与 GSPS 天花板


#context [#metadata((id: "adc.pipeline-architecture", vol: "vol3", volume: "卷三 数据转换器", chapter: "第 3 章 流水线并发与超高速交织：Pipeline ADC、1.5-bit 冗余纠错与 GSPS 天花板", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.pipeline-architecture")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.pipeline-architecture ↗]]]]
第 2 章给我们留下了一块巨大的空白领地：Flash 虽然一拍出结果，但过了 $6 "bit"$ 比较器数量就炸上天；单通道 SAR 虽然省电又能做到 $12 tilde.op 14 "bit"$，但它必须等同一颗比较器一拍一拍串行比完 $14$ 次，单通道采样率很难轻松跨过数百 $"MS/s"$。

如果雷达、5G 基站接收机或高速示波器同时向你索要 *“$12 tilde.op 14 "bit"$ 高精度”加上“$500 "MS/s"$ 乃至 $20 "GS/s"$ 超高采样率”*，该怎么办？工业界祭出了计算机体系结构里最经典的两大并发武器：
1. *纵向接力并发——Pipeline ADC*：把 12 位拆成多级粗量化车间串联，第一级刚把残余尾数放大交棒给第二级，立刻回头采样下一个新点，实现*每拍吞吐 1 个完整高精度结果*；
2. *横向分身并发——时间交织（Time-Interleaved, TI）ADC*：雇 $M$ 条子 ADC 通道像左轮手枪一样轮流采样，把总采样率硬生生顶上数十 $"GS/s"$，直面飞秒级*Aperture Jitter（孔径抖动）*的终极物理极限。

== 3.1 Pipeline ADC 与 1.5-bit 冗余数字纠错的神来之笔

想象银行点钞流水线：1 号柜员只数百元整捆大钞（粗 ADC），把剩下的几十块零钱乘以 10 倍放大（残差放大器 MDAC）递给 2 号柜员；当 2 号柜员数这笔零钱时，1 号柜员已经在数下一位顾客的大钞了！虽然第一笔钱走完全部 10 个柜台需要 10 拍延迟（Latency = 10 cycles），但一旦流水线填满，*每个时钟周期出口都会准时吐出一份 12 位点钞结果（Throughput = 1 sample/cycle）*！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_7-pipeline-1p5bit.svg", width: 98%),
    caption: [1.5-bit/级Pipeline 子级电路、MDAC 残差放大与 ±Vref/4 比较器失调冗余]
  )
]


然而，初学者第一次试着搭流水线立刻会撞上一场噩梦：如果第 1 级放一个普通的 1-bit 粗比较器（阈值设在 $0 "V"$），残差公式为 $V_( "res" ) = 2 V_( "in" ) minus.plus V_( "ref" )$。万一这颗粗比较器有 $+50 "mV"$ 随机失调，当输入 $V_( "in" ) = +30 "mV"$ 时，比较器误判成了负区间，算出残差 $2(+0.03) + 1.0 = +1.06 "V" > +V_( "ref" )$——*直接捅穿了后级 ADC 的满量程天花板（过载饱和削顶）*，丢失的信息永远找不回来了！难道第 1 级的粗比较器也得做成 $12 "bit"$ 精度（失调小于 $0.2 "mV"$）？那流水线省比较器的意义岂不全毁了？

1992 年 Lewis 与 Gray 完善推广的 *1.5-bit/级冗余数字纠错（Redundant Digital Error Correction）*，用极简的一招彻底解放了全天下的流水线比较器！

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *“半个比特（1.5-bit）”怎么造？为什么比较器歪了整整 $100 "mV"$，算出来的总数字居然一丁点都不差？*]

所谓“1.5-bit”，不是切半根电线，而是每级只放 *$2$ 个比较器*（阈值设在 $plus.minus V_( "ref" )\/4$），把输入分成左、中、右 *3 个区间*（而 2 bit 本该有 4 个区间，$log _2(3) approx 1.58 "bit"$，故俗称 1.5-bit！），级间固定只放大 *$2$ 倍*（而不是 2-bit 的 4 倍，故意留出一半输出摆幅当“防撞缓冲垫”！）：
- $V_( "in" ) < -V_( "ref" )\/4 =>$ 粗码 $D = -1$（二进制记 00），MDAC 输出 $V_( "res" ) = 2 V_( "in" ) + V_( "ref" )$；
- $-V_( "ref" )\/4 <= V_( "in" ) <= +V_( "ref" )\/4 =>$ 粗码 $D = 0$（二进制记 01），MDAC 输出 $V_( "res" ) = 2 V_( "in" )$；
- $V_( "in" ) > +V_( "ref" )\/4 =>$ 粗码 $D = +1$（二进制记 10），MDAC 输出 $V_( "res" ) = 2 V_( "in" ) - V_( "ref" )$。

*现在亲手验算奇迹时刻！* 设 $V_( "ref" ) = 1.00 "V"$（正常右阈值在 $+0.25 "V"$），真实输入电压为 *$V_( "in" ) = +0.30 "V"$*，且后级子 ADC 完全理想，能忠实测量 $V_( "res" )$：
1. *情况 A（比较器绝对精准，阈值在 $+0.25 "V"$）*：
   $+0.30 "V" > +0.25 "V" =>$ 第 1 级判 *$D_1 = +1$*，送给后级的残差是 $V_( "res" ) = 2(0.30) - 1.00 = bold(-0.40 "V" )$（稳稳落在 $[-1, +1] "V"$ 量程内！）。后端数字重建按公式 $V_( "rec" ) = frac(1, 2) (D_1 V_( "ref" ) + V_( "res" )) = frac(1, 2) (+1.00 - 0.40) = bold(+0.300 "V" )$！
2. *情况 B（比较器烂透了！失调高达 $+100 "mV"$，实际阈值歪到了 $+0.35 "V"$）*：
   此时 $+0.30 "V" < +0.35 "V" =>$ 第 1 级*错判成了 $D_1' = 0$*！但先别慌，看此时 MDAC 送给后级的残差变成了 $V_( "res" )' = 2(0.30) - 0 = bold(+0.60 "V" )$！关键就在这里：*$+0.60 "V"$ 依然没有超出 $+1.00 "V"$ 的满量程天花板！* 后级忠实量出 $+0.60 "V"$ 后，后端数字重建完全不知情地照套同一公式：
   $ V_( "rec" )' = frac(1, 2) (D_1' V_( "ref" ) + V_( "res" )') = frac(1, 2) (0 + 0.60) = bold(+0.300 "V" ) ！ $
- *看懂了吗？！* 第 1 级粗码少算的 $-1$（少算了 $0.5 "V"$），分毫不差地多留在了残差里（残差从 $-0.40 "V"$ 涨到了 $+0.60 "V"$，折回输入刚好补回 $+0.5 "V"$）！只要比较器失调不超过 *$plus.minus V_( "ref" )\/4$*（在 $1 "V"$ 量程下容忍整整 *$plus.minus 250 "mV"$* 巨型失调！），残差就绝不越界，错判误差在后端移位重叠相加（00/01/10 错一位累加）中被 *$100%$ 无损抵消*！从此，流水线里的比较器可以做得极小、极快、极省电，全部精力只需聚焦在打磨开关电容 MDAC 里的运放增益与电容匹配！
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 3.1 · 12-bit Pipeline 第一级 MDAC 运放的最小开环增益核算]]

在 12-bit 1.5-bit/级Pipeline ADC 中，第一级开关电容 MDAC 负责精确执行 $times 2$ 残差放大（闭环反馈系数 $beta approx frac(1, 2)$）。由于第一级之后还剩 11 bit 待量化，若要求第一级 MDAC 因运放有限开环直流增益 $A_0$ 造成的残差静态增益误差小于后级 11-bit 的 $0.25 "LSB"$，第一级 OTA 的开环直流增益 $A_0$ 至少需要多少 dB？

*解：*

满量程残差在第一级输出端需要满足高于 11-bit 的相对增益精度：

$ epsilon _( "gain" ) approx frac(1, A_0 beta ) <= frac(0.25, 2^(11)) = frac(1, 8192) $

代入反馈系数 $beta = 0.5$：

$ A_0 >= frac(8192, 0.5) = 16384 "V/V" => 20 log _(10)(16384) = bold(84.3 "dB" ) $

*工程点评：* $84.3 "dB"$ 在 $1.0 "V"$ 先进短沟道工艺下绝非易事（普通两级运放或折叠 Cascode 往往只有 $60 tilde.op 70 "dB"$），过去必须动用增益自举辅助运放（Gain-Boosted OTA）付出高昂功耗。而现代混合信号芯片的流行解法是*数字后台增益校准*或换用低增益开环动态/环形放大器（Ring Amplifier），把模拟运放增益要求解放到 $40 tilde.op 50 "dB"$，剩余固定线性增益误差全交给后端数字乘法器抹平！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.2 Time-Interleaved ADC (TI-ADC)与 GSPS 超高速物理极限：三类失配指纹与飞秒抖动墙
#context [#metadata((id: "adc.interleaving", vol: "vol3", volume: "卷三 数据转换器", chapter: "3.2 Time-Interleaved ADC (TI-ADC)与 GSPS 超高速物理极限：三类失配指纹与飞秒抖动墙", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "adc.high-speed-gsps", vol: "vol3", volume: "卷三 数据转换器", chapter: "3.2 Time-Interleaved ADC (TI-ADC)与 GSPS 超高速物理极限：三类失配指纹与飞秒抖动墙", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.interleaving")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.interleaving ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/adc.high-speed-gsps")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.high-speed-gsps ↗]]]]

哪怕单通道 SAR 或流水线已经推到了工艺速度极限（比如单路 $1.25 "GS/s"$），光通信相干接收机与数字采样示波器却要求 *$10 "GS/s"$ 甚至 $64 "GS/s"$*！唯一的办法是横向并联 $M$ 条子 ADC 通道（例如 $M = 8$ 路 $1.25 "GS/s"$ 子核），用多相时钟 $Phi _1 dots Phi _M$ 依次错开 $T_s = 1\/f_s$ 轮流采样，出口拼成 $f_s = M dot f_(s, "sub" ) = 10 "GS/s"$ 的总数据流——这就是*时间交织（Time-Interleaved ADC, TI-ADC）*，如图 8(a) 所示。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_8-ti-adc-spurs.svg", width: 98%),
    caption: [M 通道Time-Interleaved ADC (TI-ADC)失调、增益与采样时刻偏斜杂散频谱位置]
  )
]


然而，“八匹马并排拉一辆车”，只要每匹马的高矮、步幅、迈腿时刻有一丝一毫不一样，拼出来的波形就会带上周期为 $M$ 个采样点的调制伤疤，在 FFT 频谱上炸出图 8(b) 所示的三类*交织失配杂散（Interleaving Spurs）*：

1. *通道直流失调失配（Offset Mismatch）*：哪怕输入是零信号，4 条通道各自的失调 $[+2, -1, +3, -4] "mV"$ 也会每隔 $M$ 拍循环复读一次，在频域固定钉死在*与输入信号无关的死频点*：
$ f_( "spur,os" ) = frac(k, M) f_s wide (k = 1, 2, dots , floor.l M\/2 floor.r ) $
2. *通道增益失配（Gain Mismatch）*：各通道把输入正弦波乘上了周期变化的幅度包络，相当于做了一次调幅混频，在频谱上把输入频率搬移到子采样率倍频两侧：
$ f_( "spur,gain" ) = plus.minus f_( "in" ) + frac(k, M) f_s quad ( "幅度与" f_( "in" ) "高低无关" ) $
3. *采样时刻偏斜（Timing Skew，$Delta t_m$）——GSPS 最难啃的噩梦！* 第 $m$ 路采样时钟比理想均匀网格早到或晚到了几百飞秒 $Delta t_m$。在波峰平缓处早采一点没啥误差，但在高频正弦波*过零点最陡峭处*（斜率高达 $2 pi f_( "in" ) A$），时间歪一点就会切出巨大的电压误差 $Delta v(t) approx frac( d v, d t) Delta t_m$！它在频域跟增益杂散落在同一套频点 $frac(k, M) f_s plus.minus f_( "in" )$，但*杂散幅度随输入频率 $f_( "in" )$ 线性飙升（$+20 "dB/dec"$）*：
$ "Spur" _( "skew" ) approx 20 log _(10)( frac( pi f_( "in" ) Delta t_( "pp" ), 2) ) "至" tilde.op 20 log _(10)(2 pi f_( "in" ) sigma _( "skew" )) $

=== Aperture Jitter（孔径抖动）：锁死所有高速 ADC 的终极物理天花板

即便通过片上混合信号校准把各通道的固定时钟偏斜 $Delta t_m$ 修到了零，驱动采样开关的主时钟本身依然带着来自第 2 卷锁相环（PLL）的随机均方根时间抖动 $sigma _t$！

对于满幅正弦输入 $v(t) = A sin (2 pi f_( "in" ) t)$（平均信号功率 $A^2\/2$），随机采样抖动造成的均方采样电压误差为：

$ overline(v_(n, "jit" )^2) = overline(( frac( d v, d t) dot Delta t)^2) = (2 pi f_( "in" ) A)^2 dot overline( cos ^2(2 pi f_( "in" ) t)) dot sigma _t^2 = 2 pi ^2 f_( "in" )^2 A^2 sigma _t^2 $

拿信号功率 $A^2\/2$ 除以它（振幅 $A$ 约消！），就得到了统治全人类超高速数据转换器的*孔径抖动信噪比上限公式*：

$ "SNR" _( "jitter,max" ) = frac(A^2 \/ 2, 2 pi ^2 f_( "in" )^2 A^2 sigma _t^2) = frac(1, (2 pi f_( "in" ) sigma _t)^2) => bold( "SNR" _( "jitter,dB" ) = -20 log _(10)(2 pi f_( "in" ) sigma _t)) $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 3.2 · $10 "GS/s"$ 射频直采 ADC 对 PLL 时钟抖动的苛刻反推]]

某 5G 基站射频直采 $M = 8$ 通道 TI-ADC（总采样率 $f_s = 10.0 "GS/s"$）直接采集中心在 $f_( "in" ) = 4.0 "GHz"$ 的高频信号。(a) 列出该 8 通道交织器在第一奈奎斯特区 $[0, 5.0 "GHz" ]$ 内可能出现的失调杂散频点；(b) 若系统要求在 $f_( "in" ) = 4.0 "GHz"$ 处仅由采样时钟抖动决定的信噪比天花板必须达到 $"SNR" _( "jitter" ) >= 60.0 "dB"$（仅相当于不到 10-bit 精度！），驱动它的锁相环总均方根时钟抖动 $sigma _t$ 必须压到多少飞秒（fs）以内？

*解：*

(a) 子采样间隔 $f_s \/ M = 10.0 "GS/s" \/ 8 = 1.25 "GHz"$，故在 $[0, 5.0 "GHz" ]$ 内失调杂散精确钉死在：

$ f_( "spur,os" ) = bold(1.25 "GHz") , bold( med 2.50 "GHz") , bold( med 3.75 "GHz") , bold( med 5.00 "GHz") $

(b) 由 $-20 log _(10)(2 pi f_( "in" ) sigma _t) >= 60.0 "dB"$ 得 $2 pi f_( "in" ) sigma _t <= 10^(-60\/20) = 10^(-3)$：

$ sigma _t <= frac(10^(-3), 2 pi times 4.0 times 10^9 "Hz" ) = bold(39.8 "fs" quad ( "不到" 40 "飞秒！" )) $

*工程点评：* *$39.8 "fs"$* 是什么概念？光在真空中跑 $40 "fs"$ 只前进了 *$12 "μm"$（还不到一根头发丝直径的五分之一）*！如果换用一颗抖动 $sigma _t = 1 "ps"$（$1000 "fs"$）的普通数字 PLL 时钟去触发这颗昂贵的 14-bit 高速 ADC，在 $4 "GHz"$ 输入下最高信噪比当场坍塌到 $-20 log _(10)(2 pi times 4 times 10^9 times 10^(-12)) = bold(32.0 "dB" )$（有效位数只剩可怜的 *$5.0 "bit"$*）！这就是为什么我们在《卷二：锁相环》与《卷三：数据转换器》之间画下了不可分割的先修连线——*没有飞秒级超纯 LC-PLL / SSPLL 时钟，世上就不可能有高有效位数的 GSPS 射频直采 ADC*！
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.3 本章小结与梯度练习

- *流水线并发与 1.5-bit 冗余*：用级间延迟换每拍 1 次高吞吐；每级取 3 个区间配 $times 2$ 残差放大留一半摆幅余量，使粗比较器高达 $plus.minus V_( "ref" )\/4$ 的失调在数字错位相加中 $100%$ 抵消。
- *Time-Interleaved ADC (TI-ADC)失配三指纹*：失调杂散钉死在 $frac(k, M) f_s$；增益与采样偏斜杂散落在 $frac(k, M) f_s plus.minus f_( "in" )$，区别是偏斜杂散随 $f_( "in" )$ 按 $+20 "dB/dec"$ 剧烈抬升。
- *GSPS 孔径抖动硬天花板*：$"SNR" _( "jitter" ) = -20 log _(10)(2 pi f_( "in" ) sigma _t)$，$f_( "in" )$ 每翻 10 倍或 $sigma _t$ 每差 10 倍，最高 SNR 铁定跌落 $20 "dB"$（丢 $3.32 "bit"$）。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.1]] #h(5pt) *（直觉：延迟 Latency vs 吞吐率 Throughput）* 一颗 10 级Pipeline ADC 采样率 $f_s = 500 "MS/s"$（每拍 $2 "ns"$），每级处理半拍，总输出延迟为 $5$ 个时钟周期（$10 "ns"$）。请问：① 它适合拿来做每微秒发一帧数据的 5G 通信基带接收吗？② 如果你要把它放进一个要求总环路延迟必须小于 $3 "ns"$ 的高速瞬态数字反馈控制环内部，它还合适吗？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.2]] #h(5pt) *（直觉：辨认哪一种交织失配在作怪）* 某 4 通道 $4 "GS/s"$ TI-ADC 输入单音从 $100 "MHz"$ 扫频到 $1.8 "GHz"$。频谱仪显示在 $1 "GHz" - f_( "in" )$ 处始终有一根杂散：在 $f_( "in" ) = 100 "MHz"$ 时它是 $-68 "dBc"$，到了 $f_( "in" ) = 1.0 "GHz"$ 时它飙升到了 $-48 "dBc"$（正好涨了 $20 "dB"$）！请问这根刺是失调失配、增益失配，还是采样时钟偏斜？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.3]] #h(5pt) *（直觉：前端统一采样开关 vs 分散采样）* 为了从根源上减轻 $M$ 路时间交织的采样时刻偏斜（Timing Skew），不少超高速 TI-ADC 会在最前端先放*一颗工作在总采样率 $f_s$ 的统一主采样开关（Master T/H / 缓冲解复用树）*，再分发给 $M$ 路慢速子 ADC。这样做解决了什么痛点，又付出了什么代价？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.4]] #h(5pt) *（数值计算：1.5-bit 流水线两级手算还原）* 两级 1.5-bit 流水线（$V_( "ref" ) = 1.00 "V"$）后接理想尾级量化器。输入 $V_( "in" ) = -0.35 "V"$。假设第 1 级两个比较器正常（阈值 $plus.minus 0.25 "V"$），第 2 级左比较器失调歪到了 $-0.15 "V"$（原为 $-0.25 "V"$）。依次算出第 1 级粗码 $D_1$ 与残差 $V_( "res1" )$、第 2 级粗码 $D_2$ 与残差 $V_( "res2" )$，并验证重建公式 $V_( "rec" ) = frac(1, 2) D_1 V_( "ref" ) + frac(1, 4) D_2 V_( "ref" ) + frac(1, 4) V_( "res2" )$ 是否仍精确还原 $-0.35 "V"$！]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.5]] #h(5pt) *（数值计算：孔径抖动 + 热噪声综合 ENOB）* 某射频 ADC 在 $f_( "in" ) = 1.0 "GHz"$ 下本身热噪声与量化噪声合计的内部信噪比为 $"SNR" _( "core" ) = 68.0 "dB"$（暂忽略失真），外部输入采样时钟均方根抖动为 $sigma _t = 150 "fs"$。求抖动单独限制的 $"SNR" _( "jit" )$、两者叠加后的总 $"SNR" _( "tot" )$ 及最终有效位数 $"ENOB"$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.6]] #h(5pt) *（排查：流水线残差曲线在跳变点出现“台阶断层”）* 1.5-bit 流水线冗余纠错虽然能完全吞掉比较器失调，但如果校准前的直方图测试依然在 $plus.minus V_( "ref" )\/4$ 跳变点两侧测到了明显的 DNL 尖峰与 INL 锯齿断层，请问真正出问题的不再是比较器，而是 MDAC 里的哪两项误差？]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.1]] #h(5pt) ① 通信数据块传输只关心每秒吞吐多少样本（$500 "MS/s"$），开头的 $10 "ns"$ 固定管道延迟毫无影响，*极度适合*；② 实时紧密闭环控制要求“采进来立刻算完反馈回去”，$10 "ns"$ 管道纯延迟会引入巨大的负相移直接让控制环路失稳振荡，*绝对不适合*（此时必须换单拍零管道延迟的 Flash 或极快单周期 SAR）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.2]] #h(5pt) 落在 $frac(1, 4) f_s - f_( "in" ) = 1 "GHz" - f_( "in" )$ 排除了固定频点的失调失配；当 $f_( "in" )$ 增大 $10$ 倍（$100 "MHz" -> 1 "GHz"$）时杂散幅度恰好恶化 $+20 "dB"$，完全吻合 $20 log _(10)(2 pi f_( "in" ) Delta t)$ 斜率特征，铁证为*通道间采样时钟偏斜（Timing Skew）*！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.3]] #h(5pt) 统一主采样头由单一主时钟在最前端一锤定音完成采样时刻切割，后级 $M$ 路分发开关切的是已定格的离散电平，因此能从物理根源上*彻底免除 $M$ 路采样时钟偏斜杂散与输入带宽失配*；代价是主采样头与高线性宽带输入缓冲器必须独自硬扛全速 $f_s$（如 $20 "GHz"$）的超宽带建立功耗与极重负载。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.4]] #h(5pt) 第 1 级：$-0.35 < -0.25 => D_1 = -1$，$V_( "res1" ) = 2(-0.35) + 1.00 = bold(+0.30 "V" )$；第 2 级（右阈值仍在 $+0.25 "V"$）：$+0.30 > +0.25 => D_2 = +1$，$V_( "res2" ) = 2(+0.30) - 1.00 = bold(-0.40 "V" )$（即便输进负区触发歪掉的 $-0.15 "V"$ 左阈值同样不越界！）。代入重建：$V_( "rec" ) = frac(1, 2) (-1.00) + frac(1, 4) (+1.00) + frac(1, 4) (-0.40) = -0.50 + 0.25 - 0.10 = bold(-0.350 "V" )$，丝毫不差！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.5]] #h(5pt) $2 pi f_( "in" ) sigma _t = 2 pi times 10^9 times 150 times 10^(-15) = 9.425 times 10^(-4) => "SNR" _( "jit" ) = -20 log _(10)(9.425 times 10^(-4)) = bold(60.51 "dB" )$。总信噪比 $"SNR" _( "tot" ) = -10 log _(10)(10^(-6.80) + 10^(-6.051)) = bold(59.81 "dB" )$（几乎全被抖动拖垮了 $8.2 "dB"$！），对应 $"ENOB" = frac(59.81 - 1.76, 6.02) = bold(9.64 "bit" )$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.6]] #h(5pt) 冗余数字纠错只能消除*粗比较器阈值偏移*，完全无法消除 *MDAC 自身的级间放大倍数误差*！当粗码从 $0$ 跳到 $+1$ 时，模拟侧减去了 $V_( "ref" )$ 乘实际电容比并经有限运放增益放大，而数字侧却死板地加上理想权重 $+0.5000$——*① 采样/反馈电容比例失配* 与 *② MDAC 运放开环增益不足（或当拍未建立完）* 会导致模拟跳跃高度与数字补偿步长对不上缝，在跳变点留下硬台阶断层。]



#pagebreak()

= 第 4 章 过采样噪声整形、混合架构与能效边界：从 ΣΔ 到时域转换器


#context [#metadata((id: "adc.sigma-delta-architecture", vol: "vol3", volume: "卷三 数据转换器", chapter: "第 4 章 过采样噪声整形、混合架构与能效边界：从 ΣΔ 到时域转换器", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.sigma-delta-architecture")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.sigma-delta-architecture ↗]]]]
前面两章的 Flash、SAR 与 Pipeline 统称为*奈奎斯特采样率（Nyquist-Rate）ADC*：采样率 $f_s$ 只比信号最高频率的两倍略高一点，每一个采样点都孤立地依靠精密电容匹配硬拼精度。正如我们在例题 2.2 所见，不加校准的裸硅电容匹配很难超过 $10 tilde.op 12 "bit"$。

那高保真专业音响里的 *$24 "bit"$ 音频 ADC*、工业电子秤与生物脑电仪里的 *$20 tilde.op 24 "bit"$（百万分之一分辨率，微伏级！）传感器 ADC*，究竟是怎么在粗糙的 CMOS 硅片上造出来的？答案是一场颠覆直觉的“以时间换精度”革命——*过采样 $Sigma Delta$（Sigma-Delta / Delta-Sigma）调制器*：哪怕手里只有*一颗最简陋的 1-bit 比较器（只输出 $+1$ 和 $-1$）*，只要让它用远高于信号带宽的采样率飞速运转，再套上一圈积分负反馈环路把量化误差统统“铲”到高频废料区切掉，就能凭空炼出 $20 "bit"$ 以上的惊人分辨率！

== 4.1 ΣΔ 调制器的魔术：同一个环路，凭什么放过信号、专铲量化噪声？

先算一笔最朴素的“纯过采样（无反馈整形）”小账：假设目标音频带宽只有 $f_B = 20 "kHz"$（奈奎斯特最低采样率 $40 "kS/s"$），而我们故意用快 *$M = 64$ 倍*的时钟 $f_s = 2.56 "MS/s"$ 去采样。定义*过采样率（Oversampling Ratio）*：

$ "OSR" equiv frac(f_s, 2 f_B) $

量化误差总功率依然是 $Delta ^2 \/ 12$，但它现在被均匀摊薄在了 $[0, f_s\/2]$ 这片宽了 $"OSR"$ 倍的大操场上！随后我们在数字域用一把砖墙抽取低通滤波器，只保留 $[0, f_B]$ 这一小条信号草坪，其余 $( "OSR" -1)\/ "OSR"$ 的量化噪声全被一刀切掉——带内量化噪声功率降为 $frac( Delta ^2, 12 dot "OSR" )$：

$ Delta "SQNR" _( "oversample" ) = +10 log _(10)( "OSR" ) $

遗憾的是，单靠纯过采样太慢了：*$"OSR"$ 每翻一倍（采样率 $times 2$），信噪比只涨 $+3 "dB"$（仅赚 $+0.5 "bit"$）*！想从 1-bit 攒到 16-bit（差 15 bit），采样率得翻 $2^(30) approx 10 "亿倍"$，根本不可能实现。

真正的神来之笔是图 9 所示的 *$Sigma Delta$ 闭环噪声整形（Noise Shaping）*：把输入与 1-bit 反馈 DAC 的差值（$Delta$）先送进一只积分器（$Sigma$），再用粗糙比较器量化！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_9-sdm-ntf-orders.svg", width: 98%),
    caption: [过采样与一阶 / 二阶 / 三阶 ΣΔ 噪声传递函数 NTF 高通整形对比]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *比较器只吐出 $+1\/-1$ 方波，正弦波藏在哪？为什么信号直通而噪声变成 $(1-z^(-1))$ 高通？*]

初学者盯着 1-bit $Sigma Delta$ 输出的 +1, +1, -1, +1, +1, +1, -1... 比特流往往一头雾水：“全是满幅跳变的方波，细腻的正弦波在哪儿？”——*藏在 $+1$ 和 $-1$ 的局部出现密度（平均值）里！* 当正弦波爬到 $+0.8 "V"$ 波峰时，比特流里 10 拍有 9 拍是 $+1$、1 拍是 $-1$（局部均值 $= +0.8$）；过零点时 $+1$ 与 $-1$ 一替一拍交替（局部均值 $= 0$）！

再用三行最清晰的离散 $z$ 域代数，看清同一个环路为何拥有“两副面孔”：
1. 设离散时间积分器的传递函数为 $H(z) = frac(z^(-1), 1 - z^(-1))$（低频 $z -> 1$ 时分母趋于 $0$，增益无穷大！），粗糙量化器等效为加上加性量化误差 $E(z)$：
   $ Y(z) = H(z) thin [X(z) - Y(z)] + E(z) $
2. 移项解出输出 $Y(z)$：
   $ Y(z) thin [1 + H(z)] = H(z) X(z) + E(z) => Y(z) = underbrace( frac(H(z), 1 + H(z)) , "信号传递函数 STF" ) X(z) + underbrace( frac(1, 1 + H(z)) , "噪声传递函数 NTF" ) E(z) $
3. 把 $H(z) = frac(z^(-1), 1 - z^(-1))$ 代进去通分约简（见证奇迹的一行！）：
   $ "STF" (z) = frac( frac(z^(-1), 1-z^(-1)) , 1 + frac(z^(-1), 1-z^(-1)) ) = bold(z^(-1)) quad ( "纯粹延时一拍，信号" 100% "无损直通！" ) $
   $ "NTF" (z) = frac(1, 1 + frac(z^(-1), 1-z^(-1)) ) = bold(1 - z^(-1)) quad ( "当前误差减上一拍误差：一阶高通微分器！" ) $
- *极限自检*：在直流与极低频信号带内（$f -> 0 => z = e^("j2" pi f\/f_s) -> 1$），$"STF" -> 1$，而 *$"NTF" = 1 - 1 -> 0$*！积分器无穷大的低频增益把粗糙量化器犯下的低频错误狠狠压扁归零，把量化噪声能量全部“铲”向了远离信号的 $f_s\/2$ 高频区，随后被后级数字抽取滤波器（Decimation Filter）连根铲除！
]


如果串接 $L$ 级积分器构成 *$L$ 阶 $Sigma Delta$ 调制器*，噪声传递函数升格为 $"NTF" (z) = (1 - z^(-1))^L$。在 $"OSR" >> 1$ 下对 $[0, f_B]$ 带内积分，搭配 $B$-bit 内部量化器的理论带内峰值信噪比高达：

$ "SQNR" _( Sigma Delta , "dB" ) approx 6.02 B + 1.76 - 10 log _(10)( frac( pi ^(2 L), 2 L + 1) ) + bold(10(2 L + 1) log _(10)( "OSR" )) $

盯紧最后一项斜率：*一阶（$L=1$）$"OSR"$ 每翻一倍涨 $+9 "dB"$（$+1.5 "bit"$）；二阶（$L=2$）每翻一倍猛涨 $+15 "dB"$（$+2.5 "bit"$）；三阶（$L=3$）每翻一倍暴涨 $+21 "dB"$（$+3.5 "bit"$）！*

#block(above: 1.9em, below: 1.9em, fill: rgb("#fff8f1"), stroke: (left: 3pt + rgb("#c2410c"), top: 0.45pt + rgb("#fed7aa"), right: 0.45pt + rgb("#fed7aa"), bottom: 0.45pt + rgb("#fed7aa")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#c2410c"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[误区纠偏]] #h(5pt) *既然阶数 $L$ 越高噪声铲得越干净，我直接串 6 级积分器做个 6 阶 1-bit ΣΔ 岂不天下无敌？*]

*一上电就会失稳炸环！* 别忘了第 3 章的负反馈铁律：每级积分器都带来 $-90 degree$ 相移，当 $L >= 3$ 时环路高频相移早已超过 $-180 degree$，而 1-bit 比较器在过载时等效增益骤降，高阶单环极易陷入大幅度不可恢复的极限环振荡（Lee 准则指出 1-bit 调制器必须限制 $| "NTF" |_( infinity ) < 1.5$）。此外，如果用多比特内部 DAC（如 4-bit），注意*反馈 DAC 放在负反馈反馈支路上——它的电容失配误差与输入信号享受完全相同的 $"STF" =1$ 直通待遇，不会被环路整形衰减*，因此多比特 $Sigma Delta$ 必须搭配动态元件匹配（DEM）洗牌技术！
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 4.1 · 二阶 1-bit ΣΔ 传感器 ADC 的过采样率与采样时钟预算]]

设计一颗采集带宽 $f_B = 20.0 "kHz"$ 音频/声纳信号的二阶（$L = 2$）1-bit（$B = 1$）$Sigma Delta$ 调制器。(a) 当取过采样率 $"OSR" = 64$ 时，求采样频率 $f_s$ 以及理论峰值量化信噪比 $"SQNR"$（提示：$frac( pi ^4, 5) approx 19.48$，$10 log _(10)(19.48) approx 12.90 "dB"$）；(b) 若要再多拿 $+15 "dB"$ 量化余量冲刺 16-bit 以上系统，只需把 $"OSR"$ 调到多少？

*解：*

(a) 采样频率为：

$ f_s = 2 f_B dot "OSR" = 2 times 20.0 "kHz" times 64 = bold(2.56 "MS/s" ) $

代入 $B = 1, L = 2, "OSR" = 64$（$log _(10)(64) = 1.8062$）：

$ "SQNR" approx 6.02(1) + 1.76 - 12.90 + 50 times 1.8062 = 7.78 - 12.90 + 90.31 = bold(85.2 "dB" ) $

（看！仅仅用*一颗 1-bit 比较器*在 $2.56 "MS/s"$ 下跑二阶整形，理想量化噪底就已经干到了 *$85.2 "dB" approx 13.9 "bit"$*；计入大信号稳定回退约 $-6 "dB"$ 后仍有近 $80 "dB"$！）

(b) 二阶调制器满足 $50 log _(10)(2) approx +15.05 "dB/octave"$，因此想再赚 $+15 "dB"$，只需让 $"OSR"$ 翻一倍至 *$"OSR" = 128$*（$f_s = 5.12 "MS/s"$），理想 $"SQNR"$ 立刻跃升至 *$100.2 "dB"$（超 16-bit 量级）*！此时设计重心将完全转向压低第一级积分器采样电容的 $k T\/C$ 热噪声与运放 $1\/f$ 斩波消噪。

]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.2 低功耗能效标尺（Walden vs Schreier FoM）与现代混合架构浪潮
#context [#metadata((id: "adc.low-power-iot", vol: "vol3", volume: "卷三 数据转换器", chapter: "4.2 低功耗能效标尺（Walden vs Schreier FoM）与现代混合架构浪潮", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "adc.hybrid-architectures", vol: "vol3", volume: "卷三 数据转换器", chapter: "4.2 低功耗能效标尺（Walden vs Schreier FoM）与现代混合架构浪潮", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.low-power-iot")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.low-power-iot ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/adc.hybrid-architectures")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.hybrid-architectures ↗]]]]

走进顶会 ISSCC 数据转换器分会场，每篇论文最后一张表格都在比拼两把能效优值标尺（Figure of Merit），如图 10 所示。为什么不能一把尺子量天下？答案全在第一章推导过的 *$k T\/C$ 热噪声分水岭*！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v3_10-walden-schreier-fom.svg", width: 98%),
    caption: [ADC 架构速度-精度版图与 Walden / Schreier 能效优值分水岭]
  )
]


1. *中低精度区（$"ENOB" lt.tilde 10 "bit"$）——看 Walden 优值 $"FoM" _W$（越低越省电，单位 $"fJ/conv-step"$）*：
$ "FoM" _W = frac(P, 2 f_( "BW" ) dot 2^( "ENOB" )) quad ( "奈奎斯特采样时" 2 f_( "BW" ) = f_s) $
在 8~10 bit 时，$1 "fF"$ 工艺最小可制造单元电容算出的 $sqrt(k T\/C)$ 远小于量化台阶 $Delta$（非热噪声受限），单次转换能耗主要由数字逻辑与电容开关决定，大致与 $2^( "ENOB" )$ 成正比。顶尖低功耗 IoT SAR ADC（采用单调切换或合并电容切换 MCS，省去 $>90%$ 试探开关能耗）已将 $"FoM" _W$ 推至惊人的 *$0.5 tilde.op 3 "fJ/conv-step"$*！
2. *高精度区（$"ENOB" >= 12 "bit"$）——必须看 Schreier 优值 $"FoM" _S$（越高越优，单位 $"dB"$）*：
$ "FoM" _S = "SNDR" _( "dB" ) + 10 log _(10)( frac(f_( "BW" ), P) ) $
一旦跨过 11~12 bit，精度被 $k T\/C$ 热噪声死死卡住：*每多要 $+1 "bit"$（$+6.02 "dB"$ SNDR），总电容和驱动功耗在物理定律上必须翻 $4$ 倍（$+6.02 "dB"$ 功耗）*！如果在这一区强套 Walden $"FoM" _W$（分母只给乘 $2$），任何 16-bit 高精度芯片算出来的 $"FoM" _W$ 都会冤枉地比 8-bit 芯片差几十倍；而 Schreier $"FoM" _S$ 里 $+6 "dB"$ SNDR 恰好抵消 $4 times$ 功耗（$-6 "dB"$），公平衡量离热力学极限还有多远（当前世界纪录在 $180 tilde.op 185 "dB"$ 附近）。

=== 强强联手的混合架构（Hybrid ADCs）

既然传统单一架构各有天花板，过去十余年模拟芯片界最火热的创新主线就是*拆掉架构围墙做“杂交嫁接”*：
- *Noise-Shaping SAR (NS-SAR)（Noise-Shaping SAR, NS-SAR）*：普通 SAR 比完 $N$ 拍后，顶板上其实完整留着最后那一点小于 $1 "LSB"$ 的模拟量化残差电压 $V_X[N]$，以前直接复位扔掉了！NS-SAR 用无源电容电荷共享或极简动态放大器把这笔残差存起来注入下一拍采样——*零静态运放功耗，就白赚了一阶甚至二阶 $Sigma Delta$ 噪声整形（直冲 13~15 bit 超高能效）*！
- *Pipelined-SAR（Pipelined-SAR）*：用两级 7-bit 高速 SAR 中间夹一颗仅在几百皮秒脉冲内工作的*动态残差放大器（或环形放大器 RingAmp）*，既有 SAR 的高能效，又免掉了 14-bit 单级 SAR 漫长的 14 拍串行等待与巨型电容阵列，轻松拿下一百至数百 $"MS/s"$ 下的 $75 "dB"$ SNDR 甜点区。
- *连续时间 ΣΔ（CT-ΣΔ）*：把环路滤波器换成连续时间有源 RC 或 $G_m "-" C$ 积分器，把采样量化推到环路最末端——不仅省去了前端高压摆率开关电容反冲驱动，*环路积分器自身还顺手充当了天然的模拟抗混叠滤波器（Implicit AAF）*，成为现代 5G/Wi-Fi 无线接收机基带的绝对标配！


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.3 相干采样验证铁律与前沿时域转换器（VCO-Based ADC）
#context [#metadata((id: "adc.modeling-verification", vol: "vol3", volume: "卷三 数据转换器", chapter: "4.3 相干采样验证铁律与前沿时域转换器（VCO-Based ADC）", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "adc.frontier-converters", vol: "vol3", volume: "卷三 数据转换器", chapter: "4.3 相干采样验证铁律与前沿时域转换器（VCO-Based ADC）", pdf: "book/siliconpath-vol3-adc.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/adc.modeling-verification")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.modeling-verification ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/adc.frontier-converters")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[adc.frontier-converters ↗]]]]

=== 1. 为什么不懂“Coherent Sampling（相干采样）”，14-bit 好芯片也会测出 7-bit 假故障？

在仿真器（Verilog-AMS / Spectre 瞬态）或实验室测 ADC FFT 时，新手最常犯的致命错误是：采样率设 $f_s = 100 "MS/s"$，采 $N_( "FFT" ) = 1024$ 个点，随手填一个整数输入频率 $f_( "in" ) = 10.000 "MHz"$！

算一下后果：$10 \/ 100 = 1\/10$，意味着每采 $10$ 个点正弦波就原地一模一样地重复一圈——整整 $1024$ 次采样，其实自始至终*只踩了正弦波上的 $10$ 个固定相位点*，你家 14-bit ADC 的 $16384$ 个台阶有 $99.9%$ 压根没被测到！更糟的是，$1024 div 10 = 102.4$ 不是整数个周期，窗口首尾相位发生硬生生的悬崖断裂，直接做 FFT 会炸出横跨整个频谱的宽阔 $"sinc"$ 频谱泄漏裙边，把 $-85 "dB"$ 的真实噪底和谐波彻底埋没！

*工业界 ADC 测量第一铁律（相干采样公式）*：输入频率必须精确锁定满足：

$ frac(f_( "in" ), f_s) = frac(M_( "prime" ), N_( "FFT" )) $

其中 $N_( "FFT" ) = 2^k$（如 $4096$），而窗口内包含的正弦波周期数 *$M_( "prime" )$ 必须是与 $N_( "FFT" )$ 互质的奇数（最好直接选素数，如 $M = 127$ 或 $1999$）*！这样既保证首尾相位严丝合缝（*零频谱泄漏，无需加窗损失分辨率*），又保证 $N_( "FFT" )$ 个采样点在 $[0, 2 pi )$ 相位圆上均匀遍历每一个台阶，不放过任何一处局部失真！

=== 2. 前沿瞭望：当电压空间缩到 $0.7 "V"$，向时间域突围（VCO-Based Time-Domain ADC）

展望 $5 "nm" \/ 3 "nm"$ 后摩尔时代，电源电压压缩至 $0.75 "V"$ 以下，电压摆幅越挤越窄，但反相器门延迟却缩到了几个皮秒——*“电压越来越贵，时间分辨率越来越便宜！”*

于是诞生了连接《卷二 PLL》与《卷三 ADC》最美妙的跨界结晶——*基于压控振荡器的时域转换器（VCO-Based ADC）*：
1. 把模拟输入电压 $V_( "in" )(t)$ 送去控制一颗紧凑的多级环形振荡器，瞬时振荡频率 $f_( "VCO" )(t) = f_0 + K_v V_( "in" )(t)$；
2. 我们在卷二刚破过障：*振荡器相位是频率对时间的天然连续积分* $phi (t) = 2 pi integral f_( "VCO" )( tau ) thin d tau$——不花一颗模拟运放，环形反相器链自己就完成了完美无漏电的连续时间积分！
3. 每隔采样周期 $T_s$ 用一排数字触发器读出环振各相相位码 $Phi [n]$，紧接着在纯数字域做一次一阶差分 $D_( "out" )[n] = Phi [n] - Phi [n-1]$：积分过的输入信号被差分完美还原，而每次读相位产生的*时间量化误差 $epsilon _ phi [n]$ 则自动乘上了 $(1 - z^(-1))$ 一阶高通噪声整形*！全电路几乎全由数字反相器与触发器构成，随着工艺演进越缩越小、越跑越快。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 4.2 · 4096 点相干采样频点计算与两把 FoM 标尺实战对标]]

(a) 某 ADC 采样率精确为 $f_s = 80.000000 "MS/s"$，测试抓取 $N_( "FFT" ) = 4096$ 点做无窗相干 FFT。若想在 $25 "MHz"$ 附近测试高频动态性能，请选定一个合法的奇素数周期数 $M$ 并给出精确到赫兹的信号源频率 $f_( "in" )$；(b) 若该芯片在此频点测得奈奎斯特全带宽（$f_( "BW" ) = 40 "MHz"$）下 $"SNDR" = 74.0 "dB"$，总功耗 $P = 12.0 "mW"$，求其 $"ENOB"$、Walden $"FoM" _W$ 与 Schreier $"FoM" _S$。

*解：*

(a) 先求理想目标周期数：$M approx frac(25 "MHz" , 80 "MHz" ) times 4096 = 1280$。
$1280$ 是偶数（与 $4096$ 有公因子 $256$，绝对禁用！），就近挑一个奇素数 *$M = 1279$*（与 $2^(12)$ 严格互质），算得精确相干输入频率：

$ f_( "in" ) = frac(1279, 4096) times 80 thin 000 thin 000 "Hz" = bold(24 thin 980 thin 468.75 "Hz") $

(b) 核算有效位数与双优值标尺：

$ "ENOB" = frac(74.0 - 1.76, 6.02) = bold(12.00 "bit" ) quad (2^( "ENOB" ) = 4096) $

$ "FoM" _W = frac(12.0 times 10^(-3) "W" , 80 times 10^6 "S/s" times 4096) = 3.66 times 10^(-14) "J" = bold(36.6 "fJ/conv-step" ) $

$ "FoM" _S = 74.0 + 10 log _(10)( frac(40 times 10^6 "Hz" , 12.0 times 10^(-3) "W" ) ) = 74.0 + 95.23 = bold(169.2 "dB" ) $

*工程点评：* 在实验室里，不仅要按上式算准小数点后每一赫兹，*还必须用一根同轴线把信号发生器与时钟源的 $10 "MHz"$ 参考基准口（10 MHz Ref In/Out）锁相绑死在一起*！否则两台仪表各自的晶振漂移 $1 "ppm"$（$25 "Hz"$），相干条件当场破功，如果不具备同步锁相条件才退而求其次加高阶 Blackman-Harris 窗函数并挖掉主瓣相邻谱线。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 4.4 卷三收官小结与梯度练习

走完《卷三：数据转换器》四章、18 个核心概念节点，你已经把整张 ADC 世界地图收入囊中：从采样抗混叠、$Delta ^2\/12$ 量化噪声底与自举底板采样开关（第 1 章），到一拍极速 Flash、StrongARM 再生比较器、电荷守恒 SAR 与分段校准（第 2 章），再到 1.5-bit 冗余流水线、时间交织失配三指纹与飞秒级孔径抖动墙（第 3 章），最后抵达 $(1-z^(-1))^L$ 过采样 $Sigma Delta$ 噪声整形、Walden/Schreier 能效标尺与时域 VCO-ADC 前沿（第 4 章）。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.1]] #h(5pt) *（直觉：为什么多比特 ΣΔ 里的内部比较器可以很歪，内部反馈 DAC 却半点不能歪？）* 在一个二阶 4-bit $Sigma Delta$ 调制器里，前向通路末端的 4-bit Flash 量化器如果阈值歪了 $20 "mV"$，对输出低频精度几乎毫无影响；但反馈支路上的 4-bit DAC 如果单元电容歪了 $0.5%$，输出 SNDR 当场崩盘。请用闭环传递函数解释这一巨幅反差。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.2]] #h(5pt) *（直觉：连续时间 CT-ΣΔ 怕不怕时钟抖动？）* 相比离散开关电容（DT-$Sigma Delta$，反馈每拍传递固定的电荷包 $Q = C V_( "ref" )$），连续时间 CT-$Sigma Delta$ 用反馈电流源脉冲 $integral I_( "DAC" ) thin d t$ 向积分电容灌电荷。请问哪一种架构对反馈 DAC 的时钟边沿抖动 $sigma _t$ 敏感得多？为什么？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.3]] #h(5pt) *（直觉：选架构实战）* 为以下三个真实芯片项目分别挑选最匹配的 ADC 架构（从 Flash / TI-SAR、SAR / NS-SAR、Pipeline / Pipelined-SAR、ΣΔ 中四选一）并给出一句话理由：① 电子体温计（带宽 $10 "Hz"$，精度 $18 "bit"$，纽扣电池供电）；② 便携心电贴片（采样率 $10 "kS/s"$，精度 $11 "bit"$，功耗 $< 2 "μW"$）；③ 数据中心 $112 "Gb/s"$ PAM4 光模块 DSP 接收前端（采样率 $56 "GS/s"$，精度 $7 "bit"$）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.4]] #h(5pt) *（数值计算：三阶 ΣΔ 的过采样红利）* 将过采样率从 $"OSR" = 16$ 提升 4 倍到 $"OSR" = 64$（两个倍频程），分别计算纯过采样（$L=0$）、一阶 $Sigma Delta$（$L=1$）、三阶 $Sigma Delta$（$L=3$）的带内理想量化信噪比各提升多少 dB（折合多少 bit）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.5]] #h(5pt) *（数值计算：Schreier FoM 反推功耗下限）* 某高精度地震波传感器要求在信号带宽 $f_( "BW" ) = 10 "kHz"$ 内达到 $"SNDR" = 104 "dB"$（约 $17 "bit"$）。若团队能够做到的工程设计水平为 Schreier 优值 $"FoM" _S = 174.0 "dB"$，这颗 ADC 的核心功耗 $P$ 大约需要多少毫瓦？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 4.6]] #h(5pt) *（排查：相干采样测出只有寥寥几根阶梯谱线）* 实习生在 Verilog-AMS 跑 12-bit ADC 的 $N_( "FFT" ) = 2048$ 点瞬态仿真，设 $f_s = 64.0 "MS/s"$、$f_( "in" ) = 16.0 "MHz"$，不加窗跑出 FFT 后兴高采烈汇报：“谐波失真为 $- infinity "dB"$，一根谐波都没有！”请一眼戳穿他测试设置里的致命漏洞，并替他改成正确的测试频率。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.1]] #h(5pt) 前向量化器处于高增益积分器之后，其失调与非线性误差跟量化噪声 $E(z)$ 注入同一节点，享受高通噪声传递函数 $"NTF" (z) = (1-z^(-1))^2$，在低频带内被积分器无穷大增益压制归零；而反馈 DAC 接在环路最前端输入减法口，$X(z) - [Y(z) + E_( "DAC" )(z)]$ 中 $E_( "DAC" )$ 与输入信号 $X(z)$ 完全平起平坐（传递函数为 $- "STF" (z) approx -1$），毫无整形衰减，必须靠动态元件匹配（DEM）将静态失配打散或高阶整形。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.2]] #h(5pt) *连续时间 CT-$Sigma Delta$ 对反馈 DAC 时钟抖动敏感得多*！因为矩形电流脉冲每拍注入的总电荷等于 $Q = I_( "DAC" ) dot (T_s + Delta t_( "jit" ))$，时钟脉宽每抖动一点 $Delta t_( "jit" )$，注入电荷量就正比报错，直接转化为未整形的带内白噪声底；而开关电容 DT-$Sigma Delta$ 只要在半拍结束前指数放电基本抽干（尾端电流趋于零），轻微边沿抖动几乎不改变每拍转移的总电荷包 $C V_( "ref" )$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.3]] #h(5pt) ① 电子体温计选 *$Sigma Delta$*（$10 "Hz"$ 极窄带宽允许极高 $"OSR"$，用过采样整形加斩波轻松突破 18 bit 热噪声与 $1\/f$ 极限）；② 心电贴片选 *SAR（或 NS-SAR）*（$11 "bit"$、$10 "kS/s"$ 正落无静态运放开关电容 SAR 零待机功耗黄金区，动态功耗按采样率线性缩至纳瓦/微瓦级）；③ $56 "GS/s"$ 光模块前端选 *多通道 Time-Interleaved高速 SAR / Flash（TI-ADC）*（单路晶体管不可能单挑 $56 "GS/s"$，$7 "bit"$ 中低精度配 32~64 路异步 SAR 交织兼顾超高速与可接受功耗）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.4]] #h(5pt) $"OSR"$ 放大 $4$ 倍（$log _(10) 4 approx 0.6021$，即 $2$ 个倍频程），增量为 $10(2 L+1) log _(10)(4)$：]

- $L=0$（纯过采样）：$+10 times 0.6021 = bold(+6.02 "dB" )$（$+1.0 "bit"$）；
- $L=1$（一阶 $Sigma Delta$）：$+30 times 0.6021 = bold(+18.06 "dB" )$（$+3.0 "bit"$）；
- $L=3$（三阶 $Sigma Delta$）：$+70 times 0.6021 = bold(+42.15 "dB" )$（*整整 $+7.0 "bit"$*！）。

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.5]] #h(5pt) 由 $174.0 = 104.0 + 10 log _(10)(10^4 \/ P) => 10 log _(10)(10^4 \/ P) = 70.0 "dB" => frac(10^4, P) = 10^7 => P = 10^(-3) "W" = bold(1.00 "mW" )$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 4.6]] #h(5pt) $f_( "in" ) \/ f_s = 16 \/ 64 = 1\/4 = 512 \/ 2048$，分子分母最大公约数高达 $512$！这意味着整整 $2048$ 次采样翻来覆去只踩了正弦波上固定的 *$4$ 个点*（比如 $plus.minus A\/ sqrt(2)$），连偶次/奇次谐波都全部混叠重合进了基波与直流点，测试完全失效。正确改法：把周期数 $512$ 改为邻近互质奇素数 $M = 509$（或 $521$），令 $f_( "in" ) = frac(509, 2048) times 64.0 "MHz" = bold(15.90625 "MHz" )$，即可让 $2048$ 个点遍历全部相位台阶！]

#context [#metadata((vol: "vol3", pages: counter(page).final().first(), pdf: "book/siliconpath-vol3-adc.pdf", volume: "卷三 数据转换器")) <sp-vol-meta>]
