---
id: foundations.comparator-regeneration
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Comparator Regeneration
title_zh: Comparator 正反馈 Regeneration
prereqs: []
symbols:
  - symbol: V_0
    meaning: Initial differential voltage
    unit: V
  - symbol: tau_reg
    meaning: Regeneration time constant
    unit: s
claims:
  - text: Positive feedback exponentially amplifies a small initial difference until the latch snaps to logic levels.
    evidence_refs: ["book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A ball balanced on a ridge: the tiniest nudge decides which side it falls, faster and faster. Regeneration turns a tiny tilt into a decisive output.

## Model

V_out(t) = V_0 * exp(t/tau_reg). Decision time to reach threshold V_th is tau_reg * ln(V_th/V_0) — logarithmic in initial difference, so tiny V_0 is expensive.

## Worked example

V_0 = 10 mV, tau_reg = 20 ps, t = 40 ps: exp(2) ≈ 7.39, V_out ≈ 73.9 mV.

## Misconceptions

Comparators do not decide instantly; close calls take measurably longer (the root of metastability).

## Checkpoint

V_0 = 5 mV, t/tau_reg = 1, exp(1) ≈ 2.72. V_out? (Answer: 13.6 mV.)

## Where it bites

Near zero phase error, slow regeneration delays control pulses and adds timing uncertainty.
