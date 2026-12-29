# 第六章 校准、注入锁定与前沿

前面五章把锁相环从基本反馈结构一路推到了小数分频与全数字架构。但要把一颗芯片真正送到量产测试台上，工程师还必须跨过最后几道现实门槛：宽调谐范围与低 $K_{\text{VCO}}$ 如何兼得？当外来干扰（或有意注入的时钟）闯进振荡器谐振腔时，会发生什么非线性牵引？面对横跨多个数量级的时间尺度，如何高效仿真并避开实验室测量陷阱？本章将依次拆解自动校准、注入锁定、建模与测量方法论，并在末尾俯瞰前沿时钟综合架构的演进脉络。

<!-- @node: pll.background-calibration -->
## 6.1 Background Calibration（后台校准）

### 6.1.1 为什么需要校准：连续调谐的物理极限

考虑一颗工作在 $5\text{ GHz}$ 的互补交叉耦合 LC-VCO。为了覆盖工艺偏差（电感约 $\pm 3\%$、电容约 $\pm 10\%$）以及 $-40^\circ\text{C} \sim 125^\circ\text{C}$ 温度漂移，振荡器至少需要覆盖 $\pm 20\%$ 的总调谐窗口，即 $4.0\text{ GHz} \sim 6.0\text{ GHz}$。

倘若完全依赖一对 MOS 变容二极管进行纯模拟连续调谐，在电荷泵线性输出电压摆幅仅 $0.8\text{ V}$ 的约束下，所需的 VCO 增益高达：

$$K_{\text{VCO}} = \frac{2\pi \times (6.0 - 4.0)\times 10^9\text{ rad/s}}{0.8\text{ V}} = 2\pi \times 2.5\text{ GHz/V}$$

如此巨大的 $K_{\text{VCO}}$ 会带来两个严重恶果：
1. **控制线噪声被剧烈放大**：环路滤波器电阻热噪声或电源耦合到 $V_{\text{ctrl}}$ 上的噪声电压谱密度 $S_{v,\text{ctrl}}(f)$，会通过调频机制转化为单边带相位噪声：
   $$\mathcal{L}_{\text{ctrl}}(\Delta f) = \frac{1}{2}\left(\frac{K_{\text{VCO}}}{2\pi \Delta f}\right)^2 S_{v,\text{ctrl}}(\Delta f)$$
   以典型白噪声电压密度 $v_n = 10\text{ nV}/\sqrt{\text{Hz}}$（$S_{v,\text{ctrl}} = 10^{-16}\ \text{V}^2/\text{Hz}$，约等价于 $300\text{ K}$ 下一个 $6\text{ k}\Omega$ 电阻的热噪声）为例：在 $\Delta f = 1\text{ MHz}$ 处，当 $K_{\text{VCO}} = 2\pi \times 2.5\text{ GHz/V}$ 时，单是这一项就激起 **$-95.1\text{ dBc/Hz}$** 的恶劣相位噪声；而如果把局域模拟增益降到 $K_{\text{VCO}} = 2\pi \times 100\text{ MHz/V}$，噪声骤降至 **$-123.0\text{ dBc/Hz}$**——直接改善 **$28\text{ dB}$**！
2. **调谐曲线严重非线性**：MOS 变容管的 $C-V$ 曲线呈 S 形，局域斜率在中间陡峭、两端平坦，不同偏置下 $K_{\text{VCO}}$ 可相差数倍。由于三阶 CP-PLL 交越带宽近似满足 $\omega_c \approx \frac{I_{\text{CP}} K_{\text{VCO}} R_1}{2\pi N}$，增益剧烈波动会直接破坏环路带宽与相位裕度。

### 6.1.2 VCO 频段校准（自动频率校准，AFC）

工程标准解法是把宽调谐范围解耦为**粗调（离散）**与**细调（连续）**两层：用 $M$ 位开关电容阵列（SCA）把一整条陡峭曲线切分成 $2^M$ 条相互重叠的平缓子频带（如图 15），每条子频带内只需一颗小变容管负责细调，将局域 $K_{\text{VCO}}$ 压低至 $2\pi \times (50 \sim 150)\text{ MHz/V}$。

@FIG16

