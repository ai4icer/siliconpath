#set page(
  paper: "a4",
  margin: (x: 2.75cm, top: 2.65cm, bottom: 2.65cm),
  header-ascent: 34%,
  footer-descent: 34%,
  header: context {
    if counter(page).get().first() > 2 [
      #set text(size: 8.5pt, fill: rgb("#78716c"))
      SiliconPath 教材 · 卷五 数字与混合信号系统
      #h(1fr)
      从 CMOS 反相器到高速互连与全芯片签核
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
    #text(size: 10pt, fill: rgb("#c2410c"), weight: "bold", tracking: 0.8pt)[SILICONPATH TEXTBOOK · VOLUME V]
  ]
  #v(0.9cm)
  #text(size: 27pt, weight: "bold", fill: rgb("#0f172a"))[数字与混合信号系统]
  #v(0.65cm)
  #text(size: 13.5pt, fill: rgb("#57534e"))[从 CMOS 反相器到高速互连与全芯片签核 · 全 3 章]
  #v(1.4cm)
  #line(length: 36%, stroke: 1pt + rgb("#c2410c"))
  #v(0.9cm)
  #text(size: 10.5pt, fill: rgb("#78716c"))[问题驱动 · 物理直觉 · 慢镜头推导 · 例题精讲 · 梯度练习]
]
#pagebreak()
#outline(title: [目录], depth: 2, indent: 1.2em)
#pagebreak()
= 第 1 章 数字芯片的物理地基：CMOS 反相器、分布式互连延迟与 STA（Static Timing Analysis）


#context [#metadata((id: "digital.landscape", vol: "vol5", volume: "卷五 数字与系统", chapter: "第 1 章 数字芯片的物理地基：CMOS 反相器、分布式互连延迟与 STA（Static Timing Analysis）", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#context [#metadata((id: "digital.cmos-inverter-delay", vol: "vol5", volume: "卷五 数字与系统", chapter: "第 1 章 数字芯片的物理地基：CMOS 反相器、分布式互连延迟与 STA（Static Timing Analysis）", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.landscape")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.landscape ↗]]] #h(4pt) #link("https://ai4icer.github.io/siliconpath/#lesson/digital.cmos-inverter-delay")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.cmos-inverter-delay ↗]]]]
初学者刚从软件编程或布尔代数逻辑课走进芯片设计时，常常以为数字集成电路只是一个纯数学游戏：“1 就是高电平，0 就是低电平，写好几万行 Verilog always \@(posedge clk)，按下综合按钮就能变出每拍运算一次的处理器。”

只有当你把显微镜推到纳米硅片表面，才会看清震撼的物理真相：*世上根本没有天生的数字电路；每一颗数字逻辑门，本质上都是被推到强非线性开关极限去工作的模拟晶体管电路！* 当百亿颗晶体管以 $3 "GHz"$（每拍仅 $333 "ps"$！）的节拍同步冲锋时，头发丝千分之一细的铜导线会变成拖泥带水的分布式阻容泥潭，相邻平行走线会互相拉扯串扰，哪怕全芯片上亿条路径里只有*一条路径*晚到了 $20 "ps"$（或早到了 $15 "ps"$！），整颗价值数千万美元流片的 SoC 就会在测试台上死机崩溃。

本卷作为《SiliconPath》五卷体系的压轴之卷，带你从一颗最原子的 *CMOS 反相器* 出发，打通互连线物理、STA（Static Timing Analysis）、CDC（Clock-Domain Crossing）、供电完整性（PI）、SRAM 存储器、高速 SerDes 均衡与全芯片 RTL-to-GDSII / 数模混合签核闭环。

== 1.1 CMOS 反相器：为什么静态几乎零功耗，动态却死磕 $V_( "DD" )^2$？

为什么人类在尝试过双极型 TTL、NMOS 负载逻辑之后，最终把整座现代信息文明建立在了*互补金属氧化物半导体（CMOS，上 PMOS 拉高 + 下 NMOS 拉低）*这唯一一块基石之上？

看一眼图 1(a) 的电压传输曲线（VTC）就全明白了：

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v5_1-cmos-vtc-delay.svg", width: 98%),
    caption: [CMOS 反相器电压传输特性（VTC）、翻转短路电流与 RC 充放电延迟]
  )
]


- 当输入稳稳停在逻辑 '0'（$V_( "in" ) = 0 "V"$）时，底下 NMOS 彻底关断（$V_( "GS,n" ) = 0 < V_( "th" )$），顶上 PMOS 满导通把输出死死拽在 $V_( "DD" )$——*从电源到地之间被 NMOS 掐断，没有直流通路！*
- 当输入稳稳停在逻辑 '1'（$V_( "in" ) = V_( "DD" )$）时，顶上 PMOS 彻底关断，底下 NMOS 满导通把输出摁在 $0 "V"$——*从电源到地之间被 PMOS 掐断，同样没有直流通路！*

正是这“一开必有一关”的互补对称性，让百亿颗处于安静保持态的逻辑门*理想静态电流等于零*（仅剩亚阈值与栅极微观漏电 $I_( "leak" )$），否则芯片通电一秒钟就会气化！那么数字芯片动辄几十瓦的发热到底花在哪儿了？全花在了每一次 0 ↔ 1 翻转给负载电容 $C_L$ 充放电的*动态开关功耗*上：

$ P_( "tot" ) = underbrace( alpha dot C_L V_( "DD" )^2 f_( "clk" ), "动态充放电功耗（主力！）" ) + underbrace(V_( "DD" ) I_( "sc,avg" ), "翻转瞬间直通短路功耗" ) + underbrace(V_( "DD" ) I_( "leak" ), "静态亚阈值/栅漏电功耗" ) $

（式中 $alpha$ 为平均每周期产生完整充放电翻转的活动因子，时钟网每拍必翻故 $alpha _( "clk" ) = 1$，普通随机数据逻辑通常 $alpha approx 0.1 tilde.op 0.2$。）

#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *动态功耗公式 $alpha C_L V_( "DD" )^2 f$ 里为什么没有导通电阻 $R$？少掉的那一半能量去哪了？*]

这是数字 IC 面试必考的第一物理直觉题！每当输出从 $0 "V"$ 充到 $V_( "DD" )$：
1. *算电源 $V_( "DD" )$ 吐出了多少总能量*：无论顶部 PMOS 的导通电阻 $R_p$ 是大是小、充电波形是快是慢，最终要把电容 $C_L$ 充到 $V_( "DD" )$，流下电源轨的总电荷量永远固定等于 $Q = C_L V_( "DD" )$。恒压源 $V_( "DD" )$ 每吐出一份电荷 $d q$ 都做功 $V_( "DD" ) thin d q$，故电源在这次上升沿一共付出了：
   $ E_( "VDD" ) = integral _0^(C_L V_( "DD" )) V_( "DD" ) thin d q = C_L V_( "DD" )^2 $
2. *查电容肚子里存下了多少电场能*：高中物理告诉我们，充到 $V_( "DD" )$ 的电容器只存下了 $E_( "cap" ) = frac(1, 2) C_L V_( "DD" )^2$！*另外整整一半 $frac(1, 2) C_L V_( "DD" )^2$ 无论 $R_p$ 取多少欧姆，都在充电途中被 PMOS 沟道电阻实打实烧成了焦耳热！*
3. *看下半拍放电（$1 -> 0$）*：电源不再吐电荷，PMOS 关断，NMOS 把电容里刚才存下的那一半 $frac(1, 2) C_L V_( "DD" )^2$ 抽到地，又在 NMOS 沟道里烧成了焦耳热！
- *一升一降完整一轮合算*：恰好消耗电源 *$E_( "cycle" ) = C_L V_( "DD" )^2$*，跟晶体管内阻 $R$ 大小毫无关系（$R$ 只决定烧得急还是烧得慢，即传播延迟 $t_p approx ln (2) R_( "eq" ) C_L = 0.69 R_( "eq" ) C_L$）！也正因为电压带*平方项 $V_( "DD" )^2$*（调压调频 DVFS 时若把电压降到 $0.7$ 倍、频率同步降到 $0.7$ 倍，动态功耗瞬间骤降到 $0.7^3 approx bold(34%)$，省掉近三分之二电量！），压低供电电压才成了过去三十年低功耗芯片的头号法宝。
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.2 当导线比晶体管还慢：分布式 RC 平方灾难、Repeater 分段与邻线串扰
#context [#metadata((id: "digital.interconnect-rc-crosstalk", vol: "vol5", volume: "卷五 数字与系统", chapter: "1.2 当导线比晶体管还慢：分布式 RC 平方灾难、Repeater 分段与邻线串扰", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.interconnect-rc-crosstalk")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.interconnect-rc-crosstalk ↗]]]]

在微米级老工艺时代，晶体管开关慢如老牛，金属铝线宽大低阻，连线延迟可以忽略不计。然而到了 $28 "nm"$、$7 "nm"$ 乃至 $3 "nm"$ 时代，晶体管翻转只需几皮秒，金属互连线却被挤成了宽度仅十几纳米的细铜丝——横截面积剧减加上表面散射使单位长度电阻 $r$（$Omega \/ "μm"$）飙升，而紧密并排的侧壁又维持着可观的单位长度电容 $c$（$"fF" \/ "μm"$）。

把一根总长为 $L$ 的片上长金属线切成无数小段 $d x$ 级联，根据 *Elmore 分布式 RC 延迟定理*，信号走到末端达 $50%$ 阈值所需的固有传播延迟为：

$ t_( "wire" )(L) approx 0.38 thin R_( "wire" ) C_( "wire" ) = 0.38 thin (r L)(c L) = bold(0.38 thin r c thin L^2) $

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v5_2-elmore-repeater.svg", width: 98%),
    caption: [片上互连分布式 RC 延迟平方增长、Repeater 分段线性化与邻线耦合串扰]
  )
]


盯紧这个可怕的 *$L^2$（长度平方爆炸！）*：导线拉长 $10$ 倍（比如从 $0.4 "mm"$ 跨模块拉到 $4.0 "mm"$），总电阻翻 $10$ 倍，同时它自己背负的总寄生电容也翻 $10$ 倍——*互连延迟足足暴涨 $100$ 倍*！更糟的是图 2(b) 所示的*侧壁耦合串扰（Crosstalk）*：深亚微米金属线截面都是“又高又扁的刀片墙”，跟左右邻居之间的侧壁耦合电容 $C_c$ 往往占总电容的 $60%$ 以上！
- 如果你的受害线（Victim）本来安安静静停在 '0'，隔壁攻击线（Aggressor）突然以极陡斜率从 0 → 1 猛跳，耦合电容当场把受害线硬拽出一个正向假毛刺（Glitch），可能直接误触发触发器时钟端；
- 如果受害线正在从 0 → 1 努力爬坡，隔壁攻击线偏偏在同一纳秒反向从 1 → 0 猛砸，电容两端承受双倍电压变化 $plus.minus Delta V$——我们在《卷一》学过的*Miller 效应*幽灵重现，等效耦合电容翻倍成 *$2 C_c$*，直接让这条路径的真实延迟凭空暴增 $30% tilde.op 50%$！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.1 · $4 "mm"$ 跨核长连线的 Repeater 分段加速手算]]

