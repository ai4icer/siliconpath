---
id: foundations.pn-junction
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: PN Junction Basics
title_zh: PN 结基础
prereqs: []
symbols:
  - symbol: V_D
    meaning: Diode voltage
    unit: V
  - symbol: I_S
    meaning: Saturation current
    unit: A
  - symbol: V_T
    meaning: Thermal voltage (~25 mV at room temperature)
    unit: V
claims:
  - text: PN junction current grows exponentially with forward voltage and blocks under reverse bias.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A one-way valve for current. Forward bias shrinks the depletion barrier and current floods; reverse bias widens it and almost nothing flows.

## Model

I_D = I_S*(exp(V_D/(n*V_T)) - 1), n ≈ 1–2. Every ~60 mV more forward bias multiplies current by ~10 at room temperature.

## Worked example

I_S = 1e-14 A, V_D = 0.6 V, V_T = 25 mV: exp(24) ≈ 2.65e10, I_D ≈ 0.265 mA.

## Misconceptions

No sharp 0.7 V turn-on; current flows at all forward voltages, exponentially less. Reverse leakage is small, not zero.

## Checkpoint

Same diode at V_D = 0.66 V: I_D roughly? (Answer: ~2.65 mA, 10x larger.)

## Where it bites

Varactors are PN junctions; exponential behavior drives leakage and tuning nonlinearity.
