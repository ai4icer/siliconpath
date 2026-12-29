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
      rx_zh: "处方：先用站内 {simCount} 个浏览器原生实时物理仿真（零安装、手机/平板离线 PWA 可跑）把一阶参数量级与波特图/眼图/相噪/史密斯圆图摸透；行为级验证优先用免费 Python / Ngspice / Verilog-A 开源链。",
      rx_en: "Prescription: Start immediately with the {simCount} browser-native physics simulators (zero install, works offline as a PWA) to master first-order sizing & trade-offs before touching heavy EDA suites.",
      link: "#animations",
      link_zh: "打开 {simCount} 个物理仿真 →",
      link_en: "Open {simCount} Simulators →",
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
      rx_zh: "处方：先练下方 {auditCount} 道「AI 芯片协作与对抗纠错真题」——完整覆盖立项物理边界、2π 弧度漏乘、抖动漏积分带与 3 dB、次极点压迫、级联 IIP3、降频修 Hold、三档证据校准与 PDK 保密红线。",
      rx_en: "Prescription: Work through the {auditCount} graded AI-IC durable-skill & fault-audit challenges below — covering physical bounds, 2π units, jitter bands, load poles, cascade IIP3, Hold myths, FoM trust calibration, and Foundry NDA red lines.",
      link: "#ai-audit-section",
      link_zh: "直接练 {auditCount} 道 AI 审校题 ↓",
      link_en: "Jump to {auditCount} AI Audit Checks ↓",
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
    {
      id: "skill-frame-ktc-bound",
      domain: "analog",
      vol_zh: "卷一 · 模拟噪声边界",
      vol_en: "Vol I · Analog Noise",
      skill_zh: "Frame the Problem · 立项先锁 kT/C 物理硬下限",
      skill_en: "Frame the Problem · Physical kT/C Feasibility Bound",
      title_zh: "题 6：向 AI 提需求前先算物理底线——50 fF 采样电容能做 12-bit 1 Vpp 无过采样前端吗？",
      title_en: "Audit 6: Frame Physical Limits First — Can C_S = 50 fF Support a 12-bit 1 Vpp Nyquist Front-End?",
      ai_snippet_zh:
        "【未经物理框定的模糊需求】\n" +
        "“请帮我设计一个 12-bit 奈奎斯特采样前端（满摆幅 V_FS = 1.0 Vpp，1 LSB = 244 μV），\n" +
        "为了省面积，采样电容固定用 C_S = 50 fF，要求总噪声远小于 0.5 LSB！”",
      ai_snippet_en:
        "[Unframed User Prompt Sent to AI]\n" +
        "\"Design a 12-bit Nyquist sensor front-end (full-scale V_FS = 1.0 Vpp, so 1 LSB = 244 μV).\n" +
        "To minimize area, fix the sampling capacitor at C_S = 50 fF and keep total noise << 0.5 LSB!\"",
      type: "numeric",
      prompt_zh: "立项前先算热力学铁律：室温 $T = 300\\text{ K}$（$kT \\approx 4.14\\times 10^{-21}\\text{ J}$）下，$C_S = 50\\text{ fF}$ 上的采样热噪声均方根 $\\sigma_n = \\sqrt{kT / C_S}$ 是多少 $\\mu\\text{V}$？（允许误差 ±15）",
      prompt_en: "Compute the thermodynamic floor at $T = 300\\text{ K}$ ($kT \\approx 4.14\\times 10^{-21}\\text{ J}$): what is the RMS $kT/C$ noise $\\sigma_n = \\sqrt{kT / C_S}$ on $C_S = 50\\text{ fF}$ in $\\mu\\text{V}$ (tolerance ±15)?",
      answer: 288,
      tolerance: 15,
      unit: "μV",
      explanation_zh: "立项级纠偏！$\\sigma_n = \\sqrt{\\frac{4.14\\times 10^{-21}}{50\\times 10^{-15}}} \\approx \\mathbf{287.7\\ \\mu\\text{V}}$，光这一只电容的热噪声有效值就已经**超过了整整 1 个 12-bit LSB（$244\\ \\mu\\text{V}$）**！如果不先框定 $kT/C$ 或过采样比 OSR 就盲目让 AI 画电路，AI 只会编出一堆违背热力学的虚假指标。",
      explanation_en: "Problem-framing win! $\\sigma_n = \\sqrt{4.14\\times 10^{-21} / 50\\times 10^{-15}} \\approx \\mathbf{288\\ \\mu\\text{V}}$ — exceeding a full 12-bit LSB ($244\\ \\mu\\text{V}$) before adding a single amplifier transistor! Always check $kT/C$ (or introduce oversampling OSR) before asking AI to size circuits.",
      lessonId: "analog.noise-in-analog",
      simLink: "#lesson/adc.low-power-iot",
    },
    {
      id: "skill-calibrate-trust-fom",
      domain: "pll",
      vol_zh: "卷二 · VCO 证据分级",
      vol_en: "Vol II · VCO Evidence",
      skill_zh: "Calibrate Trust in AI · 硅测/后仿/无出处口述三档校准",
      skill_en: "Calibrate Trust in AI · Silicon vs PEX vs Unanchored Claim",
      title_zh: "题 7：面对三份冲突的 10 GHz LC-VCO 相噪数据，如何校准信任档位？",
      title_en: "Audit 7: Calibrating Trust Across Three Conflicting 10 GHz LC-VCO Phase-Noise Claims",
      ai_snippet_zh:
        "来源 A（AI 无出处口述）：10 GHz CMOS LC-VCO 功耗仅 1.0 mW，调谐范围 40%，1 MHz 相噪轻松做到 −132 dBc/Hz。\n" +
        "来源 B（理想电感 Q=25 无寄生前仿）：功耗 4.5 mW，调谐范围 26%，1 MHz 相噪 −122.0 dBc/Hz。\n" +
        "来源 C（含电磁场 EMX 电感 Q=13 + 版图 RC PEX 全角后仿）：功耗 4.5 mW，调谐范围 18.5%，最差角 1 MHz 相噪 −115.5 dBc/Hz。",
      ai_snippet_en:
        "Source A (Unanchored AI prose): \"10 GHz CMOS LC-VCO on 1.0 mW achieves 40% tuning range and −132 dBc/Hz @ 1 MHz.\"\n" +
        "Source B (Pre-layout schematic with ideal Q=25 inductor): \"4.5 mW, 26% tuning, −122.0 dBc/Hz @ 1 MHz.\"\n" +
        "Source C (EMX inductor Q=13 + post-layout RC PEX across corners): \"4.5 mW, 18.5% tuning, −115.5 dBc/Hz worst-case @ 1 MHz.\"",
      type: "mcq",
      prompt_zh: "做收发机 LO 链路预算时，工程师应如何科学采信 A、B、C 三档来源？",
      prompt_en: "How should an architect calibrate trust across Sources A, B, and C when budgeting LO phase noise?",
      options_zh: [
        "取 A、B、C 三者的算术平均值 −123.2 dBc/Hz 作为系统指标",
        "直接驳回 A（算得 FoM > 212 dBc/Hz 违背片上 LC 热力学 Q 值极限且无出处）；将 B 仅作拓扑原理上限参考；以 C（标注 EM+PEX 假设与最差角）加余量作为系统预算依据",
        "优先相信 A，因为大模型见过最新论文",
        "用 B 直接签核流片，版图寄生不会影响 10 GHz 调谐范围"
      ],
      options_en: [
        "Average A, B, and C to −123.2 dBc/Hz for the link budget",
        "Reject A outright (implies FoM > 212 dBc/Hz, violating on-chip LC tank Q physics with zero anchor); treat B only as an upper-bound schematic sanity check; budget from C with explicit EM+PEX corner assumptions",
        "Trust A because LLMs summarize frontier papers",
        "Sign off tape-out directly from B since 10 GHz layout parasitics are negligible"
      ],
      answer: 1,
      explanation_zh: "证据分级铁律：先用 $\\text{FoM} = -\\mathcal{L}(\\Delta f) + 20\\log_{10}(f_0/\\Delta f) - 10\\log_{10}(P_{\\text{mW}})$ 验算——来源 A 隐含 $\\text{FoM} = 132 + 80 - 0 = 212\\text{ dBc/Hz}$，远超片上螺旋电感热噪声物理天花板（常规 $185\\sim 193\\text{ dBc/Hz}$），一眼判定幻觉！",
      explanation_en: "Trust-calibration rule: check VCO $\\text{FoM} = -\\mathcal{L}(\\Delta f) + 20\\log_{10}(f_0/\\Delta f) - 10\\log_{10}(P_{\\text{mW}})$ first! Source A implies $\\text{FoM} = 212\\text{ dBc/Hz}$, violating on-chip CMOS spiral-inductor Q limits (typical $185\\text{–}193\\text{ dBc/Hz}$). Always anchor budgets to EM+PEX corner data.",
      lessonId: "pll.vco-phase-noise",
      simLink: "#lesson/pll.modeling-verification",
    },
    {
      id: "skill-acceptance-criteria-adc",
      domain: "adc",
      vol_zh: "卷三 · 建模验收门禁",
      vol_en: "Vol III · Model Sign-Off",
      skill_zh: "Define Acceptance Criteria · 交办前先写机器可验门禁",
      skill_en: "Define Acceptance Criteria · Pre-Committed Executable Gates",
      title_zh: "题 8：把 12-bit 100 MS/s SAR 行为级建模异步交办给 AI Agent 前，怎样定「什么叫做完」？",
      title_en: "Audit 8: Defining Machine-Verifiable Acceptance Criteria Before Delegating a 12-bit SAR Model",
      ai_snippet_zh:
        "【反面交办方式】“帮我写一个 12-bit 100 MS/s SAR ADC 的 Verilog-A 模型，写完自己测一下确保能跑就行。”\n" +
        "（结果 AI 写了 3 行理想公式 out = floor(vin / lsb)，拿直流 0.5 V 测了一个点就汇报“全部测试通过！”）",
      ai_snippet_en:
        "[Weak Delegation] \"Write a 12-bit 100 MS/s SAR ADC behavioral model and make sure it works.\"\n" +
        "(Result: AI writes a 3-line ideal `floor(vin/lsb)` wrapper, tests one DC point at 0.5 V, and reports \"All tests passed!\")",
      type: "mcq",
      prompt_zh: "在 L4 级异步交办前，以下哪份**预先落盘的验收标准**能真正防住玩具模型灌水？",
      prompt_en: "Which pre-committed acceptance specification genuinely validates a behavioral SAR model against toy shortcuts?",
      options_zh: [
        "要求代码行数超过 300 行且注释详尽",
        "先锁定独立测试台：① 近奈奎斯特相干采样频点（互质 M/N_FFT，f_in ≈ 49.1 MHz）理想态 ENOB ≥ 11.7 bit；② 注入 σ_C/C = 1% 电容失配与 1 ps 时钟抖动时 SNDR/DNL 按理论公式退化（开启 MSB 塌陷可复现 DNL = −1 LSB 丢码）；③ 零收敛报错",
        "让同一个大模型自己给自己的代码打分 ≥ 95 分",
        "只测 1 kHz 低频正弦波看波形像不像阶梯"
      ],
      options_en: [
        "Require > 300 lines of well-commented code",
        "Lock an independent testbench upfront: (1) coherent prime-bin Nyquist tone (f_in ≈ 49.1 MHz) achieving ideal ENOB ≥ 11.7 bit; (2) injecting σ_C/C = 1% mismatch & 1 ps jitter degrades SNDR/DNL matching analytical bounds (and reproduces DNL = −1 LSB missing codes under MSB droop); (3) 0 convergence errors",
        "Ask an LLM judge to rate the code quality ≥ 95/100",
        "Visually inspect a slow 1 kHz sine staircase"
      ],
      answer: 1,
      explanation_zh: "验收先行精髓：**绝不用代码行数或 LLM 自评当裁判**！用互质相干采样 FFT + 非理想效应退化敏感度断言（失配、抖动、基准未建立）先锁死测试台，玩具 `floor()` 模型在非理想退化断言面前一秒现原形。",
      explanation_en: "L4 delegation rule: never use line count or LLM self-grading as evidence! Pre-commit coherent Nyquist FFT assertions plus physical sensitivity checks (capacitance mismatch, aperture jitter, and settling droop).",
      lessonId: "adc.modeling-verification",
      simLink: "#lesson/adc.snr-enob-metrics",
    },
    {
      id: "skill-context-pack-rf",
      domain: "rf",
      vol_zh: "卷四 · 高信噪比上下文包",
      vol_en: "Vol IV · Context Pruning",
      skill_zh: "Supply & Prune Context · 最小必需上下文包拼装",
      skill_en: "Supply & Prune Context · Minimal High-SNR Context Pack",
      title_zh: "题 9：让 Agent 排查 5 GHz LNA 封装后 S11 从 −22 dB 恶化到 −6 dB，该喂哪些文件？",
      title_en: "Audit 9: Assembling a High-SNR Context Pack to Debug Packaged 5 GHz LNA S11 Collapse",
      ai_snippet_zh:
        "工作区候选材料：\n" +
        "[1] LNA 晶体管网表与 DCOP 偏置（g_m, C_gs, L_g, L_s 参数）\n" +
        "[2] QFN 封装与键合金线 4 端口提取文件（package_bondwire.s4p）\n" +
        "[3] 50 MB 数字基带 SPI 寄存器回归日志（spi_regression.log）\n" +
        "[4] 项目立项路演 PPT 与市场竞品表\n" +
        "[5] S 参数与 Rollett K 稳定因子仿真测试台（lna_sp_tb.scs）",
      ai_snippet_en:
        "Workspace files available:\n" +
        "[1] LNA schematic netlist & DCOP point (g_m, C_gs, L_g, L_s values)\n" +
        "[2] QFN package & bondwire 4-port Touchstone model (package_bondwire.s4p)\n" +
        "[3] 50 MB digital SPI register regression log (spi_regression.log)\n" +
        "[4] Product marketing pitch deck PDF\n" +
        "[5] S-parameter & Rollett K-factor testbench (lna_sp_tb.scs)",
      type: "mcq",
      prompt_zh: "按 Directing Agents「供给必需上下文并剪除噪声」原则，最佳上下文包是？",
      prompt_en: "Following the 'Supply Relevant Context & Prune Noise' rule, which context pack maximizes diagnostic precision?",
      options_zh: [
        "把 [1][2][3][4][5] 整个仓库全部塞进上下文，越全越好",
        "仅提供 [1] + [2] + [5]（LNA 网表工作点 + 封装键合线 .s4p + S 参数测试台），明确剪除 [3][4] 无关噪音，并声明禁止改动测试台端口阻抗基准",
        "只给 [4] 路演 PPT 让 AI 猜原因",
        "只给 [3] SPI 日志"
      ],
      options_en: [
        "Dump [1][2][3][4][5] (the entire repo) into the prompt — more tokens is always better",
        "Supply ONLY [1] + [2] + [5] (LNA netlist/DCOP + package .s4p + S-parameter testbench), prune [3][4] noise, and state read-only boundaries on the 50-Ohm port definitions",
        "Send only [4] the pitch deck",
        "Send only [3] the 50 MB SPI log"
      ],
      answer: 1,
      explanation_zh: "精准投喂！「把整个仓库都塞给 Agent」是典型反模式——50 MB 无关数字日志会严重稀释注意力并增加误改风险；只给 `[1]+[2]+[5]` 三件套，Agent 能立刻定位共享接地键合线电感改变了 $\\omega_T L_s$ 实部与高频 $K$ 因子。",
      explanation_en: "High-SNR context discipline! Dumping an entire repo dilutes attention and inflates risk; `[1]+[2]+[5]` isolates the exact physical loop (shared ground bondwire inductance shifting $\\omega_T L_s$ and high-frequency Rollett $K$).",
      lessonId: "rf.lna-design",
      simLink: "#lesson/rf.impedance-matching-smith",
    },
    {
      id: "skill-privacy-pdk-redline",
      domain: "digital",
      vol_zh: "卷五 · NDA 与数据脱敏红线",
      vol_en: "Vol V · Foundry NDA & Privacy",
      skill_zh: "Protect Data & Standardise Rules · 严守 PDK 保密与规则沉淀",
      skill_en: "Protect Data & Standardise Rules · Foundry NDA & Reusable Rules",
      title_zh: "题 10：后端修 DRC 与时序卡壳时，哪些材料绝不能发往外部云大模型？",
      title_en: "Audit 10: Foundry NDA & Security Red Lines When Consulting External Cloud LLMs",
      ai_snippet_zh:
        "【高危操作场景】某工程师为图省事，准备把代工厂签了 NDA 的 Calibre DRC 规则源文件（.svrf）、\n" +
        "标准单元库私密时序表（foundry_7nm_ss.lib）、含公司服务器路径与账号的报错日志直接粘贴进公有云聊天框，\n" +
        "且每次遇到同类单位/脱敏问题都靠口头重新叮嘱一遍。",
      ai_snippet_en:
        "[High-Risk Scenario] To debug a sign-off violation quickly, an engineer prepares to paste a foundry NDA Calibre DRC deck (.svrf),\n" +
        "proprietary standard-cell Liberty tables (foundry_7nm_ss.lib), and raw logs containing internal hostnames/paths into a public cloud LLM,\n" +
        "re-typing ad-hoc reminders in every chat.",
      type: "mcq",
      prompt_zh: "符合芯片行业合规红线与高效 Agent 协同的标准做法是什么？",
      prompt_en: "What is the mandatory chip-industry security & agent-workflow practice here?",
      options_zh: [
        "删掉文件第一行版权声明后就可以把 .lib 和 .svrf 上传到公有云",
        "严禁外发任何受 Foundry NDA 保护的 PDK 模型/规则（.lib/.svrf/.tf/.gds）及含本机路径/凭据的原始日志；先抽象为无工艺绑定的归一化物理问题（如 FO4 级数、归一化 R/C 比值或开源 PDK 等效例），并将脱敏扫描固化进仓库自动门禁（如 validate.py privacy=0 与 AGENTS.md 规则）",
        "把 GDSII 转成截图发给公有云就不算泄密",
        "口头叮嘱大模型“请替我保密”即可上传"
      ],
      options_en: [
        "Strip the copyright header line and upload the .lib and .svrf files",
        "NEVER send foundry-NDA collateral (.lib/.svrf/.tf/.gds) or raw host/credential logs to external cloud models; abstract the issue into process-agnostic physical ratios (e.g., FO4 delay, normalized R/C, or open-PDK equivalents) and codify privacy scanning into automated repo gates (privacy=0 + AGENTS.md)",
        "Screenshots of proprietary GDSII layouts are exempt from NDA",
        "Ask the cloud chatbot to promise confidentiality before pasting"
      ],
      answer: 1,
      explanation_zh: "芯片工程铁律：**Foundry PDK（`.lib` / `.svrf` / `.tf` / `.sp` / `.gds`）与内部路径凭据是绝对红线**，任何公有云外发均构成严重违约；把物理本质抽象为归一化无量纲模型既能获得更准的一阶洞察，又能配合自动化隐私扫描门禁实现零泄密协同！",
      explanation_en: "Non-negotiable IC red line: Foundry NDA collateral (`.lib`, `.svrf`, `.tf`, `.sp`, `.gds`) and private host/credential paths must NEVER leave sanctioned environments. Abstract into normalized physical ratios and enforce automated `privacy=0` repo gates.",
      lessonId: "digital.ams-soc-verification",
      simLink: "#lesson/digital.rtl-to-gds-flow",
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

  function render(container, ctx, params, focusDebug) {
    const M = window.SiliconMath;
    const I = window.SiliconI18n || {
      isEn: () => false,
      t: zh => zh,
      titleOf: x => (x && (x.title_zh || x.title_en || x.id)) || "",
      domainInfo: k => ({ vol: "", name: String(k || "").toUpperCase(), label: String(k || "") }),
    };
    const passedSet = new Set(ctx.getAiAuditPassed ? ctx.getAiAuditPassed() : []);
    const savedBlocker = ctx.getReadinessBlocker ? ctx.getReadinessBlocker() : "trust-ai";
    const expCards = (ctx.lessons && ctx.lessons.experienceCards) || [];
    let activeLevelIdx = 2; // Default highlight L3 Directing
    let activeExpDom = (params && params.get && params.get("domain")) || "all";
    let activeExpQuery = "";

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
          ${expCards.length ? `<div style="margin-top:10px;display:flex;gap:8px;flex-wrap:wrap">
            <button type="button" class="btn btn-ghost btn-sm" id="ai-jump-audit-btn">${I.t(`10 项 AI 审校判分题 ↓`, `10 AI Audit Checks ↓`)}</button>
            <button type="button" class="btn btn-ghost btn-sm" id="ai-jump-debug-btn">${I.t(`芯片实战排障图鉴（${expCards.length} 张）↓`, `Silicon Debug Atlas (${expCards.length} Cards) ↓`)}</button>
          </div>` : ""}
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
            <h2>${I.t("3. 芯片 AI 协作十项核心技能实战判分题库（10 Durable AI-IC Skills）", "3. Ten Graded AI-IC Durable-Skill & Planted-Fault Challenges")}</h2>
            <p>${I.t("覆盖芯片设计最关键的 10 项 AI 协作硬功夫（立项框定物理边界、五卷植入硬伤排雷、三档证据校准、验收标准先行、上下文包剪裁与 PDK 保密红线）：", "Covers all 10 high-leverage AI-IC skills across the 5 volumes — physical problem framing, planted-fault debugging, evidence calibration, executable acceptance gates, context pruning, and Foundry NDA red lines:")}</p>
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

      ${expCards.length ? `
      <section class="ai-section" id="silicon-debug-atlas" style="margin-top:34px">
        <div class="section-head" style="margin-bottom:14px">
          <div>
            <h2>${I.t(`4. 芯片实战排障经验图鉴（${expCards.length} 张 · 症状 → 物理根因 → 工程修法）`, `4. Silicon & Post-Layout Debug Atlas (${expCards.length} Cards · Symptom → Root Cause → Remedy)`)}</h2>
            <p>${I.t("汇总五卷最典型的流片回片翻车与后仿签核陷阱，每张卡均锚定经典文献与站内互动课页，按领域或故障关键词即查即用：", "Curated post-layout & silicon bring-up failure patterns across all 5 volumes, each anchored to peer-reviewed references and interactive lessons:")}</p>
          </div>
        </div>
        <div class="panel" style="margin-bottom:16px;display:flex;gap:12px;flex-wrap:wrap;align-items:center;justify-content:space-between">
          <div class="filter-group" id="exp-dom-tabs" style="flex-wrap:wrap">
            ${[["all", I.t("全部五卷", "All 5 Volumes"), expCards.length]]
              .concat(["analog", "pll", "adc", "rf", "digital"].map(dk => [
                dk,
                (I.domainInfo ? I.domainInfo(dk).name : dk.toUpperCase()),
                expCards.filter(c => c.domain === dk).length,
              ]))
              .map(([dk, lbl, cnt]) => `
                <button type="button" class="tab-btn ${dk === activeExpDom ? "active" : ""}" data-exp-dom="${M.esc(dk)}">
                  ${M.esc(lbl)} (${cnt})
                </button>
              `).join("")}
          </div>
          <input type="search" class="search-input" id="exp-filter-input" style="max-width:290px;padding:7px 12px 7px 36px;font-size:13.5px" placeholder="${I.t("筛选故障词：死区、WPE、Hold、Kickback…", "Filter: Dead Zone, WPE, Hold, Kickback…")}" autocomplete="off">
        </div>
        <div id="exp-atlas-list" style="display:grid;gap:16px"></div>
      </section>` : ""}
    `;

    function renderBlockerRx(bid) {
      const b = READINESS_BLOCKERS.find(x => x.id === bid) || READINESS_BLOCKERS[0];
      const box = container.querySelector("#ai-blocker-rx");
      const simCount = window.SiliconAnimations ? window.SiliconAnimations.list().length : 9;
      const auditCount = FAULT_CHALLENGES.length;
      const fillCounts = s => String(s || "").replace(/\{simCount\}/g, simCount).replace(/\{auditCount\}/g, auditCount);
      box.innerHTML = `<p style="margin:0 0 10px">${M.esc(fillCounts(I.isEn() ? b.rx_en : b.rx_zh))}</p>
        <a class="btn btn-primary btn-sm" href="${M.esc(b.link)}">${M.esc(fillCounts(I.isEn() ? b.link_en : b.link_zh))}</a>`;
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

    function renderExpAtlas() {
      const listEl = container.querySelector("#exp-atlas-list");
      if (!listEl) return;
      const q = activeExpQuery.trim().toLowerCase();
      const filtered = expCards.filter(ec => {
        if (activeExpDom !== "all" && ec.domain !== activeExpDom) return false;
        if (!q) return true;
        const hay = [
          ec.id, ec.title_zh, ec.title_en, ec.symptom_zh, ec.symptom_en,
          ec.root_cause_zh, ec.root_cause_en, ec.fix_zh, ec.fix_en,
          ...(ec.keywords || []), ...(ec.evidence_refs || []), ...(ec.nodes || []),
        ].join(" ").toLowerCase();
        return hay.includes(q);
      });
      if (!filtered.length) {
        listEl.innerHTML = `<div class="panel muted" style="text-align:center;padding:24px">${I.t("未匹配到对应排障经验卡，请清空筛选词或切换领域。", "No matching debug experience cards — try clearing the filter or switching volumes.")}</div>`;
        return;
      }
      listEl.innerHTML = filtered.map(ec => {
        const dInfo = I.domainInfo ? I.domainInfo(ec.domain) : { vol: "", name: ec.domain.toUpperCase() };
        const title = I.isEn() ? ec.title_en : ec.title_zh;
        const symp = I.isEn() ? ec.symptom_en : ec.symptom_zh;
        const root = I.isEn() ? ec.root_cause_en : ec.root_cause_zh;
        const fix = I.isEn() ? ec.fix_en : ec.fix_zh;
        const refs = (ec.evidence_refs || []).map(r => `<code>${M.esc(r)}</code>`).join(" ");
        const nodeLinks = (ec.nodes || []).map(nid => {
          const nObj = ctx.byId && ctx.byId[nid];
          const nTitle = nObj ? (I.titleOf ? I.titleOf(nObj) : (nObj.title_zh || nid)) : nid;
          return `<a class="chip-link" href="#lesson/${M.esc(nid)}">${M.esc(nTitle)} →</a>`;
        }).join(" ");
        return `<article class="exp-card" id="${M.esc(ec.id)}" data-d="${M.esc(ec.domain)}">
          <div class="exp-head">
            <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:4px">
              <span class="domain-tag" data-d="${M.esc(ec.domain)}">${M.esc(dInfo.vol ? `${dInfo.vol} · ${dInfo.name}` : dInfo.name)}</span>
              <span class="exp-tag">${I.t("实战排障经验卡", "Debug Experience Card")}</span>
            </div>
            <h3>${M.esc(title)}</h3>
          </div>
          <div class="exp-grid">
            <div class="exp-row exp-symp">
              <span class="exp-lbl">${I.t("异常症状", "Symptom")}</span>
              <div>${M.format(symp)}</div>
            </div>
            <div class="exp-row exp-root">
              <span class="exp-lbl">${I.t("物理根因", "Root Cause")}</span>
              <div>${M.format(root)}</div>
            </div>
            <div class="exp-row exp-fix">
              <span class="exp-lbl">${I.t("工程修法", "Remedy & Sign-Off")}</span>
              <div>${M.format(fix)}</div>
            </div>
          </div>
          <div class="exp-refs" style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
            <span>${refs ? `${I.t("证据锚点：", "Evidence: ")}${refs}` : ""}</span>
            <span style="display:flex;gap:6px;flex-wrap:wrap">${nodeLinks}</span>
          </div>
        </article>`;
      }).join("");
      M.upgradeKatex(listEl);
    }

    container.querySelectorAll("[data-exp-dom]").forEach(btn => {
      btn.addEventListener("click", () => {
        activeExpDom = btn.getAttribute("data-exp-dom");
        container.querySelectorAll("[data-exp-dom]").forEach(b => b.classList.toggle("active", b === btn));
        renderExpAtlas();
      });
    });

    const expInput = container.querySelector("#exp-filter-input");
    if (expInput) {
      expInput.addEventListener("input", () => {
        activeExpQuery = expInput.value || "";
        renderExpAtlas();
      });
    }

    const jumpAuditBtn = container.querySelector("#ai-jump-audit-btn");
    if (jumpAuditBtn) {
      jumpAuditBtn.addEventListener("click", () => {
        const el = container.querySelector("#ai-audit-section");
        if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
      });
    }
    const jumpDebugBtn = container.querySelector("#ai-jump-debug-btn");
    if (jumpDebugBtn) {
      jumpDebugBtn.addEventListener("click", () => {
        const el = container.querySelector("#silicon-debug-atlas");
        if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
      });
    }

    renderExpAtlas();
    M.upgradeKatex(container);
    if (focusDebug || (params && params.get && params.get("tab") === "debug")) {
      setTimeout(() => {
        const el = container.querySelector("#silicon-debug-atlas");
        if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
      }, 40);
    }
  }

  const api = { MATURITY_LEVELS, READINESS_BLOCKERS, FAULT_CHALLENGES, gradeChallenge, render };
  if (typeof window !== "undefined") window.SiliconAiLab = api;
  if (typeof module !== "undefined") module.exports = api;
})();
