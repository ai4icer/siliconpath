---
id: adc.snr-enob-metrics
domain: adc
stage: 10
title_en: SNR, SNDR and ENOB
title_zh: SNR、SNDR、SFDR 与 ENOB
prereqs:
  - id: adc.sampling-quantization
    type: hard
symbols:
  - symbol: SNR
    meaning: Signal-to-noise ratio
    unit: dB
  - symbol: SNDR
    meaning: Signal-to-noise-and-distortion ratio
    unit: dB
  - symbol: ENOB
    meaning: Effective number of bits
    unit: bit
claims:
  - text: Ideal N-bit SNR for a full-scale sine is 6.02N + 1.76 dB.
    evidence_refs: ["book:murmann-data-converters"]
  - text: ENOB = (SNDR - 1.76) / 6.02 converts measured performance to honest bits.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A ruler is only as many bits as its marks are even and its body straight. SNR counts random fuzz, SNDR also counts distortion, ENOB states how many honest bits you actually got.

## Model

Sine in, FFT out. SNR excludes harmonics; SNDR includes them. ENOB = (SNDR - 1.76)/6.02. Always quote ENOB with input frequency and amplitude — it falls as f_in rises. SFDR and dynamic range complete the picture.

## Worked example

Nominal 10 bit: SNR 60.5 dB, SNDR 59.8 dB. Ideal is 61.96 dB. ENOB = (59.8 - 1.76)/6.02 = 9.64 bit — 0.36 bit lost to noise and distortion.

## Misconceptions

ENOB is not a constant of the chip; it is a function of frequency, amplitude and temperature. A single headline number hides the curve.

## Checkpoint

SNDR = 68 dB: ENOB, and how does it compare to an 11-bit rating?

## Frontier

Digital calibration buys back fractions of an ENOB that analog matching cannot.
