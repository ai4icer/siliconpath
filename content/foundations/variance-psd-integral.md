---
id: foundations.variance-psd-integral
domain: foundations
kind: micro
stage: 0
minutes: 6
title_en: Variance via PSD Integration
title_zh: 功率谱积分求方差与抖动
prereqs: []
symbols:
  - symbol: sigma_phi^2
    meaning: Phase variance
    unit: rad^2
  - symbol: S_phi(f)
    meaning: One-sided phase PSD
    unit: rad^2/Hz
claims:
  - text: Integrating a one-sided phase PSD over a band yields the phase variance in that band.
    evidence_refs: ["book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A PSD shows how variance is spread across frequency, like a histogram over bins. Total variance in a window is the area under the curve across that window.

## Model

sigma_phi^2 = integral from f1 to f2 of S_phi(f) df. Flat S0 gives sigma_phi^2 = S0*(f2-f1). Always state f1 and f2 — variance without a band is meaningless.

## Worked example

S_phi = 2e-10 rad^2/Hz flat from 1 kHz to 101 kHz (bandwidth 1e5 Hz). Variance = 2e-10 * 1e5 = 2e-5 rad^2, so RMS phase ≈ 4.5e-3 rad.

## Misconceptions

Using a single PSD point as variance without integrating; mixing one-sided and two-sided PSDs (factor of two).

## Checkpoint

S_phi = 4e-11 rad^2/Hz flat from 10 kHz to 210 kHz. Phase variance? (Answer: 4e-11 * 2e5 = 8e-6 rad^2.)

## Where it bites

PLL jitter is integrated phase noise. Wrong limits or a skipped integral distort every jitter prediction downstream.
