# 第 4 章 Bandgap 基准与 LDO（Low-Dropout Regulator）：打造芯片里的定海神针

<!-- @node: analog.bandgap-reference -->

如果把整颗芯片比作一座精密运转的城市，模数转换器（ADC）是磅秤，锁相环（PLL）是钟楼，运算放大器是加工车间。可再精密的磅秤，如果它手里的“一千克标准砝码”冬天变重、夏天变轻，或者车间电压一开空调就跌掉 $15\%$，所有测量数字都将沦为笑话。

在真实的硅片内部，**没有任何一种天然元件是恒定不变的**：外部电池电压会从 $4.2\text{ V}$ 一路掉到 $3.0\text{ V}$；环境温度横跨 $-40^\circ\text{C} \sim 125^\circ\text{C}$；多晶硅电阻每升温 $100^\circ\text{C}$ 可漂移 $10\%\sim 20\%$；MOS 管阈值电压与迁移率更随温度剧烈下滑。本章我们要解决芯片供电与偏置体系最迷人的两个终极问题：
1. **Bandgap 基准（Bandgap Reference, BGR）**：怎么用两样各自随温度剧烈漂移的元件，“以毒攻毒”拼出一把横跨 $165^\circ\text{C}$ 纹丝不动的 **$1.20\text{ V}$ 黄金电压标尺**？
2. **LDO（Low-Dropout Regulator, LDO）**：怎么拿着这把微安级基准标尺，在脏乱差的电池/开关电源输入下，为全芯片隔出一片低纹波、负载突变也不塌陷的**干净供电绿洲**？

## 4.1 Bandgap 基准：正温漂与负温漂的精妙对冲

既然单一物理量都会随温度 $T$ 变化，破局之道只能是寻找一个**随温度下降的电压（负温度系数，CTAT）**，再寻找一个**随温度上升的电压（正温度系数，PTAT）**，按恰当权重把它们加在一起，令斜率一正一负精确归零！

幸运的是，在任何标准 CMOS 工艺的衬底和阱之间，都天然寄生着垂直 PNP 双极型晶体管（BJT，连接成基极-集电极接地二极管即可使用），它一个人就同时揣着这两把钥匙。

@FIG14

### 1. 负温度系数项（CTAT）：PN 结正向导通压降 $V_{\text{BE}}$

由半导体 PN 结指数方程 $I_C = I_S \exp(V_{\text{BE}} / V_T)$ 反解基射极电压（其中热电压 $V_T = kT/q$，在室温 $T = 300\text{ K}$ 下精确等于 $25.85\text{ mV}$）：

$$V_{\text{BE}} = V_T \ln\!\left(\frac{I_C}{I_S}\right)$$

很多初学者一看公式前头乘着 $V_T \propto T$，会误以为 $V_{\text{BE}}$ 随温度升高而增大。**恰恰相反！** 分母里的反向饱和电流 $I_S \propto T^{3+m} \exp\!\left(-\frac{E_g}{kT}\right)$ 受硅带隙能量 $E_g$ 支配，温度每升高一点，本征载流子浓度呈指数级暴增，$\ln(I_C/I_S)$ 的急剧缩水远远压倒了前面 $V_T$ 的线性增长。结果在恒流偏置下，室温附近 $V_{\text{BE}} \approx 0.72\text{ V}$ 呈现出非常稳定的**负温度系数**：

$$\frac{\partial V_{\text{BE}}}{\partial T} \approx -1.6\text{ mV/K} \quad (\text{典型范围 }-1.5 \sim -1.8\text{ mV/K})$$

### 2. 正温度系数项（PTAT）：两个不同电流密度 PN 结的电压差 $\Delta V_{\text{BE}}$

既然单个 $V_{\text{BE}}$ 里讨厌的工艺与温度敏感项全藏在饱和电流 $I_S$ 里，怎样才能把 $I_S$ 彻底消掉，只把干净的热电压 $V_T = kT/q$ 提纯出来？

