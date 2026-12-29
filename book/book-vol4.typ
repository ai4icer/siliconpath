#set page(
  paper: "a4",
  margin: (x: 2.75cm, top: 2.65cm, bottom: 2.65cm),
  header-ascent: 34%,
  footer-descent: 34%,
  header: context {
    if counter(page).get().first() > 2 [
      #set text(size: 8.5pt, fill: rgb("#78716c"))
      SiliconPath 教材 · 卷四 射频集成电路
      #h(1fr)
      从阻抗匹配到收发机与毫米波相控阵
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
    #text(size: 10pt, fill: rgb("#c2410c"), weight: "bold", tracking: 0.8pt)[SILICONPATH TEXTBOOK · VOLUME IV]
  ]
  #v(0.9cm)
  #text(size: 27pt, weight: "bold", fill: rgb("#0f172a"))[射频集成电路设计]
  #v(0.65cm)
  #text(size: 13.5pt, fill: rgb("#57534e"))[从阻抗匹配到收发机与毫米波相控阵 · 全 3 章]
  #v(1.4cm)
  #line(length: 36%, stroke: 1pt + rgb("#c2410c"))
  #v(0.9cm)
  #text(size: 10.5pt, fill: rgb("#78716c"))[问题驱动 · 物理直觉 · 慢镜头推导 · 例题精讲 · 梯度练习]
]
#pagebreak()
#outline(title: [目录], depth: 2, indent: 1.2em)
#pagebreak()
= 第 1 章 射频世界的入场券：50 Ω 阻抗匹配、片上螺旋电感、噪声系数与线性度截点


#context [#metadata((id: "rf.landscape", vol: "vol4", volume: "卷四 射频前端", chapter: "第 1 章 射频世界的入场券：50 Ω 阻抗匹配、片上螺旋电感、噪声系数与线性度截点", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "rf.impedance-matching-smith", vol: "vol4", volume: "卷四 射频前端", chapter: "第 1 章 射频世界的入场券：50 Ω 阻抗匹配、片上螺旋电感、噪声系数与线性度截点", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/rf.landscape")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.landscape ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/rf.impedance-matching-smith")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.impedance-matching-smith ↗]]]]
刚从《卷一：模拟基础》毕业跨进射频集成电路（RFIC）大门的同学，第一天几乎都会被一场剧烈的“三观颠覆”撞得晕头转向：
- 在低频模拟课上，我们夸一只好运放“输入阻抗无穷大（不从信号源偷电流）、输出阻抗趋于零”，单位全用伏特（$"V"$）；
- 一进射频实验室，所有人开口闭口不再提电压，全改口叫 *“功率（$"dBm"$，相对于 $1 "mW"$ 的分贝数）”*，而且死活逼着你把芯片输入阻抗从无穷大*硬压到精准的 $50 Omega$*！

你一定会纳闷：“按分压公式，$50 Omega$ 源内阻接 $50 Omega$ 芯片输入，一半电压和一半功率岂不是白白浪费在源内阻上了？接无穷大输入阻抗把 $100%$ 电压全拿过来不好吗？”

答案藏在电磁波的*波长 $lambda = v \/ f$* 里。在 $1 "kHz"$ 音频下，电磁波波长长达 $300 "km"$，$5 "cm"$ 的电路板走线连波长的百万分之一都不到，整根导线处处电压瞬时相等；可到了 $5 "GHz"$ Wi-Fi 或 $28 "GHz"$ 毫米波下，电路板上的波长骤缩到 *$3 "cm"$ 乃至 $5 "mm"$*！此时芯片到天线开关、声表滤波器（SAW/BAW）之间的传输线已经跟波长同级——如果终端开路（$Z_L = infinity$），奔涌而来的电磁波能量一头撞在死墙上，会 *$100%$ 原路反射回去*（反射系数 $Gamma = frac(Z_L - Z_0, Z_L + Z_0) = +1$），在走线上叠成剧烈起伏的驻波，不仅能量送不进芯片，还会把前级滤波器选频曲线彻底顶歪！

唯有让负载阻抗精确等于传输线特征阻抗的共轭（$Z_L = Z_S^* = 50 Omega$，反射系数 $Gamma = 0$，回波损耗 $S_(11) = 20 log _(10)| Gamma | <= -10 tilde.op -15 "dB"$），电磁波才能像滑进深水区一样*零反射地把最大可用功率（Maximum Available Power，$P_( "avail" ) = frac(V_S^2, 8 R_S)$）悉数交给芯片*。至于为什么全地球约在 $50 Omega$，那是早年同轴电缆在“耐高击穿功率（约 $30 Omega$ 最优）”与“最低传输衰减（约 $77 Omega$ 最优）”之间取算术/几何折中留下的工业标准契约。

== 1.1 L 型无损阻抗变换与 Smith Chart 直觉

芯片上的晶体管栅极输入阻抗往往是几百欧姆并联小电容，绝不会天生等于 $50 Omega$。要是傻乎乎直接在门口并一只 $50 Omega$ 物理电阻凑数，不仅吃掉一半信号功率，电阻自身沸腾的 $4 k T R$ 热噪声更会当场毁掉接收机灵敏度。射频工程师的第一项基本功，就是用*不耗散实功、不发高烧的纯电抗元件（电感 $L$ 与电容 $C$）*搭出图 1(a) 所示的 *L 型阻抗变换网络*。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v4_1-lmatch-smith.svg", width: 98%),
    caption: [50 Ω 功率匹配物理直觉、L 型阻抗变换网络与Smith Chart轨迹]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *一串一并两只纯虚部电抗元件，怎么把 $500 Omega$ 实电阻“缩水”变成 $50 Omega$ 实电阻？*]

秘诀全在*并联 RC 与串联 RC 的等效互化（Q 值缩放）*！给定高阻负载 $R_P$（如 $500 Omega$），想把它降成低阻 $R_S$（如 $50 Omega$）：
1. *先在高阻 $R_P$ 旁边并联一只电容 $C_m$*：把并联导纳 $Y = frac(1, R_P) + j omega C_m$ 求倒数化成等效串联阻抗 $Z = R_( "ser" ) - j X_( "ser" )$：
   $ Z = frac(1, frac(1, R_P) + j omega C_m) = frac(R_P, 1 + j( omega R_P C_m)) = frac(R_P, 1 + Q^2) - j frac(R_P Q, 1 + Q^2) $
   其中无量纲变换品质因数定义为 $Q equiv omega _0 R_P C_m$。
2. *盯紧实部 $frac(R_P, 1 + Q^2)$*！只要选定电容 $C_m$ 让 $1 + Q^2 = frac(R_P, R_S)$（即 *$Q = sqrt( frac(R_P, R_S) - 1)$*），并联高阻 $R_P$ 看进去的等效串联实部就分毫不差地缩水成了目标 $R_S = 50 Omega$！
3. *顺手灭掉多出来的容性虚部*：此时端口还剩下一截讨厌的负虚部 $-j X_( "ser" ) = -j Q R_S$。直接在前面*串联一只感抗大小完全相等的电感 $omega _0 L_m = +Q R_S$*，一正一负虚部当场同归于尽，端口只剩下干干净净的纯实数 $50 Omega$！
- *极限与带宽自检*：当 $R_P = R_S$ 时，$Q = sqrt(1 - 1) = 0$（无需变换）；阻抗变换倍率 $R_P \/ R_S$ 越悬殊，所需的 $Q$ 值越高，而匹配通带带宽 $"BW" approx f_0 \/ Q$ 就被压得越窄！图 1(b) 的*Smith Chart*不过是把复阻抗平面 $z = Z\/Z_0$ 经反射系数 $Gamma = frac(z-1, z+1)$ 弯折进单位圆内的图形计算尺：*串联电抗沿着等电阻圆弧走，并联电纳沿着等电导圆弧走*，两段圆弧一交汇就走回了零反射圆心 $Gamma = 0$！
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.1 · $2.4 "GHz"$ 射频前端 $500 Omega -> 50 Omega$ L 型匹配网络手算]]

某 $2.40 "GHz"$（$omega _0 = 2 pi times 2.40 times 10^9 = 1.508 times 10^(10) "rad/s"$）功率级需要将 $R_P = 500 Omega$ 纯阻负载无损变换到 $R_S = 50 Omega$。求网络品质因数 $Q$、并联电容 $C_m$、串联电感 $L_m$ 及近似 $-3 "dB"$ 匹配带宽。

*解：*

$ Q = sqrt( frac(500, 50) - 1) = sqrt(9) = bold(3.00) $

由并联侧 $Q = omega _0 R_P C_m$ 与串联侧 $omega _0 L_m = Q R_S$ 直接写出元件值：

$ C_m = frac(Q, omega _0 R_P) = frac(3.00, 1.508 times 10^(10) times 500) = 3.98 times 10^(-13) "F" = bold(0.398 "pF" ) $

$ L_m = frac(Q R_S, omega _0) = frac(3.00 times 50, 1.508 times 10^(10)) = 9.95 times 10^(-9) "H" = bold(9.95 "nH" ) $

近似匹配带宽 $"BW" approx frac(2.40 "GHz" , 3.00) = bold(800 "MHz" )$。

*工程点评：* 注意算出来的 $9.95 "nH"$ 在硅片上已经偏大（片上螺旋电感甜点区通常在 $0.3 tilde.op 4 "nH"$）。若阻抗跨度高达 $20:1$，单级 L 网络不仅电感偏大、损耗重，带宽也会过窄，此时工程上常拆成两级级联 L 网络（中间停在几何均值 $sqrt(R_P R_S) approx 158 Omega$）以压低每级 $Q$ 值、拓宽频带并减小片上无源损耗。
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.2 片上螺旋电感的低 $Q$ 宿命：硅片上最昂贵也最娇贵的元件
#context [#metadata((id: "rf.passive-rlc-onchip", vol: "vol4", volume: "卷四 射频前端", chapter: "1.2 片上螺旋电感的低 Q 宿命：硅片上最昂贵也最娇贵的元件", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/rf.passive-rlc-onchip")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.passive-rlc-onchip ↗]]]]

在印刷电路板（PCB）上花两分钱买一颗绕线电感，品质因数 $Q = frac( omega L, R_s)$ 随随便便能上 $60 tilde.op 100$；可一旦把电感搬进 CMOS 芯片顶层金属做成扁平八角螺旋线圈，*$Q$ 值瞬间暴跌到可怜的 $10 tilde.op 18$*，而且一颗 $1.5 "nH"$ 电感就能霸占 $180 "μm" times 180 "μm"$ 的黄金硅片面积（足够摆下几万颗数字逻辑晶体管！）。

