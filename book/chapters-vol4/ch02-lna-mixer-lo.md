# 第 2 章 射频接收核心：源极电感退化 LNA、下变频混频器与 LO Reciprocal Mixing

<!-- @node: rf.lna-design -->

第一章的 Friis 级联公式已经给接收机最前排的第一颗有源模块下达了近乎苛刻的军令状：**低噪声放大器（Low-Noise Amplifier, LNA）** 必须同时办成两件看似水火不容的大事——
1. 对门外的 $50\ \Omega$ 天线传输线交出一份老老实实的 **$50\ \Omega$ 纯实数输入阻抗**（$S_{11} < -15\text{ dB}$，不准把微弱电磁波弹回去）；
2. **绝对不准使用物理 $50\ \Omega$ 电阻做终结匹配**——因为一旦在栅极并上一只 $50\ \Omega$ 真实电阻，它自己产生的热噪声直接与信号源内阻平起平坐，外加信号电流被分走一半，噪声系数从原理下限上就先废到了 $3\text{ dB}$ 以上（实际往往 $5\sim 6\text{ dB}$）！

不用物理电阻，怎么在一根纯容性栅极（$Z_{\text{gate}} = \frac{1}{j\omega C_{gs}}$）的 MOS 管门口，凭空变出一个**“既能吸收电磁波信号功率、自己却绝不发烧产热噪”的 $50\ \Omega$ 等效实部电阻**？答案是射频 CMOS 电路史上最令人拍案叫绝的经典拓扑——**源极电感退化共源共栅 LNA（Inductively Source-Degenerated Cascode LNA）**。

## 2.1 源极电感退化 LNA：三行 KVL 变出零热噪声 $50\ \Omega$ 的魔法

观察图 4(a) 的电路：仅仅在输入共源管 $M_1$ 的源极与地之间垫了一只仅零点几纳亨的小电感 $L_s$（甚至直接白嫖封装键合金线 Bondwire 的寄生电感！），再在栅极串一只调谐电感 $L_g$，上方叠一只共栅管 $M_2$ 屏蔽讨厌的栅漏电容 $C_{gd}$。

@FIG4

很多初学者第一次看到它的输入阻抗公式 $Z_{\text{in}}(s) = s(L_g + L_s) + \frac{1}{s C_{gs}} + \frac{g_m}{C_{gs}} L_s$，脑子里都会蹦出同一个大问号：**“电路里全是电感和电容这种纯虚部元件，最后那一项没有频率 $\omega$、如假包换的实电阻 $\frac{g_m}{C_{gs}}L_s$ 到底是从哪儿冒出来的？！”** 让我们跟着一股测试电流走三步，亲眼见证虚部负负得正的奇迹！

