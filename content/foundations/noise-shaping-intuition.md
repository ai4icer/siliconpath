---
id: foundations.noise-shaping-intuition
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: First-Order Noise Shaping
title_zh: 一阶 Noise Shaping 直觉
prereqs: []
symbols:
  - symbol: NTF(z)
    meaning: Noise transfer function 1 - z^-1
    unit: dimensionless
  - symbol: E(z)
    meaning: Quantization error spectrum
    unit: LSB
claims:
  - text: NTF(z) = 1 - z^-1 suppresses quantization noise near DC and pushes it to high frequency.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Noise shaping sweeps quantization error out of the signal band like dust into corners. Subtracting a delayed error sample cancels low-frequency error.

## Model

Y(z) = STF(z)*X(z) + NTF(z)*E(z), NTF = 1 - z^-1. At normalized frequency f in [0, 0.5], |NTF| = 2*sin(pi*f): near zero at DC, maximum 2 at Nyquist.

## Worked example

f = 0.25: |NTF| = 2*sin(pi/4) = 1.41, |NTF|^2 = 2. Noise PSD there doubles; near DC it vanishes.

## Misconceptions

Shaping does not reduce total noise power over the Nyquist band; it redistributes it so a low-pass filter can remove the high-frequency part.

## Checkpoint

|NTF|^2 at f = 0.5? (Answer: 4.)

## Where it bites

Fractional-N sigma-delta modulators rely on the loop filter to attenuate shaped high-frequency noise; weak filtering means spurs and jitter.