> **破障慢镜头：为什么两只大小不同的二极管一相减，所有脏工艺常数瞬间归零？**
>
> 摆放两只结构完全相同的寄生 PNP 二极管：$Q_1$ 只放 $1$ 个单位发射极面积，而 $Q_2$ 用 $m$ 个完全相同的单位管并联（常见取 $m = 8$，摆成 $3\times 3$ 中心放 $Q_1$、周围一圈 8 颗放 $Q_2$ 的完美共质心阵列！）。用顶部 1:1 匹配电流镜向两支路灌入相等电流 $I_1 = I_2 = I$：
> 1. **写出两管各自的结电压**：由于 $Q_2$ 面积是 $Q_1$ 的 $m$ 倍，其饱和电流严格满足 $I_{S2} = m \cdot I_{S1}$：
>    $$V_{\text{BE1}} = V_T \ln\!\left(\frac{I}{I_{S1}}\right), \qquad V_{\text{BE2}} = V_T \ln\!\left(\frac{I}{m I_{S1}}\right)$$
> 2. **两式相减**：利用高中对数法则 $\ln A - \ln B = \ln(A/B)$：
>    $$\Delta V_{\text{BE}} = V_{\text{BE1}} - V_{\text{BE2}} = V_T \ln\!\left(\frac{I / I_{S1}}{I / (m I_{S1})}\right) = V_T \ln(m) = \frac{k T}{q} \ln(m)$$
> 3. **惊叹这一刻的物理纯净度**：电流 $I$ 约掉了！与掺杂浓度和温度指数纠缠的饱和电流 $I_{S1}$ 也**连根约掉了**！剩下的三个字母里，$k$ 是玻尔兹曼常数，$q$ 是单个电子电荷，$m$ 是版图上数出来的整数个数（$8$）。它的温度斜率只由宇宙基本物理常数决定：
>    $$\frac{\partial V_T}{\partial T} = +\frac{k}{q} \approx +0.08617\text{ mV/K}$$
> - **极限自检**：当 $m = 1$（两管面积一模一样）时，$\ln(1) = 0 \implies \Delta V_{\text{BE}} = 0$，合理；当 $T \to 0\text{ K}$ 绝对零度时，$\Delta V_{\text{BE}} \to 0$，纯粹正比于绝对温度（PTAT）！

### 3. 拼出零温漂的神奇数字 $1.205\text{ V}$

现在账本一目了然：$V_{\text{BE}}$ 每开尔文跌 $-1.60\text{ mV}$，而裸热电压 $V_T$ 每开尔文只涨 $+0.0862\text{ mV}$（矮了约 $18.6$ 倍）。我们只需用无源电阻比值把 $\Delta V_{\text{BE}}$ 放大 $M_{\text{gain}}$ 倍，再叠加上一个 $V_{\text{BE}}$：

$$V_{\text{REF}}(T) = V_{\text{BE}}(T) + K \cdot V_T(T), \qquad K = \frac{R_2}{R_1}\ln(m)$$

令室温 $T_0 = 300\text{ K}$ 处总温度导数为零：

$$\frac{\partial V_{\text{REF}}}{\partial T} = -1.60\text{ mV/K} + K \times (+0.08617\text{ mV/K}) = 0 \implies K \approx \mathbf{18.57}$$

代回室温数值核算合成出的总电压：

$$V_{\text{REF}}(300\text{ K}) \approx 0.725\text{ V} + 18.57 \times 0.02585\text{ V} \approx 0.725\text{ V} + 0.480\text{ V} = \mathbf{1.205\text{ V}}$$

这绝不是巧合——$1.205\text{ V}$ 恰好对应硅材料外推至绝对零度时的带隙宽度电压 $E_{g0}/q$，“Bandgap Reference（Bandgap 基准）”正由此得名！由于 $V_{\text{BE}}(T)$ 还带有一点微弱的 $T\ln T$ 高阶弯曲，一阶抵消后的图 14(a) 绿线呈现一条中心在室温拱起的极平缓抛物线，在 $-40^\circ\text{C} \sim 125^\circ\text{C}$ 全温区内总波动约 $2 \sim 4\text{ mV}$（温度系数约 $15 \sim 25\text{ ppm/}^\circ\text{C}$）。

