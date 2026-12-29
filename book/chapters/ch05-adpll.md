# 第五章 ADPLL

在过去的几十年里，基于电荷泵和模拟无源环路滤波器的锁相环（CP-PLL）一直是射频与高速时钟生成的主力。然而，随着 CMOS 工艺进入深亚微米乃至 FinFET 节点，模拟电路的设计空间受到越来越严峻的物理挤压。本章将探讨 ADPLL（All-Digital PLL, ADPLL）：它如何用数字字和离散算法替代电容、电阻与模拟电压，又带来了哪些全新的量化噪声瓶颈。

<!-- @node: pll.adpll-architecture -->
## 5.1 为什么数字化

当晶体管栅长缩减至数十纳米甚至几纳米时，电源电压 $V_{\text{DD}}$ 从传统的 $3.3\text{ V}$、$1.8\text{ V}$ 降至 $0.9\text{ V}$ 甚至 $0.7\text{ V}$，但受漏电流限制，阈值电压 $V_{\text{th}}$ 并未同比例降低。结果是模拟电压裕量（Headroom）被急剧压缩，电荷泵电流源很难在低电源下维持高输出阻抗与宽摆幅线性区。

与此同时，传统 CP-PLL 的无源环路滤波器在先进工艺下面临两难：为了压低环路带宽并滤除纹波，主积分电容 $C_1$ 往往需要数百乃至上千皮法（pF）。若改用薄栅氧 MOS 电容节省面积，剧烈的栅极隧穿漏电流会直接流过电荷泵输出端，造成静态相位偏移与参考杂散；若坚持使用低漏电的 MIM/MOM 电容（典型密度 $1 \sim 2\ \text{fF}\cdot\mu\text{m}^{-2}$），一颗 $1\text{ nF}$ 的电容将吞噬接近 $1\text{ mm}^2$ 的硅片面积，在先进工艺下成本高昂。

此外，工艺、电压与温度（PVT）波动使电荷泵电流 $I_{\text{CP}}$ 与压控增益 $K_{\text{VCO}}$ 随工艺角漂移可达 $\pm 30\% \sim \pm 50\%$，环路带宽与阻尼因子随之大幅晃动。图 13 给出了 CP-PLL 向 ADPLL 的模块一一映射：鉴频鉴相器加电荷泵演变为**TDC（Time-to-Digital Converter）**，无源电阻电容滤波器替换为**DLF（Digital Loop Filter）**，压控振荡器替换为**DCO（Digitally Controlled Oscillator）**，整个环路在数字域里完成计算、编程与自校准。

@FIG15

<!-- @node: pll.tdc-fundamentals -->
## 5.2 TDC（Time-to-Digital Converter）

### 5.2.1 相位差的量化与基本架构

在 ADPLL 中，参考时钟与反馈时钟之间的相位误差首先表现为两沿之间的时间差 $\Delta t$。TDC 的任务是把这一连续时间量转换为数字输出码字。

最基础的 TDC 是基于反相器延迟链的 Flash 型并行架构：参考时钟沿反相器链逐级传播，每个反相器固有延迟为 $t_{\text{inv}}$；反馈时钟触发一排并行 D 触发器（DFF）同时采样各级输出，所得温度计码再经译码器转为二进制数。此时 TDC 的最小时间量化步长为：

$$\Delta t_{\text{res}} = t_{\text{inv}}$$

在典型 $28\text{ nm}$ CMOS 工艺下，单个反相器延迟约为 $15 \sim 25\text{ ps}$。要想突破单级门延迟的物理硬上限，工程界最经典的巧思是**Vernier TDC**：如图 19 所示，让早到的边沿走延迟略大的慢反相器链（单级 $\tau_1 = 15\text{ ps}$），让晚到的边沿走延迟略小的快反相器链（单级 $\tau_2 = 13\text{ ps}$）。每往前跑一级，快链就追回 $\Delta t_{\text{res}} = \tau_1 - \tau_2 = 2\text{ ps}$，就像机械游标卡尺借助主副尺格距微差量出 $0.02\text{ mm}$ 一样，把时间量化刻度一举推进到 $1 \sim 2\text{ ps}$ 量级！

