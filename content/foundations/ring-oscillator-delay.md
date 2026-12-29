---
id: foundations.ring-oscillator-delay
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Ring Oscillator Delay
title_zh: Ring Oscillator 环振延迟
prereqs: []
symbols:
  - symbol: t_d
    meaning: Per-stage delay
    unit: s
  - symbol: N
    meaning: Number of inverting stages
    unit: dimensionless
claims:
  - text: An N-stage ring oscillator has period 2*N*t_d.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Pass a baton around a circle of inverters: polarity flips each lap, so a full cycle takes two laps.

## Model

N odd inverting stages, delay t_d each: period T = 2*N*t_d, f_osc = 1/(2*N*t_d). Control voltage changes t_d, hence frequency — that is the tuning mechanism.

## Worked example

3 stages, t_d = 50 ps: T = 300 ps, f_osc ≈ 3.33 GHz.

## Misconceptions

Dividing by N instead of 2N; even N single-ended rings latch instead of oscillating.

## Checkpoint

5 stages, t_d = 100 ps. Period? (Answer: 1 ns.)

## Where it bites

Supply noise modulating t_d directly frequency-modulates a ring VCO — jitter.