## 4.2 简并零电流死点（Startup）与低压 Sub-1V Bandgap 演进

读懂了 $1.205\text{ V}$ 的合成公式，如果你只画好核心环路就直接送去流片，回片上电后极大概率会测到 **$V_{\text{REF}} = 0.00\text{ V}$**！

原因藏在图 14(b) 的自偏置再生曲线里：为了让基准电流完全摆脱外部电源 $V_{\text{DD}}$ 的波动，带隙核心用运算放大器把左右两个节点电位钳成相等（$V_X = V_Y$），迫使电阻 $R_1$ 上产生自举 PTAT 电流 $I_{\text{PTAT}} = \frac{V_T \ln m}{R_1}$。然而在 $I_1 = I_2 = 0$ 原点处，左右节点电压也严格相等（$0 = 0$），所有 MOS 管关断、所有二极管零电流——这也是一个**完全合法的稳定平衡死点**！

因此，**任何自偏置基准源与恒跨导偏置电路，都必须配备可靠的启动电路（Startup Circuit）**：
1. 上电瞬间检测到核心偏置电流为零，启动管强行向误差放大器或电流镜栅极拽走一股启动电流，把电路“踢”离原点死区；
2. **更关键的第二条铁律**：一旦核心正常建立起 $I_{\text{PTAT}}$，检测节点翻转，**必须把启动支路彻底关死（零残余注入电流）**——否则在高温或极端电压角下，关不干净的启动电流会直接污染黄金基准值！

此外，当先进工艺电源降到 $V_{\text{DD}} = 0.9\text{ V}$ 时，连 $1.205\text{ V}$ 都比电源还高，传统电压相加型带隙根本摆不下！现代芯片普遍改用 **Banba 电流求和型亚 1 V Bandgap 基准**：不直接叠电压，而是先把负温漂电流 $I_{\text{CTAT}} = V_{\text{BE}} / R_a$ 与正温漂电流 $I_{\text{PTAT}} = \Delta V_{\text{BE}} / R_b$ 在同一节点**按电流相加**，流过一只缩放输出电阻 $R_3$，就能自由定制出 $0.60\text{ V}$ 或 $0.50\text{ V}$ 的任意低压零温漂基准！

### 例题 4.1 · 经典运放钳位型 Bandgap 基准参数手算与失调敏感度

采用发射极面积比 $m = 8$ 的寄生 PNP 对管设计 Bandgap 基准。室温 $T = 300\text{ K}$ 下 $V_T = 25.85\text{ mV}$，单管偏置在 $10\ \mu\text{A}$ 时 $V_{\text{BE1}} = 0.725\text{ V}$，$\partial V_{\text{BE}}/\partial T = -1.60\text{ mV/K}$。(a) 求 $\Delta V_{\text{BE}}$，以及为设定支路 PTAT 电流 $I = 10.0\ \mu\text{A}$ 所需的电阻 $R_1$；(b) 求实现 $300\text{ K}$ 零温度斜率所需的串联电阻 $R_2$ 与输出电压 $V_{\text{REF}}$；(c) 若钳位运放存在 $V_{\text{os}} = +2.0\text{ mV}$ 输入失调电压，输出基准会被打偏多少毫伏？

**解：**

(a) 面积比 $m = 8$，$\ln(8) = 2.0794$：

$$\Delta V_{\text{BE}} = 25.85\text{ mV} \times 2.0794 = \mathbf{53.75\text{ mV}}$$

$$R_1 = \frac{\Delta V_{\text{BE}}}{I} = \frac{53.75\text{ mV}}{10.0\ \mu\text{A}} = \mathbf{5.375\text{ k}\Omega}$$