> **破障慢镜头：为什么电容的 $-90^\circ$ 碰上电感的 $+90^\circ$，就能消掉频率 $\omega$ 变出纯实部电阻？**
>
> 从栅极往里注入一股角频率为 $\omega$ 的测试小信号电流 $i_{\text{in}}$（忽略被共栅管屏蔽的微小 $C_{gd}$）：
> 1. **算栅源电容 $C_{gs}$ 攒出的控制电压 $v_{gs}$**：全部输入电流 $i_{\text{in}}$ 穿过串联电感 $L_g$ 后流进栅源电容 $C_{gs}$，电容把电流积分成栅源电压（注意分母里的 **$j\omega$**，相位滞后 $-90^\circ$）：
>    $$v_{gs} = \frac{i_{\text{in}}}{j\omega C_{gs}}$$
> 2. **算汇入源极电感 $L_s$ 的总电流**：MOS 管受 $v_{gs}$ 指挥，从漏极抽下放大后的沟道电流 $i_d = g_m v_{gs} = \frac{g_m}{j\omega C_{gs}} i_{\text{in}}$。在源极节点，栅极流过来的 $i_{\text{in}}$ 与漏极流下来的 $i_d$ 汇合，**一起流过底部源极电感 $L_s$**！电感两端的压降要乘以感抗 **$+j\omega L_s$**（相位超前 $+90^\circ$）：
>    $$v_{Ls} = (j\omega L_s)\cdot (i_{\text{in}} + i_d) = j\omega L_s i_{\text{in}} + (j\omega L_s)\cdot\left(\frac{g_m}{j\omega C_{gs}} i_{\text{in}}\right)$$
> 3. **见证 $j\omega$ 与 $\frac{1}{j\omega}$ 奇迹相消！** 看上式最后那一项括号：分子里的 $+j\omega$ 跟分母里的 $j\omega$ **干脆利落地约成了 $1$**！把从栅极到地的三段串联电压（$v_{Lg} + v_{gs} + v_{Ls}$）加起来除以 $i_{\text{in}}$：
>    $$Z_{\text{in}}(j\omega) = \frac{v_{\text{in}}}{i_{\text{in}}} = \underbrace{j\omega(L_g + L_s) + \frac{1}{j\omega C_{gs}}}_{\text{电抗虚部（谐振时为 }0\text{）}} + \underbrace{\frac{g_m L_s}{C_{gs}}}_{\text{零热噪实部 }\omega_T L_s}$$
> - **物理直觉与自检**：源极电感自己并不把电能烧成焦耳热（所以不附加 $4kTR$ 热噪声），它只是利用跨导放大电流流过电感产生的**同相反电动势**，稳稳接住了入射电磁波并把能量转交给沟道受控源！设计只剩极其清爽的两步解耦动作：
>   - **第一步定 $L_s$ 锁死 $50\ \Omega$ 实部**：令 $\frac{g_m}{C_{gs}} L_s = \omega_T L_s = R_S = 50\ \Omega \implies L_s = \frac{R_S}{\omega_T}$；
>   - **第二步定 $L_g$ 谐振消光虚部**：令 $\omega_0^2 (L_g + L_s) C_{gs} = 1 \implies L_g = \frac{1}{\omega_0^2 C_{gs}} - L_s$！
>   更妙的是，在串联谐振点上，栅源电容两端分到的信号电压还被串联回路被动放大了 **$Q_{\text{in}} = \frac{1}{2\omega_0 R_S C_{gs}}$ 倍**——还没进晶体管沟道就先免费赚了几倍无噪声电压增益，一举达成**同时功率匹配与最低噪声匹配（Simultaneous Noise and Power Match）**，噪声系数轻松压到 **$1.3 \sim 2.2\text{ dB}$**！

### 为什么绝对省不得上面那颗共栅管 $M_2$？

既然电源只有 $1.0\sim 1.2\text{ V}$，有同学想把上面的 Cascode 共栅管 $M_2$ 删掉省压降。千万别干！没有 $M_2$ 低输入阻抗（$1/g_{m2}$）死死摁住 $M_1$ 的漏极电位，漏极高 Q LC 谐振槽在某频段呈现感性阻抗时，会顺着栅漏寄生电容 $C_{gd}$ 在栅极反射出**实实在在的负实部电阻**，不仅毁掉反向隔离度（$S_{12}$ 泄漏本振辐射），还会让 LNA 当场变成一颗失控发射干扰波的非法振荡器！

### 例题 2.1 · $5.0\text{ GHz}$ Wi-Fi 源极电感退化 LNA 电感与输入被动升压增益手算

设计工作在 $f_0 = 5.00\text{ GHz}$（$\omega_0 = 3.1416\times 10^{10}\text{ rad/s}$）的 $50\ \Omega$ 源极退化 Cascode LNA（理想无损电感手算初值）。输入管偏置后测得 $g_m = 25.0\text{ mS}$、$C_{gs} = 200\text{ fF}$。(a) 求输入管本征截止频率 $f_T$、所需源极电感 $L_s$ 与栅极串联电感 $L_g$；(b) 求谐振时输入网络品质因数 $Q_{\text{in}}$ 以及整个 LNA 输入级在漏极短路输出下的有效跨导 $G_{m,\text{eff}}$！

