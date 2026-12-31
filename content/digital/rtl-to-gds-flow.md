---
id: digital.rtl-to-gds-flow
domain: digital
stage: 100
title_en: "Physical Implementation and Sign-Off: Synthesis, P&R, MCMM STA, and DRC/LVS"
title_zh: "RTL-to-GDSII：Synthesis、P&R、MCMM STA 与 Sign-Off"
prereqs:
  - id: digital.clock-tree-cdc
    type: hard
  - id: digital.power-integrity-ir-drop
    type: hard
  - id: analog.layout-matching-pvt
    type: soft
symbols:
  - symbol: Util
    meaning: "Standard-cell placement utilization"
    unit: "%"
  - symbol: OCV
    meaning: "On-chip variation derate factor"
    unit: "%"
  - symbol: CPPR
    meaning: "Clock path pessimism removal"
    unit: "s"
claims:
  - text: "RTL-to-GDSII sign-off closes timing across multi-corner multi-mode (MCMM) views including OCV/POCV derates, crosstalk SI, and dynamic IR drop."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
  - text: "Tape-out requires simultaneous cleanliness across physical DRC, LVS, antenna, electromigration (EM/IR), and formal equivalence checks."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Turning verified Verilog RTL into a billion-transistor GDSII layout is like planning a mega-city that has to satisfy earthquake codes, rush-hour traffic, power grid capacity, and zero overlapping buildings *all at once*. **RTL-to-GDSII** runs Synthesis → Floorplan → Placement → CTS → Routing → Sign-Off Extraction/STA/DRC/LVS — and every single violation loops back until every corner goes green!

## Model

Key physical sign-off gates before mask tape-out:

1. **Multi-Corner Multi-Mode (MCMM) STA**: checks functional/scan modes across `SS/TT/FF × V_min/V_max × T_cold/T_hot × RC_best/RC_worst`.
2. **On-Chip Variation (OCV) & CPPR**: applies asymmetric derates (`+delta%` late data path, `-delta%` early capture clock path) to model local within-die mismatch, then adds back **Clock Path Pessimism Removal (`CPPR`)** for the *shared* clock trunk so a single buffer isn't falsely treated as both fast and slow simultaneously!
3. **Physical Verification**: Calibre/ICV **DRC** (geometry/spacing/density), **LVS** (layout == netlist), **Antenna** (plasma gate charging), and **EM/IR** (electromigration current density + voltage drop).

## Worked example

Compute the OCV timing penalty on a setup path (flat `±6%` OCV derate model): data path nominal `880 ps` (derated late `+6%`), capture clock path nominal `300 ps` (derated early `-6%`), with shared-trunk `CPPR` credit `12.0 ps`:

- Data-path late penalty: `+0.06 * 880 = +52.8 ps`.
- Capture-clock early penalty: `-0.06 * 300 = -18.0 ps` (shrinks required window).
- Less shared-trunk `CPPR` credit: `-12.0 ps`.
- Net setup margin consumed by OCV: **`52.8 + 18.0 - 12.0 = 58.8 ps`**!

## Misconceptions

- Believing packing standard-cell utilization `Util = 90%+` saves die cost. Above `~70–80%`, routing congestion explodes, forcing detours, crosstalk glitches, hold-buffer bloat, and worse total PPA!
- Thinking clean pre-layout synthesis timing means the chip meets `f_clk`. Post-route parasitic `RC` extraction, CTS skew, crosstalk `SI`, and `IR` drop regularly steal `20–40%` of the period.

## Checkpoint

Why does **CPPR** (Clock Path Pessimism Removal) safely reclaim timing slack during flat OCV STA without risking silicon failure? (Answer: Because the **shared trunk** upstream of the clock divergence point is the exact same physical cells at the exact same instant — they cannot simultaneously run both `+6%` slow and `-6%` fast!)

## Frontier

Graph-neural-network congestion prediction, automated RL macro floorplanning, and incremental cloud MCMM timing closure compress multi-week physical iterations into overnight loops.
