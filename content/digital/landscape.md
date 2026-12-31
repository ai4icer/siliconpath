---
id: digital.landscape
domain: digital
stage: 0
title_en: "Digital and SoC Landscape: PPA and RTL-to-GDSII"
title_zh: "数字 SoC 全景：PPA 与 RTL-to-GDSII"
prereqs: []
symbols:
  - symbol: P_tot
    meaning: "Total chip power dissipation"
    unit: "W"
  - symbol: f_clk
    meaning: "System clock frequency"
    unit: "Hz"
  - symbol: V_DD
    meaning: "Core supply voltage"
    unit: "V"
claims:
  - text: "Total CMOS digital power combines switching dynamic power (alpha*C_tot*V_DD^2*f_clk) and static leakage power (I_leak*V_DD)."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
  - text: "Modern SoCs optimize Power, Performance, and Area (PPA) jointly across RTL synthesis, physical implementation, clock/PDN design, and mixed-signal verification."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

A modern SoC packs billions of tiny CMOS switches marching to a nanosecond heartbeat alongside delicate PLLs, ADCs, and RF front ends. Every digital architecture decision fights a three-corner tug-of-war called **PPA**: Performance (clock speed & throughput), Power (dynamic switching plus always-on leakage), and Area (die cost & interconnect length).

## Model

Ignoring smaller short-circuit crowbar currents, total digital block power splits into two core terms:

`P_tot = P_dyn + P_leak = alpha * C_tot * V_DD^2 * f_clk + I_leak * V_DD`

where `alpha` is average activity factor (fraction of nodes toggling per cycle, often `0.05–0.25`), `C_tot` is total switched capacitance, and `I_leak` aggregates subthreshold and gate leakage currents (strongly exponential in temperature and `V_th`). Because `P_dyn` scales **quadratically** with `V_DD`, dynamic voltage and frequency scaling (DVFS) delivers massive energy savings when peak speed is unnecessary.

## Worked example

Consider a digital subsystem (model estimate) with `C_tot = 500 pF`, `alpha = 0.15`, `V_DD = 0.80 V`, `f_clk = 1.0 GHz`, and `I_leak = 15.0 mA`:

- Dynamic power: `P_dyn = 0.15 * 500e-12 * 0.80^2 * 1.0e9 = 48.0 mW`.
- Leakage power: `P_leak = 0.015 * 0.80 = 12.0 mW` (`20%` of total!).
- Total power: **`P_tot = 60.0 mW`**.

Scaling down to `V_DD = 0.65 V` and `f_clk = 500 MHz` cuts `P_dyn` to **`0.15 * 500e-12 * 0.65^2 * 500e6 = 15.8 mW`** — a `3.0x` drop in dynamic power!

## Misconceptions

- Treating digital circuits as purely abstract `0/1` Boolean math. In nanometer silicon, wire RC delay, supply IR drop, clock jitter, and leakage force digital designers to think like analog/RF physicists every day.
- Assuming lowering `f_clk` alone reduces energy per task. Lowering frequency reduces dynamic *power*, not energy per operation (`alpha * C_tot * V_DD^2`), unless you also lower `V_DD` — and running slower actually lets leakage accumulate longer!

## Checkpoint

If `V_DD` is reduced from `1.0 V` to `0.8 V` at fixed `alpha`, `C_tot`, and `f_clk`, by what percentage does dynamic switching power `P_dyn` drop? (Answer: `1 - 0.8^2 = 0.36`, i.e. a **`36%`** reduction!)

## Frontier

Chiplets (`2.5D/3D`), gate-all-around (GAA) nanosheets, backside power delivery, and AI-guided floorplanning push SoC integration beyond single-reticle thermal and wire-delay walls.