**解：**

(a) 先求角截止频率 $\omega_T$ 与 $f_T$：

$$\omega_T = \frac{g_m}{C_{gs}} = \frac{0.025\text{ S}}{200\times 10^{-15}\text{ F}} = 1.250\times 10^{11}\text{ rad/s} \implies f_T = \frac{\omega_T}{2\pi} = \mathbf{19.89\text{ GHz}}$$

由实部匹配与串联谐振依次定出两颗电感：

$$L_s = \frac{R_S}{\omega_T} = \frac{50\ \Omega}{1.250\times 10^{11}\text{ rad/s}} = \mathbf{0.400\text{ nH}}$$

$$L_g + L_s = \frac{1}{\omega_0^2 C_{gs}} = \frac{1}{(3.1416\times 10^{10})^2 \times 200\times 10^{-15}} = 5.066\text{ nH} \implies L_g = 5.066 - 0.400 = \mathbf{4.67\text{ nH}}$$

(b) 匹配达成后，源内阻 $R_S = 50\ \Omega$ 与芯片等效实部 $50\ \Omega$ 串联总阻为 $2 R_S = 100\ \Omega$，故输入串联谐振回路的有载品质因数与被动栅源升压倍数为：

$$Q_{\text{in}} = \frac{1}{\omega_0 (2 R_S) C_{gs}} = \frac{1}{3.1416\times 10^{10} \times 100 \times 200\times 10^{-15}} = \mathbf{1.592}$$

谐振时流入栅极电流 $i_{\text{in}} = \frac{v_{\text{in,port}}}{R_S}$（相对芯片端口 $50\ \Omega$），输出沟道电流 $|i_{\text{out}}| = g_m |v_{gs}| = \frac{g_m}{\omega_0 C_{gs}} |i_{\text{in}}| = \frac{\omega_T}{\omega_0}\frac{|v_{\text{in,port}}|}{R_S}$，若从天线开路电动势 $v_S$（分一半给端口）折算则有效总跨导：

$$G_{m,\text{eff}} = \frac{|i_{\text{out}}|}{|v_S|} = g_m Q_{\text{in}} = \frac{\omega_T}{2\omega_0 R_S} = \frac{1.250\times 10^{11}}{2 \times 3.1416\times 10^{10} \times 50} = \mathbf{39.8\text{ mS}}$$

**工程点评：** 注意两个极富启发性的细节：① **$0.40\text{ nH}$** 恰好是一根长度约 $0.4\text{ mm}$ 的封装键合线（Bondwire，经验约 $1\text{ nH/mm}$）自带的电感量，实战中常常连片上 $L_s$ 螺旋面积都省了！② 看有效跨导公式 $G_{m,\text{eff}} = \frac{1}{2 R_S}\frac{f_T}{f_0}$：匹配好后 LNA 的总有效跨导居然只跟工艺速度比 $f_T / f_0$ 有关，约为 $25\text{ mS} \times 1.59 = 39.8\text{ mS}$，被动串联谐振白送了近 $60\%$ 的跨导放大！

<!-- @node: rf.mixers-downconversion -->
<!-- @node: rf.lo-phase-noise-mixing -->

## 2.2 下变频混频器与 Reciprocal Mixing：本振裙边如何害死接收机？

LNA 把微弱的 $2.4\text{ GHz}$ 或 $5\text{ GHz}$ 射频信号干净放大了 $16\text{ dB}$，但我们不能直接拿一颗 $10\text{ GS/s}$ 的超高功耗 ADC 去硬采几 GHz 的载波——真正承载有用语音和数据调制包络的信道带宽其实只有 $1\sim 20\text{ MHz}$！我们需要把高频信号原封不动地**搬移（Frequency Translation）**到 Low-IF 或 Zero-IF 基带去滤波和量化。

