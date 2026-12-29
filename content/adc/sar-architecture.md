---
id: adc.sar-architecture
domain: adc
stage: 10
title_en: SAR ADC Architecture
title_zh: SAR ADC 与 CDAC 架构
prereqs:
  - id: adc.sampling-quantization
    type: hard
symbols:
  - symbol: N
    meaning: Resolution
    unit: bit
  - symbol: C
    meaning: CDAC unit capacitance
    unit: F
  - symbol: f_s
    meaning: Conversion rate
    unit: Hz
claims:
  - text: SAR resolves one bit per cycle by binary search with a comparator and feedback DAC.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
  - text: Capacitor matching in the charge-redistribution DAC sets linearity.
    evidence_refs: ["book:murmann-data-converters"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Twenty questions, halving the possibilities each time. SAR plays it with voltage: guess the middle, one comparator answers, uncertainty halves. N questions, N bits.

## Model

Sample-and-hold, comparator, capacitive DAC, SAR logic. Cycle k trials weight V_ref/2^k; comparator sign keeps or clears the bit. Binary-weighted capacitors 2^(N-1)C down to C do charge redistribution; a half-LSB offset gives rounding.

## Worked example

3 bit, V_ref = 1 V, V_in = 0.60 V. Trial 0.5: keep (1--). Trial 0.75: clear (10-). Trial 0.625: clear (100) without offset; with half-LSB offset the result rounds to 101 = 0.625 V, error 25 mV.

## Misconceptions

The algorithm is exact; limits are capacitor matching, comparator noise and DAC settling per bit trial.

## Checkpoint

4-bit SAR, V_ref = 1.6 V, V_in = 1.0 V: list the trial voltages.

## Frontier

Near-zero static current makes SAR the default for low-power sensing.
