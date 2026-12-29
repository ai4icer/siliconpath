---
id: analog.mos-physics-biasing
domain: analog
stage: 1
title_en: MOS Device Physics and Operating Regions
title_zh: MOS 器件物理与工作区
prereqs:
  - id: analog.landscape
    type: soft
symbols:
  - symbol: V_ov
    meaning: Overdrive voltage (V_GS - V_th)
    unit: V
  - symbol: g_m
    meaning: Gate transconductance
    unit: S
  - symbol: r_o
    meaning: Small-signal output resistance
    unit: Ohm
  - symbol: I_D
    meaning: Drain bias current
    unit: A
claims:
  - text: "To operate as a high-gain linear transconductor, a MOSFET must remain in saturation with V_DS >= V_DS,sat (long-channel: V_DS >= V_ov)."
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
  - text: Channel-length modulation introduces finite output resistance r_o ≈ 1/(lambda * I_D) in the simplified model, bounding intrinsic gain g_m*r_o.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Think of a MOSFET as a voltage-controlled water valve: gate voltage `V_GS` sets how wide the channel opens, while drain-source voltage `V_DS` provides the pressure pushing water across. When `V_DS` is small (triode), current depends strongly on both gate and drain like a variable resistor. Once `V_DS` rises past pinch-off (saturation), the valve becomes a nearly constant current source controlled primarily by `V_GS` — ideal for amplification.

## Model

In the teaching long-channel square-law model (explicitly an intuition model, not an advanced-node BSIM substitute), with `V_ov = V_GS - V_th`:
- Cutoff (`V_GS < V_th`): `I_D ≈ 0` (in reality, exponential subthreshold leakage exists).
- Triode (`V_DS < V_ov`): `I_D = mu_n*Cox*(W/L)*[V_ov*V_DS - V_DS^2/2]`.
- Saturation (`V_DS >= V_ov`): `I_D = 0.5*mu_n*Cox*(W/L)*V_ov^2*(1 + lambda*V_DS)`.

Linearizing around a DC operating point yields small-signal transconductance `g_m = 2*I_D / V_ov = sqrt(2*mu_n*Cox*(W/L)*I_D)` and output resistance `r_o ≈ 1 / (lambda * I_D)`. Thus the maximum voltage gain a single transistor can ever deliver on its own is its intrinsic gain `g_m * r_o = 2 / (lambda * V_ov)`.

## Worked example

Using the teaching process (`mu_n*Cox = 200 uA/V^2`, `Vth = 0.40 V`, `lambda = 0.10 V^-1` at `L = 0.25 um`), bias an NMOS at `I_D = 200 uA` and `V_ov = 0.20 V` (`V_GS = 0.60 V`):
- Required aspect ratio: `W/L = 2*I_D / (mu_n*Cox*V_ov^2) = 400 uA / (200 uA/V^2 * 0.04 V^2) = 50` (`W = 12.5 um`).
- `g_m = 2*200 uA / 0.20 V = 2.00 mS`.
- `r_o = 1 / (0.10 * 200 uA) = 50.0 kOhm`.
- Intrinsic gain: `g_m * r_o = 2.00 mS * 50.0 kOhm = 100` (`40.0 dB`).
To stay comfortably in saturation across PVT corners, keep `V_DS - V_ov >= 50–80 mV`.

## Misconceptions

- Believing `I_D = 0` strictly when `V_GS < V_th`. In subthreshold/weak inversion, `I_D` decreases exponentially (`~60–90 mV/dec` at 300 K) and actually delivers the highest `g_m / I_D` efficiency (~25–30 V^-1) for ultra-low-power analog blocks.
- Checking saturation with `V_DS > V_GS` instead of `V_DS >= V_ov` (`V_GS - V_th`). Requiring `V_DS > V_GS` wastes an unnecessary `V_th` of headroom.

## Checkpoint

In the teaching model above, if you double `I_D` while keeping `W/L` fixed, how do `V_ov`, `g_m`, and `r_o` scale? (Answer: `V_ov` increases by `sqrt(2)`, `g_m` increases by `sqrt(2)`, and `r_o` drops by `1/2`, so intrinsic gain `g_m*r_o` shrinks by `1/sqrt(2)`.)

## Frontier

In short-channel FinFET/GAA transistors, velocity saturation, DIBL, and self-heating invalidate simple square-law `1/lambda` scaling. Designers replace analytical `mu_n*Cox` estimates with characterized `g_m/I_D`, `g_m*r_o`, `I_D/W`, and `f_T` lookup tables generated directly from foundry PDK simulations.
