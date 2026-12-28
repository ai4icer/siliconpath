---
id: pll.what-is-a-pll
domain: pll
stage: 1
title_en: What a PLL Does
title_zh: PLL 到底在做什么
prereqs: []
symbols:
  - symbol: f_ref
    meaning: reference frequency
    unit: Hz
  - symbol: f_out
    meaning: output frequency
    unit: Hz
  - symbol: N
    meaning: feedback division ratio
    unit: dimensionless
claims:
  - text: A locked PLL forces f_out = N * f_ref with a bounded phase error.
    evidence_refs: ["book:gardner-phaselock-techniques", "book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: Drafted by AI assistant, pending human domain review.
---

## Intuition

A PLL is a feedback loop that makes an oscillator's phase follow a
reference. Think of two runners: the reference sets the pace, the
oscillator adjusts its stride until their footsteps stay aligned.

## Model

Phase detector compares reference phase with divided output phase; the
loop filter turns the error into a control signal; the oscillator
integrates frequency into phase. Lock means average frequency error is
zero and phase error stays bounded.

## Worked example

f_ref = 26 MHz, N = 100 → f_out = 2.6 GHz. Change N to 101 and the
loop re-locks at 2.626 GHz; the step size equals f_ref.

## Misconceptions

- "Locked means phase error is zero." No — bounded, generally nonzero,
  and its fluctuation is exactly what jitter measures.
- "A PLL cleans any input." It filters reference noise above the loop
  bandwidth and oscillator noise below it; it is a noise-shaping system.

## Checkpoint

1. Why does the output step size equal f_ref in an integer-N PLL?
2. Which noise source dominates far from the carrier, and why?

## Frontier

Fractional-N, ADPLL, and injection-locked variants relax the
step-size / noise / power tradeoffs of the integer-N baseline.
