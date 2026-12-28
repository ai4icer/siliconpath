---
id: foundations.noise-psd-filtering
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Linear Filtering of Noise PSD
title_zh: 噪声功率谱通过线性系统
prereqs: []
symbols:
  - symbol: S_x(f)
    meaning: Input noise PSD
    unit: V^2/Hz
  - symbol: S_y(f)
    meaning: Output noise PSD
    unit: V^2/Hz
  - symbol: H(f)
    meaning: LTI frequency response
    unit: dimensionless
claims:
  - text: Stationary noise through an LTI filter gives output PSD S_y = |H|^2 * S_x.
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Noise is tracked as power per frequency slice. A filter is a colored lens dimming some slices, passing others.

## Model

S_y(f) = |H(f)|^2 * S_x(f). Phase of H disappears — power uses squared magnitude. Total power needs integrating S_y over frequency.

## Worked example

S_x = 4e-12 V^2/Hz, |H| = 0.5 at some frequency: S_y = 0.25 * 4e-12 = 1e-12 V^2/Hz.

## Misconceptions

Multiplying by H instead of |H|^2; treating PSD as total power instead of per-hertz density.

## Checkpoint

S_x = 8e-10 V^2/Hz, |H| = 2. S_y? (Answer: 3.2e-9 V^2/Hz.)

## Where it bites

Reference, charge-pump and VCO noise each see different PLL transfer functions. |H| vs |H|^2 errors wreck jitter integrals.
