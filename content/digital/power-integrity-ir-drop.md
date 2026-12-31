---
id: digital.power-integrity-ir-drop
domain: digital
stage: 10
title_en: "Power Delivery Network, IR Drop, L di/dt Bounce, and Decap"
title_zh: "PDN 供电完整性：IR Drop、L·di/dt 与 Decap"
prereqs:
  - id: digital.cmos-inverter-delay
    type: hard
  - id: analog.ldo-regulator
    type: soft
symbols:
  - symbol: Delta V_IR
    meaning: "Resistive supply voltage drop"
    unit: "V"
  - symbol: L_pkg
    meaning: "Package/bond-wire parasitic inductance"
    unit: "H"
  - symbol: C_decap
    meaning: "On-die decoupling capacitance"
    unit: "F"
claims:
  - text: "Power delivery networks must suppress both static resistive IR drop (I*R_pdn) and inductive transient bounce (L_pkg * di/dt)."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
  - text: "On-die decoupling capacitors supply instantaneous charge during switching bursts while keeping total supply droop within budget."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Millions of gates switching simultaneously on the same rising clock edge gulp current like an entire apartment building flushing toilets at the exact same second! Thin power-grid wires sag from **resistive pressure loss (`IR` drop)**, while package inductance fights sudden current surges with **inductive hammer (`L·di/dt` bounce)**. Local **decoupling capacitors (`C_decap`)** act like rooftop water tanks sitting right next to the gates, covering the surge instantly until the external regulator catches up.

## Model

A Power Delivery Network (PDN) spans PCB VRMs → package bumps/bond-wires (`L_pkg`) → on-die metal mesh (`R_pdn`) → local decoupling caps (`C_decap`):

- **Static IR drop**: `Delta V_IR = I_avg * R_pdn` (typically budgeted `<= 2–5%` of `V_DD`).
- **Inductive bounce** (unbuffered edge): `Delta V_L = L_pkg * (Delta I / Delta t)`.
- **Decoupling charge sizing** (triangular current surge of peak `Delta I` over response time `T_resp`, allowed droop `Delta V_max`):
  `C_decap >= (Delta I * T_resp / 2) / Delta V_max`.

Every `5–10%` droop on a `0.80 V` supply slows digital gate delays substantially (and shifts clock-buffer skew), creating **dynamic timing failures** invisible to nominal-VDD STA!

## Worked example

Consider an SoC core tile at `V_DD = 0.80 V` (simplified model): steady current `I_avg = 2.0 A`, power-grid resistance `R_pdn = 15 mOhm`, package inductance `L_pkg = 100 pH`, and a burst surge `Delta I = 2.0 A` in `Delta t = 500 ps` (`0.5 ns`):

- Static IR drop: **`Delta V_IR = 2.0 * 0.015 = 30 mV`** (`3.75%` of `0.80 V`).
- Unbuffered inductive spike: **`L_pkg * di/dt = 100e-12 * (2.0 / 0.5e-9) = 400 mV`** (`50%` of `V_DD` — catastrophic!).
- On-die decoupling to hold droop `<= 40 mV` across a `T_resp = 2.0 ns` triangular demand:
  **`C_decap >= (2.0 * 2.0e-9 / 2) / 0.040 = 50.0 nF`**.

## Misconceptions

- Placing big external PCB capacitors far away from the die and expecting them to fix picosecond switching spikes. Package inductance isolates external caps above `~10–50 MHz`; GHz current transients *must* be serviced by **on-die MIM/MOS decoupling caps**.
- Treating `IR` drop purely as a digital reliability/EM issue. Supply ripple on shared rails couples directly through `K_VCO` and PSRR to inject deterministic spurs into PLLs, ADCs, and RF LNAs!

## Checkpoint

If a `1.0 A` current surge occurs over `Delta t = 250 ps` through an unbuffered `50 pH` package inductance, what peak inductive voltage bounce `L * di/dt` appears? (Answer: `50e-12 * (1.0 / 0.25e-9) = 0.20 V = 200 mV`.)

## Frontier

Backside Power Delivery Networks (BSPDN), integrated trench/MIM deep decaps, and droop-aware adaptive clock stretching defend sub-volt AI and server processors against multi-hundred-amp transient surges.
