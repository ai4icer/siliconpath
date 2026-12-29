---
id: foundations.flip-flops
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Flip-Flops
title_zh: Flip-Flop (DFF) 触发器
prereqs: []
symbols:
  - symbol: D
    meaning: Data input
    unit: dimensionless
  - symbol: Q
    meaning: Stored output
    unit: dimensionless
claims:
  - text: A rising-edge D flip-flop captures D at the clock edge and holds Q until the next edge.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A camera shutter captures the scene at the instant you press, ignoring what happens after. A flip-flop is that shutter for one bit.

## Model

D must be stable setup time t_su before and hold time t_h after the rising edge. Q updates to D after clock-to-Q delay t_c2q and holds until the next edge. Violating the window risks metastability.

## Worked example

t_su = 30 ps, t_h = 20 ps, t_c2q = 45 ps, edge at 1000 ps: D stable 970–1020 ps, Q valid at 1045 ps.

## Misconceptions

A flip-flop is not a level-sensitive latch: while CLK is merely high or low, D changes are ignored.

## Checkpoint

Edge at 500 ps, t_c2q = 35 ps. Q updates at? (Answer: 535 ps.)

## Where it bites

PFDs and dividers are flip-flops; near-simultaneous edges invite metastability that corrupts phase comparison.
