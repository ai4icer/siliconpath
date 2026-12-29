---
id: foundations.pvt-variation
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: PVT Variation
title_zh: PVT 波动（Process/Voltage/Temp）
prereqs: []
symbols:
  - symbol: V_DD
    meaning: Supply voltage
    unit: V
  - symbol: T
    meaning: Temperature
    unit: K
claims:
  - text: Process, voltage and temperature shifts move transistor speed and bias across operating conditions.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Identical bicycles ride differently with soft tires, low seat, hot day. Chips shift with manufacturing (P), supply level (V) and temperature (T).

## Model

Linearize: X ≈ X_0*(1 + k_V*dV + k_T*dT) + process offset. Higher V_DD speeds devices; higher T lowers mobility and usually slows them. Design must work at all corners, not just nominal.

## Worked example

Delay 100 ps, k_V = -0.20/V, k_T = +0.002/K. dV = -0.10 V, dT = +40 K: factor 1 + 0.02 + 0.08 = 1.10, delay 110 ps.

## Misconceptions

PVT is not only a digital timing concern; analog bias, gain and oscillator frequency drift too.

## Checkpoint

80 ps delay, PVT adds 15%: new delay? (Answer: 92 ps.)

## Where it bites

PVT moves the VCO tuning curve; insufficient range or margin means no lock at some corner.
