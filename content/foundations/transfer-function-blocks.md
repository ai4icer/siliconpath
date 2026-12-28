---
id: foundations.transfer-function-blocks
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Block Diagram Algebra
title_zh: 框图代数与闭环传递函数
prereqs: []
symbols:
  - symbol: G(s)
    meaning: Forward transfer function
    unit: dimensionless
  - symbol: H(s)
    meaning: Feedback transfer function
    unit: dimensionless
claims:
  - text: Forward block G with negative feedback H gives closed-loop T = G/(1+G*H).
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Block diagrams split a machine into boxes with arrows. Each box transforms its input by one clean rule; algebra combines the boxes.

## Model

Cascaded blocks multiply: G1 then G2 gives G1*G2. Negative feedback H around G gives T(s) = G(s)/(1 + G(s)*H(s)). Summing junctions add or subtract signals, never transfer functions.

## Worked example

G = 6, H = 0.5: T = 6/(1+3) = 1.5. Note 1/H = 2 — finite loop gain pulls T below it.

## Misconceptions

Adding cascaded transfer functions instead of multiplying; forgetting the feedback sign in the denominator.

## Checkpoint

G = 8, H = 0.25, negative feedback. T? (Answer: 8/3 ≈ 2.67.)

## Where it bites

PFD, loop filter, VCO and divider form one loop; wrong block algebra hides how divider ratio N shapes bandwidth and noise transfer.
