#!/usr/bin/env python3
"""Normalize IC engineering terminology across SiliconPath.

Prefers authentic, industry-standard English IC terms & acronyms over
forced literal Chinese calques (硬翻译), while protecting math spans ($...$),
URLs, file paths, and node IDs.
"""
import glob
import json
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent

# 1. Canonical engineer-natural titles for all 72 concept nodes
NODE_TITLES = {
    # Analog (12)
    "analog.landscape": "模拟 IC 全景与设计方法",
    "analog.mos-physics-biasing": "MOS 器件物理与工作区",
    "analog.single-stage-amplifiers": "单级放大器：CS、CG 与 Source Follower",
    "analog.current-mirrors": "Current Mirror 与偏置网络",
    "analog.differential-pairs": "差分对与 CMRR",
    "analog.noise-in-analog": "模拟噪声分析与 Input-Referred Noise",
    "analog.feedback-stability": "负反馈、Phase Margin 与稳定性",
    "analog.ota-and-opamp": "OTA 与两级 Miller Op-Amp",
    "analog.bandgap-reference": "Bandgap 基准源与温度补偿",
    "analog.ldo-regulator": "LDO 稳压器与 PSRR",
    "analog.gmid-methodology": "gm/Id 方法学与 Transistor Sizing",
    "analog.layout-matching-pvt": "模拟 Layout 匹配、PEX 与 PVT Sign-Off",
    # PLL (18)
    "pll.landscape": "PLL 全景与 Clocking 分类",
    "pll.what-is-a-pll": "PLL 到底在做什么",
    "pll.phase-noise-and-jitter": "Phase Noise 与 Jitter",
    "pll.divider-and-pfd": "Divider 与 PFD 基础",
    "pll.loop-dynamics-stability": "Loop Dynamics 与稳定性",
    "pll.cp-pll-architecture": "Charge-Pump PLL (CP-PLL) 架构",
    "pll.vco-phase-noise": "VCO Phase Noise 机制",
    "pll.loop-bandwidth-tradeoff": "Loop Bandwidth 权衡",
    "pll.reference-spurs": "Reference Spur 与非理想效应",
    "pll.fractional-n-sigma-delta": "Fractional-N 与 Sigma-Delta 调制",
    "pll.adpll-architecture": "ADPLL 架构",
    "pll.tdc-fundamentals": "TDC 时间量化原理",
    "pll.dco-design": "DCO 设计与调谐分辨率",
    "pll.digital-loop-filter": "DLF 数字环路滤波器",
    "pll.background-calibration": "Background Calibration 后台校准",
    "pll.injection-locking": "Injection Locking 注入锁定",
    "pll.modeling-verification": "PLL 行为级建模与验证",
    "pll.frontier-clocking": "前沿 Clocking：SSPLL 与 BBPLL",
    # ADC (18)
    "adc.landscape": "ADC 全景与架构分类",
    "adc.what-is-an-adc": "ADC 到底在做什么",
    "adc.sampling-quantization": "Sampling、Aliasing 与 Quantization",
    "adc.snr-enob-metrics": "SNR、SNDR、SFDR 与 ENOB",
    "adc.sample-and-hold": "Sample-and-Hold 与 Bootstrapped Switch",
    "adc.comparator-design": "StrongARM 动态 Comparator 设计",
    "adc.flash-architecture": "Flash ADC 架构",
    "adc.sar-architecture": "SAR ADC 与 CDAC 架构",
    "adc.dac-and-reference": "Segmented DAC 与 Reference 驱动",
    "adc.calibration-dnl-inl": "DNL、INL 与数字 Calibration",
    "adc.pipeline-architecture": "Pipeline ADC 与 1.5-bit MDAC",
    "adc.interleaving": "Time-Interleaved ADC (TI-ADC)",
    "adc.high-speed-gsps": "GS/s 高速 ADC 与 Aperture Jitter",
    "adc.sigma-delta-architecture": "Sigma-Delta ADC 与 Noise Shaping",
    "adc.hybrid-architectures": "Hybrid ADC 与 Noise-Shaping SAR",
    "adc.low-power-iot": "超低功耗 SAR 与 kT/C 边界",
    "adc.modeling-verification": "Coherent Sampling 与 ADC 建模验证",
    "adc.frontier-converters": "前沿 ADC：FoM 边界与 VCO-Based ADC",
    # RF (12)
    "rf.landscape": "RF 前端全景与 Transceiver 指标",
    "rf.impedance-matching-smith": "阻抗匹配、S 参数与 Smith Chart",
    "rf.passive-rlc-onchip": "片上 Spiral Inductor、Transformer 与 Q 值",
    "rf.noise-figure-friis": "Noise Figure 与 Friis 级联预算",
    "rf.linearity-hd-iip3": "非线性、P1dB 与 IIP3",
    "rf.lna-design": "LNA 设计与源极电感 Degeneration",
    "rf.mixers-downconversion": "Mixer、Image 抑制与 LO 驱动",
    "rf.lo-phase-noise-mixing": "Reciprocal Mixing、Blocker 与 LO 相噪",
    "rf.power-amplifiers": "RF PA：工作类别、效率与 Load-Pull",
    "rf.transceiver-architectures": "Transceiver 架构：Zero-IF、Low-IF 与 Direct-RF",
    "rf.link-budget-system": "RF Link Budget、EVM 与系统协同",
    "rf.frontier-mmwave": "mmWave Phased Array 与 Doherty PA",
    # Digital & Systems (12)
    "digital.landscape": "数字 SoC 全景：PPA 与 RTL-to-GDSII",
    "digital.cmos-inverter-delay": "CMOS 门延迟、Logical Effort 与功耗",
    "digital.interconnect-rc-crosstalk": "互连 RC 延迟、Crosstalk 与 Repeater",
    "digital.static-timing-analysis": "STA 静态时序分析：Setup、Hold 与 Slack",
    "digital.clock-tree-cdc": "CTS 时钟树、Skew/Jitter 与 CDC",
    "digital.power-integrity-ir-drop": "PDN 供电完整性：IR Drop、L·di/dt 与 Decap",
    "digital.memory-sram-basics": "6T SRAM Bitcell、SNM 与 Sense Amp",
    "digital.high-speed-io-channels": "高速 Channel 损耗、ISI 与 Pulse Response",
    "digital.serdes-equalization": "SerDes 均衡：TX FFE、RX CTLE 与 DFE",
    "digital.cdr-link-clocking": "CDR 时钟数据恢复、JTRAN 与 JTOL",
    "digital.rtl-to-gds-flow": "RTL-to-GDSII：Synthesis、P&R、MCMM STA 与 Sign-Off",
    "digital.ams-soc-verification": "AMS SoC 协同验证、SV-RNM 与 DFT Sign-Off",
}

