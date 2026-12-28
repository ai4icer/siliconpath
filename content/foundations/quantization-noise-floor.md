---
id: foundations.quantization-noise-floor
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Uniform Quantization Noise
title_zh: 均匀量化误差与噪声基底
prereqs: []
symbols:
  - symbol: Delta
    meaning: Quantization step size
    unit: V
  - symbol: N
    meaning: Number of bits
    unit: dimensionless
claims:
  - text: Uniform quantization error in [-Delta/2, Delta/2] has variance Delta^2/12.
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Rounding prices to the nearest dollar leaves small errors. A converter rounding smooth voltages to discrete steps leaves step-sized errors: quantization noise.

## Model

Error uniform in [-Delta/2, Delta/2] has mean-square Delta^2/12. Full-scale sine, N bits: SNR ≈ 6.02*N + 1.76 dB — each added bit buys about 6 dB.

## Worked example

4 bits over 1.6 V span: Delta = 0.1 V, noise power = 0.01/12 ≈ 8.3e-4 V^2, SNR = 6.02*4 + 1.76 ≈ 25.8 dB.

## Misconceptions

Quantization noise is white only when the signal exercises many levels uncorrelatedly; a quiet DC input produces deterministic error, not noise.

## Checkpoint

6-bit quantizer SNR? (Answer: 6.02*6 + 1.76 ≈ 37.9 dB.)

## Where it bites

Fractional-N PLLs shape this noise with a sigma-delta modulator; unfiltered shaped noise degrades phase noise.
