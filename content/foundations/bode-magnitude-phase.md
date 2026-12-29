---
id: foundations.bode-magnitude-phase
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Bode Plots and Phase Margin
title_zh: Bode 图与 Phase Margin
prereqs: []
symbols:
  - symbol: PM
    meaning: Phase margin at unity-gain crossover
    unit: deg
  - symbol: omega_c
    meaning: Crossover frequency
    unit: rad/s
claims:
  - text: A first-order pole rolls magnitude off at -20 dB/decade above its corner and adds phase lag approaching -90 degrees.
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Bode plots turn frequency curves into straight-line sketches on a log axis. You add slopes instead of multiplying fractions, and check how close phase comes to flipping negative feedback into positive.

## Model

Single pole at omega_p: magnitude flat below, -20 dB/decade above. Phase is -arctan(omega/omega_p): about -5.7° at 0.1*omega_p, -45° at omega_p, -84.3° at 10*omega_p. Phase margin PM = 180° + phase at crossover omega_c where |T| = 1.

## Worked example

Crossover 10 Mrad/s, poles at 1 and 20 Mrad/s. Phase contributions: -arctan(10) ≈ -84.3° and -arctan(0.5) ≈ -26.6°, total -110.9°. PM ≈ 69.1° — comfortable stability.

## Misconceptions

Reading phase margin at the -180° frequency instead of 0 dB crossover; assuming a pole's phase stops at exactly -90° just past its corner.

## Checkpoint

Single pole corner 2 Mrad/s, crossover 20 Mrad/s. Phase margin? (Answer: 180 - arctan(10) ≈ 95.7°.)

## Where it bites

Extra loop-filter or parasitic poles eat PLL phase margin near crossover: low margin means control-voltage ringing and jitter peaking.
