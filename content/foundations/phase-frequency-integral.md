---
id: foundations.phase-frequency-integral
domain: foundations
kind: micro
stage: 0
minutes: 4
title_en: Instantaneous Phase and Frequency
title_zh: 瞬时相位与频率积分关系
prereqs: []
symbols:
  - symbol: phi(t)
    meaning: Instantaneous phase
    unit: rad
  - symbol: f(t)
    meaning: Instantaneous frequency
    unit: Hz
claims:
  - text: Instantaneous phase is the integral of instantaneous angular frequency plus an initial offset.
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Phase is how far a runner has gone around a circular track; frequency is the current pace. Total progress is pace added up over time, even when the pace keeps changing.

## Model

Angular frequency is the derivative of phase: omega(t) = 2*pi*f(t) = d(phi)/dt. Integrating, phi(t) = phi(0) + integral of 2*pi*f(tau) dtau. Constant f0 gives phi(t) = phi(0) + 2*pi*f0*t.

## Worked example

f jumps from 100 MHz (0–2 ns) to 120 MHz (2–4 ns), phi(0)=0. First segment: 2*pi*100e6*2e-9 = 0.4*pi rad. Second: 2*pi*120e6*2e-9 = 0.48*pi rad. Total phi(4 ns) = 0.88*pi rad.

## Misconceptions

Multiplying the final frequency by total time when frequency changed mid-interval; forgetting the 2*pi between Hz and rad/s.

## Checkpoint

phi(0) = pi/2, constant f = 50 MHz. What is phi(3 ns) in terms of pi? (Answer: 0.8*pi rad.)

## Where it bites

A VCO controls frequency while the PFD compares phase. Confusing a frequency step with an instant phase jump wrecks cycle-slip and lock-time estimates.
