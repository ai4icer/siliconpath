---
id: foundations.cascode-output-resistance
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Cascode Output Resistance
title_zh: Cascode 输出阻抗倍增
prereqs: []
symbols:
  - symbol: r_o
    meaning: Single-device output resistance
    unit: ohm
  - symbol: R_out
    meaning: Cascode output resistance
    unit: ohm
claims:
  - text: Cascoding multiplies output resistance by roughly the intrinsic gain g_m*r_o.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A cascode device shields the transistor below it, holding its drain nearly steady while the output wiggles — current stays almost constant.

## Model

R_out ≈ (g_m * r_o) * r_o for matched devices. The boost is multiplicative, not additive, because the top device actively regulates the internal node. Cost: extra headroom voltage.

## Worked example

g_m = 2 mS, r_o = 50 kohm: intrinsic gain 100, R_out ≈ 100 * 50 kohm = 5 Mohm.

## Misconceptions

Stacking does not merely double resistance like series resistors; it multiplies by intrinsic gain.

## Checkpoint

r_o = 20 kohm, g_m = 5 mS. R_out? (Answer: 2000 kohm = 2 Mohm.)

## Where it bites

Charge pumps need high output resistance so current stays constant as control voltage swings; otherwise gain varies and spurs grow.
