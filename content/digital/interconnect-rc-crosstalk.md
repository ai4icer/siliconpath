---
id: digital.interconnect-rc-crosstalk
domain: digital
stage: 10
title_en: "On-Chip Interconnect RC Delay, Crosstalk, and Repeaters"
title_zh: 互连 RC 延迟、Crosstalk 与 Repeater
prereqs:
  - id: digital.cmos-inverter-delay
    type: hard
symbols:
  - symbol: t_wire
    meaning: "Distributed wire RC delay"
    unit: "s"
  - symbol: R_w
    meaning: "Total wire resistance"
    unit: "Ohm"
  - symbol: C_w
    meaning: "Total wire capacitance"
    unit: "F"
claims:
  - text: "Unbuffered distributed RC interconnect delay grows quadratically with wire length L (t_pd ≈ 0.38 * r * c * L^2)."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
  - text: "Inserting evenly spaced repeaters linearizes interconnect delay with respect to length L."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Running across a muddy field gets disproportionately slower the longer the field is — your boots get heavier as distance piles up! An unbuffered thin metal wire on silicon behaves identically: **doubling its length quadruples its delay** (`L^2`), because both resistance `R` and capacitance `C` double together! Chopping the long wire into short hops with **repeaters (inverters/buffers)** turns painful `L^2` growth back into linear `L` scaling.

## Model

For a uniform distributed RC line of length `L`, resistance per unit length `r`, and capacitance per unit length `c`:

- **Unbuffered 50% propagation delay** (Elmore / distributed diffusion):
  `t_wire ≈ 0.38 * r * c * L^2`  (often rounded to `0.4 * R_w * C_w`; Elmore `0.5 * R_w * C_w` bounds the 63% time constant).
- **With `M` equal repeater segments** (each length `L/M` and repeater intrinsic delay `t_buf`):
  `t_tot ≈ M * (0.38 * r * c * (L/M)^2 + t_buf) = (0.38 * r * c * L^2)/M + M * t_buf`

Adjacent tightly pitched metal wires also share **coupling capacitance `C_c`**: if an aggressor flips opposite to a victim, Miller effect **doubles** the apparent capacitance (`2*C_c`), causing both delay push-out and glitch noise spikes!

## Worked example

Consider a `4.0 mm` global wire (simplified model: `r = 250 Ohm/mm`, `c = 200 fF/mm`, total `R_w = 1000 Ohm`, `C_w = 800 fF`):

- **Unbuffered**: `t_wire = 0.38 * 1000 * 800e-15 = 304 ps`!
- **Split into `M = 4` repeater segments** (`1.0 mm` each, `t_buf = 19 ps` per repeater stage):
  Wire delay per segment drops `16×` to `0.38 * 250 * 200e-15 = 19.0 ps`, giving **`t_tot = 4 * (19.0 + 19.0) = 152 ps`** — a **`2.0×` speedup**!

## Misconceptions

- Believing shrinking transistors automatically shrinks chip-to-chip or global wire delay. In scaled FinFET/GAA nodes, narrower metal pitches **raise wire resistance `r` steeply**, making interconnect RC dominate total path delay!
- Routing sensitive analog/clock traces side-by-side with full-swing digital buses without ground shields, inviting `2*C_c` Miller delay jumps and crosstalk spurs.

## Checkpoint

If an unbuffered wire's length `L` triples (same metal layer width and spacing), by what factor does its distributed RC delay `t_wire` increase? (Answer: `3^2 = 9×`.)

## Frontier

Upper thick-metal global layers, cobalt/ruthenium barrier-thinning interconnects, optical interposers, and 3D die stacking directly attack the global RC interconnect bottleneck.
