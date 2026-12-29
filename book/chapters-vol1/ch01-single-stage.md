# 第 1 章 从一根 MOS 管到单级放大器与电流镜

<!-- @node: analog.landscape -->
<!-- @node: analog.mos-physics-biasing -->

一颗 MEMS 麦克风在安静房间里输出的电信号，幅值往往只有 $1\text{ mV}$；一根蓝牙天线接到的远端射频电压，甚至只有几十微伏。而芯片里的模数转换器（ADC）满摆幅却是 $1\text{ V}$——如果直接把微弱信号扔进数字化链路，它会连量化器的半格刻度（LSB）都掀不动，彻底淹没在底噪里。

模拟集成电路（Analog IC）的使命，就是在噪声、功耗、速度、线性度和有限电源电压（如 $V_{\text{DD}} = 1.2\text{ V}$）构成的六角形约束里，把信号**干净地放大、稳定地偏置、精确地传递**。在真正搭出运算放大器、Bandgap 基准和锁相环之前，我们只需要吃透一块最基础的乐高积木：**一根工作在饱和区的 MOS 晶体管**。

## 1.1 问题先于公式：怎样让电压“控制”电流？

如果把电路比作一套水利系统，电阻就像一段固定粗细的水管，电压和电流被死死锁在欧姆定律 $I = V / R$ 上，谁也无法放大谁。我们需要的是一个**阀门**：手指轻轻扭动旋钮（输入小电压 $\Delta V_{\text{GS}}$），就能调度主管道里强劲的水流（输出大电流 $\Delta I_D$）。

这就是 MOSFET 的本质——一个压控电流源。栅源电压 $V_{\text{GS}}$ 决定沟道开得多宽，漏源电压 $V_{\text{DS}}$ 决定水流被推得多急。为全章定量讨论方便，我们约定一组**教学用长沟道参考工艺参数**（明确标注：以下为帮助建立物理直觉的平方律示意模型，而非先进工艺实测或 BSIM 仿真数据）：

- 电源电压 $V_{\text{DD}} = 1.2\text{ V}$，阈值电压 $V_{\text{th}} = 0.40\text{ V}$，工作温度 $T = 300\text{ K}$；
- 跨导工艺常数 $\mu_n C_{\text{ox}} = 200\ \mu\text{A/V}^2$，在沟长 $L = 0.25\ \mu\text{m}$ 下沟长调制系数 $\lambda = 0.10\ \text{V}^{-1}$。

记过驱动电压 $V_{\text{ov}} = V_{\text{GS}} - V_{\text{th}}$。根据漏源电压 $V_{\text{DS}}$ 的高低，NMOS 有三个截然不同的工作区：

1. **截止区（$V_{\text{GS}} < V_{\text{th}}$）**：理想模型认为 $I_D = 0$。但真实硅片存在亚阈值指数漏电（室温约每降低 $60\text{–}90\text{ mV}$ 下降十倍），超低功耗芯片甚至专门把管子偏置在这一区（弱反型）榨取最高电流效率。
2. **线性区 / 三极管区（$V_{\text{DS}} < V_{\text{ov}}$）**：沟道从源到漏全程导通，MOS 管表现得像一只压控电阻：
$$I_D = \mu_n C_{\text{ox}} \frac{W}{L} \left( V_{\text{ov}} V_{\text{DS}} - \frac{V_{\text{DS}}^2}{2} \right)$$
3. **饱和区（$V_{\text{DS}} \ge V_{\text{ov}}$）**：漏端发生夹断，电流几乎不再随 $V_{\text{DS}}$ 大幅变化，只听命于 $V_{\text{GS}}$。计入沟长调制效应（有效沟长随 $V_{\text{DS}}$ 略微缩短）：
$$I_D = \frac{1}{2} \mu_n C_{\text{ox}} \frac{W}{L} V_{\text{ov}}^2 (1 + \lambda V_{\text{DS}})$$

@FIG1

如图 1 所示，抛物线 $V_{\text{DS}} = V_{\text{ov}}$ 把平面一分为二。左侧斜坡陡峭，电流受 $V_{\text{DS}}$ 牵制，适合做模拟开关；右侧曲线几乎水平，才是**放大器的黄金工作区**。在工程设计里，为抵抗工艺、电压与温度（PVT）波动，我们通常要求留出 $V_{\text{DS}} - V_{\text{ov}} \ge 50\text{–}80\text{ mV}$ 的饱和裕量。

