---
id: foundations.counter-divider
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Counters and Dividers
title_zh: 计数器与分频器
prereqs: []
symbols:
  - symbol: N
    meaning: Division ratio
    unit: dimensionless
  - symbol: f_in
    meaning: Input clock frequency
    unit: Hz
  - symbol: f_out
    meaning: Divided output frequency
    unit: Hz
claims:
  - text: A divide-by-N counter outputs f_out = f_in/N with period N*T_in.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Clap once every eight footsteps: claps happen eight times less often than steps. A divider turns a fast rhythm into a slower, even beat.

## Model

Flip-flop counters count input cycles and pulse every N. f_out = f_in/N; each toggle stage divides by 2, so k stages give 2^k. Programmable counters give arbitrary N.

## Worked example

VCO at 2.4 GHz into divide-by-8: f_out = 300 MHz, period 3.33 ns.

## Misconceptions

Division lowers frequency and stretches period; it never multiplies. Duty cycle of the output is a separate design choice.

## Checkpoint

f_in = 1.6 GHz, N = 4. f_out? (Answer: 400 MHz.)

## Where it bites

The feedback divider sets PLL multiplication N; its noise, referred to output, grows with N — divider design is jitter design.
