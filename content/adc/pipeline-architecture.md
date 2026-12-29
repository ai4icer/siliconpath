---
id: adc.pipeline-architecture
domain: adc
stage: 10
title_en: Pipeline ADC Architecture
title_zh: Pipeline ADC 与 1.5-bit MDAC
prereqs:
  - id: adc.flash-architecture
    type: hard
symbols:
  - symbol: G
    meaning: Interstage gain
    unit: V/V
  - symbol: V_res
    meaning: Residue voltage
    unit: V
  - symbol: V_ref
    meaning: Full-scale reference
    unit: V
claims:
  - text: Pipeline stages quantize coarsely, subtract a DAC estimate and amplify the residue.
    evidence_refs: ["book:murmann-data-converters"]
  - text: Redundancy (1.5-bit stages) tolerates comparator offset via digital correction.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

An assembly line: each stage resolves a few bits, subtracts its guess, amplifies the leftover and hands it on. Many samples in flight at once — throughput of flash, hardware of SAR.

## Model

Stage: V_res = G*(V_in - V_dac), G = 2^k for k effective bits. The 1.5-bit stage decides d in {-1,0,+1} with two comparators at thresholds ±V_ref/4, for an input range of ±V_ref/2: V_res = 2*V_in - d*V_ref/2, keeping the residue inside ±V_ref/2. Redundancy absorbs comparator offsets up to about V_ref/8 in this convention, corrected digitally.

## Worked example

V_ref = 1 V, thresholds ±0.25 V, V_in = 0.30 V: d = +1, V_res = 0.60 - 0.50 = 0.10 V, safely in range for the next stage.

## Misconceptions

Latency is not throughput: results emerge cycles late, but one per clock. The residue amplifier, not the comparators, usually dominates power and error.

## Checkpoint

V_in = -0.40 V, V_ref = 1 V: d and V_res for a 1.5-bit stage?

## Frontier

Interleaved pipelines with on-chip gain calibration push 14 bit past 10 GS/s.