片上自动频率校准（AFC）通常在上电或切换信道瞬间执行：
1. 断开模拟闭环，将变容管控制电压 $V_{\text{ctrl}}$ 强制钳位在中间偏置（如 $V_{\text{DD}}/2$）；
2. 在固定基准窗口 $T_{\text{win}} = N_{\text{ref}}/f_{\text{ref}}$ 内，用高速计数器测量 VCO 脉冲数 $N_{\text{VCO}}$；
3. 比较 $f_{\text{meas}} = N_{\text{VCO}}/T_{\text{win}}$ 与目标频率 $f_{\text{target}}$，经二分搜索（SAR）在 $M$ 步内选出最贴近目标的电容挡位；
4. 锁定数字频段编码，重新闭合模拟环路，由小变容管完成精细锁定与温度跟踪。

> **钓鱼时刻**：只要把 64 条子频带设计得首尾刚好相接（比如相邻频带重叠 $5\%$），是不是就能保证芯片在所有工况下稳稳锁住？
>
> **陷阱纠偏**：绝对不行，最容易忽略的是**实时温度漂移**。若芯片在 $-40^\circ\text{C}$ 完成 AFC 选带并锁在中心，设备满载升温到 $100^\circ\text{C}$ 后寄生参数变化会使整条调谐曲线下移上百 MHz。若子频带重叠度不足，细调变容管会迅速撞向电源轨（$V_{\text{DD}}$ 或地）导致失锁。因此工程上通常要求相邻子频带至少预留 **$30\% \sim 50\%$ 的频率重叠度**。

### 6.1.3 $K_{\text{VCO}}$ 校准直觉

即便切成多条子频带，$K_{\text{VCO}}$ 仍会随频段编码系统性漂移。对 LC 振荡频率 $\omega_0 = 1/\sqrt{L(C_{\text{fix}} + C_{\text{SCA}} + C_{\text{var}}(V_{\text{ctrl}}))}$ 求导：

$$K_{\text{VCO}} = \left|\frac{\mathrm{d}\omega_0}{\mathrm{d}V_{\text{ctrl}}}\right| = \frac{\omega_0^3 L}{2} \left|\frac{\mathrm{d}C_{\text{var}}}{\mathrm{d}V_{\text{ctrl}}}\right|$$

可见在固定变容管下 **$K_{\text{VCO}}$ 与振荡角频率的三次方成正比**（例如 $4\text{ GHz} \to 6\text{ GHz}$ 时理论增幅达 $(6/4)^3 = 3.375$ 倍）。为此，工程上常通过数字查找表（LUT）或片上测频微步激励，动态调节可编程电荷泵电流 $I_{\text{CP}}$，使乘积 $I_{\text{CP}} \cdot K_{\text{VCO}}$ 在全频段保持近似恒定，从而稳定环路带宽与阻尼。

<!-- @node: pll.injection-locking -->
## 6.2 注入锁定

### 6.2.1 物理直觉与 Adler 方程

自由振荡器在幅度方向拥有强恢复力（极限环），在相位方向却呈“中性平衡”。当一个弱周期性外信号被注入谐振腔时，如果注入角频率 $\omega_{\text{inj}}$ 足够接近本征频率 $\omega_0$，外信号每周期注入的电荷会强行修正过零点时刻，迫使振荡器放弃自由频率、与外信号严格同步——这就是**注入锁定（Injection Locking）**。

将注入基波电流 $I_{\text{inj}}$ 分解为与振荡电压同相和正交两个分量：同相分量微调幅度（很快被限幅吸收），正交分量直接等效为附加的电抗电流，持续拉快或拖慢振荡瞬时相位。

@FIG11

Robert Adler 于 1946 年在弱注入近似下建立了一阶非线性微分方程：

$$\frac{\mathrm{d}\theta(t)}{\mathrm{d}t} = \omega_0 - \omega_{\text{inj}} - \frac{\omega_0}{2Q}\cdot\frac{I_{\text{inj}}}{I_{\text{osc}}}\sin\theta(t)$$

式中 $\theta(t) = \phi_{\text{osc}}(t) - \phi_{\text{inj}}(t)$ 为振荡器输出相对于注入信号的瞬时相位差，$Q$ 为有载品质因数，$I_{\text{osc}}$ 为谐振腔主干基波电流幅度。

### 6.2.2 锁定范围的推导

进入稳态锁定时 $\mathrm{d}\theta/\mathrm{d}t = 0$，于是：

$$\omega_0 - \omega_{\text{inj}} = \frac{\omega_0}{2Q}\cdot\frac{I_{\text{inj}}}{I_{\text{osc}}}\sin\theta_{\text{ss}}$$

