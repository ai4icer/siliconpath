---
id: adc.sigma-delta-architecture
domain: adc
stage: 50
title_en: Sigma-Delta ADC Architecture
title_zh: Sigma-Delta ADC 与 Noise Shaping
prereqs:
  - id: adc.sampling-quantization
    type: hard
  - id: adc.snr-enob-metrics
    type: soft
symbols:
  - symbol: OSR
    meaning: Oversampling ratio f_s/(2B)
    unit: dimensionless
  - symbol: L
    meaning: Modulator order
    unit: dimensionless
  - symbol: ENOB
    meaning: Effective bits
    unit: bit
claims:
  - text: Noise shaping plus oversampling improves in-band SNR about 6L+3 dB per OSR octave.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
  - text: A coarse quantizer plus decimation filter yields high resolution.
    evidence_refs: ["book:murmann-data-converters"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A 1-bit quantizer is terribly inaccurate — unless you sample far faster than needed and feedback pushes its error to high frequencies, like a whine you can filter out. Trade speed for precision.

## Model

Loop filter integrates input-minus-feedback; quantization noise gets shaped by (1 - z^-1)^L, rising with frequency. In-band SNR gain ≈ (6L+3)*log2(OSR) dB over the raw quantizer, before thermal limits. Digital decimation removes shaped noise and drops the rate.

## Worked example

Second order, OSR = 64: gain ≈ 15*6 = 90 dB over a 1-bit quantizer's ~7.8 dB ideal, ideally ENOB in the mid-teens; thermal noise and stability set the real ceiling. Doubling OSR adds 15 dB, 2.5 bit.

## Misconceptions

Oversampling alone buys 3 dB/octave; the rest is shaping. Higher order is not free: stability and idle tones bite.

## Checkpoint

First-order modulator, OSR = 256: approximate shaping gain in dB?

## Frontier

Continuous-time modulators dominate audio/sensor; MASH cascades reach 20+ bit instrumentation.
