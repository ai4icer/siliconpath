---
id: foundations.sampling-aliasing-fold
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Sampling and Aliasing
title_zh: Nyquist 采样与 Aliasing 折叠
prereqs: []
symbols:
  - symbol: f_s
    meaning: Sampling frequency
    unit: Hz
  - symbol: f_alias
    meaning: Apparent aliased frequency
    unit: Hz
claims:
  - text: Sampling at f_s folds tones above f_s/2 into baseband at |f_in - k*f_s|.
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Snapshots of a spinning wheel taken too slowly make it look slower or backwards. Fast wiggles sampled too rarely disguise themselves as slow waves.

## Model

Nyquist frequency f_s/2 bounds unambiguous sampling. A tone f_in above it appears at f_alias = |f_in - k*f_s| for the integer k landing it in [0, f_s/2].

## Worked example

f_s = 100 MHz, f_in = 70 MHz: f_alias = |70 - 100| = 30 MHz. The samples are indistinguishable from a true 30 MHz tone.

## Misconceptions

Undersampling does not erase the signal; its energy folds and corrupts another band.

## Checkpoint

f_s = 80 MHz, f_in = 50 MHz. Alias in [0, 40 MHz]? (Answer: 30 MHz.)

## Where it bites

In sampled PLL detectors, reference harmonics and spurs fold into loop bandwidth and become output jitter.
