---
id: adc.sample-and-hold
domain: adc
stage: 50
title_en: Sample-and-Hold and Input Driving
title_zh: Sample-and-Hold 与 Bootstrapped Switch
prereqs:
  - id: adc.sampling-quantization
    type: hard
symbols:
  - symbol: C
    meaning: Sampling capacitance
    unit: F
  - symbol: kT/C
    meaning: Sampled thermal noise variance
    unit: V^2
  - symbol: tau_s
    meaning: Settling constant R_on*C
    unit: s
claims:
  - text: Sampling injects kT/C noise, bounding capacitor size for a given resolution.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
  - text: Driver and switch must settle within the acquisition window to a fraction of an LSB.
    evidence_refs: ["book:murmann-data-converters"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Hold the input still while measuring: switch closes, capacitor charges, switch opens. Two costs appear instantly — charging takes time through switch resistance, and the frozen voltage carries irreducible kT/C noise.

## Model

Sampled noise variance kT/C, rms sqrt(kT/C). Full-scale sine SNR limit = 10*log10((V_FS^2/8)/(kT/C)). Settling: tau_s = R_on*C; acquisition needs several tau_s for LSB accuracy, more bits needing more time constants. Charge injection and clock feedthrough add signal-dependent error.

## Worked example

12 bit, V_FS = 1 V, C = 1 pF, T = 300 K: kT/C = 4.14e-9 V^2, signal power 0.125 V^2, SNR = 74.8 dB vs 74.0 dB required — just enough, no margin.

## Misconceptions

Smaller C is not free speed: noise grows as 1/sqrt(C) and eats dynamic range.

## Checkpoint

C = 4 pF at 300 K: rms kT/C noise?

## Frontier

Bottom-plate sampling and bootstrapped switches fight injection in nanometer CMOS.