# 2. Canonical engineer-natural titles for micro-nodes
MICRO_TITLES = {
    "foundations.cascode-output-resistance": "Cascode 输出阻抗倍增",
    "foundations.differential-pair-gain": "差分对增益与 CMRR",
    "foundations.current-mirror-matching": "Current Mirror 与 Mismatch",
    "foundations.comparator-regeneration": "Comparator 正反馈 Regeneration",
    "foundations.switch-charge-injection": "开关 Charge Injection 与 Clock Feedthrough",
    "foundations.capacitor-array-dac": "CDAC 电容阵列权重",
    "foundations.bode-magnitude-phase": "Bode 图与 Phase Margin",
    "foundations.laplace-poles-zeros": "Laplace 极零点（Poles & Zeros）",
    "foundations.fourier-spectrum-tones": "Fourier 频谱与调制 Spur",
    "foundations.sampling-aliasing-fold": "Nyquist 采样与 Aliasing 折叠",
    "foundations.noise-shaping-intuition": "一阶 Noise Shaping 直觉",
    "foundations.flicker-noise-corner": "1/f Flicker Noise 与 Corner 频率",
    "foundations.flip-flops": "Flip-Flop (DFF) 触发器",
    "foundations.finite-state-machine": "FSM 有限状态机",
    "foundations.setup-hold-time": "Setup Time 与 Hold Time",
    "foundations.metastability": "Metastability 亚稳态",
    "foundations.clock-skew": "Clock Skew 时钟偏斜",
    "foundations.pvt-variation": "PVT 波动（Process/Voltage/Temp）",
    "foundations.device-mismatch": "Pelgrom 器件 Mismatch",
    "foundations.layout-parasitics-intuition": "Layout 寄生 RC 直觉",
    "foundations.varactor-tuning-cv": "Varactor 变容管 C-V 调谐",
    "foundations.ring-oscillator-delay": "Ring Oscillator 环振延迟",
    "foundations.thevenin-equivalent": "Thevenin 戴维南等效",
}

