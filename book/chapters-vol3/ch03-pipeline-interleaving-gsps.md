# 第 3 章 流水线并发与超高速交织：Pipeline ADC、1.5-bit 冗余纠错与 GSPS 天花板

<!-- @node: adc.pipeline-architecture -->

第 2 章给我们留下了一块巨大的空白领地：Flash 虽然一拍出结果，但过了 $6\text{ bit}$ 比较器数量就炸上天；单通道 SAR 虽然省电又能做到 $12\sim 14\text{ bit}$，但它必须等同一颗比较器一拍一拍串行比完 $14$ 次，单通道采样率很难轻松跨过数百 $\text{MS/s}$。

如果雷达、5G 基站接收机或高速示波器同时向你索要 **“$12\sim 14\text{ bit}$ 高精度”加上“$500\text{ MS/s}$ 乃至 $20\text{ GS/s}$ 超高采样率”**，该怎么办？工业界祭出了计算机体系结构里最经典的两大并发武器：
1. **纵向接力并发——Pipeline ADC**：把 12 位拆成多级粗量化车间串联，第一级刚把残余尾数放大交棒给第二级，立刻回头采样下一个新点，实现**每拍吞吐 1 个完整高精度结果**；
2. **横向分身并发——时间交织（Time-Interleaved, TI）ADC**：雇 $M$ 条子 ADC 通道像左轮手枪一样轮流采样，把总采样率硬生生顶上数十 $\text{GS/s}$，直面飞秒级**Aperture Jitter（孔径抖动）**的终极物理极限。

## 3.1 Pipeline ADC 与 1.5-bit 冗余数字纠错的神来之笔

想象银行点钞流水线：1 号柜员只数百元整捆大钞（粗 ADC），把剩下的几十块零钱乘以 10 倍放大（残差放大器 MDAC）递给 2 号柜员；当 2 号柜员数这笔零钱时，1 号柜员已经在数下一位顾客的大钞了！虽然第一笔钱走完全部 10 个柜台需要 10 拍延迟（Latency = 10 cycles），但一旦流水线填满，**每个时钟周期出口都会准时吐出一份 12 位点钞结果（Throughput = 1 sample/cycle）**！

@FIG7

然而，初学者第一次试着搭流水线立刻会撞上一场噩梦：如果第 1 级放一个普通的 1-bit 粗比较器（阈值设在 $0\text{ V}$），残差公式为 $V_{\text{res}} = 2 V_{\text{in}} \mp V_{\text{ref}}$。万一这颗粗比较器有 $+50\text{ mV}$ 随机失调，当输入 $V_{\text{in}} = +30\text{ mV}$ 时，比较器误判成了负区间，算出残差 $2(+0.03) + 1.0 = +1.06\text{ V} > +V_{\text{ref}}$——**直接捅穿了后级 ADC 的满量程天花板（过载饱和削顶）**，丢失的信息永远找不回来了！难道第 1 级的粗比较器也得做成 $12\text{ bit}$ 精度（失调小于 $0.2\text{ mV}$）？那流水线省比较器的意义岂不全毁了？

1992 年 Lewis 与 Gray 完善推广的 **1.5-bit/级冗余数字纠错（Redundant Digital Error Correction）**，用极简的一招彻底解放了全天下的流水线比较器！