(b) 由零斜率权重 $K = \frac{R_2}{R_1}\ln(8) = \frac{1.60}{0.08617} = 18.568$ 解出电阻比与 $R_2$：

$$\frac{R_2}{R_1} = \frac{18.568}{2.0794} = \mathbf{8.930} \implies R_2 = 8.930 \times 5.375\text{ k}\Omega = \mathbf{48.00\text{ k}\Omega}$$

$$V_{\text{REF}} = V_{\text{BE1}} + I \cdot R_2 = 0.725\text{ V} + 10.0\ \mu\text{A} \times 48.00\text{ k}\Omega = \mathbf{1.205\text{ V}}$$

(c) **触目惊心的失调放大效应**：钳位运放的输入失调 $V_{\text{os}}$ 直接叠在原本仅 $53.75\text{ mV}$ 的小电压 $\Delta V_{\text{BE}}$ 上，被相同的电阻比 $(1 + R_2/R_1)$ 一并放大（严算支路：$V_{\text{REF}} = V_{\text{BE1}} + \frac{R_2}{R_1}(\Delta V_{\text{BE}} + V_{\text{os}})$）：

$$\Delta V_{\text{REF,err}} \approx \frac{R_2}{R_1} V_{\text{os}} = 8.93 \times 2.0\text{ mV} = \mathbf{+17.9\text{ mV}} \quad (+1.48\%！)$$

**工程点评：** 看到 (c) 的数字，你就彻底明白了带隙设计的第一大死穴：**区区 $2\text{ mV}$ 的运放随机失调，居然在基准输出端被放大了近 $9$ 倍，炸出 $18\text{ mV}$ 的巨型偏差（远超温度弯曲本身）！** 工程上克服它的三件法宝是：① 增大面积比 $m$（或串联两级结）抬高 $\Delta V_{\text{BE}}$ 基数；② 放大器输入对管采用大沟长、大面积（遵循 Pelgrom 定律压低 $\sigma(V_{\text{os}})$）或引入斩波稳定（Chopper Stabilization）实时消失调；③ 出厂熔丝/寄存器单温点修调（Trimming）。

<!-- @node: analog.ldo-regulator -->

## 4.3 LDO（Low-Dropout Regulator）：移动的双极点与中频 PSRR 谷底

有了微安级、高内阻的带隙标尺 $V_{\text{REF}}$，我们还不能拿它直接给耗电几十毫安的射频 VCO 或 ADC 供电——只要被抽走 $1\text{ mA}$，基准电压就立刻塌陷。我们需要雇一名强壮的“水坝闸门工”：**LDO（Low-Dropout Regulator）**，如图 15(a) 所示。

@FIG15

误差放大器（EA）盯紧分压采样点 $\beta V_{\text{OUT}} = \frac{R_2}{R_1 + R_2} V_{\text{OUT}}$ 与基准 $V_{\text{REF}}$ 的差值，动态调节顶部巨型 PMOS 功率调整管（Pass Transistor）$M_p$ 的栅极电压，在负载电流 $I_{\text{LOAD}}$ 剧烈变化时维持恒定输出：

$$V_{\text{OUT}} = \left(1 + \frac{R_1}{R_2}\right) V_{\text{REF}}$$

为节省功耗，输入与输出的压差（Dropout Voltage，$V_{\text{DO}} = V_{\text{IN}} - V_{\text{OUT}}$）往往被压缩到仅 **$100 \sim 200\text{ mV}$**。这意味着功率管 $M_p$ 的宽长比必须做得极其庞大（$W$ 常达数毫米！），栅极寄生电容 $C_{\text{gate}}$ 高达数十皮法。于是，一场凶险的稳定性危机悄然成形。

