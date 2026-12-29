---
id: foundations.varactor-tuning-cv
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Varactor Tuning
title_zh: Varactor 变容管 C-V 调谐
prereqs: []
symbols:
  - symbol: C_V
    meaning: Varactor capacitance
    unit: F
  - symbol: V_R
    meaning: Reverse bias voltage
    unit: V
claims:
  - text: Reverse-biased junction capacitance decreases as reverse bias widens the depletion region.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A varactor is a diode used backwards: not to conduct, but as a voltage-turned knob. More reverse bias widens the depletion gap, like pulling capacitor plates apart.

## Model

C_V = C_0 / (1 + V_R/V_phi)^m, V_phi ≈ 0.7 V, m ≈ 0.3–0.5. LC tuning: f_osc = 1/(2*pi*sqrt(L*C_V)). Capacitance ratio over the bias range sets tuning range.

## Worked example

C_0 = 1 pF, m = 0.5, V_R = 0.7 V: C_V = 1/sqrt(2) ≈ 0.707 pF. With L = 10 nH, f_osc ≈ 1.89 GHz.

## Misconceptions

Varactors stay reverse-biased; forward bias destroys the capacitor effect. C-V is nonlinear, so K_VCO varies across the band.

## Checkpoint

V_R increases: C_V up or down? (Answer: Down — depletion widens.)

## Where it bites

VCO tuning range and K_VCO variation come straight from this curve; misjudging the ratio leaves band gaps.