> **破障慢镜头：“半个比特（1.5-bit）”怎么造？为什么比较器歪了整整 $100\text{ mV}$，算出来的总数字居然一丁点都不差？**
>
> 所谓“1.5-bit”，不是切半根电线，而是每级只放 **$2$ 个比较器**（阈值设在 $\pm V_{\text{ref}}/4$），把输入分成左、中、右 **3 个区间**（而 2 bit 本该有 4 个区间，$\log_2(3) \approx 1.58\text{ bit}$，故俗称 1.5-bit！），级间固定只放大 **$2$ 倍**（而不是 2-bit 的 4 倍，故意留出一半输出摆幅当“防撞缓冲垫”！）：
> - $V_{\text{in}} < -V_{\text{ref}}/4 \implies$ 粗码 $D = -1$（二进制记 `00`），MDAC 输出 $V_{\text{res}} = 2 V_{\text{in}} + V_{\text{ref}}$；
> - $-V_{\text{ref}}/4 \le V_{\text{in}} \le +V_{\text{ref}}/4 \implies$ 粗码 $D = 0$（二进制记 `01`），MDAC 输出 $V_{\text{res}} = 2 V_{\text{in}}$；
> - $V_{\text{in}} > +V_{\text{ref}}/4 \implies$ 粗码 $D = +1$（二进制记 `10`），MDAC 输出 $V_{\text{res}} = 2 V_{\text{in}} - V_{\text{ref}}$。
>
> **现在亲手验算奇迹时刻！** 设 $V_{\text{ref}} = 1.00\text{ V}$（正常右阈值在 $+0.25\text{ V}$），真实输入电压为 **$V_{\text{in}} = +0.30\text{ V}$**，且后级子 ADC 完全理想，能忠实测量 $V_{\text{res}}$：
> 1. **情况 A（比较器绝对精准，阈值在 $+0.25\text{ V}$）**：
>    $+0.30\text{ V} > +0.25\text{ V} \implies$ 第 1 级判 **$D_1 = +1$**，送给后级的残差是 $V_{\text{res}} = 2(0.30) - 1.00 = \mathbf{-0.40\text{ V}}$（稳稳落在 $[-1, +1]\text{ V}$ 量程内！）。后端数字重建按公式 $V_{\text{rec}} = \frac{1}{2}(D_1 V_{\text{ref}} + V_{\text{res}}) = \frac{1}{2}(+1.00 - 0.40) = \mathbf{+0.300\text{ V}}$！
> 2. **情况 B（比较器烂透了！失调高达 $+100\text{ mV}$，实际阈值歪到了 $+0.35\text{ V}$）**：
>    此时 $+0.30\text{ V} < +0.35\text{ V} \implies$ 第 1 级**错判成了 $D_1' = 0$**！但先别慌，看此时 MDAC 送给后级的残差变成了 $V_{\text{res}}' = 2(0.30) - 0 = \mathbf{+0.60\text{ V}}$！关键就在这里：**$+0.60\text{ V}$ 依然没有超出 $+1.00\text{ V}$ 的满量程天花板！** 后级忠实量出 $+0.60\text{ V}$ 后，后端数字重建完全不知情地照套同一公式：
>    $$V_{\text{rec}}' = \frac{1}{2}(D_1' V_{\text{ref}} + V_{\text{res}}') = \frac{1}{2}(0 + 0.60) = \mathbf{+0.300\text{ V}}！$$
> - **看懂了吗？！** 第 1 级粗码少算的 $-1$（少算了 $0.5\text{ V}$），分毫不差地多留在了残差里（残差从 $-0.40\text{ V}$ 涨到了 $+0.60\text{ V}$，折回输入刚好补回 $+0.5\text{ V}$）！只要比较器失调不超过 **$\pm V_{\text{ref}}/4$**（在 $1\text{ V}$ 量程下容忍整整 **$\pm 250\text{ mV}$** 巨型失调！），残差就绝不越界，错判误差在后端移位重叠相加（`00/01/10` 错一位累加）中被 **$100\%$ 无损抵消**！从此，流水线里的比较器可以做得极小、极快、极省电，全部精力只需聚焦在打磨开关电容 MDAC 里的运放增益与电容匹配！

### 例题 3.1 · 12-bit Pipeline 第一级 MDAC 运放的最小开环增益核算

在 12-bit 1.5-bit/级 Pipeline ADC 中，第一级开关电容 MDAC 负责精确执行 $\times 2$ 残差放大（闭环反馈系数 $\beta \approx \frac{1}{2}$）。由于第一级之后还剩 11 bit 待量化，若要求第一级 MDAC 因运放有限开环直流增益 $A_0$ 造成的残差静态增益误差小于后级 11-bit 的 $0.25\text{ LSB}$，第一级 OTA 的开环直流增益 $A_0$ 至少需要多少 dB？

**解：**

满量程残差在第一级输出端需要满足高于 11-bit 的相对增益精度：

$$\epsilon_{\text{gain}} \approx \frac{1}{A_0 \beta} \le \frac{0.25}{2^{11}} = \frac{1}{8192}$$

代入反馈系数 $\beta = 0.5$：

