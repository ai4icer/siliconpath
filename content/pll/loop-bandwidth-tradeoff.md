---
id: pll.loop-bandwidth-tradeoff
domain: pll
stage: 50
title_en: The Loop-Bandwidth Tradeoff
title_zh: Loop Bandwidth 权衡
prereqs:
  - id: pll.phase-noise-and-jitter
    type: hard
  - id: pll.what-is-a-pll
    type: soft
symbols:
  - symbol: f_BW
    meaning: loop bandwidth
    unit: Hz
claims:
  - text: Widening loop bandwidth suppresses oscillator noise over a wider offset range but passes more reference-path noise; the jitter optimum sits near where the two shaped spectra cross.
    evidence_refs: ["book:razavi-design-of-cmos-plls", "book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: Drafted by AI assistant, pending human domain review.
---

## Intuition

Loop bandwidth is the handover frequency: inside it, the output copies
the reference; outside it, the output is the free oscillator. Choosing
f_BW chooses which noise you live with at each offset.

## Model

Reference-path noise sees a low-pass transfer to the output;
oscillator noise sees the complementary high-pass. Integrated jitter is
minimized near the crossing of the two shaped spectra, subject to
stability (phase margin) and spur constraints.

## Worked example

Reference path flat at -110 dBc/Hz, VCO at -120 dBc/Hz at 1 MHz falling
20 dB/dec: they cross near 300 kHz, so f_BW in that vicinity is the
starting point before margin and spur checks.

## Misconceptions

- "Wider bandwidth is always cleaner." It imports reference and
  charge-pump / TDC noise and can erode phase margin.
- Optimizing spot noise at one offset instead of integrated jitter.

## Checkpoint

1. Sketch both shaped spectra and mark the optimum region.
2. Name two constraints that can force f_BW away from the noise optimum.

## Frontier

Adaptive-bandwidth and calibration-heavy ADPLLs track the optimum over
PVT instead of fixing it at design time.