### 小信号模型：一根管子的“增益天花板”

我们在某个安静的直流偏置点 $Q$ 附近施加微小扰动 $v_{\text{gs}}$ 和 $v_{\text{ds}}$，把曲线局部当成直线（泰勒一阶展开），得到两个最核心的小信号参数：

- **跨导 $g_m$**：把输入电压变化翻译成输出电流变化的能力：
$$g_m = \frac{\partial I_D}{\partial V_{\text{GS}}} = \frac{2 I_D}{V_{\text{ov}}} = \sqrt{2 \mu_n C_{\text{ox}} \frac{W}{L} I_D}$$
- **小信号输出电阻 $r_o$**：饱和区曲线并不绝对水平，其微弱斜率的倒数即为有限内阻：
$$r_o = \left( \frac{\partial I_D}{\partial V_{\text{DS}}} \right)^{-1} \approx \frac{1}{\lambda I_D}$$

把这两项相乘，就得到了单管在理想无穷大负载下所能挤出的最大电压增益——**本征增益（Intrinsic Gain）**：

$$g_m r_o \approx \frac{2}{\lambda V_{\text{ov}}}$$

这个简洁的公式揭示了一个深刻折中：在固定工艺 $\lambda$ 下，**想提高单管增益就必须压低 $V_{\text{ov}}$（或加长沟道 $L$ 以减小 $\lambda$）**，而压低 $V_{\text{ov}}$ 往往意味着管子面积暴增、工作频率下降。

> **钓鱼时刻：检查饱和区，到底看 $V_{\text{DS}} > V_{\text{GS}}$ 还是 $V_{\text{DS}} \ge V_{\text{ov}}$？**
>
> 新手最常犯的错误是要求“漏极电压必须高于栅极电压”才算饱和。错！判断条件是 $V_{\text{DS}} \ge V_{\text{GS}} - V_{\text{th}} = V_{\text{ov}}$。在 $V_{\text{DD}} = 1.2\text{ V}$ 的低压设计里，栅压比漏压高出一个阈值 $V_{\text{th}}$（$0.4\text{ V}$）依然稳稳饱和；白白浪费这 $0.4\text{ V}$，你的电路就根本叠不下第二层管子！

<!-- @node: analog.single-stage-amplifiers -->

## 1.2 共源放大器（CS）：把电流变回电压

单靠 MOSFET 本身只能输出电流 $i_d = g_m v_{\text{gs}}$。想获得电压增益，最直觉的办法是在漏极与电源 $V_{\text{DD}}$ 之间串接一只负载电阻 $R_D$——这就是**共源放大器（Common-Source, CS）**。源极接地，输入接栅极，输出从漏极取出。

输入电压 $v_{\text{in}}$ 稍微升高，电流 $i_d$ 增加，电阻 $R_D$ 上的压降 $i_d R_D$ 随之增大，于是输出电压 $v_{\text{out}} = V_{\text{DD}} - I_D R_D$ **下降**——因此 CS 是反相放大器：

$$A_v = \frac{v_{\text{out}}}{v_{\text{in}}} = -g_m (R_D \parallel r_o)$$

### 例题 1.1 · 电阻负载 vs 有源负载的摆幅死锁

使用本章教学参考工艺，把 $M_1$ 偏置在 $I_D = 200\ \mu\text{A}$、$V_{\text{ov}} = 0.20\text{ V}$（$V_{\text{GS}} = 0.60\text{ V}$）。(a) 求所需的宽长比 $W/L$、跨导 $g_m$、输出电阻 $r_o$ 与本征增益 $g_m r_o$；(b) 若接电阻负载 $R_D = 3.0\text{ k}\Omega$，求静态输出电压 $V_{\text{OUT,dc}}$ 与小信号增益；(c) 若改用输出电阻同样为 $r_{o,p} = 50.0\text{ k}\Omega$ 的 PMOS 有源电流源负载，增益能提升多少？

**解：**

(a) 由平方律饱和公式反解尺寸与小信号参数：

