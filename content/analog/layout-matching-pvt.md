---
id: analog.layout-matching-pvt
domain: analog
stage: 100
title_en: Analog Layout Matching, Parasitics, and PVT Sign-Off
title_zh: 模拟 Layout 匹配、PEX 与 PVT Sign-Off
prereqs:
  - id: analog.differential-pairs
    type: hard
  - id: analog.ota-and-opamp
    type: hard
  - id: analog.gmid-methodology
    type: soft
symbols:
  - symbol: C_pk
    meaning: Process capability index (yield metric)
    unit: dimensionless
  - symbol: sigma_Vth
    meaning: Threshold voltage mismatch std dev
    unit: V
  - symbol: PVT
    meaning: Process, Voltage, Temperature corner matrix
    unit: dimensionless
claims:
  - text: Common-centroid/interdigitated arrays with identical gate orientation and rail-tied dummy perimeters cancel linear process/thermal gradients and etch proximity errors.
    evidence_refs: ["paper:pelgrom-1989-matching"]
  - text: Post-layout DSPF parasitic extraction must be re-simulated across the full PVT corner matrix and Monte Carlo mismatch runs before claiming sign-off.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

A schematic drawn on a clean white screen lives in fantasy land: every wire has zero resistance, every identical pair sits at the exact same temperature and oxide thickness, and `TT / 1.2 V / 27 °C` looks spotless. Real silicon is a tiny glowing wafer with doping gradients, stress edges, and resistive copper traces. Analog layout and PVT sign-off are how you make sure your circuit works on **every** die from `-40 °C` to `+125 °C`, not just one lucky typical simulation.

## Model

Four sign-off pillars:
1. **Matching layout**: split matched pairs (`A, B`) into equal unit fingers, place in 1D interdigitated (`ABBA`) or 2D common-centroid (`AB / BA`) matrices, keep **identical gate orientation** (never mix `R0`/`R180`), and wrap with rail-tied dummy fingers plus closed P+/N-well guard rings to block latch-up and substrate noise.
2. **PVT corner matrix**: typically 5 process corners (`tt, ss, ff, sf, fs`) × 3 supply levels (`V_DD ± 10%`) × 3 temperatures (`-40, 27, 125 °C`) = up to **45 corners**. Never extrapolate a `tt` pass to full PVT!
3. **Monte Carlo yield**: sample count `N = 30` for fast screen, `N >= 200` for sign-off; report mean, `sigma`, `C_p / C_pk` (`C_pk >= 1.33` target for ~`>99.99%` yield one-sided / `3.99 sigma`).
4. **DRC / LVS / PEX post-sim**: bind schematic, GDS, clean DRC/LVS receipts, and extracted `rcc`/`rc` DSPF to the **exact same saved revision**; replay the identical pre-layout testbench and inspect `pre_vs_post` deltas (UGBW, PM, offset, CMRR, power).

## Worked example

Consider our differential input pair (`W = 12.5 um, L = 0.25 um, A_VT = 4 mV*um`):
- One-side `sigma(V_th) = 4 / sqrt(12.5 * 0.25) = 2.26 mV`.
- Pair differential offset std dev: `sigma(V_os) = sqrt(2) * sigma(V_th) = 3.20 mV`.
- For a `±10 mV` spec limit, `C_pk = 10 / (3 * 3.20) = 1.04` (**fails** the `1.33` target!). To reach `C_pk >= 1.33`, we need `sigma(V_os) <= 10 / (3 * 1.33) = 2.51 mV`, meaning increasing gate area `W*L` by `(3.20 / 2.51)^2 ≈ 1.63x` (or enabling trimming/chopping).

## Misconceptions

- Mirroring one half of a differential pair horizontally (`R180` / `MY`) for routing convenience. Asymmetric implant tilt and poly-gate stress immediately break matching!
- Running post-layout DSPF extraction only at `tt / 27 °C` and assuming worst-case `ss / 125 °C` margins stay intact. Metal resistance rises strongly with temperature and can erode stability/headroom unexpectedly.

## Checkpoint

If a matched differential pair has `sigma(V_os) = 3.20 mV` and a product requires `C_pk >= 1.33` against a `±10 mV` offset limit, does the current sizing pass — and roughly how much must the gate area `W*L` grow to pass? (Answer: No, `C_pk = 1.04 < 1.33`; area must grow by roughly `1.63x`, or add offset trim/chopping.)

## Frontier

Modern foundry flows integrate electromigration/IR-drop (EM/IR) sign-off, thermal coupling maps, and automated constraint-driven analog place-and-route (APR) with embedded LVS/PEX loops to compress weeks of manual layout iteration into hours.