# 3. Ordered phrase replacements (longer & more specific patterns FIRST)
PHRASE_REPLS = [
    # Blunders & extreme literal calques
    ("背景校准", "Background Calibration（后台校准）"),
    ("闪存反相器链 TDC", "Flash 反相器链 TDC"),
    ("闪存型（Flash）架构", "Flash 型并行架构"),
    ("闪存型（Flash）", "Flash 型"),
    ("器件定尺", "Transistor Sizing"),
    ("查表定尺", "查表 Sizing"),
    ("除法定尺", "除法 Sizing"),
    ("实际定尺", "实际 Sizing"),
    ("真实定尺", "真实 Sizing"),
    ("定尺过程", "Sizing 过程"),
    ("定尺流水线", "Sizing 流水线"),
    ("逻辑努力", "Logical Effort"),
    ("输入踢回噪声（Kickback Noise）", "输入 Kickback Noise"),
    ("回踢噪声（Kickback Noise）", "Kickback Noise（回馈毛刺）"),
    ("回踢噪声（Kickback）", "Kickback Noise"),
    ("踢回噪声（Kickback）", "Kickback Noise"),
    ("踢回噪声", "Kickback Noise"),
    ("回踢噪声", "Kickback Noise"),
    ("齿轮变速（Gear Shifting）", "Gear-Shifting（带宽动态切换）"),
    ("无损齿轮变速", "无损 Gear-Shifting"),
    ("齿轮变速", "Gear-Shifting"),
    ("亚二元冗余（Sub-Radix < 2）", "Sub-radix 冗余（基数 < 2）"),
    ("亚二元", "Sub-radix"),
    ("气泡误码（Bubble Error）", "Bubble Error（温度计码气泡错误）"),
    ("一颗“气泡（Bubble Error）”", "一颗 Bubble Error（气泡错误）"),
    ("气泡误码", "Bubble Error"),
    ("火花码", "Sparkle Code"),
    ("分段热码 DAC", "Segmented Thermometer DAC"),
    ("分段热码", "Segmented Thermometer Code"),
    ("温度计码（Thermometer Code）", "Thermometer Code（温度计码）"),

    # SerDes cursors vs Vernier TDC
    ("主标 Main Cursor", "Main-cursor"),
    ("前标 Pre-Cursor", "Pre-cursor"),
    ("后标 Post-Cursors", "Post-cursor"),
    ("单比特脉冲响应游标", "单比特 Pulse Response Cursor"),
    ("脉冲游标眼高", "Pulse Cursor 眼高"),
    ("信道脉冲游标", "信道 Pulse Cursor"),
    ("ISI 游标", "ISI Cursor"),
    ("主游标", "Main-cursor"),
    ("前游标", "Pre-cursor"),
    ("后游标", "Post-cursor"),
    ("前后标码间串扰（ISI）", "Pre-/Post-cursor ISI"),
    ("前后标", "Pre-/Post-cursor"),
    ("第一后标", "第一 Post-cursor"),
    ("前几个后标", "前几个 Post-cursor"),
    ("前标干扰", "Pre-cursor 干扰"),
    ("前标 ", "Pre-cursor "),
    ("后标 ", "Post-cursor "),
    ("主标 ", "Main-cursor "),
    ("拽主标", "拽 Main-cursor"),
    ("游标（Vernier）TDC", "Vernier TDC"),
    ("游标型（Vernier）TDC", "Vernier TDC"),
    ("Vernier（游标）TDC", "Vernier TDC"),
    ("游标（Vernier）延迟链", "Vernier 延迟链"),
    ("游标延迟链（Vernier）", "Vernier 延迟链"),
    ("游标 TDC", "Vernier TDC"),

    # Analog / Op-Amp / Miller / Cascode / Bandgap / LDO
    ("折叠式共源共栅（Folded-Cascode OTA）", "Folded-Cascode OTA"),
    ("折叠式共源共栅（Folded-Cascode）OTA", "Folded-Cascode OTA"),
    ("折叠式共源共栅", "Folded-Cascode"),
    ("折叠共源共栅", "Folded-Cascode"),
    ("折叠式 OTA", "Folded-Cascode OTA"),
    ("套筒式（Telescopic）", "Telescopic Cascode"),
    ("宽摆幅共源共栅电流镜", "宽摆幅 Cascode Current Mirror"),
    ("共源共栅电流镜", "Cascode Current Mirror"),
    ("共源共栅（Cascode）", "Cascode（共源共栅）"),
    ("与共源共栅：", "与 Cascode："),
    ("共源共栅增阻", "Cascode 输出阻抗倍增"),
    ("跨导运放", "OTA"),
    ("两级米勒运放", "两级 Miller Op-Amp"),
    ("单级折叠 vs 两级米勒", "Folded-Cascode vs 两级 Miller"),
    ("两级米勒", "两级 Miller"),
    ("全角 PVT 签核", "PVT Sign-Off"),
    ("米勒运放", "Miller Op-Amp"),
    ("米勒频率补偿", "Miller 频率补偿"),
    ("米勒补偿电容", "Miller 补偿电容"),
    ("小小米勒电容", "小小 Miller 电容"),
    ("米勒电容", "Miller 电容"),
    ("密勒电容倍增效应", "Miller 电容倍增效应"),
    ("密勒倍增电容", "Miller 倍增电容"),
    ("密勒倍增效应", "Miller 倍增效应"),
    ("密勒效应", "Miller 效应"),
    ("密勒电容", "Miller 电容"),
    ("极点分裂（Pole Splitting）", "Pole Splitting（极点分裂）"),
    ("消零电阻（Nulling Resistor）", "Nulling Resistor（调零电阻）"),
    ("消零电阻", "Nulling Resistor"),
    ("右半平面（RHP）零点", "RHP Zero（右半平面零点）"),
    ("右半平面零点", "RHP Zero"),
    ("左半平面（LHP）", "LHP（左半平面）"),
    ("左半平面正相移零点", "LHP 正相移零点"),
    ("低压差线性稳压器（LDO）", "LDO（Low-Dropout Regulator）"),
    ("低压差稳压器（LDO）", "LDO（Low-Dropout Regulator）"),
    ("低压差线性稳压器", "LDO"),
    ("低压差稳压器", "LDO"),
    ("带隙基准（Bandgap Reference）", "Bandgap Reference（带隙基准）"),
    ("带隙基准源", "Bandgap 基准源"),
    ("带隙基准", "Bandgap 基准"),
    ("亚 1 V 带隙", "Sub-1V Bandgap"),
    ("源随器", "Source Follower"),
    ("源极跟随器", "Source Follower"),
    ("共质心（Common-Centroid）", "Common-Centroid（共质心）"),
    ("共质心（ABBA）", "Common-Centroid (ABBA)"),
    ("陪跑哑元", "Dummy 器件"),
    ("边缘哑元", "边缘 Dummy 管"),
    ("哑元保护环", "Dummy 与 Guard Ring"),
    ("虚拟管（Dummy）", "Dummy 管"),
    ("加虚拟管", "加 Dummy 管"),
    ("伪开关（Dummy）", "Dummy Switch"),
    ("伪开关", "Dummy Switch"),
    ("防闩锁保护环（Guard Rings）", "防 Latch-up 的 Guard Ring"),
    ("保护环（Guard Rings）", "Guard Ring"),
    ("保护环", "Guard Ring"),
    ("蒙特卡洛（Monte Carlo）", "Monte Carlo"),
    ("局部蒙特卡洛", "局部 Monte Carlo"),
    ("次蒙特卡洛", "次 Monte Carlo"),
    ("蒙特卡洛", "Monte Carlo"),
    ("后仿真（Post-Sim）", "Post-Sim（后仿）"),

    # PLL / ADPLL
    ("全数字锁相环（ADPLL）", "ADPLL"),
    ("在全数字锁相环", "在 ADPLL"),
    ("全数字锁相环", "ADPLL"),
    ("全数字 PLL", "ADPLL"),
    ("时间数字转换器（TDC）", "TDC（Time-to-Digital Converter）"),
    ("时间数字转换器", "TDC"),
    ("数控振荡器（DCO）", "DCO（Digitally Controlled Oscillator）"),
    ("数控振荡器", "DCO"),
    ("数字环路滤波器（DLF）", "DLF（Digital Loop Filter）"),
    ("数字环路滤波器", "DLF"),
    ("亚采样 PLL（Sub-Sampling PLL, SSPLL）", "Sub-Sampling PLL (SSPLL)"),
    ("亚采样 PLL（SSPLL）", "Sub-Sampling PLL (SSPLL)"),
    ("亚采样 PLL", "SSPLL"),
    ("辅助锁频环（FLL）", "辅助 FLL（锁频环）"),
    ("冲激灵敏度函数 ISF", "ISF（Impulse Sensitivity Function）"),
    ("冲激灵敏度函数", "ISF"),

    # ADC / DAC
    ("栅源恒压自举开关（Bootstrapped Switch）", "Bootstrapped Switch（栅源恒压自举开关）"),
    ("自举开关（Bootstrapped Switch）", "Bootstrapped Switch（自举开关）"),
    ("自举开关", "Bootstrapped Switch"),
    ("飞跨电容", "Flying Capacitor"),
    ("底板优先关断（Bottom-Plate Sampling）", "Bottom-Plate Sampling（底板优先关断）"),
    ("底板优先关断", "Bottom-Plate Sampling"),
    ("底板关断时序", "Bottom-Plate Sampling 时序"),
    ("底板关断", "Bottom-Plate Sampling"),
    ("流水线（Pipeline）ADC", "Pipeline ADC"),
    ("流水线 ADC", "Pipeline ADC"),
    ("流水线子级", "Pipeline 子级"),
    ("流水线第一级", "Pipeline 第一级"),
    ("流水线 SAR", "Pipelined-SAR"),
    ("噪声整形 SAR", "Noise-Shaping SAR (NS-SAR)"),
    ("时间交织（TI-ADC）", "Time-Interleaved ADC (TI-ADC)"),
    ("通道时间交织", "通道 Time-Interleaved"),
    ("时间交织 ADC", "TI-ADC"),
    ("孔径抖动（Aperture Jitter）", "Aperture Jitter（孔径抖动）"),
    ("相干采样（Coherent Sampling）", "Coherent Sampling（相干采样）"),

    # RF
    ("史密斯圆图（Smith Chart）", "Smith Chart"),
    ("史密斯圆图", "Smith Chart"),
    ("有源吉尔伯特（Gilbert）混频器", "有源 Gilbert Mixer"),
    ("吉尔伯特混频器", "Gilbert Mixer"),
    ("倒易混频（Reciprocal Mixing）", "Reciprocal Mixing"),
    ("本振倒易混频", "LO Reciprocal Mixing"),
    ("倒易混频", "Reciprocal Mixing"),
    ("负载牵引变换", "Load-Pull 阻抗变换"),
    ("负载牵引", "Load-Pull"),
    ("零中频/低中频", "Zero-IF / Low-IF"),
    ("零中频、低中频与直接射频采样", "Zero-IF、Low-IF 与 Direct-RF Sampling"),
    ("零中频（Zero-IF）", "Zero-IF"),
    ("低中频（Low-IF）", "Low-IF"),
    ("直接射频采样（Direct-RF）", "Direct-RF Sampling"),
    ("零中频", "Zero-IF"),
    ("低中频", "Low-IF"),
    ("毫米波（mmWave）相控阵", "mmWave Phased Array（毫米波相控阵）"),

    # Digital / SerDes / PDN / Sign-Off
    ("静态时序分析（STA）", "STA（Static Timing Analysis）"),
    ("时钟树综合（CTS）", "CTS（Clock Tree Synthesis）"),
    ("跨时钟域（CDC）", "CDC（Clock-Domain Crossing）"),
    ("中继器（Repeater）", "Repeater"),
    ("中继器分段", "Repeater 分段"),
    ("中继器插入", "Repeater 插入"),
    ("颗中继器", "颗 Repeater"),
    ("供电完整性（Power Integrity）", "Power Integrity (PI)"),
    ("供电网络（PDN）", "PDN（Power Delivery Network）"),
    ("片上去耦电容（On-Die Decap", "On-Die Decap（片上去耦电容"),
    ("片上去耦电容（Decap）", "On-Die Decap"),
    ("电迁移（Electromigration, EM）", "Electromigration (EM)"),
    ("电迁移 Electromigration, EM", "Electromigration, EM"),
    ("外围灵敏放大", "Sense Amplifier"),
    ("灵敏放大器", "Sense Amplifier"),
    ("蝴蝶曲线（Butterfly Curve）", "Butterfly Curve（蝴蝶曲线）"),
    ("判决反馈均衡器（RX DFE）", "RX DFE"),
    ("判决反馈均衡（RX DFE）", "RX DFE"),
    ("判决反馈均衡器（DFE）", "DFE（Decision-Feedback Equalizer）"),
    ("判决反馈均衡（DFE）", "DFE"),
    ("连续时间线性均衡", "CTLE"),
    ("码间串扰（ISI）", "ISI（Inter-Symbol Interference）"),
    ("去加重 FIR", "De-emphasis FIR"),
    ("预加重/去加重", "Pre-emphasis / De-emphasis"),
    ("去加重", "De-emphasis"),
    ("时钟数据恢复（CDR）", "CDR（Clock and Data Recovery）"),
    ("扩频时钟 SSC", "SSC（扩频时钟）"),
    ("前向纠错编码 FEC", "FEC（前向纠错）"),
    ("电平移位器（Level Shifter）", "Level Shifter"),
    ("电平移位器", "Level Shifter"),
    ("实数行为级建模（RNM / SV-real）", "SV-RNM（Real-Number Modeling）"),
    ("实数行为级建模（RNM）", "SV-RNM（Real-Number Modeling）"),
    ("实数建模（RNM）", "SV-RNM"),
    ("多角 STA", "MCMM STA"),
]


