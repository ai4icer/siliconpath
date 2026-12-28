---
id: foundations.dbc-hz-psd
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Phase Noise Density in dBc/Hz
title_zh: 相位噪声功率谱密度单位
prereqs: []
symbols:
  - symbol: L(delta_f)
    meaning: SSB phase noise density relative to carrier
    unit: dBc/Hz
  - symbol: S_phi
    meaning: One-sided phase PSD
    unit: rad^2/Hz
claims:
  - text: dBc/Hz is noise power in a 1 Hz bandwidth at a given offset, relative to total carrier power.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A real oscillator smears energy into sidebands around the carrier. dBc/Hz tells you how much noise sits in a 1 Hz slice at a chosen distance from the main tone.

## Model

L(delta_f) = 10*log10(noise power in 1 Hz at offset delta_f / carrier power). For small phase fluctuations, L ≈ S_phi/2 in linear units.

## Worked example

L(1 MHz) = -110 dBc/Hz, flat over a 10 kHz slice. Linear density 1e-11 per Hz, times 1e4 Hz gives relative power 1e-7, i.e. -70 dBc in that slice.

## Misconceptions

Reading dBc/Hz as total band noise instead of per-hertz density; forgetting dBc is relative to carrier, not absolute power.

## Checkpoint

L = -90 dBc/Hz flat across 1 MHz. Integrated noise in dBc? (Answer: -90 + 60 = -30 dBc.)

## Where it bites

Close-in PLL noise comes from reference and charge pump, far-out from the VCO. Misreading dBc/Hz breaks channel-interference and jitter budgets.
