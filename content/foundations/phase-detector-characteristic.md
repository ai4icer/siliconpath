---
id: foundations.phase-detector-characteristic
domain: foundations
kind: micro
stage: 0
minutes: 4
title_en: Phase Detector Characteristic
title_zh: 鉴相特性与线性区
prereqs: []
symbols:
  - symbol: K_pd
    meaning: Phase detector gain
    unit: V/rad
  - symbol: delta_phi
    meaning: Phase error
    unit: rad
claims:
  - text: In its linear range, average detector output is K_pd times phase error.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A phase detector reports how far apart two edges are. Near zero offset, bigger shift means proportionally bigger average output.

## Model

V_out = K_pd * delta_phi inside the linear window. Outside, the characteristic folds or saturates and the slope definition breaks.

## Worked example

K_pd = 0.4 V/rad, delta_phi = 0.25 rad: V_out = 0.10 V. Error growing to 0.40 rad raises output to 0.16 V.

## Misconceptions

Output does not climb linearly over a full cycle; real detectors wrap or clip outside their window.

## Checkpoint

K_pd = 0.5 V/rad, delta_phi = -0.3 rad. V_out? (Answer: -0.15 V.)

## Where it bites

Locking on a folded slope flips feedback sign; acquisition stalls or oscillates instead of locking.
