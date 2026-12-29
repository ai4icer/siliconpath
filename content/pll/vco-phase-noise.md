---
id: pll.vco-phase-noise
domain: pll
stage: 10
title_en: VCO Phase Noise Mechanisms
title_zh: VCO Phase Noise 机制
prereqs:
  - id: pll.phase-noise-and-jitter
    type: hard
symbols:
  - symbol: L(delta_f)
    meaning: Single-sideband phase noise at offset delta_f
    unit: dBc/Hz
  - symbol: delta_f
    meaning: Frequency offset from the carrier
    unit: Hz
  - symbol: K_vco
    meaning: VCO tuning gain
    unit: rad/s/V
claims:
  - text: Thermal and flicker noise in active and passive oscillator elements up-convert around the carrier, creating inverse-square and inverse-cube offset regions.
    evidence_refs: ["paper:hajimiri-lee-1998", "book:razavi-rf-microelectronics"]
  - text: Noise on the VCO control line modulates oscillation frequency through tuning gain, translating supply and filter noise directly into phase variations.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A real oscillator does not produce an infinitely sharp spectral line; random timing fluctuations spread its energy into sidebands around the carrier. In a VCO, thermal noise from transistors and resonator loss plus low-frequency flicker noise get shaped by the oscillation cycle and control node, turning into phase noise and clock jitter.

## Model

Phase noise L(delta_f) measures noise power in a 1 Hz bandwidth at offset delta_f relative to carrier power. In classic oscillator noise models, white thermal noise produces a 1/delta_f^2 (-20 dB/dec) slope, while up-converted device flicker noise produces a 1/delta_f^3 (-30 dB/dec) slope closer to the carrier. Control-node voltage noise v_n shifts frequency by delta_omega ≈ K_vco * v_n, producing phase fluctuations via integration.

## Worked example

Suppose an LC VCO has phase noise of -105 dBc/Hz at a 1 MHz offset inside a 1/delta_f^2 region. Moving ten times farther out to 10 MHz reduces noise by 20 dB, giving -125 dBc/Hz. Conversely, moving ten times closer to 100 kHz within the same slope increases noise by 20 dB to -85 dBc/Hz.

## Misconceptions

A widespread misconception is that oscillator phase noise comes solely from additive noise being filtered by the resonator tank. Time-varying impulse sensitivity shows that noise injected at different points of the oscillation waveform affects phase differently depending on phase sensitivity. Designers also sometimes overlook how a high K_vco magnifies control-line noise while helping cover process variation.

## Checkpoint

Why does a 1/delta_f^2 region change by 20 dB per decade of offset frequency? How does raising K_vco affect both tuning range and sensitivity to control-node noise?

## Frontier

Precision wireline links and millimeter-wave transceivers push for ultra-low jitter and high oscillation frequencies where tank quality factor and flicker up-conversion become critical. Switched-capacitor tuning banks, transformer-based resonators, and flicker-reduction techniques remain active research areas.
