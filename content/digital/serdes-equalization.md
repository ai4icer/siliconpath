---
id: digital.serdes-equalization
domain: digital
stage: 50
title_en: "SerDes Equalization: TX FFE, RX CTLE, and DFE"
title_zh: "SerDes 均衡：TX FFE、RX CTLE 与判决反馈均衡（DFE）"
prereqs:
  - id: digital.high-speed-io-channels
    type: hard
  - id: analog.feedback-stability
    type: soft
  - id: adc.high-speed-gsps
    type: soft
symbols:
  - symbol: c_k
    meaning: "TX FFE tap coefficients"
    unit: "dimensionless"
  - symbol: A_pk
    meaning: "RX CTLE peaking boost"
    unit: "dB"
  - symbol: d_1
    meaning: "First post-cursor DFE tap weight"
    unit: "V"
claims:
  - text: "Linear equalizers (TX FFE and RX CTLE) flatten channel frequency loss at the cost of attenuating DC swing (FFE) or amplifying high-frequency noise and crosstalk (CTLE)."
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
  - text: "Decision-feedback equalization (DFE) subtracts known past-decision post-cursor ISI without amplifying noise, subject to a strict single-UI timing loop."
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: draft
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

When a channel muffles treble frequencies, you have three clever ways to restore crisp speech:
1. **TX FFE (De-emphasis)**: deliberately turn *down* steady booming lows at the transmitter so fast transitions stand out sharply.
2. **RX CTLE**: add a treble-boost filter at the receiver — great for opening the eye, *except* it boosts hiss and crosstalk too!
3. **RX DFE**: once you decide the previous bit was a `1`, **subtract its exact echo (`d_1`)** from the current bit — zero noise amplification, just a blistering race to finish the subtraction within `1 UI`!

## Model

- **Peak-constrained TX FFE** (`sum |c_k| = 1.0` due to supply swing limit):
  De-emphasis ratio in dB for 3-tap FIR (`c_-1, c_0, c_1`):
  `DE = 20 * log10((|c_0| + |c_-1| + |c_1|) / (|c_0| - |c_-1| - |c_1|))` (when `c_-1, c_1 <= 0, c_0 > 0`).
- **RX CTLE**: zero-pole transfer `H(s) = A_dc * (1 + s/omega_z) / ((1 + s/omega_p1)(1 + s/omega_p2))`, providing high-frequency peaking `A_pk ≈ 20*log10(omega_p1 / omega_z)` (ideal 1-zero/2-pole approx near Nyquist).
- **1-tap DFE**: `y_eq[n] = y[n] - d_1 * b_hat[n-1]`, cancelling post-cursor `h_1` cleanly **without boosting noise or crosstalk**. Critical timing constraint: **`t_cq + t_sum + t_setup <= 1 UI`** (bypassed at extreme speeds via speculative / loop-unrolled DFE).

## Worked example

Design a cooperative equalization budget (model estimate, `25 Gb/s → 1 UI = 40.0 ps`):

- **3-tap TX FFE**: `c_-1 = -0.10`, `c_0 = +0.75`, `c_1 = -0.15` (`sum |c_k| = 1.00`). Steady DC run amplitude drops to `0.75 - 0.10 - 0.15 = 0.50`, giving **`DE = 20*log10(1.00 / 0.50) = 6.02 dB`** de-emphasis!
- **RX CTLE**: provides `+7.5 dB` peaking near `12.5 GHz` to lift the attenuated transition edges.
- **1-tap DFE**: subtracts residual `d_1 = 65 mV` post-cursor ISI **with zero noise gain**, finishing feedback summation inside `< 40 ps` (`1 UI`).

## Misconceptions

- Cranking RX CTLE peaking to `+20 dB` instead of using DFE. Heavy CTLE amplifies input-referred receiver thermal noise and high-frequency crosstalk (NEXT/FEXT) right alongside the signal!
- Assuming DFE can cancel *pre-cursor* ISI (`h_-1`). Because DFE depends only on *past* bit decisions, it can only cancel **post-cursor** terms (`h_1, h_2, ...`) — pre-cursors require TX FFE or linear RX equalization.

## Checkpoint

For a peak-constrained 2-tap TX FFE with `c_0 = +0.80` and `c_1 = -0.20` (`sum |c_k| = 1.0`), what is its de-emphasis ratio in `dB`? (Answer: `20*log10(1.0 / (0.80 - 0.20)) = 20*log10(1.667) ≈ 4.44 dB`.)

## Frontier

Modern `56–224 Gb/s` PAM-4 receivers combine compact analog CTLE fronts with time-interleaved SAR ADCs and multi-tap digital FFE/DFE/MLSD engines running in deep-submicron CMOS.
