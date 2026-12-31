---
id: digital.cdr-link-clocking
domain: digital
stage: 50
title_en: "Clock and Data Recovery, Jitter Transfer, and Jitter Tolerance"
title_zh: CDR 时钟数据恢复、JTRAN 与 JTOL
prereqs:
  - id: digital.serdes-equalization
    type: hard
  - id: pll.loop-dynamics-stability
    type: soft
  - id: pll.loop-bandwidth-tradeoff
    type: soft
symbols:
  - symbol: f_CDR
    meaning: "CDR loop bandwidth"
    unit: "Hz"
  - symbol: TJ
    meaning: "Total jitter at target BER"
    unit: "s"
  - symbol: JTOL
    meaning: "Jitter tolerance"
    unit: "UI_pp"
claims:
  - text: "At BER = 10^-12, dual-Dirac total jitter equals TJ = DJ + 14.06 * RJ_rms."
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
  - text: "CDR bandwidth trades off low-frequency jitter tracking (higher JTOL) against high-frequency jitter filtering (lower jitter peaking)."
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

A SerDes link sends *data only* — no separate clock wire! Like a drummer tapping along to a guitarist's strumming, a **Clock and Data Recovery (CDR)** circuit watches the incoming data edges, nudges an internal VCO/PI phase until its sampling tick lands dead center inside the open eye, and tracks slow wander while ignoring frantic high-frequency jitter!

## Model

Unlike a PLL driven by a steady periodic clock, a CDR relies on a **bang-bang (Alexander) or linear (Hogge) phase detector** that updates only when data transitions occur.

1. **Dual-Dirac Total Jitter** at `BER = 10^-12` (`Q ≈ 7.03` sigma on each edge, `2Q = 14.06`):
   **`TJ = DJ + 14.06 * RJ_rms`**
   Horizontal eye margin = `1 UI - TJ` (must stay positive with margin for sampler setup/hold!).
2. **CDR Bandwidth Tradeoff**:
   - **Below `f_CDR`**: recovered clock tracks incoming data wander → high **Jitter Tolerance (JTOL)**!
   - **Above `f_CDR`**: CDR ignores noisy input transitions → low **Jitter Transfer (JTRAN)** & low peaking (often `<= 0.1 dB`).

## Worked example

Check the horizontal timing budget of a `25 Gb/s` NRZ link (`1 UI = 40.0 ps`) at target **`BER = 10^-12`** (model budget, `RJ_rms` integrated over `100 kHz–20 MHz` or specified link band):

- Deterministic jitter `DJ = 14.0 ps`, random jitter `RJ_rms = 0.80 ps`.
- Total jitter: **`TJ = 14.0 + 14.06 * 0.80 = 25.25 ps`** (**`0.631 UI`**).
- Remaining horizontal eye opening: **`40.0 - 25.25 = 14.75 ps`** (**`0.369 UI`**).

Notice how fiercely `RJ_rms` gets multiplied (`14.06×`!): shaving just `0.20 ps` of PLL random jitter buys back `2.81 ps` (`7%` of a UI!) of horizontal margin!

## Misconceptions

- Confusing deterministic jitter (`DJ`, bounded — ISI, duty-cycle distortion, periodic supply spurs) with Gaussian random jitter (`RJ`, unbounded tail!). `DJ` adds linearly; `RJ` grows with `sqrt(sum)` and gets multiplied by **`14.06`** at `BER = 10^-12`!
- Expecting a CDR to track rapid `50 MHz` jitter *and* keep output clock clean simultaneously — just like a PLL, the CDR bandwidth splits tracking from filtering.

## Checkpoint

If a `10 Gb/s` link (`1 UI = 100 ps`) has `DJ = 20 ps` and `RJ_rms = 2.0 ps`, what is `TJ` at `BER = 10^-12` and how much horizontal eye margin remains? (Answer: `TJ = 20 + 14.06 * 2.0 = 48.1 ps`, leaving `100 - 48.1 = 51.9 ps` = `0.519 UI`.)

## Frontier

Digital Baud-rate Mueller-Müller CDRs (MM-CDR) eliminate extra edge samplers at `112+ Gb/s`, saving power and co-adapting seamlessly alongside DSP equalizers.