某芯片顶层一根长 $L = 4.0 "mm"$ 的全局总线，单位长度电阻 $r = 50 Omega \/ "mm"$、单位长度电容 $c = 200 "fF/mm"$。(a) 计算不插任何缓冲器时的分布式导线本征延迟 $t_( "wire,raw" )$；(b) 若每隔 $1.0 "mm"$ 均匀切开插入一级缓冲中继器（共分成 $M = 4$ 段，每颗缓冲器自身本征加驱动等效延迟为 $t_( "buf" ) = 19.0 "ps"$），求分段后的总传输延迟及加速比！

*解：*

(a) 整根 $4.0 "mm"$ 长线总电阻 $R = 200 Omega$，总电容 $C = 800 "fF"$：

$ t_( "wire,raw" ) = 0.38 times 200 Omega times 800 "fF" = bold(60.8 "ps" ) $

（注：若在更底层细金属层 $r = 250 Omega \/ "mm"$，无缓冲延迟高达 *$304.0 "ps"$*，仅一根线就吃光 $3 "GHz"$ 整拍周期！）

(b) 以底层细金属线（$r = 250 Omega \/ "mm" , c = 200 "fF/mm"$，未分段延迟 *$304.0 "ps"$*）为例验算中继器奇效：切成 $M = 4$ 段每段 $1.0 "mm"$ 后，*每小段的导线延迟按 $1\/M^2 = 1\/16$ 骤降*为 $304.0 \/ 16 = 19.0 "ps"$！加上 4 颗缓冲器各自的 $19.0 "ps"$：

$ t_( "total,buffered" ) = 4 times (19.0 "ps" + 19.0 "ps" ) = bold(152.0 "ps" ) $

*硬生生多串了 4 级逻辑门，总延迟反而从 $304 "ps"$ 砍半到了 $152 "ps"$（整整快了 $2.0$ 倍）！*

*工程点评：* 这就是物理综合（Physical Synthesis）自动插 Buffer 的核心数学原理：缓冲器用高跨导有源管隔断了电阻与远端电容的连乘积，把恐怖的 $O(L^2)$ 平方曲线驯服成了温和的 $O(L)$ 线性直线（由微积分对 $M$ 求导立知，当每段导线 RC 延迟恰好约等于单颗缓冲器自身延迟时，总延迟取得全局理论最小值！）。
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.3 STA（Static Timing Analysis）：下一拍赶场的 Setup 与同一拍防窜的 Hold
#context [#metadata((id: "digital.static-timing-analysis", vol: "vol5", volume: "卷五 数字与系统", chapter: "1.3 STA（Static Timing Analysis）：下一拍赶场的 Setup 与同一拍防窜的 Hold", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.static-timing-analysis")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.static-timing-analysis ↗]]]]

一颗现代 SoC 里有上千万个 D 触发器（Flip-Flop）和数亿条组合逻辑路径。如果靠跑动态激励仿真去查时序，哪怕跑一百年也测不完亿万分之一的数据组合。工业界靠的是*静态时序分析（Static Timing Analysis, STA）*：完全不看电路算的是加法还是乘法，直接把整张网表当成一张有向带权图，用最坏/最快路径搜索一次性穷举核验每一个触发器门口的两道生死不等式！

对照图 3 的发射触发器（Launch FF1）与捕获触发器（Capture FF2），记时钟到达两颗触发器的时间差为*时钟偏斜（Clock Skew）$t_( "skew" ) equiv t_( "clk,cap" ) - t_( "clk,launch" )$*（捕获钟晚到为正），时钟自身周期不确定度为抖动 $t_( "jitter" )$：

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v5_3-sta-setup-hold.svg", width: 98%),
    caption: [STA（Static Timing Analysis）发射/捕获双路径：下一拍 Setup 与同一拍 Hold 时间窗]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *为什么 Setup 方程里有周期 $T_( "clk" )$，而 Hold 方程里完全没有 $T_( "clk" )$？*]

把数据传递想象成接力赛场上的鸣枪交棒，一辈子都不会再搞混这两个公式：
1. *建立时间检查（Setup Check —— 防跑得太慢，查“下一拍”上升沿！）*：
   - 第 $0$ 拍枪响（$t = t_( "clk,launch" )$），FF1 经内部钟到输出延迟 $t_("cq", max )$ 吐出新数据，穿过最漫长的一条组合逻辑慢路 $t_( "comb" , max )$，*必须在第 $1$ 拍捕获枪响（$t = t_( "clk,cap" ) + T_( "clk" )$）之前的 $t_( "setup" )$ 准备窗赶到 FF2 门口站稳*！
   - 用“允许最晚到达时刻”减去“实际到达时刻”，得到建立时间裕量（*$"Slack" _( "setup" ) >= 0$ 才合格*）：
     $ "Slack" _( "setup" ) = (T_( "clk" ) + t_( "skew" ) - t_( "jitter" )) - (t_("cq", max ) + t_( "comb" , max ) + t_( "setup" )) >= 0 $
   - *看清 $T_( "clk" )$*：芯片流片回来如果犯了 Setup 违例（比如差 $-100 "ps"$），你只要把系统时钟频率调低一点（把 $T_( "clk" )$ 从 $1000 "ps"$ 放宽到 $1200 "ps"$），裕量瞬间转正，*芯片还能降频救活*！
2. *保持时间检查（Hold Check —— 防跑得太快，查“同一拍”上升沿！）*：
   - 回到*第 $0$ 拍同一声枪响瞬间*！此时 FF2 正在努力把*上一拍传过来的老数据*锁进肚子，要求门口的老数据在捕获枪响之后还必须稳稳保持住至少 $t_( "hold" )$ 时间不准乱动！
   - 偏偏与此同时，FF1 听到同一声枪响已经吐出了*这一拍的新数据*！如果 FF1 到 FF2 之间连着一条几乎没逻辑门的*超短快路*（$t_("cq", min ) + t_( "comb" , min )$），新数据像子弹一样冲过来，赶在 FF2 还没关好门（$t_( "skew" ) + t_( "hold" )$）之前就把老数据冲垮覆盖了——当场发生*数据直通窜拍（Hold 违例）*！
   - 写出保持时间裕量（比较的是第 $0$ 拍同一个沿，所以*公式里压根没有 $T_( "clk" )$*！）：
     $ "Slack" _( "hold" ) = (t_("cq", min ) + t_( "comb" , min )) - (t_( "skew" ) + t_( "jitter,hold" ) + t_( "hold" )) >= 0 $
   - *毛骨悚然的推论*：一旦芯片流片犯了 Hold 违例，因为方程里根本不含 $T_( "clk" )$，*哪怕你把 1 GHz 主频降到 1 MHz 甚至每秒按一次手动按钮，每按一次同一拍的新数据照样冲垮老数据，整批晶圆当场报废，神仙难救！*
]


同时看清*时钟偏斜 $t_( "skew" )$ 的双刃剑属性*：正偏斜（$+t_( "skew" )$，让捕获钟晚到）在 Setup 方程带正号（相当于向下一拍合法借时间救长路径，称 *Useful Skew*），但在 Hold 方程带*负号*（晚关门更容易放进快数据，狠坑 Hold）！而且签核时：
- *Setup 最怕慢角*：重点盯 *SS 慢工艺 + 低电压 + 高温/低温反型最慢角*；
- *Hold 最怕快角*：重点盯 *FF 快工艺 + 高电压 + 晶体管最快温度角*，外加片上局部工艺涨落（OCV / AOCV / POCV 降额因子）！

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 1.2 · $1.0 "GHz"$ 数据通路的 Setup 与 Hold 双窗口签核核算]]

某 $1.00 "GHz"$（$T_( "clk" ) = 1000 "ps"$）同步路径：慢角下 $t_("cq", max ) = 85 "ps"$，$t_( "comb" , max ) = 755 "ps"$，$t_( "setup" ) = 50 "ps"$，周期抖动 $t_( "jitter" ) = 30 "ps"$；快角下同一对触发器间最短旁路 $t_("cq", min ) = 38 "ps"$，$t_( "comb" , min ) = 22 "ps"$，$t_( "hold" ) = 25 "ps"$（同一沿同源时钟快角偏斜不确定度计 $10 "ps"$）。若时钟树存在正偏斜 $t_( "skew" ) = +35 "ps"$（FF2 时钟晚到 $35 "ps"$）：(a) 分别计算 $"Slack" _( "setup" )$ 与 $"Slack" _( "hold" )$，判断哪一项违例；(b) 在不改时钟树的前提下，后端工具只需做怎样一步微调就能让两头同时过关？

*解：*

(a) 先核查慢角 Setup 裕量：

$ "Slack" _( "setup" ) = (1000 + 35 - 30) - (85 + 755 + 50) = 1005 - 890 = bold(+115 "ps" quad ( "宽裕通过 ✓" )) $

再核查快角 Hold 裕量：

$ "Slack" _( "hold" ) = (38 + 22) - (35 + 10 + 25) = 60 - 70 = bold(-10 "ps" quad ( "Hold 违例 ✗！" )) $

(b) 注意慢角 Setup 还富余整整 $+115 "ps"$，而快角短路径只差 $-10 "ps"$！后端布局布线工具只需在那条过快的短路径分支上*插入 1 颗最小尺寸延迟缓冲单元（Hold Delay Buffer，快角增延约 $20 "ps"$，慢角增延约 $45 "ps"$）*：
- 修复后快角 $"Slack" _( "hold" )' = -10 + 20 = bold(+10 "ps" >= 0)$（通过 ✓）；
- 修复后慢角 $"Slack" _( "setup" )' = +115 - 45 = bold(+70 "ps" >= 0)$（依然通过 ✓），双双完美收敛！

*工程点评：* 这正是数字后端物理实现每天都在自动执行百万次的 *Hold Fixing*：先全力优化关键长路径过 Setup，最后在快角违例的短路径里精准塞入微型 Delay Cell 垫平 Hold，同时严密监控不能把同节点分叉出去的长路径 Setup 垫爆。
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 1.4 本章小结与梯度练习

