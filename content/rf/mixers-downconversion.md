---
id: rf.mixers-downconversion
domain: rf
stage: 50
title_en: "Mixers, Image Problem, and LO Drive"
title_zh: Mixer、Image 抑制与 LO 驱动
prereqs:
  - id: rf.lna-design
    type: hard
  - id: rf.linearity-hd-iip3
    type: hard
  - id: analog.differential-pairs
    type: soft
symbols:
  - symbol: A_c
    meaning: "Voltage conversion gain"
    unit: "dB"
  - symbol: f_IM
    meaning: "Image frequency"
    unit: "Hz"
  - symbol: f_IF
    meaning: "Intermediate frequency"
    unit: "Hz"
claims:
  - text: "An ideal square-wave switching mixer produces a fundamental conversion factor of 2/pi (-3.92 dB passive voltage gain, or (2/pi)*g_m*R_L for an active Gilbert cell)."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "Any real downconversion to nonzero IF aliases the symmetric image frequency onto the same IF unless rejected beforehand."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Flipping the polarity of an incoming radio wave back and forth at the LO rhythm acts like multiplying it by a `±1` square wave. Every frequency `f_RF` slides down to `|f_RF - f_LO|` — which makes baseband filtering easy, *except* that an unwanted mirror station sitting equally far on the opposite side of `f_LO` slides down onto the exact same spot!

## Model

Multiplying a sinusoid by an ideal symmetric square wave `s(t)` (fundamental amplitude `4/pi` times `cos(omega_LO t)`) splits half the energy to the sum and half to the difference, giving a **conversion amplitude factor of `2/pi ≈ 0.637`**.

- **Passive voltage-switching mixer**: conversion gain `A_c = 2/pi` (**`-3.92 dB`**), very high linearity (`IIP3`) and near-zero flicker noise (no DC bias current).
- **Active double-balanced Gilbert cell**: input transconductor `g_m`, switching quad, load `R_L` → conversion gain `A_c = (2/pi) * g_m * R_L`.
- **Image frequency** for low-side injection (`f_LO = f_RF - f_IF`): `f_IM = f_LO - f_IF = f_RF - 2 * f_IF` (high-side injection flips the sign: `f_IM = f_RF + 2 * f_IF`).

Abrupt LO switching edges minimize the duration when both differential switches are simultaneously on, slashing both noise injection and flicker-noise upconversion/downconversion.

## Worked example

Compare an active Gilbert mixer (`g_m = 10.0 mS`, `R_L = 500 Ohm`) with an ideal passive mixer (hard square-wave LO switching model):

- Active Gilbert voltage conversion gain: `A_c = (2/pi) * 0.010 * 500 = 3.18` → **`+10.06 dB`**.
- Ideal passive voltage mixer: `A_c = 2/pi = 0.637` → **`-3.92 dB`**.

With desired signal `f_RF = 2.45 GHz` and low-side `f_LO = 2.40 GHz`, the intermediate frequency is `f_IF = 50 MHz`, and the unwanted image sits at **`f_IM = 2.40 - 0.05 = 2.35 GHz`**.

## Misconceptions

- Assuming a single-balanced or double-balanced mixer eliminates the image frequency. Balancing suppresses LO/RF port feedthrough — it does **not** distinguish `f_LO + f_IF` from `f_LO - f_IF`! Only pre-filtering or I/Q complex image rejection handles the image.
- Driving mixer switches with tiny sinusoidal LO swing to save clock power. Slow zero-crossings leave both switches partially conducting, worsening conversion loss, noise figure, and `IIP3`.

## Checkpoint

A heterodyne receiver tunes to `f_RF = 5.20 GHz` with high-side LO injection `f_LO = 5.50 GHz`. What are `f_IF` and the image frequency `f_IM`? (Answer: `f_IF = 300 MHz`, `f_IM = 5.50 + 0.30 = 5.80 GHz`.)

## Frontier

N-path current-mode passive mixers (`25%` duty-cycle non-overlapping clocks) drive modern cellular receivers by reflecting sharp high-`Q` baseband filtering impedances straight back to the RF port.
