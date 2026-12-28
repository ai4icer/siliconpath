---
id: foundations.z-transform-delay-intuition
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Z-Transform Delay Intuition
title_zh: Z 变换延迟与单位圆
prereqs: []
symbols:
  - symbol: z
    meaning: Discrete-time frequency variable
    unit: dimensionless
  - symbol: x[n]
    meaning: Sample sequence
    unit: V
claims:
  - text: One-sample delay x[n-1] multiplies the z-transform by z^-1; unit circle |z|=1 gives frequency response.
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Digital systems step one clock tick at a time. z^-1 is a one-tick memory tag: this value came from the previous cycle.

## Model

Z{x[n-1]} = z^-1 * X(z) (zero initial state). z = exp(j*omega) on the unit circle maps discrete systems to sinusoidal frequency response; omega = pi is Nyquist.

## Worked example

H(z) = 1 - 0.5*z^-1 at z = 2: H = 1 - 0.25 = 0.75. At DC (z=1): H = 0.5.

## Misconceptions

Delay is z^-1, advance is z. Swapping them flips causality and stability conclusions.

## Checkpoint

H(z) = 1 + z^-1 at z = 4? (Answer: 1.25.)

## Where it bites

Digital PLLs have sample delays around divider and loop filter; a missed z^-1 overpredicts phase margin.