由于 $|\sin\theta_{\text{ss}}| \le 1$，能够维持锁定的最大单边频偏（单边锁定范围）为：

$$\omega_L = \frac{\omega_0}{2Q}\cdot\frac{I_{\text{inj}}}{I_{\text{osc}}}, \qquad f_L = \frac{f_0}{2Q}\cdot\frac{I_{\text{inj}}}{I_{\text{osc}}}$$

双边锁定总带宽为 $2\omega_L$。该式揭示了三条核心物理规律：
1. **注入比 $I_{\text{inj}}/I_{\text{osc}}$**：注入越强，锁定范围越宽；但当 $I_{\text{inj}}/I_{\text{osc}} > 0.3$ 时弱注入假设失效，需借助大信号仿真校核。
2. **品质因数 $Q$**：高 $Q$ 谐振腔相频斜率陡峭（$\mathrm{d}\phi/\mathrm{d}\omega = -2Q/\omega_0$），阻抗选频极强，因此**高 $Q$ 振荡器更难被拉偏**，锁定带更窄。
3. **稳态相位差 $\theta_{\text{ss}}$**：当 $\omega_{\text{inj}} = \omega_0$ 时 $\theta_{\text{ss}} = 0$，注入电流与振荡电压**严格同相**（不产生频率拉偏）；当失谐量逼近 $\pm\omega_L$ 边界时，$\theta_{\text{ss}} \to \pm\pi/2$，注入电流与振荡电压趋向正交以提供最大频率拉偏能力。

**例题 6.1（注入锁定二分频器 ILFD）** 某差分 $20\text{ GHz}$ LC 振荡器电感 $L = 200\text{ pH}$、有载品质因数 $Q = 8$，谐振腔基波电流 $I_{\text{osc}} = 2.5\text{ mA}$。将 $40\text{ GHz}$ 时钟经尾管混频注入，在腔体节点产生等效基频注入电流 $I_{\text{inj}} = 250\ \mu\text{A}$。求：(a) 单边锁定带宽 $f_L$；(b) 若输入时钟漂移导致二分频目标落在 $20.08\text{ GHz}$，求稳态相位差 $\theta_{\text{ss}}$。

**解：**
- (a) $f_L = \frac{20\times 10^9}{2\times 8}\times\frac{250\times 10^{-6}}{2.5\times 10^{-3}} = \mathbf{125\text{ MHz}}$，双边锁定范围覆盖 $19.875 \sim 20.125\text{ GHz}$。
- (b) 失谐量 $f_0 - f_{\text{inj}} = 20.00 - 20.08 = -80\text{ MHz}$，满足 $|-80| < 125\text{ MHz}$ 故仍处于锁定区。代入：
  $$\sin\theta_{\text{ss}} = \frac{-80}{125} = -0.64 \implies \theta_{\text{ss}} \approx \mathbf{-39.8^\circ\ (\text{或 }-0.694\text{ rad})}$$

**工程点评：** ILFD 无需传统 D 触发器的高速开关功耗即可在毫米波频段高效分频，但频偏失谐会直接映射为静态相位差 $\theta_{\text{ss}}$（幅度 $39.8^\circ$）；在多相时钟分配网络中，这种随 PVT 变化的相位漂移会演变为通道间偏斜（Skew），通常需配合注入频率校准。

<!-- @node: pll.modeling-verification -->
## 6.3 建模与验证

### 6.3.1 跨层次行为级建模

对于一颗 $5\text{ GHz}$ 输出、$f_{\text{ref}} = 50\text{ MHz}$、环路带宽 $1\text{ MHz}$ 的 CP-PLL，载波周期仅 $200\text{ ps}$，而环路锁定建立时间长达约 $5\ \mu\text{s}$。若全程跑晶体管级 SPICE 瞬态仿真，步长取 $5\text{ ps}$ 就需要百万级时间步，计算开销极不现实。因此工程界依赖分层建模：
- **相位域线性模型**：在锁定附近把各模块抽象为线性传递函数（PFD/CP 增益 $I_{\text{CP}}/(2\pi)$，VCO 为 $K_{\text{VCO}}/s$），用 Python 或 MATLAB 在秒级验证带宽、相位裕度与闭环噪声传递函数。
- **事件驱动行为模型**：用 SystemVerilog 或 Verilog-A 在时钟过零沿触发更新（`@(cross)`），VCO 核心用离散相位累加表达为：
  $$\phi[k] = \phi[k-1] + 2\pi f_{\text{VCO}}(V_{\text{ctrl}})\,\Delta t_k$$
  在保证仿真速度比 SPICE 快 $3 \sim 4$ 个数量级的同时，完整保留了电荷泵失配、复位脉冲死区、分频器延迟与 $\Sigma\Delta$ 序列等非线性动态（三级建模金字塔分工对照见图 20）。