- *CMOS 能效根基*：互补截止实现近似零静态电流；每轮完整翻转耗能 $C_L V_( "DD" )^2$ 与沟道电阻无关，$V_( "DD" )^2$ 平方杠杆使动态调压调频（DVFS）成为最强省电武器。
- *互连 RC 与串扰*：分布式金属长线延迟按 $0.38 r c L^2$ 平方恶化，均匀插入中继缓冲器将其拉回线性 $O(L)$；相邻平行线侧壁耦合电容在反向同时翻转时因 Miller 效应倍增为 $2 C_c$。
- *STA 双生死线*：Setup 查下一拍最长慢路径（违例可降频暂救），Hold 查同一拍最短快路径（不含 $T_( "clk" )$，流片违例降频无效）；正 Skew 助 Setup 而损 Hold。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.1]] #h(5pt) *（直觉：为什么现代低功耗芯片越降电压，静态漏电占比反而越让人头疼？）* 为了降低动态功耗 $C_L V_( "DD" )^2 f$，设计师把电源电压从 $1.2 "V"$ 降到 $0.75 "V"$；为了不让门延迟 $t_p prop frac(C_L V_( "DD" ), (V_( "DD" ) - V_( "th" ))^ alpha )$ 慢得跑不动，工艺厂必须同步选用低阈值电压晶体管（LVT / ULVT，降低 $V_( "th" )$）。这会对待机睡眠时的亚阈值漏电流 $I_( "leak" ) prop 10^(-V_( "th" ) \/ S)$ 造成什么后果？后端如何兼顾速度与低漏电？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.2]] #h(5pt) *（直觉：两个触发器直接背靠背 Q → D 连在一起会不会 Hold 违例？）* 初学者常吓自己：“移位寄存器里 FF1 的输出 Q 连一颗与非门都没经过，直接连进 FF2 的 D（$t_( "comb" ) = 0$），这岂不是肯定犯 Hold 违例？”假设时钟无偏斜（$t_( "skew" ) = 0$），标准单元库设计师是怎么保证背靠背直连天然安全的？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.3]] #h(5pt) *（直觉：温度反转效应 Temperature Inversion）* 传统长沟道工艺越热越慢（高温迁移率下降）。但在 $28 "nm" \/ 7 "nm"$ 低电压（$0.75 "V"$）工艺下，为什么经常出现 *“$-40 degree "C"$ 低温反而比 $+125 degree "C"$ 高温更慢”* 的温度反转现象？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.4]] #h(5pt) *（数值计算：DVFS 立方省电账）* 某手机 AI 协处理器在高性能模式（$V_( "DD1" ) = 1.00 "V" , f_1 = 2.0 "GHz"$）下动态功耗为 $4.00 "W"$。切入后台语音唤醒模式时，供电降至 $V_( "DD2" ) = 0.60 "V"$、主频降至 $f_2 = 500 "MHz"$（翻转活动率与电容不变）。求此时的动态功耗为多少毫瓦（省电多少倍）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.5]] #h(5pt) *（数值计算：最高可运行主频 $f_( max )$ 与有用偏斜借时）* 某两级流水路径第一段最长组合延迟 $t_( "comb1" ) = 820 "ps"$，紧接的第二段最长组合延迟只有 $t_( "comb2" ) = 480 "ps"$。触发器参数均为 $t_("cq") = 60 "ps" , t_( "setup" ) = 40 "ps"$，抖动忽略。(a) 当时钟零偏斜（$t_( "skew" ) = 0$）时，系统极限最短周期 $T_( min )$ 是多少 ps？(b) 若利用 Useful Skew 故意把中间那颗触发器的时钟推迟 $+170 "ps"$（向宽裕的第二段借时间给第一段），新的极限最短周期 $T_( min )'$ 能缩到多少 ps（主频提升多少）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 1.6]] #h(5pt) *（排查：常温跑得好好的，一加邻道高翻转负载偶发计算错乱）* 一颗测试芯片单独跑 CPU 核全速 $1.5 "GHz"$ 连续一周零报错；但只要同时开启高吞吐 GPU 总线并行传输，CPU 就会偶发出现寄存器位翻转错码，将主频略降 $8%$（至 $1.38 "GHz"$）后故障消失。请给出两个最可能的物理根源。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.1]] #h(5pt) 室温下亚阈值摆幅 $S approx 70 tilde.op 85 "mV/dec"$，阈值电压 $V_( "th" )$ 每降低区区 $80 "mV"$，*关断亚阈值漏电流就会指数暴增 $10$ 倍*！工业界采用*多阈值混合综合（Multi-$V_t$）加电源门控（Power Gating）*：$90%$ 非关键路径用高阈值（HVT）管锁死漏电，仅在 $10%$ 卡脖子的时序关键长路径上点缀低阈值（LVT）快管，待机模块用高阈值头开关彻底切断供电轨。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.2]] #h(5pt) 标准单元库把触发器内部的建立/保持窗设计成确保*同一工艺角下触发器自身的最小钟到输出延迟恒大于自身保持时间（$t_("cq", min ) > t_( "hold" )$，例如 $t_("cq", min ) = 40 "ps"$ 而 $t_( "hold" ) = 15 "ps"$）*！因此在零偏斜下 Q → D 直连天然留有 $+25 "ps"$ 裕量，只有当时钟树做出了过大的正偏斜（$t_( "skew" ) > 25 "ps"$）时才会诱发背靠背 Hold 违例。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.3]] #h(5pt) 驱动电流取决于迁移率 $mu (T)$ 与过驱动电压 $(V_( "DD" ) - V_( "th" )(T))$ 的竞争：低温 $-40 degree "C"$ 下虽然迁移率变高，但阈值电压 $V_( "th" )$ 也显著升高（如升高 $80 "mV"$）；在低压 $V_( "DD" ) = 0.75 "V"$ 下，原本过驱动 $(V_( "DD" ) - V_( "th" ))$ 只有两三百毫伏，扣掉 $80 "mV"$ 后分母百分比重创远超迁移率增幅，导致*低压下低温反而更慢*，故先进工艺 STA 必须同时签核 $-40 degree "C"$ 与 $+125 degree "C"$ 两个温度极端角！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.4]] #h(5pt) $P_( "dyn2" ) = 4.00 "W" times ( frac(0.60, 1.00) )^2 times ( frac(0.50 "GHz" , 2.00 "GHz" ) ) = 4.00 times 0.36 times 0.25 = 0.360 "W" = bold(360 "mW" )$（功耗直降为原来的 $1\/11.1$）！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.5]] #h(5pt) (a) 零偏斜时被最慢的第一段卡脖子：$T_( min ) = 60 + 820 + 40 = bold(920 "ps" )$（$f_( max ) = 1.087 "GHz"$），此时第二段仅需 $580 "ps"$，白白闲置 $340 "ps"$；(b) 中间钟推迟 $+170 "ps"$ 后，第一段等效需求降为 $920 - 170 = 750 "ps"$，第二段由于发射钟晚了 $170 "ps"$（对第二段是 $-170 "ps"$ 负偏斜！）等效需求升为 $580 + 170 = 750 "ps"$，两段完美拉平在 *$T_( min )' = 750 "ps"$（主频飙升至 $1.333 "GHz"$，免费提速 $+22.6%$！）*。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 1.6]] #h(5pt) 降频 $8%$ 即恢复，铁证为*动态 Setup 边际违例*！由并发高活动模块诱发的两大真凶是：① *信号完整性（SI）密勒串扰延迟*：GPU 总线长平行线与 CPU 关键路径反向同拍翻转，耦合电容倍增 $2 C_c$ 拖慢了信号到达；② *供电完整性（PI）动态电压跌落（Dynamic IR / $L thin d i\/ d t$ Droop）*：GPU 突发抽流拉塌局部共享电源轨 $50 tilde.op 80 "mV"$，导致 CPU 逻辑门在低压下瞬间变慢越过 Setup 红线。]



#pagebreak()

= 第 2 章 时钟与跨时钟域、供电完整性、SRAM 存储器与 RTL-to-GDSII 签核流水线


#context [#metadata((id: "digital.clock-tree-cdc", vol: "vol5", volume: "卷五 数字与系统", chapter: "第 2 章 时钟与跨时钟域、供电完整性、SRAM 存储器与 RTL-to-GDSII 签核流水线", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.clock-tree-cdc")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.clock-tree-cdc ↗]]]]
第一章的 STA（Static Timing Analysis）有一个至关重要的隐含前提：*发射触发器与捕获触发器的时钟来自同一颗锁相环（或具有已知固定相位关系），工具才能算出确定的时钟偏斜 $t_( "skew" )$*。

然而一颗真实的现代手机或汽车 SoC 上绝不止一个时钟：CPU 跑在 $2.8 "GHz"$，DDR 内存控制器跑在 $1.6 "GHz"$，USB 接口跑在外部主机送来的独立 $480 "MHz"$，蓝牙低功耗唤醒核跑在独立的 $32.768 "kHz"$ 晶振上！两颗独立晶振哪怕标称频率一模一样，彼此的相位也在每分每秒不停滑移——当信号从时钟域 A 跨进毫无血缘关系的异步时钟域 B（*Clock Domain Crossing, CDC*）时，*异步数据跳变沿百分之百会在某一刻一脚踩进捕获触发器的 \[Setup, Hold\] 禁区窗口*！此时 STA 工具束手无策，如果不做专门的硬件隔离，芯片就会坠入神秘莫测、几个月才随机死机一次的*亚稳态（Metastability）*深渊。

== 2.1 CTS（Clock Tree Synthesis）、亚稳态指数寿命与格雷码异步 FIFO

在同一个同步时钟域内部，后端工程师用 H 树或平衡缓冲网格做*时钟树综合（Clock Tree Synthesis, CTS）*，尽量让时钟脉冲像齐步走的鼓点一样同一皮秒抵达几十万颗触发器，并在闲置分支入口插入无毛刺*集成时钟门控单元（ICG）*切掉空转时钟树功耗（时钟树常占数字总动态功耗的 $30% tilde.op 45%$！）。

而一旦跨越异步时钟域边界，我们面对的是图 4(a) 所示的物理宿命：当输入刚好在时钟沿采样瞬间卡在半高阈值时，触发器内部交叉耦合反相器就像一颗被轻轻推上*光滑对称双稳势垒峰顶*的小球——既不往左滚向 '0'，也不往右滚向 '1'，僵在中间非法半高电平迟迟不落！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v5_4-cdc-metastability-fifo.svg", width: 98%),
    caption: [CDC（Clock-Domain Crossing）亚稳态双稳势垒、双触发器同步器与格雷码异步 FIFO]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *两级触发器“打两拍（2-FF 同步器）”明明没拦住第一级进亚稳态，凭什么能把故障间隔推到几百亿年？以及为什么多比特总线严禁直接打两拍？*]

