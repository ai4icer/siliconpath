---
id: digital.memory-sram-basics
domain: digital
stage: 50
title_en: "6T SRAM Cell, Read/Write Margin, and Sense Amplifiers"
title_zh: 6T SRAM Bitcell、SNM 与 Sense Amp
prereqs:
  - id: digital.cmos-inverter-delay
    type: hard
  - id: analog.differential-pairs
    type: soft
symbols:
  - symbol: SNM
    meaning: "Static noise margin"
    unit: "V"
  - symbol: C_BL
    meaning: "Bitline capacitance"
    unit: "F"
  - symbol: Delta V_BL
    meaning: "Minimum sense-amp differential swing"
    unit: "V"
claims:
  - text: "A 6T SRAM cell must balance read stability (pull-down stronger than access transistor) against writability (access stronger than pull-up)."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
  - text: "Differential sense amplifiers drastically cut read latency and bitline switching power by firing on small Delta V_BL swings rather than rail-to-rail discharge."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Millions of minimum-sized transistors packed into a tiny `6T` SRAM bitcell whisper their stored `0/1` onto long, heavy bitlines (`C_BL`). Waiting for one tiny cell to drain the entire bitline from `V_DD` to `0` would take forever and burn huge power! Instead, an analog **sense amplifier** watches the pair of complementary bitlines (`BL` / `BLB`) and latches the answer the instant they separate by just `60–100 mV`!

## Model

A classic `6T` bitcell pairs two cross-coupled inverters (`PU` pull-up PMOS, `PD` pull-down NMOS) with two wordline-gated access NMOS transistors (`AX`):

- **Read stability** (`cell ratio CR = W_PD/L_PD ÷ W_AX/L_AX > 1`): stops a precharged bitline from lifting the stored `'0'` node past the opposite inverter's trip point and flipping the cell!
- **Writability** (`pull-up ratio PR = W_PU/L_PU ÷ W_AX/L_AX < 1`): lets the write driver pulling `BL` low overpower `PU` and overwrite a stored `'1'`.
- **Read bitline delay** (small-swing approximation):
  `t_BL ≈ C_BL * Delta V_BL / I_cell`

Because bitcell transistors are near-minimum area, threshold mismatch (`sigma_Vth` via Pelgrom's law) drives `SNM` yield across millions of bits — requiring `> 6 sigma` failure immunity!

## Worked example

Compare full-swing vs sense-amplifier read (simplified constant-current discharge model, `V_DD = 0.80 V`, `C_BL = 120 fF`, `I_cell = 24 uA`):

- **Full rail-to-rail discharge** (`Delta V_BL = 0.80 V`): `t_full = 120e-15 * 0.80 / 24e-6 = 4.0 ns`.
- **Differential sense-amp firing at `Delta V_BL = 80 mV`**: **`t_sa = 120e-15 * 0.080 / 24e-6 = 400 ps`** — a **`10×` speedup** (and roughly `10×` lower bitline dynamic power)!

## Misconceptions

- Treating SRAM purely as a digital block. **Sense-amp offset, bitline coupling, and 6-sigma cell mismatch are pure analog design problems** masquerading inside a memory macro!
- Assuming raising `CR` helps both read and write. Strengthening `AX` helps *writeability* while *hurting* read stability — forcing dual-rail/wordline-underdrive/negative-bitline assist circuits in scaled FinFET SRAM.

## Checkpoint

If a bitline has `C_BL = 100 fF`, cell read current `I_cell = 25 uA`, and the sense amplifier requires `Delta V_BL = 75 mV` to overcome offset, how long must the wordline stay asserted? (Answer: `100e-15 * 0.075 / 25e-6 = 300 ps`.)

## Frontier

Read/write-assist circuits (negative bitline, wordline underdrive), `8T` decoupled-read cells, and compute-in-memory (CiM) SRAM arrays accelerate edge AI inference at ultra-low `V_min`.