$$A_0 \ge \frac{8192}{0.5} = 16384\text{ V/V} \implies 20\log_{10}(16384) = \mathbf{84.3\text{ dB}}$$

**工程点评：** $84.3\text{ dB}$ 在 $1.0\text{ V}$ 先进短沟道工艺下绝非易事（普通两级运放或折叠 Cascode 往往只有 $60\sim 70\text{ dB}$），过去必须动用增益自举辅助运放（Gain-Boosted OTA）付出高昂功耗。而现代混合信号芯片的流行解法是**数字后台增益校准**或换用低增益开环动态/环形放大器（Ring Amplifier），把模拟运放增益要求解放到 $40\sim 50\text{ dB}$，剩余固定线性增益误差全交给后端数字乘法器抹平！

<!-- @node: adc.interleaving -->
<!-- @node: adc.high-speed-gsps -->

## 3.2 Time-Interleaved ADC (TI-ADC)与 GSPS 超高速物理极限：三类失配指纹与飞秒抖动墙

哪怕单通道 SAR 或流水线已经推到了工艺速度极限（比如单路 $1.25\text{ GS/s}$），光通信相干接收机与数字采样示波器却要求 **$10\text{ GS/s}$ 甚至 $64\text{ GS/s}$**！唯一的办法是横向并联 $M$ 条子 ADC 通道（例如 $M = 8$ 路 $1.25\text{ GS/s}$ 子核），用多相时钟 $\Phi_1 \dots \Phi_M$ 依次错开 $T_s = 1/f_s$ 轮流采样，出口拼成 $f_s = M \cdot f_{s,\text{sub}} = 10\text{ GS/s}$ 的总数据流——这就是**时间交织（Time-Interleaved ADC, TI-ADC）**，如图 8(a) 所示。

@FIG8

然而，“八匹马并排拉一辆车”，只要每匹马的高矮、步幅、迈腿时刻有一丝一毫不一样，拼出来的波形就会带上周期为 $M$ 个采样点的调制伤疤，在 FFT 频谱上炸出图 8(b) 所示的三类**交织失配杂散（Interleaving Spurs）**：

1. **通道直流失调失配（Offset Mismatch）**：哪怕输入是零信号，4 条通道各自的失调 $[+2, -1, +3, -4]\text{ mV}$ 也会每隔 $M$ 拍循环复读一次，在频域固定钉死在**与输入信号无关的死频点**：
   $$f_{\text{spur,os}} = \frac{k}{M} f_s \qquad (k = 1, 2, \dots, \lfloor M/2 \rfloor)$$
2. **通道增益失配（Gain Mismatch）**：各通道把输入正弦波乘上了周期变化的幅度包络，相当于做了一次调幅混频，在频谱上把输入频率搬移到子采样率倍频两侧：
   $$f_{\text{spur,gain}} = \pm f_{\text{in}} + \frac{k}{M} f_s \quad (\text{幅度与 }f_{\text{in}}\text{ 高低无关})$$
3. **采样时刻偏斜（Timing Skew，$\Delta t_m$）——GSPS 最难啃的噩梦！** 第 $m$ 路采样时钟比理想均匀网格早到或晚到了几百飞秒 $\Delta t_m$。在波峰平缓处早采一点没啥误差，但在高频正弦波**过零点最陡峭处**（斜率高达 $2\pi f_{\text{in}} A$），时间歪一点就会切出巨大的电压误差 $\Delta v(t) \approx \frac{\mathrm{d}v}{\mathrm{d}t}\Delta t_m$！它在频域跟增益杂散落在同一套频点 $\frac{k}{M}f_s \pm f_{\text{in}}$，但**杂散幅度随输入频率 $f_{\text{in}}$ 线性飙升（$+20\text{ dB/dec}$）**：
   $$\text{Spur}_{\text{skew}} \approx 20\log_{10}\!\left(\frac{\pi f_{\text{in}} \Delta t_{\text{pp}}}{2}\right)\ \text{至}\ \sim 20\log_{10}(2\pi f_{\text{in}} \sigma_{\text{skew}})$$

### Aperture Jitter（孔径抖动）：锁死所有高速 ADC 的终极物理天花板

