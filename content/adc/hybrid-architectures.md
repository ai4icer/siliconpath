---
id: adc.hybrid-architectures
domain: adc
stage: 100
title_en: Hybrid and Noise-Shaping SAR
title_zh: Hybrid ADC 与 Noise-Shaping SAR
prereqs:
  - id: adc.sigma-delta-architecture
    type: hard
  - id: adc.sar-architecture
    type: hard
symbols:
  - symbol: OSR
    meaning: Oversampling ratio
    unit: dimensionless
  - symbol: e_q
    meaning: Quantization error
    unit: V
  - symbol: H(z)
    meaning: Error-feedback filter
    unit: dimensionless
claims:
  - text: Residue feedback shapes SAR quantization noise, granting extra bits at modest OSR.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
  - text: First-order shaping gains about 9 dB per OSR octave vs 3 dB plain oversampling.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

SAR leaves a residue — input minus quantized output. Noise-shaping SAR recycles it: filter the leftover, add it to the next sample, error moves to high frequencies where digital filtering removes it. Sigma-delta's best trick, SAR's efficiency.

## Model

Error feedback: output error = (1 - H(z))*e_q. First-order in-band noise ≈ (delta^2/12)*(pi^2/(3*OSR^3)), falling 9 dB/octave. The analog residue filter and one-cycle loop delay are the design crux.

## Worked example

10-bit SAR, OSR = 4: plain oversampling gains 6 dB. First-order shaping gains 10*log10(3*64/pi^2) ≈ 12.9 dB ≈ 2.1 bit — roughly 12-bit effective from a 10-bit core, before thermal limits.

## Misconceptions

Not SAR plus digital filter: without the analog residue path there is no shaping. It does not replace high-order sigma-delta at very high resolution.

## Checkpoint

OSR = 8, first-order shaping: expected SNR gain over Nyquist operation?

## Frontier

NS-SAR Schreier FoM above 180 dB in audio and precision sensor interfaces.
