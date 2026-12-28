---
id: foundations.small-signal-linearization
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Small-Signal Taylor Linearization
title_zh: 小信号线性化
prereqs: []
symbols:
  - symbol: X_0
    meaning: Bias operating point
    unit: V
  - symbol: dx
    meaning: Small deviation from bias
    unit: V
claims:
  - text: Near bias X_0, f(X_0+dx) ≈ f(X_0) + f'(X_0)*dx for small dx.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Zoom into any curved slope and a short stretch looks like a straight ramp. Linearization replaces a device curve with its tangent at the bias point.

## Model

f(X_0 + dx) ≈ f(X_0) + k*dx, k = f'(X_0). The slope k is the small-signal gain — g_m for a transistor, K_VCO for an oscillator. Change the bias, change the gain.

## Worked example

f(x) = 2x^2 at X_0 = 3: slope 12. dx = 0.05 gives output change ≈ 0.6 (exact: 2*3.05^2 - 18 = 0.605).

## Misconceptions

Plugging total signal into the slope formula; forgetting gain depends on bias point.

## Checkpoint

f(x) = x^3 + 2x at X_0 = 2: slope? (Answer: 14.)

## Where it bites

K_VCO and K_PD are tangent slopes at lock. Large swings leave the linear region and loop dynamics change.