$$\frac{W}{L} = \frac{2 I_D}{\mu_n C_{\text{ox}} V_{\text{ov}}^2} = \frac{400\ \mu\text{A}}{200\ \mu\text{A/V}^2 \times 0.04\text{ V}^2} = 50 \quad (W = 12.5\ \mu\text{m})$$

$$g_m = \frac{2 I_D}{V_{\text{ov}}} = 2.00\text{ mS}, \qquad r_o = \frac{1}{\lambda I_D} = \frac{1}{0.10 \times 200\ \mu\text{A}} = 50.0\text{ k}\Omega$$

$$g_m r_o = 2.00\text{ mS} \times 50.0\text{ k}\Omega = 100 \quad (40.0\text{ dB})$$

(b) 接电阻 $R_D = 3.0\text{ k}\Omega$ 时：

$$V_{\text{OUT,dc}} = 1.2\text{ V} - 0.2\text{ mA} \times 3.0\text{ k}\Omega = 0.60\text{ V}$$

此时 $V_{\text{DS}} = 0.60\text{ V} \gg V_{\text{ov}} = 0.20\text{ V}$，饱和裕量高达 $400\text{ mV}$！小信号电压增益为：

$$A_{v,\text{res}} = -2.00\text{ mS} \times (3.0\text{ k}\Omega \parallel 50.0\text{ k}\Omega) = -2.00 \times 2.83 = -5.66\text{ V/V} \quad (15.1\text{ dB})$$

(c) 换用匹配的有源电流源负载（$r_{o,p} = 50.0\text{ k}\Omega$），交流等效负载瞬间跃升至 $r_o \parallel r_{o,p} = 25.0\text{ k}\Omega$：

$$A_{v,\text{act}} = -2.00\text{ mS} \times 25.0\text{ k}\Omega = -50.0\text{ V/V} \quad (34.0\text{ dB})$$

**工程点评：** 为什么我们不直接把电阻 $R_D$ 换大到 $50\text{ k}\Omega$ 去冲刺更高增益？算一笔账就明白了：$200\ \mu\text{A} \times 50\text{ k}\Omega = 10\text{ V}$！在 $1.2\text{ V}$ 电源上，这只大电阻会把 $M_1$ 直接压进深线性区甚至彻底截止。**电阻负载把“直流压降”和“交流斜率”死死绑在了一起，而 PMOS 有源负载则像一根近乎水平的负载线：直流只吃掉一个 $V_{\text{ov}}$（$0.2\text{ V}$），交流却给出 $50\text{ k}\Omega$ 的高阻抗！** 这正是片上模拟电路几乎清一色采用有源负载的根本原因。

@FIG2

## 1.3 源极退化与 Cascode：线性度与高增益的两板斧

### 源极退化：牺牲一点增益，换回线性度与高内阻

基本 CS 放大器有一个软肋：当输入摆幅稍大时，$g_m$ 随 $V_{\text{GS}}$ 剧烈变化，输出波形会产生严重失真。一个极其优雅的补救办法是在源极与地之间插入一只小电阻 $R_S$——输入电压升高时，源极电位跟着抬高，反过来**抵消**一部分 $V_{\text{GS}}$ 增量。这就是局部串联-串联负反馈。

忽略体效应建立直觉，等效跨导 $G_m$ 与输出电阻 $R_{\text{out}}$ 分别变为：

$$G_m = \frac{g_m}{1 + g_m R_S}, \qquad R_{\text{out}} = r_o + R_S + g_m r_o R_S$$

### 例题 1.2 · 给源极串一只 $500\ \Omega$ 电阻

在例题 1.1 的参考 NMOS（$g_m = 2.00\text{ mS}, r_o = 50.0\text{ k}\Omega$）源极串联 $R_S = 500\ \Omega$。求反馈因子 $g_m R_S$、等效跨导 $G_m$ 与输出电阻 $R_{\text{out}}$。

**解：**

$$g_m R_S = 2.00\text{ mS} \times 500\ \Omega = 1.00$$

$$G_m = \frac{2.00\text{ mS}}{1 + 1.00} = 1.00\text{ mS}, \qquad R_{\text{out}} = 50.0\text{ k}\Omega + 0.5\text{ k}\Omega + 100 \times 0.5\text{ k}\Omega = 100.5\text{ k}\Omega$$

