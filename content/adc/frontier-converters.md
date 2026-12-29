---
id: adc.frontier-converters
domain: adc
stage: 100
title_en: Frontier Data Converters
title_zh: "前沿 ADC：FoM 边界与 VCO-Based ADC"
prereqs:
  - id: adc.high-speed-gsps
    type: hard
  - id: adc.hybrid-architectures
    type: hard
symbols:
  - symbol: FoM_S
    meaning: Schreier figure of merit
    unit: dB
  - symbol: BW
    meaning: Signal bandwidth
    unit: Hz
  - symbol: P
    meaning: Power
    unit: W
claims:
  - text: Schreier FoM = SNDR + 10*log10(BW/P) suits thermal-noise-limited converters.
    evidence_refs: ["book:murmann-data-converters"]
  - text: Digital calibration corrects what analog matching cannot in scaled CMOS.
    evidence_refs: ["book:murmann-data-converters"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

The frontier is a boundary on the speed-resolution plot, pushed outward each generation by combining everything in this domain: interleaving, shaping, low-voltage design, digital calibration.

## Model

Schreier FoM_S = SNDR + 10*log10(BW/P) rewards thermal-noise-limited designs and does not penalize resolution; Walden FoM suits Nyquist-rate speed. State which metric, at what f_in, amplitude and temperature — FoM without conditions is marketing.

## Worked example

SNDR 70 dB, BW 100 MHz, P 1 mW: FoM_S = 70 + 10*log10(1e11) = 180 dB. Double the power at same performance: 177 dB.

## Misconceptions

Record FoM does not mean practical: input range, latency, area and robustness decide. Compare within one metric family.

## Checkpoint

A: SNDR 65 dB, BW 10 MHz, P 100 uW. B: SNDR 65 dB, BW 1 MHz, P 5 uW. Schreier FoMs?

## Frontier

Time-domain quantization and digitally intensive calibration push toward 5 fJ/step and 190+ dB Schreier.
