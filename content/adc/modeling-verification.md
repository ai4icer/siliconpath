---
id: adc.modeling-verification
domain: adc
stage: 100
title_en: Behavioral Modeling and Verification
title_zh: Coherent Sampling 与 ADC 建模验证
prereqs:
  - id: adc.snr-enob-metrics
    type: hard
  - id: adc.calibration-dnl-inl
    type: soft
symbols:
  - symbol: SNDR
    meaning: Signal-to-noise-and-distortion
    unit: dB
  - symbol: ENOB
    meaning: Effective bits
    unit: bit
  - symbol: N_fft
    meaning: FFT length
    unit: samples
claims:
  - text: Behavioral models predict ENOB far faster than transistor simulation.
    evidence_refs: ["book:murmann-data-converters"]
  - text: Coherent sampling avoids spectral leakage in FFT testing.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Crash-test the computer model, not a thousand cars. Model the converter as ideal quantizer plus error terms — offset, gain, DNL table, jitter — and verify whole signal chains in minutes.

## Model

y[n] = G*(x[n] + jitter error) + offset + DNL(x) + q. Coherent FFT (integer cycles in record) separates harmonics from noise; SNDR then ENOB = (SNDR-1.76)/6.02. Sweep one error at a time to find the dominant term; Monte Carlo over mismatch for yield.

## Worked example

12-bit model, SNDR 58.8 dB: ENOB = 9.48 bit vs 74 dB ideal. Sweeping jitter 1 ps to 100 fs recovers SNDR to 72 dB — jitter was the culprit, budget accordingly.

## Misconceptions

Matching ENOB in a model does not prove silicon works; missing mechanisms (metastability, incomplete settling) stay missing. Verify at both levels.

## Checkpoint

SNDR 61.9 dB: ENOB? SNDR needed for true 12 bit?

## Frontier

ML-assisted models interpolate corners for digitally-assisted converters that self-calibrate in simulation.