对照图 2(a) 的物理损耗模型，片上螺旋电感同时遭受三路夹击：

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v4_2-onchip-spiral-q.svg", width: 98%),
    caption: [片上螺旋电感物理损耗模型、衬底涡流与品质因数 Q(f) 峰值曲线]
  )
]


1. *高频趋肤效应与邻近效应（$R_( "metal" )$ 飙升）*：GHz 交变磁场把电子死死赶到金属导线外皮薄薄一层（$2.4 "GHz"$ 铜的趋肤深度仅约 $1.3 "μm"$！），有效导电截面积随 $sqrt(f)$ 急剧萎缩——这也是射频工艺必须把最顶层超厚铜（Ultra-Thick Metal，厚达 $3 tilde.op 4 "μm"$）专门留给电感的原因。
2. *导电硅衬底涡流与位移电流损耗（$R_( "sub" )$ 发热）*：普通 CMOS 掺杂硅衬底并非完美绝缘体（电阻率仅约 $10 Omega dot "cm"$）！线圈交变磁力线扎进正下方的硅衬底，按楞次定律感应出反向涡流白白发热。工程救招是在电感正下方铺一层*图形化接地屏蔽层（Patterned Ground Shield, PGS）*——用切成梳齿细条状的多晶硅挡住电场穿入衬底，同时切口断路阻止屏蔽层自身感应出环形磁涡流！
3. *匝间寄生电容与自谐振崩塌（$f_( "SR" )$）*：金属线匝与下跨引线之间的寄生电容 $C_p$ 在某个高频点 $f_( "SR" ) = frac(1, 2 pi sqrt(L C_p) )$ 与电感自己发生并联自谐振（图 2(b) 右端 $Q$ 归零点）——越过 $f_( "SR" )$ 后，这颗“电感”在电路里彻底叛变成了一只电容！因此工作频率必须严守 $f_0 <= 0.5 thin f_( "SR" )$。


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.3 接收链的两难拔河：Friis 级联噪声系数 vs 双音三阶截点 IIP3
#context [#metadata((id: "rf.noise-figure-friis", vol: "vol4", volume: "卷四 射频前端", chapter: "1.3 接收链的两难拔河：Friis 级联噪声系数 vs 双音三阶截点 IIP3", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "rf.linearity-hd-iip3", vol: "vol4", volume: "卷四 射频前端", chapter: "1.3 接收链的两难拔河：Friis 级联噪声系数 vs 双音三阶截点 IIP3", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/rf.noise-figure-friis")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.noise-figure-friis ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/rf.linearity-hd-iip3")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.linearity-hd-iip3 ↗]]]]

无线接收机的使命极具戏剧张力：既要听见几公里外基站飘来的 *$-100 "dBm"$（$0.1 "pW"$，$50 Omega$ 上仅 $2.24 "μV" _( "rms" )$！）* 耳语，又不能被隔壁桌另一部手机发出的 *$-20 "dBm"$（强一亿倍！）* 大嗓门震聋。这两头分别由*噪声系数（NF）*和*三阶交调截点（IIP3）*把守。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v4_3-friis-iip3-twotone.svg", width: 98%),
    caption: [级联接收链 Friis 噪声系数压制与双音测试 1:1 / 3:1 三阶交调外推]
  )
]


=== 1. 噪声因子 $F$、噪声系数 $"NF"$ 与 Friis 级联铁律

定义线性*噪声因子（Noise Factor）*为输入端信噪比除以输出端信噪比（取对数即为*噪声系数 $"NF" = 10 log _(10) F$*，在标准室温 $T_0 = 290 "K"$ 下输入源热噪底恒为 *$-174 "dBm/Hz"$*）：

$ F equiv frac( "SNR" _( "in" ), "SNR" _( "out" )) = 1 + frac(N_( "added" ), G dot k T_0 B) >= 1 wide ( "理想无噪电路" F = 1, "NF" = 0 "dB" ) $

当多级模块串联成图 3(a) 所示的接收链（第 $i$ 级线性噪声因子为 $F_i$、可用功率增益为 $G_i$——*严禁直接把 dB 数字代进公式加减，必须先化成线性倍数！*），总噪声因子服从著名的 *Friis 级联公式*：

$ F_( "tot" ) = F_1 + frac(F_2 - 1, G_1) + frac(F_3 - 1, G_1 G_2) + dots.c $

一眼读出两条生死法则：
- *LNA 之前的每一分贝无源损耗都罪无可赦*：天线开关与片外滤波器损耗 $L_( "loss" )$（如 $1.5 "dB"$，即 $G_0 = 1\/L$，自身热平衡下 $F_0 = L$）放在最前头，使整机 $"NF" _( "tot" ) = L_( "dB" ) + "NF" _( "chip" )$——*前头丢 $1.5 "dB"$，后面花十倍功耗也补不回来！*
- *第一级低噪声放大器（LNA）是后级的“消音保护盾”*：后级混频器与基带滤波器噪声系数往往高达 $10 tilde.op 14 "dB"$，全靠 LNA 先提供 $G_1 = 15 tilde.op 18 "dB"$（线性功率放大 $32 tilde.op 63$ 倍）把信号连同底噪一起抬高，把 $(F_2 - 1)$ 狠狠除以 $40$ 倍压到可以忽略！

=== 2. 为什么前级增益不能无限做大？双音三阶交调（IM3）与 $3:1$ 陡坡伏击

既然 $G_1$ 越大总噪声越低，为什么不在第一级直接串三个放大器轰出 $50 "dB"$ 增益？因为真实晶体管转移特性都有三阶非线性弯曲：$y(t) approx alpha _1 x(t) + alpha _2 x^2(t) + alpha _3 x^3(t)$（差分结构对称抵消偶次项 $alpha _2$，但奇次压缩项 $alpha _3 < 0$ 避无可避）。

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么单音谐波不可怕，两个紧挨着的邻道干扰 $f_1, f_2$ 却能精准钻进你的接收信道？*]

假设你想收听 $2420 "MHz"$ 的微弱信号，偏偏附近有两台蓝牙设备同时在 $f_1 = 2421 "MHz"$ 和 $f_2 = 2422 "MHz"$（间隔仅 $1 "MHz"$）发强信号 $x(t) = A cos omega _1 t + A cos omega _2 t$：
- 二次与三次谐波跑去了 $4.84 "GHz"$ 和 $7.26 "GHz"$，离 $2.42 "GHz"$ 十万八千里，谐振腔随手就滤干净了；
- 但把双音代进立方项 $alpha _3 (A cos omega _1 t + A cos omega _2 t)^3$，展开交叉项 $3 alpha _3 A^3 cos ^2( omega _1 t) cos ( omega _2 t)$，利用三角积化和差 $cos ^2 omega _1 t = frac(1+ cos 2 omega _1 t, 2)$，当场炸出两个*三阶交调产物（IM3）*：
  $ 2 f_1 - f_2 = 2(2421) - 2422 = bold(2420 "MHz" quad ( "正中你的接收信道靶心！" )) $
  $ 2 f_2 - f_1 = 2(2422) - 2421 = 2423 "MHz" $
- *盯紧振幅幂次 $A^3$*！基波输出功率正比于 $A^2$（输入每涨 $+1 "dB"$，基波输出涨 $+1 "dB"$，斜率 $1:1$）；而 IM3 输出功率正比于 $(A^3)^2 = A^6$（*输入每涨 $+1 "dB"$，IM3 疯涨 $+3 "dB"$，相对基波追近 $+2 "dB"$，斜率 $3:1$！*）。如图 3(b) 所示，把两条虚线往右上延长相交的虚拟输入功率就是*输入三阶截点（IIP3）*，无需画图爬高功率，在任意小信号功率 $P_( "in" )$ 测一拍基波与 IM3 落差 $Delta P = P_( "fund,out" ) - P_( "IM3,out" ) ( "dBc" )$，一行心算立得：
  $ "IIP3" _( "dBm" ) = P_( "in,dBm" ) + frac( Delta P_( "dBc" ), 2) $
]


级联链路的等效线性度恰与 Friis 噪声公式针锋相对（线性电压/功率倒数叠加）：

$ frac(1, A_( "IIP3,tot" )^2) approx frac(1, A_( "IIP3,1" )^2) + frac(G_1, A_( "IIP3,2" )^2) + frac(G_1 G_2, A_( "IIP3,3" )^2) + dots.c $

看分子里的 *$G_1$*！前级 LNA 增益 $G_1$ 每放大 $10 "dB"$，砸向后级混频器的干扰功率就放大 $10$ 倍，把混频器限制的等效输入截点直接*拉低 $10 "dB"$*！*高增益救噪声、低增益保线性度*——这就是贯穿整部射频设计史的核心平衡木。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.2 · 无线接收前端的 Friis 总噪声系数、级联 IIP3 与无杂散动态范围（SFDR）]]

某 $20 "MHz"$ 带宽 Wi-Fi 接收前端依次由三级串联：① 片外开关+滤波器（插损 $1.5 "dB"$，无源线性度极高 $"IIP3" _1 -> infinity$）；② LNA（功率增益 $G_2 = +16.0 "dB"$，$"NF" _2 = 2.0 "dB"$，$"IIP3" _2 = -2.0 "dBm"$）；③ 混频器（功率增益 $G_3 = +6.0 "dB"$，$"NF" _3 = 11.0 "dB"$，$"IIP3" _3 = +10.0 "dBm"$）。求：(a) 天线口总噪声系数 $"NF" _( "tot" )$ 与最小可检测噪底 $"MDS"$（$0 "dB"$ SNR 处噪底功率）；(b) 天线口级联总 $"IIP3" _( "tot" )$ 与无杂散动态范围 $"SFDR" = frac(2, 3) ( "IIP3" _( "tot" ) - "MDS" )$。

*解：*

(a) 全部化为线性倍率：$F_1 = 10^(0.15) = 1.413, G_1 = 1\/1.413 = 0.7079$；$F_2 = 10^(0.20) = 1.585, G_2 = 10^(1.60) = 39.81$；$F_3 = 10^(1.10) = 12.59$。代入 Friis 公式：

$ F_( "tot" ) = 1.413 + frac(1.585 - 1, 0.7079) + frac(12.59 - 1, 0.7079 times 39.81) = 1.413 + 0.826 + 0.411 = 2.650 $

