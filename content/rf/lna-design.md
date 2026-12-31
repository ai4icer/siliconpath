---
id: rf.lna-design
domain: rf
stage: 10
title_en: "Low-Noise Amplifiers and Inductive Source Degeneration"
title_zh: LNA 设计与源极电感 Degeneration
prereqs:
  - id: rf.noise-figure-friis
    type: hard
  - id: rf.passive-rlc-onchip
    type: hard
  - id: analog.single-stage-amplifiers
    type: soft
symbols:
  - symbol: L_s
    meaning: "Source degeneration inductance"
    unit: "H"
  - symbol: L_g
    meaning: "Gate matching inductance"
    unit: "H"
  - symbol: Z_in
    meaning: "Input impedance"
    unit: "Ohm"
claims:
  - text: "An inductively degenerated common-source LNA creates a real resistive input impedance (g_m * L_s / C_gs) without adding a noisy physical resistor."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "Simultaneous noise and power matching requires choosing L_s for Re(Z_in) = R_S and L_g to resonate C_gs at the operating frequency."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

If you just slap a physical `50 Ohm` resistor across the input of a MOSFET to match the antenna, you instantly add a screaming noise source right at the front door (`NF >= 3 dB` before the transistor even starts!). Inductive source degeneration performs a neat impedance alchemy trick: a tiny lossless inductor under the source reflects a **noiseless virtual `50 Ohm`** back into the gate.

## Model

Neglecting `C_gd` (suppressed by a cascode transistor above the input device), looking into the gate of a CS transistor with source inductor `L_s` and gate inductor `L_g` yields:

`Z_in(s) = s*(L_g + L_s) + 1/(s*C_gs) + (g_m / C_gs) * L_s`

At resonance `omega_0 = 1 / sqrt((L_g + L_s) * C_gs)`, the reactive terms cancel completely, leaving a pure noiseless real resistance `Re(Z_in) = (g_m / C_gs) * L_s = omega_T * L_s`. Meanwhile the input tank passively boosts the gate-source signal voltage by `Q_in = 1 / (omega_0 * C_gs * 2 * R_S)`, suppressing channel thermal noise referred back to the input (`F_min` typically `1–2.5 dB` at low GHz).

## Worked example

Design a `5.0 GHz` inductively degenerated cascode LNA (`R_S = 50 Ohm`, simplified lossless model, `omega_0 = 3.142e10 rad/s`). Suppose the input NMOS is biased with `g_m = 25.0 mS` and `C_gs = 200 fF` (intrinsic `f_T = g_m / (2*pi*C_gs) = 19.9 GHz`).

1. Set real part: `L_s = R_S * C_gs / g_m = 50 * 200e-15 / 0.025 = 0.40 nH`.
2. Resonate at `5.0 GHz`: `L_g + L_s = 1 / (omega_0^2 * C_gs) = 5.07 nH` → **`L_g = 4.67 nH`**.

In real silicon, bond-wire inductance often supplies part or all of `L_s`, while finite `Q` of `L_g` and gate resistance add directly to noise figure.

## Misconceptions

- Skipping the cascode transistor to save headroom without checking `C_gd`. Without cascode isolation, Miller feedback through `C_gd` shifts `Z_in`, hurts reverse isolation (`S_12`), and risks input oscillation!
- Assuming the `g_m L_s / C_gs` resistance dissipates thermal noise like a resistor. It does not — it transfers reactive power into the transistor channel, though the transistor itself still generates channel noise `4 kT gamma g_m`.

## Checkpoint

In a `50 Ohm` inductively degenerated LNA, if `g_m = 20 mS` and `C_gs = 160 fF`, what source inductance `L_s` is needed to hit `Re(Z_in) = 50 Ohm`? (Answer: `L_s = 50 * 160e-15 / 0.020 = 0.40 nH`.)

## Frontier

Noise-canceling common-gate/common-source hybrids and transformer-feedback LNAs achieve wideband sub-2 dB NF across multi-GHz bandwidths with reduced inductor area and improved reverse isolation.
