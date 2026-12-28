---
id: foundations.mos-small-signal-gm-ro
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: MOS Small-Signal gm and ro
title_zh: MOS 小信号跨导 gm 与输出电阻 ro
prereqs: []
symbols:
  - symbol: g_m
    meaning: Small-signal transconductance
    unit: A/V
  - symbol: r_o
    meaning: Small-signal output resistance
    unit: ohm
  - symbol: lambda
    meaning: Channel-length modulation parameter
    unit: 1/V
claims:
  - text: In saturation, gm rises with bias current and overdrive; ro scales inversely with drain current.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Large-signal equations say where a transistor sits; small-signal parameters say how a tiny gate wiggle moves drain current. g_m is steering sensitivity, r_o is how leaky the current source is.

## Model

Saturation, neglecting body effect: g_m = 2*I_D/V_OV with V_OV = V_GS - V_TH; r_o ≈ 1/(lambda*I_D). Intrinsic gain is g_m*r_o.

## Worked example

I_D = 400 uA, V_OV = 0.2 V, lambda = 0.05 /V. g_m = 2*400u/0.2 = 4 mS. r_o = 1/(0.05*400u) = 50 kohm. Intrinsic gain = 200.

## Misconceptions

Plugging V_GS instead of V_OV into 2*I_D/V_OV; treating r_o as infinite and missing gain and pole shifts.

## Checkpoint

I_D = 200 uA, V_OV = 0.25 V, lambda = 0.1 /V. g_m and r_o? (Answer: 1.6 mS, 50 kohm.)

## Where it bites

In a VCO, g_m decides whether cross-coupled devices present enough negative resistance to start oscillation; r_o damps tank swing.
