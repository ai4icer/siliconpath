# 第 3 章 负反馈、频率补偿与运算放大器

<!-- @node: analog.feedback-stability -->

在前两章里，我们已经学会用单管 Cascode（共源共栅）挤出 $70\text{ dB}$ 以上的开环电压增益，也学会用差分对把环境共模干扰拒之门外。读到这里，很多初学者会兴冲冲地把一只增益为 $A_0 = 3000$ 的差分放大器直接接进传感器链路，指望把 $0.1\text{ mV}$ 的输入精确放大成 $300\text{ mV}$。

遗憾的是，这颗开环放大器一旦流片上电，几乎立刻沦为废品：芯片从室温升到 $100^\circ\text{C}$，或者换一片慢工艺角（SS）晶圆，晶体管跨导 $g_m$ 与输出阻抗 $r_o$ 轻松漂移 $\pm 30\% \sim \pm 50\%$，你的增益可能瞬间跌到 $1600$ 或飙到 $4500$；更糟的是，输入只要偏离平衡点几毫伏，输出就会一头撞死在电源轨上。

**开环晶体管放大器是一匹力气巨大却毫无准头的野马；只有套上“负反馈（Negative Feedback）”的缰绳，它才能变成精密可靠的测量仪器。** 但天下没有白吃的午餐——负反馈在驯服增益漂移的同时，也埋下了一颗定时炸弹：如果信号绕环路跑一圈攒够了 $180^\circ$ 相位滞后，温顺的放大器会当场变脸成失控的自激振荡器。本章我们就把“反馈稳定性—米勒极点分裂—OTA 与两级运放拓扑选择”这条模拟电路最核心的脊梁骨彻底打通。

## 3.1 负反馈的交易：用多余增益换精准度，却怕相位倒戈

考察图 11(a) 所示的标准负反馈闭环。前向通道是一只高增益但参数粗糙的开环放大器 $A(s)$，反馈网络 $\beta$ 则由硅片上极度精准的无源电容比（如 $\beta = C_1 / (C_1 + C_2)$，匹配精度轻松优于 $0.1\%$）或电阻比构成。

@FIG11

> **破障慢镜头：为什么闭环增益只听反馈系数 $\beta$ 的话，不再怕晶体管乱飘？**
>
> 许多教材直接抛出闭环公式，让我们用三行最朴素的加减法把它慢镜头推出来：
> 1. **写出减法器误差电压**：送到放大器门口的净输入不再是 $V_{\text{in}}$，而是输入与反馈抽样的差值：$V_e(s) = V_{\text{in}}(s) - \beta V_{\text{out}}(s)$。
> 2. **乘上前向开环增益**：输出电压等于误差乘开环增益：$V_{\text{out}}(s) = A(s) V_e(s) = A(s)\left[V_{\text{in}}(s) - \beta V_{\text{out}}(s)\right]$。
> 3. **移项合并 $V_{\text{out}}$**：把含 $V_{\text{out}}$ 的项移到左边得 $[1 + A(s)\beta]\,V_{\text{out}}(s) = A(s) V_{\text{in}}(s)$，两边同除即得负反馈第一公式：
> $$A_{\text{cl}}(s) = \frac{V_{\text{out}}(s)}{V_{\text{in}}(s)} = \frac{A(s)}{1 + A(s)\beta} = \frac{1}{\beta} \cdot \frac{T(s)}{1 + T(s)}$$
> 这里 $T(s) \equiv A(s)\beta$ 叫做**环路增益（Loop Gain）**，即信号绕整个闭合环路跑一整圈所经历的净放大倍数。
> - **极限自检**：当 $|T(s)| \gg 1$ 时（例如 $A_0 = 1000, \beta = 0.5 \implies T_0 = 500$），因子 $\frac{T}{1+T} = \frac{500}{501} \approx 0.998$！哪怕温度变化让开环增益 $A_0$ 腰斩到 $500$（$T_0 = 250$），$\frac{250}{251} \approx 0.996$，闭环增益仅仅微动了 **$0.2\%$**！这正是负反馈的本质：**挥霍廉价的高开环增益，换取由无源比值 $1/\beta$ 锁死的超高确定性与高线性度。**

### 相位倒戈与相位裕度（Phase Margin）

仔细盯着上面闭环公式的分母 $1 + T(j\omega)$。在低频段，$T(j\omega)$ 是正实数，$1 + T$ 比 $1$ 大得多，反馈确实在“帮倒忙式地削弱误差”（负反馈）。

