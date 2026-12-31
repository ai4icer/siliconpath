---
id: digital.static-timing-analysis
domain: digital
stage: 10
title_en: "Static Timing Analysis: Setup, Hold, and Slack"
title_zh: "STA 静态时序分析：Setup、Hold 与 Slack"
prereqs:
  - id: digital.cmos-inverter-delay
    type: hard
symbols:
  - symbol: T_clk
    meaning: "Clock period"
    unit: "s"
  - symbol: Slack
    meaning: "Timing margin (positive = pass)"
    unit: "s"
  - symbol: t_skew
    meaning: "Clock arrival difference (t_cap - t_launch)"
    unit: "s"
claims:
  - text: "Setup slack requires data to arrive before the next capture clock edge minus setup time and clock uncertainty, so slowing f_clk can fix setup violations."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
  - text: "Hold slack checks the same clock edge and is independent of clock period T_clk, so hold violations require delay padding rather than slowing the clock."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Picture a baton handoff between two sprinters running around a track every `1000 ps`:
- **Setup violation**: the first runner arrives too *late* — the second runner already grabbed empty air on the next clock edge. Solution: slow the track beat (`T_clk` bigger) or shorten the logic path!
- **Hold violation**: the first runner sprints *so fast* on the very same beat that they shove the **new** baton into the receiver's hand while the receiver is still trying to close their fingers on the **old** one! Slowing the clock does nothing — you must add delay buffers!

## Model

Let clock skew be `t_skew = t_capture - t_launch` (positive skew helps setup, hurts hold; negative skew hurts setup, helps hold):

- **Setup (max-path) constraint**:
  `Slack_setup = (T_clk + t_skew - t_jitter) - (t_cq,max + t_comb,max + t_setup) >= 0`
- **Hold (min-path) constraint** (same clock edge — **`T_clk` cancels out!**):
  `Slack_hold = (t_cq,min + t_comb,min) - (t_skew + t_jitter + t_hold) >= 0`

Static Timing Analysis (STA) checks every launch-to-capture path across all corners mathematically without needing exhaustive simulation vectors.

## Worked example

Evaluate a `1.0 GHz` synchronous path (`T_clk = 1000 ps`, simplified ideal-wire STA model): `t_cq,max = 80 ps`, `t_comb,max = 760 ps`, `t_setup = 50 ps`, cycle-to-cycle `t_jitter = 30 ps`, and adverse skew `t_skew = -40 ps` (capture clock arrives `40 ps` early):

- Required arrival time: `1000 + (-40) - 30 = 930 ps`.
- Data arrival time: `80 + 760 + 50 = 890 ps`.
- **`Slack_setup = 930 - 890 = +40 ps`** (passes with `40 ps` margin!).

If a chip comes back from the fab failing **hold** instead, cutting the clock from `1.0 GHz` to `10 MHz` will **still fail** because `T_clk` never appears in `Slack_hold`.

## Misconceptions

- Thinking you can rescue a post-silicon hold failure by lowering the system clock frequency. Only **setup** failures vanish when `T_clk` grows; hold failures brick silicon unless patched by supply/body-bias tweaks or metal ECO!
- Checking setup only at `SS/hot` and hold only at `FF/cold`. At advanced FinFET nodes (`temperature inversion`), `SS/cold` can actually be the worst setup corner!

## Checkpoint

A flip-flop path has `t_cq,min = 40 ps`, `t_comb,min = 20 ps`, `t_hold = 25 ps`, `t_jitter = 15 ps`, and positive skew `t_skew = +30 ps`. Compute `Slack_hold` and state pass or fail. (Answer: `(40 + 20) - (30 + 15 + 25) = 60 - 70 = -10 ps` — **FAIL** by `10 ps`!)

## Frontier

Graph-based and path-based Parametric On-Chip Variation (POCV) and machine-learning-accelerated STA sign off billions of timing arcs across dozens of process/voltage/temperature corners.