**工程点评：** 注意这个美妙的对称性：$1 + g_m R_S = 2$ 把跨导压成一半，却同时把输出电阻**翻了一倍**！而且在 $R_S$ 上消耗的直流压降仅 $200\ \mu\text{A} \times 500\ \Omega = 0.10\text{ V}$。当电阻 $R_S \gg 1/g_m$ 时，跨导几乎退化成精确的 $G_m \approx 1/R_S$，不再畏惧硅片上晶体管漂移。

### Cascode（共源共栅）：把 $R_S$ 换成另一根晶体管！

顺着上面的式子想下去：既然输出电阻能被 $g_m r_o$ 倍地放大，为什么不干脆把底下的小电阻 $R_S$ 换成**另一根 NMOS 管 $M_1$（输出电阻 $r_{o1}$）**，让上面再叠一根栅极接恒压偏置的 $M_2$？这就是模拟电路史上最经典的结构——**Cascode（共源共栅）**。

$M_2$ 像一面盾牌，死死托住 $M_1$ 的漏极电位，让 $M_1$ 几乎感受不到输出端 $v_{\text{out}}$ 的大幅摆动；从上往下看，等效输出电阻暴涨为：

$$R_{\text{out}} = r_{o1} + r_{o2} + g_{m2} r_{o2} r_{o1} \approx g_{m2} r_{o2} r_{o1}$$

### 例题 1.3 · 一层 Cascode 能把增益拔高多少 dB？

若 Telescopic Cascode 的 $M_1$ 与 $M_2$ 参数完全相同（$g_m = 2.00\text{ mS}, r_o = 50.0\text{ k}\Omega$），求 NMOS 支路输出电阻 $R_{\text{out,cas}}$；若顶部配同样阻抗的 PMOS Cascode 有源负载，求理论电压增益 $|A_v|$。

**解：**

$$R_{\text{out,cas}} = 50\text{ k}\Omega + 50\text{ k}\Omega + 2.00\text{ mS} \times (50\text{ k}\Omega)^2 = 5.10\text{ M}\Omega$$

配匹配 PMOS Cascode 负载后，输出等效并联阻抗为 $R_{\text{out,cas}} / 2 = 2.55\text{ M}\Omega$，于是：

$$|A_{v,\text{cas}}| \approx g_{m1} \cdot \frac{R_{\text{out,cas}}}{2} = 2.00\text{ mS} \times 2.55\text{ M}\Omega = 5100\text{ V/V} \quad (74.2\text{ dB})$$

**工程点评：** 相比单管有源负载的 $34.0\text{ dB}$，只多叠了一层管子，增益就暴增 **$40.2\text{ dB}$（100 倍）**！但天下没有免费的午餐：如图 3(c) 所示，上下两对 Cascode 共吃掉 $4 V_{\text{ov}} = 0.80\text{ V}$，在 $1.2\text{ V}$ 电源里留给输出摆幅的窗口被猛砍到仅剩 $0.40\text{ V}$。当先进工艺 $V_{\text{DD}}$ 降到 $0.8\text{ V}$ 以下时，传统套筒式结构几乎喘不过气，设计师不得不转向折叠式 Cascode 或两级放大器。

@FIG3

## 1.4 共栅极与 Source Follower：三大单级拓扑全家福

MOS 管有栅、源、漏三个信号端。轮流把其中一端交流接地，我们就得到了单级放大的完整家族：

- **共栅放大器（CG）**：栅极接直流偏置（交流地），信号从**源极**灌入、从漏极流出。它输入阻抗很低（约 $1/g_m$），天然适合做高速电流缓冲器或射频低噪声放大器的 $50\ \Omega$ 阻抗匹配端，而且因为栅极静止，几乎消除了讨厌的 Miller 电容倍增效应。
- **Source Follower（SF / 共漏 CD）**：漏极接电源（交流地），信号从栅极进、从**源极**出。它电压增益略低于 $1$，却拥有无穷大直流输入阻抗和极低的输出阻抗（约 $1/g_m$），是驱动大电容负载或片外引脚的绝佳“缓冲垫”。

@FIG4

### 例题 1.4 · 为什么 Source Follower 的增益总是到不了 $1.00$？