然而放大器内部每一个高阻节点都挂着寄生电容 $C$，构成低通极点 $\frac{1}{1 + s R C}$。每跨过一个极点频率，不仅增益按 $-20\text{ dB/dec}$ 下滑，还会累积最高 **$-90^\circ$ 的相位滞后**。如果有两个或三个极点凑在交越频率之前，某个角频率 $\omega_{180}$ 处的总相移就会恰好攒够 $-180^\circ$！

记住欧拉公式 $e^{-j 180^\circ} = -1$：一旦 $\angle T(j\omega) = -180^\circ$，减法器门口原本用来“相减抵消”的负号，跟环路滞后半周期带来的负号**负负得正**，负反馈当场叛变成**正反馈**！如果在此时环路增益的模值 $|T(j\omega_{180})| \ge 1$，分母 $1 + (-1) = 0$，不需要任何外部输入，一丁点热噪声就会在环路里越滚越大，放大器彻底失控自激。

要保住性命，唯一准则是在**相位跌到 $-180^\circ$ 之前，先把环路增益 $|T(j\omega)|$ 压到 $1$（$0\text{ dB}$）以下**。定义 $|T(j\omega_u)| = 1$ 的频点为单位增益交越角频率 $\omega_u$（对于 $\beta = 1$ 的单位增益缓冲，即为运放的 $\text{UGBW}$），则此时距离 $-180^\circ$ 自激红线的安全角度余量就是**相位裕度（Phase Margin, PM）**：

$$\text{PM} = 180^\circ + \angle T(j\omega_u)$$

| 相位裕度 PM | 二阶闭环等效阻尼比 $\zeta$ | 单位阶跃过冲（Overshoot） | 工程评价与适用边界 |
| --- | --- | --- | --- |
| $\le 0^\circ$ | $\le 0$ | 持续等幅或发散振荡 | 完全失稳，电路报废 |
| $30^\circ$ | $\approx 0.28$ | $\approx 40\%$（剧烈多拍振铃） | 建立极慢，严禁用于精密链路 |
| $45^\circ$ | $\approx 0.42$ | $\approx 23\%$（明显过冲回摆） | 教科书底线，量产裕量严重不足 |
| **$60^\circ$** | **$\approx 0.59$** | **$\approx 8.5\%$（快且干净）** | **工业界黄金目标：速度与稳定最佳甜点** |
| $75^\circ$ | $\approx 0.80$ | $< 2\%$（几乎无过冲） | 最差工艺角保底安全舒适区 |

> **钓鱼纠偏：把运放接成闭环跟随器，直接跑一次 AC 扫频看 $V_{\text{out}}/V_{\text{in}}$ 的相位，就能读出相位裕度 PM？**
>
> **错得离谱！** 这是仿真新手十有八九会踩的第一大坑。相位裕度定义在**开环环路增益 $T(j\omega) = A(j\omega)\beta$** 上，而不是闭环传递函数 $A_{\text{cl}}(j\omega)$ 上！一旦接成闭环直接测输入到输出，在直流处相位是 $0^\circ$，在交越频率附近读到的根本不是 $\angle T(j\omega)$。正确做法是在保持真实直流偏置工作点不断开的前提下，在反馈环路中插入理想交流断点探针（如 Spectre 的 `iprobe` / Middlebrook `STB` 稳定性分析），直接绘制开环 $T(j\omega)$ 的幅频与相频曲线来读取 PM。

## 3.2 Miller 频率补偿：一只小电容如何让两个极点“反向分家”？

为什么单级放大器天然稳定，而一上两级运放就十有八九振荡？

算一笔简单的极点账就清楚了。单级运放只有输出端一个高阻节点，哪怕极点把相位拉到极限也只滞后 $-90^\circ$，永远到不了 $-180^\circ$（天然 $\text{PM} \ge 90^\circ$）。而两级运放（第一级高增益差分级 + 第二级大摆幅共源级）天生拥有**两个高阻节点**：
- 第一级输出节点：$R_1 \approx 100\text{ k}\Omega$，寄生电容 $C_1 \approx 0.2\text{ pF}$，未补偿极点 $f_{p1,\text{raw}} = \frac{1}{2\pi R_1 C_1} \approx 8.0\text{ MHz}$；
- 第二级输出节点：$R_2 \approx 20\text{ k}\Omega$，外部负载电容 $C_L = 10\text{ pF}$，未补偿极点 $f_{p2,\text{raw}} = \frac{1}{2\pi R_2 C_L} \approx 0.80\text{ MHz}$。

