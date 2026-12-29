---
id: adc.interleaving
domain: adc
stage: 50
title_en: Time Interleaving
title_zh: Time-Interleaved ADC (TI-ADC)
prereqs:
  - id: adc.pipeline-architecture
    type: hard
  - id: adc.calibration-dnl-inl
    type: soft
symbols:
  - symbol: M
    meaning: Channel count
    unit: dimensionless
  - symbol: f_s,ch
    meaning: Per-channel rate
    unit: Hz
  - symbol: delta_t
    meaning: Timing skew
    unit: s
claims:
  - text: Interleaving M channels multiplies effective sample rate by M.
    evidence_refs: ["book:murmann-data-converters"]
  - text: Skew error scales with input slew rate and creates pattern spurs.
    evidence_refs: ["book:murmann-data-converters"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A relay team: M ADCs sample in rotation, each at a comfortable pace, combined stream looks like one very fast converter.

## Model

f_s,eff = M * f_s,ch. Offset mismatch makes spurs at multiples of f_s,eff/M; gain and skew mismatch make signal images near those frequencies. Skew error amplitude ≈ A*2*pi*f_in*delta_t — grows with input frequency, so calibration must track temperature.

## Worked example

8 channels at 1 GS/s give 8 GS/s. Skew 100 fs at f_in = 1 GHz, A = 1 V: error 2*pi*1e9*1e-13 ≈ 0.63 mV, about -64 dBFS — dominating a 10-bit budget unless calibrated.

## Misconceptions

Interleaving multiplies rate, not per-channel bandwidth or resolution; each channel still settles to full accuracy. More channels convert skew into spurs, not cancel it.

## Checkpoint

M = 4 at 2.5 GS/s: f_s,eff? Skew error for 50 fs, 2 GHz, A = 0.5 V?

## Frontier

Wireline receivers interleave dozens of slices with continuous skew calibration.
