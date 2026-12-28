---
id: foundations.charge-current-voltage-energy
domain: foundations
kind: micro
stage: 0
minutes: 4
title_en: Charge, Current, Voltage, Energy
title_zh: 电荷·电流·电压·能量
prereqs: []
symbols:
  - symbol: Q
    meaning: Electric charge
    unit: C
  - symbol: I
    meaning: Current
    unit: A
  - symbol: V
    meaning: Voltage
    unit: V
claims:
  - text: Constant current I charging capacitance C for time t changes voltage by dV = I*t/C.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Charge is water, a capacitor is a bucket. Current is flow rate into the bucket; voltage is the water level.

## Model

dQ = I*dt and V = Q/C, so constant current gives dV = I*t/C. Stored energy E = 0.5*C*V^2.

## Worked example

10 uA into 1 pF for 1 ns: dV = (10e-6 * 1e-9) / 1e-12 = 10 mV.

## Misconceptions

Steady current does not mean steady capacitor voltage — on an ideal capacitor it means voltage ramps steadily.

## Checkpoint

20 uA charges 1 pF for 2 ns. dV? (Answer: 40 mV.)

## Where it bites

In a charge-pump PLL, tiny current mismatch over one reference period shifts loop-filter voltage and nudges oscillator frequency — the seed of reference spurs.