假定两级总直流增益为 $A_0 = A_1 A_2 = 50 \times 40 = 2000$（$66\text{ dB}$）。在增益还没跌完这 $66\text{ dB}$ 之前，两个都在几兆赫兹以内的极点早已合力把相位踹到了 $-175^\circ$ 附近——一旦接成 $\beta = 1$ 单位反馈，相位裕度不到 $5^\circ$，上电即狂振！

最笨的办法是在输出端硬挂一只几百皮法的巨型电容强压主极点，既浪费芯片面积又把带宽拖成蜗牛。1960 年代集成运放先驱发现了一个四两拨千斤的妙招：**在第二级高增益反相放大管的输入（节点 1）与输出（节点 2）之间，跨接一只仅几皮法的 Miller 补偿电容 $C_c$**，如图 12 所示。

@FIG12

> **破障慢镜头：为什么加了一只电容 $C_c$，主极点 $f_{p1}$ 往低频跑，次极点 $f_{p2}$ 反而往高频跑（极点分裂）？**
>
> 直觉上“加电容应该让所有节点变慢”，为什么第二级极点反而变快了？分低频和高频两帧慢镜头看，谜底瞬间揭晓：
> 1. **低频镜头（为什么 $f_{p1}$ 暴跌）**：第二级是一只增益为 $-g_{m2} R_2$ 的反相放大器。当节点 1 电压上升 $+\Delta v_1$ 时，节点 2 电压反向暴跌 $-(g_{m2} R_2)\Delta v_1$。跨在两点之间的电容 $C_c$ 两端承受的总压差高达 $(1 + g_{m2} R_2)\Delta v_1$！从第一级往外看，$C_c$ 抽取的充电电流被放大了 $(1 + g_{m2} R_2)$ 倍——仿佛并联了一只容量高达 $C_{\text{eq}} \approx g_{m2} R_2 C_c$ 的巨无霸电容（**Miller 倍增效应**）。于是主极点被狠狠压低到：
> $$\omega_{p1} \approx \frac{1}{R_1 (g_{m2} R_2 C_c)}, \qquad \text{UGBW} = \frac{A_0 \omega_{p1}}{2\pi} \approx \frac{(g_{m1} R_1)(g_{m2} R_2)}{2\pi R_1 g_{m2} R_2 C_c} = \frac{g_{m1}}{2\pi C_c}$$
> 看！$R_1$、$R_2$、$g_{m2}$ 全都在约分中干净利落地消掉了，单位增益带宽只由第一级跨导 $g_{m1}$ 和 Miller 电容 $C_c$ 决定！
> 2. **高频镜头（为什么 $f_{p2}$ 反而飙升）**：当频率一路升高越过主极点、来到交越频率 $\omega_u$ 附近时，Miller 电容 $C_c$ 的容抗 $1/(\omega C_c)$ 已经变得很小，**近似于一根交流短路线，直接把第二级放大管 $M_2$ 的栅极和漏极绑在了一起**！我们在第 1 章学过：栅漏短接的 MOS 管就是一只“二极管连接管”，从漏极看进去的等效小信号电阻不再是高阻 $R_2$（几十 $\text{k}\Omega$），而是骤降为低阻 **$1/g_{m2}$**（仅百欧姆量级）！输出负载电容 $C_L$ 面对的驱动内阻从 $R_2$ 缩水成 $1/g_{m2}$，因此次极点非但没变慢，反而一飞冲天推高到了：
> $$\omega_{p2} \approx \frac{g_{m2}}{C_L} \quad \left(\text{当 } C_c \gg C_1 \text{ 且 } C_L \gg C_1\right)$$
> 这就是让无数初学者啧啧称奇的**Pole Splitting（极点分裂）**：一只小小 $C_c$，把原本挤在一团的两个极点一左一右强行劈开！

### RHP Zero 偷袭与 Nulling Resistor $R_z$

Miller 电容虽然神勇，却附赠了一条暗道：在极高频率下，第一级输出的交流电流不仅驱动 $M_2$ 栅极产生正常反相电流 $-g_{m2} v_1$，还会**顺着电容 $C_c$ 直接前馈漏到输出端**，产生同相电流 $+s C_c v_1$。

令输出净驱动电流为零：

$$s C_c v_1 - g_{m2} v_1 = 0 \implies s_z = +\frac{g_{m2}}{C_c}$$

注意这个致命的**正号**！它落在复平面右侧，叫做**RHP Zero**。普通左半平面零点（$1 + s/\omega_z$）在抬高增益斜率的同时贡献 $+90^\circ$ 超前正相移（帮我们稳住环路，就像第 2 卷 PLL 环路滤波器的串联电阻零点）；而 RHP Zero（$1 - s/\omega_z$）幅频特性一模一样（把斜率抬平、推迟增益跌破 $0\text{ dB}$ 的时刻），相频却是反过来的 $\angle(1 - j\omega/\omega_z) = -\arctan(\omega/\omega_z)$——**既抬高高频增益又额外倒扣负相移**，双重恶化相位裕度！