即便通过片上混合信号校准把各通道的固定时钟偏斜 $\Delta t_m$ 修到了零，驱动采样开关的主时钟本身依然带着来自第 2 卷锁相环（PLL）的随机均方根时间抖动 $\sigma_t$！

对于满幅正弦输入 $v(t) = A\sin(2\pi f_{\text{in}} t)$（平均信号功率 $A^2/2$），随机采样抖动造成的均方采样电压误差为：

$$\overline{v_{n,\text{jit}}^2} = \overline{\left(\frac{\mathrm{d}v}{\mathrm{d}t} \cdot \Delta t\right)^2} = (2\pi f_{\text{in}} A)^2 \cdot \overline{\cos^2(2\pi f_{\text{in}} t)} \cdot \sigma_t^2 = 2\pi^2 f_{\text{in}}^2 A^2 \sigma_t^2$$

拿信号功率 $A^2/2$ 除以它（振幅 $A$ 约消！），就得到了统治全人类超高速数据转换器的**孔径抖动信噪比上限公式**：

$$\text{SNR}_{\text{jitter,max}} = \frac{A^2 / 2}{2\pi^2 f_{\text{in}}^2 A^2 \sigma_t^2} = \frac{1}{(2\pi f_{\text{in}} \sigma_t)^2} \implies \mathbf{\text{SNR}_{\text{jitter,dB}} = -20\log_{10}\!\left(2\pi f_{\text{in}} \sigma_t\right)}$$

### 例题 3.2 · $10\text{ GS/s}$ 射频直采 ADC 对 PLL 时钟抖动的苛刻反推

某 5G 基站射频直采 $M = 8$ 通道 TI-ADC（总采样率 $f_s = 10.0\text{ GS/s}$）直接采集中心在 $f_{\text{in}} = 4.0\text{ GHz}$ 的高频信号。(a) 列出该 8 通道交织器在第一奈奎斯特区 $[0, 5.0\text{ GHz}]$ 内可能出现的失调杂散频点；(b) 若系统要求在 $f_{\text{in}} = 4.0\text{ GHz}$ 处仅由采样时钟抖动决定的信噪比天花板必须达到 $\text{SNR}_{\text{jitter}} \ge 60.0\text{ dB}$（仅相当于不到 10-bit 精度！），驱动它的锁相环总均方根时钟抖动 $\sigma_t$ 必须压到多少飞秒（fs）以内？

**解：**

(a) 子采样间隔 $f_s / M = 10.0\text{ GS/s} / 8 = 1.25\text{ GHz}$，故在 $[0, 5.0\text{ GHz}]$ 内失调杂散精确钉死在：

$$f_{\text{spur,os}} = \mathbf{1.25\text{ GHz},\; 2.50\text{ GHz},\; 3.75\text{ GHz},\; 5.00\text{ GHz}}$$

(b) 由 $-20\log_{10}(2\pi f_{\text{in}} \sigma_t) \ge 60.0\text{ dB}$ 得 $2\pi f_{\text{in}} \sigma_t \le 10^{-60/20} = 10^{-3}$：

$$\sigma_t \le \frac{10^{-3}}{2\pi \times 4.0\times 10^9\text{ Hz}} = \mathbf{39.8\text{ fs} \quad (\text{不到 }40\text{ 飞秒！})}$$

**工程点评：** **$39.8\text{ fs}$** 是什么概念？光在真空中跑 $40\text{ fs}$ 只前进了 **$12\ \mu\text{m}$（还不到一根头发丝直径的五分之一）**！如果换用一颗抖动 $\sigma_t = 1\text{ ps}$（$1000\text{ fs}$）的普通数字 PLL 时钟去触发这颗昂贵的 14-bit 高速 ADC，在 $4\text{ GHz}$ 输入下最高信噪比当场坍塌到 $-20\log_{10}(2\pi \times 4\times 10^9 \times 10^{-12}) = \mathbf{32.0\text{ dB}}$（有效位数只剩可怜的 **$5.0\text{ bit}$**）！这就是为什么我们在《卷二：锁相环》与《卷三：数据转换器》之间画下了不可分割的先修连线——**没有飞秒级超纯 LC-PLL / SSPLL 时钟，世上就不可能有高有效位数的 GSPS 射频直采 ADC**！

