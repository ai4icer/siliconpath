# Roadmap

## Domain 1: PLL (in progress)

18 planned nodes, stage 0 → 100. Status: ✅ live (draft), ✅ planned.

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

18 nodes, stage 0 → 100, all cross-model reviewed 2026-12-28
(GLM-class author, Kimi/Gemini-class reviewers, 17 pass + 1 convention
clarification). Micro-node reuse: 32 of 52 foundations slices also
serve ADC nodes; no new slices were needed for the first pass.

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

## Domain 3: Analog Building Blocks (live — draft)

12 nodes, stage 0 → 100, drafted in M3 (`status: draft`, pending
cross-model and human domain review). Reuses 25 existing `foundations`
micro-slices without introducing new micro-nodes.

| id | stage | title | prereqs | status |
|---|---|---|---|---|
| analog.landscape | 0 | Analog IC Landscape and Design Methodology | — | draft |
| analog.mos-physics-biasing | 1 | MOS Device Physics and Operating Regions | analog.landscape (soft) | draft |
| analog.single-stage-amplifiers | 10 | Single-Stage Amplifiers: CS, CG, and Source Follower | analog.mos-physics-biasing | draft |
| analog.current-mirrors | 10 | Current Mirrors and Biasing Networks | analog.mos-physics-biasing | draft |
| analog.differential-pairs | 10 | Differential Pairs and Common-Mode Rejection | analog.single-stage-amplifiers, analog.current-mirrors | draft |
| analog.noise-in-analog | 10 | Noise Analysis and Input-Referred Noise | analog.single-stage-amplifiers | draft |
| analog.feedback-stability | 50 | Negative Feedback, Compensation, and Stability | analog.single-stage-amplifiers | draft |
| analog.ota-and-opamp | 50 | Operational Transconductance Amplifiers and Two-Stage Op-Amps | analog.differential-pairs, analog.feedback-stability | draft |
| analog.bandgap-reference | 50 | Bandgap Voltage References | analog.current-mirrors, analog.ota-and-opamp (soft) | draft |
| analog.ldo-regulator | 50 | Low-Dropout Regulators and PSRR | analog.ota-and-opamp, analog.bandgap-reference | draft |
| analog.gmid-methodology | 100 | The gm/Id Design Methodology | analog.single-stage-amplifiers, analog.ota-and-opamp (soft) | draft |
| analog.layout-matching-pvt | 100 | Analog Layout Matching, Parasitics, and PVT Sign-Off | analog.differential-pairs, analog.ota-and-opamp, analog.gmid-methodology (soft) | draft |

## Next domains

Candidates: RF front-ends, digital timing closure. One domain to depth 100
before widening — schema first, breadth second.

## Platform milestones

- [x] Schema + L1/L2 validator + negative test
- [x] PLL micro-node list: 52 JIT prerequisite slices, 268 min total (docs/MICRO-NODES.md); bodies written just-in-time
      (math/physics/circuit primitives, 3–8 min each)
- [ ] Diagnostic placement (test-first, skip known slices)
- [ ] Spaced-review queue (1/3/7/21 days) + interleaved checkpoints
- [ ] AI tutor protocol (Socratic / Feynman / grader, anti-copy rules)
- [ ] L3 numeric checks (runnable claim assertions)
- [x] Path compiler on the site (pick target + known nodes → path + micro-slices)
- [ ] Bilingual node bodies (EN + 中文)
- [ ] Experience cards
