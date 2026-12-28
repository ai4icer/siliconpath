# 第五章 全数字锁相环

在过去的数十年中，基于电荷泵和模拟环路滤波器的锁相环（Charge-Pump PLL, CPPLL）一直是频率合成器与时钟恢复电路的标准架构。然而，当半导体工艺迈入深亚微米乃至FinFET节点时，模拟电路的设计空间受到了前所未有的挤压。本章将讨论全数字锁相环（All-Digital PLL, ADPLL）。读者将会看到，ADPLL不仅克服了深亚微米工艺中模拟电路面临的诸多物理限制，还通过离散时间信号处理赋予了频率合成器高度的可编程性与自校准能力。

---

## 5.1 为什么数字化

当MOS晶体管的栅长缩短至数十纳米甚至几纳米时，模拟电路设计工程师不得不面对一个严酷的物理现实：电源电压（$V_{DD}$）已由传统的$3.3\text{ V}$或$1.8\text{ V}$下降到$0.9\text{ V}$甚至$0.7\text{ V}$，但晶体管的阈值电压（$V_{th}$）由于漏电流控制的需要并未成比例缩小。其直接后果是模拟电压裕量（Voltage Headroom）严重不足。

考虑传统CPPLL中的无源环路滤波器（Loop Filter, LF）。为了保证环路稳定性并抑制参考杂散，滤波器的积分电容（通常记为$C_1$）往往需要数百度乃至数千皮法（$\text{pF}$）的量级。在深亚微米工艺中，基于薄栅氧的MOS电容具有极大的栅极隧穿漏电流（Gate Leakage），这种漏电流流过电荷泵输出端，会导致严重的相位漂移并恶化参考杂散。若转而使用金属-绝缘体-金属（MIM）电容或金属-氧化物-金属（MOM）电容，其单位面积容值通常仅有$1\sim 2\text{ fF}/\mu\text{m}^2$。一个容量为$1\text{ nF}$的电容将占用近$1\text{ mm}^2$的硅片面积，这在先进工艺节点下是极其昂贵且无法容忍的。

与此同时，工艺、电压与温度（PVT）波动对模拟模块的影响愈发剧烈。电荷泵电流$I_{CP}$与压控振荡器增益$K_{VCO}$随工艺角的漂移可达$\pm 30\%$至$\pm 50\%$，导致闭环环路带宽和阻尼因子发生剧烈偏移，甚至威胁到系统的稳定性。

图5.1对比了CPPLL向ADPLL演进的物理动因。数字电路直接受益于晶体管尺寸缩放：逻辑门延迟更小、动态功耗更低、硅片面积大幅缩减。全数字锁相环的核心思想，正是**将传统模拟环路中的时间连续、幅度连续的相位与电压信号，彻底替换为离散时间、量化幅度的数字字（Digital Words）**。环路滤波器不再由物理电容构成，而是由加法器、乘法器与寄存器组成的数字环路滤波器（Digital Loop Filter, DLF）；压控振荡器（VCO）则被数控振荡器（Digitally Controlled Oscillator, DCO）取代；原本用于比对相位差的鉴频鉴相器（PFD）与电荷泵，则演化为时间数字转换器（Time-to-Digital Converter, TDC）。

（示意图见正文配图）

---

## 5.2 时间数字转换器（TDC）

### 5.2.1 相位差的量化与基本架构

在ADPLL中，参考时钟$CK_{ref}$与反馈时钟$CK_{fb}$之间的相位误差首先在时间域表现为两脉冲边沿之间的时间差$\Delta t$。TDC的功能，即是将这一时间差转换为数字输出字$D_{out}$。

最基础的TDC架构是基于反相器延迟链的闪存型（Flash-type）TDC。参考时钟沿反相器链逐级传播，每个反相器的本征延迟记为$t_{inv}$。反馈时钟作为采样脉冲，触发一排并行的D触发器（DFF），同时锁存反相器链各节点的逻辑状态。输出的温度计码经温度计-二进制译码器转换为二进制数。此时，TDC的时间量化步长（分辨率）即为单个反相器的延迟：

$$\Delta t_{res} = t_{inv}$$

在标准CMOS工艺中，$t_{inv}$通常受限于晶体管的本征延迟（例如在$28\text{ nm}$工艺下约为$15\sim 25\text{ ps}$）。

### 5.2.2 量化噪声与相位噪声折算

与模数转换器（ADC）类似，TDC在时间域不可避免地引入量化误差。假设时间量化误差$\epsilon_t$在区间$[-\Delta t_{res}/2, +\Delta t_{res}/2]$内均匀分布，其时间误差方差为：

$$\sigma_t^2 = \frac{\Delta t_{res}^2}{12}$$

该时间误差折算到DCO输出端（振荡频率为$f_0$，$T_0 = 1/f_0$）的相位误差方差为：

$$\sigma_{\phi}^2 = (2\pi f_0)^2 \sigma_t^2 = \frac{(2\pi f_0)^2 \Delta t_{res}^2}{12}$$

