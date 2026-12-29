---
id: analog.bandgap-reference
domain: analog
stage: 50
title_en: Bandgap Voltage References
title_zh: Bandgap 基准源与温度补偿
prereqs:
  - id: analog.current-mirrors
    type: hard
  - id: analog.ota-and-opamp
    type: soft
symbols:
  - symbol: V_BE
    meaning: Base-emitter forward voltage (CTAT)
    unit: V
  - symbol: V_T
    meaning: Thermal voltage k*T/q
    unit: V
  - symbol: V_ref
    meaning: Temperature-compensated reference voltage
    unit: V
claims:
  - text: Summing a CTAT base-emitter voltage (~-1.6 mV/K) with a scaled PTAT Delta-V_BE = V_T*ln(M) cancels first-order temperature drift near silicon's ~1.2 V bandgap energy.
    evidence_refs: ["paper:brokaw-1974-bandgap"]
  - text: Every self-biased bandgap loop possesses a zero-current degenerate state and requires an explicit startup circuit to guarantee reliable turn-on across PVT.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Almost everything on a chip drifts wildly with temperature: resistors shift, MOSFET threshold drops, and oscillator frequency wanders. How do you build a rock-solid `~1.2 V` ruler inside silicon when the chip swings from `-40 °C` to `+125 °C`? You fight fire with fire: add a voltage that **falls** linearly with temperature (**CTAT**, `V_BE`) to a voltage that **rises** linearly with temperature (**PTAT**, `K * Delta-V_BE`) until their slopes cancel to zero!

## Model

Using two matched parasitic PNP/BJT emitters with area ratio `1 : M` at equal current density ratio:
- `Delta-V_BE = V_T * ln(M)`, where `V_T = k*T / q` (`25.85 mV` at `300 K`, slope `dV_T/dT = +0.0862 mV/K`).
- Forced across resistor `R_1`, this generates PTAT current `I_PTAT = V_T * ln(M) / R_1`.
- Output voltage: `V_ref = V_BE + (R_2 / R_1) * V_T * ln(M)`.
- First-order zero-TC condition: `dV_ref/dT = dV_BE/dT + (R_2/R_1) * (k/q) * ln(M) = 0`.
  (Sub-1V **Banba** current-mode bandgaps sum `I_CTAT + I_PTAT` across a scaled resistor `R_3` so `V_ref` can be e.g. `0.6 V` under a `0.9 V` supply.)

## Worked example

With typical illustrative values at `T = 300 K` (`V_BE = 0.68 V`, `dV_BE/dT = -1.60 mV/K`, emitter ratio `M = 8` where `ln(8) = 2.0794`):
- Required resistor ratio: `R_2 / R_1 = 1.60 mV/K / (0.0862 mV/K * 2.0794) = 8.93`.
- Resulting reference voltage: `V_ref = 0.68 + 8.93 * 0.02585 * 2.0794 = 1.160 V`.
- Notice the resistor ratio `R_2/R_1` cancels first-order sheet-resistance drift if laid out as matched unit resistors!

## Misconceptions

- Forgetting a **startup circuit**: in simulation, ideal initial conditions can accidentally lock onto `V_ref = 1.16 V`, while real silicon powers up dead at `0 V`! Always verify power-ramp startup from `0 V` across slow/cold corners.
- Ignoring op-amp input offset `V_os`, which gets amplified by `1 + R_2/R_1` (~`10x`!), easily shifting `V_ref` by `20–30 mV` if not trimmed or chopped.

## Checkpoint

In a bandgap reference with `M = 8` (`ln 8 = 2.0794`), if the error amplifier has `2 mV` of input offset voltage `V_os`, roughly how much error does it inject into `V_ref` when `R_2 / R_1 = 8.93`? (Answer: `V_os` adds directly to `Delta-V_BE`, so it is amplified by `R_2/R_1` or `1 + R_2/R_1` ≈ `18–20 mV` at `V_ref`!)

## Frontier

Precision references add curvature correction (cancelling the slight `T*ln(T)` parabolic bow of `V_BE` down to `< 5 ppm/°C`), chopper-stabilized op-amps to kill `V_os` and `1/f` noise, and digital fuse trim to achieve `< 0.1%` absolute accuracy in industrial and automotive SoCs.