1. *亚稳态不可消灭，但能用一整拍等待时间把它“熬死”*：
   我们在《卷三》比较器一节推导过，交叉耦合锁存器脱离半高平衡点的正反馈电压增长按 $exp (t \/ tau )$ 指数发散！第一级触发器 FF_sync1 挨在异步门口，确实会偶尔踩中禁区陷入亚稳态；但我们*绝不把 FF_sync1 的输出直接喂给复杂组合逻辑分叉*，而是紧贴着它串上同一时钟域的第二级触发器 FF_sync2——强行给小球留出一整拍净恢复时间 $T_( "res" ) = T_( "clk" ) - t_( "setup" ) - t_("cq")$ 去滚下势垒峰顶！平均无故障工作时间（*MTBF*）服从惊人的指数暴涨公式：
   $ "MTBF" = frac( exp (T_( "res" ) \/ tau ), T_0 dot f_( "clk" ) dot f_( "data" )) $
   （其中 $tau$ 为触发器再生时间常数，先进工艺约 $8 tilde.op 15 "ps"$；$T_0$ 为孔径易感窗口常数。）只要 $T_( "res" ) \/ tau$ 超过 $35 tilde.op 45$，$e^(40) approx 2.35 times 10^(17)$ 就能把两次失误的平均间隔拉长到超过宇宙年龄！
2. *血泪禁令：为什么 8 位地址总线绝对不准“8 根线各自打两拍”过跨钟域？！*
   看图 4(b) 的反例：假设写指针从二进制 011（3）正常加一跳到 100（4）——*同一瞬间有 3 个比特同时翻转*！由于布线长度差几十飞秒与各触发器亚稳态滚落方向随机，接收时钟沿咔嚓一拍抓过去，第 2 位可能抓到了新值 1，第 1、0 位却还抓着旧值 11，拼出来一个天外来客般的*幽灵假地址 111（7）或 000（0）*！状态机瞬间跳飞死锁！
   - *唯一正道*：单比特慢控制信号才许用 2-FF 同步器（且源端必须先寄存消毛刺，脉冲快传慢需用电平翻转握手）；*多比特计数指针跨钟域必须先编码成“相邻两数永远只变 1 个比特”的格雷码（Gray Code）*！因为每次只有 1 根线在动，异步时钟无论怎么踩中它，抓到的要么是变化前的合法旧格雷码，要么是变化后的合法新格雷码，*在数学上绝对拼不出第三种假地址*——这正是全天下*异步 FIFO*（双口 RAM 存真实多比特数据，格雷码读写指针打两拍跨钟域判空判满）坚不可摧的基石！
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 2.1 · 单级裸接 vs 双级（2-FF）同步器的平均无故障寿命（MTBF）生死对比]]

某异步跨钟域接口接收时钟 $f_( "clk" ) = 500 "MHz"$（周期 $T_( "clk" ) = 2000 "ps"$），异步输入数据翻转率 $f_( "data" ) = 50 "MHz"$。触发器再生时间常数 $tau = 20 "ps"$，孔径窗口常数 $T_0 = 30 "ps"$，$t_( "setup" ) + t_("cq") = 100 "ps"$。(a) 若后级组合逻辑吃掉 $1500 "ps"$，只用 1 级触发器直接进逻辑（仅剩净恢复时间 $T_( "res1" ) = 2000 - 100 - 1500 = 400 "ps"$），求多久会死机一次？(b) 串入第 2 级同步触发器（无中间逻辑，净恢复时间涨至 $T_( "res2" ) = 2000 - 100 = 1900 "ps"$），MTBF 变成多少年？

*解：*

分母碰撞频率乘积恒为：$T_0 f_( "clk" ) f_( "data" ) = 30 times 10^(-12) "s" times 5 times 10^8 "Hz" times 5 times 10^7 "Hz" = 7.50 times 10^5 "s" ^(-1)$。

(a) 单级直进逻辑（$T_( "res1" ) \/ tau = 400 \/ 20 = 20.0$）：

$ "MTBF" _(1 "-FF" ) = frac(e^(20.0), 7.50 times 10^5) = frac(4.85 times 10^8, 7.50 times 10^5) approx bold(647 "秒" quad ( "开机不到" 11 "分钟必崩一次！" )) $

(b) 标准 2-FF 同步器（$T_( "res2" ) \/ tau = 1900 \/ 20 = 95.0$，$e^(95) approx 1.81 times 10^(41)$，$1 "年" approx 3.156 times 10^7 "秒"$）：

$ "MTBF" _(2 "-FF" ) = frac(1.81 times 10^(41), 7.50 times 10^5 times 3.156 times 10^7) approx bold(7.65 times 10^(27) "年" quad ( "宇宙年龄的五千亿亿倍！" )) $

*工程点评：* 多花仅仅*一颗触发器*的面积和一拍延迟，芯片寿命就从“十分钟死机一次的残次品”跃升为“到太阳熄灭都不会错一次的磐石系统”！在 $2 "GHz"$ 以上超高速时钟域（$T_( "clk" ) = 500 "ps"$）下若 $2 "-FF"$ 算出的 MTBF 不足百年，只需再多串一级做成 *3-FF 同步器*即可轻松达标。
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.2 Power Integrity (PI)：静态 IR 压降、L·di/dt 弹跳与多级去耦目标阻抗
#context [#metadata((id: "digital.power-integrity-ir-drop", vol: "vol5", volume: "卷五 数字与系统", chapter: "2.2 Power Integrity (PI)：静态 IR 压降、L·di/dt 弹跳与多级去耦目标阻抗", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.power-integrity-ir-drop")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.power-integrity-ir-drop ↗]]]]

在原理图和 Verilog 里，VDD 只是一个轻飘飘的理想符号；但在一块功耗 $15 "W"$、核心供电仅 $0.80 "V"$ 的 AI 芯片上，*流进那块指甲盖大小硅片的总电流高达惊人的 $I = 15 "W" \/ 0.80 "V" = 18.75 "A"$（比家里电磁炉电线里的电流还大！）*。

对照图 5(a)，这近二十安培的洪流穿过封装焊球电感 $L_( "pkg" )$ 与片上多层纵横交错的铜电源网格电阻 $R_( "grid" )$ 时，会同时制造两场供电灾难：

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v5_5-pdn-irdrop-decap.svg", width: 98%),
    caption: [芯片PDN（Power Delivery Network）静态 IR 压降、L·di/dt 动态弹跳与多级去耦目标阻抗]
  )
]


1. *静态电阻压降（Static IR Drop，$Delta V_( "IR" ) = I dot R_( "grid" )$）*：只要网格等效电阻有区区 $5 "mΩ"$，$18 "A"$ 电流就会啃掉 $90 "mV"$（超过 $0.8 "V"$ 电源的 $11%$！）。不仅逻辑门速度全面下滑，长期大电流还会像河水冲刷河床一样把铜原子推走拉断导线（*Electromigration, EM*）。
2. *动态电感电压塌陷与地弹（Dynamic $L thin d i\/ d t$ Droop）*：更凶险的是时钟门控刚打开的第一纳秒！成百万颗算术单元在同一拍集体苏醒，电流在 $Delta t = 0.5 "ns"$ 内猛增 $Delta I = 5 "A"$（斜率 $d i\/ d t = 10^(10) "A/s"$！）。哪怕封装加键合回路总电感只有微不足道的 $L_( "pkg" ) = 50 "pH"$，电感反电动势也会瞬间在芯片电源轨上炸出 *$L_( "pkg" ) frac( d i, d t) = 50 times 10^(-12) times 10^(10) = bold(0.50 "V" )$* 的致命深坑！

板级电源稳压模块（VRM）远在几厘米外，最快也要几微秒才反应得过来。那第一纳秒的救命电荷谁给？*全靠紧贴在逻辑门空隙里铺满的 On-Die Decap（片上去耦电容，充当微型本地蓄水池）就近瞬时吐电荷硬扛！* 现代供电完整性设计的核心，是图 5(b) 的*全频段目标阻抗法则（Target Impedance）*：规定允许最大压降纹波比例（如 $5%$）除以最大瞬态抽流，划定一条从直流横跨到数 GHz 绝不准越雷池一步的阻抗红线：

$ |Z_( "PDN" )(f)| <= Z_( "target" ) = frac( Delta V_( max ), I_( "transient,max" )) $

由板级大容量陶瓷电容（管 $"kHz" tilde.op "MHz"$）、封装硅电容（管 $10 tilde.op 100 "MHz"$）与片上 MOS/MIM 去耦电容（管 $100 "MHz" tilde.op "GHz"$）三级接力，尤其必须给片上去耦留适度串联阻尼以抹平 $L_( "pkg" )$ 与 $C_( "die" )$ 在 $50 tilde.op 200 "MHz"$ 撞出的致命并联反谐振阻抗尖峰！


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.3 片上存储器（6T SRAM）：读稳定与写翻转的蝴蝶曲线拔河
#context [#metadata((id: "digital.memory-sram-basics", vol: "vol5", volume: "卷五 数字与系统", chapter: "2.3 片上存储器（6T SRAM）：读稳定与写翻转的蝴蝶曲线拔河", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.memory-sram-basics")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.memory-sram-basics ↗]]]]

打开任何一颗现代 CPU 或 GPU 的硅片显微照片，你会惊讶地发现：*算术逻辑门其实只占了不到三成面积，$50% tilde.op 70%$ 的硅片版图全被整整齐齐的静态随机存取存储器（6T SRAM 高速缓存阵列）占满了！*

为了在寸土寸金的芯片上塞进几亿比特缓存，每个比特的存储单胞被极致压缩到仅用 *6 颗最小尺寸附近的晶体管*（图 6(a)：两只交叉耦合锁存反相器 PU1/PD1 与 PU2/PD2 负责死死咬住 0/1 状态，左右两只字线 WL 控制的访问开关管 PG1, PG2 连向位线 BL, BLB）。

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v5_6-sram-6t-margins.svg", width: 98%),
    caption: [6T SRAM 存储单元读干扰 vs 写翻转尺寸博弈与静态噪声容限蝴蝶曲线]
  )
]


#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *就 6 颗小管子，为什么“读操作”想把访问管做瘦，“写操作”却拼命想把访问管做胖？*]

设单胞内部当前左节点存 '0'（$V_Q = 0 "V"$，PD1 导通）、右节点存 '1'（$V_("QB") = V_( "DD" )$，PU2 导通）：
1. *读操作危机（读干扰 Read Disturb —— 怕把原本存的 '0' 误拽翻成 '1'！）*：
   读之前先把左右两条巨型位线 BL, BLB 双双预充到高电平 $V_( "DD" )$，然后字线 WL 打开访问管 PG1！注意此时左侧形成了一组危险的分压拔河：顶上预充在 $V_( "DD" )$ 的位线通过导通的访问管 PG1 *拼命把内部 '0' 节点 $V_Q$ 往上拽*，底下下拉管 PD1 则*拼命把 $V_Q$ 往地摁*！如果 PG1 太强而 PD1 太弱，分压点 $V_Q$ 被拽过右侧反相器的翻转阈值——*你只是想看一眼里面存的是几，结果看一眼就把人家原本存的 '0' 改写毁掉了*！因此*读稳定要求：下拉管 PD 必须显著强于访问管 PG（单元比 $"CR" = beta _( "PD" ) \/ beta _( "PG" ) approx 1.5 tilde.op 2.0$）*！