线性的电阻、电容、电感和线性放大器遵守“输入什么频率，输出就只能有什么频率”的铁律，永远搬不动频率。**要搬移频率，唯一数学途径是在时域做乘法（或利用大信号开关周期翻转极性）**：就是图 5(a) 所示的**混频器（Mixer）**！

@FIG5

### 1. 有源 Gilbert Mixer vs 无源电流驱动开关混频器

用幅度足够大的本振（LO）方波驱动一对交叉差分开关管，等效于把射频电流每隔半个本振周期乘以 $+1$ 和 $-1$（方波傅里叶级数基波为 $\frac{4}{\pi}\cos\omega_{\text{LO}}t$）：

$$\cos(\omega_{\text{RF}} t) \times \frac{4}{\pi}\cos(\omega_{\text{LO}} t) = \frac{2}{\pi}\cos\!\left[(\omega_{\text{RF}} - \omega_{\text{LO}})t\right] + \frac{2}{\pi}\cos\!\left[(\omega_{\text{RF}} + \omega_{\text{LO}})t\right]$$

低通滤波器滤掉高频和频项 $(\omega_{\text{RF}} + \omega_{\text{LO}})$，就留下了干净的差频中频 $\omega_{\text{IF}} = |\omega_{\text{RF}} - \omega_{\text{LO}}|$（理想到基带转换电压/电流系数含 $\frac{2}{\pi} \approx -3.92\text{ dB}$ 开关折算因子）：
- **有源吉尔伯特双平衡混频器（Active Gilbert Cell）**：底下是跨导输入管（把 $v_{\text{RF}}$ 转成电流），中间叠四只本振开关转向管，顶上挂负载。优点是自带转换增益，缺点是在低压下叠了 3 层管子线性度紧巴巴，且**直流偏置电流直接流过本振开关管**——开关管剧烈的低频 **$1/f$ 闪烁噪声**会直接灌进 Zero-IF 基带！
- **无源开关混频器（Passive Current-Driven Mixer，当代低压无线芯片绝对主力！）**：四只 MOS 开关管里**不流任何直流偏置电流（$I_{\text{DC}} = 0$）**！由前级跨导级经隔直电容把纯交流射频电流推进无源开关桥，后面紧接基带跨阻放大器（TIA）虚地吸走电流——**既彻底消灭了混频开关管的 $1/f$ 闪烁噪声，又给出极高的带内/带外线性度（IIP3）**，代价是要求 LO 驱动摆幅陡峭（常采用 $25\%$ 占空比无重叠四相本振防 I/Q 串扰）。

### 2. Reciprocal Mixing：连通《卷二 PLL》与《卷四 RF》的生死桥

初学者做系统预算时最容易犯一个致命错误：“我的锁相环已经把本振中心频率死死锁在了 $2400.000\text{ MHz}$，一赫兹都不偏，至于 $20\text{ MHz}$ 远端那点 $-120\text{ dBc/Hz}$ 的相位噪声裙边，能量那么小，管它干嘛？”

看看图 5(b) 发生的惨案吧！时域相乘对应**频域卷积**：混频器一视同仁地把射频端口上的**每一根谱线**都拿去跟本振频谱（中心针尖 + 两侧相噪裙边）做卷积复制！
- 当天空中只有你的微弱目标信号（$-90\text{ dBm}$）时，本振裙边确实低到看不见；
- 一旦隔着 $\Delta f = 20\text{ MHz}$ 的邻近信道站着一个比你强 $60\text{ dB}$ 的**大功率合法干扰台（Blocker，$P_{\text{blk}} = -30\text{ dBm}$）**，混频之后虽然这个干扰台的中心频率落在了中频 $+20\text{ MHz}$ 外（能被基带滤波器切掉），但它身上**完整复制了本振的相位噪声宽裙边**！裙边向左延伸 $\Delta f = 20\text{ MHz}$ 处的那截尾巴，**正好一脚踩进你的 $0\text{ Hz}$ 目标基带通带正中央**，把原本安静的噪底瞬间顶高几十分贝，微弱信号当场窒息——这就是**Reciprocal Mixing**！

