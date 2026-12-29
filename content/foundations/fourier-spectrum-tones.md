---
id: foundations.fourier-spectrum-tones
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Fourier Spectrum and Modulation Tones
title_zh: Fourier 频谱与调制 Spur
prereqs: []
symbols:
  - symbol: f_c
    meaning: Carrier frequency
    unit: Hz
  - symbol: f_m
    meaning: Modulation frequency
    unit: Hz
  - symbol: beta_f
    meaning: Modulation index
    unit: dimensionless
claims:
  - text: Tone modulation at f_m creates sidebands around the carrier at f_c ± k*f_m.
    evidence_refs: ["book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Viewed by frequency instead of time, a bumpy wave splits into pure sine tones like notes on a keyboard.

## Model

A pure tone sits at ±f_c. Phase/frequency modulation at rate f_m adds sidebands at f_c ± k*f_m; small modulation index beta_f means the first pair dominates, each about beta_f/2 of carrier amplitude.

## Worked example

f_c = 100 MHz, f_m = 200 kHz: first sidebands at 99.8 and 100.2 MHz. With beta_f = 0.02, each sideband is ~1% of carrier, -40 dBc.

## Misconceptions

A sideband is not an independent carrier; it is spectrum created by time-varying phase.

## Checkpoint

f_c = 50 MHz, f_m = 1 MHz. First sidebands? (Answer: 49 and 51 MHz.)

## Where it bites

Reference spurs and fractional-N tones are exactly these sidebands near the PLL output, corrupting adjacent channels.
