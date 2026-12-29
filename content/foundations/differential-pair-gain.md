---
id: foundations.differential-pair-gain
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Differential Pair Gain
title_zh: 差分对增益与 CMRR
prereqs: []
symbols:
  - symbol: A_d
    meaning: Differential gain
    unit: V/V
  - symbol: g_m
    meaning: Transconductance
    unit: A/V
  - symbol: R_L
    meaning: Load resistance per side
    unit: ohm
claims:
  - text: A differential pair amplifies input difference with gain g_m*R_L while rejecting common-mode signals.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Two people on a seesaw: opposite changes tilt it strongly; equal changes to both sides barely move it. The pair magnifies difference, ignores the shared part.

## Model

Differential gain A_d = g_m * R_L (per-side load, differential output). Common-mode rejection comes from the tail current source's high impedance limiting shared current change; CMRR is the ratio of the two gains.

## Worked example

g_m = 4 mS, R_L = 2.5 kohm: A_d = 10. A 20 mV differential input gives 200 mV differential output.

## Misconceptions

Rejection is not perfect: finite tail impedance and mismatch leak common-mode signal through.

## Checkpoint

g_m = 2 mS, R_L = 5 kohm. A_d? (Answer: 10 V/V.)

## Where it bites

Differential PFD/comparator paths reject supply and substrate noise; poor matching lets it corrupt phase comparison.
