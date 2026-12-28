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

## Next domains (after PLL reaches verified depth)

Candidates: data converters (ADC/DAC), RF front-ends, analog building
blocks (OTA/LDO/BGR), digital timing closure. One domain to depth 100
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
