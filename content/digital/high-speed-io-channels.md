---
id: digital.high-speed-io-channels
domain: digital
stage: 50
title_en: "High-Speed Channel Loss, ISI, and Pulse Response"
title_zh: 高速 Channel 损耗、ISI 与 Pulse Response
prereqs:
  - id: digital.interconnect-rc-crosstalk
    type: hard
symbols:
  - symbol: UI
    meaning: "Unit interval (1 / data rate)"
    unit: "s"
  - symbol: f_Nyq
    meaning: "Nyquist frequency for NRZ (R_b / 2)"
    unit: "Hz"
  - symbol: h_k
    meaning: "Sampled pulse-response cursors"
    unit: "V"
claims:
  - text: "High-speed PCB/package channels attenuate high frequencies via skin-effect and dielectric losses, smearing single-bit pulses into inter-symbol interference (ISI)."
    evidence_refs: ["book:weste-harris-cmos-vlsi-design", "book:razavi-design-of-cmos-plls"]
  - text: "Worst-case antipodal vertical eye opening equals 2*(h_0 - sum_{k!=0} |h_k|), closing completely when total ISI cursors exceed the main cursor h_0."
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Shout a rapid-fire tongue twister down a long stone hallway: each syllable echoes forward and smears right on top of the next syllable until every word blurs into mush! On a high-speed copper trace (`10–112 Gb/s`), skin effect and dielectric loss attenuate high frequencies sharply, stretching each sharp square bit (`1 UI` wide) into a sluggish smeared pulse whose tail **crashes into neighboring bits** — creating **Inter-Symbol Interference (ISI)** and slamming the eye diagram shut!

## Model

For NRZ (`2`-level) signaling at bit rate `R_b`:

- Unit interval: **`UI = 1 / R_b`**
- Fundamental Nyquist frequency (alternating `1010...`): **`f_Nyq = R_b / 2`**

Sending a single isolated `1-UI` pulse through a linear channel yields the **single-bit pulse response**, sampled every `UI` into:
- Main cursor **`h_0`** (desired bit),
- Pre-cursor **`h_-1, h_-2, ...`** (energy ahead of the main peak),
- Post-cursors **`h_1, h_2, ...`** (long sluggish tail).

For symmetric `±1` signaling, worst-case noise-free vertical **eye height** is:

**`EH_wc = 2 * (h_0 - sum_{k != 0} |h_k|)`**  (closes completely if `sum |h_k| >= h_0`!).

## Worked example

Evaluate a `28 Gb/s` NRZ link (`UI = 1 / 28e9 = 35.7 ps`, `f_Nyq = 14.0 GHz`, linear channel model) with sampled pulse-response cursors (scaled to `±1` input): `h_0 = 0.28 V`, `h_-1 = 0.04 V`, `h_1 = 0.11 V`, `h_2 = 0.05 V` (higher terms negligible).

- Sum of absolute ISI cursors: `|0.04| + |0.11| + |0.05| = 0.20 V`.
- Worst-case vertical eye opening: **`EH_wc = 2 * (0.28 - 0.20) = 0.16 Vpp`** (barely `160 mVpp` out of a much larger launch swing!).
- If `h_1` rose to `0.19 V` (heavier channel loss), total ISI would hit `0.28 V` and the eye would **collapse completely to `0 V`** without equalization!

## Misconceptions

- Blaming a closed high-speed eye diagram purely on random thermal noise. Most multi-gigabit copper eyes close primarily from **deterministic ISI**, reflections, and crosstalk — which equalization *can* systematically undo!
- Measuring only DC continuity of a PCB trace. A trace with `0.5 Ohm` DC resistance can still suffer `20–30 dB` insertion loss at `14–28 GHz`!

## Checkpoint

A `±1` NRZ channel has main cursor `h_0 = 0.30 V`, pre-cursor `h_-1 = 0.03 V`, and post-cursors `h_1 = 0.12 V, h_2 = 0.04 V`. What is the worst-case vertical eye height `EH_wc`? (Answer: `2 * (0.30 - (0.03 + 0.12 + 0.04)) = 2 * 0.11 = 0.22 Vpp`.)

## Frontier

At `112–224 Gb/s` per lane, SerDes links move from NRZ to `PAM-4` (cutting `f_Nyq` in half at the cost of `9.5 dB` SNR penalty), pairing ADC-based DSP equalizers with ultra-low-loss twinax and co-packaged optics.