@FIG19

### 5.2.2 量化噪声与相位噪声折算

与模数转换器（ADC）类似，TDC 在时间域引入量化误差 $\epsilon_t$。假设输入相位误差足够丰富、量化误差在 $[-\Delta t_{\text{res}}/2, +\Delta t_{\text{res}}/2]$ 内近似均匀分布，其方差为：

$$\sigma_t^2 = \frac{\Delta t_{\text{res}}^2}{12}$$

该时间误差折算到 DCO 输出端（频率 $f_0$，角频率 $\omega_0 = 2\pi f_0$）的相位误差方差为：

$$\sigma_\phi^2 = \omega_0^2 \sigma_t^2 = \frac{(2\pi f_0)^2 \Delta t_{\text{res}}^2}{12}$$

TDC 在每个参考周期 $T_{\text{ref}} = 1/f_{\text{ref}}$ 采样更新一次。假设量化噪声在 $[-f_{\text{ref}}/2, +f_{\text{ref}}/2]$ 内均匀白化，则必须严格区分三种频谱表示：
- **双边带相位功率谱密度**（在 $[-f_{\text{ref}}/2, +f_{\text{ref}}/2]$ 上积分等于 $\sigma_\phi^2$）：$S_{\phi,\text{2s}}(f) = \frac{\sigma_\phi^2}{f_{\text{ref}}}$；
- **单边带总相位功率谱密度**（在 $[0, f_{\text{ref}}/2]$ 上积分等于 $\sigma_\phi^2$）：$S_{\phi,\text{1s}}(f) = \frac{2\sigma_\phi^2}{f_{\text{ref}}}$；
- **IEEE 标准单边带相位噪声**（定义 $\mathcal{L}(f) \equiv S_{\phi,\text{1s}}(f)/2 = S_{\phi,\text{2s}}(f)$）：

$$\mathcal{L}_{\text{TDC}}(f) = 10 \log_{10}\left[\frac{\sigma_\phi^2}{f_{\text{ref}}}\right] = 10 \log_{10}\left[\frac{(2\pi f_0)^2 \Delta t_{\text{res}}^2}{12 f_{\text{ref}}}\right]$$

> **常见 3 dB 陷阱**：不少入门资料误把双边带谱密度 $S_{\phi,\text{2s}} = \sigma_\phi^2/f_{\text{ref}}$ 又除以了一次 2，写成 $\sigma_\phi^2/(2 f_{\text{ref}})$（分母变成 $24 f_{\text{ref}}$），这会导致算出的 TDC 带内相噪凭空乐观 $3\text{ dB}$。做链路预算时务必核对分母是 $12 f_{\text{ref}}$ 而非 $24 f_{\text{ref}}$。

**例题 5.1** 某 ADPLL 输出频率 $f_0 = 2.4\text{ GHz}$，参考频率 $f_{\text{ref}} = 40\text{ MHz}$。若采用单级反相器延迟链 TDC，分辨率 $\Delta t_{\text{res}} = 20\text{ ps}$，试求其带内等效相位噪声基底，以及若要压低到 $-108\text{ dBc/Hz}$ 需要多大分辨率（理论估算值）。

**解：** 计算输出角频率 $\omega_0 = 2\pi \times 2.4 \times 10^9 \approx 1.508 \times 10^{10}\text{ rad/s}$，相位方差为：

$$\sigma_\phi^2 = \frac{(1.508 \times 10^{10})^2 \times (20 \times 10^{-12})^2}{12} \approx 7.580 \times 10^{-3}\text{ rad}^2$$

代入单边带相位噪声公式（分母为 $12 f_{\text{ref}}$，而非 $24 f_{\text{ref}}$）：

$$\mathcal{L}_{\text{TDC}} = 10\log_{10}\left(\frac{7.580 \times 10^{-3}}{40 \times 10^6}\right) \approx \mathbf{-97.2\text{ dBc/Hz}}$$

若要达到 $-108\text{ dBc/Hz}$，需再降低 $10.8\text{ dB}$，即分辨率按功率平方根比例缩小：

