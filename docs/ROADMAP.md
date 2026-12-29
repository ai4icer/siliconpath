# Roadmap

## Domain 1: PLL (live)

18 nodes, stage 0 → 100, paired with Volume II textbook & interactive lessons.

| id | stage | title | prereqs | status |
|---|---|---|---|---|
| pll.landscape | 0 | PLL Landscape and Clocking Taxonomy | — | ✅ |
| pll.what-is-a-pll | 1 | What a PLL Does | — | ✅ |
| pll.phase-noise-and-jitter | 10 | Phase Noise and Jitter | pll.what-is-a-pll | ✅ |
| pll.divider-and-pfd | 10 | Frequency Dividers and PFD Basics | pll.what-is-a-pll | ✅ |
| pll.loop-dynamics-stability | 10 | Loop Dynamics and Stability | pll.divider-and-pfd | ✅ |
| pll.cp-pll-architecture | 10 | Charge-Pump PLL Architecture | pll.loop-dynamics-stability | ✅ |
| pll.vco-phase-noise | 10 | VCO Phase Noise Mechanisms | pll.phase-noise-and-jitter | ✅ |
| pll.loop-bandwidth-tradeoff | 50 | The Loop-Bandwidth Tradeoff | pll.phase-noise-and-jitter | ✅ |
| pll.reference-spurs | 50 | Reference Spurs and Non-Idealities | pll.cp-pll-architecture | ✅ |
| pll.fractional-n-sigma-delta | 50 | Fractional-N and Sigma-Delta Modulation | pll.divider-and-pfd, pll.reference-spurs | ✅ |
| pll.adpll-architecture | 50 | All-Digital PLL Architecture | pll.loop-dynamics-stability | ✅ |
| pll.tdc-fundamentals | 50 | Time-to-Digital Converter | pll.adpll-architecture | ✅ |
| pll.dco-design | 50 | Digitally Controlled Oscillator | pll.adpll-architecture, pll.vco-phase-noise | ✅ |
| pll.digital-loop-filter | 50 | Digital Loop Filter Design | pll.adpll-architecture | ✅ |
| pll.background-calibration | 100 | Background Calibration | pll.fractional-n-sigma-delta, pll.tdc-fundamentals, pll.dco-design | ✅ |
| pll.injection-locking | 100 | Injection-Locked Clocking | pll.loop-bandwidth-tradeoff, pll.dco-design | ✅ |
| pll.modeling-verification | 100 | Behavioral Modeling and Verification | pll.loop-bandwidth-tradeoff, pll.reference-spurs | ✅ |
| pll.frontier-clocking | 100 | Frontier Clocking Architectures | pll.injection-locking, pll.modeling-verification | ✅ |

Evidence layer: a 1,295-entry PLL/VCO survey database
(phase-locked-loop-survey). Model layer: runnable ADPLL behavioral
model (adpll-modeling).

## Domain 2: ADC (live)

18 nodes, stage 0 → 100, paired with Volume III textbook & interactive lessons. Micro-node reuse: 32 of 52 foundations slices also
serve ADC nodes.

| id | stage | title |
|---|---|---|
| adc.landscape | 0 | ADC Landscape and Converter Taxonomy |
| adc.what-is-an-adc | 1 | What an ADC Does |
| adc.sampling-quantization | 10 | Sampling and Quantization |
| adc.snr-enob-metrics | 10 | SNR, SNDR and ENOB |
| adc.flash-architecture | 10 | Flash ADC Architecture |
| adc.sar-architecture | 10 | SAR ADC Architecture |
| adc.pipeline-architecture | 10 | Pipeline ADC Architecture |
| adc.sigma-delta-architecture | 50 | Sigma-Delta ADC Architecture |
| adc.comparator-design | 50 | Comparator Design |
| adc.sample-and-hold | 50 | Sample-and-Hold and Input Driving |
| adc.dac-and-reference | 50 | DAC and Reference Design |
| adc.calibration-dnl-inl | 50 | Calibration, DNL and INL |
| adc.interleaving | 50 | Time Interleaving |
| adc.high-speed-gsps | 100 | GS/s High-Speed Converters |
| adc.low-power-iot | 100 | Ultra-Low-Power Converters |
| adc.hybrid-architectures | 100 | Hybrid and Noise-Shaping SAR |
| adc.modeling-verification | 100 | Behavioral Modeling and Verification |
| adc.frontier-converters | 100 | Frontier Data Converters |

## Domain 3: Analog Building Blocks (live)

12 nodes, stage 0 → 100 (`12/12 reviewed`), paired with Volume I textbook & interactive lessons. Reuses 25 existing `foundations`
micro-slices without introducing new micro-nodes.