> **破障慢镜头：一行算式从阻塞指标直接推导出锁相环 VCO 的相位噪声硬军令状！**
>
> 设目标微弱信号功率为 $P_{\text{sig}}$（dBm），频偏 $\Delta f$ 处的强阻塞干扰功率为 $P_{\text{blk}}$（dBm），信道带宽为 $\text{BW}$（Hz），解调所需的最低信噪比为 $\text{SNR}_{\min}$（dB）：
> 1. 强干扰把本振在 $\Delta f$ 处的单边带相噪 $\mathcal{L}(\Delta f)$（$\text{dBc/Hz}$）搬移进目标信道带宽 $\text{BW}$ 内，生成的总 Reciprocal Mixing 干扰噪声功率（dBm）精确等于：
>    $$P_{n,\text{recip}} = P_{\text{blk}} + \mathcal{L}(\Delta f) + 10\log_{10}(\text{BW})$$
> 2. 要求有用信号比这团 Reciprocal Mixing 噪声至少高出 $\text{SNR}_{\min}$：$P_{\text{sig}} - P_{n,\text{recip}} \ge \text{SNR}_{\min}$。
> 3. 移项立得无线通信标准定制 PLL 相位噪声的黄金母公式：
>    $$\mathcal{L}(\Delta f) \le P_{\text{sig}} - P_{\text{blk}} - \text{SNR}_{\min} - 10\log_{10}(\text{BW}) \quad (\text{dBc/Hz})$$
> - **量纲自检**：右边前两项 $(\text{dBm} - \text{dBm})$ 消成无量纲 $\text{dBc}$，减去无量纲 $\text{dB}$，再除以 $\text{Hz}$（$-10\log_{10}\text{BW}$），单位分毫不差正是 **$\text{dBc/Hz}$**！

### 例题 2.2 · 从 GSM / 蜂窝邻道强阻塞指标反推 PLL VCO 相位噪声上限

某蜂窝物联网接收机信道带宽 $\text{BW} = 200\text{ kHz}$，解调要求最低信噪比 $\text{SNR}_{\min} = 9.0\text{ dB}$。标准测试规定：当目标信道输入微弱信号 $P_{\text{sig}} = -99.0\text{ dBm}$ 的同时，在偏离 $\Delta f = 3.0\text{ MHz}$ 处注入功率高达 $P_{\text{blk}} = -26.0\text{ dBm}$ 的未调制连续波强阻塞源，接收机仍须正常解调（为给热噪声留余量，额外再扣 $3.0\text{ dB}$ 安全余量）。求锁相环本振在 $\Delta f = 3.0\text{ MHz}$ 频偏处的相位噪声指标上限！

**解：**

先算带宽项：$10\log_{10}(200\times 10^3\text{ Hz}) = 53.01\text{ dB}\cdot\text{Hz}$。
信号与强阻塞的悬殊功率差为 $P_{\text{sig}} - P_{\text{blk}} = -99.0 - (-26.0) = -73.0\text{ dB}$。
代入 Reciprocal Mixing 母公式（并计入额外的 $-3.0\text{ dB}$ 余量）：

$$\mathcal{L}(3\text{ MHz}) \le -73.0 - 9.0 - 53.01 - 3.0 = \mathbf{-138.0\text{ dBc/Hz}}$$

