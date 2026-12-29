---
id: adc.sampling-quantization
domain: adc
stage: 10
title_en: Sampling and Quantization
title_zh: Sampling、Aliasing 与 Quantization
prereqs:
  - id: adc.what-is-an-adc
    type: hard
symbols:
  - symbol: f_s
    meaning: Sampling rate
    unit: Hz
  - symbol: B
    meaning: Signal bandwidth
    unit: Hz
  - symbol: delta
    meaning: Quantization step (LSB)
    unit: V
claims:
  - text: Sampling above twice the bandwidth avoids aliasing.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
  - text: Quantization error is bounded by half an LSB and models as white noise of power delta^2/12.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Snapshots of a moving scene: too few and fast motion runs backwards (wagon-wheel effect). Quantization snaps each snapshot's brightness to fixed levels. Both discard information in controlled amounts.

## Model

Nyquist: f_s > 2B or high frequencies fold into band as aliases. Quantization error lies in (-delta/2, +delta/2), rms delta/sqrt(12). Full-scale sine SNR = 6.02N + 1.76 dB — each bit buys ~6 dB.

## Worked example

12 bit at 44.1 kS/s: Nyquist band 22.05 kHz covers audio; ideal SNR = 6.02*12 + 1.76 = 74.0 dB. At f_s = 30 kHz a 25 kHz tone aliases to 5 kHz, a phantom whistle.

## Misconceptions

Oversampling alone adds no bits; it spreads quantization noise wider so filtering can recover in-band SNR at 3 dB per octave.

## Checkpoint

16 bit, V_ref = 1 V: delta and rms quantization noise?

## Frontier

Sigma-delta converters weaponize noise spreading with feedback shaping.