@FIG20

### 6.3.2 相位噪声仿真方法

自激振荡器不存在常规直流小信号工作点，不能直接运行 AC 噪声分析。标准做法是对单模块使用**周期稳态分析（PSS）加周期噪声分析（PNOISE）**，自动捕获大信号开关下的周期时变（Cyclostationary）噪声注入效率（即 ISF 权重）。

对于包含多级分频的闭环整机，通常采用**分块提取 + 闭环叠加法**：分别提取 VCO 相位噪声、参考源噪声、分频器附加噪声以及电荷泵的**单边电流**噪声功率谱密度 $S_{i,\text{CP}}(f)$（单位 $\text{A}^2/\text{Hz}$，如 MOS 热噪声 $4 k T \gamma g_m$），再通过归一化闭环传递函数叠加（注意参考与电荷泵均乘以 $N^2 |H_{\text{LP,u}}|^2$，与第三章 3.5 节完全一致）：

$$\mathcal{L}_{\text{out}}(f) = \mathcal{L}_{\text{VCO}}(f)\cdot\left|H_{\text{HP}}(f)\right|^2 + N^2\left[\mathcal{L}_{\text{ref}}(f) + \frac{1}{2}S_{i,\text{CP}}(f)\left(\frac{2\pi}{I_{\text{CP}}}\right)^2\right]\cdot\left|H_{\text{LP,u}}(f)\right|^2$$

### 6.3.3 测量陷阱

流片回来后在信号源分析仪（SSA）或频谱仪上做测试时，三条最常见的陷阱如下：
- **陷阱 1：频谱仪直接测近端相噪**：频谱仪读取的是 AM 与 FM 噪声之和，幅度波动会严重污染近端读数；精准测量须借助具备双通道互相关（Cross-Correlation）解调的 SSA 来压低仪器本底噪声。
- **陷阱 2：输出驱动级的 AM-to-PM 转换**：若测试板供电去耦谐振在输出缓冲器上诱发幅度纹波，缓冲链动态阈值偏移会将其转换为额外相位噪声，让人误以为是 PLL 核心劣化。
- **陷阱 3：混频器输入过载制造假杂散**：强时钟信号未经适当衰减直接进入仪表混频器时，仪器内部的三阶互调失真（IM3）会在载波附近激起虚假杂散。快速鉴别法是在仪表输入端串联一只 $6 \sim 10\text{ dB}$ 外部衰减器：真实杂散随载波 **$1:1$ 同比例下降**，而仪表过载产生的 IM3 假杂散会以 **$3:1$ 的陡峭幅度骤降**。

<!-- @node: pll.frontier-clocking -->
## 6.4 前沿时钟综合架构

理解了经典 CP-PLL、小数分频与 ADPLL 的天花板后，便能一眼看懂近十余年顶会（ISSCC/JSSC 等）前沿架构都在攻击哪一项瓶颈：
- **Sub-Sampling PLL (SSPLL)**：直接用高压摆率参考边沿去采样 VCO 高频正弦波的过零点，把鉴相增益放大数个数量级并从相位路径上拿掉分频器，从而**根除 PFD/CP 噪声的 $N^2$ 倍放大**。代价是鉴相捕获范围极窄（仅约半个高频周期），必须并联一路辅助 FLL（锁频环）负责上电拉锁。
- **砰砰 PLL（Bang-Bang PLL, BBPLL）**：用一位判决触发器替代高功耗多比特 TDC，面积与功耗极低，但呈现强非线性——工程上往往依赖自动增益控制与数字校准维持稳健锁定。
- **注入锁定倍频器（ILCM）与毫米波综合**：借助周期脉冲直接注入 LC-VCO 形成等效超宽带抑制，大幅压低带内抖动，成为 5G/6G 毫米波与超高速 SerDes 时钟的热门方案；同时引入**抖动-功耗综合优值**横向对标不同方案（注意必须标注积分带宽，且严格区分仿真数据与硅测结果）：
  $$\text{FoM}_{\text{jitter}} = 10\log_{10}\left[\left(\frac{\sigma_t}{1\text{ s}}\right)^2 \left(\frac{P_{\text{diss}}}{1\text{ mW}}\right)\right] \quad (\text{dB，越负越优})$$