> **破障慢镜头：为什么普通运放在满载时最难稳，而外接大电容型 LDO 偏偏在“零负载睡眠态”最容易自激振荡？**
>
> 数一数图 15(a) 反馈环路里的两个低频极点：
> 1. **内部栅极极点 $\omega_{p,\text{gate}} = \frac{1}{R_{\text{ea}} C_{\text{gate}}}$**：误差放大器输出阻抗 $R_{\text{ea}}$ 很大，功率管栅电容 $C_{\text{gate}}$ 也很大，这个极点常落在几十千赫兹到几兆赫兹。
> 2. **输出负载极点 $\omega_{p,\text{out}} = \frac{1}{R_{\text{out,pass}} C_{\text{OUT}}}$**：这里功率管的小信号输出电阻 $R_{\text{out,pass}} = r_{o,p} \approx \frac{1}{\lambda I_{\text{LOAD}}}$ 与负载电流成**反比**！
>    - 当芯片全速运转（**重载 $I_{\text{LOAD}} = 50\text{ mA}$**）时，$r_{o,p}$ 很小（仅数十欧姆），输出极点或内部极点拉得很开，环路安然无恙；
>    - 一旦芯片切入待机休眠（**轻载 $I_{\text{LOAD}} = 10\ \mu\text{A}$，缩水 $5000$ 倍！**），$r_{o,p}$ 暴涨 $5000$ 倍，输出极点从远端一路狂奔内缩（或者在片外微法级大电容为主极点的传统 LDO 中，主极点随轻载左移的同时功率管跨导 $g_{mp} \propto \sqrt{I_{\text{LOAD}}}$ 衰减得比极点慢，或与内部栅极极点撞车）——**两个低频极点双双落进交越频率以内，相位直奔 $-180^\circ$，LDO 在待机夜深人静时突然自激振荡！**
> - **工程铁律**：验证任何一颗 LDO 的稳定性（STB），**绝不能只跑额定满载电流**，必须横扫从最小漏电极限（$I_{\text{LOAD}} = 0 / 1\ \mu\text{A}$）到峰值满载（$I_{\text{max}}$）的对数全电流网格，外加全 PVT 工艺角！

### 电源抑制比（PSRR）的三段接力赛

给敏感的 VCO 或高精度 ADC 供电时，我们买 LDO 最看重的指标是它能把上游开关电源（DC-DC Buck）在 $1\text{ MHz} \sim 10\text{ MHz}$ 处的几十毫伏开关纹波挡掉多少分贝——这就是**电源抑制比（Power-Supply Rejection Ratio, PSRR）**。对照图 15(b)，全频段 PSRR 由三支队伍分段接力：

1. **低频段（DC $\sim$ 数十 kHz）：靠误差放大器高环路增益**。只要环路增益 $|T(j\omega)|$ 高达 $60\text{ dB}$，任何试图漏到输出端的低频电源起伏都会被 EA 反向拧动功率管栅极强行抹平。
2. **中频危险谷底（数百 kHz $\sim$ 数 MHz）：最脆弱的交接棒真空期！** 频率越过 LDO 环路单位增益带宽 $\omega_u$ 后，误差放大器已经反应不过来（$|T| < 1$），主动抑制能力清零；偏偏此时输出去耦电容 $C_{\text{OUT}}$ 的容抗 $1/(\omega C_{\text{OUT}})$（加上封装寄生电感 ESL/电阻 ESR）还没低到足以把纹波旁路接地——结果在 $1 \sim 10\text{ MHz}$ 处出现深深的 **PSRR 劣化谷底**，恰好撞在前端 DC-DC 开关频率及其谐波上！
3. **远高频段（数十 MHz 以上）：靠片上/片外去耦电容 $C_{\text{OUT}}$ 无源分压旁路**。频率极高时低感去耦电容近似交流短路接地，但若选用了寄生串联电感（ESL）过大的片外电容，越过自谐振点后电容变电感，高频 PSRR 会再次反弹恶化。

### 例题 4.2 · 片上无片外电容（Capless）LDO 的负载阶跃跌落与压差核算

