---
id: foundations.negative-feedback-loop
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Negative Feedback and Loop Gain
title_zh: 负反馈环路与开环增益
prereqs: []
symbols:
  - symbol: L
    meaning: Loop gain
    unit: dimensionless
  - symbol: A
    meaning: Forward gain
    unit: dimensionless
  - symbol: beta
    meaning: Feedback factor
    unit: dimensionless
claims:
  - text: Negative feedback with loop gain L = A*beta gives closed-loop gain A/(1+L).
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Negative feedback steers back toward lane center: drift right, correction pushes left, error shrinks.

## Model

Y = A*E, E = X - beta*Y, so Y/X = A/(1 + A*beta) = A/(1+L). Large L makes gain ≈ 1/beta, set by the feedback network, not the forward path.

## Worked example

A = 99, beta = 1: Y/X = 99/100 = 0.99. A 1% error remains — that residual is what the loop lives on.

## Misconceptions

High loop gain is not automatically calm: if phase lag reaches 180° while |L| >= 1, feedback turns positive and oscillates.

## Checkpoint

A = 19, beta = 1. Y/X? (Answer: 0.95.)

## Where it bites

A PLL locks phase through exactly this loop; excess gain or delay near crossover causes overshoot, jitter peaking, or cycle slip.
