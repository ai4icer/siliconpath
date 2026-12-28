---
id: foundations.capacitor-impedance-pole
domain: foundations
kind: micro
stage: 0
minutes: 4
title_en: Capacitor Impedance and Pole
title_zh: 电容阻抗与单极点
prereqs: []
symbols:
  - symbol: Z_C
    meaning: Capacitor impedance
    unit: ohm
  - symbol: omega_p
    meaning: Pole angular frequency
    unit: rad/s
claims:
  - text: Series R with shunt C forms a first-order low-pass pole at omega_p = 1/(R*C).
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A capacitor blocks steady signals like a wall but lets fast wiggles through: its opposition falls as frequency rises.

## Model

Z_C = 1/(j*omega*C), magnitude 1/(omega*C). Series R, shunt C: H(j*omega) = 1/(1 + j*omega/omega_p), omega_p = 1/(R*C). At omega_p gain is -3 dB and phase -45°.

## Worked example

R = 10 kohm, C = 1 pF: omega_p = 1/(1e4 * 1e-12) = 1e8 rad/s, i.e. f_p ≈ 15.9 MHz.

## Misconceptions

A pole is not a physical spike; it is the corner where rolloff reaches -20 dB/decade beyond it.

## Checkpoint

R = 1 kohm, C = 1 pF. omega_p? (Answer: 1e9 rad/s.)

## Where it bites

Extra loop-filter poles slow PLL lock and add phase lag that pushes the loop toward ringing.
