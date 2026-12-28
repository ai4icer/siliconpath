---
id: foundations.db-voltage-power
domain: foundations
kind: micro
stage: 0
minutes: 3
title_en: Decibels for Voltage and Power
title_zh: 电压与功率分贝换算
prereqs: []
symbols:
  - symbol: G_P
    meaning: Power ratio
    unit: dimensionless
  - symbol: G_V
    meaning: Voltage ratio
    unit: dimensionless
claims:
  - text: Equal impedances — power ratios use 10*log10, voltage ratios use 20*log10 because power scales with voltage squared.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Decibels turn multiplied gains into added numbers. 10x and 100x become clean 20 dB and 40 dB steps (voltage) instead of mental arithmetic.

## Model

Power: dB = 10*log10(P2/P1). Since P = V^2/R, equal-resistance voltage ratios give dB = 20*log10(V2/V1). Doubling power ≈ +3 dB; doubling voltage ≈ +6 dB.

## Worked example

0.1 V to 1.0 V across identical 50 ohm loads: voltage ratio 10 → 20*log10(10) = 20 dB. Power rises 0.2 mW to 20 mW, ratio 100 → 10*log10(100) = 20 dB. Same answer both ways.

## Misconceptions

Applying 10*log10 to a voltage ratio (halves the dB); comparing dBm across different load impedances without accounting for R.

## Checkpoint

Power drops 40 mW to 10 mW in a 50 ohm system. Change in dB? (Answer: -6 dB.)

## Where it bites

Loop gain, spur suppression and phase-noise budgets are quoted in dB. Mixing 10log and 20log makes a stable loop look unstable or hides a failing spur budget.
