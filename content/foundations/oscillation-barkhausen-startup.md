---
id: foundations.oscillation-barkhausen-startup
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Oscillation Startup
title_zh: 振荡起振条件
prereqs: []
symbols:
  - symbol: L(jw)
    meaning: Loop gain
    unit: V/V
claims:
  - text: Startup needs loop phase a multiple of 360 degrees and small-signal loop gain above unity.
    evidence_refs: ["book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Push a swing at its own rhythm, slightly harder than drag removes: amplitude builds instead of dying.

## Model

Barkhausen: total loop phase 0° (mod 360°) and |L| >= 1 for sustained oscillation. Startup needs small-signal |L| > 1 so noise grows; nonlinearity then settles effective |L| = 1 at final amplitude.

## Worked example

Phase -360° at 100 MHz with small-signal gain 1.5: starts up, amplitude grows until compression brings gain to 1.

## Misconceptions

|L| = 1 exactly is not a startup condition; below 1 perturbations decay, and margin is needed across corners.

## Checkpoint

Phase -360° at 50 MHz, loop gain 0.8. Starts? (Answer: No — gain below 1, signals decay.)

## Where it bites

Weak startup margin across PVT corners means a VCO that sometimes never oscillates.
