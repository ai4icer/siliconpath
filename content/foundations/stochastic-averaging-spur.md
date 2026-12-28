---
id: foundations.stochastic-averaging-spur
domain: foundations
kind: micro
stage: 0
minutes: 4
title_en: Periodic Averaging and Spurs
title_zh: 周期调制与离散杂散
prereqs: []
symbols:
  - symbol: f_ref
    meaning: Ripple/reference frequency
    unit: Hz
  - symbol: V_avg
    meaning: Period-averaged value
    unit: V
claims:
  - text: Period averaging extracts the mean; periodic ripple creates discrete spectral lines (spurs).
    evidence_refs: ["book:oppenheim-signals-and-systems"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Averaging a repeating waveform gives its baseline, like a daily temperature average. The wiggle still exists in time — and shows as sharp spikes in frequency.

## Model

V_avg = (1/T) * integral over one period. Ripple repeating at f_ref produces discrete lines at f_ref and harmonics, not smooth noise.

## Worked example

Ripple swinging 0.8–1.2 V symmetric, T = 0.1 us: average 1.0 V, but a discrete tone sits at 10 MHz.

## Misconceptions

Zero-mean ripple is not spectrally invisible; averaging hides it at DC only.

## Checkpoint

Ripple period T = 0.05 us: fundamental frequency? (Answer: 20 MHz.)

## Where it bites

Reference feedthrough ripple on VCO control becomes reference spurs beside the carrier.