$ "NF" _( "tot" ) = 10 log _(10)(2.650) = bold(4.23 "dB" ) $

$20 "MHz"$ 带宽（$10 log _(10)(2 times 10^7) = 73.01 "dB" dot "Hz"$）下的天线输入等效热噪底：

$ "MDS" = -174.0 + 73.01 + 4.23 = bold(-96.76 "dBm" ) $

(b) 核算级联线性度（以 $1 "mW"$ 为基准化线性功率 $P_( "IIP3" ) = 10^( "dBm" \/10)$：$P_( "IIP3,2" ) = 10^(-0.2) = 0.6310 "mW"$，$P_( "IIP3,3" ) = 10^(1.0) = 10.0 "mW"$）：

$ frac(1, P_( "IIP3,tot" )) = 0 + frac(G_1, P_( "IIP3,2" )) + frac(G_1 G_2, P_( "IIP3,3" )) = frac(0.7079, 0.6310) + frac(0.7079 times 39.81, 10.0) = 1.122 + 2.818 = 3.940 "mW" ^(-1) $

$ P_( "IIP3,tot" ) = 0.2538 "mW" => "IIP3" _( "tot" ) = 10 log _(10)(0.2538) = bold(-5.95 "dBm" ) $

$ "SFDR" = frac(2, 3) [-5.95 - (-96.76)] = frac(2, 3) (90.81) = bold(60.54 "dB" ) $

*工程点评：* 细品 (b) 里的两项分母贡献（$1.122$ vs *$2.818$*）：尽管混频器自身的 $"IIP3" _3 = +10 "dBm"$ 比 LNA 高了整整 $12 "dB"$，但被 LNA 的 $16 "dB"$ 增益放大后，*反而是后级混频器成了整机线性度的头号瓶颈*！这也是所有现代接收机都必须在 LNA 上装高低增益可调挡位（AGC）：弱信号开高增益抢灵敏度，强阻塞临近时果断切低增益保线性度。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.4 本章小结与梯度练习

- *阻抗匹配与 Smith Chart*：高速射频走线与波长同级，共轭匹配 $Z_L = Z_S^* = 50 Omega$ 消除驻波反射并提取最大可用功率；L 型 LC 借 $Q = sqrt(R_P\/R_S - 1)$ 串并互化实现零热耗阻抗缩放。
- *片上无源器件现实*：受趋肤效应与导电硅衬底涡流拖累，片上螺旋电感 $Q$ 仅约 $10 tilde.op 18$ 且存在自谐振上限 $f_( "SR" )$，占面积极大。
- *噪声 vs 线性度博弈*：Friis 公式要求第一级高增益、零前置损耗以压低 $"NF" _( "tot" )$；双音 IM3 以 $3:1$ 陡坡增长（$"IIP3" = P_( "in" ) + Delta P\/2$），前级高增益反而压低级联 $"IIP3" _( "tot" )$。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.1]] #h(5pt) *（直觉：把带通滤波器放到 LNA 后面行不行？）* 既然片外声表带通滤波器（SAW）放在天线与 LNA 之间会平白恶化 $1.5 "dB"$ 整机噪声系数，那我干脆把这只滤波器挪到 LNA 后面，让 LNA 直接接天线好不好？会捅出什么大篓子？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.2]] #h(5pt) *（直觉：为什么 $1 "-dB"$ 压缩点 $P_(1 "dB" )$ 总比 $"IIP3"$ 低约 $9.6 "dB"$？）* 在理想三阶弱非线性系统中，无需重测就能用 $P_(1 "dB" ) approx "IIP3" - 9.6 "dB"$ 快速互推。当大信号输入把放大器推过 $P_(1 "dB" )$ 时，实际电路发生了什么？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.3]] #h(5pt) *（直觉：无源电容品质因数 vs 片上电感品质因数）* 在 $2.4 "GHz"$ 片上 LC 谐振槽中，MIM/MOM 金属电容的 $Q_C$ 通常高达 $60 tilde.op 100$，而螺旋电感的 $Q_L$ 只有 $12$。整个并联 LC 谐振腔的总有载 $Q_( "tank" )$（满足 $frac(1, Q_( "tank" )) = frac(1, Q_L) + frac(1, Q_C)$）由谁说了算？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.4]] #h(5pt) *（数值计算：回波损耗 $S_(11)$ 与反射功率占比）* 某芯片射频输入口实测阻抗偏到了 $Z_( "in" ) = 75 Omega$（纯实数，系统源阻抗 $Z_0 = 50 Omega$）。求电压反射系数 $Gamma$、回波损耗 $S_(11)$（dB），以及有多少百分比的入射功率被弹了回去？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.5]] #h(5pt) *（数值计算：双音测试秒算 IIP3）* 向某接收机同时注入两个功率均为 $P_( "in" ) = -30.0 "dBm"$ 的邻道双音，在输出频谱上测得单根基波功率为 $-12.0 "dBm"$，紧邻的三阶交调分量 IM3 功率为 $-64.0 "dBm"$。求该接收机的增益与输入三阶截点 $"IIP3"$（dBm）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.6]] #h(5pt) *（排查：频率一上 6 GHz 电感突然“失效”）* 实习生为了在 $5.8 "GHz"$ Wi-Fi 频段获得更高感抗，把一颗原本用于 $900 "MHz"$ 的多匝大螺旋电感（标称 $12 "nH"$，匝间寄生电容 $C_p = 95 "fF"$）直接放进了 $5.8 "GHz"$ LNA 负载槽里，结果仿真发现增益暴跌且相位反了 $180 degree$。请算出这颗电感的自谐振频率揭开谜底。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.1]] #h(5pt) 挪到 LNA 后面虽然救回了 $1.5 "dB"$ 灵敏度，但全频段未经滤波的带外强干扰（例如紧邻的蜂窝发射机 $+23 "dBm"$ 强信号）会毫无阻拦地直接砸进 LNA 栅极，*当场把 LNA 顶进深饱和压缩（彻底阻塞失聪）*！只有当 LNA 具备极高线性度或片上自带高 Q 陷波滤波时才敢做无片外 SAW 架构。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.2]] #h(5pt) 三阶负项 $alpha _3 < 0$ 同时制造两件事：对单音产生 $frac(3, 4) alpha _3 A^3$ 基波压缩（增益跌掉 $1 "dB"$ 即缩至 $0.891$ 倍时对应 $P_(1 "dB" )$），对双音产生 $frac(3, 4) alpha _3 A^3$ 三阶交调（外推追平线性基波 $alpha _1 A$ 时对应 $"IIP3"$）。两者代数比值固定为 $frac(A_(1 "dB" )^2, A_( "IIP3" )^2) = 0.145 => 10 log _(10)(0.145) approx bold(-9.6 "dB" )$！越过 $P_(1 "dB" )$ 后放大器摆幅削顶，增益塌陷且对弱信号产生交叉调制与阻塞。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.3]] #h(5pt) 由倒数并联木桶公式 $frac(1, Q_( "tank" )) = frac(1, 12) + frac(1, 80) approx frac(1, 10.4)$，*$85%$ 以上的能量损耗完全由低 $Q$ 的片上螺旋电感这根最短的木板决定*！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.4]] #h(5pt) $Gamma = frac(75 - 50, 75 + 50) = frac(25, 125) = bold(0.20)$；$S_(11) = 20 log _(10)(0.20) = bold(-13.98 "dB" )$（满足工程常用的 $S_(11) < -10 "dB"$ 门线）；反射功率占比为 $| Gamma |^2 = 0.20^2 = bold(4.0%)$（$96%$ 的入射功率顺利送入芯片）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.5]] #h(5pt) 功率增益 $G = -12.0 - (-30.0) = bold(+18.0 "dB" )$；输出端基波与 IM3 落差 $Delta P = -12.0 - (-64.0) = 52.0 "dBc"$，故 $"IIP3" = -30.0 + frac(52.0, 2) = bold(-4.0 "dBm" )$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.6]] #h(5pt) 自谐振频率 $f_( "SR" ) = frac(1, 2 pi sqrt(12 times 10^(-9) times 95 times 10^(-15)) ) approx bold(4.71 "GHz" )$！工作频点 $5.8 "GHz" > f_( "SR" )$，这颗大线圈在 $5.8 "GHz"$ 下早已越过自谐振点*变成了纯容性电抗*，再跟谐振电容并在一起永远不可能谐振！高频段必须换用圈数少、走线短的小感值高 $Q$ 电感（如 $0.6 tilde.op 1.2 "nH"$，$f_( "SR" ) > 18 "GHz"$）。]



#pagebreak()

= 第 2 章 射频接收核心：源极电感退化 LNA、下变频混频器与 LO Reciprocal Mixing


#context [#metadata((id: "rf.lna-design", vol: "vol4", volume: "卷四 射频前端", chapter: "第 2 章 射频接收核心：源极电感退化 LNA、下变频混频器与 LO Reciprocal Mixing", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/rf.lna-design")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.lna-design ↗]]]]
第一章的 Friis 级联公式已经给接收机最前排的第一颗有源模块下达了近乎苛刻的军令状：*低噪声放大器（Low-Noise Amplifier, LNA）* 必须同时办成两件看似水火不容的大事——
1. 对门外的 $50 Omega$ 天线传输线交出一份老老实实的 *$50 Omega$ 纯实数输入阻抗*（$S_(11) < -15 "dB"$，不准把微弱电磁波弹回去）；
2. *绝对不准使用物理 $50 Omega$ 电阻做终结匹配*——因为一旦在栅极并上一只 $50 Omega$ 真实电阻，它自己产生的热噪声直接与信号源内阻平起平坐，外加信号电流被分走一半，噪声系数从原理下限上就先废到了 $3 "dB"$ 以上（实际往往 $5 tilde.op 6 "dB"$）！

不用物理电阻，怎么在一根纯容性栅极（$Z_( "gate" ) = frac(1, j omega C_("gs"))$）的 MOS 管门口，凭空变出一个*“既能吸收电磁波信号功率、自己却绝不发烧产热噪”的 $50 Omega$ 等效实部电阻*？答案是射频 CMOS 电路史上最令人拍案叫绝的经典拓扑——*源极电感退化共源共栅 LNA（Inductively Source-Degenerated Cascode LNA）*。

== 2.1 源极电感退化 LNA：三行 KVL 变出零热噪声 $50 Omega$ 的魔法

