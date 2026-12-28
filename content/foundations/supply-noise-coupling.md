---
id: foundations.supply-noise-coupling
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Supply Noise Coupling
title_zh: 电源噪声耦合
prereqs: []
symbols:
  - symbol: Z_p
    meaning: Power-rail impedance
    unit: ohm
  - symbol: I_sw
    meaning: Switching current spike
    unit: A
claims:
  - text: Switching current through nonzero rail impedance creates supply ripple that couples into sensitive nodes.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Power lines are not ideal wires. Fast logic draws sharp current bursts through real resistance and inductance, shaking the supply like a cup being jostled.

## Model

Ripple V = I_sw * Z_p. A victim block seeing fraction alpha gets noise alpha*I_sw*Z_p. Decoupling capacitors lower Z_p at high frequency; separate supplies and guard rings lower alpha.

## Worked example

I_sw = 20 mA, Z_p = 2 ohm, alpha = 0.25: ripple 40 mV, coupled noise 10 mV. Cutting Z_p to 0.5 ohm with decoupling drops noise to 2.5 mV.

## Misconceptions

A 1.8 V rail is not 1.800 V everywhere; local bounce shifts references of neighboring circuits.

## Checkpoint

I_sw = 10 mA, Z_p = 3 ohm, alpha = 0.5. Coupled noise? (Answer: 15 mV.)

## Where it bites

Supply ripple on VCO delay/control nodes modulates frequency directly — rail noise becomes timing jitter.