| id | stage | title | prereqs | status |
|---|---|---|---|---|
| analog.landscape | 0 | Analog IC Landscape and Design Methodology | — | ✅ |
| analog.mos-physics-biasing | 1 | MOS Device Physics and Operating Regions | analog.landscape (soft) | ✅ |
| analog.single-stage-amplifiers | 10 | Single-Stage Amplifiers: CS, CG, and Source Follower | analog.mos-physics-biasing | ✅ |
| analog.current-mirrors | 10 | Current Mirrors and Biasing Networks | analog.mos-physics-biasing | ✅ |
| analog.differential-pairs | 10 | Differential Pairs and Common-Mode Rejection | analog.single-stage-amplifiers, analog.current-mirrors | ✅ |
| analog.noise-in-analog | 10 | Noise Analysis and Input-Referred Noise | analog.single-stage-amplifiers | ✅ |
| analog.feedback-stability | 50 | Negative Feedback, Compensation, and Stability | analog.single-stage-amplifiers | ✅ |
| analog.ota-and-opamp | 50 | Operational Transconductance Amplifiers and Two-Stage Op-Amps | analog.differential-pairs, analog.feedback-stability | ✅ |
| analog.bandgap-reference | 50 | Bandgap Voltage References | analog.current-mirrors, analog.ota-and-opamp (soft) | ✅ |
| analog.ldo-regulator | 50 | Low-Dropout Regulators and PSRR | analog.ota-and-opamp, analog.bandgap-reference | ✅ |
| analog.gmid-methodology | 100 | The gm/Id Design Methodology | analog.single-stage-amplifiers, analog.ota-and-opamp (soft) | ✅ |
| analog.layout-matching-pvt | 100 | Analog Layout Matching, Parasitics, and PVT Sign-Off | analog.differential-pairs, analog.ota-and-opamp, analog.gmid-methodology (soft) | ✅ |

## Domain 4: RF Front-Ends (live)

12 nodes, stage 0 → 100, paired with Volume IV textbook & interactive lessons. Reuses 18 existing `foundations`
micro-slices without introducing new micro-nodes.

| id | stage | title | prereqs | status |
|---|---|---|---|---|
| rf.landscape | 0 | RF Front-End Landscape and Transceiver Metrics | — | draft |
| rf.impedance-matching-smith | 1 | Impedance Matching, S-Parameters, and the Smith Chart | rf.landscape (soft), analog.single-stage-amplifiers (soft) | draft |
| rf.noise-figure-friis | 10 | Noise Figure and Friis Cascade Budget | rf.impedance-matching-smith, analog.noise-in-analog (soft) | draft |
| rf.linearity-hd-iip3 | 10 | Nonlinearity, P1dB, and IIP3 | rf.impedance-matching-smith, analog.single-stage-amplifiers (soft) | draft |
| rf.passive-rlc-onchip | 10 | On-Chip Spiral Inductors, Transformers, and Q | rf.impedance-matching-smith | draft |
| rf.lna-design | 10 | Low-Noise Amplifiers and Inductive Source Degeneration | rf.noise-figure-friis, rf.passive-rlc-onchip, analog.single-stage-amplifiers (soft) | draft |
| rf.mixers-downconversion | 50 | Mixers, Image Problem, and LO Drive | rf.lna-design, rf.linearity-hd-iip3, analog.differential-pairs (soft) | draft |
| rf.lo-phase-noise-mixing | 50 | Reciprocal Mixing, Blockers, and LO Phase Noise Budget | rf.mixers-downconversion, pll.vco-phase-noise (soft), pll.loop-bandwidth-tradeoff (soft) | draft |
| rf.power-amplifiers | 50 | RF Power Amplifiers: Classes, Efficiency, and Load-Pull | rf.linearity-hd-iip3, rf.passive-rlc-onchip | draft |
| rf.transceiver-architectures | 50 | Transceiver Architectures: Direct-Conversion, Low-IF, and Direct-RF | rf.mixers-downconversion, rf.lo-phase-noise-mixing, adc.snr-enob-metrics (soft) | draft |
| rf.link-budget-system | 100 | RF Link Budget, EVM, and End-to-End Co-Design | rf.transceiver-architectures, rf.power-amplifiers | draft |
| rf.frontier-mmwave | 100 | Millimeter-Wave Phased Arrays, Doherty, and Digitally Assisted RF | rf.link-budget-system, pll.frontier-clocking (soft), adc.high-speed-gsps (soft) | draft |

## Domain 5: Digital and Systems (live)