破敌之策异常简洁：在 Miller 电容 $C_c$ 支路上串联一只**Nulling Resistor（调零电阻）$R_z$**。列写节点电流平衡方程，零点位置立即变为：

$$s_z = \frac{1}{C_c \left(\frac{1}{g_{m2}} - R_z\right)}$$

- 若选 **$R_z = \frac{1}{g_{m2}}$**：括号归零，$s_z \to \infty$，讨厌的前馈 RHP Zero 被直接轰到无穷远处彻底消灭！
- 若选 **$R_z > \frac{1}{g_{m2}}$**（例如取 $R_z = \frac{1}{g_{m2}}\left(1 + \frac{C_L}{C_c}\right)$）：分母变负，零点翻身跳进**LHP（左半平面）**，甚至能精准对消次极点 $\omega_{p2}$，额外白赚 $15^\circ \sim 25^\circ$ 相位裕度！

### 例题 3.1 · 两级 Miller Op-Amp 的补偿电容与 Nulling Resistor 手算

设计一颗工作在 $V_{\text{DD}} = 1.2\text{ V}$、驱动片上电容负载 $C_L = 10.0\text{ pF}$ 的两级 Miller Op-Amp（教学手算模型，忽略寄生 $C_1$）。指标要求：单位增益负反馈（$\beta = 1$）下 $\text{UGBW} = 80.0\text{ MHz}$，相位裕度 $\text{PM} \ge 65^\circ$，且输出大信号压摆率 $\text{SR} \ge 50\text{ V}/\mu\text{s}$。试确定：(a) Miller 电容 $C_c$ 与第一级尾电流 $I_{\text{SS}}$、输入管跨导 $g_{m1}$；(b) 消除 RHP 零点后，为达 $\text{PM} \ge 65^\circ$ 所需的第二级跨导 $g_{m2}$ 与 Nulling Resistor $R_z$；(c) 若漏装 $R_z$，相位裕度会被偷走多少度？

**解：**

(a) 先从负载与噪声确定补偿电容：工程经验通常取 $C_c \ge 0.2\,C_L$ 以保证良好极点分裂，此处选 **$C_c = 2.0\text{ pF}$**。
由大信号压摆率约束（当输入大阶跃使差分对完全转向时，全部尾电流 $I_{\text{SS}}$ 给 $C_c$ 充电）：

$$\text{SR} = \frac{I_{\text{SS}}}{C_c} \ge 50\text{ V}/\mu\text{s} \implies I_{\text{SS}} \ge 50\text{ V}/\mu\text{s} \times 2.0\text{ pF} = 100\ \mu\text{A}$$

留出余量取 **$I_{\text{SS}} = 120\ \mu\text{A}$**（实际 $\text{SR} = 60\text{ V}/\mu\text{s}$，每边支路 $I_{D1,2} = 60\ \mu\text{A}$）。
由 $\text{UGBW} = \frac{g_{m1}}{2\pi C_c} = 80.0\text{ MHz}$ 反解第一级跨导：

$$g_{m1} = 2\pi \times 80.0\times 10^6 \times 2.0\times 10^{-12} = \mathbf{1.005\text{ mS}}$$

对应跨导效率 $g_{m1}/I_{D1} = 1.005\text{ mS} / 60\ \mu\text{A} = 16.8\ \text{V}^{-1}$（中弱反型区，合情合理）。

(b) 装上 $R_z = 1/g_{m2}$ 消除 RHP Zero 后，交越处相位裕度近似由次极点决定：

$$\text{PM} \approx 90^\circ - \arctan\!\left(\frac{\text{UGBW}}{f_{p2}}\right) \ge 65^\circ \implies \arctan\!\left(\frac{\text{UGBW}}{f_{p2}}\right) \le 25^\circ$$

故要求次极点与交越带宽之比满足 $\frac{f_{p2}}{\text{UGBW}} \ge \frac{1}{\tan 25^\circ} \approx 2.145$，即 $f_{p2} \ge 171.6\text{ MHz}$。代入 $f_{p2} \approx \frac{g_{m2}}{2\pi C_L}$：

$$g_{m2} \ge 2\pi \times 171.6\times 10^6 \times 10.0\times 10^{-12} = \mathbf{10.78\text{ mS}}$$

