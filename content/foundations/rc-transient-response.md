---
id: foundations.rc-transient-response
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: RC Step and Settling Transient
title_zh: RC 阶跃响应与建立时间
prereqs: []
symbols:
  - symbol: tau
    meaning: Time constant RC
    unit: s
  - symbol: v_C(t)
    meaning: Capacitor voltage
    unit: V
claims:
  - text: An uncharged series RC reaches about 63.2% of a step after one time constant.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Charging a capacitor through a resistor is filling a bucket through a narrow straw: fast at first, then exponentially slower as the level rises.

## Model

Step 0 to V_DD, v_C(0)=0: v_C(t) = V_DD*(1 - e^(-t/tau)), tau = R*C. Settling within fraction epsilon takes t = tau*ln(1/epsilon).

## Worked example

R = 2 kohm, C = 50 pF → tau = 100 ns. A 1.2 V step reaches 1.2*(1-e^-1) ≈ 0.758 V after 100 ns. Settling to 1% takes 100 ns * ln(100) ≈ 461 ns.

## Misconceptions

Thinking charging is linear and finishes at t = tau; using a labeled resistor instead of the Thevenin resistance the capacitor actually sees.

## Checkpoint

R = 4 kohm, C = 25 pF. Tau, and time to 0.5% error? (Answer: tau = 100 ns, t = 100*ln(200) ≈ 530 ns.)

## Where it bites

Loop-filter RC branches set PLL zero/pole time constants. Slow settling delays lock after a divider or reference change.
