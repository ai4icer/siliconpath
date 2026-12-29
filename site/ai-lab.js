// SiliconPath AI Collaboration & Fault-Audit Lab (implements docs/GROK-UNIVERSITY-LESSONS.md P0 & P1)
// Two-axis rule: Domain Mastery (72 nodes) and AI Collaboration Audit (5 planted-fault checks)
// are tracked and verified independently — zero self-reporting, zero identity labels.
(function () {
  "use strict";

  const MATURITY_LEVELS = [
    {
      level: "L1",
      name_zh: "L1 · Assisting（苏格拉底答疑）",
      name_en: "L1 · Assisting (Concept Q&A)",
      when_zh: "初学概念（Stage 0–1），先建立物理直觉，不让 AI 直接替你做完题。",
      when_en: "Stage 0–1 fundamentals: build physical intuition first without outsourcing the answer.",
      prompt_zh: "“在 2.4 GHz 整数分频 PLL（f_ref = 40 MHz, N = 60）里，为什么把环路带宽 f_BW 开到无限大反而会让总抖动恶化？先别给公式，用高低通分工讲清楚。”",
      prompt_en: "\"In a 2.4 GHz integer-N PLL (f_ref = 40 MHz, N = 60), why does widening loop bandwidth f_BW indefinitely make total RMS jitter worse? Explain via low-pass vs high-pass filtering first.\"",
      ai_out_zh: "带内（< f_BW）跟踪参考与 PFD 噪底并被分频比放大 N² 倍（低通）；带外（> f_BW）保留自由振荡 VCO 相噪（高通）。带宽开太宽会把放大的参考/PFD 噪底一路放进高频积分带。",
      ai_out_en: "In-band (< f_BW) passes reference/PFD noise multiplied by N² (low-pass); out-of-band (> f_BW) passes free-running VCO noise (high-pass). Excessively wide f_BW integrates amplified reference/PFD floor across tens of MHz.",
      gate_zh: "独立完成《Phase Noise 与 Jitter》过关判分题（不看 AI 提示独立答对）。",
      gate_en: "Pass the 'Phase Noise and Jitter' graded checkpoint quiz independently.",
    },
    {
      level: "L2",
      name_zh: "L2 · Tasking（单点预算与复算）",
      name_en: "L2 · Tasking (Single Budget + Recheck)",
      when_zh: "已懂单模块公式（Stage 10），让 AI 算一个参数点，你用极限与单位复算。",
      when_en: "Stage 10+: ask AI to compute one design point while you verify units, assumptions, and scaling.",
      prompt_zh: "“已知 L_in,eq = −150 dBc/Hz, N = 60 (20logN = 35.56 dB), VCO @ 1 MHz = −120 dBc/Hz (−20 dB/dec)。求两条噪声曲线交点带宽 f_BW,opt 与 10 kHz–20 MHz 砖墙积分 RMS 抖动，必须列出假设与积分带。”",
      prompt_en: "\"Given L_in,eq = −150 dBc/Hz, N = 60 (20logN = 35.56 dB), VCO @ 1 MHz = −120 dBc/Hz (−20 dB/dec), compute optimal crossover f_BW,opt and 10 kHz–20 MHz brick-wall RMS jitter. State every assumption.\"",
      ai_out_zh: "带内折算噪底 −150 + 35.56 = −114.44 dBc/Hz；令 −120 − 20log(f/1MHz) = −114.44 得 f_BW,opt ≈ 527 kHz；双边积分 2∫ L(f)df 在 10 kHz–20 MHz 下 σ_t ≈ 199 fs。",
      ai_out_en: "In-band floor = −150 + 35.56 = −114.44 dBc/Hz; equating −120 − 20log(f/1MHz) = −114.44 yields f_BW,opt ≈ 527 kHz; double-sided 2∫ L(f)df over 10 kHz–20 MHz gives σ_t ≈ 199 fs.",
      gate_zh: "变参复算证据：把 N 改为 120 或打开《相位噪声带宽分工》仿真器核对谷底位置与量级一致。",
      gate_en: "Parameter-perturbation check: change N to 120 or verify against the live Phase-Noise Bandwidth simulator.",
    },
    {
      level: "L3",
      name_zh: "L3 · Directing（给规格并抓 AI 硬伤）",
      name_en: "L3 · Directing (Spec-Driven Review & Fault Catching)",
      when_zh: "模块设计期（Stage 10–50）：多轮指挥 AI 出环路滤波器参数，并抓出单位/3 dB/稳定性硬伤。",
      when_en: "Stage 10–50 block sizing: direct AI with a concrete spec table and catch unit/3-dB/stability bugs.",
      prompt_zh: "“按 f_c = 500 kHz, PM ≥ 60°, I_CP = 150 μA, K_VCO = 2π×200 MHz/V, N = 60 设计二型三阶无源 RC 环路滤波器（R₁, C₁, C₂），校验 f_c / f_ref 比值与 K_VCO 弧度单位。”",
      prompt_en: "\"Size a Type-II 3rd-order passive loop filter (R₁, C₁, C₂) for f_c = 500 kHz, PM ≥ 60°, I_CP = 150 μA, K_VCO = 2π×200 MHz/V, N = 60. Explicitly check f_c/f_ref and rad/(s·V) units.\"",
      ai_out_zh: "暴露全部中间量：K_VCO = 1.257×10⁹ rad/(s·V)，R₁ = 2π·f_c·N / (I_CP·K_VCO) ≈ 1.00 kΩ；零极点比 b ≈ 14 给出 PM ≈ 61°，f_c/f_ref = 1/80 远小于 1/10 离散稳定边界。",
      ai_out_en: "Intermediate values exposed: K_VCO = 1.257×10⁹ rad/(s·V), R₁ = 2π·f_c·N / (I_CP·K_VCO) ≈ 1.00 kΩ; capacitor ratio b ≈ 14 yields PM ≈ 61°, and f_c/f_ref = 1/80 << 1/10 Gardner limit.",
      gate_zh: "规格-产物-审查三元组：能抓出下方「对抗纠错题库」中的植入公式/单位硬伤（≥1 处）。",
      gate_en: "Spec-artifact-audit triad: catch planted unit/3-dB/pole faults in the graded AI Fault-Audit challenges below.",
    },
    {
      level: "L4",
      name_zh: "L4 · Delegating（先立验收门禁再异步交办）",
      name_en: "L4 · Delegating (Acceptance Gate First, Async Execution)",
      when_zh: "子系统建模期（Stage 50+）：先写机器可跑的测试断言，再让 AI 异步生成行为级模型。",
      when_en: "Stage 50+ behavioral modeling: write executable acceptance assertions BEFORE delegating model generation.",
      prompt_zh: "“验收门禁已写好：① 40 MHz 频跳 ±2% 锁定时间 < 5 μs；② 峰值相差 < 90° 无周跳；③ 10 kHz–20 MHz 积分抖动 < 250 fs。请实现 Verilog-A / JS 行为模型并跑通全部断言。”",
      prompt_en: "\"Acceptance test is locked: (1) 40 MHz step ±2% lock < 5 μs; (2) peak |φ_e| < 90° (no cycle slip); (3) 10 kHz–20 MHz jitter < 250 fs. Implement the behavioral model and pass the test suite.\"",
      ai_out_zh: "返回行为模型代码 + 测试运行日志 + 假设边界说明（注明未含电荷泵失配杂散与 PVT 漂移）。",
      ai_out_en: "Returns behavioral model + passing test receipt + explicit assumption boundary (excluding CP mismatch spurs & PVT corners).",
      gate_zh: "验收脚本先于实现落盘，且自动化测试套件（如 test_platform.js）退出码为 0。",
      gate_en: "Acceptance assertions committed prior to execution; automated test suite exits 0.",
    },
    {
      level: "L5",
      name_zh: "L5 · Orchestrating（多模块护栏与跨界裁决）",
      name_en: "L5 · Orchestrating (Multi-Agent Guardrails & Trade-Off Arbitration)",
      when_zh: "⚠️ 仅限领域 Stage ≥ 10 且已具备 L3 纠错能力后使用——编排放大的是已有工程判断，绝不是判断力的替代品！",
      when_en: "⚠️ Unlock only after domain Stage ≥ 10 & L3 fault-audit mastery — orchestration amplifies existing engineering judgment, never replaces it!",
      prompt_zh: "“Agent A 负责 LO CP-PLL 带宽与杂散，Agent B 负责 RF 接收机倒易混频（Reciprocal Mixing）阻塞预算。共享接口：LO @ 3 MHz 相噪 ≤ −128 dBc/Hz 且参考杂散 ≤ −70 dBc。冲突时上报我裁决。”",
      prompt_en: "\"Agent A owns LO CP-PLL bandwidth/spurs; Agent B owns RF RX reciprocal-mixing blocker budget. Interface contract: LO @ 3 MHz ≤ −128 dBc/Hz and ref spur ≤ −70 dBc. Escalate conflicts for human arbitration.\"",
      ai_out_zh: "双分支暴露折中冲突：压低杂散需缩窄带宽，但窄带宽抬高 1 MHz 附近 VCO 相噪恶化 EVM——交由工程师拍板升阶滤波器或改 Fractional-N + 校准。",
      ai_out_en: "Surfaces physical conflict: narrowing f_BW suppresses reference spurs but degrades 1 MHz VCO phase noise & RX EVM — human architect arbitrates 4th-order filter vs calibrated architecture.",
      gate_zh: "接口契约 + 跨模块冲突裁决记录 + 全量回归门禁 PASS。",
      gate_en: "Explicit interface contract + conflict-arbitration log + full cross-domain validator PASS.",
    },
  ];

  const READINESS_BLOCKERS = [
    {
      id: "no-eda",
      label_zh: "电脑没装商业 EDA / SPICE 环境，怕光看不练",
      label_en: "No commercial EDA / SPICE tools installed locally",
      rx_zh: "处方：先用站内 7 个浏览器原生实时物理仿真（零安装、手机/平板离线 PWA 可跑）把一阶参数量级与波特图/眼图/相噪曲线摸透；行为级验证优先用免费 Python / Ngspice / Verilog-A 开源链。",
      rx_en: "Prescription: Start immediately with the 7 browser-native physics simulators (zero install, works offline as a PWA) to master first-order sizing & trade-offs before touching heavy EDA suites.",
      link: "#animations",
      link_zh: "打开 7 个物理仿真 →",
      link_en: "Open 7 Simulators →",
    },
    {
      id: "short-time",
      label_zh: "每周只有零碎时间（每次 15–20 分钟），怕学了忘",
      label_en: "Only 15–20 min pockets of study time per session",
      rx_zh: "处方：保持课页默认「分页精读」模式（单页只讲透一个概念），搭配 3–8 分钟侧栏微切片与 1 / 3 / 7 / 21 天自动换题间隔复习，每次过一节拿一颗真绿点。",
      rx_en: "Prescription: Stay in Paged reading mode (one focused concept per screen), use 3–8 min micro-slice drawers on demand, and rely on 1/3/7/21-day spaced review.",
      link: "#lesson/pll.what-is-a-pll",
      link_zh: "用分页模式开读第 1 课 →",
      link_en: "Start Lesson 1 (Paged) →",
    },
    {
      id: "trust-ai",
      label_zh: "用大模型问电路时，看不出它哪里跳步或编造公式",
      label_en: "Hard to spot hidden unit errors or hallucinated formulas in AI outputs",
      rx_zh: "处方：先练下方 5 道「AI 产物对抗纠错真题」——专门抓芯片设计里最高频的 5 类 AI 幻觉（2π 弧度漏乘、抖动漏积分带与 3 dB、次极点压迫 UGBW、级联 IIP3 漏增益、降频修 Hold）。",
      rx_en: "Prescription: Work through the 5 graded Planted-Fault AI Audit challenges below — targeting the 5 deadliest IC hallucinations (2π units, missing jitter band/3 dB, Miller load pole, cascade IIP3, and Hold-time myths).",
      link: "#ai-audit-section",
      link_zh: "直接练 5 道 AI 纠错题 ↓",
      link_en: "Jump to 5 AI Audit Checks ↓",
    },
    {
      id: "math-gap",
      label_zh: "高中/跨专业数理底子，看到拉普拉斯极零点与分贝就发怵",
      label_en: "Rusty on Laplace poles/zeros, Bode plots, or dB/dBm math",
      rx_zh: "处方：千万别退回去啃整本高数！直接去「学习路径」跑一轮 5 分钟微切片诊断跳级——会的永久跳过，缺的当场用物理直觉补齐。",
      rx_en: "Prescription: Do not detour into semester-long math courses! Run the 5-min Diagnostic Placement in Study Path to fill only the exact 3–8 min micro-slices you need.",
      link: "#planner",
      link_zh: "去跑微切片诊断 →",
      link_en: "Run Micro-Slice Diagnostic →",
    },
  ];

  // 5 Machine-Graded Planted-Fault AI Audit Challenges (1 per Volume, zero LLM judge, exact physics truth)
  const FAULT_CHALLENGES = [
    {
      id: "fault-analog-miller-rz",
      domain: "analog",
      vol_zh: "卷一 · 模拟基础",
      vol_en: "Vol I · Analog",
      skill_zh: "Diagnose AI Errors · 次极点与负载边界审查",
      skill_en: "Diagnose AI Errors · Non-Dominant Pole & Load Audit",
      title_zh: "题 1：AI 声称“只要 R_z = 1/g_m2 消掉零点，相位裕度就稳拿 90°”",
      title_en: "Audit 1: AI Claims \"Setting R_z = 1/g_m2 Guarantees ~90° Phase Margin\"",
      ai_snippet_zh:
        "【AI 生成的设计结论】\n" +
        "两级 Miller 运放参数：g_m1 = 1.0 mS, C_c = 2.0 pF（故 UGBW ≈ g_m1/(2π·C_c) = 79.6 MHz）。\n" +
        "驱动片外重容性负载 C_L = 40.0 pF，为省功耗取第二级跨导 g_m2 = 4.0 mS，并串联消零电阻 R_z = 1/g_m2 = 250 Ω。\n" +
        "结论：R_z 已将 RHP 零点推至无穷远，主极点单极点滚降，闭环单位增益相位裕度 PM ≈ 90°，绝对稳定！",
      ai_snippet_en:
        "[AI-Generated Design Sign-Off]\n" +
        "Two-stage Miller op-amp: g_m1 = 1.0 mS, C_c = 2.0 pF (so UGBW ≈ g_m1/(2π·C_c) = 79.6 MHz).\n" +
        "Driving heavy capacitive load C_L = 40.0 pF; to save power, set g_m2 = 4.0 mS and series nulling resistor R_z = 1/g_m2 = 250 Ω.\n" +
        "Claim: Since R_z pushes the RHP zero to infinity, the loop behaves as a clean single-pole system with PM ≈ 90° — unconditionally stable!",
      type: "numeric",
      prompt_zh: "抓出 AI 漏算的致命极点：在 $g_{m2} = 4.0\\text{ mS}$、$C_L = 40.0\\text{ pF}$ 下，输出次极点 $f_{p2} \\approx \\frac{g_{m2}}{2\\pi C_L}$ 实际落在多少 MHz？（输入数值，允许误差 ±0.8）",
      prompt_en: "Compute the pole AI ignored: with $g_{m2} = 4.0\\text{ mS}$ and $C_L = 40.0\\text{ pF}$, where does the non-dominant output pole $f_{p2} \\approx \\frac{g_{m2}}{2\\pi C_L}$ actually land (in MHz, tolerance ±0.8)?",
      answer: 15.9,
      tolerance: 0.8,
      unit: "MHz",
      explanation_zh: "漂亮！$f_{p2} \\approx \\frac{4.0\\text{ mS}}{2\\pi \\times 40\\text{ pF}} \\approx \\mathbf{15.9\\text{ MHz}}$，竟然比 $\\text{UGBW} = 79.6\\text{ MHz}$ **低了整整 5 倍**！即便 RHP 零点被 $R_z$ 消掉，$f_{p2}$ 也在交越前早就贡献了近 $-79^\\circ$ 相移，真实 $\\text{PM}$ 暴跌至 $\\approx 11^\\circ$，一上电就会剧烈振铃！",
      explanation_en: "Spot on! $f_{p2} \\approx \\frac{4.0\\text{ mS}}{2\\pi \\times 40\\text{ pF}} \\approx \\mathbf{15.9\\text{ MHz}}$ — **5× BELOW** $\\text{UGBW} = 79.6\\text{ MHz}$! Even with the RHP zero cancelled, $f_{p2}$ adds $\\approx -79^\\circ$ lag before crossover, collapsing true Phase Margin to $\\approx 11^\\circ$.",
      lessonId: "analog.feedback-stability",
      simLink: "#animations",
    },
    {
      id: "fault-pll-kvco-unit",
      domain: "pll",
      vol_zh: "卷二 · 锁相环 PLL",
      vol_en: "Vol II · PLL",
      skill_zh: "Review AI Reasoning · 2π 弧度/赫兹单位一致性审查",
      skill_en: "Review AI Reasoning · rad/(s·V) vs Hz/V Unit Audit",
      title_zh: "题 2：AI 算电荷泵锁相环带宽漏乘 2π（Hz/V 与 rad/(s·V) 混用）",
      title_en: "Audit 2: AI Mixes Hz/V and rad/(s·V) in CP-PLL Loop Bandwidth",
      ai_snippet_zh:
        "【AI 生成的脚本片段】\n" +
        "# 已知 I_CP = 150 uA, R1 = 1.0 kOhm, K_VCO = 200 MHz/V, N = 60\n" +
        "I_cp = 150e-6; R1 = 1000; K_vco = 200e6; N = 60\n" +
        "f_c = (I_cp * R1 * K_vco) / (2 * 3.14159 * N)  # AI 输出: f_c = 79.6 kHz (< f_ref/10, 杂散极低!)",
      ai_snippet_en:
        "[AI-Generated Sizing Snippet]\n" +
        "# Given I_CP = 150 uA, R1 = 1.0 kOhm, VCO sensitivity = 200 MHz/V, N = 60\n" +
        "I_cp = 150e-6; R1 = 1000; K_vco = 200e6; N = 60\n" +
        "f_c = (I_cp * R1 * K_vco) / (2 * 3.14159 * N)  # AI claims: f_c = 79.6 kHz",
      type: "numeric",
      prompt_zh: "公式 $\\omega_c \\approx \\frac{I_{\\text{CP}} R_1 K_{\\text{VCO}}}{N}$ 中 $K_{\\text{VCO}}$ 必须用 $\\text{rad/(s}\\cdot\\text{V)}$（即 $2\\pi \\times 200\\text{ MHz/V}$）。修正该单位硬伤后，该电路真实的交越频率 $f_c = \\omega_c / (2\\pi)$ 是多少 kHz？（允许误差 ±10）",
      prompt_en: "In $\\omega_c \\approx \\frac{I_{\\text{CP}} R_1 K_{\\text{VCO}}}{N}$, $K_{\\text{VCO}}$ must be in $\\text{rad/(s}\\cdot\\text{V)}$ ($2\\pi \\times 200\\text{ MHz/V}$). What is the TRUE crossover frequency $f_c = \\omega_c / (2\\pi)$ of this circuit in kHz (tolerance ±10)?",
      answer: 500,
      tolerance: 10,
      unit: "kHz",
      explanation_zh: "精准抓获！代入 $K_{\\text{VCO}} = 2\\pi K_f$ 后，分子分母的 $2\\pi$ 恰好约掉：$f_c = \\frac{I_{\\text{CP}} R_1 K_f}{N} = \\frac{150\\ \\mu\\text{A} \\times 1\\text{ k}\\Omega \\times 200\\text{ MHz/V}}{60} = \\mathbf{500\\text{ kHz}}$！AI 漏乘 $2\\pi$ 导致低估带宽 $6.28\\times$，若盲信去流片，真实环路带宽可能直逼 $f_{\\text{ref}}/10$ 稳定红线！",
      explanation_en: "Caught! Substituting $K_{\\text{VCO}} = 2\\pi K_f$ cancels $2\\pi$: $f_c = \\frac{I_{\\text{CP}} R_1 K_f}{N} = \\frac{150\\ \\mu\\text{A} \\times 1\\text{ k}\\Omega \\times 200\\text{ MHz/V}}{60} = \\mathbf{500\\text{ kHz}}$ — $6.28\\times$ wider than AI's 79.6 kHz!",
      lessonId: "pll.cp-pll-architecture",
      simLink: "#lesson/pll.what-is-a-pll",
    },
    {
      id: "fault-jitter-band-3db",
      domain: "adc",
      vol_zh: "卷三 · 高速采样时钟",
      vol_en: "Vol III · ADC Clocking",
      skill_zh: "Check Sources & Facts · 积分带宽与双边带 3 dB 因子审查",
      skill_en: "Check Sources & Facts · Integration Band & 3-dB Factor Audit",
      title_zh: "题 3：AI 给出“RMS 抖动 = 75 fs”却不报积分带且漏乘双边因子 2",
      title_en: "Audit 3: AI Reports \"RMS Jitter = 75 fs\" Without Integration Band & Drops Factor of 2",
      ai_snippet_zh:
        "【AI 生成的 ADC 采样时钟评估】\n" +
        "高速 GS/s ADC 采样时钟 f_s = 2.0 GHz，测得 1 MHz 频偏处单边带相噪 L(1 MHz) = −125 dBc/Hz。\n" +
        "AI 推导：按 σ_φ² = ∫ L(f) df 积分得 σ_t = 75 fs < 100 fs，满足 12-bit 高频输入孔径抖动预算！",
      ai_snippet_en:
        "[AI-Generated ADC Sampling-Clock Sign-Off]\n" +
        "For a 2.0 GS/s ADC clock with SSB phase noise L(1 MHz) = −125 dBc/Hz:\n" +
        "AI writes: Integrating σ_φ² = ∫ L(f) df gives RMS jitter σ_t = 75 fs < 100 fs — passes 12-bit aperture jitter sign-off!",
      type: "mcq",
      prompt_zh: "这段 AI 评估同时犯了哪两项芯片工程硬伤？",
      prompt_en: "Which TWO fundamental engineering errors invalidate this AI jitter sign-off?",
      options_zh: [
        "没有错误，只要 1 MHz 点相噪低于 −120 dBc/Hz 就一定小于 100 fs",
        "① 未声明积分带宽 [f₁, f₂] 的抖动数字毫无物理意义；② 双边相位方差应为 σ_φ² = 2∫ L(f)df，漏乘 2 导致相位方差低估 3 dB（RMS 抖动低估 √2 ≈ 1.414 倍）",
        "单边带相噪 L(f) 应该再除以 4 才能积分",
        "孔径抖动只与采样率 f_s 有关，与输入信号频率 f_in 无关"
      ],
      options_en: [
        "No error — any clock with −125 dBc/Hz @ 1 MHz is guaranteed < 100 fs",
        "(1) A jitter number without an explicit integration band [f₁, f₂] is meaningless; (2) double-sided phase variance is σ_φ² = 2∫ L(f)df, so dropping the 2 underestimates variance by 3 dB (RMS jitter by √2 ≈ 1.414×)",
        "SSB phase noise L(f) should be divided by 4 before integrating",
        "Aperture jitter SNR depends only on f_s and never on input frequency f_in"
      ],
      answer: 1,
      explanation_zh: "一针见血！**一切不带积分带宽 $[f_1, f_2]$ 的抖动数字都是耍流氓**（积分下限从 $12\\text{ kHz}$ 扩到 $100\\text{ Hz}$ 可让抖动翻几倍）；且单边带 $\\mathcal{L}(f) = S_\\phi(f)/2$，漏掉系数 $2$ 会直接少算 $3\\text{ dB}$（RMS 抖动少算 $41.4\\%$，对应高速 ADC $\\text{SNR}_{\\text{jitter}} = -20\\log_{10}(2\\pi f_{\\text{in}}\\sigma_t)$ 直接虚高 $3\\text{ dB}$）！",
      explanation_en: "Exact! Jitter without an explicit integration band $[f_1, f_2]$ is physically undefined, and $\\mathcal{L}(f) = S_\\phi(f)/2$ requires $\\sigma_\\phi^2 = 2\\int_{f_1}^{f_2}\\mathcal{L}(f)\\,df$ — dropping the 2 understates RMS jitter by $\\sqrt{2}$ and overstates ADC jitter-limited SNR by $3\\text{ dB}$!",
      lessonId: "adc.high-speed-gsps",
      simLink: "#lesson/pll.phase-noise-and-jitter",
    },
    {
      id: "fault-rf-cascade-iip3",
      domain: "rf",
      vol_zh: "卷四 · 射频前端",
      vol_en: "Vol IV · RF Front-Ends",
      skill_zh: "Form Independent Judgments · 级联非线性增益折算审查",
      skill_en: "Form Independent Judgments · Cascade IIP3 Gain-Scaling Audit",
      title_zh: "题 4：AI 漏算 LNA 高增益对后级混频器 IIP3 的 100 倍压制",
      title_en: "Audit 4: AI Ignores LNA Power Gain Crushing Downstream Mixer IIP3",
      ai_snippet_zh:
        "【AI 生成的接收机线性度预算】\n" +
        "第 1 级 LNA：功率增益 G₁ = +20 dB（即 100×），IIP3₁ = 0 dBm（1 mW）。\n" +
        "第 2 级无源混频器：IIP3₂ = +10 dBm（10 mW）。\n" +
        "AI 结论：混频器 IIP3 高达 +10 dBm，远好于 LNA，故级联总 IIP3 近似等于 LNA 的 0 dBm！",
      ai_snippet_en:
        "[AI-Generated Receiver Linearity Budget]\n" +
        "Stage 1 LNA: Power gain G₁ = +20 dB (100× linear), IIP3₁ = 0 dBm (1 mW).\n" +
        "Stage 2 Mixer: IIP3₂ = +10 dBm (10 mW).\n" +
        "AI Claim: Because the Mixer's +10 dBm IIP3 is much higher than the LNA's, total cascade IIP3 is ~0 dBm!",
      type: "numeric",
      prompt_zh: "按功率级联公式 $\\frac{1}{\\text{IIP3}_{\\text{tot,lin}}} \\approx \\frac{1}{\\text{IIP3}_{1,\\text{lin}}} + \\frac{G_{1,\\text{lin}}}{\\text{IIP3}_{2,\\text{lin}}}$ 独立核算：真实输入折算总 $\\text{IIP3}_{\\text{tot}}$ 是多少 dBm？（输入负值，允许误差 ±0.5）",
      prompt_en: "Using $\\frac{1}{\\text{IIP3}_{\\text{tot,lin}}} \\approx \\frac{1}{\\text{IIP3}_{1,\\text{lin}}} + \\frac{G_{1,\\text{lin}}}{\\text{IIP3}_{2,\\text{lin}}}$, what is the TRUE input-referred cascade $\\text{IIP3}_{\\text{tot}}$ in dBm (tolerance ±0.5)?",
      answer: -10.4,
      tolerance: 0.5,
      unit: "dBm",
      explanation_zh: "算得极准！$\\frac{1}{\\text{IIP3}_{\\text{tot}}} = \\frac{1}{1\\text{ mW}} + \\frac{100}{10\\text{ mW}} = 1 + 10 = 11\\text{ mW}^{-1} \\implies \\text{IIP3}_{\\text{tot}} = 10\\log_{10}(1/11) \\approx \\mathbf{-10.41\\text{ dBm}}$！LNA 的 $20\\text{ dB}$ 增益把混频器输入信号放大了 100 倍，混频器反而是压垮总 IIP3 的头号瓶颈，AI 足足乐观高估了 $10.4\\text{ dB}$！",
      explanation_en: "Bullseye! $\\frac{1}{\\text{IIP3}_{\\text{tot}}} = \\frac{1}{1\\text{ mW}} + \\frac{100}{10\\text{ mW}} = 11\\text{ mW}^{-1} \\implies 10\\log_{10}(1/11) \\approx \\mathbf{-10.41\\text{ dBm}}$! The LNA's 20 dB gain drives the mixer 100× harder in power, making the mixer the true bottleneck — AI overestimated IIP3 by 10.4 dB!",
      lessonId: "rf.linearity-hd-iip3",
      simLink: "#animations",
    },
    {
      id: "fault-digital-cdc-hold",
      domain: "digital",
      vol_zh: "卷五 · 数字与时序签核",
      vol_en: "Vol V · Digital & STA",
      skill_zh: "Diagnose AI Errors · RTL CDC 亚稳态与 STA Hold 违例审查",
      skill_en: "Diagnose AI Errors · RTL CDC & STA Hold-Time Sign-Off Audit",
      title_zh: "题 5：AI 直接用两级触发器同步多比特二进制指针，并建议“降频修 Hold 违例”",
      title_en: "Audit 5: AI Synchronizes Multi-Bit Binary Pointer via 2-FF & \"Lowers f_clk to Fix Hold\"",
      ai_snippet_zh:
        "// 【AI 生成的异步 FIFO 跨时钟域代码与 STA 修复建议】\n" +
        "always @(posedge rclk) begin\n" +
        "  wptr_meta <= wptr_bin;   // 4-bit 二进制写指针 [3:0] 直接打两拍过异步域\n" +
        "  wptr_sync <= wptr_meta;\n" +
        "end\n" +
        "// AI 备注：若布局布线后报 Hold Slack = -60 ps，把时钟从 500 MHz 降到 250 MHz 即可过签核！",
      ai_snippet_en:
        "// [AI-Generated Async FIFO Verilog & STA Fix Note]\n" +
        "always @(posedge rclk) begin\n" +
        "  wptr_meta <= wptr_bin;   // 4-bit binary pointer [3:0] passed directly through 2-FF sync\n" +
        "  wptr_sync <= wptr_meta;\n" +
        "end\n" +
        "// AI Note: If post-route STA reports Hold Slack = -60 ps, lower f_clk from 500 MHz to 250 MHz to pass!",
      type: "mcq",
      prompt_zh: "为什么这段 AI 产物在真实芯片流片中会引发灾难性故障？",
      prompt_en: "Why do BOTH parts of this AI snippet fail catastrophically in real silicon?",
      options_zh: [
        "只要打满三拍（3-FF），多比特二进制指针就不需要格雷码，降频也能修好 Hold",
        "① 多比特二进制跳变（如 0111→1000 四位同翻）各比特偏斜不同会采出错乱伪地址，必须先转每次仅变 1 位的 Gray 码再打两拍；② Hold 检查发生在同一时钟沿（不等式不含周期 T_clk），降频对 Hold 违例完全无效！",
        "Hold 违例应该靠提高时钟频率到 1 GHz 来解决",
        "异步 FIFO 跨时钟域根本不需要触发器同步"
      ],
      options_en: [
        "Adding a 3rd flip-flop fixes multi-bit binary skew, and halving f_clk fixes Hold slack",
        "(1) Multi-bit binary transitions (e.g., 0111→1000) suffer bit-to-bit skew across 2-FFs, latching corrupt intermediate pointers (must Gray-encode first); (2) Hold checks occur on the SAME clock edge (T_clk does not appear in Hold slack), so lowering frequency never fixes a Hold violation!",
        "Hold violations are fixed by raising f_clk to 1 GHz",
        "Asynchronous FIFOs do not need any synchronizer flip-flops"
      ],
      answer: 1,
      explanation_zh: "教科书级排雷！① `0111 → 1000` 四位同翻时各走线延迟差几皮秒，接收时钟沿可能采到 `1111` 等致命伪指针，造成 FIFO 空满误判丢包——**多比特跨异步域必须先转 Gray 码**；② Hold 约束 $t_{\\text{cq}} + t_{\\text{comb,min}} \\ge t_{\\text{hold}} + t_{\\text{skew}}$ 与时钟周期 $T_{\\text{clk}}$ 无关，降频救不了 Hold，一旦流片连降频测试的退路都没有！",
      explanation_en: "Textbook silicon save! (1) `0111 → 1000` flips 4 bits at once; arrival skew causes 2-FFs to latch bogus addresses like `1111` — multi-bit pointers MUST be Gray-encoded (1-bit transition) before 2-FF sync. (2) Hold checks happen on the same clock edge ($T_{\\text{clk}}$-independent), so a silicon Hold bug cannot be rescued even by running the chip at 1 MHz!",
      lessonId: "digital.clock-tree-cdc",
      simLink: "#lesson/digital.static-timing-analysis",
    },
  ];

  function gradeChallenge(ch, rawAnswer) {
    if (!ch) return { answered: false, ok: false };
    if (ch.type === "mcq") {
      if (rawAnswer === "" || rawAnswer == null || Number.isNaN(Number(rawAnswer))) {
        return { answered: false, ok: false };
      }
      return { answered: true, ok: Number(rawAnswer) === ch.answer };
    }
    const val = parseFloat(rawAnswer);
    if (!Number.isFinite(val)) return { answered: false, ok: false };
    return { answered: true, ok: Math.abs(val - ch.answer) <= (ch.tolerance || 0.5) };
  }

  function render(container, ctx) {
    const M = window.SiliconMath;
    const I = window.SiliconI18n || { isEn: () => false, t: zh => zh };
    const passedSet = new Set(ctx.getAiAuditPassed ? ctx.getAiAuditPassed() : []);
    const savedBlocker = ctx.getReadinessBlocker ? ctx.getReadinessBlocker() : "trust-ai";
    let activeLevelIdx = 2; // Default highlight L3 Directing

    const domainPassedCount = ctx.knownNodeIds ? ctx.knownNodeIds().length : 0;
    const totalDomainNodes = ctx.data ? ctx.data.nodes.length : 72;

    container.innerHTML = `
      <div class="view-header">
        <div>
          <div class="eyebrow" style="margin-bottom:10px"><i>AI × IC</i> ${I.t("双轴能力训练 · 证据判分", "Two-Axis Mastery · Machine-Graded")}</div>
          <h1>${I.t("AI 芯片设计演练场", "Design Chips with AI — Fault-Audit Lab")}</h1>
          <p>${I.t(
            "会用 AI 设计芯片的核心不是“写更长的提示词”，而是能给清物理规格、核对假设与积分带、一眼抓出 AI 编造的公式与时序硬伤。本页严格把「领域掌握轴」与「AI 审校协作轴」分开计量。",
            "Designing chips with AI isn't about longer prompts — it's about specifying physical constraints, checking units & integration bands, and catching hallucinated circuit math before tape-out. Tracked on an independent axis from your 72-lesson domain mastery."
          )}</p>
        </div>
        <div class="ai-axes-card">
          <div class="ai-axis-row">
            <span>${I.t("领域知识轴", "Domain Axis")}</span>
            <b>${domainPassedCount} / ${totalDomainNodes}</b>
          </div>
          <div class="ai-axis-row">
            <span>${I.t("AI 审校纠错轴", "AI Audit Axis")}</span>
            <b id="ai-audit-score-badge">${passedSet.size} / ${FAULT_CHALLENGES.length}</b>
          </div>
        </div>
      </div>

      <section class="panel ai-section">
        <div class="ai-sec-head">
          <div>
            <h2>${I.t("1. 入门阻碍处方（Readiness ≠ 学不会）", "1. Readiness Blocker Prescription (Readiness ≠ Capability)")}</h2>
            <p class="muted" style="margin:4px 0 0;font-size:14px">${I.t("点选当前最卡你的现实阻碍，获取零付费工具依赖的起步处方（不计入能力分）：", "Pick your biggest practical friction right now for a zero-cost, zero-bloat action plan:")}</p>
          </div>
        </div>
        <div class="blocker-grid" id="ai-blocker-grid">
          ${READINESS_BLOCKERS.map(b => `
            <button type="button" class="blocker-btn ${b.id === savedBlocker ? "active" : ""}" data-blocker="${M.esc(b.id)}">
              ${M.esc(I.isEn() ? b.label_en : b.label_zh)}
            </button>
          `).join("")}
        </div>
        <div class="blocker-rx" id="ai-blocker-rx"></div>
      </section>

      <section class="panel ai-section">
        <div class="ai-sec-head">
          <div>
            <h2>${I.t("2. 同题五级对照：2.4 GHz 锁相环带宽预算在 L1–L5 怎么与 AI 协作？", "2. Same-Task 5-Level Walkthrough: 2.4 GHz PLL Loop-Bandwidth Budget")}</h2>
            <p class="muted" style="margin:4px 0 0;font-size:14px">${I.t("级别描述的是「当前任务上的工作方式」，不是贴在人身上的身份标签；同一个人在熟悉模块用 L4，在新领域先回 L1/L2。", "Levels describe how you work on a specific task — never an identity label. Use L4 on blocks you've mastered, and drop back to L1/L2 when entering a new domain.")}</p>
          </div>
        </div>
        <div class="filter-group" id="ai-level-tabs" style="margin-bottom:14px">
          ${MATURITY_LEVELS.map((lv, idx) => `
            <button type="button" class="tab-btn ${idx === activeLevelIdx ? "active" : ""}" data-lv-idx="${idx}">
              ${M.esc(I.isEn() ? lv.name_en : lv.name_zh)}
            </button>
          `).join("")}
        </div>
        <div id="ai-level-detail"></div>
      </section>

      <section class="ai-section" id="ai-audit-section">
        <div class="section-head" style="margin-bottom:16px">
          <div>
            <h2>${I.t("3. 五卷 AI 产物对抗纠错真题（Planted-Fault Audit）", "3. Five-Volume Planted-Fault AI Audit Challenges")}</h2>
            <p>${I.t("下面 5 段 AI 芯片设计结论各藏了一个经典工程硬伤。动手算出来或揪出来才算过关：", "Each AI-generated design snippet below hides a classic tape-out-killing fault. Verify with hand calculations to pass:")}</p>
          </div>
        </div>
        <div class="audit-list">
          ${FAULT_CHALLENGES.map((ch, idx) => {
            const done = passedSet.has(ch.id);
            const opts = I.isEn() ? ch.options_en : ch.options_zh;
            const inputHtml = ch.type === "mcq"
              ? `<div class="quiz-opts">` + opts.map((opt, oi) =>
                  `<label class="quiz-opt"><input type="radio" name="audit-${idx}" value="${oi}"><span>${M.format(opt)}</span></label>`
                ).join("") + `</div>`
              : `<div class="quiz-num-row">
                  <input type="number" step="any" class="quiz-num-input" id="audit-num-${idx}" placeholder="${I.t("输入修正后的真值", "Enter true value")}">
                  <span class="muted">${M.esc(ch.unit || "")}</span>
                </div>`;
            return `<article class="panel audit-card ${done ? "correct" : ""}" id="audit-card-${idx}" data-d="${M.esc(ch.domain)}">
              <div class="audit-card-head">
                <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap">
                  <span class="domain-tag" data-d="${M.esc(ch.domain)}">${M.esc(I.isEn() ? ch.vol_en : ch.vol_zh)}</span>
                  <span class="badge">${M.esc(I.isEn() ? ch.skill_en : ch.skill_zh)}</span>
                </div>
                <span class="badge ${done ? "badge-ok" : "badge-card"}" id="audit-badge-${idx}">${done ? I.t("✓ 已排雷", "✓ Audited") : I.t("待审查", "Pending")}</span>
              </div>
              <h3 style="margin:10px 0 10px;font-size:18px">${M.esc(I.isEn() ? ch.title_en : ch.title_zh)}</h3>
              <pre class="ai-snippet"><code>${M.esc(I.isEn() ? ch.ai_snippet_en : ch.ai_snippet_zh)}</code></pre>
              <p class="quiz-prompt" style="margin-top:14px !important">${M.format(I.isEn() ? ch.prompt_en : ch.prompt_zh)}</p>
              ${inputHtml}
              <div class="quiz-actions" style="margin-top:14px">
                <button type="button" class="btn btn-accent btn-sm" data-grade-audit="${idx}">${I.t("提交审校判分", "Verify & Grade")}</button>
                <a class="btn btn-ghost btn-sm" href="#lesson/${M.esc(ch.lessonId)}">${I.t("查阅对应课程原理 →", "Open Reference Lesson →")}</a>
              </div>
              <div class="quiz-fb" id="audit-fb-${idx}"></div>
            </article>`;
          }).join("")}
        </div>
      </section>
    `;

    function renderBlockerRx(bid) {
      const b = READINESS_BLOCKERS.find(x => x.id === bid) || READINESS_BLOCKERS[0];
      const box = container.querySelector("#ai-blocker-rx");
      box.innerHTML = `<p style="margin:0 0 10px">${M.esc(I.isEn() ? b.rx_en : b.rx_zh)}</p>
        <a class="btn btn-primary btn-sm" href="${M.esc(b.link)}">${M.esc(I.isEn() ? b.link_en : b.link_zh)}</a>`;
      const jumpLink = box.querySelector("a");
      if (jumpLink && b.link === "#ai-audit-section") {
        jumpLink.addEventListener("click", ev => {
          ev.preventDefault();
          const sec = container.querySelector("#ai-audit-section");
          if (sec) sec.scrollIntoView({ behavior: "smooth", block: "start" });
        });
      }
    }

    function renderLevelCard(idx) {
      const lv = MATURITY_LEVELS[idx] || MATURITY_LEVELS[0];
      const box = container.querySelector("#ai-level-detail");
      box.innerHTML = `
        <div class="lv-card">
          <div class="lv-when">${M.esc(I.isEn() ? lv.when_en : lv.when_zh)}</div>
          <div class="lv-cols">
            <div class="lv-col">
              <div class="lv-lbl">${I.t("学习者指令 / 规格", "Learner Prompt / Spec")}</div>
              <p>${M.esc(I.isEn() ? lv.prompt_en : lv.prompt_zh)}</p>
            </div>
            <div class="lv-col">
              <div class="lv-lbl">${I.t("AI 交付产物", "AI Deliverable")}</div>
              <p>${M.esc(I.isEn() ? lv.ai_out_en : lv.ai_out_zh)}</p>
            </div>
            <div class="lv-col lv-gate">
              <div class="lv-lbl">${I.t("机器可查升级证据", "Verifiable Gate Evidence")}</div>
              <p>${M.esc(I.isEn() ? lv.gate_en : lv.gate_zh)}</p>
            </div>
          </div>
        </div>`;
    }

    container.querySelectorAll("[data-blocker]").forEach(btn => {
      btn.addEventListener("click", () => {
        const bid = btn.getAttribute("data-blocker");
        container.querySelectorAll("[data-blocker]").forEach(b => b.classList.toggle("active", b === btn));
        if (ctx.setReadinessBlocker) ctx.setReadinessBlocker(bid);
        renderBlockerRx(bid);
      });
    });

    container.querySelectorAll("[data-lv-idx]").forEach(btn => {
      btn.addEventListener("click", () => {
        activeLevelIdx = Number(btn.getAttribute("data-lv-idx"));
        container.querySelectorAll("[data-lv-idx]").forEach(b => b.classList.toggle("active", b === btn));
        renderLevelCard(activeLevelIdx);
      });
    });

    container.querySelectorAll("[data-grade-audit]").forEach(btn => {
      btn.addEventListener("click", () => {
        const idx = Number(btn.getAttribute("data-grade-audit"));
        const ch = FAULT_CHALLENGES[idx];
        const card = container.querySelector(`#audit-card-${idx}`);
        const fb = container.querySelector(`#audit-fb-${idx}`);
        const badge = container.querySelector(`#audit-badge-${idx}`);
        let raw = null;
        if (ch.type === "mcq") {
          const picked = container.querySelector(`input[name="audit-${idx}"]:checked`);
          raw = picked ? picked.value : null;
        } else {
          raw = container.querySelector(`#audit-num-${idx}`).value;
        }
        const res = gradeChallenge(ch, raw);
        if (!res.answered) {
          fb.className = "quiz-fb bad";
          fb.textContent = ch.type === "mcq"
            ? I.t("请先选择一个诊断结论。", "Please select a diagnosis option.")
            : I.t("请先动手算出一个数值。", "Please compute and enter a numeric value first.");
          return;
        }
        card.classList.toggle("correct", res.ok);
        card.classList.toggle("wrong", !res.ok);
        fb.className = "quiz-fb " + (res.ok ? "ok" : "bad");
        const exp = I.isEn() ? ch.explanation_en : ch.explanation_zh;
        fb.innerHTML = (res.ok
          ? I.t("✓ 排雷成功！", "✓ Fault Caught! ")
          : I.t("✗ 还没抓准真值，对照物理关系再核一次：", "✗ Not quite — recheck the physical scaling: ")) + " " + M.format(exp);
        M.upgradeKatex(fb);
        if (res.ok) {
          passedSet.add(ch.id);
          if (ctx.markAiAuditPassed) ctx.markAiAuditPassed(ch.id);
          badge.className = "badge badge-ok";
          badge.textContent = I.t("✓ 已排雷", "✓ Audited");
          const scoreEl = container.querySelector("#ai-audit-score-badge");
          if (scoreEl) scoreEl.textContent = `${passedSet.size} / ${FAULT_CHALLENGES.length}`;
        }
      });
    });

    renderBlockerRx(savedBlocker);
    renderLevelCard(activeLevelIdx);
    M.upgradeKatex(container);
  }

  const api = { MATURITY_LEVELS, READINESS_BLOCKERS, FAULT_CHALLENGES, gradeChallenge, render };
  if (typeof window !== "undefined") window.SiliconAiLab = api;
  if (typeof module !== "undefined") module.exports = api;
})();