某片上 Capless LDO 直接为数字/混频模块供 $V_{\text{OUT}} = 1.00\text{ V}$，输入电源 $V_{\text{IN}} = 1.15\text{ V}$（允许最小压差 $V_{\text{DO}} = 150\text{ mV}$），最大负载电流 $I_{\max} = 20.0\text{ mA}$。片上仅能集成 $C_{\text{OUT}} = 100\text{ pF}$ 本地去耦电容，LDO 闭环带宽为 $f_u = 10.0\text{ MHz}$（近似环路响应死区时间 $t_{\text{resp}} \approx \frac{1}{2\pi f_u}$）。(a) 为保证满载下 PMOS 功率管仍工作在饱和区（$V_{\text{SD}} \ge V_{\text{ov,p}}$），其最大允许过驱动电压 $V_{\text{ov,p}}$ 与最小等效导通内阻界限是多少？(b) 当负载在极短时间内从 $0\text{ mA}$ 阶跃跳变至 $20.0\text{ mA}$ 时，在环路来得及拧开功率管之前，输出电压瞬间跌落 $\Delta V_{\text{droop}}$ 有多大？怎样补救？

**解：**

(a) 满载时功率管源漏压降仅为 $V_{\text{SD}} = V_{\text{IN}} - V_{\text{OUT}} = 1.15 - 1.00 = 150\text{ mV}$。要维持饱和区高阻抗与有源 PSRR 隔离，必须满足：

$$V_{\text{ov,p}} \le V_{\text{DO}} - V_{\text{margin}} \approx 150\text{ mV} - 30\text{ mV} = \mathbf{120\text{ mV}}$$

（对应跨导效率 $g_m/I_D \ge 16.7\ \text{V}^{-1}$，在 $20\text{ mA}$ 大电流下需要极宽的并联指状版图阵列，且金属连线寄生电阻压降必须严控在 $10\text{ mV}$ 以内！）

(b) 环路反应死区时间约为：

$$t_{\text{resp}} \approx \frac{1}{2\pi \times 10.0\text{ MHz}} \approx 15.9\text{ ns}$$

在这 $15.9\text{ ns}$ 真空期内，误差放大器来不及拉低功率管栅压，$20.0\text{ mA}$ 突发电流只能全靠 $100\text{ pF}$ 电容“割肉吐电荷”硬撑：

$$\Delta V_{\text{droop}} \approx \frac{\Delta I_{\text{LOAD}} \cdot t_{\text{resp}}}{C_{\text{OUT}}} = \frac{20.0\text{ mA} \times 15.9\text{ ns}}{100\text{ pF}} = \mathbf{3.18\text{ V} \quad (\text{彻底崩盘塌穿到地！})}$$

**工程点评：** 这组触目惊心的数字解释了为什么**片上无大电容（Capless）LDO 的瞬态响应是模拟电源设计最硬的骨头**！仅有 $100\text{ pF}$ 片上电容时，$10\text{ MHz}$ 常规模拟环路根本救不住 $20\text{ mA}$ 突发阶跃。工业界必须三管齐下：① 把片上电容加到 $0.5 \sim 2\text{ nF}$（或借封装硅电容至数十 $\text{nF}$）；② 采用**翻转电压跟随器（Flipped Voltage Follower, FVF）超级源随缓冲**把局域闭环响应推到 $100\text{ MHz}$ 以上（$t_{\text{resp}} < 1.5\text{ ns}$）；③ 增加动态欠压尖峰检测快速充电支路，只在跌落超 $20\text{ mV}$ 瞬间猛抽功率管栅极电荷救急。

> **钓鱼纠偏：PMOS 功率管如果被压差挤进了线性区（三极管区），输出直流电压照样还是稳在 $1.00\text{ V}$，那让它在线性区工作不还能省面积吗？**
>
> **大错特错！** 一旦功率管跌入深线性区，它就从一只“高内阻隔离电流源”退化成了一根几欧姆的“直通导电阻丝”：$V_{\text{IN}}$ 上的高频开关电源纹波将不再受饱和沟道高阻阻拦，浩浩荡荡直接灌进 $V_{\text{OUT}}$，中高频 **PSRR 会瞬间暴跌 $25 \sim 40\text{ dB}$**，紧接着后端的 VCO 就长满电源杂散！