观察图 4(a) 的电路：仅仅在输入共源管 $M_1$ 的源极与地之间垫了一只仅零点几纳亨的小电感 $L_s$（甚至直接白嫖封装键合金线 Bondwire 的寄生电感！），再在栅极串一只调谐电感 $L_g$，上方叠一只共栅管 $M_2$ 屏蔽讨厌的栅漏电容 $C_("gd")$。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v4_4-lna-inductive-degen.svg", width: 98%),
    caption: [源极电感退化 Cascode LNA：虚部谐振相消与零热噪声 50 Ω 实部推导]
  )
]


很多初学者第一次看到它的输入阻抗公式 $Z_( "in" )(s) = s(L_g + L_s) + frac(1, s C_("gs")) + frac(g_m, C_("gs")) L_s$，脑子里都会蹦出同一个大问号：*“电路里全是电感和电容这种纯虚部元件，最后那一项没有频率 $omega$、如假包换的实电阻 $frac(g_m, C_("gs")) L_s$ 到底是从哪儿冒出来的？！”* 让我们跟着一股测试电流走三步，亲眼见证虚部负负得正的奇迹！

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么电容的 $-90 degree$ 碰上电感的 $+90 degree$，就能消掉频率 $omega$ 变出纯实部电阻？*]

从栅极往里注入一股角频率为 $omega$ 的测试小信号电流 $i_( "in" )$（忽略被共栅管屏蔽的微小 $C_("gd")$）：
1. *算栅源电容 $C_("gs")$ 攒出的控制电压 $v_("gs")$*：全部输入电流 $i_( "in" )$ 穿过串联电感 $L_g$ 后流进栅源电容 $C_("gs")$，电容把电流积分成栅源电压（注意分母里的 *$j omega$*，相位滞后 $-90 degree$）：
   $ v_("gs") = frac(i_( "in" ), j omega C_("gs")) $
2. *算汇入源极电感 $L_s$ 的总电流*：MOS 管受 $v_("gs")$ 指挥，从漏极抽下放大后的沟道电流 $i_d = g_m v_("gs") = frac(g_m, j omega C_("gs")) i_( "in" )$。在源极节点，栅极流过来的 $i_( "in" )$ 与漏极流下来的 $i_d$ 汇合，*一起流过底部源极电感 $L_s$*！电感两端的压降要乘以感抗 *$+j omega L_s$*（相位超前 $+90 degree$）：
   $ v_("Ls") = (j omega L_s) dot (i_( "in" ) + i_d) = j omega L_s i_( "in" ) + (j omega L_s) dot ( frac(g_m, j omega C_("gs")) i_( "in" )) $
3. *见证 $j omega$ 与 $frac(1, j omega )$ 奇迹相消！* 看上式最后那一项括号：分子里的 $+j omega$ 跟分母里的 $j omega$ *干脆利落地约成了 $1$*！把从栅极到地的三段串联电压（$v_("Lg") + v_("gs") + v_("Ls")$）加起来除以 $i_( "in" )$：
   $ Z_( "in" )(j omega ) = frac(v_( "in" ), i_( "in" )) = underbrace(j omega (L_g + L_s) + frac(1, j omega C_("gs")) , "电抗虚部（谐振时为" 0 "）" ) + underbrace( frac(g_m L_s, C_("gs")) , "零热噪实部" omega _T L_s) $
- *物理直觉与自检*：源极电感自己并不把电能烧成焦耳热（所以不附加 $4 k T R$ 热噪声），它只是利用跨导放大电流流过电感产生的*同相反电动势*，稳稳接住了入射电磁波并把能量转交给沟道受控源！设计只剩极其清爽的两步解耦动作：
  - *第一步定 $L_s$ 锁死 $50 Omega$ 实部*：令 $frac(g_m, C_("gs")) L_s = omega _T L_s = R_S = 50 Omega => L_s = frac(R_S, omega _T)$；
  - *第二步定 $L_g$ 谐振消光虚部*：令 $omega _0^2 (L_g + L_s) C_("gs") = 1 => L_g = frac(1, omega _0^2 C_("gs")) - L_s$！
  更妙的是，在串联谐振点上，栅源电容两端分到的信号电压还被串联回路被动放大了 *$Q_( "in" ) = frac(1, 2 omega _0 R_S C_("gs"))$ 倍*——还没进晶体管沟道就先免费赚了几倍无噪声电压增益，一举达成*同时功率匹配与最低噪声匹配（Simultaneous Noise and Power Match）*，噪声系数轻松压到 *$1.3 tilde.op 2.2 "dB"$*！
]


=== 为什么绝对省不得上面那颗共栅管 $M_2$？

既然电源只有 $1.0 tilde.op 1.2 "V"$，有同学想把上面的 Cascode 共栅管 $M_2$ 删掉省压降。千万别干！没有 $M_2$ 低输入阻抗（$1\/g_("m2")$）死死摁住 $M_1$ 的漏极电位，漏极高 Q LC 谐振槽在某频段呈现感性阻抗时，会顺着栅漏寄生电容 $C_("gd")$ 在栅极反射出*实实在在的负实部电阻*，不仅毁掉反向隔离度（$S_(12)$ 泄漏本振辐射），还会让 LNA 当场变成一颗失控发射干扰波的非法振荡器！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 2.1 · $5.0 "GHz"$ Wi-Fi 源极电感退化 LNA 电感与输入被动升压增益手算]]

设计工作在 $f_0 = 5.00 "GHz"$（$omega _0 = 3.1416 times 10^(10) "rad/s"$）的 $50 Omega$ 源极退化 Cascode LNA（理想无损电感手算初值）。输入管偏置后测得 $g_m = 25.0 "mS"$、$C_("gs") = 200 "fF"$。(a) 求输入管本征截止频率 $f_T$、所需源极电感 $L_s$ 与栅极串联电感 $L_g$；(b) 求谐振时输入网络品质因数 $Q_( "in" )$ 以及整个 LNA 输入级在漏极短路输出下的有效跨导 $G_(m, "eff" )$！

*解：*

(a) 先求角截止频率 $omega _T$ 与 $f_T$：

$ omega _T = frac(g_m, C_("gs")) = frac(0.025 "S" , 200 times 10^(-15) "F" ) = 1.250 times 10^(11) "rad/s" => f_T = frac( omega _T, 2 pi ) = bold(19.89 "GHz" ) $

由实部匹配与串联谐振依次定出两颗电感：

$ L_s = frac(R_S, omega _T) = frac(50 Omega , 1.250 times 10^(11) "rad/s" ) = bold(0.400 "nH" ) $

$ L_g + L_s = frac(1, omega _0^2 C_("gs")) = frac(1, (3.1416 times 10^(10))^2 times 200 times 10^(-15)) = 5.066 "nH" => L_g = 5.066 - 0.400 = bold(4.67 "nH" ) $

(b) 匹配达成后，源内阻 $R_S = 50 Omega$ 与芯片等效实部 $50 Omega$ 串联总阻为 $2 R_S = 100 Omega$，故输入串联谐振回路的有载品质因数与被动栅源升压倍数为：

$ Q_( "in" ) = frac(1, omega _0 (2 R_S) C_("gs")) = frac(1, 3.1416 times 10^(10) times 100 times 200 times 10^(-15)) = bold(1.592) $

谐振时流入栅极电流 $i_( "in" ) = frac(v_( "in,port" ), R_S)$（相对芯片端口 $50 Omega$），输出沟道电流 $|i_( "out" )| = g_m |v_("gs")| = frac(g_m, omega _0 C_("gs")) |i_( "in" )| = frac( omega _T, omega _0) frac(|v_( "in,port" )|, R_S)$，若从天线开路电动势 $v_S$（分一半给端口）折算则有效总跨导：

$ G_(m, "eff" ) = frac(|i_( "out" )|, |v_S|) = g_m Q_( "in" ) = frac( omega _T, 2 omega _0 R_S) = frac(1.250 times 10^(11), 2 times 3.1416 times 10^(10) times 50) = bold(39.8 "mS" ) $

*工程点评：* 注意两个极富启发性的细节：① *$0.40 "nH"$* 恰好是一根长度约 $0.4 "mm"$ 的封装键合线（Bondwire，经验约 $1 "nH/mm"$）自带的电感量，实战中常常连片上 $L_s$ 螺旋面积都省了！② 看有效跨导公式 $G_(m, "eff" ) = frac(1, 2 R_S) frac(f_T, f_0)$：匹配好后 LNA 的总有效跨导居然只跟工艺速度比 $f_T \/ f_0$ 有关，约为 $25 "mS" times 1.59 = 39.8 "mS"$，被动串联谐振白送了近 $60%$ 的跨导放大！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.2 下变频混频器与 Reciprocal Mixing：本振裙边如何害死接收机？
#context [#metadata((id: "rf.mixers-downconversion", vol: "vol4", volume: "卷四 射频前端", chapter: "2.2 下变频混频器与 Reciprocal Mixing：本振裙边如何害死接收机？", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "rf.lo-phase-noise-mixing", vol: "vol4", volume: "卷四 射频前端", chapter: "2.2 下变频混频器与 Reciprocal Mixing：本振裙边如何害死接收机？", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/rf.mixers-downconversion")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.mixers-downconversion ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/rf.lo-phase-noise-mixing")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.lo-phase-noise-mixing ↗]]]]

LNA 把微弱的 $2.4 "GHz"$ 或 $5 "GHz"$ 射频信号干净放大了 $16 "dB"$，但我们不能直接拿一颗 $10 "GS/s"$ 的超高功耗 ADC 去硬采几 GHz 的载波——真正承载有用语音和数据调制包络的信道带宽其实只有 $1 tilde.op 20 "MHz"$！我们需要把高频信号原封不动地*搬移（Frequency Translation）*到 Low-IF 或 Zero-IF 基带去滤波和量化。

线性的电阻、电容、电感和线性放大器遵守“输入什么频率，输出就只能有什么频率”的铁律，永远搬不动频率。*要搬移频率，唯一数学途径是在时域做乘法（或利用大信号开关周期翻转极性）*：就是图 5(a) 所示的*混频器（Mixer）*！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v4_5-gilbert-reciprocal.svg", width: 98%),
    caption: [无源/Gilbert Mixer频谱搬移与本振相位噪声Reciprocal Mixing]
  )
]


=== 1. 有源 Gilbert Mixer vs 无源电流驱动开关混频器

