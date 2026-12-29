---
id: foundations.finite-state-machine
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Finite State Machines
title_zh: FSM 有限状态机
prereqs: []
symbols:
  - symbol: S
    meaning: Current state
    unit: dimensionless
  - symbol: X
    meaning: Input
    unit: dimensionless
claims:
  - text: An FSM's next state is a fixed function of current state and input, advanced by a clock.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A robot with short memory: one of a few named situations, fixed rules for jumping between them each clock tick. Traffic lights work this way.

## Model

S_next = f(S, X), output = g(S, X) (Mealy) or g(S) (Moore). State lives in flip-flops; k flip-flops give at most 2^k states.

## Worked example

Detect two consecutive 1s: S0 = none seen, S1 = one seen. Input 1,0,1,1 walks S0→S1→S0→S1→S1, output fires only on the last bit.

## Misconceptions

An FSM remembers only what its state encodes — no hidden memory. Unreachable or inescapable states are design bugs, not features.

## Checkpoint

In the example, S1 with input 0 goes to? (Answer: S0.)

## Where it bites

Lock detectors and calibration controllers are FSMs; a sloppy transition table hangs the PLL forever.
