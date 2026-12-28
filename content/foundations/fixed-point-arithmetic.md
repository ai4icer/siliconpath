---
id: foundations.fixed-point-arithmetic
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Fixed-Point Arithmetic
title_zh: 定点数运算
prereqs: []
symbols:
  - symbol: Qm.n
    meaning: m integer bits, n fractional bits
    unit: dimensionless
  - symbol: step
    meaning: LSB value 2^-n
    unit: dimensionless
claims:
  - text: Fixed-point places the binary point at a constant position, trading range for hardware simplicity.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Counting money in cents: only whole numbers, simple addition. Fixed-point does the same for fractions in hardware.

## Model

Code X represents X * 2^-n. Aligned addition adds codes directly. Multiplication doubles fractional bits and needs rescaling; exceeding range wraps or saturates.

## Worked example

Step 0.25 (n=2): 1.75 is code 7, 0.50 is code 2, sum code 9 = 2.25.

## Misconceptions

Addition does not lose precision at fixed step; overflow and rounding after multiplication are the real hazards.

## Checkpoint

Q4.2 (step 0.25), code 11: value? (Answer: 2.75.)

## Where it bites

Narrow fractional accumulators in digital PLLs quantize tuning words into frequency error and spurs.
