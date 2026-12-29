---
id: analog.ldo-regulator
domain: analog
stage: 50
title_en: Low-Dropout Regulators and PSRR
title_zh: LDO 稳压器与 PSRR
prereqs:
  - id: analog.ota-and-opamp
    type: hard
  - id: analog.bandgap-reference
    type: hard
symbols:
  - symbol: V_DO
    meaning: Dropout voltage (V_IN - V_OUT minimum)
    unit: V
  - symbol: PSRR
    meaning: Power-supply rejection ratio
    unit: dB
  - symbol: C_L
    meaning: Output decoupling capacitor
    unit: F
claims:
  - text: A PMOS pass-transistor LDO achieves low dropout voltage V_DO ≈ I_load * R_on while requiring careful pole-zero tracking across wide load-current swings.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
  - text: PSRR degrades near and beyond the LDO loop unity-gain bandwidth because the error amplifier can no longer suppress supply ripple.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Switch-mode buck converters are efficient, but their switching leaves tens of millivolts of noisy ripple on `V_IN` — poison for VCOs, PLLs, and sensitive ADCs. An **LDO** acts like a fast, quiet variable resistor placed between noisy `V_IN` and clean `V_OUT`: an error amplifier constantly compares a scaled copy of `V_OUT` against a rock-solid bandgap reference `V_ref` and tweaks the pass transistor gate to swallow supply ripple and load-current steps alike.

## Model

- Regulated output: `V_OUT = V_ref * (1 + R_1 / R_2)`.
- **Dropout & efficiency**: `V_DO = V_IN,min - V_OUT ≈ I_load * R_on,pass` (for PMOS pass FET). Power efficiency is bounded by `eta ≈ V_OUT / V_IN` (ignoring quiescent current `I_Q`).
- **Load regulation**: `dV_OUT / dI_load ≈ R_out,closed ≈ (r_o,pass || R_L) / (1 + T(0))`.
- **Stability trap**: the output pole `f_p,out = 1 / (2*pi * R_out * C_L)` moves dramatically with `I_load` (because `r_o,pass ∝ 1/I_load`!). At zero load it plunges to Hz/kHz; at max load it shoots up, while the error-amp gate pole stays put. Designers stabilize with external capacitor ESR zero, Miller damping, or adaptive biasing.
- **PSRR**: `PSRR(f) = -20*log10(|dV_OUT / dV_IN|)` (convention varies; here positive dB = stronger rejection). High at DC (`~T(0)`), rolls off above LDO `UGBW`, recovered at very high MHz frequencies by passive `C_L` bypassing.

## Worked example

Design an LDO supplying a PLL core (`V_IN = 1.2 V`, `V_OUT = 1.0 V`, `I_load = 10 mA`, `I_Q = 100 uA`, `V_ref = 0.60 V`):
- Feedback ratio: `R_1 / R_2 = 1.0 / 0.60 - 1 = 0.667`.
- Max efficiency: `eta = (1.0 * 10 mA) / (1.2 * 10.1 mA) = 82.5%`, dissipating `~2.12 mW` as heat.
- For `V_DO <= 150 mV` at `10 mA`, pass FET needs `R_on <= 15 Ohm` — requiring a wide PMOS pass device with huge gate capacitance `C_gg` (creating a tough internal non-dominant pole!).
- With a `100 nF` decoupling cap having `0.5 Ohm` ESR, the ESR zero sits at `1 / (2*pi * 0.5 * 100e-9) = 3.18 MHz`.

## Misconceptions

- Believing a bigger `C_L` always makes an LDO more stable. With a low-ESR ceramic capacitor (`ESR -> 0`), adding `C_L` moves the output pole down with no compensating zero, which can actually **oscillate** an externally compensated LDO!
- Assuming LDO DC PSRR (`60–80 dB`) still works at a `20 MHz` buck switching harmonic. Beyond `UGBW`, passive output filtering and feed-forward ripple cancellation take over.

## Checkpoint

An LDO regulates `V_IN = 1.2 V` down to `V_OUT = 1.0 V` at `I_load = 10 mA` with `I_Q = 100 uA`. What is its power efficiency, and why does switching from a `1 uF` electrolytic cap (moderate ESR) to a `1 uF` ultra-low-ESR ceramic cap risk oscillation? (Answer: `82.5%` efficiency; removing ESR eliminates the stabilizing left-half-plane zero that used to boost phase margin around crossover.)

## Frontier

Modern SoCs use **capless (internal-compensation) digital and analog LDOs** right next to PLLs and SRAM banks, eliminating bulky board capacitors while achieving fast nanosecond load-step recovery and `> 40 dB` PSRR up to tens of MHz.
