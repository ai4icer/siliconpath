---
id: analog.landscape
domain: analog
stage: 0
title_en: Analog IC Landscape and Design Methodology
title_zh: 模拟 IC 全景与设计方法
prereqs: []
symbols:
  - symbol: V_DD
    meaning: Supply voltage
    unit: V
  - symbol: g_m/I_D
    meaning: Transconductance efficiency
    unit: V^-1
  - symbol: f_T
    meaning: Intrinsic transit frequency
    unit: Hz
claims:
  - text: Analog IC design trades gain, bandwidth, noise, linearity, swing, and power simultaneously under fixed supply and process constraints.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
  - text: Systematic gm/Id lookup tables decouple hand sizing from simplified long-channel square-law assumptions in modern CMOS nodes.
    evidence_refs: ["book:jespers-murmann-systematic-design-gmid"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Every real-world signal — voice, temperature, radio waves, battery voltage — arrives as a tiny continuous voltage or current, while processors speak only discrete 0s and 1s. Analog building blocks sit at that boundary: they amplify faint signals above noise, copy and regulate clean bias currents and supply rails, compare thresholds, and drive capacitive loads without distorting or oscillating.

## Model

Unlike digital logic (where timing and area dominate), analog blocks live inside a coupled six-corner tradeoff: gain, speed (bandwidth/slew), noise, linearity, voltage headroom (swing), and static power. Core building blocks stack naturally from device physics up to subsystems: MOS biasing → single-stage amplifiers and current mirrors → differential pairs and noise → feedback compensation → OTAs/two-stage op-amps → bandgap references and LDO regulators → `gm/Id` sizing and layout/PVT sign-off.

## Worked example

Consider a teaching reference process (`VDD = 1.2 V`, `Vth,n = 0.40 V`, `mu_n*Cox = 200 uA/V^2`, `lambda = 0.10 V^-1` at `L = 0.25 um`, `T = 300 K`). A single transistor biased at `Id = 200 uA` and `Vov = 0.20 V` burns `VDD * Id = 240 uW` and achieves `gm = 2.00 mS`, `ro = 50.0 kOhm`, and intrinsic gain `gm*ro = 100 (40.0 dB)`. Trying to double gain without raising power pushes either toward longer `L` (lower `f_T`, larger area) or cascode stacking (less headroom inside `1.2 V`).

## Misconceptions

- Treating hand-calculated square-law formulas as exact silicon predictions in nanometer CMOS. Square-law equations teach directionality and scaling intuition; real sizing uses simulated `gm/Id` tables and corner sign-off.
- Thinking analog design means memorizing dozens of isolated schematics. Almost every OTA, LDO, PLL charge pump, and ADC front end is assembled from the same ~6 primitives.

## Checkpoint

Name the six coupled metrics that form the core analog IC tradeoff hexagon, and explain why a `1.2 V` supply makes voltage headroom tighter than in legacy `3.3 V` nodes. (Answer: Gain, bandwidth/speed, noise, linearity, voltage swing/headroom, and power; threshold voltage `V_th` does not scale down as fast as `V_DD`, leaving a smaller `V_DD - V_th` window for stacked saturation devices.)

## Frontier

Modern SoCs integrate analog blocks in FinFET and GAA nodes with aggressive supply scaling (`0.7–0.9 V`), shifting complexity from high-gain stacks to digitally assisted calibration, inverter-based transconductors, and automated sizing flows grounded in `gm/Id` lookup tables.
