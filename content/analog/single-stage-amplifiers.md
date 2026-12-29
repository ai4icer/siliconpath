---
id: analog.single-stage-amplifiers
domain: analog
stage: 10
title_en: "Single-Stage Amplifiers: CS, CG, and Source Follower"
title_zh: "单级放大器：CS、CG 与 Source Follower"
prereqs:
  - id: analog.mos-physics-biasing
    type: hard
symbols:
  - symbol: A_v
    meaning: Small-signal voltage gain
    unit: V/V
  - symbol: R_out
    meaning: Output resistance
    unit: Ohm
  - symbol: R_S
    meaning: Source degeneration resistor
    unit: Ohm
claims:
  - text: A common-source amplifier achieves inverting voltage gain -g_m * (R_D || r_o), reaching -(g_m*r_o)/2 with a matched active current-source load.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
  - text: Adding a cascode transistor raises output resistance from r_o to approximately g_m * r_o^2 at the cost of extra vertical headroom.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Every transistor has three signal terminals: gate, source, and drain. Grounding one terminal (at AC) and using the other two as input/output gives the three classic single-stage topologies:
- **Common-Source (CS)**: gate in, drain out — the workhorse voltage amplifier (inverting).
- **Common-Gate (CG)**: source in, drain out — low input impedance current buffer, non-inverting, great against Miller capacitance.
- **Source Follower (SF / CD)**: gate in, source out — voltage buffer with gain slightly below 1 and low output impedance `~1/g_m`.
Stacking a CG device atop a CS device creates the **Cascode**, turning finite `r_o` into giant `g_m*r_o^2`.

## Model

- **CS with load `R_L`**: `A_v = -g_m * (R_L || r_o)`, `R_in = inf` (at DC), `R_out = R_L || r_o`.
- **CS with source degeneration `R_S`**: effective transconductance `G_m = g_m / (1 + g_m*R_S)`, output resistance boosts to `R_out = r_o + R_S + g_m*r_o*R_S` (ignoring body effect for intuition), trading gain for linearity and impedance.
- **Telescopic Cascode (`M1` CS + `M2` CG)**: `R_out = r_o1 + r_o2 + g_m2*r_o2*r_o1 ≈ g_m2*r_o2*r_o1`. With a matched PMOS cascode load, `|A_v| ≈ g_m1 * (R_out,n || R_out,p)`.
- **Source Follower** (with body-effect ratio `chi = g_mb / g_m`): no-load `A_v ≈ 1 / (1 + chi)` and `R_out ≈ 1 / (g_m*(1 + chi) + 1/r_o)`.

## Worked example

Using our reference NMOS (`VDD = 1.2 V`, `I_D = 200 uA`, `V_ov = 0.20 V`, `g_m = 2.00 mS`, `r_o = 50.0 kOhm`):
1. **CS resistive load** (`R_D = 3.0 kOhm`): `V_OUT,dc = 1.2 - 0.2 mA * 3 kOhm = 0.60 V` (400 mV saturation margin). `A_v = -2.00 mS * (3 kOhm || 50 kOhm) = -5.66 V/V` (`15.1 dB`).
2. **CS active PMOS load** (`r_op = 50.0 kOhm`): `A_v = -2.00 mS * 25.0 kOhm = -50.0 V/V` (`34.0 dB`).
3. **Source degeneration** (`R_S = 500 Ohm`, `g_m*R_S = 1.0`): `G_m = 1.00 mS`, `R_out = 50 + 0.5 + 50 = 100.5 kOhm`.
4. **Cascode** (identical `M1, M2`): `R_out = 50k + 50k + 2m*50k*50k = 5.10 MOhm`. With matched PMOS cascode load, `|A_v| = 2m * 2.55M = 5100 V/V` (`74.2 dB`).
5. **Source follower** (`chi = 0.2`, `R_L = 5 kOhm`): no-load `A_v = 0.833`, `R_out = 413.2 Ohm`, loaded `A_v = 0.763`.

## Misconceptions

- Expecting a resistive-load CS amplifier to reach `g_m*r_o = 100` on a `1.2 V` supply. Achieving `R_D = 50 kOhm` at `200 uA` would require a `10 V` drop across `R_D` — completely impossible! That headroom conflict is why IC designers use active current-source loads.
- Ignoring body effect in an NMOS source follower inside a shared P-substrate, which drags gain down from `~1` to `~0.8` and adds signal-dependent `V_th` nonlinearity.

## Checkpoint

Why does adding a `500 Ohm` source degeneration resistor reduce `G_m` of our `g_m = 2.00 mS` transistor by exactly half while roughly doubling its output resistance? (Answer: `1 + g_m*R_S = 1 + 1.0 = 2`, so local series-series negative feedback cuts `G_m` by `2x` and boosts `R_out` from `50 kOhm` to `100.5 kOhm`.)

## Frontier

Below `0.9 V` supply, telescopic cascodes leave almost no swing. Designers turn to folded cascodes, gain-boosted (regulated) cascodes, and push-pull inverter-based amplifiers (reusing current across NMOS and PMOS simultaneously) to preserve gain and SNR per milliwatt.
