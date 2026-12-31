---
id: digital.clock-tree-cdc
domain: digital
stage: 10
title_en: "Clock Tree Synthesis, Jitter, and Clock-Domain Crossing"
title_zh: CTS 时钟树、Skew/Jitter 与 CDC
prereqs:
  - id: digital.static-timing-analysis
    type: hard
  - id: pll.phase-noise-and-jitter
    type: soft
symbols:
  - symbol: MTBF
    meaning: "Mean time between synchronizer failures"
    unit: "s"
  - symbol: tau_m
    meaning: "Flip-flop metastability resolution constant"
    unit: "s"
  - symbol: T_res
    meaning: "Available metastability settling window"
    unit: "s"
claims:
  - text: "Two-flip-flop synchronizer MTBF grows exponentially with resolution time T_res via exp(T_res / tau_m) / (T_0 * f_clk * f_data)."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
  - text: "Multi-bit buses crossing asynchronous clock domains require handshake or Gray-coded async FIFOs rather than parallel 2-FF synchronizers."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Balancing a single flip-flop on the knife-edge between `0` and `1` is like balancing a coin upright on its rim: eventually it falls one way or the other, *but you never know how long it will wobble*! Whenever a signal jumps from one PLL clock domain to an unrelated clock domain (CDC), it inevitably violates setup/hold — so we give it a quiet extra cycle inside a **2-FF synchronizer** to finish wobbling before logic reads it.

## Model

A **Clock Tree (CTS)** distributes the PLL output (e.g., H-tree / mesh) to millions of sequential sinks with controlled insertion latency, minimal skew, sharp transition times, and low dynamic power (often `30–40%` of total chip switching power!).

When a single-bit signal crosses asynchronously into domain `f_clk` at transition rate `f_data`, the **Mean Time Between Failures (MTBF)** of a synchronizer with settling window `T_res` is:

`MTBF = exp(T_res / tau_m) / (T_0 * f_clk * f_data)`

where `tau_m` is the flip-flop latch regeneration time constant (`1 / (g_m / C_eff)`-like) and `T_0` is the asymptotic aperture window.

## Worked example

Evaluate a 2-FF synchronizer (model parameters, `f_clk = 500 MHz → T_clk = 2000 ps`, `f_data = 50 MHz`, `tau_m = 40 ps`, `T_0 = 20 ps`):

- **Clean full-cycle settling** (`T_res = 1840 ps`, leaving `160 ps` for `t_cq + t_setup`):
  `T_res / tau_m = 46` → `exp(46) = 9.50e19` → **`MTBF ≈ 1.90e14 s` (~`6.0 million years`!)**
- **Crowded combinational logic placed between FF1 and FF2** (`T_res = 400 ps`):
  `T_res / tau_m = 10` → `exp(10) = 2.20e4` → **`MTBF ≈ 0.044 s`** (crashes **22 times every second**!).

## Misconceptions

- Putting `2-FF` synchronizers on every wire of a parallel multi-bit data bus (`0111 → 1000`). Different wire delays cause some bits to flip early and others late, latching bogus transient values (`1111` or `0000`)! Always use **Gray-code pointers + asynchronous FIFO** or a req/ack handshake.
- Inserting combinational logic between FF1 and FF2 of a synchronizer, destroying `T_res` and collapsing MTBF by twelve orders of magnitude!

## Checkpoint

Why does a Gray-code counter safely cross an asynchronous clock domain inside an async FIFO while a standard binary counter does not? (Answer: Adjacent Gray-code states differ by **only 1 bit**, so a missed/uncertain transition can only resolve to either the old count or the new count — never a corrupted intermediate value.)

## Frontier

Resonant clock meshes, adaptive useful-skew CTS, and automated formal CDC/RDC verification engines keep gigahertz multi-domain SoCs free of rare field-only metastability hangs.