## 3.3 本章小结与梯度练习

- **流水线并发与 1.5-bit 冗余**：用级间延迟换每拍 1 次高吞吐；每级取 3 个区间配 $\times 2$ 残差放大留一半摆幅余量，使粗比较器高达 $\pm V_{\text{ref}}/4$ 的失调在数字错位相加中 $100\%$ 抵消。
- **Time-Interleaved ADC (TI-ADC)失配三指纹**：失调杂散钉死在 $\frac{k}{M}f_s$；增益与采样偏斜杂散落在 $\frac{k}{M}f_s \pm f_{\text{in}}$，区别是偏斜杂散随 $f_{\text{in}}$ 按 $+20\text{ dB/dec}$ 剧烈抬升。
- **GSPS 孔径抖动硬天花板**：$\text{SNR}_{\text{jitter}} = -20\log_{10}(2\pi f_{\text{in}} \sigma_t)$，$f_{\text{in}}$ 每翻 10 倍或 $\sigma_t$ 每差 10 倍，最高 SNR 铁定跌落 $20\text{ dB}$（丢 $3.32\text{ bit}$）。

### 练习

**3.1（直觉：延迟 Latency vs 吞吐率 Throughput）** 一颗 10 级 Pipeline ADC 采样率 $f_s = 500\text{ MS/s}$（每拍 $2\text{ ns}$），每级处理半拍，总输出延迟为 $5$ 个时钟周期（$10\text{ ns}$）。请问：① 它适合拿来做每微秒发一帧数据的 5G 通信基带接收吗？② 如果你要把它放进一个要求总环路延迟必须小于 $3\text{ ns}$ 的高速瞬态数字反馈控制环内部，它还合适吗？

**3.2（直觉：辨认哪一种交织失配在作怪）** 某 4 通道 $4\text{ GS/s}$ TI-ADC 输入单音从 $100\text{ MHz}$ 扫频到 $1.8\text{ GHz}$。频谱仪显示在 $1\text{ GHz} - f_{\text{in}}$ 处始终有一根杂散：在 $f_{\text{in}} = 100\text{ MHz}$ 时它是 $-68\text{ dBc}$，到了 $f_{\text{in}} = 1.0\text{ GHz}$ 时它飙升到了 $-48\text{ dBc}$（正好涨了 $20\text{ dB}$）！请问这根刺是失调失配、增益失配，还是采样时钟偏斜？

**3.3（直觉：前端统一采样开关 vs 分散采样）** 为了从根源上减轻 $M$ 路时间交织的采样时刻偏斜（Timing Skew），不少超高速 TI-ADC 会在最前端先放**一颗工作在总采样率 $f_s$ 的统一主采样开关（Master T/H / 缓冲解复用树）**，再分发给 $M$ 路慢速子 ADC。这样做解决了什么痛点，又付出了什么代价？

**3.4（数值计算：1.5-bit 流水线两级手算还原）** 两级 1.5-bit 流水线（$V_{\text{ref}} = 1.00\text{ V}$）后接理想尾级量化器。输入 $V_{\text{in}} = -0.35\text{ V}$。假设第 1 级两个比较器正常（阈值 $\pm 0.25\text{ V}$），第 2 级左比较器失调歪到了 $-0.15\text{ V}$（原为 $-0.25\text{ V}$）。依次算出第 1 级粗码 $D_1$ 与残差 $V_{\text{res1}}$、第 2 级粗码 $D_2$ 与残差 $V_{\text{res2}}$，并验证重建公式 $V_{\text{rec}} = \frac{1}{2}D_1 V_{\text{ref}} + \frac{1}{4}D_2 V_{\text{ref}} + \frac{1}{4}V_{\text{res2}}$ 是否仍精确还原 $-0.35\text{ V}$！

**3.5（数值计算：孔径抖动 + 热噪声综合 ENOB）** 某射频 ADC 在 $f_{\text{in}} = 1.0\text{ GHz}$ 下本身热噪声与量化噪声合计的内部信噪比为 $\text{SNR}_{\text{core}} = 68.0\text{ dB}$（暂忽略失真），外部输入采样时钟均方根抖动为 $\sigma_t = 150\text{ fs}$。求抖动单独限制的 $\text{SNR}_{\text{jit}}$、两者叠加后的总 $\text{SNR}_{\text{tot}}$ 及最终有效位数 $\text{ENOB}$。