用我们的参考 NMOS（$g_m = 2.00\text{ mS}, r_o = 50.0\text{ k}\Omega$）搭一只 Source Follower，设衬底体效应比例 $\chi = g_{mb} / g_m = 0.20$。求空载电压增益、输出电阻 $R_{\text{out,sf}}$ 以及接入 $R_L = 5.0\text{ k}\Omega$ 负载后的实际增益。

**解：**

由于源极电压随信号上下浮动，而衬底电位固定在 GND，$V_{\text{SB}}$ 变化会通过体效应反向调节阈值电压 $V_{\text{th}}$，相当于多了一个并联跨导 $g_{mb}$：

$$A_{v,\text{nl}} = \frac{g_m}{g_m + g_{mb}} = \frac{1}{1 + \chi} = \frac{1}{1.20} = 0.833$$

$$R_{\text{out,sf}} = \frac{1}{g_m (1 + \chi) + 1/r_o} = \frac{1}{2.40\text{ mS} + 0.02\text{ mS}} = 413.2\ \Omega$$

接入负载 $R_L = 5.0\text{ k}\Omega$ 后，相当于再做一次分压（等效并联负载 $R_L \parallel r_o = 4.545\text{ k}\Omega$）：

$$A_{v,\text{load}} = \frac{g_m (R_L \parallel r_o)}{1 + g_m (1 + \chi)(R_L \parallel r_o)} = \frac{9.09}{1 + 10.91} = 0.763$$

**工程点评：** 哪怕完全空载，体效应也会把 NMOS Source Follower 的增益钉死在 $0.83$ 左右，而且随着输入共模上升，非线性阈值变化还会悄悄注入二次谐波失真。若工艺提供深 N 阱（Deep N-Well）或使用独立 N 阱 PMOS Source Follower，把源极与体端短接即可根治体效应。

下面用一张总表把四种核心单级拓扑收拢在一处，方便随时速查：

| 拓扑 | 输入 / 输出端 | 输入阻抗 $R_{\text{in}}$ | 输出阻抗 $R_{\text{out}}$ | 增益量级与极性 | 核心应用场景 |
| --- | --- | --- | --- | --- | --- |
| 共源（CS） | G / D | 高（$\infty$） | $R_D \parallel r_o$ | 高，反相 | 主力电压增益级 |
| 退化共源 | G / D | 高（$\infty$） | $r_o + (1+g_m r_o)R_S$ | 中，反相（高线性） | 低失真跨导放大 |
| 共源共栅 | G / D | 高（$\infty$） | $\approx g_m r_o^2$ | 极高，反相 | 高增益 OTA、电流源 |
| 共栅（CG） | S / D | 低（$\approx 1/g_m$） | 高（$\approx g_m r_o R_S$） | 中/高，同相 | 电流缓冲 / RF 匹配 |
| 源随（SF） | G / S | 高（$\infty$） | 低（$\approx 1/g_m$） | $< 1$，同相 | 电压缓冲 / 电平移位 |

<!-- @node: analog.current-mirrors -->

## 1.5 电流镜与偏置网络：怎么精准“复印”电流？

放大器离不开精准的偏置电流 $I_D$。如果给芯片里几百个晶体管各配一只独立电阻去分压定流，既占面积又会随电源电压剧烈漂移。聪明的做法是**集中生产一份黄金基准电流 $I_{\text{REF}}$**，让它流进一只漏栅短接的二极管连接管 $M_1$——$M_1$ 会自动“自洽”出一个恰好维持该电流的栅压 $V_{\text{GS}}$；再把这根栅压总线连到任意多只尺寸按比例排布的 $M_2, M_3, \dots$ 上，就能把电流干净地复印到全芯片各处。

然而实际“复印件”和“原件”之间存在两类误差：

1. **系统性沟长调制误差（CLM）**：$M_1$ 的漏压被强行锁在 $V_{\text{DS1}} = V_{\text{GS}}$，但 $M_2$ 的漏极却连着后面的工作电路，$V_{\text{DS2}}$ 可能高出一大截：
$$\frac{I_{\text{OUT}}}{I_{\text{REF}}} = \frac{(W/L)_2}{(W/L)_1} \cdot \frac{1 + \lambda V_{\text{DS2}}}{1 + \lambda V_{\text{DS1}}}$$
2. **随机失配（Pelgrom 定律）**：硅片上掺杂原子数和氧化层厚度的微观起伏，会让完全相同版图的两根管子产生阈值电压随机偏差：
$$\sigma(V_{\text{th}}) = \frac{A_{VT}}{\sqrt{W L}}, \qquad \sigma\!\left(\frac{\Delta I}{I}\right) \approx \frac{g_m}{I_D} \sigma(V_{\text{th}})$$

