---
id: foundations.mos-threshold-capacitance
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: MOS Threshold and Capacitance
title_zh: MOS 阈值与电容
prereqs: []
symbols:
  - symbol: V_TH
    meaning: Threshold voltage
    unit: V
  - symbol: C_ox
    meaning: Oxide capacitance per area
    unit: F/m^2
claims:
  - text: A MOS device conducts strongly above threshold; its gate is an oxide capacitor.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A voltage-controlled switch whose handle is a capacitor: gate plate over thin oxide, attracting carriers to form a channel once voltage crosses threshold.

## Model

Strong conduction when V_GS > V_TH; overdrive V_OV = V_GS - V_TH sets current and g_m. Gate capacitance C_G = C_ox*W*L — no DC gate current, but switching must charge C_G.

## Worked example

C_ox = 10 fF/um^2, W = 10 um, L = 1 um: C_G = 100 fF. V_TH = 0.4 V, V_GS = 0.9 V gives 0.5 V overdrive.

## Misconceptions

Below threshold is not perfectly off: subthreshold current flows exponentially and matters for leakage and low-power design.

## Checkpoint

V_GS = 0.3 V, V_TH = 0.4 V: on or off? (Answer: Off, below threshold — only subthreshold leakage.)

## Where it bites

Ignoring gate capacitance underestimates divider/PFD delay and clock feedthrough.
