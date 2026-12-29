// SiliconPath bilingual ZH/EN instant search engine, alias dictionary, keyboard widget & global modal
(function () {
  "use strict";

  // Curated ZH <-> EN IC terminology aliases keyed by node/micro ID.
  // Keeps lookup fast across English acronyms, Chinese textbook terms, and classic circuit names.
  const ALIASES = {
    // Vol I — Analog Basics
    "analog.landscape": ["模拟电路", "模电", "Analog IC", "模拟芯片", "Razavi", "拉扎维"],
    "analog.mos-physics-biasing": ["MOSFET", "NMOS", "PMOS", "饱和区", "线性区", "亚阈值", "Subthreshold", "沟道长度调制", "CLM", "过驱动电压", "Vov", "Vdsat", "阈值电压", "Vth", "DIBL"],
    "analog.single-stage-amplifiers": ["共源", "共栅", "共漏", "源极跟随器", "Common Source", "Common Gate", "Source Follower", "Cascode", "共源共栅", "本征增益", "Intrinsic Gain"],
    "analog.differential-pairs": ["差分对", "差动放大器", "Diff Pair", "CMRR", "共模抑制比", "尾电流源", "Tail Current", "失调", "Offset"],
    "analog.current-mirrors": ["电流镜", "Current Mirror", "Wilson", "Widlar", "Cascode Mirror", "偏置", "Bias", "恒跨导", "Beta Multiplier"],
    "analog.ota-and-opamp": ["Miller", "米勒", "密勒", "米勒补偿", "密勒补偿", "Miller Compensation", "极点分裂", "Pole Splitting", "消零电阻", "RHP Zero", "折叠共源共栅", "Folded Cascode", "套筒", "Telescopic", "运放", "Op-Amp", "OpAmp", "OTA", "两级运放"],
    "analog.feedback-stability": ["Phase Margin", "相位裕度", "Gain Margin", "增益裕度", "Bode", "波特图", "伯德图", "稳定性", "主极点", "Dominant Pole", "UGBW", "GBW", "单位增益带宽", "环路增益", "Loop Gain", "负反馈", "Miller", "米勒"],
    "analog.gmid-methodology": ["gm/Id", "gmId", "gmid", "跨导效率", "定尺", "Sizing", "fT", "特征频率", "反转系数", "查找表", "LUT"],
    "analog.noise-in-analog": ["热噪声", "闪烁噪声", "Thermal Noise", "Flicker Noise", "1/f", "输入等效噪声", "IRN", "NEF", "kT/C", "散粒噪声", "噪声"],
    "analog.bandgap-reference": ["带隙基准", "带隙", "Bandgap", "BGR", "PTAT", "CTAT", "Brokaw", "零温度系数", "1.2V", "启动电路", "Startup"],
    "analog.ldo-regulator": ["LDO", "低压差稳压器", "线性稳压器", "PSRR", "电源抑制比", "Dropout", "压差", "负载调整率", "线性调整率"],
    "analog.layout-matching-pvt": ["版图", "Layout", "共质心", "Common Centroid", "Dummy", "虚拟管", "Guard Ring", "保护环", "Pelgrom", "失配", "Mismatch", "PEX", "寄生提取", "PVT", "Corner", "工艺角", "DRC", "LVS", "蒙特卡洛", "Monte Carlo"],

    // Vol II — PLL & Clocking
    "pll.landscape": ["时钟", "Clocking", "PLL 全景", "频率综合", "锁相环架构"],
    "pll.what-is-a-pll": ["锁相环", "PLL", "Phase-Locked Loop", "频率合成器", "Frequency Synthesizer", "倍频", "锁定", "Lock"],
    "pll.cp-pll-architecture": ["电荷泵", "Charge Pump", "CP-PLL", "二型环路", "Type-II", "环路滤波器", "Loop Filter", "LPF"],
    "pll.divider-and-pfd": ["分频器", "鉴频鉴相器", "PFD", "Divider", "死区", "Dead Zone", "双模分频器", "MMD", "Prescaler", "预分频"],
    "pll.vco-phase-noise": ["压控振荡器", "VCO", "LC-VCO", "Ring VCO", "环振", "Leeson", "利森公式", "ISF", "Hajimiri", "品质因数", "LC Tank", "相噪"],
    "pll.phase-noise-and-jitter": ["相位噪声", "相噪", "Phase Noise", "抖动", "Jitter", "积分抖动", "dBc/Hz", "RMS Jitter", "周期抖动"],
    "pll.loop-dynamics-stability": ["环路动力学", "阻尼因子", "Damping", "zeta", "自然频率", "相位裕度", "闭环传递函数", "锁定时间", "Lock Time", "建立时间"],
    "pll.loop-bandwidth-tradeoff": ["环路带宽", "Loop Bandwidth", "最佳带宽", "带宽权衡", "带内噪声", "带外噪声", "In-band", "Out-of-band"],
    "pll.reference-spurs": ["参考杂散", "杂散", "Spur", "Spurs", "电流失配", "漏电", "Leakage", "电荷注入", "Charge Sharing"],
    "pll.fractional-n-sigma-delta": ["小数分频", "Fractional-N", "Frac-N", "MASH", "量化噪声", "Sigma-Delta", "DSM", "分数杂散"],
    "pll.adpll-architecture": ["全数字锁相环", "ADPLL", "All-Digital PLL", "数字PLL"],
    "pll.tdc-fundamentals": ["时间数字转换器", "TDC", "游标", "Vernier", "时间量化", "延迟链", "GRO", "Time-to-Digital"],
    "pll.dco-design": ["数控振荡器", "DCO", "变容管阵列", "MOM Cap", "抖动调制", "Dithering", "调谐字"],
    "pll.digital-loop-filter": ["数字环路滤波器", "DLF", "PI 控制器", "IIR", "定点数", "定点化", "Z域"],
    "pll.background-calibration": ["后台校准", "Background Calibration", "LMS", "DTC", "增益校准", "非线性校准"],
    "pll.injection-locking": ["注入锁定", "Injection Locking", "ILCM", "ILRO", "Adler", "锁相倍频"],
    "pll.frontier-clocking": ["亚采样", "Sub-Sampling", "SSPLL", "BBPLL", "Bang-Bang", "MDLL", "前沿时钟"],
    "pll.modeling-verification": ["行为级建模", "Verilog-A", "PSS", "PNOISE", "SpectreRF", "事件驱动"],

    // Vol III — Data Converters (ADC / DAC)
    "adc.landscape": ["ADC 分类", "数据转换器全景", "选型", "模数转换器"],
    "adc.what-is-an-adc": ["模数转换器", "ADC", "Analog-to-Digital", "数据转换", "数字化"],
    "adc.sampling-quantization": ["采样", "混叠", "量化", "Sampling", "Aliasing", "Quantization", "Nyquist", "奈奎斯特", "SQNR", "6.02N+1.76"],
    "adc.snr-enob-metrics": ["有效位数", "ENOB", "SNR", "SNDR", "SINAD", "SFDR", "THD", "动态性能", "FFT"],
    "adc.sample-and-hold": ["采样保持", "Sample and Hold", "S/H", "T/H", "Track and Hold", "自举开关", "Bootstrapped", "底板采样", "Bottom-Plate", "电荷注入", "时钟馈通", "导通电阻"],
    "adc.comparator-design": ["比较器", "动态比较器", "StrongARM", "Double-Tail", "双尾比较器", "Kickback", "回踢噪声", "亚稳态", "Metastability", "再生时间"],
    "adc.sar-architecture": ["逐次逼近", "SAR", "CDAC", "电容阵列", "二分搜索", "Binary Search", "单调开关", "Monotonic", "MCS", "异步SAR"],
    "adc.pipeline-architecture": ["流水线", "Pipeline", "MDAC", "余量放大器", "1.5-bit", "冗余", "级间增益误差", "Residue"],
    "adc.flash-architecture": ["闪烁式", "全并行", "Flash ADC", "温度计码", "Thermometer", "气泡误差", "Bubble Error"],
    "adc.sigma-delta-architecture": ["过采样", "噪声整形", "Oversampling", "OSR", "Noise Shaping", "Sigma-Delta", "Delta-Sigma", "DSM", "NTF", "STF", "CIFF", "CIFB", "连续时间", "CT-DSM", "调制器"],
    "adc.interleaving": ["时间交织", "Time-Interleaved", "TI-ADC", "通道失配", "偏移失配", "增益失配", "时序偏斜", "Timing Skew"],
    "adc.calibration-dnl-inl": ["微分非线性", "积分非线性", "DNL", "INL", "静态线性度", "失码", "Missing Code", "直方图", "码密度", "数字校准"],
    "adc.dac-and-reference": ["数模转换器", "DAC", "电流舵", "Current-Steering", "R-2R", "分段", "Segmented", "DEM", "动态元件匹配", "基准缓冲器", "Reference Buffer"],
    "adc.high-speed-gsps": ["高速ADC", "GS/s", "孔径抖动", "Aperture Jitter", "时钟抖动"],
    "adc.low-power-iot": ["低功耗", "IoT", "Walden FoM", "Schreier FoM", "kT/C", "功耗边界"],
    "adc.hybrid-architectures": ["混合架构", "Hybrid ADC", "Noise-Shaping SAR", "NS-SAR", "Pipelined-SAR", "Zoom ADC"],
    "adc.frontier-converters": ["前沿ADC", "VCO-Based ADC", "时间域ADC", "Murmann", "FoM"],
    "adc.modeling-verification": ["相干采样", "Coherent Sampling", "窗函数", "Windowing", "Hann", "行为级建模"],

    // Vol IV — RF Front-Ends
    "rf.landscape": ["射频", "RF", "收发机", "Transceiver", "无线", "通信前端"],
    "rf.impedance-matching-smith": ["史密斯圆图", "Smith Chart", "史密斯", "阻抗匹配", "Impedance Matching", "S参数", "S-Parameter", "S11", "S21", "反射系数", "VSWR", "驻波比", "L型匹配", "共轭匹配", "50 Ohm"],
    "rf.passive-rlc-onchip": ["螺旋电感", "片上电感", "Spiral Inductor", "变压器", "Transformer", "巴伦", "Balun", "品质因数", "SRF", "自谐振频率", "趋肤效应", "Skin Effect", "衬底损耗"],
    "rf.noise-figure-friis": ["噪声系数", "Noise Figure", "NF", "Noise Factor", "Friis", "弗里斯公式", "级联噪声", "灵敏度", "Sensitivity", "MDS", "-174 dBm/Hz"],
    "rf.linearity-hd-iip3": ["非线性", "线性度", "IIP3", "OIP3", "IP3", "P1dB", "1dB压缩点", "三阶交调", "IM3", "谐波失真", "HD2", "HD3", "SFDR", "双音测试", "Two-Tone"],
    "rf.lna-design": ["低噪声放大器", "LNA", "源极电感退化", "Inductive Degeneration", "CS-LNA", "CG-LNA", "噪声抵消", "Noise Cancelling"],
    "rf.mixers-downconversion": ["混频器", "Mixer", "吉尔伯特", "Gilbert Cell", "无源混频器", "Passive Mixer", "下变频", "上变频", "镜像抑制", "Image Rejection", "Hartley", "Weaver"],
    "rf.lo-phase-noise-mixing": ["倒易混频", "Reciprocal Mixing", "阻塞", "Blocker", "邻道干扰", "本振相噪", "LO"],
    "rf.power-amplifiers": ["功率放大器", "PA", "Power Amplifier", "Class A", "Class AB", "Class B", "Class C", "Class E", "Class F", "PAE", "附加效率", "Load-Pull", "负载牵引", "DPD"],
    "rf.transceiver-architectures": ["零中频", "Zero-IF", "Direct Conversion", "超外差", "Superheterodyne", "Low-IF", "低中频", "Direct-RF", "直流失调", "DC Offset", "IQ 失配", "LO 泄漏"],
    "rf.link-budget-system": ["链路预算", "Link Budget", "EVM", "误差矢量幅度", "路径损耗", "Path Loss", "天线"],
    "rf.frontier-mmwave": ["毫米波", "mmWave", "相控阵", "Phased Array", "波束成形", "Beamforming", "Doherty", "多赫蒂", "Outphasing"],

    // Vol V — Digital & Mixed-Signal Systems
    "digital.landscape": ["数字IC", "数字芯片", "SoC", "PPA", "功耗性能面积", "前端后端"],
    "digital.cmos-inverter-delay": ["反相器", "Inverter", "逻辑努力", "Logical Effort", "FO4", "动态功耗", "CV2f", "静态功耗", "漏电功耗", "短路功耗", "Elmore"],
    "digital.static-timing-analysis": ["静态时序分析", "STA", "建立时间", "保持时间", "Setup", "Hold", "Slack", "裕量", "关键路径", "Critical Path", "OCV", "AOCV", "POCV", "WNS", "TNS"],
    "digital.clock-tree-cdc": ["时钟树综合", "CTS", "H-Tree", "Clock Skew", "时钟偏斜", "跨时钟域", "CDC", "亚稳态", "Metastability", "MTBF", "两级同步器", "异步FIFO", "Async FIFO", "格雷码", "Gray Code"],
    "digital.interconnect-rc-crosstalk": ["互连", "RC延迟", "Elmore Delay", "串扰", "Crosstalk", "耦合电容", "中继器", "Repeater", "电迁移", "EM", "天线效应"],
    "digital.power-integrity-ir-drop": ["供电网络", "PDN", "电源完整性", "IR Drop", "压降", "地弹", "Ground Bounce", "Ldi/dt", "去耦电容", "Decap", "电源门控", "Power Gating", "UPF"],
    "digital.memory-sram-basics": ["SRAM", "6T", "存储单元", "静态噪声容限", "SNM", "蝴蝶曲线", "Butterfly Curve", "灵敏放大器", "Sense Amp", "字线", "位线"],
    "digital.high-speed-io-channels": ["高速接口", "信道损耗", "Channel Loss", "插入损耗", "S21", "码间干扰", "ISI", "脉冲响应", "Pulse Response", "眼图", "Eye Diagram", "NRZ", "PAM4"],
    "digital.serdes-equalization": ["SerDes", "串行器解串器", "均衡", "Equalization", "FFE", "前馈均衡", "CTLE", "连续时间线性均衡", "DFE", "判决反馈均衡", "眼图", "Eye Diagram", "开眼", "PRBS"],
    "digital.cdr-link-clocking": ["时钟数据恢复", "CDR", "Alexander", "Bang-Bang", "抖动传递", "JTRAN", "抖动容限", "JTOL", "抖动产生", "JGEN", "相位插值器"],
    "digital.rtl-to-gds-flow": ["数字后端", "RTL-to-GDS", "综合", "Synthesis", "布局布线", "P&R", "Place and Route", "Floorplan", "MCMM", "DRC", "LVS", "Sign-Off", "签核", "流片", "Tapeout"],
    "digital.ams-soc-verification": ["数模混合验证", "AMS", "SV-RNM", "Real Number Modeling", "实数建模", "DFT", "可测性设计", "Scan Chain", "扫描链", "BIST", "ATPG", "UVM", "签核"],

    // Key Foundation Micro-Slices
    "foundations.bode-magnitude-phase": ["波特图", "伯德图", "Bode", "相位裕度", "Phase Margin"],
    "foundations.laplace-poles-zeros": ["拉普拉斯", "极点", "零点", "s域", "Laplace", "Pole", "Zero"],
    "foundations.z-transform-delay-intuition": ["Z变换", "单位圆", "离散时间"],
    "foundations.fourier-spectrum-tones": ["傅里叶", "FFT", "频谱", "Fourier"],
    "foundations.thermal-noise-ktc": ["kT/C", "热噪声", "Johnson", "Nyquist Noise"],
    "foundations.flicker-noise-corner": ["1/f", "闪烁噪声", "粉红噪声", "Flicker"],
    "foundations.cascode-output-resistance": ["共源共栅", "Cascode", "输出阻抗"],
    "foundations.metastability": ["亚稳态", "Metastability", "MTBF"],
    "foundations.setup-hold-time": ["建立时间", "保持时间", "Setup", "Hold"],
    "foundations.device-mismatch": ["Pelgrom", "失配", "Mismatch"],
    "foundations.lc-tank-resonance-q": ["LC谐振", "品质因数", "Q值", "LC Tank"],
    "foundations.oscillation-barkhausen-startup": ["巴克豪森", "Barkhausen", "起振条件"],
    "foundations.switch-charge-injection": ["电荷注入", "时钟馈通", "Charge Injection", "Clock Feedthrough"],
    "foundations.sampling-aliasing-fold": ["奈奎斯特", "Nyquist", "混叠", "Aliasing"],
    "foundations.quantization-noise-floor": ["量化噪声", "SQNR", "Quantization"],
    "foundations.noise-shaping-intuition": ["噪声整形", "Noise Shaping", "过采样"],
  };

  function norm(s) {
    return String(s || "").toLowerCase().trim().replace(/\s+/g, " ");
  }

  function compact(s) {
    return norm(s).replace(/[\s\-_/.·()（）,:：]+/g, "");
  }

  function buildIndex(data, lessons) {
    const entries = [];
    const fullLessons = (lessons && lessons.fullLessons) || {};
    const zhMicro = (lessons && lessons.zhMicro) || {};
    const expCards = (lessons && lessons.experienceCards) || [];
    const expByNode = {};
    expCards.forEach(ec => {
      (ec.nodes || []).forEach(nid => {
        if (!expByNode[nid]) expByNode[nid] = [];
        expByNode[nid].push(ec);
      });
    });

    (data.nodes || []).forEach(n => {
      const fl = fullLessons[n.id] || {};
      const nodeExps = expByNode[n.id] || [];
      const expKeywords = [];
      const expText = [];
      nodeExps.forEach(ec => {
        (ec.keywords || []).forEach(kw => expKeywords.push(kw));
        expText.push(ec.title_zh || "", ec.title_en || "", ec.symptom_zh || "", ec.symptom_en || "");
      });
      const aliases = (ALIASES[n.id] || []).concat(expKeywords);
      const symbols = (n.symbols || []).map(s => (typeof s === "string" ? s : `${s.symbol || ""} ${s.meaning || ""}`.trim())).filter(Boolean);
      const extraText = [fl.tagline, fl.subtitle, n.domain, `stage ${n.stage}`, expText.join(" ")].filter(Boolean).join(" ");
      entries.push({
        kind: "node",
        id: n.id,
        item: n,
        domain: n.domain,
        stage: n.stage,
        title_zh: n.title_zh || "",
        title_en: n.title_en || "",
        aliases,
        symbols,
        normTitleZh: norm(n.title_zh),
        normTitleEn: norm(n.title_en),
        compactTitleZh: compact(n.title_zh),
        compactTitleEn: compact(n.title_en),
        normId: norm(n.id),
        normAliases: aliases.map(a => ({ raw: a, n: norm(a), c: compact(a) })),
        normSymbols: symbols.map(s => ({ raw: s, n: norm(s), c: compact(s) })),
        normExtra: norm(extraText),
      });
    });

    (data.micro || []).forEach(m => {
      const zm = zhMicro[m.id] || {};
      const aliases = ALIASES[m.id] || [];
      const extraText = [zm.summary, zm.tagline, (m.serves || []).join(" ")].filter(Boolean).join(" ");
      entries.push({
        kind: "micro",
        id: m.id,
        item: m,
        domain: "micro",
        minutes: m.minutes,
        title_zh: m.title_zh || m.title || "",
        title_en: m.title_en || m.title || "",
        aliases,
        symbols: [],
        normTitleZh: norm(m.title_zh || m.title),
        normTitleEn: norm(m.title_en || m.title),
        compactTitleZh: compact(m.title_zh || m.title),
        compactTitleEn: compact(m.title_en || m.title),
        normId: norm(m.id),
        normAliases: aliases.map(a => ({ raw: a, n: norm(a), c: compact(a) })),
        normSymbols: [],
        normExtra: norm(extraText),
      });
    });

    return entries;
  }

  function scoreEntry(entry, qNorm, qCompact, tokens) {
    let score = 0;
    let matchedAlias = "";

    // Whole-query matching (highest precision)
    if (entry.normTitleZh === qNorm || entry.normTitleEn === qNorm || entry.normId === qNorm) {
      score = Math.max(score, 140);
    } else if (entry.compactTitleZh === qCompact || entry.compactTitleEn === qCompact) {
      score = Math.max(score, 130);
    }

    if (entry.normTitleZh.startsWith(qNorm) || entry.normTitleEn.startsWith(qNorm)) {
      score = Math.max(score, 100);
    } else if (entry.normTitleZh.includes(qNorm) || entry.normTitleEn.includes(qNorm)) {
      score = Math.max(score, 78);
    } else if (qCompact.length >= 2 && (entry.compactTitleZh.includes(qCompact) || entry.compactTitleEn.includes(qCompact))) {
      score = Math.max(score, 72);
    }

    for (let i = 0; i < entry.normAliases.length; i++) {
      const al = entry.normAliases[i];
      const rankBoost = Math.max(0, 8 - i);
      if (al.n === qNorm || (qCompact.length >= 2 && al.c === qCompact)) {
        const s = 120 + rankBoost;
        if (s > score) { score = s; matchedAlias = al.raw; }
        else if (!matchedAlias) matchedAlias = al.raw;
      } else if (al.n.startsWith(qNorm) || (qCompact.length >= 2 && al.c.startsWith(qCompact))) {
        const s = 90 + Math.min(4, rankBoost);
        if (s > score) { score = s; matchedAlias = al.raw; }
        else if (!matchedAlias) matchedAlias = al.raw;
      } else if (al.n.includes(qNorm) || (qCompact.length >= 2 && al.c.includes(qCompact))) {
        const s = 66 + Math.min(4, rankBoost);
        if (s > score) { score = s; matchedAlias = al.raw; }
        else if (!matchedAlias) matchedAlias = al.raw;
      }
    }

    if (score === 0) {
      for (let i = 0; i < entry.normSymbols.length; i++) {
        const sy = entry.normSymbols[i];
        if (sy.n === qNorm || sy.c === qCompact) { score = 60; break; }
        if (sy.n.includes(qNorm) || (qCompact.length >= 2 && sy.c.includes(qCompact))) { score = 46; break; }
      }
    }

    if (score === 0 && entry.normId.includes(qNorm)) {
      score = 44;
    }

    if (score === 0 && entry.normExtra.includes(qNorm)) {
      score = 26;
    }

    // Multi-token AND match (e.g. "smith match", "sar cap", "pll 带宽")
    if (score === 0 && tokens.length > 1) {
      const blob = [
        entry.normTitleZh,
        entry.normTitleEn,
        entry.normId,
        entry.normAliases.map(a => a.n).join(" "),
        entry.normSymbols.map(s => s.n).join(" "),
        entry.normExtra,
      ].join(" ");
      const cBlob = compact(blob);
      const allHit = tokens.every(tok => blob.includes(tok) || (compact(tok).length >= 2 && cBlob.includes(compact(tok))));
      if (allHit) {
        score = 52;
        const firstAlias = entry.normAliases.find(a => tokens.some(tok => a.n.includes(tok)));
        if (firstAlias) matchedAlias = firstAlias.raw;
      }
    }

    if (score <= 0) return null;

    // Slight tie-breaker favoring concept lessons over micro-slices unless exact match
    const finalScore = score + (entry.kind === "node" ? 6 : 0);
    return {
      kind: entry.kind,
      id: entry.id,
      item: entry.item,
      domain: entry.domain,
      score: finalScore,
      matchedAlias,
    };
  }

  function search(index, query, limit) {
    const qNorm = norm(query);
    if (!qNorm) return [];
    const qCompact = compact(qNorm);
    const tokens = qNorm.split(" ").filter(Boolean);
    const out = [];
    for (let i = 0; i < index.length; i++) {
      const hit = scoreEntry(index[i], qNorm, qCompact, tokens);
      if (hit) out.push(hit);
    }
    out.sort((a, b) => b.score - a.score || (a.kind === "node" ? -1 : 1) - (b.kind === "node" ? -1 : 1) || a.id.localeCompare(b.id));
    return out.slice(0, limit || 14);
  }

  // ---------- Browser UI Helpers ----------
  function escHtml(s) {
    return String(s == null ? "" : s)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function renderResultItem(hit, idx, optPrefix, ctx, I) {
    const activeClass = idx === 0 ? " active" : "";
    const optId = `${optPrefix}-opt-${idx}`;
    const primary = I.titleOf(hit.item);
    const secondary = I.subTitleOf(hit.item);
    const showAlias = hit.matchedAlias
      && !norm(primary).includes(norm(hit.matchedAlias))
      && !norm(secondary).includes(norm(hit.matchedAlias));
    const aliasTag = showAlias
      ? `<span class="search-alias">${I.t("术语", "Term")}: ${escHtml(hit.matchedAlias)}</span>`
      : "";

    if (hit.kind === "node") {
      const st = ctx && ctx.getNodeStatus ? ctx.getNodeStatus(hit.id) : "unseen";
      return `<button type="button" role="option" id="${optId}" aria-selected="${idx === 0 ? "true" : "false"}" class="search-item${activeClass}" data-idx="${idx}" data-kind="node" data-id="${escHtml(hit.id)}">
        <span class="search-item-main">
          <span class="search-item-title"><span class="dot ${st}"></span>${escHtml(primary)}${aliasTag}</span>
          ${secondary && secondary !== primary ? `<span class="search-item-sub">${escHtml(secondary)}</span>` : ""}
        </span>
        <span class="search-meta"><span class="domain-tag" data-d="${escHtml(hit.domain)}" style="font-size:10.5px;padding:1px 7px 1px 6px">${escHtml(hit.domain.toUpperCase())}</span></span>
      </button>`;
    }

    const done = ctx && ctx.isMicroMastered && ctx.isMicroMastered(hit.id);
    return `<button type="button" role="option" id="${optId}" aria-selected="${idx === 0 ? "true" : "false"}" class="search-item${activeClass}" data-idx="${idx}" data-kind="micro" data-id="${escHtml(hit.id)}">
      <span class="search-item-main">
        <span class="search-item-title"><span class="dot ${done ? "mastered" : ""}"></span>${escHtml(primary)}${aliasTag}</span>
        ${secondary && secondary !== primary ? `<span class="search-item-sub">${escHtml(secondary)}</span>` : ""}
      </span>
      <span class="search-meta">${I.t("微切片", "Micro")} · ${hit.item.minutes}m</span>
    </button>`;
  }

  function attachWidget(inputEl, boxEl, opts) {
    if (!inputEl || !boxEl) return null;
    const I = window.SiliconI18n || { isEn: () => false, t: zh => zh, titleOf: x => x.title_zh || x.title_en || x.id, subTitleOf: x => x.title_en || "" };
    const index = opts.index;
    const ctx = opts.ctx;
    const listId = boxEl.id || ("sp-search-list-" + Math.random().toString(36).slice(2, 7));
    boxEl.id = listId;
    boxEl.setAttribute("role", "listbox");
    inputEl.setAttribute("role", "combobox");
    inputEl.setAttribute("aria-autocomplete", "list");
    inputEl.setAttribute("aria-controls", listId);
    inputEl.setAttribute("aria-expanded", "false");

    let currentHits = [];
    let activeIdx = -1;

    function setActive(idx) {
      const items = boxEl.querySelectorAll(".search-item");
      if (!items.length) {
        activeIdx = -1;
        inputEl.removeAttribute("aria-activedescendant");
        return;
      }
      activeIdx = ((idx % items.length) + items.length) % items.length;
      items.forEach((el, i) => {
        const isAct = i === activeIdx;
        el.classList.toggle("active", isAct);
        el.setAttribute("aria-selected", isAct ? "true" : "false");
        if (isAct) {
          inputEl.setAttribute("aria-activedescendant", el.id);
          if (el.scrollIntoView) el.scrollIntoView({ block: "nearest" });
        }
      });
    }

    function openHit(hit) {
      if (!hit) return;
      closeBox();
      if (opts.onBeforeOpen) opts.onBeforeOpen(hit);
      if (hit.kind === "node") {
        if (opts.onSelectNode) opts.onSelectNode(hit.id);
        else location.hash = "#lesson/" + hit.id;
      } else {
        if (opts.onSelectMicro) opts.onSelectMicro(hit.id);
        else if (window.SiliconLesson) window.SiliconLesson.openMicroDrawer(hit.id, ctx);
      }
    }

    function closeBox() {
      boxEl.classList.remove("open");
      inputEl.setAttribute("aria-expanded", "false");
      inputEl.removeAttribute("aria-activedescendant");
      activeIdx = -1;
    }

    function renderQuery(q) {
      const trimmed = String(q || "").trim();
      if (!trimmed) {
        currentHits = [];
        if (opts.keepOpenOnEmpty && opts.renderEmpty) {
          boxEl.innerHTML = opts.renderEmpty();
          boxEl.classList.add("open");
          inputEl.setAttribute("aria-expanded", "true");
          if (opts.bindEmpty) opts.bindEmpty(boxEl);
        } else {
          boxEl.innerHTML = "";
          closeBox();
        }
        return;
      }
      currentHits = search(index, trimmed, opts.limit || 14);
      if (!currentHits.length) {
        boxEl.innerHTML = `<div class="search-empty">${I.t(
          `没有找到“${escHtml(trimmed)}”，试试中英文术语如 Miller / 米勒、Smith Chart、SAR、gm/Id、STA。`,
          `No matches for "${escHtml(trimmed)}". Try terms like Miller, Smith Chart, Phase Noise, SAR, gm/Id, or STA.`
        )}</div>`;
        boxEl.classList.add("open");
        inputEl.setAttribute("aria-expanded", "true");
        activeIdx = -1;
        inputEl.removeAttribute("aria-activedescendant");
        return;
      }
      const matchLabel = currentHits.length === 1 ? "1 match" : `${currentHits.length} matches`;
      boxEl.innerHTML = `<div class="search-count">${I.t(`共命中 ${currentHits.length} 项 · ↑↓ 选择 · Enter 直达`, `${matchLabel} · ↑↓ navigate · Enter to open`)}</div>`
        + currentHits.map((h, i) => renderResultItem(h, i, listId, ctx, I)).join("");
      boxEl.classList.add("open");
      inputEl.setAttribute("aria-expanded", "true");
      setActive(0);

      boxEl.querySelectorAll(".search-item").forEach(btn => {
        btn.addEventListener("mouseenter", () => setActive(Number(btn.getAttribute("data-idx"))));
        btn.addEventListener("click", () => {
          const i = Number(btn.getAttribute("data-idx"));
          openHit(currentHits[i]);
        });
      });
    }

    inputEl.addEventListener("input", () => renderQuery(inputEl.value));
    inputEl.addEventListener("focus", () => {
      if (inputEl.value.trim() || opts.keepOpenOnEmpty) renderQuery(inputEl.value);
    });
    inputEl.addEventListener("keydown", ev => {
      if (ev.key === "ArrowDown") {
        if (!currentHits.length) return;
        ev.preventDefault();
        if (!boxEl.classList.contains("open")) {
          boxEl.classList.add("open");
          inputEl.setAttribute("aria-expanded", "true");
        }
        setActive(activeIdx + 1);
      } else if (ev.key === "ArrowUp") {
        if (!currentHits.length) return;
        ev.preventDefault();
        setActive(activeIdx - 1);
      } else if (ev.key === "Enter") {
        if (currentHits.length) {
          ev.preventDefault();
          openHit(currentHits[activeIdx >= 0 ? activeIdx : 0]);
        }
      } else if (ev.key === "Escape") {
        if (opts.onEscape) {
          ev.preventDefault();
          opts.onEscape();
        } else if (boxEl.classList.contains("open")) {
          ev.preventDefault();
          closeBox();
        }
      }
    });

    return { renderQuery, closeBox };
  }

  // ---------- Global Quick-Search Modal (/ or Ctrl+K / Cmd+K) ----------
  let modalEl = null;
  let modalInput = null;
  let modalWidget = null;
  let globalIndex = null;
  let globalCtx = null;
  let prevFocus = null;

  function ensureModal() {
    if (modalEl) return modalEl;
    modalEl = document.createElement("div");
    modalEl.className = "search-modal-backdrop";
    modalEl.id = "sp-search-modal";
    modalEl.setAttribute("role", "dialog");
    modalEl.setAttribute("aria-modal", "true");
    modalEl.setAttribute("aria-label", "Search concepts");
    modalEl.innerHTML = `
      <div class="search-modal">
        <div class="search-modal-head">
          <input type="search" class="search-input search-modal-input" id="sp-modal-search" autocomplete="off" spellcheck="false">
          <button type="button" class="search-modal-close" id="sp-modal-close" aria-label="Close">Esc</button>
        </div>
        <div class="search-modal-results" id="sp-modal-results"></div>
      </div>`;
    document.body.appendChild(modalEl);

    modalEl.addEventListener("click", ev => {
      if (ev.target === modalEl) closeModal();
    });
    modalEl.querySelector("#sp-modal-close").addEventListener("click", closeModal);

    modalInput = modalEl.querySelector("#sp-modal-search");
    const resultsEl = modalEl.querySelector("#sp-modal-results");
    modalWidget = attachWidget(modalInput, resultsEl, {
      index: globalIndex,
      ctx: globalCtx,
      limit: 16,
      keepOpenOnEmpty: true,
      onBeforeOpen: closeModal,
      onEscape: closeModal,
      renderEmpty() {
        const I = window.SiliconI18n || { isEn: () => false, t: zh => zh };
        const hot = I.isEn()
          ? ["Miller", "Smith Chart", "Phase Noise", "SAR", "gm/Id", "IIP3", "TDC", "LDO", "Setup", "Eye Diagram"]
          : ["米勒 / Miller", "史密斯圆图", "相位噪声", "SAR", "gm/Id", "IIP3", "TDC", "LDO", "建立时间", "眼图"];
        return `<div class="search-modal-tips">
          <div class="search-count">${I.t("热门中英双查关键词（点击即搜）", "Popular bilingual terms (click to search)")}</div>
          <div class="search-suggest" style="margin-top:8px">${hot.map(t => {
            const q = t.includes(" / ") ? t.split(" / ")[0] : t;
            return `<button type="button" data-modal-chip="${escHtml(q)}">${escHtml(t)}</button>`;
          }).join("")}</div>
          <p class="search-kbd-hint">${I.t("提示：任意页面按 <code>/</code> 或 <code>⌘K</code> / <code>Ctrl+K</code> 随时呼出搜索，<code>↑↓</code> 选择，<code>Enter</code> 直达课程或微切片。", "Tip: Press <code>/</code> or <code>⌘K</code> / <code>Ctrl+K</code> anywhere to search, <code>↑↓</code> to navigate, <code>Enter</code> to jump.")}</p>
        </div>`;
      },
      bindEmpty(boxEl) {
        boxEl.querySelectorAll("[data-modal-chip]").forEach(btn => {
          btn.addEventListener("click", () => {
            modalInput.value = btn.getAttribute("data-modal-chip");
            modalInput.dispatchEvent(new Event("input"));
            modalInput.focus();
          });
        });
      },
    });
    return modalEl;
  }

  function openModal(initialQuery) {
    if (!globalIndex) return;
    prevFocus = document.activeElement;
    ensureModal();
    const I = window.SiliconI18n || { isEn: () => false, t: zh => zh };
    modalEl.setAttribute("aria-label", I.t("站内中英双查搜索", "Search SiliconPath concepts"));
    modalInput.placeholder = I.t(
      "输入节点标题、术语或符号（如 Miller / 米勒、Smith Chart、眼图、gm/Id）…",
      "Search titles, terms, or symbols (e.g., Miller, Smith Chart, Phase Noise, gm/Id)…"
    );
    modalEl.classList.add("open");
    if (typeof initialQuery === "string") modalInput.value = initialQuery;
    modalWidget.renderQuery(modalInput.value);
    setTimeout(() => { modalInput.focus(); modalInput.select(); }, 10);
  }

  function closeModal() {
    if (!modalEl || !modalEl.classList.contains("open")) return;
    modalEl.classList.remove("open");
    if (prevFocus && typeof prevFocus.focus === "function" && prevFocus.isConnected) {
      prevFocus.focus();
    }
  }

  let shortcutsBound = false;
  function initGlobal(data, lessons, ctx) {
    globalIndex = buildIndex(data, lessons);
    globalCtx = ctx;
    if (typeof document === "undefined") return globalIndex;

    const trigger = document.getElementById("global-search-btn");
    if (trigger && !trigger.dataset.bound) {
      trigger.dataset.bound = "1";
      trigger.addEventListener("click", () => openModal());
    }

    if (!shortcutsBound) {
      shortcutsBound = true;
      document.addEventListener("keydown", ev => {
        const tag = ev.target && ev.target.tagName;
        const inField = tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT" || (ev.target && ev.target.isContentEditable);
        if ((ev.metaKey || ev.ctrlKey) && ev.key.toLowerCase() === "k") {
          ev.preventDefault();
          if (modalEl && modalEl.classList.contains("open")) closeModal();
          else openModal();
        } else if (ev.key === "/" && !ev.metaKey && !ev.ctrlKey && !ev.altKey && !inField) {
          ev.preventDefault();
          openModal();
        } else if (ev.key === "Escape" && modalEl && modalEl.classList.contains("open")) {
          ev.preventDefault();
          closeModal();
        }
      });
    }
    try {
      const initQ = new URLSearchParams(location.search || "").get("q");
      if (initQ) setTimeout(() => openModal(initQ), 40);
    } catch (e) {}
    return globalIndex;
  }

  const api = { ALIASES, buildIndex, search, attachWidget, initGlobal, openModal, closeModal };
  if (typeof window !== "undefined") window.SiliconSearch = api;
  if (typeof module !== "undefined") module.exports = api;
})();