2. *写操作危机（写失败 Write Failure —— 怕拉不动原本存的 '1'！）*：
   现在反过来想往右节点（当前存 '1'，顶上 PMOS 上拉管 PU2 正导通护着它）强行写进 '0'：外部写驱动器把右位线 BLB 拉到 $0 "V"$，通过访问管 PG2 *往下拽右节点*，而顶上的上拉管 PU2 死不松手*往上顶*！要想成功拽过翻转点完成改写，*写能力要求：访问管 PG 必须显著强于上拉管 PU（上拉比 $"PR" = beta _( "PU" ) \/ beta _( "PG" ) < 1$）*！
- *合起来就是统领全天下 6T SRAM 的强弱铁三角*：*下拉 NMOS PD（最强） $>$ 访问 NMOS PG（居中） $>$ 上拉 PMOS PU（最弱）*！图 6(b) 把左右两半反相器的传输曲线面对面叠画在一起，构成著名的*Butterfly Curve（蝴蝶曲线）*：翅膀里能塞进去的最大内切正方形边长，就是该存储单元抵抗阈值随机失配（Pelgrom 涨落）的*静态噪声容限（Static Noise Margin, SNM）*。由于一颗芯片上有上亿个 SRAM 单元，普通 $3 sigma$ 良率远远不够，必须通过重要抽样 Monte Carlo 保证 *$5.5 sigma tilde.op 6 sigma$（十亿分之一失效率）*，低压下常配字线欠压或负位线写辅助电路救场！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.4 从 Verilog 代码到光刻掩膜：RTL-to-GDSII 物理实现六道铁关
#context [#metadata((id: "digital.rtl-to-gds-flow", vol: "vol5", volume: "卷五 数字与系统", chapter: "2.4 从 Verilog 代码到光刻掩膜：RTL-to-GDSII 物理实现六道铁关", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.rtl-to-gds-flow")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.rtl-to-gds-flow ↗]]]]

写完通过功能验证的 Verilog RTL 代码，距离送进晶圆厂流片还有漫长而精密的 *RTL-to-GDSII 数字后端物理实现流水线*：

1. *逻辑综合（Logic Synthesis）*：在面积与目标周期约束下，把行为级 a + b 与状态机映射翻译成特定工艺标准单元库里的与非门、多路器与触发器门级网表（Gate-Level Netlist），并插入扫描链可测性设计（DFT Scan Chain，否则流片回来几亿颗门坏了一颗根本测不出在哪！）。
2. *布局规划（Floorplanning）*：划定芯片总面积边界，优先摆好大块头的 SRAM 宏、PLL/ADC 模拟硬核与四周 I/O 焊盘，铺设纵横交错的顶层厚金属*电源网格（Power Mesh）*。
3. *自动布局与时钟树综合（Placement & CTS）*：摆放百万级标准单元并优化拥塞；随后长出低偏斜平衡时钟树，将理想时钟切换为真实传播时钟（Propagated Clock）并补齐快角 Hold 缓冲。
4. *全局与详细绕线及寄生参数提取（Routing & RC Extraction）*：在十余层金属迷宫里接通数千万根信号线，导出含真实走线电阻、对地电容与邻线侧壁耦合电容的 SPEF 寄生文件。
5. *全角时序与供电/信号完整性签核（STA + SI + PI Sign-Off）*：在多工作模式多工艺角（MMMC）下确认所有路径 $"Setup/Hold Slack" >= 0$、转换时间（Slew）与串扰毛刺达标、动态 IR 压降与电迁移（EM）过关。
6. *物理版图签核（Physical Verification DRC / LVS / Antenna）*：Calibre 检查几十万条纳米几何间距与金属密度规则（DRC）、版图与门级网表 $100%$ 等价（LVS）、长金属线等离子刻蚀天线效应保护二极管就位，最终封存交付 GDSII / OASIS 光刻数据并准备必要时的备用门金属改版（Metal-Only ECO Cells）。

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 2.2 · 核心 PDN（Power Delivery Network）目标阻抗与突发电流压降预算]]

某高性能数字内核工作电压 $V_( "DD" ) = 0.80 "V"$，设计规范要求无论发生何种突发唤醒，片上电源轨瞬态跌落不得超过标称电压的 $5%$（即 $Delta V_( max ) = 40 "mV"$）。已知内核时钟门控唤醒瞬间最大阶跃抽流幅度为 $Delta I_( max ) = 8.0 "A"$，上升沿时间 $Delta t = 400 "ps"$。(a) 求该供电网络在百兆赫兹至吉赫兹频段必须守住的目标阻抗上限 $Z_( "target" )$；(b) 若在封装电感（等效并联 $L_( "pkg" ) = 25 "pH"$）尚未响应的最初 $400 "ps"$ 内全靠本地片上去耦电容 $C_( "decap" )$ 供流将压降摁在 $40 "mV"$ 以内（按平均突发电流 $approx 4.0 "A"$ 线性爬升估算电荷 $Delta Q = frac(1, 2) Delta I_( max ) Delta t$），片上至少需要铺设多大的有效去耦电容？

*解：*

(a) 直接由目标阻抗定义写出硬红线：

$ Z_( "target" ) = frac( Delta V_( max ), Delta I_( max )) = frac(40 times 10^(-3) "V" , 8.0 "A" ) = 5.0 times 10^(-3) Omega = bold(5.0 "mΩ" quad ( "仅五毫欧！" )) $

(b) 最初 $400 "ps"$ 线性爬升期内内核抢走的总电荷包约为 $Delta Q approx frac(1, 2) times 8.0 "A" times 400 "ps" = 1.60 "nC"$（若按满额阶跃最保守计则达 $3.20 "nC"$）。要让吐出 $1.60 "nC"$ 后电压跌落不超过 $40 "mV"$：

$ C_( "decap" ) >= frac( Delta Q, Delta V_( max )) = frac(1.60 "nC" , 0.040 "V" ) = bold(40.0 "nF" ) quad ( "满阶跃保守预算达" 80 "nF" ) $

*工程点评：* *$5.0 "mΩ"$* 的超低全频段阻抗加上 *$40 tilde.op 80 "nF"$* 的片上高频电容，直观揭示了为什么现代大算力芯片必须动用倒装焊（Flip-Chip，成百上千颗凸点并联把封装电感砍到几十皮亨）并在标准单元所有空白缝隙填满高密度去耦单元（Filler Decap Cells）甚至引入硅穿孔深沟槽电容（Deep-Trench Capacitor）！
]


#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 2.5 本章小结与梯度练习

- *CDC 异步铁律*：单比特控制过跨钟域用 2-FF（或 3-FF）同步器靠一整拍 $T_( "res" )$ 换 $exp (T_( "res" )\/ tau )$ 指数寿命；多比特指针/数据严禁并行直接打两拍，必须用*格雷码异步 FIFO* 或有效握手协议。
- *供电完整性（PI）*：同时防静态 $I R_( "grid" )$（与电迁移 EM）和突发动态 $L thin d i\/ d t$，借板级—封装—片上三级去耦电容把全频段 $|Z_( "PDN" )(f)|$ 压在 $Z_( "target" ) = Delta V_( max )\/ Delta I_( max )$ 以下。
- *6T SRAM 与物理签核*：存储单胞尺寸严守 PD \> PG \> PU 平衡读不扰与写得进，良率须保 $6 sigma$；RTL-to-GDSII 历经综合、布局规划、CTS、绕线提参、MMMC STA/PI 与 DRC/LVS 六关。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.1]] #h(5pt) *（直觉：慢时钟域接收快时钟域的单拍窄脉冲，直接打两拍行不行？）* 假设发送域跑在 $400 "MHz"$（脉冲只亮一拍 $2.5 "ns"$ 就灭了），接收域跑在 $50 "MHz"$（每 $20 "ns"$ 才睁眼采一次样）。如果你直接拿这根 $2.5 "ns"$ 窄脉冲塞进接收域的 2-FF 同步器，会发生什么事故？应该怎么改？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.2]] #h(5pt) *（直觉：为什么要发明专用集成时钟门控单元 ICG，而不直接写 assign gated_clk = clk & en？）* 如果菜鸟在 RTL 里直接用一颗二输入与门把时钟 clk 和使能信号 en 相与关断时钟，当 clk = 1 高电平期间 en 发生抖动或正常跳变时，输出时钟线上会冒出什么致命波形？标准 ICG 单元内部加了一颗什么元件锁住 en？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.3]] #h(5pt) *（直觉：SRAM 降电压为什么比普通逻辑门先挂掉？）* 一颗带大片 SRAM 缓存的 MCU，普通组合逻辑门降到 $0.55 "V"$ 还能慢慢跑通，但只要电压降破 $0.72 "V"$ 缓存就开始频繁读错位、写不进。请从蝴蝶曲线与样本规模角度解释原因。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.4]] #h(5pt) *（数值计算：4 位二进制 vs 4 位格雷码翻转位数清点）* 一个 4 位循环计数器从 0 一路数到 15 再回 0（共 16 次加一跳变）。清点一下：普通二进制编码在这 16 次跳变中总共发生了多少比特次翻转（其中最坏一次同时翻几位）？4 位格雷码在这 16 次跳变中总共发生了多少比特次翻转（每次固定翻几位）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.5]] #h(5pt) *（数值计算：工艺升级把 $tau$ 缩半对 MTBF 的指数威力）* 在例题 2.1 单级仅剩 $T_( "res" ) = 400 "ps"$ 恢复时间的苛刻条件下（原 $tau = 20 "ps"$ 时 $"MTBF" approx 647 "秒"$），如果换用再生速度翻倍的新一代高速触发器使 $tau ' = 10.0 "ps"$（其余频率与窗口不变），新的 $"MTBF" '$ 会暴涨多少倍（达到多少万年）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 2.6]] #h(5pt) *（排查：扫描链测试移位 Shift 模式一开，芯片当场烧掉或大面积报错！）* 芯片正常功能模式下每次只有 $15%$ 的触发器翻转（功耗 $2 "W"$，一切正常）；但送进量产 ATE 测试机切入 DFT 扫描链移位（Scan Shift）测试模式打入 010101... 棋盘格向量时，全芯片几乎 $100%$ 触发器在同一拍整齐划一同时翻转，结果测出一大片假故障！请指出这是哪一项签核漏了，测试机台现场怎么急救？]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.1]] #h(5pt) $20 "ns"$ 才采一次样的慢接收时钟，极大概率在两次上升沿之间的瞎眼空档期*彻底漏掉（吞掉）*那根仅持续 $2.5 "ns"$ 的快窄脉冲！标准解法是*脉冲转电平翻转（Toggle）再握手同步*：快域每来一个脉冲就把寄存器的电平翻转一次（0 → 1 并一直保持住），直到慢域 2-FF 抓到跳变并打两拍回传确认信号（ack）前绝不松手（若连续密集突发数据则直接上异步 FIFO）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.2]] #h(5pt) clk = 1 期间 en 的任何变化或组合毛刺都会被与门原封不动放行到 gated_clk 上，切出半截畸形*窄毛刺伪时钟沿（Clock Glitch）*，直接触发下游寄存器犯 Setup/Hold 错乱！标准 *ICG 单元*在前面串联了一颗*低电平透明锁存器（Negative-Level Latch）*：只在 clk = 0 低电平安全期内允许更新捕获 en，一旦 clk 升为高电平锁存器立即闭锁冻结，从硬件结构上保证输出时钟脉冲永远完整干净。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.3]] #h(5pt) 一是 SRAM 单胞为了高密度采用了接近工艺最小几何极限的极小面积晶体管（根据 Pelgrom 定律 $1\/ sqrt("WL")$，随机阈值标准差 $sigma (V_( "th" ))$ 高达数十毫伏，远大于大尺寸标准逻辑门）；二是芯片上有数千万至数亿个 SRAM 单元，必然撞上 $5 sigma tilde.op 6 sigma$ 极端尾部离群管，低压下微薄的蝴蝶曲线内切正方形（SNM）瞬间被 $6 sigma$ 阈值偏斜挤塌归零！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.4]] #h(5pt) 4 位二进制循环一圈翻转总比特次数为 $16 times 1 + 8 times 1 + 4 times 1 + 2 times 1 = bold(30 "比特次" )$（在 0111→1000 和 1111→0000 最坏同时狂翻 *4 位*！）；而 4 位格雷码每次跳变严格只动 *1 位*，循环一圈仅翻转 *$16 "比特次"$*——不仅彻底杜绝跨钟域多比特偏斜伪码，连地址总线的动态翻转功耗都顺手省掉了近一半！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.5]] #h(5pt) $T_( "res" ) \/ tau '$ 从 $20$ 翻倍至 $40$，放大倍数为 $e^(40 - 20) = e^(20) approx bold(4.85 times 10^8 "倍" )$！新寿命 $"MTBF" ' = 647 "s" times 4.85 times 10^8 approx 3.14 times 10^(11) "s" approx bold(9950 "年" )$（近一万年）！]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 2.6]] #h(5pt) 典型的*DFT 扫描测试动态 IR 压降塌陷（Scan Shift Dynamic IR Drop Collapse）*：$100%$ 触发器同拍翻转抽出的瞬态电流是正常功能模式的 $5 tilde.op 6$ 倍，把片上电源网瞬间拉塌一两百毫伏导致移位链发生时序错位。现场 ATE 急救：① 大幅调低扫描移位时钟频率 scan_clk 并略微抬高测试供电电压；② 改用低翻转率测试压缩向量（填充重复位减少翻转）。改版根治：将扫描链分成多条错相时钟或插入分段门控错峰移位。]



