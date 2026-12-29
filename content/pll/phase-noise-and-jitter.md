---
id: pll.phase-noise-and-jitter
domain: pll
stage: 10
title_en: Phase Noise and Jitter
title_zh: Phase Noise 与 Jitter
prereqs:
  - id: pll.what-is-a-pll
    type: hard
symbols:
  - symbol: L(f)
    meaning: single-sideband phase noise at offset f
    unit: dBc/Hz
  - symbol: sigma_t
    meaning: RMS time jitter
    unit: s
  - symbol: f0
    meaning: carrier frequency
    unit: Hz
claims:
  - text: RMS jitter follows from integrating SSB phase noise over a stated band; jitter numbers without integration band are meaningless.
    evidence_refs: ["paper:hajimiri-lee-1998", "book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: Drafted by AI assistant, pending human domain review.
---

## Intuition

Phase noise is the oscillator's footsteps wandering early or late.
Plotted against offset frequency it shows *where* the wandering lives:
close-in wander is slow drift, far-out wander is fast edge fuzz.

## Model

L(f) in dBc/Hz is noise power in 1 Hz at offset f, relative to carrier.
RMS phase jitter: sigma_phi^2 = 2 * integral of L_linear(f) df over the
integration band. Time jitter: sigma_t = sigma_phi / (2*pi*f0).

## Worked example

Flat L = -120 dBc/Hz from 1 kHz to 10 MHz at f0 = 2.6 GHz:
integral ≈ 1e-12 * 1e7 = 1e-5; sigma_phi = sqrt(2e-5) ≈ 4.47e-3 rad;
sigma_t ≈ 4.47e-3 / (2*pi*2.6e9) ≈ 274 fs.

## Misconceptions

- Comparing jitter numbers integrated over different bands.
- Treating a single L(f) spot value as a jitter specification.

## Checkpoint

1. Recompute the example with integration to 100 MHz. What changes?
2. Why the factor of 2 in the integral?

## Frontier

Sub-100 fs PLLs push integration-band conventions and measurement
floors; always state band and reference tier with any jitter claim.