用幅度足够大的本振（LO）方波驱动一对交叉差分开关管，等效于把射频电流每隔半个本振周期乘以 $+1$ 和 $-1$（方波傅里叶级数基波为 $frac(4, pi ) cos omega _( "LO" )t$）：

$ cos ( omega _( "RF" ) t) times frac(4, pi ) cos ( omega _( "LO" ) t) = frac(2, pi ) cos [( omega _( "RF" ) - omega _( "LO" ))t] + frac(2, pi ) cos [( omega _( "RF" ) + omega _( "LO" ))t] $

低通滤波器滤掉高频和频项 $( omega _( "RF" ) + omega _( "LO" ))$，就留下了干净的差频中频 $omega _( "IF" ) = | omega _( "RF" ) - omega _( "LO" )|$（理想到基带转换电压/电流系数含 $frac(2, pi ) approx -3.92 "dB"$ 开关折算因子）：
- *有源吉尔伯特双平衡混频器（Active Gilbert Cell）*：底下是跨导输入管（把 $v_( "RF" )$ 转成电流），中间叠四只本振开关转向管，顶上挂负载。优点是自带转换增益，缺点是在低压下叠了 3 层管子线性度紧巴巴，且*直流偏置电流直接流过本振开关管*——开关管剧烈的低频 *$1\/f$ 闪烁噪声*会直接灌进 Zero-IF 基带！
- *无源开关混频器（Passive Current-Driven Mixer，当代低压无线芯片绝对主力！）*：四只 MOS 开关管里*不流任何直流偏置电流（$I_( "DC" ) = 0$）*！由前级跨导级经隔直电容把纯交流射频电流推进无源开关桥，后面紧接基带跨阻放大器（TIA）虚地吸走电流——*既彻底消灭了混频开关管的 $1\/f$ 闪烁噪声，又给出极高的带内/带外线性度（IIP3）*，代价是要求 LO 驱动摆幅陡峭（常采用 $25%$ 占空比无重叠四相本振防 I/Q 串扰）。

=== 2. Reciprocal Mixing：连通《卷二 PLL》与《卷四 RF》的生死桥

初学者做系统预算时最容易犯一个致命错误：“我的锁相环已经把本振中心频率死死锁在了 $2400.000 "MHz"$，一赫兹都不偏，至于 $20 "MHz"$ 远端那点 $-120 "dBc/Hz"$ 的相位噪声裙边，能量那么小，管它干嘛？”

看看图 5(b) 发生的惨案吧！时域相乘对应*频域卷积*：混频器一视同仁地把射频端口上的*每一根谱线*都拿去跟本振频谱（中心针尖 + 两侧相噪裙边）做卷积复制！
- 当天空中只有你的微弱目标信号（$-90 "dBm"$）时，本振裙边确实低到看不见；
- 一旦隔着 $Delta f = 20 "MHz"$ 的邻近信道站着一个比你强 $60 "dB"$ 的*大功率合法干扰台（Blocker，$P_( "blk" ) = -30 "dBm"$）*，混频之后虽然这个干扰台的中心频率落在了中频 $+20 "MHz"$ 外（能被基带滤波器切掉），但它身上*完整复制了本振的相位噪声宽裙边*！裙边向左延伸 $Delta f = 20 "MHz"$ 处的那截尾巴，*正好一脚踩进你的 $0 "Hz"$ 目标基带通带正中央*，把原本安静的噪底瞬间顶高几十分贝，微弱信号当场窒息——这就是*Reciprocal Mixing*！

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *一行算式从阻塞指标直接推导出锁相环 VCO 的相位噪声硬军令状！*]

设目标微弱信号功率为 $P_( "sig" )$（dBm），频偏 $Delta f$ 处的强阻塞干扰功率为 $P_( "blk" )$（dBm），信道带宽为 $"BW"$（Hz），解调所需的最低信噪比为 $"SNR" _( min )$（dB）：
1. 强干扰把本振在 $Delta f$ 处的单边带相噪 $cal(L) ( Delta f)$（$"dBc/Hz"$）搬移进目标信道带宽 $"BW"$ 内，生成的总 Reciprocal Mixing 干扰噪声功率（dBm）精确等于：
   $ P_(n, "recip" ) = P_( "blk" ) + cal(L) ( Delta f) + 10 log _(10)( "BW" ) $
2. 要求有用信号比这团 Reciprocal Mixing 噪声至少高出 $"SNR" _( min )$：$P_( "sig" ) - P_(n, "recip" ) >= "SNR" _( min )$。
3. 移项立得无线通信标准定制 PLL 相位噪声的黄金母公式：
   $ cal(L) ( Delta f) <= P_( "sig" ) - P_( "blk" ) - "SNR" _( min ) - 10 log _(10)( "BW" ) quad ( "dBc/Hz" ) $
- *量纲自检*：右边前两项 $( "dBm" - "dBm" )$ 消成无量纲 $"dBc"$，减去无量纲 $"dB"$，再除以 $"Hz"$（$-10 log _(10) "BW"$），单位分毫不差正是 *$"dBc/Hz"$*！
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 2.2 · 从 GSM / 蜂窝邻道强阻塞指标反推 PLL VCO 相位噪声上限]]

某蜂窝物联网接收机信道带宽 $"BW" = 200 "kHz"$，解调要求最低信噪比 $"SNR" _( min ) = 9.0 "dB"$。标准测试规定：当目标信道输入微弱信号 $P_( "sig" ) = -99.0 "dBm"$ 的同时，在偏离 $Delta f = 3.0 "MHz"$ 处注入功率高达 $P_( "blk" ) = -26.0 "dBm"$ 的未调制连续波强阻塞源，接收机仍须正常解调（为给热噪声留余量，额外再扣 $3.0 "dB"$ 安全余量）。求锁相环本振在 $Delta f = 3.0 "MHz"$ 频偏处的相位噪声指标上限！

*解：*

先算带宽项：$10 log _(10)(200 times 10^3 "Hz" ) = 53.01 "dB" dot "Hz"$。
信号与强阻塞的悬殊功率差为 $P_( "sig" ) - P_( "blk" ) = -99.0 - (-26.0) = -73.0 "dB"$。
代入 Reciprocal Mixing 母公式（并计入额外的 $-3.0 "dB"$ 余量）：

$ cal(L) (3 "MHz" ) <= -73.0 - 9.0 - 53.01 - 3.0 = bold(-138.0 "dBc/Hz" ) $

*工程点评：* 看到 *$-138.0 "dBc/Hz" @ 3 "MHz"$* 这个冷酷无情的数字，回想一下《卷二》第 3 章例题 3.1 里的那颗面积小巧的环形振荡器（$1 "MHz"$ 处仅 $-92 "dBc/Hz"$，$3 "MHz"$ 处仅约 $-101.5 "dBc/Hz"$）——*足足差了 $36.5 "dB"$（功率差四千多倍）*！这就是为什么哪怕电感再占硅片面积，几乎所有蜂窝手机和 Wi-Fi 主收发机里的本振 VCO 都必须老老实实采用高 Q 螺旋电感 LC-VCO，没有丝毫讨价还价的余地！
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.3 本章小结与梯度练习

