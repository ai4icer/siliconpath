# JIT prerequisite micro-nodes for PLL

The traditional path front-loads whole courses (calculus, physics,
analog circuits, integrated-circuit design, signals & systems) before
a learner touches a PLL. SiliconPath instead slices prerequisites
into **micro-nodes**: 3–8 minutes, one primitive, one checkpoint
question, popped up just-in-time when a target node needs them.

**53 micro-nodes, 273 minutes total** if taken end to end — and
diagnostic placement lets learners skip what they already know.
Every micro-node serves at least one of the 18 PLL concept nodes;
every PLL node is covered.

Format per row: id | title (中文 / English) | minutes | serves | checkpoint

## A. Math & signals （高数 / 信号与系统切片） — 19 nodes, 93 min

| id | title | min | serves | checkpoint |
|---|---|---|---|---|
| foundations.phase-frequency-integral | 瞬时相位与频率积分 / Instantaneous Phase and Frequency | 4 | pll.landscape, pll.what-is-a-pll, pll.tdc-fundamentals | VCO 频率偏移与控制电压成正比时，写出相位增量与控制电压的积分关系 |
| foundations.phasor-rotation | 复相量与旋转算子 / Complex Phasors and Rotation | 4 | pll.what-is-a-pll, pll.injection-locking, pll.modeling-verification | 乘以 j 在相平面上对应多少度旋转，对小角相位意味着什么 |
| foundations.db-voltage-power | 电压与功率分贝换算 / Decibels for Voltage and Power | 3 | pll.phase-noise-and-jitter, pll.vco-phase-noise, pll.reference-spurs, adc.snr-enob-metrics, analog.single-stage-amplifiers, analog.noise-in-analog, rf.landscape, rf.noise-figure-friis, rf.linearity-hd-iip3 | 杂散低载波 60 dBc 对应电压比多少，为何系数是 10 与 20 |
| foundations.dbc-hz-psd | 相噪功率谱密度单位 / Phase Noise Density in dBc/Hz | 5 | pll.phase-noise-and-jitter, pll.vco-phase-noise, pll.loop-bandwidth-tradeoff, rf.lo-phase-noise-mixing | -100 dBc/Hz 的物理含义，100 kHz 平坦积分的均方相位量级 |
| foundations.fourier-spectrum-tones | Fourier 频谱与调制 Spur / Fourier Spectrum and Modulation Tones | 5 | pll.reference-spurs, pll.fractional-n-sigma-delta, pll.phase-noise-and-jitter, adc.snr-enob-metrics, adc.modeling-verification, rf.mixers-downconversion, rf.linearity-hd-iip3 | 微弱正弦相位调制在频谱上产生哪些分量，幅度与调制指数关系 |
| foundations.laplace-poles-zeros | Laplace 极零点（Poles & Zeros） / Laplace Poles, Zeros, Time Response | 6 | pll.loop-dynamics-stability, pll.cp-pll-architecture, pll.digital-loop-filter, analog.feedback-stability, analog.ota-and-opamp | 原点极点+有限零点的二阶系统，零点如何改变超调与相位裕度 |
| foundations.transfer-function-blocks | 框图代数与闭环传递函数 / Block Diagram Algebra | 5 | pll.loop-dynamics-stability, pll.cp-pll-architecture, pll.loop-bandwidth-tradeoff, analog.feedback-stability | 前向 G(s)、反馈 1/N 的负反馈闭环传递函数与低频比值 |
| foundations.negative-feedback-loop | 负反馈环路与开环增益 / Negative Feedback and Loop Gain | 5 | pll.loop-dynamics-stability, pll.what-is-a-pll, pll.loop-bandwidth-tradeoff, adc.sigma-delta-architecture, analog.feedback-stability, analog.ldo-regulator | 开环增益远大于 1 且相位接近 -180° 时闭环出现什么现象 |
| foundations.bode-magnitude-phase | Bode 图与 Phase Margin / Bode Plots and Phase Margin | 6 | pll.loop-dynamics-stability, pll.cp-pll-architecture, pll.loop-bandwidth-tradeoff, analog.feedback-stability, analog.ldo-regulator | 写出相位裕度定义式，穿越频率相位接近 -180° 的风险 |
| foundations.noise-psd-filtering | 噪声功率谱通过线性系统 / Linear Filtering of Noise PSD | 5 | pll.vco-phase-noise, pll.loop-bandwidth-tradeoff, pll.phase-noise-and-jitter, adc.sigma-delta-architecture, analog.noise-in-analog, rf.noise-figure-friis, rf.lo-phase-noise-mixing | 输入 PSD 经 H(f) 后的输出 PSD 表达式，低通与高通作用 |
| foundations.variance-psd-integral | 功率谱积分求方差 / Variance via PSD Integration | 6 | pll.phase-noise-and-jitter, pll.vco-phase-noise, pll.loop-bandwidth-tradeoff, adc.snr-enob-metrics | 分段常数相噪谱的均方抖动积分式，积分上下限如何选 |
| foundations.sampling-aliasing-fold | Nyquist 采样与 Aliasing 折叠 / Sampling and Aliasing | 5 | pll.fractional-n-sigma-delta, pll.tdc-fundamentals, pll.digital-loop-filter, adc.sampling-quantization, adc.sigma-delta-architecture | 采样率 f_s 时 f_s+f_alias 信号折叠到哪个基带位置 |
| foundations.quantization-noise-floor | 均匀量化误差与噪声基底 / Uniform Quantization Noise | 5 | pll.tdc-fundamentals, pll.fractional-n-sigma-delta, pll.adpll-architecture, adc.sampling-quantization, adc.snr-enob-metrics | 量化步长 delta、误差均匀分布时的方差与白噪声近似条件 |
| foundations.noise-shaping-intuition | 一阶 Noise Shaping 直觉 / First-Order Noise Shaping | 6 | pll.fractional-n-sigma-delta, pll.digital-loop-filter, pll.adpll-architecture, adc.sigma-delta-architecture, adc.hybrid-architectures | (1-z^-1) 差分的幅度响应规律，为何低频噪声被抑制 |
| foundations.z-transform-delay-intuition | Z 变换延迟与单位圆 / Z-Transform Delay Intuition | 5 | pll.digital-loop-filter, pll.adpll-architecture, pll.tdc-fundamentals, adc.sigma-delta-architecture, adc.hybrid-architectures | z^-1 的时域操作，单位圆内极点与稳定性的对应 |
| foundations.small-signal-linearization | 小信号线性化 / Small-Signal Taylor Linearization | 5 | pll.cp-pll-architecture, pll.dco-design, pll.tdc-fundamentals, analog.mos-physics-biasing, analog.single-stage-amplifiers, rf.linearity-hd-iip3 | y=f(x) 在工作点一阶展开的小信号增益，大信号失真来源 |
| foundations.phase-detector-characteristic | 鉴相特性与线性区 / Phase Detector Characteristic | 4 | pll.divider-and-pfd, pll.what-is-a-pll, pll.injection-locking | 正弦与线性鉴相曲线周期斜率对比，超出线性区的环路行为 |
| foundations.stochastic-averaging-spur | 周期调制与离散杂散 / Periodic Averaging and Spurs | 4 | pll.reference-spurs, pll.fractional-n-sigma-delta, pll.background-calibration, adc.interleaving | 周期性相位误差在频谱上是连续底噪还是离散杂散 |
| foundations.prediction-before-simulation-ai | 先预期、后仿真与 AI / Predict Before You Simulate or Ask AI | 5 | pll.modeling-verification, analog.ota-and-opamp, adc.modeling-verification | 手算 GBW 约 160 MHz 而仿真报 1.6 MHz，差 100 倍先查什么 |

