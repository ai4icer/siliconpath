---
id: digital.cmos-inverter-delay
domain: digital
stage: 1
title_en: "CMOS Gate Delay, Logical Effort, and Dynamic Power"
title_zh: CMOS 门延迟、Logical Effort 与功耗
prereqs:
  - id: digital.landscape
    type: soft
  - id: analog.mos-physics-biasing
    type: soft
symbols:
  - symbol: t_pd
    meaning: "Propagation delay"
    unit: "s"
  - symbol: g
    meaning: "Logical effort"
    unit: "dimensionless"
  - symbol: F
    meaning: "Path effort"
    unit: "dimensionless"
claims:
  - text: "Normalized CMOS gate delay equals d = g*h + p, combining logical effort g, electrical fanout h, and parasitic delay p."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
  - text: "Minimum delay through an N-stage buffer chain occurs when every stage shares equal stage effort f_opt = F^(1/N)."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Imagine a single tiny sprinter trying to push a heavy freight train — hopelessly slow! Instead, line up a relay of progressively larger pushers (each roughly `3×` stronger than the last). Logical effort gives a back-of-the-envelope formula telling you the *exact* optimal size ratio so signals sprint from tiny register outputs to huge clock/pad loads.

## Model

In **Logical Effort** (Sutherland, Sproull & Harris; normalized to the unit-delay constant `tau` of a minimum inverter driving an identical copy):

- Single-gate delay: **`d = g * h + p`**
  - `g`: **logical effort** (input cap ratio vs an inverter of equal drive; `g_inv = 1`, `g_nand2 = 4/3`, `g_nor2 = 5/3`).
  - `h = C_out / C_in`: **electrical effort** (fanout).
  - `p`: **parasitic delay** (self-loading junction cap; `p_inv ≈ 1`).
- Multi-stage path effort: `F = G * B * H` (product of logical, branching, and electrical efforts).
- For an `N`-stage path, minimum delay occurs when every stage carries equal effort **`f_opt = F^(1/N)`**, yielding **`D_min = N * F^(1/N) + sum(p_i)`**.

## Worked example

Drive a heavy load `C_L` that is `H = 81` times larger than a minimum inverter input (`G = 1, B = 1, p_inv = 1`, ideal logical-effort model):

- **Single giant inverter** (`N = 1`): `D_1 = 1 * 81 + 1 = 82.0 tau` (brutal!).
- **4-stage tapered inverter chain** (`N = 4`): optimal stage ratio **`f_opt = 81^(1/4) = 3.0`** (sizes `1 → 3 → 9 → 27`), yielding **`D_4 = 4 * 3.0 + 4 * 1.0 = 16.0 tau`** — **`5.1×` faster**!

In practice, wire capacitance and area/power overhead push optimal fanout slightly higher (`~3.6–4`, the famous `FO4` benchmark rule of thumb).

## Misconceptions

- Believing making a logic gate infinitely wide keeps making a path faster. Widening a gate speeds up *its own output* (`h` shrinks), **but makes its input cap heavier for the previous stage** — optimal delay balances both sides!
- Forgetting that `g_nor2 = 5/3 > g_nand2 = 4/3` in standard CMOS (because series PMOS mobility is lower than NMOS), which is why standard-cell libraries prefer NAND-rich cones on critical paths.

## Checkpoint

In a 3-stage inverter chain (`G = 1, B = 1, p_inv = 1`) driving electrical effort `H = 64`, what are the optimal stage effort `f_opt` and total normalized delay `D_min`? (Answer: `f_opt = 64^(1/3) = 4.0`, `D_min = 3 * 4.0 + 3 * 1.0 = 15.0 tau`.)

## Frontier

Multi-`V_th` cell swapping, FinFET/GAA discrete fin-width sizing, and machine-learning-guided gate sizing optimize both `FO4` speed and leakage simultaneously across millions of instances.