def replace_preserving_math_and_links(text):
    """Apply PHRASE_REPLS outside $...$, $$...$$, <!-- ... -->, and file/URL tokens."""
    protected = []

    def stash(m):
        idx = len(protected)
        protected.append(m.group(0))
        return f"\x00P{idx}\x00"

    # Protect comments, display math, inline math, markdown links/paths, svg filenames
    text = re.sub(r"<!--.*?-->", stash, text, flags=re.S)
    text = re.sub(r"\$\$.*?\$\$", stash, text, flags=re.S)
    text = re.sub(r"\$[^$\n]+\$", stash, text)
    text = re.sub(r"(?:book|site)/figs/[A-Za-z0-9_.\-]+\.svg", stash, text)

    for old, new in PHRASE_REPLS:
        if old in text:
            text = text.replace(old, new)
    text = text.replace("与ADPLL", "与 ADPLL")

    for idx, val in enumerate(protected):
        text = text.replace(f"\x00P{idx}\x00", val)
    return text


def update_yaml_title_zh(md_path, new_title):
    txt = md_path.read_text(encoding="utf-8")
    q_title = f'"{new_title}"' if any(c in new_title for c in ":：#[]{}&,") else new_title
    txt2, n = re.subn(r"(?m)^title_zh:\s*.+$", f"title_zh: {q_title}", txt, count=1)
    if n and txt2 != txt:
        md_path.write_text(txt2, encoding="utf-8")
        return True
    return False