取整选 **$g_{m2} = 11.0\text{ mS}$**（$f_{p2} = 175.1\text{ MHz}$，$\text{PM} = 90^\circ - \arctan(80/175.1) = \mathbf{65.5^\circ}$），对应 Nulling Resistor：

$$R_z = \frac{1}{g_{m2}} = \frac{1}{11.0\text{ mS}} = \mathbf{90.9\ \Omega}$$

(c) 若忘记加 $R_z$，RHP Zero 落在 $f_z = \frac{g_{m2}}{2\pi C_c} = \frac{11.0\text{ mS}}{2\pi \times 2.0\text{ pF}} = 875.4\text{ MHz}$，在 $80\text{ MHz}$ 交越处白白扣掉：

$$\Delta\phi_{\text{RHP}} = -\arctan\!\left(\frac{80.0}{875.4}\right) \approx \mathbf{-5.2^\circ}$$

直接把原本达标的 $65.5^\circ$ 拉低到 $60.3^\circ$；若在慢角高温下 $g_{m2}$ 再下滑 $25\%$，PM 将跌破 $55^\circ$！

**工程点评：** 注意第二级跨导 $g_{m2} = 11.0\text{ mS}$ 几乎是第一级 $g_{m1} = 1.0\text{ mS}$ 的 **$11$ 倍**！这意味着两级 Miller Op-Amp 的绝大部分静态电流都花在第二级“推负载把次极点踢出去”上。另外硅片上多晶硅电阻随工艺漂移 $\pm 20\%$，而 $1/g_{m2}$ 随温度漂移方向未必一致；实战中常把 $R_z$ 换成一只**偏置在深线性区的同种沟道 MOS 管**（其导通电阻 $R_{\text{on}}$ 天然跟踪 $1/g_{m2}$ 的 PVT 漂移！），实现全工艺角零点精准跟踪。

<!-- @node: analog.ota-and-opamp -->

## 3.3 OTA 与运算放大器：Folded-Cascode vs 两级 Miller 怎么选？

初学者阅读论文时常常困惑：为什么有的地方叫 **OTA（Operational Transconductance Amplifier，跨导运算放大器）**，有的地方叫 **Op-Amp（运算放大器）**？两者到底有什么本质区别？

一句话就能切中要害：**看它的输出级怕不怕接电阻负载！**
- **OTA** 的本质是“压控电流源”，靠极高的输出阻抗 $R_{\text{out}}$（数 $\text{M}\Omega$）换取高电压增益 $A_v = G_m R_{\text{out}}$。它只适合驱动**片上纯电容负载**（例如开关电容采样级、积分器）；一旦你在输出端并上一只 $2\text{ k}\Omega$ 的低阻负载，高输出阻抗瞬间被短路成 $2\text{ k}\Omega$，增益当场归零崩盘！
- **通用 Op-Amp** 则在后端加了大摆幅或低输出阻抗推挽缓冲级（Class-AB 输出级），哪怕驱动片外电阻或传输线也能维持高开环增益。

在现代低压片上系统（$V_{\text{DD}} = 1.0 \sim 1.2\text{ V}$）内部，90% 的负载都是纯电容，出镜率最高的两大主力拓扑正是图 13 对比的**Folded-Cascode OTA**与**两级 Miller Op-Amp**。

@FIG13

### 1. Folded-Cascode OTA：为什么负载电容越大越稳？

在第 1 章例题 1.3 里，Telescopic Cascode 虽然能用单级拿到 $74\text{ dB}$ 高增益，但在同一条垂直支路上硬叠了 5 层晶体管（尾电流管 + 输入对 + NMOS Cascode + PMOS Cascode 负载），输入共模范围与输出摆幅被挤得喘不过气。

**折叠式 Cascode** 的巧思是“借道折返”：让 NMOS 差分输入对管的漏极电流不再往上串接 NMOS，而是拐弯灌进上方偏置电流更大的 PMOS 共栅管源极，把信号电流**向下折叠**进高阻输出支路。它带来了两大绝活：
1. **输入与输出支路解耦**：输入端只叠 2 层管子，允许极宽的输入共模范围（甚至用 PMOS 输入对直达地电位 GND）；输出端只叠 4 层管子，摆幅提升至 $V_{\text{DD}} - 4 V_{\text{ov}}$。
2. **天然“自补偿”特性**：整颗 OTA 只有**输出端唯一一个高阻节点**（内部折叠节点阻抗约为 $1/g_{m,\text{cas}}$，极点远在数百兆赫兹至数 GHz 之外）。因此主极点就是输出节点本身：
   $$\omega_{p1} = \frac{1}{R_{\text{out}} C_L}, \qquad \text{UGBW} = \frac{G_m}{2\pi C_L}$$
   注意分母里的 $C_L$！在两级 Miller Op-Amp 中，$C_L$ 在次极点分母里（**$C_L$ 越大越容易振荡**）；而在单级 Folded-Cascode OTA 中，$C_L$ 自己就是主补偿电容——**外部负载电容 $C_L$ 越大，交越带宽自动内缩，相位裕度反而越高、越稳定！**

