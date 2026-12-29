---
id: foundations.metastability
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Metastability
title_zh: Metastability 亚稳态
prereqs: []
symbols:
  - symbol: tau
    meaning: Regeneration time constant
    unit: ps
  - symbol: t_res
    meaning: Allowed resolution time
    unit: ps
claims:
  - text: Sampling changing data can leave a flip-flop unresolved, with probability decaying as exp(-t_res/tau).
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A pencil balanced on its tip hovers before falling either way. A flip-flop sampled mid-transition hovers near mid-voltage before resolving.

## Model

Unresolved probability scales as exp(-t_res/tau). Doubling resolution time squares the failure probability — synchronizer chains buy exponential safety with linear delay.

## Worked example

Failure factor 1/1000 at t_res becomes 1/1000000 at 2*t_res: 1000x safer for one extra cycle.

## Misconceptions

Metastability is not permanent stuckness; noise resolves it, long hangs are just exponentially rare. It cannot be eliminated, only budgeted.

## Checkpoint

P = 0.01 at t_res; doubling t_res gives? (Answer: 0.0001.)

## Where it bites

Unresolved synchronizer/PFD edges add timing jitter and occasional cycle errors.
