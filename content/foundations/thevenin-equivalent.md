---
id: foundations.thevenin-equivalent
domain: foundations
kind: micro
stage: 0
minutes: 4
title_en: Thevenin Equivalent
title_zh: Thevenin 戴维南等效
prereqs: []
symbols:
  - symbol: V_th
    meaning: Open-circuit voltage
    unit: V
  - symbol: R_th
    meaning: Equivalent resistance
    unit: ohm
claims:
  - text: Any linear two-terminal network behaves as V_th in series with R_th.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

From outside, a wall of resistors and sources looks like one battery with internal resistance. Loading it reveals the sag.

## Model

V_th is open-circuit voltage; R_th is resistance looking back with independent sources zeroed. Load R_L sees V_L = V_th * R_L/(R_th + R_L).

## Worked example

V_th = 2.4 V, R_th = 200 ohm, R_L = 600 ohm: V_L = 2.4 * 0.75 = 1.8 V.

## Misconceptions

V_th appears only unloaded; heavy loads divide it down across R_th.

## Checkpoint

V_th = 3.0 V, R_th = 300 ohm, R_L = 300 ohm. V_L? (Answer: 1.5 V.)

## Where it bites

Finite charge-pump output resistance and divider input loading shift bias and effective loop gain.
