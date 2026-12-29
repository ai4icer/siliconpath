---
id: adc.calibration-dnl-inl
domain: adc
stage: 50
title_en: Calibration, DNL and INL
title_zh: DNL、INL 与数字 Calibration
prereqs:
  - id: adc.snr-enob-metrics
    type: hard
  - id: adc.dac-and-reference
    type: soft
symbols:
  - symbol: DNL
    meaning: Code-width deviation
    unit: LSB
  - symbol: INL
    meaning: Cumulative transition deviation
    unit: LSB
  - symbol: W(k)
    meaning: Width of code k
    unit: V
claims:
  - text: DNL below -1 LSB means a missing code; INL accumulates DNL.
    evidence_refs: ["book:murmann-data-converters"]
  - text: Digital calibration converts matching problems into measurement problems.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

DNL asks: is each step the right size? INL asks: after many steps, has the converter wandered off course? Daily errors and their running sum. Calibration measures the wander and undoes it digitally.

## Model

DNL(k) = (W(k) - LSB)/LSB. INL(k) = sum of DNL up to k. INL shape predicts distortion: parabolic gives second harmonic, S-shaped gives third. Foreground calibration measures at startup; background calibration tracks during operation.

## Worked example

Widths 0.55, 0.45, 0.50, 0.60, 0.40, 0.50, 0.50 V with LSB 0.5 V: DNL = +0.1, -0.1, 0, +0.2, -0.2, 0, 0. INL peaks at +0.2 LSB, no missing codes.

## Misconceptions

Calibration fixes static mismatch, not noise, jitter or settling — a calibrated converter can still fail at high f_in.

## Checkpoint

DNL = +0.4 LSB after prior INL sum -0.3 LSB: new INL?

## Frontier

Background calibration delivers 14-16 bit linearity from mismatched nanometer elements.
