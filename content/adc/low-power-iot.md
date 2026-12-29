---
id: adc.low-power-iot
domain: adc
stage: 100
title_en: Ultra-Low-Power Converters
title_zh: 超低功耗 SAR 与 kT/C 边界
prereqs:
  - id: adc.sar-architecture
    type: hard
  - id: adc.sigma-delta-architecture
    type: soft
symbols:
  - symbol: P
    meaning: Power
    unit: W
  - symbol: ENOB
    meaning: Effective bits
    unit: bit
  - symbol: FoM_W
    meaning: Walden figure of merit
    unit: J/step
claims:
  - text: Walden FoM below 10 fJ/step is reached in advanced low-power designs.
    evidence_refs: ["book:murmann-data-converters"]
  - text: SAR dominates ultra-low-power use, drawing no static current between trials.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A sensor waking once per second needs a converter that sips, not sprints. SAR passes charge only during conversion; idle costs nothing. Burst mode fits sleeping systems.

## Model

FoM_W = P/(2^ENOB * f_s). kT/C sets a floor: each extra bit roughly doubles required sampling capacitance and energy at fixed speed and swing. Leakage, reference and clock overhead dominate at the lowest rates — duty cycling and power gating matter as much as the core.

## Worked example

ENOB 8, 100 kS/s, 1 uW: FoM = 1e-6/(256*1e5) = 39 fJ/step. At 10 fJ/step the same job costs 0.26 uW.

## Misconceptions

Nanowatt power is not efficiency; normalize by speed and resolution. Lower supply saves energy but worsens offset and noise relatively.

## Checkpoint

ENOB 10, 1 MS/s, FoM 5 fJ/step: power?

## Frontier

Sub-threshold SAR at a few fJ/step enables energy-harvesting implants.
