---
id: foundations.current-mirror-matching
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Current Mirror and Mismatch
title_zh: Current Mirror 与 Mismatch
prereqs: []
symbols:
  - symbol: I_ref
    meaning: Reference bias current
    unit: A
  - symbol: I_out
    meaning: Mirrored output current
    unit: A
  - symbol: delta_V_TH
    meaning: Threshold mismatch
    unit: V
claims:
  - text: Drain-voltage differences and threshold/geometry variation make mirrored current deviate from the scaled reference.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A current mirror photocopies current: a diode-connected device sets gate voltage, a twin copies it elsewhere. Tiny manufacturing differences and unequal drain voltages make the copy slightly off.

## Model

Nominal I_out = m*I_ref for size ratio m. Fractional error ≈ -(g_m/I)*delta_V_TH + lambda*(V_DS2 - V_DS1), with g_m/I = 2/V_OV in saturation.

## Worked example

m=1, I_ref=100 uA, V_OV=0.2 V (g_m/I=10 /V), lambda=0.04 /V, V_DS1=0.8 V, V_DS2=1.3 V, delta_V_TH=5 mV. Error ≈ -10*0.005 + 0.04*0.5 = -0.03, so I_out ≈ 97 uA.

## Misconceptions

Assuming identical schematic sizes guarantee equal currents; ignoring V_DS mismatch acting through channel-length modulation.

## Checkpoint

m=1, I_ref=200 uA, V_OV=0.4 V, lambda=0.02 /V, V_DS1=0.7 V, V_DS2=1.2 V, delta_V_TH=-4 mV. Percent change in I_out? (Answer: +3%.)

## Where it bites

Charge-pump up/down mirrors must match, or phase error becomes steady control ripple — reference spurs on the output spectrum.
