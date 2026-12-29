---
id: foundations.capacitor-array-dac
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Capacitor Array DAC
title_zh: CDAC 电容阵列权重
prereqs: []
symbols:
  - symbol: C_u
    meaning: Unit capacitance (LSB branch)
    unit: F
  - symbol: V_ref
    meaning: Reference voltage
    unit: V
claims:
  - text: Binary-weighted capacitor arrays set DAC weights as powers of two times a unit capacitor.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Splitting a bar into 1, 2, 4 pieces: choosing pieces sets the total share without measuring each time.

## Model

Bit k controls 2^k * C_u. Charge sharing gives V_out = V_ref * (sum b_k*2^k) / 2^N for N bits. Ratio accuracy, not absolute capacitance, sets linearity.

## Worked example

N = 3, V_ref = 4 V, code 101 (weight 5/8): V_out = 2.5 V.

## Misconceptions

More bits do not guarantee precision; mismatch and parasitics distort binary ratios, worst at major transitions.

## Checkpoint

3-bit array, V_ref = 8 V, code 011. V_out? (Answer: 3 V.)

## Where it bites

DCO/varactor-bank DAC errors become frequency steps and phase noise in digitally controlled PLLs.
