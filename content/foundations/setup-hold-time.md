---
id: foundations.setup-hold-time
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Setup and Hold Time
title_zh: Setup Time 与 Hold Time
prereqs: []
symbols:
  - symbol: t_su
    meaning: Setup time before edge
    unit: ps
  - symbol: t_h
    meaning: Hold time after edge
    unit: ps
claims:
  - text: Data must be stable t_su before and t_h after the clock edge for reliable capture.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A relay handoff needs the runner steady just before and after the line. Flip-flops need the same quiet window around the edge.

## Model

Setup: combinational delay + t_su <= T_clk (ignoring skew). Hold: new data must not race through faster than t_h after the edge — independent of clock period.

## Worked example

T_clk = 1000 ps, t_su = 150 ps: max combinational delay 850 ps. A 900 ps path arrives 50 ps too late.

## Misconceptions

Slowing the clock fixes setup, never hold. Hold violations need delay padding on short paths.

## Checkpoint

T_clk = 600 ps, t_su = 120 ps: max combinational delay? (Answer: 480 ps.)

## Where it bites

Divider/PFD timing violations flip states late and shift divided clock edges.
