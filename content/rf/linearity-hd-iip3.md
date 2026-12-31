---
id: rf.linearity-hd-iip3
domain: rf
stage: 10
title_en: "Nonlinearity, P1dB, and IIP3"
title_zh: 非线性、P1dB 与 IIP3
prereqs:
  - id: rf.impedance-matching-smith
    type: hard
  - id: analog.single-stage-amplifiers
    type: soft
symbols:
  - symbol: P_1dB
    meaning: "Input 1-dB compression point"
    unit: "dBm"
  - symbol: IIP3
    meaning: "Input third-order intercept point"
    unit: "dBm"
  - symbol: SFDR
    meaning: "Spurious-free dynamic range"
    unit: "dB"
claims:
  - text: "For a weakly nonlinear cubic memoryless system, third-order intermodulation products grow at 3 dB per dB of input power and IIP3 lies approximately 9.6 dB above P_1dB."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "Spurious-free dynamic range links noise floor (MDS) and third-order linearity via SFDR = (2/3)*(IIP3 - MDS)."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Push a loudspeaker gently and the music sounds clean; crank it up and the peaks flatten while eerie sum-and-difference ghost tones appear between chords. In a narrowband RF receiver, harmonics (`2f_1, 3f_1`) fall far outside the channel filter and vanish — **two-tone third-order intermodulation (`2f_1 - f_2`, `2f_2 - f_1`) lands right inside your desired band** and masquerades as a real signal.

## Model

A memoryless weakly nonlinear stage follows `y(t) = a_1 x(t) + a_2 x^2(t) + a_3 x^3(t)` (with compressive `a_3 < 0` in most amplifiers). For two equal tones at `f_1, f_2` with input power `P_in` (per tone, `dBm`):

- Fundamental output grows `1:1` (`+1 dB/dB`).
- Third-order intermodulation (`IM3`) grows `3:1` (`+3 dB/dB`), so relative distortion `Delta P = P_fund - P_IM3` shrinks by `2 dB` per `1 dB` rise in `P_in`.
- `IIP3 = P_in + Delta P / 2` (in `dBm`), and `OIP3 = IIP3 + G`.
- Cubic model relationship: `IIP3 - P_1dB = 9.6 dB` (`A_IIP3 = sqrt(4/3 * |a_1/a_3|)` vs `A_1dB = sqrt(0.145 * |a_1/a_3|)`, ratio `10*log10((4/3)/0.145) = 9.64 dB`).
- **SFDR** (where IM3 equals the noise floor `MDS`): `SFDR = (2/3) * (IIP3 - MDS)`.

## Worked example

In a two-tone test (`50 Ohm` system, model cubic behavior), applying `P_in = -25.0 dBm/tone` yields output fundamentals `54.0 dB` above the `IM3` spurs (`Delta P = 54.0 dBc`). Then **`IIP3 = -25.0 + 54.0/2 = +2.0 dBm`**, and the expected input compression point is **`P_1dB ≈ +2.0 - 9.6 = -7.6 dBm`**. If the channel noise floor is `MDS = -100.0 dBm`, the spurious-free dynamic range is **`SFDR = (2/3)*(2.0 - (-100.0)) = 68.0 dB`**.

## Misconceptions

- Expecting to actually measure `IIP3` by injecting `+2 dBm` into a real amplifier. `IIP3` is an **extrapolated small-signal intercept**; real amplifiers compress and clip well before reaching it!
- Believing differential circuits eliminate `IM3`. Differential symmetry cancels *even-order* terms (`a_2`, `HD2`, `IM2`), while **odd-order `a_3` (`IM3`, `P_1dB`) passes right through**.

## Checkpoint

If raising both input tones by `+3 dB` keeps an RF amplifier well below compression, by how many `dB` does the `IM3` output power rise, and by how many `dB` does the relative margin `P_fund - P_IM3` shrink? (Answer: `IM3` rises by `+9 dB`; relative margin shrinks by `9 - 3 = 6 dB`.)

## Frontier

Volterra-series modeling and derivative-superposition / digital pre-distortion (DPD) linearize scaled CMOS LNAs, passive mixers, and wideband PAs where memory effects bend simple cubic `9.6 dB` rules.
