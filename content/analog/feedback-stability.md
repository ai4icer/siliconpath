---
id: analog.feedback-stability
domain: analog
stage: 50
title_en: Negative Feedback, Compensation, and Stability
title_zh: 负反馈、Phase Margin 与稳定性
prereqs:
  - id: analog.single-stage-amplifiers
    type: hard
symbols:
  - symbol: T(s)
    meaning: Loop gain transfer function
    unit: dimensionless
  - symbol: PM
    meaning: Phase margin at unity-gain crossover
    unit: deg
  - symbol: C_c
    meaning: Miller compensation capacitor
    unit: F
claims:
  - text: A feedback loop achieves robust gain desensitization and distortion reduction when loop gain |T| >> 1, provided phase margin stays well above 45-60 degrees at unity-gain crossover.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
  - text: Miller compensation splits the dominant and non-dominant poles via C_c multiplication while introducing a right-half-plane zero that can be cancelled with a series nulling resistor R_z ≈ 1/g_m2.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

An open-loop amplifier is wild: its gain drifts with temperature, process, and swing. Negative feedback wraps a precision ratio network (`beta`) around a huge open-loop gain (`A`): as long as `A*beta >> 1`, closed-loop gain locks to `1/beta` regardless of transistor drift. The catch? Each amplifier stage adds phase lag; if phase hits `-180 deg` while `|T(j*omega)| >= 1`, negative feedback flips into positive feedback — and your amplifier turns into an oscillator.

## Model

Closed-loop gain with loop gain `T(s) = A(s)*beta`:
`A_cl(s) = A(s) / (1 + T(s)) ≈ 1/beta` (when `|T| >> 1`).
- **Phase Margin**: `PM = 180 deg + angle(T(j*omega_u))`, where `|T(j*omega_u)| = 1`. Rule of thumb: `PM >= 60 deg` gives crisp settling with minimal overshoot (~`8–9%` in a 2nd-order loop).
- **Miller compensation** between stage 1 output (`R_1`) and stage 2 output (`R_2, C_L`, transconductance `g_m2`):
  - Dominant pole drops to `f_p1 ≈ 1 / (2*pi * g_m2 * R_2 * C_c * R_1)`.
  - Unity-gain bandwidth `UGBW ≈ g_m1 / (2*pi * C_c)`.
  - Non-dominant pole moves up to `f_p2 ≈ g_m2 / (2*pi * C_L)`.
  - Unwanted RHP zero appears at `f_z = +g_m2 / (2*pi * C_c)`; adding series nulling resistor `R_z = 1/g_m2` pushes the zero to infinity (or `R_z > 1/g_m2` moves it into the LHP to boost PM!).

## Worked example

Design Miller compensation for a two-stage OTA (`g_m1 = 1.0 mS`, `C_c = 2.0 pF`, `C_L = 10.0 pF`, unity-gain feedback `beta = 1`):
- `UGBW ≈ g_m1 / (2*pi * C_c) = 1e-3 / (2*pi * 2e-12) = 79.6 MHz`.
- For `PM >= 60 deg` (ignoring the RHP zero after cancellation), place `f_p2 >= 2.2 * UGBW` → `g_m2 >= 2.2 * g_m1 * (C_L / C_c) = 2.2 * 1.0 mS * 5 = 11.0 mS`.
- Without `R_z`, the RHP zero sits at `f_z = g_m2 / (2*pi*C_c) = 875 MHz` (adds `-5.2 deg` lag at `79.6 MHz`); inserting `R_z = 1/g_m2 = 90.9 Ohm` cancels it cleanly.

## Misconceptions

- Measuring stability on a closed-loop AC plot instead of breaking the loop (via `iprobe`/Middlebrook STB) to inspect loop gain `T(s)`.
- Thinking `45 deg` phase margin is plenty for precision step settling. `45 deg` produces noticeable ringing and ~`23%` overshoot; settling-critical ADC drivers and LDOs target `>= 60 deg` across all PVT corners.

## Checkpoint

In a Miller-compensated two-stage op-amp with `C_c = 2 pF`, `C_L = 10 pF`, and `g_m2 = 11.0 mS`, what value of series nulling resistor `R_z` cancels the right-half-plane zero to infinity? (Answer: `R_z = 1 / g_m2 = 1 / 11 mS = 90.9 Ohm`.)

## Frontier

Multi-stage low-voltage amplifiers (`< 0.9 V`) cannot rely on cascodes for gain, so designers use nested Miller (NMC), reversed nested Miller, or Ahuja cascode compensation to push `f_p2` higher per milliwatt and keep wide-bandwidth loops stable across `10x` load capacitance swings.