#pagebreak()

= 第 3 章 高速串行链路（SerDes）与数模混合 SoC 顶层闭环：全书五卷大会师


#context [#metadata((id: "digital.high-speed-io-channels", vol: "vol5", volume: "卷五 数字与系统", chapter: "第 3 章 高速串行链路（SerDes）与数模混合 SoC 顶层闭环：全书五卷大会师", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.high-speed-io-channels")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.high-speed-io-channels ↗]]]]
在二十多年前的老电脑主板上，硬盘和显卡插槽排着厚厚一排 40 根或 64 根宽阔的并行排线（IDE / PCI）。初学者第一次拆开今天的数据中心 AI 服务器或 PCIe 5.0/6.0 NVMe 固态硬盘，往往不敢相信自己的眼睛：*每秒狂飙数十 GB 数据的超高速动脉，排线反而消失了，居然只剩下几对孤零零的差分细铜线（高速串行器/解串器，SerDes，单对线速率高达 $28 "Gb/s" tilde.op 112 "Gb/s"$）！*

为什么“64 车道并排跑”干不过“1 条超级单车道飞驰”？算一笔第一章的偏斜账就懂了：当比特周期（单位时间间隔 *1 UI = $1\/R_b$*）在 $28 "Gb/s"$ 下缩到仅有 *$35.7 "ps"$（电磁波在电路板 FR4 玻璃纤维里跑 $35.7 "ps"$ 只前进了约 $5.5 "mm"$！）*，64 根并行铜线只要在拐弯处长度差出区区 $3 "mm"$，各根线到达接收端的时间就彻底错拍了！唯有把片内 64 路低速并行数据并串转换成 *1 对不带伴随时钟线的差分串行流*，让接收端自己从数据跳变沿里实时捞回采样时钟（*时钟数据恢复 CDR*），才能一举甩掉跨线偏斜包袱。

然而，把 $28 "Gb/s"$ 的陡峭方波打进一段 $25 "cm"$ 长的背板铜走线后，在终点示波器上迎接你的绝不是方波，而是一团*上下彻底粘连闭死、完全分不出 0 和 1 的闭合眼图*！本章也是全书五卷 72 个知识点的终极大合龙：看模拟放大滤波（卷一）、低抖动锁相环（卷二）、高速采样判决（卷三）、高频传输线匹配（卷四）与数字自适应逻辑（卷五）如何全部汇聚在 SerDes 与混合信号 SoC 里协同作战！

== 3.1 损耗信道、ISI（Inter-Symbol Interference）与 CTLE + DFE 双剑张开闭死眼图

铜导线在 $14 "GHz"$（$28 "Gb/s"$ NRZ 不归零码的奈奎斯特基频 $f_N = R_b \/ 2$）下是一只严酷的低通滤波器：铜皮趋肤效应损耗按 $sqrt(f)$ 增长，PCB 环氧树脂板材的介质极化损耗更是按 $f$ 线性猛增，一段普通背板在 $14 "GHz"$ 处轻松吃掉 *$-18 tilde.op -25 "dB"$*（电压缩水到原来的八分之一到十八分之一！）。

频域高频被削掉，在时域对应的物理灾难就是图 7(a) 所示的*脉冲拖尾与码间串扰（Inter-Symbol Interference, ISI）*：你明明只发了一个宽 $1 "UI"$（$35.7 "ps"$）的孤立 '1' 窄方波，到了接收端却被摊成了一条拖着三四个 UI 长尾巴的矮胖土坡！以每 $1 "UI"$ 采样时刻读出单脉冲响应序列 $brace.l dots , h_(-1), bold(h_0) , h_(+1), h_(+2), dots brace.r$：
- *$h_0$（Main-cursor）*：当前这一拍自己留下的有用高度；
- *$h_(-1)$（Pre-cursor）*：提前溢出干扰前一拍的爬坡前沿；
- *$h_(+1), h_(+2), dots$（Post-cursor）*：迟迟散不干净、叠加篡改后面几拍比特的漫长尾巴！

如果前面连发了一串 +1, +1, +1，这一拍刚想发一个 -1，前面几拍留下的正尾巴 $h_(+1) + h_(+2) + dots$ 全压在当前 -1 头上。最坏码型下的内眼张开高度只剩：

$ "Eye Height" _( "worst" ) = 2(h_0 - sum _(k != 0) |h_k|) $

一旦拖尾绝对值之和 $sum _(k != 0) |h_k| >= h_0$，括号变负——*眼图在垂直方向彻底闭死*，再灵敏的比较器也只能瞎猜！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v5_7-serdes-ctle-dfe-cdr.svg", width: 98%),
    caption: [高速信道ISI（Inter-Symbol Interference）、CTLE + DFE 联合张开眼图与 Bang-Bang CDR 锁相]
  )
]



#context [#metadata((id: "digital.serdes-equalization", vol: "vol5", volume: "卷五 数字与系统", chapter: "3.1 损耗信道、ISI（Inter-Symbol Interference）与 CTLE + DFE 双剑张开闭死眼图", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.serdes-equalization")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.serdes-equalization ↗]]]]
#block(above: 1.9em, below: 1.9em, fill: rgb("#f4f7ff"), stroke: (left: 3pt + rgb("#2563eb"), top: 0.45pt + rgb("#dbeafe"), right: 0.45pt + rgb("#dbeafe"), bottom: 0.45pt + rgb("#dbeafe")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.65em, sticky: true)[#box(fill: rgb("#2563eb"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[破障慢镜头]] #h(5pt) *信道在高频衰减了 $18 "dB"$，为什么不直接用一个 $+18 "dB"$ 高频模拟放大器（CTLE）一口气拉平，非要搭配奇怪的 DFE（Decision-Feedback Equalizer）？*]

这是高速接口设计最精彩的一道“线性 vs 非线性”分工题：
1. *发送端前馈均衡（TX FFE，如 3-Tap FIR）*：在发射门口先做 Pre-emphasis / De-emphasis（$y[n] = -c_(-1) d[n+1] + c_0 d[n] - c_(+1) d[n-1]$，系数绝对值之和受最大发射摆幅约束 $|c_(-1)| + c_0 + |c_(+1)| = 1$）。*唯一能低代价消除 Pre-cursor $h_(-1)$ 的主力*，但实质是靠*压低低频直流幅度*来显得高频突出，削多了白白损失信噪比。
2. *接收端 CTLE 器（RX CTLE）*：在差分对源极并联一组电阻 $R_S$ 和电容 $C_S$——低频时电容开路，受 $R_S$ 强退化增益低；高频时 $C_S$ 短路掉 $R_S$，跨导满血释放抬升高频增益（制造左半平面零点拉平信道滚降）！*但它的致命软肋是“敌我不分”*：如果你强迫 CTLE 在 $14 "GHz"$ 硬拉 $+18 "dB"$，它把高频信号放大 $8$ 倍的同时，*也把接收端高频热噪声与邻道高频串扰（NEXT/FEXT）一模一样放大了 $8$ 倍*，直接把信噪比炸毁！所以工程上 CTLE 通常只温和补偿一半（约 $+6 tilde.op +9 "dB"$）。
3. *接收端 RX DFE 的无噪手术刀*：剩下的最大头第一 Post-cursor $h_(+1)$ 怎么办？想一想：*造成今天这一拍被污染的上一拍比特 $hat(d) [n-1] in brace.l +1, -1 brace.r$，在 $1 "UI"$ 之前已经被我们的比较器拍板判成干净无噪的纯数字 '1' 或 '0' 了！* 既然我百分百知道上一拍是 $+1$，也知道信道第一 Post-cursor 高度是 $h_(+1) = 60 "mV"$，我直接在当前比较器求和节点用电流源*精准减掉一刀固定的 $60 "mV" dot hat(d) [n-1]$* 不就把 $h_(+1)$ 连根剃光了吗？！因为参与减法的是*不含任何模拟热噪声的干净已判数字位*，*DFE 消除 Post-cursor ISI 完全不放大高频输入热噪声与串扰*！
- *DFE 唯一命门*：必须在短短 *$1 "UI"$（$35.7 "ps"$！）* 之内跑完“比较器锁存再生 + 反馈开关切换 + 求和节点建立”整套闭环（否则赶不上下一拍判决！），当单通道冲上 $56 tilde.op 112 "Gb/s"$ 时往往采用半速率预判展开（Loop-Unrolled Speculative DFE）或改用 *ADC + 数字 DSP 均衡（PAM4 4 电平每符号传 2 bit，将奈奎斯特基频折半）*。
]


