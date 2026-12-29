---
id: foundations.laplace-poles-zeros
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Laplace Poles, Zeros, and Time Response
title_zh: "Laplace 极零点（Poles & Zeros）"
prereqs: []
symbols:
  - symbol: H(s)
    meaning: Transfer function
    unit: dimensionless
  - symbol: p
    meaning: Pole location
    unit: rad/s
  - symbol: z
    meaning: Zero location
    unit: rad/s
claims:
  - text: Left-half-plane poles produce decaying exponential modes; zeros shape amplitude and transient weighting.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Poles are a system's natural tendencies — whether a pushed swing dies down or runs away. Zeros are shaping knobs adjusting how strongly input slopes enter the response.

## Model

First-order lag H(s) = K/(s+a), a>0. Unit step response: y(t) = (K/a)*(1 - e^(-a*t)). The pole at s=-a sets the decay rate; a zero adds a derivative-like term.

## Worked example

H(s) = 10/(s+2), unit step: y(t) = 5*(1 - e^(-2t)). y(0)=0, settles to 5, time constant 0.5 s.

## Misconceptions

Thinking zeros cause blow-up (poles set growth/decay); sign slips turning e^(-a*t) decay into growth.

## Checkpoint

H(s) = 6/(s+3), unit step. Steady-state y? (Answer: 6/3 = 2.)

## Where it bites

Loop-filter poles and compensation zeros set PLL phase margin, peaking and overshoot. A misplaced zero turns clean lock into ringing.