**工程点评：** 看到 **$-138.0\text{ dBc/Hz} @ 3\text{ MHz}$** 这个冷酷无情的数字，回想一下《卷二》第 3 章例题 3.1 里的那颗面积小巧的环形振荡器（$1\text{ MHz}$ 处仅 $-92\text{ dBc/Hz}$，$3\text{ MHz}$ 处仅约 $-101.5\text{ dBc/Hz}$）——**足足差了 $36.5\text{ dB}$（功率差四千多倍）**！这就是为什么哪怕电感再占硅片面积，几乎所有蜂窝手机和 Wi-Fi 主收发机里的本振 VCO 都必须老老实实采用高 Q 螺旋电感 LC-VCO，没有丝毫讨价还价的余地！

## 2.3 本章小结与梯度练习

- **源极电感退化 LNA**：电容 $-90^\circ$ 与源极电感 $+90^\circ$ 借跨导电流相消频率，生成零物理热噪的等效实部 $\text{Re}(Z_{\text{in}}) = \frac{g_m}{C_{gs}}L_s = \omega_T L_s = 50\ \Omega$，再由 $L_g$ 串联谐振归零虚部并被动抬升 $v_{gs}$，兼得低 NF 与功率匹配；必须保留 Cascode 管屏蔽 $C_{gd}$ 防自激。
- **混频与无源开关潮流**：时域乘本振方波实现频域搬移 $|f_{\text{RF}} - f_{\text{LO}}|$；无源开关混频器零直流电流，根除 Zero-IF 致命的开关管 $1/f$ 闪烁噪声。
- **Reciprocal Mixing 铁律**：强邻道阻塞卷积本振相噪裙边直接抬高目标基带噪底，迫使本振满足 $\mathcal{L}(\Delta f) \le P_{\text{sig}} - P_{\text{blk}} - \text{SNR}_{\min} - 10\log_{10}\text{BW}$。

### 练习

**2.1（直觉：为什么源极垫一只物理 $50\ \Omega$ 电阻做退化不行，非要垫源极电感 $L_s$？）** 在《卷一》第 1.3 节我们也学过源极电阻退化，同样能提高线性度。为什么在射频 LNA 输入匹配里严禁用源极物理电阻替代源极退化电感 $L_s$？给出两条物理理由。

**2.2（直觉：单平衡混频器 vs 双平衡混频器）** 如果混频器只用一对开关管（单平衡），本振端（LO）的大摆幅方波或馈通噪声会不会漏进射频/中频输出端？改用两组对称反接的开关对（双平衡）凭什么能抵消本振直通泄漏（LO-to-IF / LO-to-RF Feedthrough）？

**2.3（直觉：无源混频器后面接什么？）** 电流驱动型无源开关混频器自身没有任何放大管，为什么不直接在它出口挂高阻电压缓冲器，而往往紧接一只低输入阻抗（虚地）的跨阻放大器（TIA）？

**2.4（数值计算：$2.4\text{ GHz}$ LNA 键合线匹配）** 某 $2.40\text{ GHz}$ LNA 输入管在给定低功耗偏置下 $g_m = 18.0\text{ mS}$、$C_{gs} = 180\text{ fF}$。求匹配 $50\ \Omega$ 所需的源极电感 $L_s$（nH）与栅极串联总调谐电感 $L_g$（nH）。

**2.5（数值计算：Reciprocal Mixing 恶化噪底多少 dB？）** 某接收机信道带宽 $\text{BW} = 1.0\text{ MHz}$（原热噪底为 $-110.0\text{ dBm}$）。当偏离 $\Delta f = 5\text{ MHz}$ 处出现一个 $P_{\text{blk}} = -25.0\text{ dBm}$ 的强干扰时，本振在 $5\text{ MHz}$ 频偏处的相位噪声为 $\mathcal{L}(5\text{ MHz}) = -135.0\text{ dBc/Hz}$。求 Reciprocal Mixing 落入带内的噪声功率（dBm），以及叠加原热噪底后总有效噪底恶化了多少 dB？