在公开的千余条硅测 PLL 调研统计中，前沿超低抖动架构的 $\text{FoM}_{\text{jitter}}$ 已推进至 $-250\text{ dB}$ 以下（视积分带与架构而异）。读者走完本卷六章后，便已具备读懂这些前沿文献、拆解模块噪声预算与评估架构折中的核心工具箱。

## 6.5 练习

**6.1（直觉：为什么不单靠变容管调频）** 为什么宽带射频 VCO 普遍采用“开关电容阵列粗调 + 小变容管细调”，而不是用一颗大变容管一次调完整个频段？

**6.2（直觉：Adler 稳态相位）** 在注入锁定中，当注入频率恰好等于振荡器自由频率时，注入电流与振荡电压是什么相位关系？为什么偏离中心频率越远，相位差越接近 $\pm 90^\circ$？

**6.3（直觉：SSPLL 的取舍）** SSPLL 为什么能大幅降低带内相位噪声，同时为什么必须额外配一条辅助 FLL（锁频环）？

**6.4（数值计算：$K_{\text{VCO}}$ 三次方规律）** 一颗采用同一组变容管的宽带 LC-VCO 在 $4\text{ GHz}$ 与 $6\text{ GHz}$ 两档频段切换。假设 $\frac{\mathrm{d}C_{\text{var}}}{\mathrm{d}V_{\text{ctrl}}}$ 近似不变，理论计算高频档 $K_{\text{VCO}}$ 相对于低频档增大了多少倍？

**6.5（数值计算：毫米波 ILFD 锁定带）** 某 $28\text{ GHz}$ 注入锁定振荡器的有载品质因数 $Q = 10$，等效注入比 $I_{\text{inj}}/I_{\text{osc}} = 0.08$。求单边锁定范围 $f_L$，以及失谐 $+60\text{ MHz}$ 时的稳态相位差幅度。

**6.6（数值计算：抖动-功耗优值与测量排障）** 某 PLL 仿真估算在 $12\text{ kHz} \sim 20\text{ MHz}$ 积分带内均方根抖动 $\sigma_t = 150\text{ fs}$，总功耗 $P_{\text{diss}} = 8\text{ mW}$，求其 $\text{FoM}_{\text{jitter}}$。另外，实验室测试时在载波旁发现一根 $-45\text{ dBc}$ 杂散，接入 $10\text{ dB}$ 外部衰减器后杂散电平相对载波骤降了 $20\text{ dB}$——这是芯片真实杂散还是仪器假象？

### 答案要点

6.1 大变容管单段覆盖宽范围会导致 $K_{\text{VCO}}$ 极高（剧烈放大控制节点噪声与纹波）且曲线严重非线性（破坏环路带宽与相位裕度）；拆分粗/细调可把局域 $K_{\text{VCO}}$ 降一个数量级以上。

6.2 中心频率重合时 $\theta_{\text{ss}} = 0$，注入电流与振荡电压同相（仅微调幅度）；失谐增大时需要更大的正交电抗电流分量把瞬时频率拉过去，因此 $\sin\theta_{\text{ss}}$ 增大，极限处趋近 $\pm 90^\circ$。

6.3 SSPLL 移除了相位检测路径中的分频器并利用高压摆率直接采样获得极高鉴相增益，从而避免 PFD/CP 噪声被放大 $N^2$ 倍；但鉴相线性窗口仅覆盖约半个 VCO 周期，易锁到错误的 $N$ 倍谐波上，需 FLL 先将频率拉近目标。

6.4 由 $K_{\text{VCO}} \propto \omega_0^3$ 得增大倍数为 $(6/4)^3 = 3.375$ 倍。

6.5 $f_L = \frac{28\times 10^9}{2\times 10}\times 0.08 = 112.0\text{ MHz}$；$|\theta_{\text{ss}}| = \arcsin(60/112) \approx 32.4^\circ$。

6.6 $\text{FoM}_{\text{jitter}} = 10\log_{10}\left[(150\times 10^{-15})^2 \times 8\right] \approx -247.5\text{ dB}$（注：该数为仿真估算示例，非硅测数据）。接入 $10\text{ dB}$ 衰减器后杂散相对载波再降 $20\text{ dB}$（绝对功率降 $30\text{ dB}$），符合三阶互调 $3:1$ 衰减规律，因此属于测量仪表前端混频器过载产生的**假杂散**。
