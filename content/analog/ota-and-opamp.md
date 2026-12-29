---
id: analog.ota-and-opamp
domain: analog
stage: 50
title_en: Operational Transconductance Amplifiers and Two-Stage Op-Amps
title_zh: OTA 与两级 Miller Op-Amp
prereqs:
  - id: analog.differential-pairs
    type: hard
  - id: analog.feedback-stability
    type: hard
symbols:
  - symbol: UGBW
    meaning: Unity-gain bandwidth
    unit: Hz
  - symbol: SR
    meaning: Slew rate
    unit: V/s
  - symbol: G_m
    meaning: Overall transconductance
    unit: S
claims:
  - text: Single-stage OTAs (5-T, telescopic, folded cascode) achieve dominant-pole compensation directly at the output load capacitor C_L, yielding high speed per mW.
    evidence_refs: ["book:allen-holberg-cmos-analog-circuit-design"]
  - text: Two-stage Miller op-amps decouple DC gain and output swing by pairing a high-gain differential input stage with a rail-to-rail common-source output stage.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

An **OTA** is strictly a voltage-controlled current source (`i_out = G_m * v_in`) with high output impedance — great for driving on-chip capacitors inside switched-capacitor filters and PLLs. A classic **op-amp** adds a large-swing second stage (or low-impedance buffer) to achieve both very high DC gain (`70–100 dB`) and rail-to-rail output swing, making it the Swiss-army knife of analog IC design.

## Model

- **5-T OTA**: `A_0 = g_m1 * (r_on || r_op)` (~`30–40 dB`), `UGBW = g_m1 / (2*pi*C_L)`, `SR = I_SS / C_L`.
- **Folded-Cascode OTA**: boosts `A_0` to `~60–75 dB` while allowing input common-mode to touch one rail (good for `1.2 V` supplies), still single dominant pole at `C_L`.
- **Two-Stage Miller Op-Amp**:
  - `A_0 = [g_m1*(r_o1||r_o3)] * [g_m6*(r_o6||r_o7)]` (product of two stages, easily `> 70 dB`).
  - `UGBW ≈ g_m1 / (2*pi*C_c)`.
  - `SR ≈ I_SS1 / C_c` (assuming stage 2 bias current `I_D6 >= SR*(C_c + C_L)`).
  - Requires `g_m6 >= 2.2 * g_m1 * (C_L / C_c)` (plus `R_z`) for `PM >= 60 deg`.

## Worked example

Compare a two-stage Miller op-amp spec (`g_m1 = 1.0 mS`, `I_SS1 = 100 uA`, `C_c = 2.0 pF`, `C_L = 10.0 pF`):
- `UGBW = 1.0 mS / (2*pi * 2.0 pF) = 79.6 MHz`.
- Slew rate: `SR = 100 uA / 2.0 pF = 50 V/us`.
- For stage 2 not to slew-limit while driving both `C_c` and `C_L`, `I_D6 >= 50 V/us * (2 + 10) pF = 600 uA` (large current cost in stage 2!).
- For `PM >= 60 deg`, `g_m2 >= 11.0 mS` with `R_z = 90.9 Ohm`.

## Misconceptions

- Believing a two-stage op-amp always has higher bandwidth than a single-stage OTA. Miller compensation often *lowers* achievable bandwidth per mW because stage 2 must burn extra current just to push `f_p2` past `UGBW`.
- Sizing `I_D6` smaller than `SR * (C_c + C_L)`, which creates asymmetric rising/falling slew rates and hidden transient distortion.

## Checkpoint

In our Miller op-amp (`I_SS1 = 100 uA`, `C_c = 2.0 pF`, `C_L = 10.0 pF`), what is the theoretical slew rate `SR`, and what minimum output-stage current `I_D6` avoids internal slew limiting? (Answer: `SR = 50 V/us`; `I_D6 >= 50 V/us * 12 pF = 600 uA`.)

## Frontier

Dynamic/class-AB output stages, inverter-based ring amplifiers (ringamps), and digitally assisted zero-crossing comparators slash the static power overhead of classic class-A Miller op-amps inside modern pipeline and sigma-delta ADCs.
