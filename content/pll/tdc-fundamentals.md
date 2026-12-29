---
id: pll.tdc-fundamentals
domain: pll
stage: 50
title_en: Time-to-Digital Converter
title_zh: TDC 时间量化原理
prereqs:
  - id: pll.adpll-architecture
    type: hard
symbols:
  - symbol: dt_res
    meaning: TDC time resolution
    unit: s
  - symbol: dt_in
    meaning: Measured time interval
    unit: s
  - symbol: D_out
    meaning: Digital TDC output code
    unit: LSB
claims:
  - text: A time-to-digital converter quantizes the time interval between two signal edges into a digital code bounded by its resolution step and dynamic range.
    evidence_refs: ["paper:staszewski-2005-all-digital-pll", "book:razavi-design-of-cmos-plls"]
  - text: Uniform time quantization introduces quantization phase noise whose variance scales with the square of the resolution step.
    evidence_refs: ["book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

In an all-digital PLL, phase error appears as a small time offset between a reference edge and a feedback clock edge. A time-to-digital converter acts like a high-speed stopwatch for picosecond intervals. By measuring how many fine time steps fit between the two edges, it converts time difference into a digital number that the loop filter can process.

## Model

For an ideal uniform TDC with resolution step dt_res, an input interval dt_in >= 0 maps to output code D_out = floor(dt_in / dt_res) within its conversion range. Uniform quantization error over one step has variance dt_res^2 / 12. Converted to phase at reference frequency f_ref, the phase noise variance is (2*pi*f_ref)^2 * dt_res^2 / 12.

## Worked example

Suppose a TDC has resolution dt_res = 12 ps and measures dt_in = 78 ps at f_ref = 50 MHz. The digital code is floor(78 / 12) = 6 LSB, representing 72 ps with a 6 ps quantization error. The time variance is (12e-12)^2 / 12 = 1.2e-23 s^2. With (2*pi*50e6)^2 ≈ 9.87e16, the phase variance is about 1.18e-6 rad^2.

## Misconceptions

A frequent misconception is that making a delay line shorter always improves TDC accuracy without trade-offs. Shorter stages shrink step size but also reduce full-scale range for a given stage count and increase sensitivity to gate-delay mismatch. Another mistake is ignoring DNL/INL non-uniformity, which turns quantization error into fixed-pattern spurs.

## Checkpoint

How does halving the TDC time resolution change the in-band quantization phase noise variance? Why does TDC range need to cover the worst-case phase error during acquisition?

## Frontier

Vernier, gated-ring, and TDC-less bang-bang phase detectors push sub-picosecond effective resolution while keeping power and area low in advanced CMOS nodes.
