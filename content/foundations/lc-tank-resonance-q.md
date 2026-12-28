---
id: foundations.lc-tank-resonance-q
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: LC Tank Resonance and Quality Factor
title_zh: LC 谐振频率与品质因数 Q
prereqs: []
symbols:
  - symbol: omega_0
    meaning: Resonant angular frequency
    unit: rad/s
  - symbol: Q
    meaning: Tank quality factor
    unit: dimensionless
  - symbol: R_p
    meaning: Equivalent parallel loss resistance
    unit: ohm
claims:
  - text: A parallel LC tank resonates at 1/sqrt(LC) rad/s; higher Q means less energy lost per cycle.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

An LC tank sloshes energy between inductor and capacitor like a swing. Q measures how many swings before friction damps the motion down.

## Model

omega_0 = 1/sqrt(L*C), f_0 = omega_0/(2*pi). With parallel loss R_p: Q = R_p/(omega_0*L) = omega_0*R_p*C.

## Worked example

L = 2 nH, C = 2 pF, R_p = 400 ohm. omega_0 = 1/sqrt(4e-21) ≈ 1.58e10 rad/s, f_0 ≈ 2.52 GHz. omega_0*L ≈ 31.6 ohm, so Q = 400/31.6 ≈ 12.6.

## Misconceptions

Confusing series loss R_s with parallel R_p (Q = omega_0*L/R_s, not R_s/(omega_0*L)); dropping the 2*pi between rad/s and Hz.

## Checkpoint

L = 1 nH, C = 4 pF, R_p = 500 ohm. omega_0 and Q? (Answer: 1.58e10 rad/s, Q ≈ 31.6.)

## Where it bites

Low tank Q forces larger VCO current to sustain oscillation and degrades phase noise — noisy, power-hungry clock synthesis.