## 4.4 本章小结与梯度练习

- **Bandgap 基准核心**：利用 $V_{\text{BE}}$ 的负温漂（$\approx -1.6\text{ mV/K}$）与面积比对管提纯出的 $\Delta V_{\text{BE}} = V_T \ln m$ 正温漂相加，在约 $1.205\text{ V}$ 处达成一阶零温度系数；必须严防运放输入失调被放大 $(R_2/R_1)$ 倍，并配备可靠的零残余启动电路。
- **LDO 双挑战**：输出极点与功率管跨导随负载电流横跨 $3 \sim 4$ 个数量级剧烈游移，必须全负载、全角扫描 STB；全频段 PSRR 在环路交越带宽附近存在最危险的中频谷底，瞬态跌落近似为 $\Delta I \cdot t_{\text{resp}} / C_{\text{OUT}}$。

### 练习

**4.1（直觉：为什么带隙版图偏爱 $m=8$ 而不是 $m=7$ 或 $m=10$？）** 在绘制 Bandgap 基准的寄生 PNP 阵列版图时，几乎所有教科书和工业界 IP 都首选 $1:8$（共 9 颗单元管）或 $1:24$（共 25 颗单元管），很少选 $1:7$ 或 $1:10$。请从二维几何对称性说明原因。

**4.2（直觉：启动电路没关断的后果）** 某 Bandgap 基准在室温 TT 角仿真输出精准为 $1.204\text{ V}$，但在 FF 高温 $125^\circ\text{C}$、高电源电压角下输出突然飙升至 $1.38\text{ V}$。最优先怀疑哪个子电路出了什么问题？

**4.3（直觉：LDO 输出电容的串联寄生电阻 ESR 是敌是友？）** 在使用片外陶瓷或钽电容做主极点的传统 LDO 中，输出电容自带一点微小的等效串联电阻 $R_{\text{ESR}}$ 会在环路里引入什么频域特征？过大或过小分别有什么隐患？

**4.4（数值计算：亚 1 V 电流求和型 Banba 带隙）** 在 $V_{\text{DD}} = 0.90\text{ V}$ 下采用 Banba 电流求和结构：$I_{\text{REF}} = \frac{V_{\text{BE}}}{R_a} + \frac{V_T \ln 8}{R_b}$，再流过输出电阻 $R_3$ 得到 $V_{\text{REF}} = I_{\text{REF}} R_3$。设 $300\text{ K}$ 下 $V_{\text{BE}} = 0.720\text{ V}$，$\partial V_{\text{BE}}/\partial T = -1.60\text{ mV/K}$，$V_T = 25.85\text{ mV}$。若选 $R_b = 5.375\text{ k}\Omega$，求：(a) 实现零温漂电流所需的 $R_a$；(b) 若目标输出基准电压恰好为 $0.600\text{ V}$，求 $R_3$。

**4.5（数值计算：LDO 瞬态跌落电容预算）** 某射频本振专用 LDO 环路等效响应时间为 $t_{\text{resp}} = 40\text{ ns}$。当发射机突发开启产生 $\Delta I_{\text{LOAD}} = 15\text{ mA}$ 阶跃时，规定输出电压瞬态跌落不得超过 $25\text{ mV}$。输出端至少需要挂载多大的有效去耦电容 $C_{\text{OUT}}$？

**4.6（排查：VCO 频谱两侧出现 $\pm 2\text{ MHz}$ 杂散）** 一颗由前端 $2\text{ MHz}$ DC-DC 降压转换器经片上 LDO 供电的 $2.4\text{ GHz}$ PLL，在载波两侧 $\pm 2\text{ MHz}$ 处测到高达 $-42\text{ dBc}$ 的杂散。量测发现 DC-DC 输出在 $2\text{ MHz}$ 有 $20\text{ mV}_{\text{pp}}$ 纹波，而 LDO 数据手册封面标称“DC PSRR = $70\text{ dB}$”。请算一笔账揭穿问题真相，并给出两条改进措施。

