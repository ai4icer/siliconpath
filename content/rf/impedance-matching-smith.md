---
id: rf.impedance-matching-smith
domain: rf
stage: 1
title_en: "Impedance Matching, S-Parameters, and the Smith Chart"
title_zh: 阻抗匹配、S 参数与 Smith Chart
prereqs:
  - id: rf.landscape
    type: soft
  - id: analog.single-stage-amplifiers
    type: soft
symbols:
  - symbol: Gamma
    meaning: "Voltage reflection coefficient"
    unit: "dimensionless"
  - symbol: S_11
    meaning: "Input return loss / reflection"
    unit: "dB"
  - symbol: Q_m
    meaning: "Matching network quality factor"
    unit: "dimensionless"
claims:
  - text: "Maximum power transfer and zero reflection occur when load impedance equals the complex conjugate of source impedance (Z_L = Z_S*)."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "L-section reactive networks transform real resistances by Q_m = sqrt(R_high / R_low - 1) over a finite bandwidth around f_0."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Shouting across a canyon into a closed rock wall bounces most of your voice straight back as an echo. On a high-frequency line or antenna interface, an impedance mismatch bounces incident signal power back toward the source instead of delivering it into the amplifier. Reactive matching networks act like acoustic horns, smoothly transforming one impedance into another with minimal resistive loss.

## Model

Relative to reference impedance `Z_0` (commonly `50 Ohm`), the reflection coefficient is `Gamma = (Z_in - Z_0) / (Z_in + Z_0)` and return loss is `|S_11|_dB = 20*log10(|Gamma|)`. The Smith chart maps the entire right-half complex impedance plane (`Re(Z) >= 0`) inside the unit circle `|Gamma| <= 1`: series inductors/capacitors slide along constant-resistance circles, while shunt elements slide along constant-conductance circles.

For transforming a higher resistance `R_high` down to `R_low` at `omega_0` using a lossless L-match:

- `Q_m = sqrt(R_high / R_low - 1)`
- Series reactance (next to `R_low`): `|X_s| = Q_m * R_low`
- Shunt reactance (across `R_high`): `|X_p| = R_high / Q_m`

where `X_s` and `X_p` have opposite signs (one inductive, one capacitive).

## Worked example

Match `R_L = 250 Ohm` to `R_S = 50 Ohm` at `f_0 = 2.4 GHz` (lossless ideal elements, `omega_0 = 1.508e10 rad/s`). First `Q_m = sqrt(250/50 - 1) = 2.0`. Choosing a low-pass L-match puts series inductor `X_s = 2.0 * 50 = 100 Ohm` (`L = 100 / omega_0 = 6.63 nH`) and shunt capacitor `X_p = 250 / 2.0 = 125 Ohm` (`C = 1 / (omega_0 * 125) = 530.5 fF`). By contrast, an unmatched `Z_in = 75 Ohm` load on `50 Ohm` gives `Gamma = 25 / 125 = 0.20`, i.e. `|S_11| = -14.0 dB` (4% reflected power).

## Misconceptions

- Believing `|S_11| < -10 dB` means a lossless match throws away power. `|S_11| = -10 dB` corresponds to `|Gamma|^2 = 10%` reflected power — meaning `90%` (`-0.46 dB`) still enters the port; resistive insertion loss inside finite-`Q` inductors is often worse!
- Ignoring bandwidth tradeoff: higher impedance transformation ratio gives larger `Q_m`, which narrows the matched fractional bandwidth (`~1/Q_m`) and amplifies inductor loss sensitivity.

## Checkpoint

An antenna presents `Z_in = 75 Ohm` to a `50 Ohm` feedline. What is the reflection coefficient `Gamma` and return loss `|S_11|` in `dB`? (Answer: `Gamma = (75-50)/(75+50) = 0.20`, `|S_11| = 20*log10(0.20) = -14.0 dB`.)

## Frontier

Broadband multi-section transformer baluns and reconfigurable switched-capacitor matching networks support multi-band 5G/Wi-Fi front ends and load-modulated power amplifiers across octaves of spectrum.
