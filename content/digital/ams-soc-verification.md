---
id: digital.ams-soc-verification
domain: digital
stage: 100
title_en: "AMS SoC Co-Verification, DFT, and AI-Assisted Design"
title_zh: "数模混合（AMS）全芯片协同验证、DFT 与 AI 辅助设计"
prereqs:
  - id: digital.rtl-to-gds-flow
    type: hard
  - id: digital.cdr-link-clocking
    type: hard
  - id: pll.modeling-verification
    type: soft
  - id: adc.modeling-verification
    type: soft
symbols:
  - symbol: Speedup
    meaning: "Behavioral vs SPICE speedup"
    unit: "x"
  - symbol: FC
    meaning: "Scan fault coverage"
    unit: "%"
  - symbol: DL
    meaning: "Defect level (escaped faulty dies)"
    unit: "DPM"
claims:
  - text: "Real-number behavioral models (SV-RNM / Verilog-A) enable full-chip mixed-signal verification orders of magnitude faster than transistor-level SPICE."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design", "book:murmann-data-converters"]
  - text: "Williams-Brown defect level relates fab yield Y and test fault coverage FC via DL = 1 - Y^(1 - FC)."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: draft
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Testing a full chip containing a CPU, PLL, ADC, and SerDes solely in transistor SPICE is like simulating every molecule of air before flying a paper plane — you'll finish after retirement! Closing the **five-volume SiliconPath loop** means combining **fast behavioral models** (`SV-RNM`) for whole-chip regressions, **native SPICE sign-off** for analog/RF blocks, **Design-for-Test (DFT)** scan chains to catch defective manufactured dies, and machine-validated flows!

## Model

1. **Hierarchical Verification Pyramid**:
   - Bottom: Transistor-level `SPICE` / extracted `DSPF` post-layout (`PLL`, `ADC`, `LNA`, `PA`, `SRAM` bitcell).
   - Middle: Mixed-signal co-sim (`Verilog-AMS` / `SPICE + RTL`).
   - Top: Digital-solver real-number modeling (`SV-RNM` / `wreal`) verifying firmware boot, calibration FSMs, and lock/enable sequencing across thousands of cycles.
2. **DFT Defect Escape (Williams-Brown formula)**:
   For wafer yield `Y` (`0 < Y < 1`) and stuck-at/at-speed fault coverage `FC` (`0..1`):
   **`DL = 1 - Y^(1 - FC)`**  (multiplied by `10^6` for **DPM**, defective parts per million!).

## Worked example

First compare mixed-signal verification throughput (representative engineering benchmark, not a fixed guarantee): simulating `20 us` of PLL + ADC + firmware startup takes `36 h` (`129,600 s`) in full transistor SPICE vs `18 s` in calibrated `SV-RNM` — a **`7,200×` speedup**!

Next evaluate **Williams-Brown defect level** at fab yield **`Y = 0.85`**:
- At `FC = 95.0%` (`0.95`): `DL = 1 - 0.85^0.05 = 0.00809` → **`8,092 DPM`** (8 bad chips per 1,000 shipped — unacceptable for automotive!).
- Raise scan coverage to `FC = 99.2%` (`0.992`): `DL = 1 - 0.85^0.008 = 0.00130` → **`1,299 DPM`** (**`6.2×` fewer escaped defective dies**!).

## Misconceptions

- Treating `SV-RNM` pass as final analog sign-off. Behavioral models *only* test the physics you remembered to code; unmodeled bugs (metastability, substrate bounce, startup deadlock) still demand transistor-level extracted post-sim!
- Bolting DFT scan chains onto a chip *after* timing closure. Scan muxes, ATPG compression, and Built-In Self-Test (`MBIST` / `LBIST` / loopback `BIST`) add area and path delay and must be architected from day one.

## Checkpoint

If fab yield is `Y = 0.90` and test fault coverage is `FC = 99.0%`, estimate the defect level `DL` in `DPM`. (Answer: `1 - 0.90^0.01 = 1 - 0.99895 ≈ 0.00105 = 1,053 DPM`.)

## Frontier

AI-assisted schematic/layout copilots, machine-validated cross-domain design graphs (like SiliconPath!), formal equivalence proofs, and self-healing on-chip telemetry close the loop from spec sheet to verified silicon yield.