**3.6（排查：流水线残差曲线在跳变点出现“台阶断层”）** 1.5-bit 流水线冗余纠错虽然能完全吞掉比较器失调，但如果校准前的直方图测试依然在 $\pm V_{\text{ref}}/4$ 跳变点两侧测到了明显的 DNL 尖峰与 INL 锯齿断层，请问真正出问题的不再是比较器，而是 MDAC 里的哪两项误差？

### 答案要点

3.1 ① 通信数据块传输只关心每秒吞吐多少样本（$500\text{ MS/s}$），开头的 $10\text{ ns}$ 固定管道延迟毫无影响，**极度适合**；② 实时紧密闭环控制要求“采进来立刻算完反馈回去”，$10\text{ ns}$ 管道纯延迟会引入巨大的负相移直接让控制环路失稳振荡，**绝对不适合**（此时必须换单拍零管道延迟的 Flash 或极快单周期 SAR）。

3.2 落在 $\frac{1}{4}f_s - f_{\text{in}} = 1\text{ GHz} - f_{\text{in}}$ 排除了固定频点的失调失配；当 $f_{\text{in}}$ 增大 $10$ 倍（$100\text{ MHz} \to 1\text{ GHz}$）时杂散幅度恰好恶化 $+20\text{ dB}$，完全吻合 $20\log_{10}(2\pi f_{\text{in}} \Delta t)$ 斜率特征，铁证为**通道间采样时钟偏斜（Timing Skew）**！

3.3 统一主采样头由单一主时钟在最前端一锤定音完成采样时刻切割，后级 $M$ 路分发开关切的是已定格的离散电平，因此能从物理根源上**彻底免除 $M$ 路采样时钟偏斜杂散与输入带宽失配**；代价是主采样头与高线性宽带输入缓冲器必须独自硬扛全速 $f_s$（如 $20\text{ GHz}$）的超宽带建立功耗与极重负载。

3.4 第 1 级：$-0.35 < -0.25 \implies D_1 = -1$，$V_{\text{res1}} = 2(-0.35) + 1.00 = \mathbf{+0.30\text{ V}}$；第 2 级（右阈值仍在 $+0.25\text{ V}$）：$+0.30 > +0.25 \implies D_2 = +1$，$V_{\text{res2}} = 2(+0.30) - 1.00 = \mathbf{-0.40\text{ V}}$（即便输进负区触发歪掉的 $-0.15\text{ V}$ 左阈值同样不越界！）。代入重建：$V_{\text{rec}} = \frac{1}{2}(-1.00) + \frac{1}{4}(+1.00) + \frac{1}{4}(-0.40) = -0.50 + 0.25 - 0.10 = \mathbf{-0.350\text{ V}}$，丝毫不差！

3.5 $2\pi f_{\text{in}} \sigma_t = 2\pi \times 10^9 \times 150\times 10^{-15} = 9.425\times 10^{-4} \implies \text{SNR}_{\text{jit}} = -20\log_{10}(9.425\times 10^{-4}) = \mathbf{60.51\text{ dB}}$。总信噪比 $\text{SNR}_{\text{tot}} = -10\log_{10}(10^{-6.80} + 10^{-6.051}) = \mathbf{59.81\text{ dB}}$（几乎全被抖动拖垮了 $8.2\text{ dB}$！），对应 $\text{ENOB} = \frac{59.81 - 1.76}{6.02} = \mathbf{9.64\text{ bit}}$。

3.6 冗余数字纠错只能消除**粗比较器阈值偏移**，完全无法消除 **MDAC 自身的级间放大倍数误差**！当粗码从 $0$ 跳到 $+1$ 时，模拟侧减去了 $V_{\text{ref}}$ 乘实际电容比并经有限运放增益放大，而数字侧却死板地加上理想权重 $+0.5000$——**① 采样/反馈电容比例失配** 与 **② MDAC 运放开环增益不足（或当拍未建立完）** 会导致模拟跳跃高度与数字补偿步长对不上缝，在跳变点留下硬台阶断层。