TDC在每个参考周期$T_{ref} = 1/f_{ref}$更新一次。假设量化噪声在双边带奈奎斯特频带$[-f_{ref}/2, f_{ref}/2]$内均匀白化，其单边带功率谱密度（PSD）可表示为：

$$S_{\phi,TDC}(f) = \frac{\sigma_{\phi}^2}{f_{ref}} = \frac{(2\pi f_0)^2 \Delta t_{res}^2}{12 f_{ref}} \quad (0 \le f \le f_{ref}/2)$$

在PLL闭环带宽内，该量化噪声直接传递至输出端，构成ADPLL带内相位噪声（In-Band Phase Noise）的下限。单边带相位噪声基底为：

$$\mathcal{L}_{TDC}(f) = 10 \log_{10} \left[ \frac{S_{\phi,TDC}(f)}{2} \right] = 10 \log_{10} \left[ \frac{(2\pi f_0)^2 \Delta t_{res}^2}{24 f_{ref}} \right]$$

---

#### 例题 5.1
某ADPLL工作在$f_0 = 2.4\text{ GHz}$，参考时钟频率$f_{ref} = 40\text{ MHz}$。若TDC采用简单的反相器延迟链，其分辨率$\Delta t_{res} = 20\text{ ps}$。试求该TDC导致的带内等效相位噪声谱密度量级。

#### 解答
首先计算DCO输出角频率：
$$\omega_0 = 2\pi \times 2.4 \times 10^9 \approx 1.508 \times 10^{10} \text{ rad/s}$$

时间量化引入的相位方差为：
$$\sigma_{\phi}^2 = \frac{\omega_0^2 \Delta t_{res}^2}{12} = \frac{(1.508 \times 10^{10})^2 \times (20 \times 10^{-12})^2}{12} \approx 7.58 \times 10^{-3} \text{ rad}^2$$

由于该噪声平均分布在$f_{ref} = 40\text{ MHz}$的单边带宽内，输出相位噪声谱密度为：
$$\mathcal{L}_{TDC} = 10 \log_{10}\left( \frac{\sigma_\phi^2}{2 \times f_{ref}} \right) = 10 \log_{10}\left( \frac{7.58 \times 10^{-3}}{80 \times 10^6} \right) = 10 \log_{10}(9.475 \times 10^{-11}) \approx -100.2 \text{ dBc/Hz}$$

**点评**：$-100.2\text{ dBc/Hz}$对于蜂窝通信（如5G NR或LTE）而言是不能令人满意的（通常需要低于$-108\text{ dBc/Hz}$）。这一数值揭示了一个深刻的设计瓶颈：**单级反相器的门延迟无法支撑高性能无线通信的相位噪声要求**。因此，现代高性能TDC必须采用游标（Vernier）架构、时间放大器（Time Amplifier）或基于噪声整形的$\Sigma\Delta$调制TDC，以将等效分辨率推进至亚皮秒（Sub-picosecond）量级。

---

## 5.3 数控振荡器（DCO）

### 5.3.1 开关电容阵列与频段划分

数控振荡器本质上是一个带有数字调谐界面的谐振电路。在射频频段，基于LC谐振腔的DCO应用最为广泛。由于电感$L$由固定的片上螺旋金属构成，频率的离散调节完全依赖于可变电容阵列（Capacitor Bank）。

（示意图见正文配图）
*@FIG10: LC型DCO结构与开关电容阵列（粗调、中调、细调及$\Sigma\Delta$抖动）*

振荡频率可表示为：

$$f_{DCO} = \frac{1}{2\pi \sqrt{L (C_0 + \Delta C(D))}}$$

式中$C_0$为固定寄生电容与静态电容总和，$\Delta C(D)$是受数字控制字$D$调节的离散电容。为了兼顾调谐范围（Tuning Range）与频率分辨率（Frequency Resolution），开关电容阵列通常在硬件上分为三级结构：
1. **PVT粗调阵列（Coarse Bank）**：补偿工艺制造偏差与温度漂移，具有最大的微元电容步进；
2. **捕获调谐阵列（Acquisition/Medium Bank）**：用于信道选择，具有中等电容步进；
3. **跟踪调谐阵列（Tracking/Fine Bank）**：在闭环锁定后维持相位跟踪，具有最小的电容步进$\Delta C_{min}$。

### 5.3.2 物理分辨率极限与$\Sigma\Delta$抖动

DCO能够分辨的最小物理频率阶跃定义为频率分辨率$\Delta f_{res}$。利用全微分近似，当$\Delta C_{min} \ll C_{tot}$时：

$$\Delta f_{res} \approx \left| \frac{\partial f_{DCO}}{\partial C} \right| \Delta C_{min} = \frac{f_0}{2 C_{tot}} \Delta C_{min}$$

在现代光刻工艺中，最小反相开关电容单胞通常采用微
