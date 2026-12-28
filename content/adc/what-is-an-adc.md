---
id: adc.what-is-an-adc
domain: adc
stage: 1
title_en: What an ADC Does
title_zh: ADC 到底在做什么
prereqs: []
symbols:
  - symbol: V_in
    meaning: Analog input
    unit: V
  - symbol: D
    meaning: Output code
    unit: dimensionless
  - symbol: V_ref
    meaning: Full-scale reference
    unit: V
claims:
  - text: An ADC samples in time and quantizes in amplitude.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
  - text: The LSB, V_ref / 2^N, is the smallest resolvable step.
    evidence_refs: ["book:murmann-data-converters"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Measuring water level with a ruler marked every centimeter: look at one instant (sampling), read the nearest mark (quantization), report a number. An ADC does this with voltage.

## Model

Range 0 to V_ref split into 2^N bins of width LSB = V_ref / 2^N. Ideal code D = floor(V_in / LSB), representing D * LSB with error under 1 LSB (under 0.5 LSB with rounding offset). Two information losses: discrete time, rounded amplitude — both controlled, both budgeted.

## Worked example

8 bit, V_ref = 2.5 V: LSB = 9.77 mV. V_in = 1.234 V gives D = floor(126.4) = 126, representing 1.231 V, error 3.5 mV.

## Misconceptions

The code is not the voltage; multiply by LSB to recover volts. More bits means finer amplitude bins, not better time accuracy — that is jitter's job.

## Checkpoint

4 bit, V_ref = 1.0 V, V_in = 0.7 V: code and represented voltage?

## Frontier

Modern converters ship as systems: reference, buffer and digital calibration folded on-chip.
