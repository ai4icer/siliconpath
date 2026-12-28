---
id: foundations.thermal-noise-ktc
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Thermal Noise and kT/C
title_zh: 热噪声与 kT/C 采样噪声
prereqs: []
symbols:
  - symbol: k
    meaning: Boltzmann constant
    unit: J/K
  - symbol: T
    meaning: Absolute temperature
    unit: K
  - symbol: C
    meaning: Sampling capacitance
    unit: F
claims:
  - text: Sampling onto capacitor C freezes thermal noise with variance k*T/C.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Warm atoms jitter randomly, making tiny fluctuating voltages. A sampling switch freezes one snapshot of that jitter onto a capacitor.

## Model

Integrated noise on the capacitor: v_n^2 = k*T/C, independent of switch resistance once settled. Bigger C, less noise — at area and speed cost.

## Worked example

k*T ≈ 4e-21 J at room temperature, C = 4 pF: v_n^2 = 1e-9 V^2, so v_n,rms ≈ 31.6 uV. Quadrupling C to 16 pF halves RMS noise to ~15.8 uV.

## Misconceptions

Larger switch resistance does not reduce kT/C noise; it only slows settling. The variance is set by C alone.

## Checkpoint

k*T = 4e-21 J, C = 10 pF. v_n^2? (Answer: 4e-10 V^2, RMS 20 uV.)

## Where it bites

Small loop-filter or sampling capacitors save area but inject kT/C voltage noise straight into VCO control — timing jitter.
