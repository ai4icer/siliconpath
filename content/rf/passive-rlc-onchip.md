---
id: rf.passive-rlc-onchip
domain: rf
stage: 10
title_en: "On-Chip Spiral Inductors, Transformers, and Q"
title_zh: 片上 Spiral Inductor、Transformer 与 Q 值
prereqs:
  - id: rf.impedance-matching-smith
    type: hard
symbols:
  - symbol: Q_L
    meaning: "Inductor quality factor"
    unit: "dimensionless"
  - symbol: R_p
    meaning: "Equivalent parallel tank resistance"
    unit: "Ohm"
  - symbol: f_SR
    meaning: "Self-resonant frequency"
    unit: "Hz"
claims:
  - text: "On-chip spiral inductor Q is limited by metal ohmic/skin resistance at low frequencies and substrate eddy/capacitive losses approaching self-resonance."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "Converting series loss R_s to parallel tank resistance gives R_p = R_s*(1 + Q_L^2), directly governing resonator gain and VCO phase noise."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

A thick copper coil floating in air stores magnetic energy nearly losslessly (`Q > 100`). Shrink that coil down into a planar aluminum/copper spiral sitting micrometers above a conductive silicon wafer, and suddenly thin metal traces bleed heat while magnetic fields stir up swirling eddy currents in the substrate — keeping on-chip `Q` typically around `8–20`.

## Model

At angular frequency `omega_0`, a practical inductor with inductance `L` and series resistance `R_s` has quality factor `Q_L = omega_0 * L / R_s` and transforms into a parallel equivalent:

- `R_p = R_s * (1 + Q_L^2) ≈ Q_L * omega_0 * L` (for `Q_L >= 5`)
- `L_p = L * (1 + 1/Q_L^2) ≈ L`

Parasitic inter-winding and oxide-to-substrate capacitance `C_p` sets the **self-resonant frequency** `f_SR = 1 / (2*pi*sqrt(L * C_p))`. Beyond `f_SR`, the coil stops acting like an inductor and turns capacitive! On-chip center-tapped transformers (`k` coupling `0.6–0.8`) combine differential balun conversion, DC biasing, and impedance scaling in one footprint.

## Worked example

Consider an on-chip spiral inductor `L = 2.0 nH` with total effective series loss `R_s = 3.0 Ohm` at `f_0 = 2.4 GHz` (EM-model estimate, `omega_0 = 1.508e10 rad/s`). Inductive reactance is `omega_0 L = 30.16 Ohm`, giving **`Q_L = 30.16 / 3.0 = 10.05`**. Its equivalent parallel tank resistance is **`R_p = 3.0 * (1 + 10.05^2) ≈ 306 Ohm`**. With parasitic capacitance `C_p = 125 fF`, self-resonance falls at **`f_SR = 1 / (2*pi*sqrt(2.0e-9 * 125e-15)) = 10.07 GHz`**, comfortably above `2.4 GHz`.

## Misconceptions

- Making metal turns extra wide to shrink DC resistance forever. At GHz frequencies, skin effect restricts current to the surface while wider turns increase `C_p` and substrate coupling, lowering both `f_SR` and peak `Q`.
- Placing unrelated signal lines underneath an unshielded spiral. Magnetic fields couple strongly across millimeters of silicon; keep wide keep-out rings and patterned ground shields where appropriate.

## Checkpoint

An inductor has `L = 1.0 nH` and `R_s = 2.0 Ohm` at `f_0 = 5.0 GHz`. Estimate `Q_L` and `R_p`. (Answer: `omega_0 L = 2*pi*5e9*1e-9 = 31.42 Ohm`, `Q_L ≈ 15.7`, `R_p = 2*(1 + 15.7^2) ≈ 495 Ohm`.)

## Frontier

Multi-metal stacked coils, patterned ground shields, and EM-extracted coupled inductors enable compact transformer-based matching networks and ultra-low-phase-noise millimeter-wave VCO tanks.
