---
id: adc.flash-architecture
domain: adc
stage: 10
title_en: Flash ADC Architecture
title_zh: Flash ADC 架构
prereqs:
  - id: adc.sampling-quantization
    type: hard
symbols:
  - symbol: N
    meaning: Resolution
    unit: bit
  - symbol: V_ref
    meaning: Ladder reference
    unit: V
  - symbol: LSB
    meaning: V_ref / 2^N
    unit: V
claims:
  - text: Flash quantizes in one cycle with 2^N - 1 parallel comparators.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
  - text: Comparator count, input capacitance and power grow exponentially with N.
    evidence_refs: ["book:murmann-data-converters"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Ask every question at once: a row of judges, each comparing the input to one threshold, verdict instant. The crowd grows exponentially with resolution.

## Model

Resistor ladder makes thresholds at half-LSB offsets; comparators below V_in fire, forming a thermometer code; an encoder makes binary. One cycle, no feedback — fastest architecture, hungriest.

## Worked example

3 bit, V_ref = 1 V: LSB = 125 mV, 7 comparators at 62.5 to 812.5 mV. V_in = 0.300 V fires two, code 010 = 250 mV represented, within half an LSB.

## Misconceptions

Flash is not the best ADC; at 8 bit it needs 255 comparators loading the input, with kickback and power exploding.

## Checkpoint

6-bit flash: comparator count, and LSB at V_ref = 2.4 V?

## Frontier

Flash survives as sub-blocks inside pipeline and folding converters.
