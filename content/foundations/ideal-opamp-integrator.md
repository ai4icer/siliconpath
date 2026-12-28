---
id: foundations.ideal-opamp-integrator
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Ideal Op-Amp Integrator
title_zh: 理想运放积分器
prereqs: []
symbols:
  - symbol: R
    meaning: Input resistor
    unit: ohm
  - symbol: C
    meaning: Feedback capacitor
    unit: F
claims:
  - text: Ideal integrator holds virtual ground and integrates input current onto the feedback capacitor.
    evidence_refs: ["book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Feedback pins the inverting input to virtual ground. No current enters the op-amp, so input current flows into the capacitor and ramps the output.

## Model

I_in = V_in/R, capacitor current C*dV_out/dt = -I_in, so dV_out/dt = -V_in/(R*C). Transfer function -1/(s*R*C): a pole at DC, infinite DC gain.

## Worked example

V_in = 2 V, R = 10 kohm, C = 1 uF: slope -200 V/s; after 0.01 s, V_out = -2.0 V.

## Misconceptions

An integrator is not a fixed-gain amplifier; DC input ramps output until saturation.

## Checkpoint

V_in = 1 V, R = 5 kohm, C = 1 uF, V_out(0)=0. V_out after 0.02 s? (Answer: -4.0 V.)

## Where it bites

The loop-filter integrator gives zero steady-state phase error; too much integration slows response and overshoots.