### 例题 1.5 · 算清基本电流镜 vs Cascode 的“复印精度账”

设 $1:1$ 电流镜两管尺寸均为 $W = 12.5\ \mu\text{m}, L = 0.25\ \mu\text{m}$，$I_{\text{REF}} = 200\ \mu\text{A}$，$V_{\text{ov}} = 0.20\text{ V}$，$V_{\text{th}} = 0.40\text{ V}$，$\lambda = 0.10\ \text{V}^{-1}$，且 Pelgrom 失配系数 $A_{VT} = 4\text{ mV}\cdot\mu\text{m}$（教学示意值）。当 $V_{\text{DS2}} = 1.00\text{ V}$ 而 $V_{\text{DS1}} = V_{\text{GS}} = 0.60\text{ V}$ 时，求：(a) 基本电流镜的 CLM 误差；(b) 改用 Cascode 电流镜（$R_{\text{out}} = 5.10\text{ M}\Omega$）后的误差；(c) 单管随机阈值失配导致的电流标准差。

**解：**

(a) 基本电流镜的相对电流误差为：

$$\frac{I_{\text{OUT}} - I_{\text{REF}}}{I_{\text{REF}}} = \frac{1 + 0.10 \times 1.00}{1 + 0.10 \times 0.60} - 1 = \frac{1.10}{1.06} - 1 = +3.77\% \quad (+7.5\ \mu\text{A})$$

(b) 加上 Cascode 屏蔽管后，$0.40\text{ V}$ 的漏压跃迁仅造成：

$$\frac{\Delta I_{\text{OUT}}}{I_{\text{REF}}} = \frac{0.40\text{ V}}{5.10\text{ M}\Omega \times 200\ \mu\text{A}} = +0.039\%$$

误差被狠狠压低了将近 **$100$ 倍**！同时，若采用宽摆幅（Sooch / Low-Voltage）Cascode 偏置，只需把屏蔽管栅压定在 $V_b \approx V_{\text{th}} + 2 V_{\text{ov}}$，输出端最低顺从电压就能压到 $2 V_{\text{ov}} = 0.40\text{ V}$，而不必白白损失一个 $V_{\text{th}}$。

(c) 随机失配方面，栅极面积 $W L = 12.5 \times 0.25 = 3.125\ \mu\text{m}^2$：

$$\sigma(V_{\text{th}}) = \frac{4\text{ mV}\cdot\mu\text{m}}{\sqrt{3.125\ \mu\text{m}^2}} = 2.26\text{ mV}$$

在 $g_m / I_D = 2 / V_{\text{ov}} = 10\ \text{V}^{-1}$ 下，电流相对标准差为：

$$\sigma\!\left(\frac{\Delta I}{I}\right) = 10\ \text{V}^{-1} \times 2.26\text{ mV} = 2.26\%$$

**工程点评：** 看到这里你就会明白一个反直觉的实战秘诀：**放大器输入对喜欢高 $g_m / I_D$（省电、高增益），而电流镜恰恰喜欢低 $g_m / I_D$（大 $V_{\text{ov}}$）和更长的沟道 $L$**——因为大 $V_{\text{ov}}$ 直接把相同的阈值失配翻译成更小的相对电流误差！同时，要做出 $1:8$ 电流镜，必须摆放 $8$ 个完全相同的单元管并联，切忌只把单个管的宽度拉宽 $8$ 倍。

@FIG5

<!-- @node: analog.gmid-methodology -->

## 1.6 超越平方律：gm/ID 方法学与噪声效率

前面我们一直用平方律公式培养物理直觉。但到了 28 nm、7 nm 甚至 FinFET 时代，速度饱和、DIBL 和短沟道效应会把公式里的常数扭曲得面目全非。工业界真正依赖的武器是 **gm/ID 设计方法学**：与其猜一个 $W/L$ 去套失效的公式，不如先在仿真器里把单管按沟长 $L$ 扫一遍，画出一组无量纲查找表——以**跨导效率 gm/ID** 为横轴，直接读出：

