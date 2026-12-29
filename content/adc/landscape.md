---
id: adc.landscape
domain: adc
stage: 0
title_en: ADC Landscape and Converter Taxonomy
title_zh: ADC 全景与架构分类
prereqs: []
symbols:
  - symbol: N
    meaning: Resolution
    unit: bit
  - symbol: f_s
    meaning: Sampling rate
    unit: Hz
  - symbol: P
    meaning: Power
    unit: W
claims:
  - text: ADC architectures trade speed against resolution; energy per conversion step maps the trade space.
    evidence_refs: ["book:murmann-data-converters"]
  - text: Nyquist-rate families (flash, SAR, pipeline) contrast with oversampling sigma-delta converters.
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

An ADC translates continuous voltage into numbers. No circuit wins at every speed and precision, so families evolved, each tuned to a corner: fast and coarse, slow and precise, and everything between.

## Model

Nyquist-rate converters sample near twice the signal bandwidth: flash (parallel comparators), SAR (binary search), pipeline (staged residue amplification). Oversampling converters sample far faster and trade speed for resolution via noise shaping. Efficiency metric: Walden FoM = P / (2^ENOB * f_s), joules per conversion step, lower is better.

## Worked example

A: 10 bit, 100 MS/s, 10 mW. FoM = 0.01 / (1024 * 1e8) ≈ 9.8e-14 J = 98 fJ/step. B: 16 bit, 1 MS/s, 10 mW. FoM = 0.01 / (65536 * 1e6) ≈ 153 fJ/step. Similar efficiency, opposite applications.

## Misconceptions

More bits is not simply better. The right question is which corner — speed, resolution, power, latency — your application lives in.

## Checkpoint

Which family uses 2^N - 1 comparators, and which trades oversampling for resolution?

## Frontier

Direct RF sampling at GS/s and sub-10 fJ/step sensor converters push both ends at once.
