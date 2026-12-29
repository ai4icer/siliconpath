---
id: foundations.switch-charge-injection
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Switch Charge Injection
title_zh: 开关 Charge Injection 与 Clock Feedthrough
prereqs: []
symbols:
  - symbol: Q_ch
    meaning: Channel charge dumped at turn-off
    unit: C
  - symbol: C_H
    meaning: Hold capacitance
    unit: F
claims:
  - text: MOS switch turn-off dumps channel charge onto the hold capacitor and couples clock edges through overlap capacitance.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Pinching a hose shut still splashes trapped water into the cup. A transistor switch likewise leaves charge behind when it opens.

## Model

Voltage error dV = Q_injected / C_H, plus clock feedthrough via gate-overlap capacitance divider. Bigger C_H, dummy switches and differential sampling reduce the error.

## Worked example

Q = 0.2 pC onto C_H = 100 pF: dV = 2 mV. Halving C_H doubles the error.

## Misconceptions

An off switch is not an ideal open: channel carriers and overlap capacitors remain physically present.

## Checkpoint

Q = 0.5 pC, C_H = 250 pF. |dV|? (Answer: 2 mV.)

## Where it bites

Charge-pump switch injection perturbs control voltage every reference cycle — reference spurs.
