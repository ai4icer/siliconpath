---
id: adc.dac-and-reference
domain: adc
stage: 50
title_en: DAC and Reference Design
title_zh: Segmented DAC 与 Reference 驱动
prereqs:
  - id: adc.sar-architecture
    type: hard
symbols:
  - symbol: LSB
    meaning: V_ref / 2^N
    unit: V
  - symbol: V_ref
    meaning: Reference voltage
    unit: V
  - symbol: sigma_m
    meaning: Unit-element mismatch std
    unit: dimensionless
claims:
  - text: DAC element matching directly limits converter linearity.
    evidence_refs: ["book:murmann-data-converters"]
  - text: Reference settling, noise and drift appear as gain error and noise.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

The comparator only says bigger or smaller; the DAC is the ruler and the reference defines the meter. A wobbly ruler ruins a perfect measurer.

## Model

LSB = V_ref/2^N. Binary DAC MSB must match the sum of the rest within ~0.5 LSB — relative accuracy order 1/2^N, hence segmentation and calibration at high N. Reference must settle within 0.5 LSB each bit trial and stay quiet in-band; drift is full-scale gain error.

## Worked example

12 bit, V_ref = 1 V: LSB = 244 uV. Reference settling target 122 uV = 122 ppm. A 1 mV temperature drift is 0.1% gain error — fine for control, fatal for metering.

## Misconceptions

Accurate DC value is not enough: dynamic settling and noise during conversion cause missing codes despite a perfect average.

## Checkpoint

10 bit, V_ref = 2.5 V: LSB and half-LSB settling target?

## Frontier

Element rotation and digital calibration relax matching; trimmed references hold ppm drift.
