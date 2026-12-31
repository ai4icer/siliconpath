---
id: rf.noise-figure-friis
domain: rf
stage: 10
title_en: "Noise Figure and Friis Cascade Budget"
title_zh: Noise Figure 与 Friis 级联预算
prereqs:
  - id: rf.impedance-matching-smith
    type: hard
  - id: analog.noise-in-analog
    type: soft
symbols:
  - symbol: F
    meaning: "Linear noise factor"
    unit: "dimensionless"
  - symbol: NF
    meaning: "Noise figure in decibels"
    unit: "dB"
  - symbol: G_1
    meaning: "Stage 1 available power gain"
    unit: "dB"
claims:
  - text: "Friis' formula shows that the first stage dominates cascaded noise figure while later-stage noise is divided by preceding power gain."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "A passive matched attenuator at physical temperature T_0 has noise factor equal to its power loss (NF = Loss in dB)."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

A quiet microphone followed by a clean preamp captures a whisper even if the downstream recorder is mildly noisy. Put a muffled pad or noisy mixer in front of the preamp, though, and no amount of downstream gain can ever separate the whisper from the added hiss.

## Model

The noise factor `F` compares input SNR to output SNR (linear ratio, `F >= 1`), and `NF = 10*log10(F)`. For a cascade of matched blocks with linear noise factors `F_i` and available power gains `G_i` (all referenced to `T_0 = 290 K`):

`F_tot = F_1 + (F_2 - 1) / G_1 + (F_3 - 1) / (G_1 * G_2) + ...`

Crucially, any passive lossy element (filter, switch, balun, cable) at `T_0` with loss `L > 1` (`G_1 = 1/L`) adds `F_1 = L`, so `NF_1 = Loss_dB` **and** its attenuation directly multiplies the effective noise factor of every following stage.

## Worked example

Consider a typical RX chain (matched `50 Ohm`, `T = 290 K`): front-end passive filter loss `1.5 dB` (`F_1 = 1.413`, `G_1 = 0.708`), LNA (`NF_2 = 2.0 dB → F_2 = 1.585`, `G_2 = 16.0 dB → 39.81`), and Mixer (`NF_3 = 11.0 dB → F_3 = 12.59`). Applying Friis:

- Stage 1 (filter): `1.413`
- Stage 2 (LNA): `(1.585 - 1) / 0.708 = 0.826`
- Stage 3 (Mixer): `(12.59 - 1) / (0.708 * 39.81) = 0.411`

Total `F_tot = 2.650` → **`NF_tot = 10*log10(2.650) = 4.23 dB`**. Notice that a `1.5 dB` filter in front of a `2.0 dB` LNA does not just add `1.5 dB` — it pushes the pair alone to `3.50 dB` (`10*log10(1.413 + 0.826)`), and the mixer adds another `0.73 dB`!

## Misconceptions

- Adding decibel noise figures directly (`1.5 + 2.0 + 11.0 = 14.5 dB`). Friis works strictly in **linear power ratios**, never in `dB`.
- Forgetting that excessive LNA gain to crush mixer `NF` simultaneously amplifies blockers hitting the mixer and ruins cascaded `IIP3`.

## Checkpoint

If a `2.0 dB` passive switch precedes a `3.0 dB` LNA (with no other stages), what is the exact cascaded noise figure? (Answer: `NF_tot = 2.0 + 3.0 = 5.0 dB`, because `F_tot = L + (F_2 - 1)*L = L*F_2`, which adds in `dB`!)

## Frontier

Noise-canceling wideband LNAs and mixer-first passive receivers break traditional narrowband Friis tradeoffs by pushing filtering closer to the antenna while managing blocker rejection without external SAW filters.