$$\Delta t_{\text{res,req}} = \frac{\sqrt{12 \times 40\times 10^6 \times 10^{-10.8}}}{2\pi \times 2.4\times 10^9} \approx \mathbf{5.78\text{ ps}}$$

**工程点评：** $-97.2\text{ dBc/Hz}$ 远无法满足蜂窝通信或高阶 Wi-Fi 的带内相噪要求。该数值清楚地证明：**仅靠单级反相器门延迟无法支撑高性能射频 ADPLL**。工程上必须借助 Vernier 延迟链、时间放大器（Time Amplifier）或亚采样鉴相/噪声整形 TDC，将等效时间分辨率推至皮秒甚至亚皮秒量级。

<!-- @node: pll.dco-design -->
## 5.3 DCO（Digitally Controlled Oscillator）

### 5.3.1 开关电容阵列与频段划分

DCO 是带有数字控制界面的振荡器。在射频频段，片上螺旋电感 $L$ 固定不变，频率调节完全依靠可切换电容阵列完成，其振荡频率为：

$$f_{\text{DCO}} = \frac{1}{2\pi\sqrt{L\left(C_0 + \Delta C(D)\right)}}$$

其中 $C_0$ 为固定寄生与静态电容，$\Delta C(D)$ 为随数字控制字 $D$ 变化的离散电容。为了同时满足宽调谐范围与精细频率步进，硬件上通常划分为三级阵列：
1. **PVT 粗调阵列（Coarse Bank）**：补偿工艺与温度偏差，电容步进最大；
2. **捕获调谐阵列（Acquisition/Medium Bank）**：覆盖信道切换范围，步进中等；
3. **跟踪调谐阵列（Tracking/Fine Bank）**：闭环锁定时执行相位跟踪，具有最小单元电容步进 $\Delta C_{\min}$。

@FIG10

### 5.3.2 物理分辨率极限与 $\Sigma\Delta$ 抖动

利用全微分近似，当 $\Delta C_{\min} \ll C_{\text{tot}}$ 时，DCO 的最小物理频率阶跃为：

$$\Delta f_{\text{res}} \approx \left|\frac{\partial f_{\text{DCO}}}{\partial C}\right|\Delta C_{\min} = \frac{f_0}{2 C_{\text{tot}}} \Delta C_{\min}$$

在深亚微米工艺中，最小可稳定匹配的开关电容单元（如定制微小 MOM 电容或 MOS 变容对）通常在 $\Delta C_{\min} \sim 10 \sim 50\text{ aF}$ 量级，对应的物理频率分辨率仍在 $10 \sim 50\text{ kHz}$ 级别——如果直接用来跟踪频率，输出相位将在阶梯跳变间不断产生剧烈杂散与量化相噪。

解决这一极限的关键手法是**高速 $\Sigma\Delta$ 抖动（Dithering）**：用由 DCO 本身除以小整数得到的高速时钟 $f_{\text{dither}}$（例如 $f_0/4 = 600\text{ MHz}$）驱动数字 $\Sigma\Delta$ 调制器，高速切换跟踪阵列的最低有效位（LSB），使**平均**电容精细度突破物理最小尺寸限制，并把量化噪声推向数百兆赫兹之外。此时偏离载波 $\Delta f$ 处的单边带 DCO 量化相位噪声为：

$$\mathcal{L}_{\text{DCO,q}}(\Delta f) = \frac{1}{12}\left(\frac{\Delta f_{\text{res}}}{\Delta f}\right)^2 \frac{1}{f_{\text{dither}}} \cdot \left|\text{NTF}(\Delta f)\right|^2$$

**例题 5.2** 某 2.4 GHz LC-DCO 的电感 $L = 1\text{ nH}$、总谐振电容 $C_{\text{tot}} = 4.4\text{ pF}$，最小跟踪单元电容 $\Delta C_{\min} = 50\text{ aF}$。若采用 $f_{\text{dither}} = 600\text{ MHz}$ 的抖动时钟（仿真模型估算），分别计算无整形均匀抖动与一阶 $\Sigma\Delta$ 抖动在 $\Delta f = 1\text{ MHz}$ 频偏处的量化相位噪声贡献。