#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 3.1 · $28 "Gb/s"$ 闭死信道的 Pulse Cursor 眼高核算与 CTLE + 1-Tap DFE 救赎]]

某 $28 "Gb/s"$ 背板通道单比特脉冲响应（单边峰值摆幅归一化后）在主采样格及相邻格测得：$h_(-1) = +40 "mV"$，$h_0 = +180 "mV"$，$h_(+1) = +115 "mV"$，$h_(+2) = +45 "mV"$（更远端忽略）。(a) 计算未加任何均衡时的最坏差分眼高，判断眼图是否闭合；(b) 经前端温和 CTLE / TX De-emphasis 削平前标与远尾后，测得新游标变为 $h_(-1)' = +10 "mV"$，$h_0' = +170 "mV"$，$h_(+1)' = +55 "mV"$，$h_(+2)' = +15 "mV"$，此时再开启抽头系数 $w_1 = +55 "mV"$ 的 1-Tap DFE，求均衡后的最坏净眼高！

*解：*

(a) 未均衡时干扰总和 $sum _(k != 0) |h_k| = 40 + 115 + 45 = 200 "mV" > h_0 = 180 "mV"$！

$ "EH" _( "raw" ) = 2 times (180 - 200) = -40 "mV" => bold(0 "mV" quad ( "彻底闭死，误码率" approx 0.5！)) $

(b) 开启 CTLE/FFE 后残余 $h_(+1)' = +55 "mV"$ 被 1-Tap DFE（$w_1 = 55 "mV"$）精准对消归零（$h_(+1, "eq" ) = 55 - 55 = 0 "mV"$），仅剩微弱残余 $|h_(-1)'| + |h_(+2)'| = 10 + 15 = 25 "mV"$：

$ "EH" _( "eq" ) = 2 times (170 - 25) = bold(290 "mV" quad ( "宽阔张开，轻松实现" <10^(-12) "无误码传输！" )) $

*工程点评：* 从彻底闭死的 $0 "mV"$ 到张开 $290 "mV"$ 眼高，清楚展现了三剑客的黄金分工：TX FFE 专治 Pre-cursor $h_(-1)$，RX CTLE 温和削短漫长远尾 $h_(+2 dots )$，RX DFE 在零噪声放大前提下一刀斩断最肥大的第一 Post-cursor $h_(+1)$！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.2 CDR（Clock and Data Recovery）与 $10^(-12)$ 抖动预算：在没有钟的河流里稳踩浪尖
#context [#metadata((id: "digital.cdr-link-clocking", vol: "vol5", volume: "卷五 数字与系统", chapter: "3.2 CDR（Clock and Data Recovery）与 10^{-12} 抖动预算：在没有钟的河流里稳踩浪尖", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.cdr-link-clocking")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.cdr-link-clocking ↗]]]]

眼图上下张开了，横轴采样时刻谁来对准？发送芯片和接收芯片各自焊在两块独立电路板上，如果两边的晶振哪怕只差 $100 "ppm"$（万分之一），在 $28 "Gb/s"$ 下每秒钟两边就会*滑过整整 $280 "万个比特"$（每 $0.36 "μs"$ 整颗眼睛就横向滑飞一整格 UI！）*。

接收端必须内置一套实时跟踪数据边沿的特殊锁相环——*时钟数据恢复（Clock and Data Recovery, CDR）*，如图 7(b) 所示。最经典的 *Alexander（Bang-Bang）两位过采样鉴相器*每拍用相差半周期的两个时钟沿采三次样：数据眼中心采一次 $D_k$，两次数据之间的*跳变边界处*采一次边沿样本 $E_k$，再连上下一拍中心 $D_(k+1)$：
- 若数据确实发生了翻转（$D_k != D_(k+1)$，比如从 0 变 1）：
- 如果边沿样本 $E_k$ 采出来的还是老值 0（$E_k = D_k$），说明我们的采样时钟*来早了（Early）* $=>$ 通知相位插值器（PI）或 VCO 往后慢一点；
- 如果边沿样本 $E_k$ 已经采到了新值 1（$E_k = D_(k+1)$），说明我们的采样时钟*来晚了（Late）* $=>$ 通知时钟往前追一点！
- 若连续几拍数据都是 1111 没发生翻转（$D_k = D_(k+1)$）：没有过零点可供比对，鉴相器保持静默不乱拧方向（这也是高速协议必须加 8b/10b、64b/66b 或扰码器 Scrambler *强制保证隔几拍必有 0↔1 翻转沿*的根本原因，否则连发一万个 '1' 会让 CDR 彻底失明漂走！）。

在横轴眼宽（$1 "UI"$）预算里，工业界将时间抖动严密拆分为有界的*确定性抖动（DJ，来自残余 ISI、占空比失真与周期杂散）*和无界高斯的*随机热噪声抖动（RJ，均方根为 $sigma _( "RJ" )$）*。在误码率 $"BER" = 10^(-12)$（万亿分之一双边高斯尾部对应 *$Q_( "BER" ) approx 14.07$ 倍标准差*！）目标下，总抖动（TJ）必须守住：

$ "TJ" (10^(-12)) approx "DJ" _( "pp" ) + 14.07 times sigma _( "RJ" ) < 1 "UI" - t_( "aperture" ) $

#block(above: 2.0em, below: 2.0em, fill: rgb("#f8fafc"), stroke: (left: 3pt + rgb("#0f766e"), top: 0.5pt + rgb("#e2e8f0"), right: 0.5pt + rgb("#e2e8f0"), bottom: 0.5pt + rgb("#e2e8f0")), inset: (x: 16pt, y: 14pt), radius: 6pt, width: 100%, breakable: true)[
#set text(size: 10.2pt)
#block(below: 0.7em, sticky: true)[#box(fill: rgb("#0f766e"), inset: (x: 6pt, y: 2pt), radius: 4pt)[#text(size: 8.5pt, fill: white, weight: "bold")[例题精讲]] #h(6pt) #text(size: 11.4pt, weight: "bold", fill: rgb("#0f172a"))[例题 3.2 · $28 "Gb/s"$ SerDes 链路在 $"BER" = 10^(-12)$ 下的飞秒级随机抖动上限]]

某 $28.0 "Gb/s"$ 串行链路（$1 "UI" = 35.71 "ps"$）：接收采样锁存器自身孔径建立保持死区吃掉 $3.71 "ps"$，均衡后残余确定性抖动峰峰值占去 $"DJ" _( "pp" ) = 14.0 "ps"$。求为保证误码率 $"BER" <= 10^(-12)$，发送 PLL、信道与接收 CDR 合计允许的总随机均方根抖动 $sigma _( "RJ" )$ 最大不能超过多少皮秒？

*解：*

留给随机抖动 $14.07 sigma _( "RJ" )$ 的净眼宽余量为：

$ W_( "RJ" ) = 35.71 "ps" - 3.71 "ps" - 14.0 "ps" = 18.0 "ps" $

$ sigma _( "RJ" ) <= frac(18.0 "ps" , 14.07) = bold(1.28 "ps" ) quad ( "若为" 56 "Gb/s" "PAM4 则严苛至" lt.tilde bold(250 "fs" ！) ) $

*工程点评：* 注意这个高达 *$14.07$* 的乘数因子！很多新手看到发送端 PLL 均方根抖动只有 $1 "ps"$ 觉得只占 $35.7 "ps"$ 的不到 $3%$ 高枕无忧，却忘了在 $10^(-12)$ 极低误码率下高斯尾巴必须乘以 *$14.07$*——单这 $1 "ps" _( "rms" )$ 就一口吞掉了 *$14.1 "ps"$（近四成眼宽）*！
]



#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.3 数模混合 SoC 顶层协同验证：SV-RNM 与五卷知识闭环
#context [#metadata((id: "digital.ams-soc-verification", vol: "vol5", volume: "卷五 数字与系统", chapter: "3.3 数模混合 SoC 顶层协同验证：SV-RNM 与五卷知识闭环", pdf: "book/siliconpath-vol5-digital.pdf", page: counter(page).get().first())) <sp-node>]
#block(above: 0.2em, below: 1.0em, sticky: true)[#set text(size: 7.8pt)
#text(fill: rgb("#78716c"))[对应互动课：] #link("https://ai4icer.github.io/siliconpath/#lesson/digital.ams-soc-verification")[#box(fill: rgb("#fff7ed"), stroke: 0.45pt + rgb("#fdba74"), inset: (x: 6pt, y: 2pt), radius: 9pt)[#text(fill: rgb("#c2410c"), weight: "bold")[digital.ams-soc-verification ↗]]]]

现在，退后一步俯瞰图 8(b) 这颗完整的现代无线/高速混合信号系统级芯片（AMS SoC）：
- 它的供电与基准来自*卷一*的 Bandgap 基准、LDO 与偏置电流镜；
- 它的本振与高速采样主时钟来自*卷二*的小数分频 / ADPLL；
- 它的模拟基带数字化与混合校准依赖*卷三*的 SAR / 流水线 / $Sigma Delta$ 数据转换器；
- 它的无线天线吞吐依托*卷四*的 $50 Omega$ LNA、无源正交混频器与高回退效率 PA；
- 它的智能算法、自动频率校准（AFC）状态机、I/Q 数字预失真（DPD）与高速对外接口则运行在*卷五*的亿万门 CMOS 同步核、异步 FIFO 与 SerDes 之上！

#block(above: 2.0em, below: 2.0em, width: 100%, breakable: false)[
  #figure(
    placement: none,
    image("figs/fig_v5_8-rtl-gds-ams-soc.svg", width: 98%),
    caption: [RTL-to-GDSII 物理实现签核闭环与数模混合 SoC SV-RNM协同验证]
  )
]


在把整颗 SoC 送去晶圆厂花几百万美元开掩膜之前，最后一个也是最隐蔽的流片坟场，恰恰不在任何一个单模块内部，而在*数字控制核与模拟硬核交界的那几百根接口信号线上*！

真实的工业界流片翻车案例里，超过一半都是听起来让人捶胸顿足的“跨界冤案”：
- 模拟工程师画的 6-bit VCO 电容阵列是 *6'b000000 电容最小（频率最高）*，数字工程师写的 AFC 自动选带 Verilog 状态机却默认 *6'b111111 频率最高*——两边各自跑仿真全拿 100 分，拼在一块儿上电第一微秒就把频率拧到了死角永远锁不住！
- 低功耗休眠使能信号 pd_n（低电平有效休眠）被数字顶层错接成了高电平有效 pd——全芯片一开机，所有模拟模块集体睡死，正常工作一关机模拟模块反而全醒过来漏光电池！
- 模拟硬核掉电关断后输出线悬空在半高电位，直接灌进数字侧未加*隔离钳位单元（Isolation Cell）*的标准与非门，烧出毫安级直通短路漏电！