- *源极电感退化 LNA*：电容 $-90 degree$ 与源极电感 $+90 degree$ 借跨导电流相消频率，生成零物理热噪的等效实部 $"Re" (Z_( "in" )) = frac(g_m, C_("gs")) L_s = omega _T L_s = 50 Omega$，再由 $L_g$ 串联谐振归零虚部并被动抬升 $v_("gs")$，兼得低 NF 与功率匹配；必须保留 Cascode 管屏蔽 $C_("gd")$ 防自激。
- *混频与无源开关潮流*：时域乘本振方波实现频域搬移 $|f_( "RF" ) - f_( "LO" )|$；无源开关混频器零直流电流，根除 Zero-IF 致命的开关管 $1\/f$ 闪烁噪声。
- *Reciprocal Mixing 铁律*：强邻道阻塞卷积本振相噪裙边直接抬高目标基带噪底，迫使本振满足 $cal(L) ( Delta f) <= P_( "sig" ) - P_( "blk" ) - "SNR" _( min ) - 10 log _(10) "BW"$。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.1]] #h(5pt) *（直觉：为什么源极垫一只物理 $50 Omega$ 电阻做退化不行，非要垫源极电感 $L_s$？）* 在《卷一》第 1.3 节我们也学过源极电阻退化，同样能提高线性度。为什么在射频 LNA 输入匹配里严禁用源极物理电阻替代源极退化电感 $L_s$？给出两条物理理由。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.2]] #h(5pt) *（直觉：单平衡混频器 vs 双平衡混频器）* 如果混频器只用一对开关管（单平衡），本振端（LO）的大摆幅方波或馈通噪声会不会漏进射频/中频输出端？改用两组对称反接的开关对（双平衡）凭什么能抵消本振直通泄漏（LO-to-IF / LO-to-RF Feedthrough）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.3]] #h(5pt) *（直觉：无源混频器后面接什么？）* 电流驱动型无源开关混频器自身没有任何放大管，为什么不直接在它出口挂高阻电压缓冲器，而往往紧接一只低输入阻抗（虚地）的跨阻放大器（TIA）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.4]] #h(5pt) *（数值计算：$2.4 "GHz"$ LNA 键合线匹配）* 某 $2.40 "GHz"$ LNA 输入管在给定低功耗偏置下 $g_m = 18.0 "mS"$、$C_("gs") = 180 "fF"$。求匹配 $50 Omega$ 所需的源极电感 $L_s$（nH）与栅极串联总调谐电感 $L_g$（nH）。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.5]] #h(5pt) *（数值计算：Reciprocal Mixing 恶化噪底多少 dB？）* 某接收机信道带宽 $"BW" = 1.0 "MHz"$（原热噪底为 $-110.0 "dBm"$）。当偏离 $Delta f = 5 "MHz"$ 处出现一个 $P_( "blk" ) = -25.0 "dBm"$ 的强干扰时，本振在 $5 "MHz"$ 频偏处的相位噪声为 $cal(L) (5 "MHz" ) = -135.0 "dBc/Hz"$。求 Reciprocal Mixing 落入带内的噪声功率（dBm），以及叠加原热噪底后总有效噪底恶化了多少 dB？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.6]] #h(5pt) *（排查：Zero-IF 接收机被带外两个强台“联手暗算”——IP2 偶次失真）* Zero-IF 接收机没有中频滤波器，两个远在 $+50 "MHz"$ 与 $+50.5 "MHz"$ 的强干扰台（本身三阶交调在 $49.5\/51 "MHz"$ 根本落不进基带！），居然在混频器输出端 $0.5 "MHz"$ 基带里炸出了强干扰！请写出这两个频率通过哪种非线性阶数生出了 $0.5 "MHz"$，以及为什么理想全差分混频器本不该怕它、流片却中了招？]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.1]] #h(5pt) 一是源极物理电阻自身会产生剧烈的 $4 k T R_S$ 焦耳热噪声直接注入栅源输入回路，彻底毁掉噪声系数 NF；二是物理电阻上会吃掉 $I_( "DC" ) R_S$ 直流压降挤占低压净空，而理想电感的直流电阻近似为零（零直流压降）且自身不产生电阻热噪声。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.2]] #h(5pt) 单平衡结构中 LO 开关电流直接流向单侧负载，含有极强的本振基波馈通分量（若漏回天线会造成超标电磁辐射，若漏进 Zero-IF 会自混频产生巨大直流失调）；双平衡结构用两对反相驱动的差分开关交叉并联在输出端，两支路的纯 LO 馈通分量大小相等、极性相反，在对称差分输出端代数相消归零。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.3]] #h(5pt) 如果无源开关出口接高阻抗节点，前级跨导级与开关节点会产生大幅射频/基带电压摆动，把前级和开关管顶入强非线性区（恶化 IIP3）；紧接低阻虚地 TIA 能让开关两端始终钉在安静的共模电位附近*纯走电流不摆电压*，从而榨出无源混频器极高的阻塞线性度！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.4]] #h(5pt) $omega _T = frac(0.018, 180 times 10^(-15)) = 1.00 times 10^(11) "rad/s"$，故 $L_s = frac(50, 1.00 times 10^(11)) = bold(0.500 "nH" )$；在 $omega _0 = 2 pi times 2.40 times 10^9 = 1.508 times 10^(10) "rad/s"$ 下，$L_g + L_s = frac(1, (1.508 times 10^(10))^2 times 180 times 10^(-15)) = 24.43 "nH" => L_g = bold(23.93 "nH" )$（工程提示：$24 "nH"$ 片上太大，实际 $2.4 "GHz"$ 低功耗 LNA 会在栅源两端额外并联一只几百飞法的 MIM 辅助电容 $C_( "ex" )$ 压低 $omega _T$，把 $L_g$ 优雅缩回 $3 tilde.op 5 "nH"$ 甜点区！）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.5]] #h(5pt) $10 log _(10)(10^6) = 60.0 "dB" dot "Hz"$，故 Reciprocal Mixing 噪声功率 $P_(n, "recip" ) = -25.0 + (-135.0) + 60.0 = bold(-100.0 "dBm" )$（比原热噪底 $-110.0 "dBm"$ 整整高了 $10$ 倍！）。总噪底 $= 10 log _(10)(10^(-11.0) + 10^(-10.0)) = -99.59 "dBm"$，整机灵敏度当场*恶化了 $10.41 "dB"$*！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.6]] #h(5pt) $50.5 "MHz" - 50.0 "MHz" = bold(0.5 "MHz" )$，这是典型的*二阶交调失真（IM2，由输入三极管/混频开关的平方项 $alpha _2 x^2$ 拍频直接生出差频并穿透混频器非对称泄漏到基带，用二阶截点 $"IIP2"$ 衡量）*！理想全差分电路虽然理论上偶次项完全抵消（$"IIP2" -> infinity$），但真实流片存在开关管阈值随机失配（Pelgrom 失配）与本振占空比偏差，打破对称性把差模包络整流漏进基带，故高端 Zero-IF 蜂窝接收机均配备片上数字辅助 IIP2 栅偏微调校准。]



#pagebreak()

= 第 3 章 功率放大器、正交收发架构、链路预算与毫米波相控阵


#context [#metadata((id: "rf.power-amplifiers", vol: "vol4", volume: "卷四 射频前端", chapter: "第 3 章 功率放大器、正交收发架构、链路预算与毫米波相控阵", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/rf.power-amplifiers")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.power-amplifiers ↗]]]]
如果说接收机（LNA + 混频器）是在暴风雪夜里竖起耳朵听一根绣花针落地，那么发射机最末端的*射频功率放大器（Power Amplifier, PA）*就是站在山顶拿着大喇叭迎风呐喊——它是整部手机或基站里*毫无疑问的头号耗电巨兽*（一部手机打电话或高速上传数据时，单颗 PA 往往吞掉整套射频前端 $60% tilde.op 80%$ 的电池电量！）。

更棘手的是，现代 CMOS 晶体管电源电压只有 $1.2 tilde.op 1.8 "V"$（栅氧击穿红线卡死），怎么在 $50 Omega$ 天线上推得出数百毫瓦乃至数瓦的射频功率？而且现代 Wi-Fi 6/7 与 5G 采用的 OFDM 高阶调制信号，绝大多数时间平均功率比峰值低 $6 tilde.op 9 "dB"$（高峰均比 PAPR），传统功放一退回平均功率区效率就腰斩过半。本章我们就打通“PA 导通角与回退效率 → Zero-IF / Low-IF I/Q 收发架构 → 全链路系统预算 → 毫米波相控阵空间合成”这最后四块系统拼图。

== 3.1 射频功率放大器（PA）：Load-Pull 阻抗变换、导通角谱系与 Doherty 回退救赎

=== 1. 第一道破障：$1.2 "V"$ 低压电池怎么往 $50 Omega$ 天线送出 $+23 "dBm"$（$200 "mW"$）？

先算一笔让新手直冒冷汗的欧姆定律死账：假设电源 $V_( "DD" ) = 1.2 "V"$，扣除晶体管膝点压降 $V_( "knee" ) = 0.2 "V"$ 后，漏极正弦电压单边最大不削顶振幅只有 $V_( max ) = 1.0 "V"$。如果你直接拿这 $1.0 "V"$ 去推 $R_( "ant" ) = 50 Omega$ 天线，最大正弦输出功率只有：

$ P_( "direct" ) = frac(V_( max )^2, 2 R_( "ant" )) = frac(1.0^2, 2 times 50 Omega ) = 0.010 "W" = 10 "mW" quad (+10 "dBm" ！) $

离蓝牙长距或 Wi-Fi 要求的 $+23 "dBm"$（$200 "mW"$）整整差了 *$20$ 倍*！

*破局之道绝不是去共轭匹配功放的小信号输出内阻 $r_o$，而是采用“最佳大信号 Load-Pull 匹配（Load-Line / Load-Pull Match）”*！用片上或封装输出匹配变压器/LC 网络，把门外的 $50 Omega$ 天线在功放漏极处*向下阻抗变换*成一只极小的等效电阻 $R_( "opt" )$：

$ R_( "opt" ) = frac((V_( "DD" ) - V_( "knee" ))^2, 2 P_( "out,max" )) = frac(1.0^2, 2 times 0.20 "W" ) = bold(2.5 Omega ) $

让宽大的功率管同时吐出 $I_( max ) = V_( max )\/R_( "opt" ) = 0.40 "A"$ 大电流，在漏极凑足 $200 "mW"$ 后经无损阻抗升压变换送往 $50 Omega$ 天线！（这也顺带解释了为什么大功率基站或手机主 PA 常偏爱耐压更高的 GaAs / GaN / SOI 叠层工艺：漏极摆幅能拉到 $5 tilde.op 28 "V"$，$R_( "opt" )$ 越接近 $50 Omega$，阻抗变换损耗就越小！）

=== 2. A / B / AB / C 与开关类（E/F）功放：不让高电压与大电流同框！

晶体管自身白白烧成热量的瞬时功耗等于 *$p_( "diss" )(t) = v_( "DS" )(t) dot i_D(t)$*。想提高漏极效率 $eta = P_( "RF,out" ) \/ P_( "DC" )$（或计入前级驱动的功率附加效率 $"PAE" = frac(P_( "out" ) - P_( "in" ), P_( "DC" ))$），全部秘密都在图 6(a) 所示的一句话里：*想尽一切办法错开高电压与大电流同时出现的时间！*

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v4_6-pa-classes-backoff.svg", width: 98%),
    caption: [A / B / AB / E 类功放导通角波形与高 PAPR 信号回退效率塌陷及 Doherty 架构]
  )
]


- *A 类（导通角 $2 theta = 360 degree$）*：管子全程导通，线性度最好，但哪怕没信号也白烧满额静态电流，理论最高漏极效率天花板仅 *$eta _( max ) = 50%$*。
- *B 类 / AB 类（导通角 $180 degree tilde.op 210 degree$）*：偏置在阈值边缘，每只管子只导通半个正弦周期（电流大的半周漏压刚好荡到波谷，没电流的半周漏压才升到波峰！），理论峰值效率跃升至 *$eta _( max ) = frac( pi , 4) approx 78.5%$*（AB 类微开一点静态电流消除过零交越失真，兼顾高线性与高效率，是线性功放主力）。
- *E 类 / F 类开关功放*：彻底把晶体管当高速开关——靠负载谐振腔波形整形实现*零电压开关（ZVS：管子导通有电流时漏压恰好压在 $0 "V"$；关断有高压时电流严格为 $0$）*，理想无损理论效率逼近 $100%$（实战约 $65% tilde.op 80%$），但丢失了包络幅度线性度（需配极坐标 Polar / 异相 Outphasing 架构才能发幅度调制波）。

=== 3. 高峰均比（PAPR）功率回退效率崩塌与 Doherty 功放

在 5G / Wi-Fi 64-QAM / 256-QAM OFDM 调制中，几十个子载波偶尔同相叠加会冲出比平均功率高 $6 tilde.op 9 "dB"$ 的瞬时洪峰。为了不把洪峰削平造成星座图散架（EVM 超标），传统 B 类功放平时只能乖乖退在比峰值功率低 $6 "dB"$（电压幅度仅剩一半 $V_p = 0.5 thin V_( max )$）的平均功率处干活。此时由于输出射频功率正比于 $V_p^2$（缩水为 $1\/4$），而直流平均电流正比于 $V_p$（只缩水为 $1\/2$），B 类效率线性腰斩至 *$frac(78.5%, 2) approx 39.3%$*（A 类更是惨跌至 $50% \/ 4 = bold(12.5%)$）！