**解：** 先求物理频率步进：

$$\Delta f_{\text{res}} = \frac{2.4\times 10^9}{2 \times 4.4\times 10^{-12}} \times 50\times 10^{-18} \approx 13.64\text{ kHz}$$

在 $\Delta f = 1\text{ MHz}$ 处：
- 若为无整形白抖动（$|\text{NTF}| = 1$）：
  $$\mathcal{L}_{\text{DCO,flat}} = 10\log_{10}\left[\frac{1}{12}\left(\frac{13.64\times 10^3}{1\times 10^6}\right)^2 \frac{1}{600\times 10^6}\right] \approx \mathbf{-135.9\text{ dBc/Hz}}$$
- 若采用一阶 $\Sigma\Delta$ 抖动（$|\text{NTF}| = 2\sin(\pi \Delta f / f_{\text{dither}}) \approx 0.01047$）：
  $$\mathcal{L}_{\text{DCO,}\Sigma\Delta 1} \approx -135.9 + 20\log_{10}(0.01047) \approx \mathbf{-175.5\text{ dBc/Hz}}$$

**工程点评：** 借助 $600\text{ MHz}$ 高速一阶抖动，$1\text{ MHz}$ 处的 DCO 量化噪声被压至远低于 LC 谐振腔自身热噪声底（约 $-120\text{ dBc/Hz}$）的水平，几乎不再成为系统瓶颈。代价是数字开关本身消耗动态功耗，且必须警惕高频抖动时钟耦合进敏感模拟节点产生毛刺。

<!-- @node: pll.digital-loop-filter -->
## 5.4 DLF（Digital Loop Filter）

在 ADPLL 中，传统由 $R_1$ 与 $C_1$ 构成的二型环路比例-积分网络被几行极简的定点数字算术完全取代：

$$H_{\text{DLF}}(z) = \alpha + \frac{\rho}{1 - z^{-1}}$$

其中 $\alpha$ 为比例路径增益（对应 $R_1$，决定环路交越带宽与相位裕度），$\rho$ 为积分路径增益（对应 $1/C_1$，在直流处提供无穷大增益以消除静态相位误差）。为了进一步压制带外 $\Sigma\Delta$ 或 TDC 量化噪声，工程上通常在比例-积分后级再串接一到多级可编程一阶数字 IIR 低通滤波器（对应模拟环路里的 $C_2$ 高频极点）。

DLF 的巨大优势在于**无漏电、零面积惩罚且实时可重构**：可以在锁定初期瞬时调大 $\alpha$ 与 $\rho$ 实现宽带宽“Gear-Shifting”快速捕获，锁定后平滑切至窄带宽低噪声跟踪模式。

> **钓鱼时刻**：数字滤波器既然没有电容漏电，是不是只要 $\alpha$ 和 $\rho$ 算对了，小数位宽随便留几比特就够用了？
>
> **陷阱纠偏**：小数位宽不足会引发**数字极限环杂散（Limit-Cycle Spurs）**。如果积分累加器或 DCO 跟踪字的截断位宽过粗，在环路接近零误差时数字控制字会在相邻两个码值之间来回周期振荡，形成与模拟纹波如出一辙的强离散杂散。通常跟踪积分器需保留充足的小数保护位，并配合高频率 $\Sigma\Delta$ 截断噪声整形才能压低杂散。

## 5.5 CP-PLL 与 ADPLL 架构权衡

| 对比维度 | 电荷泵模拟 PLL（CP-PLL） | ADPLL |
| --- | --- | --- |
| 低电源电压适应性 | 受限于 $V_{\text{DD}} - V_{\text{th}}$ 裕量 | 极佳，核心控制随工艺缩放受益 |
| 环路滤波器面积与漏电 | 大（pF–nF 电容），易受栅极漏电影响 | 极小（逻辑门/寄存器），零漏电 |
| PVT 敏感度与可编程性 | $I_{\text{CP}}, K_{\text{VCO}}$ 易漂移 $\pm 30\sim 50\%$ | 滤波系数纯数字可控，易实现带宽重构与校准 |
| 主要固有噪声瓶颈 | CP 电流失配/非线性、电阻热噪声 | TDC 时间量化噪声、DCO 频率量化噪声 |
| 典型适用定位 | 成熟工艺超低抖动模拟合成 | 先进工艺（28 nm 以下）高集成度射频 SoC |