为什么不能把整颗芯片的模拟晶体管网表和数字门级网表塞进 SPICE 跑一次顶层上电仿真？因为亿万晶体管跑 $1 "ms"$ 芯片上电初始化校准流程，在全世界最快的服务器上也要算上好几年！

现代混合信号顶层签核的标准武器是*实数行为级建模（Real-Number Modeling, RNM —— SystemVerilog real / wreal 与 Verilog-AMS 事件驱动协同）*：把模拟硬核（LDO 爬坡、Bandgap 启动、PLL 压控频移、ADC 采样传递函数）写成不解微分方程矩阵、只在时钟或事件更新的精确离散实数物理模型，*仿真速度比晶体管级 SPICE 快 $1000 tilde.op 10000$ 倍*，在几分钟内跑完整个芯片从“电池上电 → 带隙启动 → LDO 稳压 → SPI 配置 → PLL AFC 选带锁相 → ADC 自校准 → 收发帧误码回环”的全生命周期数字-模拟握手验证，并辅以形式化等价/断言检查盯紧每一根电源域隔离（UPF/CPF）、Level Shifter 与控制字极性契约！

#block(above: 2.6em, below: 0.4em, sticky: true)[#line(length: 100%, stroke: 0.45pt + rgb("#e7e5e4"))]
== 3.4 卷五收官小结与梯度练习

至此，你已完整走通《SiliconPath》五卷 72 个概念节点！从单颗 MOS 管的沟道电子出发，一路攀登过运算放大器、锁相环、数据转换器、射频收发机，最终在百亿晶体管高速混合信号 SoC 的系统顶层会师。

=== 练习

#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.1]] #h(5pt) *（直觉：为什么 DFE 消不了 Pre-cursor $h_(-1)$，而必须拜托发送端 FFE 或接收 CTLE？）* DFE（Decision-Feedback Equalizer）消除 Post-cursor $h_(+1), h_(+2)$ 既干净又不放大热噪声，为什么它偏偏对仅早到一拍的 Pre-cursor 干扰 $h_(-1)$ 无能为力？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.2]] #h(5pt) *（直觉：CDR 环路带宽宽一点好还是窄一点好？）* 对接收端 CDR 锁相环来说：面对发送端时钟传过来的*低频慢速相位漂移（Wander / SSC 扩频时钟）*，CDR 带宽该宽还是窄？面对信道噪声引起的高频边沿乱抖，CDR 带宽又该宽还是窄？（提示：区分“抖动容限 Jitter Tolerance”与“抖动传递 Jitter Transfer”！）]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.3]] #h(5pt) *（直觉：跨电压域漏装 Level Shifter Level Shifter 的隐藏短路）* 数字内核跑在 $0.75 "V"$ 低压，模拟 I/O 控制寄存器跑在 $1.80 "V"$ 高压。如果把 $0.75 "V"$ 逻辑输出的 '1'（即 $0.75 "V"$ 电压）不经 Level Shifter，直接连进一颗由 $1.80 "V"$ 供电的标准 CMOS 反相器栅极，这颗 $1.80 "V"$ 反相器里的 PMOS 管（$|V_( "th,p" )| approx 0.45 "V"$）关得死吗？会发生什么？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.4]] #h(5pt) *（数值计算：PAM4 四电平相比 NRZ 两电平的带宽红利与眼高惩罚）* $112 "Gb/s"$ 以太网/光模块普遍放弃传统两电平 NRZ（0/1），改用四电平 *PAM4*（每个符号周期传 00, 01, 11, 10 整整 *2 个比特*！）。(a) 在总比特率同为 $112 "Gb/s"$ 时，分别求 NRZ 与 PAM4 的符号波特率（Gbaud）及信道奈奎斯特基频 $f_N$（GHz）；(b) 在发射峰值总摆幅完全相同的前提下，PAM4 把垂直空间均分成 *3 只堆叠的小眼睛*（4 个电平间有 3 段间隔），单只小眼睛的幅度比 NRZ 大眼睛缩水了多少倍（天然亏掉多少 dB 信噪比）？]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.5]] #h(5pt) *（数值计算：发送端 3-Tap FIR De-emphasis 系数换算）* 某高速发射机采用两抽头 De-emphasis FIR：$V_( "out" )[n] = V_( "swing" )(c_0 d[n] - c_1 d[n-1])$，其中 $d[n] in brace.l -1, +1 brace.r$ 且满足峰值摆幅归一化约束 $c_0 + c_1 = 1.00$（$c_0, c_1 > 0$）。当发高频交替码 +1, -1, +1, -1 时输出幅度达到满幅 $c_0 + c_1 = 1.00$；当连发相同直流长码 +1, +1, +1, +1 时输出稳态幅度被压低至 $c_0 - c_1$。若协议要求实现 *$-6.02 "dB"$ De-emphasis*（即直流长码幅度恰好压到高频交替码幅度的一半 $0.50$），求抽头权重 $c_0$ 与 $c_1$。]


#block(above: 1.15em, below: 1.15em, width: 100%)[#box(fill: rgb("#f1f5f9"), stroke: 0.45pt + rgb("#cbd5e1"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 9pt, weight: "bold", fill: rgb("#334155"))[题 3.6]] #h(5pt) *（五卷大综合排障：SoC 回片“单测全优、联调崩盘”悬案）* 一颗无线传感 SoC 回片：单独测 Bandgap/LDO 正常，单独把 VCO 锁在整数倍频相噪极佳，单独外灌模拟正弦测 12-bit SAR ADC 拿满 $11.3 "bit"$ ENOB。但一旦开启芯片全系统无线接收模式（PLL 切入 $Sigma Delta$ 小数分频信道 + 数字 DSP 核以 $200 "MHz"$ 全速跑滤波 + 片上 ADC 采样），接收灵敏度突然暴跌 $18 "dB"$！请运用五卷所学，列出三条最值得立刻在实验室通过寄存器开关逐一排查的跨模块耦合路径。]


=== 答案要点

#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.1]] #h(5pt) 因果律铁壁！在当前第 $n$ 拍做判决的时刻，造成 Pre-cursor $h_(-1)$ 干扰的是*未来第 $n+1$ 拍还没彻底抵达、更没被比较器判决出来的未来比特 $d[n+1]$*——你不可能拿“明天的判决结果”在今天做无噪反馈减法！而发送端提前拥有完整比特队列（或接收线性滤波器做连续波形整形），因此前标必须交给 TX FFE 或 RX CTLE/DSP 处理。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.2]] #h(5pt) 这正是 CDR 带宽的核心权衡：对于低于 CDR 环路带宽的低频慢抖动（如为降低电磁辐射故意加的 $30 "kHz"$ 三角波 SSC（扩频时钟）），CDR 采样时钟会*紧紧跟着数据一起左右同步摇摆*，相对眼中心纹丝不动（*宽带宽能提高低频抖动容限*）；但若带宽过宽，CDR 又会把输入数据上的高频随机抖动原封不动追进恢复时钟里传给下游（恶化抖动滤波）。工程标准 CDR 带宽通常精细卡在数 $"MHz"$（高于 SSC 调制频率以跟踪扩频，远低于吉赫兹比特率以滤除高频边沿噪声）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.3]] #h(5pt) *根本关不死！* $1.80 "V"$ 供电反相器顶上的 PMOS 源极接在 $1.80 "V"$，栅极只被抬到 $0.75 "V"$ 时，其栅源压降高达 $|V_( "GS,p" )| = 1.80 - 0.75 = bold(1.05 "V" ) >> |V_( "th,p" )| = 0.45 "V"$！此时顶上 PMOS 与底下 NMOS *双双处于强导通状态*，不仅输出电平半死不活逻辑错乱，更在 $1.80 "V"$ 电源到地之间烧出毫安级持续直通短路电流！从低压域跨往高压域*百分之百必须插入专用 Level Shifter*。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.4]] #h(5pt) (a) NRZ 每符号 $1 "bit"$：波特率 $112 "Gbaud"$，奈奎斯特基频 *$f_(N, "NRZ" ) = 56.0 "GHz"$*（铜线在此频点几乎衰减殆尽！）；PAM4 每符号 $2 "bit"$：波特率减半为 *$56.0 "Gbaud"$*，奈奎斯特基频折半至 *$f_(N, "PAM4" ) = 28.0 "GHz"$*（信道损耗骤减十几至二十多分贝！）。(b) 满幅一分为三只叠眼，每只小眼高度缩水为原来的 *$1\/3$*，对同幅度加性噪声天然亏掉 $20 log _(10)(3) approx bold(9.54 "dB" )$ 信噪比（故 $112 "Gb/s"$ PAM4 链路普遍强制开启 FEC（前向纠错） 兜底误码率）。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.5]] #h(5pt) 联立方程组 $c_0 + c_1 = 1.00$ 与 $c_0 - c_1 = 0.50$：两式相加得 $2 c_0 = 1.50 => bold(c_0 = 0.75)$；两式相减得 $2 c_1 = 0.50 => bold(c_1 = 0.25)$。]


#block(above: 1.05em, below: 1.05em, width: 100%)[#box(fill: rgb("#ecfdf5"), stroke: 0.45pt + rgb("#a7f3d0"), inset: (x: 6pt, y: 1.8pt), radius: 4pt)[#text(size: 8.8pt, weight: "bold", fill: rgb("#047857"))[答 3.6]] #h(5pt) 跨卷系统级三步定位实验：① *查卷二→卷四本振小数杂散/折叠噪声（Reciprocal Mixing）*：保持 DSP 工作，仅将 PLL 信道切回整数倍频点（关掉 $Sigma Delta$ 调制器）或外接干净测试本振——若灵敏度立刻恢复，真凶为小数分频整数边界杂散或电荷泵非线性噪声折叠恶化了本振混频噪底；② *查卷五→卷一/卷三供电与衬底耦合（PI + Guard Ring）*：把数字 DSP 主频从 $200 "MHz"$ 改频或暂关 DSP 时钟门控，观察 ADC 输出 FFT 上是否在 $200 "MHz"$ 混叠频点出现强杂散——定位数字开关尖峰是否经共享地线弹跳或 LDO 中频 PSRR 谷底窜入 ADC 基准源 $V_( "ref" )$ 与 VCO；③ *查卷五→卷三时钟同频拍频干扰*：核查 $200 "MHz"$ 数字主时钟谐波（如 $12 times 200 "MHz" = 2400 "MHz"$！）是否恰好落进 $2.4 "GHz"$ 射频接收天线/片上电感磁耦合频段自扰！]

#context [#metadata((vol: "vol5", pages: counter(page).final().first(), pdf: "book/siliconpath-vol5-digital.pdf", volume: "卷五 数字与系统")) <sp-vol-meta>]
