---
id: foundations.device-mismatch
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Device Mismatch
title_zh: Pelgrom 器件 Mismatch
prereqs: []
symbols:
  - symbol: dV_TH
    meaning: Threshold mismatch
    unit: V
  - symbol: V_OV
    meaning: Overdrive voltage
    unit: V
claims:
  - text: Random local variation makes identical transistors differ; larger area and overdrive reduce current mismatch.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Coins from one mold still differ microscopically. Neighboring transistors differ because dopant atoms land randomly.

## Model

Relative current mismatch ≈ sqrt( (d(W/L)/(W/L))^2 + (2*dV_TH/V_OV)^2 ). Pelgrom: sigma scales as 1/sqrt(W*L). Bigger devices and larger overdrive match better.

## Worked example

Geometry error 1%, dV_TH = 2 mV, V_OV = 0.2 V: threshold term 2%, total sqrt(0.01^2+0.02^2) ≈ 2.24%. At 50 uA, difference ≈ 1.12 uA.

## Misconceptions

Mismatch is local difference; PVT shifts both devices together. They need different fixes.

## Checkpoint

I_D = 100 uA, mismatch 3%: current difference? (Answer: 3 uA.)

## Where it bites

Charge-pump up/down mismatch creates static phase offset and reference spurs.
