---
id: analog.current-mirrors
domain: analog
stage: 10
title_en: Current Mirrors and Biasing Networks
title_zh: Current Mirror 与偏置网络
prereqs:
  - id: analog.mos-physics-biasing
    type: hard
symbols:
  - symbol: I_REF
    meaning: Reference input current
    unit: A
  - symbol: I_OUT
    meaning: Mirrored output current
    unit: A
  - symbol: A_VT
    meaning: Pelgrom threshold mismatch coefficient
    unit: V*um
claims:
  - text: A basic MOS current mirror suffers systematic gain error proportional to lambda*(V_DS2 - V_DS1) due to channel-length modulation.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
  - text: Random threshold mismatch scales inversely with the square root of gate area sigma(V_th) = A_VT / sqrt(W*L).
    evidence_refs: ["paper:pelgrom-1989-matching"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Analog chips rarely put a separate resistor on every transistor to set its bias current. Instead, one master reference current `I_REF` flows into a diode-connected transistor (`M1`), generating just the right `V_GS` voltage; sharing that `V_GS` with identically structured transistors (`M2, M3, ...`) copies — and scales by `W` ratio — that current cleanly across the chip.

## Model

For matched `L` and identical `V_GS`, the output-to-reference ratio in the long-channel model is:
`I_OUT / I_REF = [(W/L)_2 / (W/L)_1] * (1 + lambda*V_DS2) / (1 + lambda*V_DS1)`.
Two errors dominate:
1. **Systematic CLM error**: when `V_DS2 != V_DS1`, finite `r_o` pulls `I_OUT` away from the target ratio. Stacking a cascode device shields `M2`'s drain so `V_DS2 ≈ V_DS1` and raises `R_out` to `~g_m*r_o^2`.
2. **Random Pelgrom mismatch**: `sigma(V_th) = A_VT / sqrt(W*L)` maps to current mismatch `sigma(dI/I) ≈ (g_m/I_D) * sigma(V_th)`.

A **wide-swing (Sooch/low-voltage) cascode mirror** biases the cascode gate at `V_b ≈ V_th + 2*V_ov` so the minimum output compliance drops to just `2*V_ov` instead of `V_th + 2*V_ov`.

## Worked example

Using our reference process (`VDD = 1.2 V`, `Vth = 0.40 V`, `I_REF = 200 uA`, `V_ov = 0.20 V`, `W = 12.5 um`, `L = 0.25 um`, `lambda = 0.10 V^-1`):
- **Simple mirror** (`V_DS1 = V_GS = 0.60 V`, `V_DS2 = 1.00 V`): ratio error `(1 + 0.1*1.0)/(1 + 0.1*0.6) - 1 = +3.77%` (`+7.5 uA`).
- **Cascode mirror** (`R_out = 5.10 MOhm`): the same `0.40 V` drain step causes only `0.40 / (5.10 MOhm * 200 uA) = +0.039%` error — nearly `100x` better!
- **Random mismatch** (illustrative `A_VT = 4 mV*um`): `WL = 12.5 * 0.25 = 3.125 um^2` → `sigma(V_th) = 4 / sqrt(3.125) = 2.26 mV`. Since `g_m/I_D = 2/V_ov = 10 V^-1`, `sigma(dI/I) = 10 * 2.26 mV = 2.26%`.

## Misconceptions

- Scaling a `1:8` mirror by changing `W` to `8x` of a single big transistor instead of placing 8 identical unit fingers/cells. Non-unit scaling breaks edge-effect, STI/WPE, and etch symmetry.
- Assuming high `g_m/I_D` is always better for current mirrors. Current mirrors actually prefer **smaller `g_m/I_D` (larger `V_ov`)** and longer `L` so `sigma(dI/I) = (g_m/I_D)*sigma(V_th)` stays tiny!

## Checkpoint

In a basic `1:1` current mirror where `V_DS1 = 0.60 V` and `V_DS2 = 1.00 V`, name one circuit fix that cuts the `3.77%` systematic error by roughly `100x`, and one sizing fix that cuts random Pelgrom mismatch in half. (Answer: Add a cascode shield transistor to hold `V_DS2 ≈ V_DS1` and raise `R_out` to `~g_m*r_o^2`; quadruple the gate area `W*L` to halve `sigma(V_th)`.)

## Frontier

In sub-28 nm nodes, shallow-trench isolation (STI) stress and well proximity effects (WPE) rival pure Pelgrom area scaling. Production bias networks pair unit-array common-centroid layout, dummy perimeters, regulated cascodes, and constant-`g_m` self-biasing with digital trim.
