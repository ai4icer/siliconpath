---
id: foundations.temperature-coefficient
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Temperature Coefficients
title_zh: 温度系数
prereqs: []
symbols:
  - symbol: TC
    meaning: Fractional change per kelvin
    unit: ppm/K
  - symbol: dT
    meaning: Temperature change
    unit: K
claims:
  - text: Temperature coefficients quantify fractional parameter drift per kelvin.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A metal ruler expands on a hot day and every measurement shifts. Resistors and references drift the same way as the chip heats.

## Model

X(T) ≈ X(T_0)*(1 + TC*1e-6*dT), TC in ppm/K. Opposite-TC elements can cancel: that is how bandgap references work.

## Worked example

R = 1000 ohm, TC = +1500 ppm/K, dT = 20 K: change 1000*1500e-6*20 = 30 ohm, R ≈ 1030 ohm.

## Misconceptions

ppm/K is fractional, not absolute ohms per kelvin; multiply by 1e-6 and by the nominal value.

## Checkpoint

2000 ohm, TC = -500 ppm/K, dT = +30 K: new R? (Answer: 1970 ohm.)

## Where it bites

Loop-filter R, bias and varactor drift shift bandwidth, damping and free-running frequency with temperature.
