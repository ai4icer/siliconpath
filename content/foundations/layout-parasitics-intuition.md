---
id: foundations.layout-parasitics-intuition
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Layout Parasitics
title_zh: Layout 寄生 RC 直觉
prereqs: []
symbols:
  - symbol: C_p
    meaning: Parasitic capacitance
    unit: F
  - symbol: R_w
    meaning: Wire resistance
    unit: ohm
  - symbol: tau
    meaning: RC delay
    unit: s
claims:
  - text: Real wires add unintended R and C that slow signals beyond schematic ideals.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Schematic lines look weightless. On silicon every trace has width, length and neighbors — a tiny resistor and capacitor combined.

## Model

Wire segment delay tau ≈ R_w * C_p. Doubling length roughly doubles both R and C, so tau grows ~4x. Short, direct routing and shielding keep parasitics small.

## Worked example

R_w = 50 ohm, C_p = 200 fF: tau = 10 ps. Longer path 150 ohm, 400 fF: tau = 60 ps, six times slower.

## Misconceptions

Clean schematic simulation does not mean clean silicon; at speed or distance, wiring dominates timing.

## Checkpoint

R_w = 25 ohm, C_p = 400 fF. tau? (Answer: 10 ps.)

## Where it bites

Parasitic C on charge-pump/loop-filter nodes shifts pole and zero frequencies, eating phase margin.