## B. Circuits & analog （模电 / 模集切片） — 18 nodes, 92 min

| id | title | min | serves | checkpoint |
|---|---|---|---|---|
| foundations.kcl-kvl-node-loop | 基尔霍夫定律与节点方程 / KCL and KVL | 4 | pll.cp-pll-architecture, pll.loop-dynamics-stability, analog.single-stage-amplifiers, analog.current-mirrors | 含电阻与电流源的节点方程并求节点电压 |
| foundations.rc-transient-response | RC 阶跃响应与建立时间 / RC Step Transient | 5 | pll.loop-dynamics-stability, pll.cp-pll-architecture, analog.feedback-stability, digital.cmos-inverter-delay, digital.interconnect-rc-crosstalk | 给定 R、C，输出误差小于 1% 的建立时间 |
| foundations.capacitor-impedance-pole | 电容阻抗与单极点 / Capacitor Impedance and Pole | 4 | pll.loop-dynamics-stability, pll.loop-bandwidth-tradeoff, adc.sample-and-hold, analog.feedback-stability, analog.ldo-regulator | 电阻与滤波电容的低通极点频率与高频衰减斜率 |
| foundations.thevenin-equivalent | Thevenin 戴维南等效 / Thevenin Equivalent | 4 | pll.cp-pll-architecture, pll.reference-spurs, analog.single-stage-amplifiers, rf.impedance-matching-smith | 含源支路化简为戴维南电压与内阻，接负载压降 |
| foundations.ideal-opamp-integrator | 理想运放积分器 / Ideal Op-Amp Integrator | 5 | pll.cp-pll-architecture, pll.digital-loop-filter, analog.ota-and-opamp | 积分器输入输出关系，给定频率的增益与相位 |
| foundations.mos-small-signal-gm-ro | MOS 小信号 gm 与 ro / MOS Small-Signal gm and ro | 6 | pll.vco-phase-noise, pll.dco-design, adc.comparator-design, adc.pipeline-architecture, analog.mos-physics-biasing, analog.single-stage-amplifiers, analog.gmid-methodology, rf.lna-design | 由偏置与沟长调制算 gm、ro 与本征增益 |
| foundations.current-mirror-matching | Current Mirror 与 Mismatch / Current Mirror and Mismatch | 5 | pll.cp-pll-architecture, pll.reference-spurs, adc.dac-and-reference, analog.current-mirrors, analog.layout-matching-pvt | 电荷泵电流镜上下电流不匹配的两种主要非理想因素 |
| foundations.differential-pair-gain | 差分对增益与 CMRR / Differential Pair Gain | 6 | pll.divider-and-pfd, pll.tdc-fundamentals, adc.comparator-design, analog.differential-pairs, analog.ota-and-opamp, rf.mixers-downconversion | 差分对差模增益与共模增益变化趋势 |
| foundations.cascode-output-resistance | Cascode 输出阻抗倍增 / Cascode Output Resistance | 5 | pll.cp-pll-architecture, pll.dco-design, adc.pipeline-architecture, analog.single-stage-amplifiers, analog.current-mirrors, rf.lna-design | 共源共栅输出电阻提升倍数与最小漏源电压要求 |
| foundations.comparator-regeneration | Comparator 正反馈 Regeneration / Comparator Regeneration | 5 | pll.tdc-fundamentals, pll.adpll-architecture, adc.comparator-design, adc.flash-architecture | 输入过驱动增大时判决延迟如何变，对定时精度的影响 |
| foundations.switch-charge-injection | 开关 Charge Injection 与 Clock Feedthrough / Switch Charge Injection | 6 | pll.cp-pll-architecture, pll.reference-spurs, adc.sample-and-hold | 开关沟道电荷与采样电容估算关断电压阶跃误差 |
| foundations.capacitor-array-dac | CDAC 电容阵列权重 / Capacitor Array DAC | 6 | pll.dco-design, pll.background-calibration, adc.sar-architecture, adc.dac-and-reference | 二进制电容阵列满量程步进及失配敏感位 |
| foundations.thermal-noise-ktc | 热噪声与 kT/C 采样噪声 / Thermal Noise and kT/C | 5 | pll.phase-noise-and-jitter, pll.vco-phase-noise, adc.sample-and-hold, adc.low-power-iot, analog.noise-in-analog, rf.noise-figure-friis, rf.lna-design | 给定采样电容的均方根采样噪声，增大电容的作用 |
| foundations.flicker-noise-corner | 1/f Flicker Noise 与 Corner 频率 / f Flicker Noise 与 Corner 频率 / f 转折 / Flicker Noise Corner | 5 | pll.vco-phase-noise, pll.phase-noise-and-jitter, adc.low-power-iot, analog.noise-in-analog, rf.transceiver-architectures | 1/f 转折频率计算及对近端相噪的影响 |
| foundations.lc-tank-resonance-q | LC 谐振与品质因数 / LC Tank Resonance and Q | 5 | pll.vco-phase-noise, pll.dco-design, rf.passive-rlc-onchip, rf.lna-design, rf.power-amplifiers | 由 L、C 与并联损耗求谐振频率与 Q |
| foundations.oscillation-barkhausen-startup | 振荡起振条件 / Oscillation Startup | 6 | pll.injection-locking, pll.vco-phase-noise, rf.lo-phase-noise-mixing | 起振环路增益与相位条件，起振后幅值如何稳态 |
| foundations.ring-oscillator-delay | Ring Oscillator 环振延迟 / Ring Oscillator Delay | 5 | pll.tdc-fundamentals, pll.dco-design | 反相器级数与单级延迟算自由振荡频率 |
| foundations.varactor-tuning-cv | Varactor 变容管 C-V 调谐 / Varactor Tuning | 5 | pll.dco-design, pll.vco-phase-noise, rf.passive-rlc-onchip | 控制电压如何改变电容与调谐灵敏度，大信号非线性风险 |