### 答案要点

4.1 $1 + 8 = 9 = 3 \times 3$、$1 + 24 = 25 = 5 \times 5$ 恰好排成完美的正方形二维共质心矩阵：把单个核心管 $Q_1$ 放在正中央，外围环绕 8 颗（或 24 颗）完全相同的 $Q_2$ 单元（再加一圈虚设哑元），能同时在 $X$ 轴和 $Y$ 轴两个方向 $100\%$ 抵消芯片线性温度梯度与工艺应力梯度。

4.2 **启动电路（Startup）在高温高电压快角下未能彻底关断**（例如阈值下降导致关断检测反相器未翻转或漏电流直灌核心节点），持续向 PTAT 环路注入与电源相关的额外电流，抬高并破坏了基准电压。

4.3 $R_{\text{ESR}}$ 与 $C_{\text{OUT}}$ 串联会生成一个**左半平面零点** $\omega_{z,\text{ESR}} = \frac{1}{R_{\text{ESR}} C_{\text{OUT}}}$。恰当的小 ESR 零点可以抵消内部栅极次极点的负相移、拯救传统 LDO 稳定性；但如果换用极低 ESR 的多层陶瓷电容使零点推得太远，环路可能因缺少相位补偿而振荡；反之若 ESR 过大，不仅零点过早抬平增益使高频极点暴露，还会在负载阶跃瞬间直接产生 $\Delta I \cdot R_{\text{ESR}}$ 的硬电压尖峰，并恶化高频旁路 PSRR。

4.4 (a) 令 $\frac{\partial I_{\text{REF}}}{\partial T} = \frac{-1.60\text{ mV/K}}{R_a} + \frac{0.08617\text{ mV/K} \times \ln 8}{5.375\text{ k}\Omega} = 0$，即 $\frac{R_a}{R_b} = \frac{1.60}{0.1792} = 8.930 \implies R_a = \mathbf{48.00\text{ k}\Omega}$。(b) 室温下 $I_{\text{REF}} = \frac{0.720}{48.00\text{ k}\Omega} + \frac{53.75\text{ mV}}{5.375\text{ k}\Omega} = 15.0\ \mu\text{A} + 10.0\ \mu\text{A} = 25.0\ \mu\text{A}$（恰等于 $1.205\text{ V} / 48.00\text{ k}\Omega$！），故输出 $0.600\text{ V}$ 需 $R_3 = \frac{0.600\text{ V}}{25.0\ \mu\text{A}} = \mathbf{24.0\text{ k}\Omega}$（恰好是 $R_a$ 的一半，电阻比定值！）。

4.5 $C_{\text{OUT}} \ge \frac{\Delta I_{\text{LOAD}} \cdot t_{\text{resp}}}{\Delta V_{\max}} = \frac{15\text{ mA} \times 40\text{ ns}}{25\text{ mV}} = \mathbf{24.0\text{ nF}}$（必须依赖封装内或片外陶瓷电容，单靠百皮法片上电容无法硬扛）。

4.6 数据手册封面的 $70\text{ dB}$ 只是**直流/低频 PSRR**！在 $2\text{ MHz}$ 频点处，LDO 往往正好掉进环路交越带宽附近的**中频 PSRR 谷底**（实际抑制可能仅剩 $15 \sim 20\text{ dB}$），仍有 $2 \sim 3\text{ mV}_{\text{pp}}$ 的 $2\text{ MHz}$ 纹波穿透到 VCO 电源轨，通过 VCO 电源灵敏度 $K_{\text{VDD}}$ 调频生成 $-42\text{ dBc}$ 强边带。改进：① 拓宽 LDO 误差放大器带宽或引入前馈纹波抵消（FFRC）抬高 $2\text{ MHz}$ 处 PSRR；② 在 LDO 与 VCO 之间加 RC/LC 无源滤波或增大低 ESL 本地去耦电容。