### 2. 全差分放大器的隐形保镖：共模反馈（CMFB）

在高速高精度芯片中，单端输出几乎绝迹，清一色采用**全差分输出**（同时输出 $V_{\text{out}+}$ 和 $V_{\text{out}-}$）。此时初学者最容易漏掉一个攸关生死的模块——**共模反馈（Common-Mode Feedback, CMFB）**。

> **破障慢镜头：差模负反馈已经连好了，为什么没有 CMFB 运放上电必撞轨死机？**
>
> 想象全差分 OTA 的输出节点：上面顶着一只高阻抗 PMOS 恒流源负载 $I_P = 100.0\ \mu\text{A}$，下面拽着一只高阻抗 NMOS 尾电流支路 $I_N = 100.0\ \mu\text{A}$。
> - 外部主反馈环路只检测两路之差 $(V_{\text{out}+} - V_{\text{out}-})$，对两路平均值 $V_{\text{out,cm}} = \frac{V_{\text{out}+} + V_{\text{out}-}}{2}$ **完全失明**！
> - 真实硅片上上下电流镜哪怕只有 $0.5\%$ 失配（比如 $I_P = 100.5\ \mu\text{A}$，而 $I_N = 100.0\ \mu\text{A}$），多出来的 $\Delta I = 0.5\ \mu\text{A}$ 无处可去，只能灌进数 $\text{M}\Omega$ 的输出节点阻抗 $R_{\text{out}} = 2\text{ M}\Omega$：
>   $$\Delta V_{\text{out,cm}} = \Delta I \times R_{\text{out}} = 0.5\ \mu\text{A} \times 2\text{ M}\Omega = +1.0\text{ V}！$$
>   在 $1.2\text{ V}$ 电源下，两边输出同时一头撞死在 $V_{\text{DD}}$ 天花板上，PMOS 管全部跌入深线性区，差模增益瞬间清零！
> - **CMFB 就是专门管住共模水位的第二套独立负反馈环路**：用一对高阻平均电阻（或开关电容平均网络）实时测量 $\frac{V_{\text{out}+} + V_{\text{out}-}}{2}$，与目标参考电压 $V_{\text{CM,ref}} = 0.60\text{ V}$ 比较后，动态微调顶部 PMOS 电流源栅压，强迫上下电流精确到皮安级相等！记住：**CMFB 自己也是一个闭环负反馈系统，同样必须做 STB 检查确保共模环路 $\text{PM}_{\text{cm}} \ge 60^\circ$！**

### 架构选型速查表

| 维度 | Telescopic CascodeOTA | 折叠式（Folded-Cascode）OTA | 两级 Miller（Two-Stage Miller） |
| --- | --- | --- | --- |
| 直流增益量级 | 高（$\sim g_m^2 r_o^2$，$65\sim 75\text{ dB}$） | 中高（$60\sim 70\text{ dB}$） | 极高（$70\sim 90\text{ dB}$） |
| 最大单端输出摆幅 | 窄（$V_{\text{DD}} - 5 V_{\text{ov}}$） | 中（$V_{\text{DD}} - 4 V_{\text{ov}}$） | **宽（$V_{\text{DD}} - 2 V_{\text{ov}}$）** |
| 补偿电容角色 | 负载 $C_L$ 自补偿 | 负载 $C_L$ 自补偿 | 额外加 $C_c + R_z$ 米勒补偿 |
| 电流效率与噪声 | **最高**（无额外折叠支路） | 中（折叠支路多耗一倍电流与噪声） | 中高（第二级耗大电流推 $f_{p2}$） |
| 最擅长战场 | 摆幅要求不高的高速开关电容中间级 | 宽输入共模的高速采样/积分缓冲 | **低压宽摆幅输出、LDO 误差放大器** |

### 例题 3.2 · Folded-Cascode OTA 与两级运放在 $1.0\text{ V}$ 低压下的摆幅与功耗对决

设先进工艺电源电压降至 $V_{\text{DD}} = 1.00\text{ V}$，所有饱和晶体管均要求保留最小过驱动及裕量 $V_{\text{dsat}} = 0.16\text{ V}$，负载电容 $C_L = 8.0\text{ pF}$，目标单位增益带宽 $\text{UGBW} = 100\text{ MHz}$。(a) 对比单级折叠式 Cascode OTA 与两级 Miller Op-Amp 的全差分峰峰值最大不失真输出摆幅；(b) 求 Folded-Cascode OTA 所需的输入跨导 $g_{m1}$。