## C. Devices & digital （大物 / 数字电路切片） — 16 nodes, 88 min

| id | title | min | serves | checkpoint |
|---|---|---|---|---|
| foundations.charge-current-voltage-energy | 电荷·电流·电压·能量 / Charge, Current, Voltage, Energy | 4 | pll.what-is-a-pll, pll.cp-pll-architecture | 10 uA 对 1 pF 充电 1 ns，电压变化多少 |
| foundations.pn-junction | PN 结基础 / PN Junction Basics | 5 | pll.vco-phase-noise, pll.dco-design, analog.bandgap-reference | 反偏电压增大时结电容如何变，为何可压控调谐 |
| foundations.mos-threshold-capacitance | MOS 阈值与电容 / MOS Threshold and Capacitance | 6 | pll.dco-design, pll.vco-phase-noise, analog.mos-physics-biasing, analog.gmid-methodology | 栅压 0 到 VDD 时 NMOS 栅电容随工作区如何变 |
| foundations.flip-flops | Flip-Flop (DFF) 触发器 / Flip-Flops | 5 | pll.divider-and-pfd, pll.adpll-architecture, digital.static-timing-analysis | D 触发器上升沿做什么，PFD 为何需要它记相位先后 |
| foundations.counter-divider | 计数器与分频器 / Counters and Dividers | 6 | pll.divider-and-pfd, pll.fractional-n-sigma-delta, adc.interleaving | 4 级 T 触发器异步计数器输出是输入的几分之一 |
| foundations.finite-state-machine | FSM 有限状态机 / Finite State Machines | 5 | pll.background-calibration, pll.adpll-architecture, adc.sar-architecture, digital.landscape, digital.rtl-to-gds-flow | 「等待→测量→调整→锁定」状态转移图与触发信号 |
| foundations.fixed-point-arithmetic | 定点数运算 / Fixed-Point Arithmetic | 6 | pll.digital-loop-filter, pll.adpll-architecture, adc.modeling-verification, adc.calibration-dnl-inl, digital.ams-soc-verification | Q1.14 格式表示 -0.25 的十六进制编码 |
| foundations.adc-dac-basics | ADC/DAC 基础 / ADC/DAC Basics | 6 | pll.tdc-fundamentals, pll.dco-design, adc.what-is-an-adc, adc.dac-and-reference | 8 位 DAC 满量程 1 V 的 LSB，如何限制 DCO 分辨率 |
| foundations.setup-hold-time | Setup Time 与 Hold Time / Setup and Hold Time | 5 | pll.tdc-fundamentals, pll.adpll-architecture, adc.high-speed-gsps, digital.static-timing-analysis, digital.serdes-equalization | 建立 50 ps、保持 20 ps 时数据相对时钟的合法窗口 |
| foundations.metastability | Metastability 亚稳态 / Metastability | 6 | pll.tdc-fundamentals, pll.divider-and-pfd, adc.comparator-design, digital.clock-tree-cdc | 异步信号进同步触发器为何有亚稳态风险，如何用同步器降低 |
| foundations.clock-skew | Clock Skew 时钟偏斜 / Clock Skew | 5 | pll.adpll-architecture, pll.digital-loop-filter, adc.interleaving, adc.high-speed-gsps, digital.static-timing-analysis, digital.clock-tree-cdc, digital.cdr-link-clocking | 80 ps 偏斜对 2 GHz 同步系统意味着什么风险 |
| foundations.supply-noise-coupling | 电源噪声耦合 / Supply Noise Coupling | 6 | pll.vco-phase-noise, pll.reference-spurs, pll.frontier-clocking, adc.dac-and-reference, adc.high-speed-gsps, analog.ldo-regulator, rf.link-budget-system, digital.power-integrity-ir-drop | 电源纹波经 PSRR 与 K_vco 如何变成相位干扰 |
| foundations.pvt-variation | PVT 波动（Process/Voltage/Temp） / Voltage/Temp） / PVT Variation | 6 | pll.background-calibration, pll.dco-design, adc.calibration-dnl-inl, adc.frontier-converters, analog.layout-matching-pvt, rf.frontier-mmwave, digital.rtl-to-gds-flow | 同一 DCO 在 SS/125C 与 FF/-40C 频率为何差 ±30%，靠什么校正 |
| foundations.device-mismatch | Pelgrom 器件 Mismatch / Device Mismatch | 6 | pll.cp-pll-architecture, pll.dco-design, adc.calibration-dnl-inl, adc.dac-and-reference, analog.current-mirrors, analog.layout-matching-pvt, rf.transceiver-architectures, digital.memory-sram-basics | 电荷泵上下电流失配 5% 在控制线上产生什么纹波 |
| foundations.temperature-coefficient | 温度系数 / Temperature Coefficients | 5 | pll.vco-phase-noise, pll.background-calibration, adc.dac-and-reference, analog.bandgap-reference | 正温漂电阻与负温漂迁移率在偏置中如何互补 |
| foundations.layout-parasitics-intuition | Layout 寄生 RC 直觉 / Layout Parasitics | 6 | pll.dco-design, pll.vco-phase-noise, pll.modeling-verification, adc.high-speed-gsps, analog.layout-matching-pvt, rf.passive-rlc-onchip, rf.lna-design, digital.interconnect-rc-crosstalk, digital.high-speed-io-channels | 1 mm 金属走线寄生电容量级，为何拉低 LC-VCO 频率 |

## Rules

- A micro-node is written only when a PLL node actually needs it
  (just-in-time), in the same schema as concept nodes, under
  `content/foundations/`.
- Diagnostic first: 2–3 questions per micro-node cluster; pass and
  the slice is skipped, fail later in a composite checkpoint and it
  reactivates automatically.
- Minutes are a budget, not a promise: if a slice cannot be taught
  and checked inside 8 minutes, split it.