## 5.6 练习

**5.1（直觉：数字化动因）** 先进工艺下电源电压降到 $0.8\text{ V}$ 以下时，为什么传统 CP-PLL 的环路滤波器与电荷泵会越做越困难？请指出两项具体物理约束。

**5.2（直觉：DCO 高速抖动）** DCO 最小物理电容步进已经受光刻限制固定在几十 aF，为什么引入高速 $\Sigma\Delta$ 抖动后，有效频率分辨率却能提升几个数量级？

**5.3（直觉：DLF Gear-Shifting）** 相比固定无源 RC 滤波器，DLF 如何在跳频锁定时间与稳态相位噪声之间打破“鱼与熊掌”的矛盾？

**5.4（数值计算：TDC 分辨率预算）** 某 5 GHz 射频 ADPLL 的参考频率为 $f_{\text{ref}} = 50\text{ MHz}$。若规定 TDC 量化噪声贡献的带内相位噪声基底不得高于 $-112\text{ dBc/Hz}$，试求 TDC 所需的最大允许时间分辨率 $\Delta t_{\text{res}}$（提示：务必使用 $12 f_{\text{ref}}$ 正确公式）。

**5.5（数值计算：DCO 物理步进）** 一颗 $5\text{ GHz}$ LC-DCO 的总谐振电容为 $C_{\text{tot}} = 1.0\text{ pF}$，最小开关电容单胞 $\Delta C_{\min} = 20\text{ aF}$。试估算其最小物理频率阶跃 $\Delta f_{\text{res}}$。

**5.6（排查：带内基底异常偏高）** 某 2.4 GHz ADPLL（$f_{\text{ref}} = 40\text{ MHz}$）实测带内相噪平底为 $-97\text{ dBc/Hz}$，比设计指标 $-107\text{ dBc/Hz}$ 整整差了 $10\text{ dB}$，且随电源温度变化有缓慢起伏。请结合本章分析两个可能根源并提出测试定位方法。

### 答案要点

5.1 一是电压裕量受压缩，电荷泵电流源管难维持饱和区高阻抗与宽线性摆幅；二是大电容若用薄栅氧 MOS 管会有严重栅极隧穿漏电导致失调与杂散，若改用 MIM/MOM 电容则面积极其昂贵。

5.2 在高于环路带宽的高速时钟下动态切换相邻电容码值，使时间平均电容取到两档之间的任意小数；同时 $\Sigma\Delta$ 反馈把切换产生的量化噪声推向高频，由环路与振荡器自然平滑滤除。

5.3 DLF 增益参数 $\alpha$ 与 $\rho$ 是数字寄存器值，可在频跳初始瞬态切至大带宽快速拉锁，进入稳态后再平滑切至窄带宽压低带内噪声与杂散。

5.4 $\Delta t_{\text{res}} \le \frac{\sqrt{12 \times 50\times 10^6 \times 10^{-11.2}}}{2\pi \times 5\times 10^9} \approx 1.96\text{ ps}$。

5.5 $\Delta f_{\text{res}} = \frac{5\times 10^9}{2 \times 1.0\times 10^{-12}} \times 20\times 10^{-18} = 50.0\text{ kHz}$。

5.6 原因一：公式估算误用 $24 f_{\text{ref}}$ 少算了 $3\text{ dB}$，加之工艺慢角使反相器本征延迟 $t_{\text{inv}}$ 变大，TDC 实际量化噪声抬升——可切换参考频率或输入固定小频偏扫描 TDC 传输曲线实测 $\Delta t_{\text{res}}$。原因二：DLF 截断或 DCO 跟踪字存在量化噪声/非线性失配折叠——可临时冻结 DCO 控制字测自由相噪，并逐步增大 DLF 小数位宽与改变 TDC 增益系数观察带内底噪变化。