**解：**

(a) 单端不失真摆幅 = $V_{\text{DD}} - N_{\text{stack}} V_{\text{dsat}}$，全差分峰峰值摆幅为单端的 $2$ 倍：
- **折叠式 Cascode（输出支路叠 4 层饱和管）**：
  $$V_{\text{swing,se}} = 1.00 - 4 \times 0.16 = 0.36\text{ V} \implies V_{\text{swing,diff,pp}} = 2 \times 0.36 = \mathbf{0.72\text{ V}_{\text{pp}}}$$
- **两级 Miller Op-Amp（第二级共源输出支路仅叠 2 层饱和管）**：
  $$V_{\text{swing,se}} = 1.00 - 2 \times 0.16 = 0.68\text{ V} \implies V_{\text{swing,diff,pp}} = 2 \times 0.68 = \mathbf{1.36\text{ V}_{\text{pp}}}$$

(b) Folded-Cascode OTA 由负载 $C_L$ 直接设定主极点，$\text{UGBW} = \frac{g_{m1}}{2\pi C_L}$：

$$g_{m1} = 2\pi \times 100\times 10^6 \times 8.0\times 10^{-12} = \mathbf{5.03\text{ mS}}$$

**工程点评：** 这道算例一针见血地说明了低压时代的选型铁律：在 $1.0\text{ V}$ 电源下，两级运放能给出几乎翻倍的满量程信号摆幅（$1.36\text{ V}_{\text{pp}}$ vs $0.72\text{ V}_{\text{pp}}$），而信号摆幅翻倍意味着信噪比直接白赚 **$+6\text{ dB}$**！相反，若输入后级是摆幅只需 $0.5\text{ V}_{\text{pp}}$ 的超高速流水线残差级，Folded-Cascode OTA 免掉 Miller 电容、结构干净紧凑，速度上限更高。

## 3.4 本章小结与梯度练习

- **负反馈契约**：闭环增益 $A_{\text{cl}} = \frac{A}{1+A\beta} \approx \frac{1}{\beta}$，增益误差约为 $\frac{1}{|T|}$；稳定性必须在断开环路的 $T(j\omega)$ 上核查，确保最差角 $\text{PM} \ge 60^\circ$。
- **米勒极点分裂**：跨接 $C_c$ 借密勒倍增将主极点压低（$\text{UGBW} \approx g_{m1}/(2\pi C_c)$），并在高频将第二级栅漏短接成 $1/g_{m2}$ 低阻把次极点推高至 $g_{m2}/(2\pi C_L)$；串联 $R_z = 1/g_{m2}$ 消除前馈 RHP Zero。
- **拓扑与 CMFB**：单级折叠 OTA 由 $C_L$ 自补偿（$C_L$ 越大越稳），两级 Miller Op-Amp 摆幅高达 $V_{\text{DD}} - 2V_{\text{ov}}$（$C_L$ 越大越险）；一切全差分高阻输出级必须配备独立稳定的共模反馈（CMFB）。

### 练习

**3.1（直觉：闭环增益精度）** 某开关电容放大器目标闭环增益为 $1/\beta = 4.000$，要求由开环增益有限引起的闭环静态增益误差不超过 $0.1\%$。开环直流电压增益 $A_0$ 至少需要多少 dB？

**3.2（直觉：谁怕大电容负载？）** 实验室测试台上，工程师误把输出探头从 $1\text{ pF}$ 有源探头换成了 $15\text{ pF}$ 普通无源探头。请问：单级折叠式 Cascode OTA 和两级 Miller 补偿运放中，哪一颗会出现剧烈阶跃振铃甚至起振？为什么？

**3.3（直觉：全差分缺 CMFB 的症状）** 某全差分 Folded-Cascode OTA 原理图左右严格对称，但忘记连接 CMFB 控制线（顶部 PMOS 电流源栅极改接固定偏置镜像）。流片后芯片输出端最可能测到什么现象？

**3.4（数值计算：米勒补偿参数设计）** 两级 Miller Op-Amp 给定 $g_{m1} = 1.5\text{ mS}$，$C_c = 3.0\text{ pF}$，负载 $C_L = 12.0\text{ pF}$，尾电流 $I_{\text{SS}} = 180\ \mu\text{A}$。求：(a) 单位增益带宽 $\text{UGBW}$ 与大信号压摆率 $\text{SR}$；(b) 采用 $R_z = 1/g_{m2}$ 消零后，若要求单位反馈下 $\text{PM} = 63.4^\circ$（提示：$\tan 26.6^\circ \approx 0.50$），求所需的 $g_{m2}$ 与 $R_z$。