12 nodes, stage 0 → 100, paired with Volume V textbook & interactive lessons. Reuses 11 existing `foundations`
micro-slices without introducing new micro-nodes.

| id | stage | title | prereqs | status |
|---|---|---|---|---|
| digital.landscape | 0 | Digital and SoC Landscape: PPA and RTL-to-GDSII | — | draft |
| digital.cmos-inverter-delay | 1 | CMOS Gate Delay, Logical Effort, and Dynamic Power | digital.landscape (soft), analog.mos-physics-biasing (soft) | draft |
| digital.static-timing-analysis | 10 | Static Timing Analysis: Setup, Hold, and Slack | digital.cmos-inverter-delay | draft |
| digital.clock-tree-cdc | 10 | Clock Tree Synthesis, Jitter, and Clock-Domain Crossing | digital.static-timing-analysis, pll.phase-noise-and-jitter (soft) | draft |
| digital.interconnect-rc-crosstalk | 10 | On-Chip Interconnect RC Delay, Crosstalk, and Repeaters | digital.cmos-inverter-delay | draft |
| digital.power-integrity-ir-drop | 10 | Power Delivery Network, IR Drop, L di/dt Bounce, and Decap | digital.cmos-inverter-delay, analog.ldo-regulator (soft) | draft |
| digital.memory-sram-basics | 50 | 6T SRAM Cell, Read/Write Margin, and Sense Amplifiers | digital.cmos-inverter-delay, analog.differential-pairs (soft) | draft |
| digital.high-speed-io-channels | 50 | High-Speed Channel Loss, ISI, and Pulse Response | digital.interconnect-rc-crosstalk | draft |
| digital.serdes-equalization | 50 | SerDes Equalization: TX FFE, RX CTLE, and DFE | digital.high-speed-io-channels, analog.feedback-stability (soft), adc.high-speed-gsps (soft) | draft |
| digital.cdr-link-clocking | 50 | Clock and Data Recovery, Jitter Transfer, and Jitter Tolerance | digital.serdes-equalization, pll.loop-dynamics-stability (soft), pll.loop-bandwidth-tradeoff (soft) | draft |
| digital.rtl-to-gds-flow | 100 | Physical Implementation and Sign-Off: Synthesis, P&R, MCMM STA, and DRC/LVS | digital.clock-tree-cdc, digital.power-integrity-ir-drop, analog.layout-matching-pvt (soft) | draft |
| digital.ams-soc-verification | 100 | AMS SoC Co-Verification and DFT Sign-Off | digital.rtl-to-gds-flow, digital.cdr-link-clocking, pll.modeling-verification (soft), adc.modeling-verification (soft) | live |

## All 5 Core Volumes Live!

All 5 planned domains (`analog`, `pll`, `adc`, `rf`, `digital`) are now live
to stage 100 (72 concept nodes + 52 micro-nodes = 124 validated nodes).

## Platform milestones

- [x] Schema + L1/L2 validator + negative test
- [x] PLL micro-node list: 52 JIT prerequisite slices, 268 min total (docs/MICRO-NODES.md); bodies written just-in-time
      (math/physics/circuit primitives, 3–8 min each)
- [x] Diagnostic placement (auto-graded MCQ/numeric micro-slices, zero self-reporting)
- [x] Spaced-review queue (1/3/7/21 days) + interleaved checkpoints (auto-graded, rotates lesson questions)
- [x] L3 numeric checks (`tools/test_platform.js` asserting all 11 physics models across 5 volumes + 5 capstones + 340 quizzes + 26 bilingual search cases + 10 AI durable-skill audits + 20 experience cards in CI)
- [x] Path compiler on the site (pick target + known nodes → path + micro-slices + JSON progress backup/sync)
- [x] Bilingual node bodies & full ZH/EN UI (72/72 中文互动详课 + 52/52 中文微切片 + 72/72 英文同源概念导读页 + 11/11 双语交互仿真)
- [x] Instant bilingual IC terminology search (`/` or `⌘K`) & offline-installable PWA (`manifest.webmanifest` + `sw.js`)
- [x] Two-axis AI Collaboration & Planted-Fault Audit Lab (`#ai-lab`: L1–L5 same-task PLL walkthrough, readiness prescriptions, 10/10 machine-graded AI-IC durable-skill audits, and `.github/pull_request_template.md` context-pack workflow)
- [x] Experience cards & Silicon Debug Atlas (`lessons/experience.json` + `#debug`: 20 schema-validated bilingual Symptom → Root Cause → Remedy → Evidence cards, 4 per volume anchored across 41 nodes)
