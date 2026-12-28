---
id: foundations.adc-dac-basics
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: ADC/DAC Basics
title_zh: ADC/DAC 基础
prereqs: []
symbols:
  - symbol: N
    meaning: Bits
    unit: dimensionless
  - symbol: LSB
    meaning: One code step
    unit: V
claims:
  - text: N-bit conversion maps a span into 2^N levels spaced one LSB apart.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A DAC is a staircase of voltage steps; an ADC picks the nearest step for a smooth input. More steps, smoother approximation.

## Model

LSB = V_ref / 2^N. DAC output = code * LSB. Ideal quantization error stays within ±0.5 LSB; real converters add offset, gain error and nonlinearity (INL/DNL).

## Worked example

V_ref = 4 V, N = 2: LSB = 1 V. Code 3 outputs 3.0 V.

## Misconceptions

More bits do not guarantee accuracy; noise and nonlinearity can corrupt low bits entirely.

## Checkpoint

V_ref = 8 V, N = 3: LSB? (Answer: 1.0 V.)

## Where it bites

Quantization and offset in digital control paths disturb tuning voltage and phase noise.