图 6(b) 展示了拯救全球 5G 基站电费账单的 *Doherty 功放*：并联一主（Carrier，AB 类）一辅（Peaking，偏在截止区以下的 C 类）两路功放，中间用 $lambda \/4$ 阻抗反相线耦合。在 $-6 "dB"$ 平均功率处，*辅助功放完全关断睡觉，主功放独自面对加倍的等效高负载阻抗 $2 R_( "opt" )$，提前把电压摆幅顶满到最高效率点（$-6 "dB"$ 处照样跑出近 $78.5%$ 第一个效率洪峰！）*；只有当信号冲向峰值包络时，辅助功放才自动醒来吐电流，通过有源 Load-Pull 把主功放看到的负载阻抗平滑拉回 $R_( "opt" )$，在 $0 "dB"$ 峰值处拉出第二个效率洪峰！


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.2 收发机架构演进：镜像幽灵、为什么必须分 I / Q 正交两路？
#context [#metadata((id: "rf.transceiver-architectures", vol: "vol4", volume: "卷四 射频前端", chapter: "3.2 收发机架构演进：镜像幽灵、为什么必须分 I / Q 正交两路？", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/rf.transceiver-architectures")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.transceiver-architectures ↗]]]]

把 LNA、混频器、PLL、滤波器与 ADC 组装成一颗完整接收机，历史上走过了从百年经典的*超外差（Superheterodyne）*到当代全集成单芯片之王*Zero-IF（Zero-IF / Direct-Conversion）与 Low-IF*的壮阔迁徙，如图 7(a) 所示。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v4_7-zeroif-link-phased.svg", width: 98%),
    caption: [Zero-IF / Low-IF IQ 收发架构、链路预算瀑布图与毫米波相控阵波束赋形]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么单路余弦混频分不清左右边带？I / Q 正交两路到底多记住了什么信息？*]

许多同学背了无数遍“正交解调 $I = cos , Q = - sin$”，却说不清少画一路 $Q$ 到底会死在哪里：
1. *超外差与单路混频的“镜像频率（Image）”盲区*：设本振固定在 $f_( "LO" ) = 2400 "MHz"$。如果你只用单路 $cos (2 pi f_( "LO" ) t)$ 混频取中频 $f_( "IF" ) = |f_( "RF" ) - f_( "LO" )| = 10 "MHz"$，请看两个截然不同的电台：
   - 右边上边带信号 *$f_( "sig" ) = 2410 "MHz"$*：$|2410 - 2400| = 10 "MHz"$；
   - 左边下边带干扰 *$f_( "img" ) = 2390 "MHz"$*：$|2390 - 2400| = 10 "MHz"$！
   因为实余弦函数满足偶对称 $cos (- Delta omega t) equiv cos (+ Delta omega t)$，*单路实混频直接把频差的正负符号弄丢了*！对称分布在 $f_( "LO" )$ 两侧的有用台与镜像干扰台在中频 $10 "MHz"$ 彻底叠成一团（就算把 $f_( "LO" )$ 直接设在信道正中间 $2410 "MHz"$ 做 Zero-IF，现代 QAM 信号自己的左半边负频谱和右半边正频谱并不对称，单路混频照样会把自己左右两半边折叠压碎自杀！）。传统超外差只能在混频前靠昂贵笨重的*片外高 Q 镜像抑制滤波器*提前砍掉 $2390 "MHz"$，根本无法单芯片集成。
2. *I / Q 正交两路的几何救赎*：想象一个在二维平面上转圈的指针——如果你只看它在 $X$ 轴上的投影（单路 $I = cos Delta omega t$），顺时针转（$- Delta omega$）和逆时针转（$+ Delta omega$）投影一模一样，根本分不出转向！但只要同时看它在 *$X$ 轴投影（同相支路 $I$）和 $Y$ 轴投影（正交 $90 degree$ 支路 $Q$）*，组合成复基带信号 $I(t) + j Q(t) = e^(+j Delta omega t)$，*逆时针正频率与顺时针负频率当场泾渭分明*！
- *Zero-IF（Zero-IF，$f_( "LO" ) = f_( "RF" )$）的代价清单*：直接一步搬到 $0 "Hz"$，彻底消灭了异频镜像干扰，省掉所有片外中频大滤波器（用片上有源低通滤波器即可选信道）！代价是 $0 "Hz"$ 附近有三只拦路虎：① 本振自混频引起*时变直流失调（DC Offset）*；② 混频与基带放大器的 *$1\/f$ 闪烁噪声与偶次失真 IP2*；③ I/Q 两路幅度失配 $Delta A\/A$ 与正交相位偏离 $90 degree$ 的误差 $Delta phi$（造成自身镜像泄漏，镜像抑制比 $"IRR" approx -10 log _(10)[ frac(( Delta A\/A)^2 + Delta phi _( "rad" )^2, 4) ]$）。若做窄带蓝牙/ZigBee，常把中频故意偏开 $1 tilde.op 2 "MHz"$ 做成*Low-IF*，轻巧绕开 $0 "Hz"$ 处的直流失调与 $1\/f$ 闪烁噪声重灾区！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.3 无线系统链路预算与 mmWave Phased Array（毫米波相控阵）突围
#context [#metadata((id: "rf.link-budget-system", vol: "vol4", volume: "卷四 射频前端", chapter: "3.3 无线系统链路预算与 mmWave Phased Array（毫米波相控阵）突围", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "rf.frontier-mmwave", vol: "vol4", volume: "卷四 射频前端", chapter: "3.3 无线系统链路预算与 mmWave Phased Array（毫米波相控阵）突围", pdf: "book/siliconpath-vol4-rf.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/rf.link-budget-system")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.link-budget-system ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/rf.frontier-mmwave")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[rf.frontier-mmwave ↗]]]]

=== 1. 从发射天线到接收解调的一张总账单（Link Budget）

站在系统架构师高度，判断两颗芯片隔着距离 $d$ 能不能通上话，只需按分贝加减算清四步收支账：
1. *接收端灵敏度红线（Sensitivity，$P_( "sens" )$）*：从室温热噪底 $-174 "dBm/Hz"$ 起步，加上信道带宽、整机噪声系数 $"NF" _( "tot" )$ 与基带解调所需最低信噪比 $"SNR" _( min )$：
$ P_( "sens,dBm" ) = -174.0 + 10 log _(10)( "BW" _( "Hz" )) + "NF" _( "tot" ) + "SNR" _( min ) $
2. *自由空间路径损耗（Friis 传输方程 FSPL）*：电磁波球面扩散加上波长接收孔径面积效应，自由空间衰减为：
$ "FSPL" _( "dB" ) = 20 log _(10)( frac(4 pi d, lambda ) ) $
3. *接收天线口实际到手功率*：$P_( "RX" ) = P_( "TX" ) + G_( "TX" ) + G_( "RX" ) - "FSPL" - L_( "env" )$。
4. *链路余量（Link Margin）*：$M_( "link" ) = P_( "RX" ) - P_( "sens" ) >= 10 tilde.op 15 "dB"$（留给墙体遮挡与多径衰落）。

=== 2. 毫米波相控阵（Phased Array）：接收 $+10 lg N "dB"$、发射 $+20 lg N "dB"$ 怎么来的？

往 5G 毫米波（$28 "GHz"$）、车载防撞雷达（$77 "GHz"$）与 6G 太赫兹进军时，我们看一眼上面的自由空间损耗公式 $"FSPL" prop (1\/ lambda )^2 prop f^2$：频率从 $2.8 "GHz"$ 升 $10$ 倍到 $28 "GHz"$，波长从 $10.7 "cm"$ 缩到 $1.07 "cm"$，单个全向天线的接收有效面积缩水 $100$ 倍——*同样距离平白无故多丢了 $20 "dB"$ 功率*，再加上低压 CMOS 单管在 $28 "GHz"$ 下单路饱和输出功率往往只有区区 $+12 tilde.op +15 "dBm"$！

力挽狂澜的救星恰恰也是*短波长*：半波长间距 $lambda \/2$ 在 $28 "GHz"$ 下只有 *$5.35 "mm"$*（在 $77 "GHz"$ 下仅 *$1.95 "mm"$*）！指甲盖大小的封装天线上就能整整齐齐排下 $N = 16$ 甚至 $64$ 颗天线阵元，组成图 7(b) 所示的*硅基相控阵（Phased Array）*！

- *接收相干阵列增益（$+10 log _(10) N "dB"$）*：对方向角 $theta$ 射来的平面波，相邻阵元存在路径程差 $Delta L = d sin theta$。片上每路移相器精确补偿反向相移后求和：$N$ 路有用信号*电压同相相加*（幅度 $times N$，信号功率 $times N^2$）；而 $N$ 路 LNA 各自独立不相关的热噪声则是*功率非相干相加*（总噪声功率仅 $times N$）！信噪比净赚 $N^2 \/ N = N$ 倍，即 *$+10 log _(10) N "dB"$*！
- *发射空间功率合成 EIRP（$+20 log _(10) N "dB"$）*：更过瘾的是发射端！当 $N$ 路功率完全相同的片上 PA 同时喂给 $N$ 颗天线并把相位拧齐指向目标方向时：① 总发射射频功率本身多了 $N$ 倍（$+10 log _(10) N "dB"$）；② $N$ 元天线阵列又把原本撒向四面八方的能量聚拢成了宽窄仅 $1\/N$ 的高指向性主波束（方向性增益再乘 $N$ 倍，再 $+10 log _(10) N "dB"$）！两者相乘，目标方向上的*等效全向辐射功率（EIRP）足足暴涨 $N^2$ 倍（$+20 log _(10) N "dB"$）*！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 3.1 · $28 "GHz"$ 16 阵元毫米波相控阵发射 EIRP 与 I/Q 镜像抑制比（IRR）计算]]

(a) 某 $28 "GHz"$ CMOS 硅基相控阵发射芯片包含 $N = 16$ 条独立射频通道，每路微型 PA 线性输出功率为 $P_( "PA" ) = +12.0 "dBm"$，单颗贴片天线单元增益为 $G_( "elem" ) = +4.0 "dBi"$（忽略馈线插损）。求 16 路同相波束合成后的总发射功率 $P_( "tot" )$ 与主瓣方向等效全向辐射功率 $"EIRP"$！(b) 若其 Zero-IF / Low-IF 正交调制器存在幅度失配 $Delta A \/ A = 2.0%$（$0.02$）以及相位正交误差 $Delta phi = 1.5 degree$（$0.02618 "rad"$），求镜像抑制比 $"IRR"$。

*解：*