**3.5（数值计算：调大 $R_z$ 造左半平面零点对消次极点）** 在习题 3.4 的参数（$C_c = 3.0\text{ pF}, C_L = 12.0\text{ pF}, g_{m2} = 12.0\text{ mS}$）下，若故意增大 Nulling Resistor 使生成的**左半平面零点**恰好对消次极点 $\omega_{p2} = g_{m2}/C_L$，此时 $R_z$ 应取多少欧姆？

**3.6（实验排障：阶跃响应的前快后慢“双斜率拖尾”）** 一颗采用调大 $R_z$ 产生左半平面零点补偿的两级运放，STB 仿真显示相位裕度高达 $72^\circ$；然而跑瞬态阶跃建立仿真时，输出先迅速冲到目标值的 $98\%$，随后剩下的 $2\%$ 却像蜗牛一样拖了上百纳秒才爬完（Doublet 极零偶极子拖尾）。请解释原因并给出工程对策。

### 答案要点

3.1 闭环相对误差 $\approx \frac{1}{1 + A_0 \beta} \le 0.001 \implies A_0 \beta \ge 999$。因 $\beta = 0.25$，故 $A_0 \ge 3996\text{ V/V}$，换算成对数至少需要 $20\log_{10}(3996) \approx \mathbf{72.0\text{ dB}}$。

3.2 **两级 Miller Op-Amp**会剧烈振铃或起振。因为两级运放的 $\text{UGBW} \approx g_{m1}/(2\pi C_c)$ 不变，而负载暴增使次极点 $f_{p2} = g_{m2}/(2\pi C_L)$ 剧烈内缩逼近甚至跌破 $\text{UGBW}$，吞噬相位裕度；反观单级 Folded-Cascode OTA 的主极点就在输出端，$C_L$ 增大使 $\text{UGBW} = g_{m1}/(2\pi C_L)$ 同比例内缩，离高频内部极点更远，反而**更加稳定**。

3.3 上下高阻恒流源任何微小工艺/温度电流失配 $\Delta I$ 乘以数 $\text{M}\Omega$ 输出阻抗后，都会把两路输出共模电位同时推向 $V_{\text{DD}}$ 或 GND 饱和撞轨，导致差模小信号增益几乎跌为零。

3.4 (a) $\text{UGBW} = \frac{1.5\text{ mS}}{2\pi \times 3.0\text{ pF}} \approx \mathbf{79.6\text{ MHz}}$；$\text{SR} = \frac{180\ \mu\text{A}}{3.0\text{ pF}} = \mathbf{60.0\text{ V}/\mu\text{s}}$。(b) 要求 $90^\circ - \arctan(\text{UGBW}/f_{p2}) = 63.4^\circ \implies f_{p2} = 2.0 \times \text{UGBW} = 159.2\text{ MHz}$，故 $g_{m2} = 2\pi f_{p2} C_L = 2\pi \times 159.2\times 10^6 \times 12\times 10^{-12} = \mathbf{12.0\text{ mS}}$，Nulling Resistor $R_z = 1/12.0\text{ mS} = \mathbf{83.3\ \Omega}$。

3.5 令左半平面零点频率 $|s_z| = \frac{1}{C_c(R_z - 1/g_{m2})} = \frac{g_{m2}}{C_L}$，解得 $R_z = \frac{1}{g_{m2}}\left(1 + \frac{C_L}{C_c}\right) = 83.3\ \Omega \times \left(1 + \frac{12}{3}\right) = 5 \times 83.3\ \Omega = \mathbf{416.7\ \Omega}$。

3.6 工艺与寄生偏差使左半平面零点未能与次极点 $100\%$ 重合，在频域形成一对紧挨但不重合的**极零偶极子（Pole-Zero Doublet）**。虽然在波特图上相位小幅鼓包后很快抹平、PM 看似高达 $72^\circ$，但在时域拉普拉斯反变换中会残留一项幅值约正比于 $(\omega_p - \omega_z)/\omega_p$、衰减时间常数为 $1/\omega_z$ 的慢指数尾巴，严重毒害 12-bit 以上高精度 ADC 采样建立。对策：高精度快速建立场景优先用 $R_z = 1/g_{m2}$（或 Cascode 电流缓冲 Ahuja 补偿）把零点推向远高频，避免在带内或交越附近制造低频极零对消。
