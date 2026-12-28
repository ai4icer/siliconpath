---
id: foundations.phasor-rotation
domain: foundations
kind: micro
stage: 0
minutes: 4
title_en: Complex Phasors and Rotation
title_zh: 复相量与旋转算子
prereqs: []
symbols:
  - symbol: z
    meaning: Complex phasor (amplitude and phase)
    unit: V
  - symbol: theta
    meaning: Phase angle
    unit: rad
claims:
  - text: Multiplying a phasor by exp(j*theta) rotates it by theta without changing magnitude.
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A complex number is an arrow on a map. Multiplying by a unit complex number turns the arrow — no sine/cosine juggling per shift.

## Model

z = A*exp(j*theta). Rotating by phi: z*exp(j*phi) = A*exp(j*(theta+phi)). Magnitude stays A since |exp(j*phi)| = 1. Multiplying by j = exp(j*pi/2) is a quarter turn.

## Worked example

z = 6*exp(j*0.2) rotated by 0.5 rad gives 6*exp(j*0.7): same length, angle 0.7 rad.

## Misconceptions

Multiplying by j does not stretch or add energy; it only shifts phase by pi/2.

## Checkpoint

z = 10*exp(j*1.1) times exp(j*0.4): magnitude and angle? (Answer: 10, 1.5 rad.)

## Where it bites

I/Q branches are pi/2 rotations. Sign errors flip sidebands and corrupt phase tracking.