1. 本征增益 $g_m r_o$（越往弱反型越高）；
2. 本征速度 $f_T \approx g_m / (2\pi C_{\text{gg}})$（越往强反型越快）；
3. 归一化电流密度 $I_D / W$（决定所需晶体管宽度）。

Sizing 过程从此变成无需反复试错的两步除法：由噪声或带宽目标敲定 $g_m$，选好 gm/ID，立刻算出 $I_D = g_m \div (g_m / I_D)$ 和 $W = I_D \div (I_D / W)$！

@FIG6

### 例题 1.6 · 同样的热噪声底，怎样白省 $44\%$ 静态功耗？

室温 $T = 300\text{ K}$（$k T \approx 4.142 \times 10^{-21}\text{ J}$），参考长沟道噪声系数 $\gamma = 2/3$。设某放大器要求输入折算热噪声电压谱密度达到 $v_{n,\text{in}} = \sqrt{4 k T \gamma / g_m} \approx 2.35\text{ nV}/\sqrt{\text{Hz}}$（对应 $g_m = 2.00\text{ mS}$）。比较在强反型（$g_m/I_D = 10\ \text{V}^{-1}$）与中反型（$g_m/I_D = 18\ \text{V}^{-1}$）下的所需偏置电流与功耗变化。

**解：**

先复核 $g_m = 2.00\text{ mS}$ 下的输入折算热噪声：

$$v_{n,\text{in}} = \sqrt{\frac{4 \times 4.142 \times 10^{-21} \times (2/3)}{2.00 \times 10^{-3}}} = 2.35\text{ nV}/\sqrt{\text{Hz}}$$

保持 $g_m = 2.00\text{ mS}$ 不变，切换工作区：
- 强反型（$g_m/I_D = 10\ \text{V}^{-1}$）：$I_D = 2.00\text{ mS} / 10 = 200.0\ \mu\text{A}$（$1.2\text{ V}$ 下耗电 $240\ \mu\text{W}$）；
- 中反型（$g_m/I_D = 18\ \text{V}^{-1}$）：$I_D = 2.00\text{ mS} / 18 = 111.1\ \mu\text{A}$（耗电 $133.3\ \mu\text{W}$）。

**静态功耗骤降 $(200.0 - 111.1)/200.0 = 44.4\%$！**

**工程点评：** 代价是什么？查图 6 可知，向右迈入中反型甚至弱反型时，电流密度 $I_D / W$ 骤降，管子宽度 $W$ 和栅电容 $C_{\text{gg}}$ 必然成倍膨胀，特征频率 $f_T$ 随之下坠。因此低频传感器/生物电前端爱用 $g_m/I_D = 18\text{–}25\ \text{V}^{-1}$ 极致省电，射频高速放大器偏爱 $6\text{–}10\ \text{V}^{-1}$ 追逐速度，而绝大多数通用模拟模块则稳稳停在 **$10\text{–}15\ \text{V}^{-1}$ 的中反型甜点区**。

> **钓鱼时刻：把所有管子都推进弱反型（$g_m/I_D > 20$）是不是最优解？**
>
> 绝对不是！弱反型只适合作为“把电压变成电流”的**输入放大管**；电流镜和有源负载偏偏相反——它们的噪声贡献与自身 $g_m$ 成正比，失配也与 $g_m/I_D$ 成正比。把负载管推进弱反型，只会让输出噪声和失配同时雪崩！

## 1.7 练习

**1.1（直觉：饱和裕量）** 在 $V_{\text{DD}} = 1.2\text{ V}$ 的共源放大器里，若 $V_{\text{th}} = 0.40\text{ V}$、$V_{\text{GS}} = 0.60\text{ V}$，而漏极直流电压为 $V_{\text{DS}} = 0.35\text{ V}$，该管子是否工作在饱和区？它离退出饱和还有多少裕量？

**1.2（直觉：电阻负载的局限）** 请用一句话解释，为什么我们在片上很少用一只很大的无源多晶硅电阻直接充当高增益放大器的负载？

