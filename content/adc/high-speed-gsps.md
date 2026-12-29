---
id: adc.high-speed-gsps
domain: adc
stage: 100
title_en: GS/s High-Speed Converters
title_zh: GS/s 高速 ADC 与 Aperture Jitter
prereqs:
  - id: adc.interleaving
    type: hard
  - id: adc.comparator-design
    type: soft
symbols:
  - symbol: f_in
    meaning: Input frequency
    unit: Hz
  - symbol: t_j
    meaning: RMS aperture jitter
    unit: s
  - symbol: BW
    meaning: Input bandwidth
    unit: Hz
claims:
  - text: At multi-GHz inputs, clock jitter usually caps SNR before quantization.
    evidence_refs: ["book:murmann-data-converters"]
  - text: Interleaved slices with front-end sampling dominate GS/s design.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Photographing a hummingbird: shutter timing repeatability matters more than pixel count. GS/s converters are limited by how precisely they capture the sampling instant.

## Model

Jitter ceiling SNR_j = -20*log10(2*pi*f_in*t_j). Total SNR is dominated by the worse of jitter and quantization (6.02N+1.76). Input network needs bandwidth well above f_in and settling within the sample period; ENOB vs f_in is the honest curve.

## Worked example

f_in = 1 GHz, t_j = 50 fs: 2*pi*f_in*t_j = 3.1e-4, SNR_j ≈ 70 dB ≈ 11.3 bit. At 200 fs: 58 dB ≈ 9.3 bit, whatever the quantizer.

## Misconceptions

Faster sampling does not raise SNR at high f_in. "10 bit, 10 GS/s" says nothing about resolution at Nyquist.

## Checkpoint

t_j = 100 fs: at what f_in does jitter limit SNR to 62 dB?

## Frontier

100+ GS/s via massive interleaving and sub-30 fs integrated jitter for optical links and direct RF sampling.