**2.6（排查：Zero-IF 接收机被带外两个强台“联手暗算”——IP2 偶次失真）** Zero-IF 接收机没有中频滤波器，两个远在 $+50\text{ MHz}$ 与 $+50.5\text{ MHz}$ 的强干扰台（本身三阶交调在 $49.5/51\text{ MHz}$ 根本落不进基带！），居然在混频器输出端 $0.5\text{ MHz}$ 基带里炸出了强干扰！请写出这两个频率通过哪种非线性阶数生出了 $0.5\text{ MHz}$，以及为什么理想全差分混频器本不该怕它、流片却中了招？

### 答案要点

2.1 一是源极物理电阻自身会产生剧烈的 $4kTR_S$ 焦耳热噪声直接注入栅源输入回路，彻底毁掉噪声系数 NF；二是物理电阻上会吃掉 $I_{\text{DC}} R_S$ 直流压降挤占低压净空，而理想电感的直流电阻近似为零（零直流压降）且自身不产生电阻热噪声。

2.2 单平衡结构中 LO 开关电流直接流向单侧负载，含有极强的本振基波馈通分量（若漏回天线会造成超标电磁辐射，若漏进 Zero-IF 会自混频产生巨大直流失调）；双平衡结构用两对反相驱动的差分开关交叉并联在输出端，两支路的纯 LO 馈通分量大小相等、极性相反，在对称差分输出端代数相消归零。

2.3 如果无源开关出口接高阻抗节点，前级跨导级与开关节点会产生大幅射频/基带电压摆动，把前级和开关管顶入强非线性区（恶化 IIP3）；紧接低阻虚地 TIA 能让开关两端始终钉在安静的共模电位附近**纯走电流不摆电压**，从而榨出无源混频器极高的阻塞线性度！

2.4 $\omega_T = \frac{0.018}{180\times 10^{-15}} = 1.00\times 10^{11}\text{ rad/s}$，故 $L_s = \frac{50}{1.00\times 10^{11}} = \mathbf{0.500\text{ nH}}$；在 $\omega_0 = 2\pi \times 2.40\times 10^9 = 1.508\times 10^{10}\text{ rad/s}$ 下，$L_g + L_s = \frac{1}{(1.508\times 10^{10})^2 \times 180\times 10^{-15}} = 24.43\text{ nH} \implies L_g = \mathbf{23.93\text{ nH}}$（工程提示：$24\text{ nH}$ 片上太大，实际 $2.4\text{ GHz}$ 低功耗 LNA 会在栅源两端额外并联一只几百飞法的 MIM 辅助电容 $C_{\text{ex}}$ 压低 $\omega_T$，把 $L_g$ 优雅缩回 $3\sim 5\text{ nH}$ 甜点区！）。

2.5 $10\log_{10}(10^6) = 60.0\text{ dB}\cdot\text{Hz}$，故 Reciprocal Mixing 噪声功率 $P_{n,\text{recip}} = -25.0 + (-135.0) + 60.0 = \mathbf{-100.0\text{ dBm}}$（比原热噪底 $-110.0\text{ dBm}$ 整整高了 $10$ 倍！）。总噪底 $= 10\log_{10}(10^{-11.0} + 10^{-10.0}) = -99.59\text{ dBm}$，整机灵敏度当场**恶化了 $10.41\text{ dB}$**！

2.6 $50.5\text{ MHz} - 50.0\text{ MHz} = \mathbf{0.5\text{ MHz}}$，这是典型的**二阶交调失真（IM2，由输入三极管/混频开关的平方项 $\alpha_2 x^2$ 拍频直接生出差频并穿透混频器非对称泄漏到基带，用二阶截点 $\text{IIP2}$ 衡量）**！理想全差分电路虽然理论上偶次项完全抵消（$\text{IIP2} \to \infty$），但真实流片存在开关管阈值随机失配（Pelgrom 失配）与本振占空比偏差，打破对称性把差模包络整流漏进基带，故高端 Zero-IF 蜂窝接收机均配备片上数字辅助 IIP2 栅偏微调校准。