(a) $N = 16$，对数增益 $10 log _(10)(16) = 12.04 "dB"$，$20 log _(10)(16) = 24.08 "dB"$：
- 16 路芯片总输出射频功率：$P_( "tot" ) = +12.0 + 12.04 = bold(+24.04 "dBm" ) quad ( approx 254 "mW" )$；
- 叠加上 $N = 16$ 阵列空间指向聚焦增益（$+12.04 "dB"$）与单阵元增益（$+4.0 "dBi"$）：

$ "EIRP" = P_( "PA" ) + G_( "elem" ) + 20 log _(10)(16) = 12.0 + 4.0 + 24.08 = bold(+40.08 "dBm" quad ( "等效" 10.2 "瓦全向巨炮！" )) $

(b) 代入小误差正交镜像抑制公式：

$ "IRR" approx -10 log _(10)[ frac(0.02^2 + 0.02618^2, 4) ] = -10 log _(10)[ frac(4.00 times 10^(-4) + 6.85 times 10^(-4), 4) ] = -10 log _(10)(2.71 times 10^(-4)) = bold(35.7 "dB" ) $

*工程点评：* 看清这两组数字背后的工程哲学：① 单颗低压 CMOS 小管子只发得出不起眼的 $16 "mW"$（$+12 "dBm"$），$16$ 颗联手在空间里相干聚焦，居然打出了等效 *$10.2 "W"$（$+40 "dBm"$）* 的定向电磁波能量束，一举补偿了毫米波的高路径损耗！② 裸模拟版图仅仅 $2%$ 幅度差与 $1.5 degree$ 相位歪斜，就会把 $"IRR"$ 卡在 $35.7 "dB"$，撑不住 256-QAM（往往要求 $>45 tilde.op 50 "dB"$），因此现代 Wi-Fi/5G 收发机开机自检时都会用数字基带自动跑一遍 *I/Q 不平衡复数补偿滤波*，轻松把 $"IRR"$ 推上 $55 "dB"$！
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.4 卷四收官小结与梯度练习

走完《卷四：射频前端》三章、12 个核心概念节点，你已经贯通了整座无线收发大厦：从 $50 Omega$ L 型阻抗变换与 Smith Chart、低 $Q$ 片上螺旋电感、Friis 噪声级联与 $3:1$ 双音 IIP3（第 1 章），到源极电感退化 LNA 零热噪实部魔术、无源混频与 LO Reciprocal Mixing（第 2 章），最后拿下 Load-Pull PA 与 Doherty 回退效率、Zero-IF I/Q 正交架构、全链路预算与毫米波相控阵波束赋形（第 3 章）。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.1]] #h(5pt) *（直觉：为什么不能拿共轭匹配去设计 PA 输出网络？）* 假设某射频功放晶体管自身大信号等效漏极小信号输出电阻高达 $r_o = 300 Omega$，而最大安全电压摆幅只有 $1.5 "V"$。如果你按小信号“最大功率传输定理”把天线匹配成 $300 Omega$ 给它当负载，会发生什么荒唐结果？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.2]] #h(5pt) *（直觉：Zero-IF 最怕的“本振漏到天线再反射回来”自混频）* 在 Zero-IF 接收机里，本振频率精确等于射频载波频率（$f_( "LO" ) equiv f_( "RF" )$）。如果少许本振信号逆向穿过 LNA 漏到天线上，被旁边移动的手掌反射回接收口，进入混频器跟本振自己相乘，会在基带产生什么致命干扰？为什么固定静态校准切不掉它？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.3]] #h(5pt) *（直觉：相控阵移相器 vs 真实时间延迟器 True-Time Delay）* 当毫米波相控阵既做得很宽（大孔径），信号带宽又高达 $2 "GHz"$（超宽带）时，如果每个阵元只用固定相移器 $Delta phi$ 而不加真实延时线（True-Time Delay），宽带信号两端的边频波束会发生什么怪象（Beam Squint 波束斜视）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.4]] #h(5pt) *（数值计算：接收灵敏度与通信距离倍增账）* 某 $2.4 "GHz"$ 物联网芯片信道带宽 $"BW" = 1.0 "MHz"$，总噪声系数 $"NF" = 5.0 "dB"$，解调门限 $"SNR" _( min ) = 10.0 "dB"$。(a) 求接收灵敏度 $P_( "sens" )$（dBm）；(b) 若保持发射功率不变，通过改用更低码率编码把解调门限降了 $6.0 "dB"$，在理想自由空间无遮挡传播下，最远通信距离 $d_( max )$ 能扩大几倍？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.5]] #h(5pt) *（数值计算：B 类功放 $6 "dB"$ 功率回退效率验证）* 理想 B 类功放（$V_( "knee" ) = 0$）在电源 $V_( "DD" )$ 下驱动最佳负载 $R_( "opt" )$：当输出正弦电压振幅为 $V_p$（$0 < V_p <= V_( "DD" )$）时，输出射频功率 $P_( "RF" ) = frac(V_p^2, 2 R_( "opt" ))$，半波整流电源供给直流功率 $P_( "DC" ) = V_( "DD" ) dot frac(V_p, pi R_( "opt" )) times 2$（双管推挽合计或单管半波 $I_( "DC" ) = frac(V_p, pi R)$ 对应负载 $P_( "RF" ) = frac(V_p^2, 2 R)$ 时注意系数：标准单端谐振 B 类基波电流幅值 $I_1 = I_( "peak" )\/2$，直流电流 $I_( "DC" ) = I_( "peak" )\/ pi => I_1 \/ I_( "DC" ) = pi \/2$，故 $P_( "RF" ) = frac(1, 2) V_p I_1 = frac( pi , 4) V_p I_( "DC" )$，而 $P_( "DC" ) = V_( "DD" ) I_( "DC" )$！）。据此写出 $eta (V_p)$ 表达式，并算出峰值处（$V_p = V_( "DD" )$）与功率回退 $6.02 "dB"$ 处（$V_p = 0.5 thin V_( "DD" )$）的效率百分比。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.6]] #h(5pt) *（排查：发射频谱两侧肩膀隆起“频谱再生 Spectral Regrowth”）* 一颗 Wi-Fi PA 在单音测试下输出 $+22 "dBm"$ 效率极高，但一旦换成 $20 "MHz"$ 宽带 64-QAM OFDM 调制信号推到平均功率 $+18 "dBm"$，频谱仪上原本陡峭干净的矩形信道两侧突然鼓起两片高高的“肩膀”，严重违背邻道泄漏比（ACLR）法规模板！请诊断物理成因及两种工程线性化对策。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.1]] #h(5pt) 若把负载配成 $300 Omega$，还没等电流跑起来，区区 $5 "mA"$ 小电流就把 $1.5 "V"$ 电压空间彻底撞穿削顶了，最大输出功率被卡死在可怜的 $frac(1.5^2, 2 times 300) = 3.75 "mW"$！小信号共轭匹配假定电源电压无限大，而在电压摆幅硬受限的 PA 里，必须按 Load-Pull 配低阻 $R_( "opt" ) = V_( max )^2 \/ (2 P_( max ))$ 才能同时用满最大电压摆幅和最大安全电流摆幅。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.2]] #h(5pt) $cos ( omega _( "LO" ) t) times cos ( omega _( "LO" ) t - phi _( "env" )(t)) = frac(1, 2) cos phi _( "env" )(t) + dots$，在 $0 "Hz"$ 基带直接生成随外界反射环境（手掌晃动、车辆走动）实时波动的*时变动态直流失调（Time-Varying DC Offset）*！出厂一次性静态失调校准完全跟不上它的实时跳变，必须依靠提高反向隔离度、让 VCO 工作在 $2 f_( "LO" )$（或 $frac(3, 2) f_( "LO" )$）错频分频避开同频耦合，并配合基带动态直流跟踪环路或高通微切口。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.3]] #h(5pt) 固定移相器在全频段给相同相角 $Delta phi$，但真正的空间波前补偿需要固定时间延迟 $Delta tau = frac(d sin theta , c)$，对应相角本应随频率正比变化 $Delta phi (f) = 2 pi f Delta tau$！用错定相角后，低端边频与高端边频的主瓣会指向略微不同的空间角度（像棱镜色散一样散开），造成超宽带边缘频率增益跌落（即*波束斜视 Beam Squint*），宽带大阵列必须在子阵级引入真实时间延迟（TTD）单元。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.4]] #h(5pt) (a) $P_( "sens" ) = -174.0 + 60.0 + 5.0 + 10.0 = bold(-99.0 "dBm" )$；(b) 灵敏度改善 $6.0 "dB"$ 意味着允许自由空间路径损耗 $"FSPL" = 20 log _(10)(4 pi d\/ lambda )$ 多承受 $+6.02 "dB"$，由 $20 log _(10)(d_2 \/ d_1) = 6.02 "dB"$ 解得最远通信距离恰好*翻 $2.0$ 倍*！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.5]] #h(5pt) 由 $P_( "RF" ) = frac( pi , 4) V_p I_( "DC" )$ 与 $P_( "DC" ) = V_( "DD" ) I_( "DC" )$ 相除，消去 $I_( "DC" )$ 立得极简公式：*$eta (V_p) = frac( pi , 4) frac(V_p, V_( "DD" ))$*。峰值 $V_p = V_( "DD" )$ 时 $eta = frac( pi , 4) approx bold(78.54%)$；功率回退 $6.02 "dB"$（电压减半 $V_p = 0.5 thin V_( "DD" )$）时 $eta = frac( pi , 8) approx bold(39.27%)$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.6]] #h(5pt) OFDM 峰值比均值高 $8 tilde.op 10 "dB"$，在 $+18 "dBm"$ 平均功率下瞬时洪峰冲向 $+27 "dBm"$，频繁撞进 PA 的幅度压缩（AM-AM）与相位畸变（AM-PM）强非线性区；信道内成百上千根子载波彼此发生三阶/五阶交调（IM3/IM5），交调产物溢出到信道两侧即形成*频谱再生（Spectral Regrowth）*。对策：① 适度功率回退或换 Doherty / 包络跟踪（Envelope Tracking）架构；② 在数字基带发射前端施加*数字预失真（Digital Predistortion, DPD）*，预先给信号乘上 PA 非线性的反函数把弯曲抵消拉直！]

#context [#metadata((vol: "vol4", pages: counter(page).final().first(), pdf: "book/siliconpath-vol4-rf.pdf", volume: "卷四 射频前端")) <sp-vol-meta>]
