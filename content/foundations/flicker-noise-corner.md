---
id: foundations.flicker-noise-corner
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Flicker Noise Corner
title_zh: 1/f Flicker Noise 与 Corner 频率
prereqs: []
symbols:
  - symbol: f_c
    meaning: Flicker corner frequency
    unit: Hz
  - symbol: S_n(f)
    meaning: Noise PSD
    unit: V^2/Hz
claims:
  - text: The 1/f corner is where flicker PSD falls to the flat white-noise floor.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A steady background hum plus slow rumbles that grow louder the slower you listen. The corner is where rumble and hum are equally loud.

## Model

Flicker PSD = K/f, white PSD flat. Corner f_c = K/S_white where they cross. Larger device area lowers K.

## Worked example

White floor 10 nV^2/Hz, flicker 200 nV^2/Hz at 1 Hz: f_c = 200/10 = 20 Hz. Above 20 Hz white dominates.

## Misconceptions

Flicker does not vanish above f_c; it just falls below the white floor and still adds power near the corner (total there is 2x).

## Checkpoint

Flicker 600 nV^2/Hz at 1 Hz, white 30 nV^2/Hz. f_c? (Answer: 20 Hz.)

## Where it bites

Device flicker upconverts to close-in phase noise inside loop bandwidth, hurting spectral purity.
