---
id: foundations.clock-skew
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Clock Skew
title_zh: Clock Skew 时钟偏斜
prereqs: []
symbols:
  - symbol: t_skew
    meaning: Clock arrival-time difference
    unit: ps
claims:
  - text: Skew shifts setup/hold margins between registers even at fixed clock period.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A whistle heard later across a large track: the same clock edge reaches different circuits at different moments.

## Model

t_skew = t_clk2 - t_clk1. Positive skew (capture clock late) adds setup margin but eats hold margin; negative skew does the reverse. Skew is static offset; jitter is cycle-to-cycle wobble.

## Worked example

t_clk1 = 120 ps, t_clk2 = 165 ps: skew +45 ps. A 190 ps path in a 250 ps cycle gets capture at 295 ps, leaving 105 ps setup margin.

## Misconceptions

Skew exists even in clean layouts (wire length, load, buffer mismatch). It is not jitter.

## Checkpoint

t_clk1 = 210 ps, t_clk2 = 175 ps: skew? (Answer: -35 ps.)

## Where it bites

Skew between reference, divider and PFD inputs creates static phase error even in lock.