def transform_json_obj(val):
    if isinstance(val, str):
        return replace_preserving_math_and_links(val)
    if isinstance(val, list):
        return [transform_json_obj(x) for x in val]
    if isinstance(val, dict):
        skip_keys = {"id", "domain", "src", "pdf", "vol", "type", "kind"}
        return {
            k: (v if k in skip_keys else transform_json_obj(v))
            for k, v in val.items()
        }
    return val


def main():
    updated_files = 0

    # 1. Update 72 concept node markdowns
    for d in ("analog", "pll", "adc", "rf", "digital"):
        for fp in sorted((ROOT / "content" / d).glob("*.md")):
            txt = fp.read_text(encoding="utf-8")
            m = re.search(r"(?m)^id:\s*(\S+)", txt)
            if m and m.group(1) in NODE_TITLES:
                if update_yaml_title_zh(fp, NODE_TITLES[m.group(1)]):
                    updated_files += 1

    # 2. Update 52 micro-node markdowns + docs/MICRO-NODES.md
    for fp in sorted((ROOT / "content" / "foundations").glob("*.md")):
        txt = fp.read_text(encoding="utf-8")
        m = re.search(r"(?m)^id:\s*(\S+)", txt)
        if m and m.group(1) in MICRO_TITLES:
            if update_yaml_title_zh(fp, MICRO_TITLES[m.group(1)]):
                updated_files += 1

    mn_doc = ROOT / "docs" / "MICRO-NODES.md"
    if mn_doc.exists():
        lines = mn_doc.read_text(encoding="utf-8").splitlines()
        out_lines = []
        changed = False
        for ln in lines:
            if ln.startswith("| foundations."):
                cells = [c.strip() for c in ln.strip("|").split("|")]
                mid = cells[0]
                if mid in MICRO_TITLES:
                    parts = [t.strip() for t in cells[1].split("/", 1)]
                    en_part = parts[1] if len(parts) > 1 else ""
                    cells[1] = f"{MICRO_TITLES[mid]} / {en_part}" if en_part else MICRO_TITLES[mid]
                    ln = "| " + " | ".join(cells) + " |"
                    changed = True
            out_lines.append(ln)
        if changed:
            mn_doc.write_text("\n".join(out_lines) + "\n", encoding="utf-8")
            updated_files += 1

    # 3. Update 72 lesson JSONs + 52 foundation micro-slice JSONs
    for d in ("analog", "pll", "adc", "rf", "digital"):
        for fp in sorted((ROOT / "lessons" / d).glob("*.json")):
            orig = fp.read_text(encoding="utf-8")
            obj = json.loads(orig)
            nid = obj.get("id")
            if nid in NODE_TITLES:
                obj["title_zh"] = NODE_TITLES[nid]
            obj = transform_json_obj(obj)
            new_txt = json.dumps(obj, ensure_ascii=False, indent=2) + "\n"
            if new_txt != orig:
                fp.write_text(new_txt, encoding="utf-8")
                updated_files += 1

    for fp in sorted((ROOT / "lessons" / "foundations").glob("*.json")):
        orig = fp.read_text(encoding="utf-8")
        data = json.loads(orig)
        is_list = isinstance(data, list)
        items = data if is_list else [data]
        new_items = []
        for it in items:
            if it.get("id") in MICRO_TITLES:
                it["title_zh"] = MICRO_TITLES[it["id"]]
            new_items.append(transform_json_obj(it))
        out_data = new_items if is_list else new_items[0]
        new_txt = json.dumps(out_data, ensure_ascii=False, indent=2) + "\n"
        if new_txt != orig:
            fp.write_text(new_txt, encoding="utf-8")
            updated_files += 1

    # 4. Update all 21 textbook chapters across 5 volumes
    ch_globs = [
        "book/chapters-vol1/ch*.md",
        "book/chapters/ch0[1-6]-*.md",
        "book/chapters-vol3/ch*.md",
        "book/chapters-vol4/ch*.md",
        "book/chapters-vol5/ch*.md",
    ]
    for pat in ch_globs:
        for fp_str in sorted(glob.glob(str(ROOT / pat))):
            if "v1" in fp_str and "/chapters/" in fp_str:
                continue
            fp = pathlib.Path(fp_str)
            orig = fp.read_text(encoding="utf-8")
            new_txt = replace_preserving_math_and_links(orig)
            if new_txt != orig:
                fp.write_text(new_txt, encoding="utf-8")
                updated_files += 1

    # 5. Update figure generators, build_book captions, site UI, and pedagogy script
    code_targets = [
        ROOT / "book" / "build_book.py",
        ROOT / "book" / "make_vol_figs.py",
        ROOT / "book" / "make_figs.py",
        ROOT / "tools" / "make_site_figs.py",
        ROOT / "tools" / "make_more_site_figs.py",
        ROOT / "tools" / "enrich_lessons_pedagogy.py",
        ROOT / "site" / "app.js",
        ROOT / "site" / "animations.js",
        ROOT / "README.md",
    ]
    for fp in code_targets:
        if not fp.exists():
            continue
        orig = fp.read_text(encoding="utf-8")
        new_txt = replace_preserving_math_and_links(orig)
        if new_txt != orig:
            fp.write_text(new_txt, encoding="utf-8")
            updated_files += 1

    print(f"OK: normalized IC terminology across {updated_files} source files.")


if __name__ == "__main__":
    main()