**1.3（直觉：电流镜选型）** 同样是 $1.2\text{ V}$ 工艺，为什么输入放大对通常选较大的 $g_m/I_D$（如 $15\text{ V}^{-1}$），而给它提供尾电流的电流镜却往往选较小的 $g_m/I_D$（如 $8\text{ V}^{-1}$）？

**1.4（数值计算：电流翻倍缩放）** 在长沟道平方律模型下，保持晶体管宽长比 $W/L$ 不变，将漏极偏置电流 $I_D$ 提高到原来的 $2$ 倍。求过驱动电压 $V_{\text{ov}}$、跨导 $g_m$、输出电阻 $r_o$ 和本征增益 $g_m r_o$ 各自变为原来的多少倍？

**1.5（数值计算：失配面积预算）** 某 $1:1$ 电流镜在 $W = 12.5\ \mu\text{m}, L = 0.25\ \mu\text{m}$ 下测得（教学模型）电流失配标准差 $\sigma(\Delta I / I) = 2.26\%$。若保持 $g_m / I_D$ 与宽长比 $W/L$ 比例不变，为了将 $\sigma(\Delta I / I)$ 压缩到 $1.13\%$，需要把晶体管宽度 $W$ 和沟长 $L$ 各自放大到原来的多少倍？总面积变成原来的几倍？

**1.6（排障分析：低增益与失调）** 某位同学搭建了一只 $1:4$ 的 Cascode 电流镜并仿真其输出曲线，却发现：(a) 当 $V_{\text{OUT}} = 0.5\text{ V}$ 时输出电流陡降到目标值的 $70\%$；(b) 把 $M_2$ 直接画成一个单管宽为 $M_1$ 四倍的矩形版图后，流片抽检发现镜像比长期偏离 $1:4$ 达 $6\%$。请分别定位两个问题的根因并给出修正方案。

### 答案要点

1.1 工作在饱和区。判断基准是 $V_{\text{ov}} = V_{\text{GS}} - V_{\text{th}} = 0.20\text{ V}$（不是 $V_{\text{GS}} = 0.60\text{ V}$），当前 $V_{\text{DS}} - V_{\text{ov}} = 0.35 - 0.20 = 0.15\text{ V}$（$150\text{ mV}$ 裕量，满足 $50\text{–}80\text{ mV}$ 安全线）。

1.2 因为电阻负载把直流压降 $I_D R_D$ 和交流增益阻抗 $R_D$ 强绑定在一起，低压电源（$1.2\text{ V}$）根本承受不了高增益大电阻所需的数伏直流压降。

1.3 输入对追求高跨导效率（省电、低热噪声、高本征增益）；电流镜的电流失配 $\sigma(\Delta I/I) \approx (g_m/I_D)\sigma(V_{\text{th}})$ 且作为有源负载时的热噪声贡献正比于自身 $g_m$，故小 $g_m/I_D$（大 $V_{\text{ov}}$）反而能同时压低失配与噪声。

1.4 $V_{\text{ov}} \propto \sqrt{I_D} \implies \sqrt{2}$ 倍；$g_m \propto \sqrt{I_D} \implies \sqrt{2}$ 倍；$r_o \propto 1/I_D \implies 1/2$ 倍；$g_m r_o \implies 1/\sqrt{2} \approx 0.707$ 倍。

1.5 根据 Pelgrom 定律 $\sigma \propto 1/\sqrt{W L}$，想把失配减半必须将总面积 $W L$ 扩大到原来的 $4$ 倍；保持 $W/L$ 不变，即把 $W$ 与 $L$ 各自放大到原来的 $2$ 倍（$W = 25\ \mu\text{m}, L = 0.50\ \mu\text{m}$）。

1.6 (a) 普通（非宽摆幅）Cascode 偏置电压 $V_b = V_{\text{th}} + 2 V_{\text{ov}}$ 偏高或底管进入线性区，输出最低顺从电压超过 $0.5\text{ V}$；改用宽摆幅（Sooch）Cascode 偏置（使 $V_{\text{DS1}} \approx V_{\text{ov}}$），并核查每管 $V_{\text{DS}} - V_{\text{dsat}} \ge 50\text{ mV}$。(b) 非单元管缩放引入刻蚀边缘效应、STI 应力与梯度失配；应拆分为 $4$ 个完全相同的单元管并联，采用共质心/插指排布、一致栅极方向并加外围哑管（Dummy）。
