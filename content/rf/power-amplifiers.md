---
id: rf.power-amplifiers
domain: rf
stage: 50
title_en: "RF Power Amplifiers: Classes, Efficiency, and Load-Pull"
title_zh: "RF PA：工作类别、效率与 Load-Pull"
prereqs:
  - id: rf.linearity-hd-iip3
    type: hard
  - id: rf.passive-rlc-onchip
    type: hard
symbols:
  - symbol: eta_D
    meaning: "Drain efficiency"
    unit: "%"
  - symbol: PAE
    meaning: "Power-added efficiency"
    unit: "%"
  - symbol: R_opt
    meaning: "Optimal load-line resistance"
    unit: "Ohm"
claims:
  - text: "Power-added efficiency accounts for input drive power via PAE = (P_out - P_in) / P_DC, penalizing low-gain stages."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "Ideal Class-A achieves 50% peak drain efficiency while Class-B reaches pi/4 (~78.5%), both dropping sharply under output power back-off."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

An LNA handles picowatts carefully like a jeweler; a Power Amplifier (PA) shoves hundreds of milliwatts to watts into an antenna while trying not to drain the battery or roast the die. Efficiency demands minimizing the overlap between drain voltage and drain current — either by shrinking conduction angle (Class-A → AB → B → C) or turning the transistor into a clean switch (Class-D/E/F).

## Model

Two efficiency metrics govern every PA datasheet:

- **Drain efficiency**: `eta_D = P_out / P_DC`
- **Power-added efficiency**: `PAE = (P_out - P_in) / P_DC = eta_D * (1 - 1/G)`

With supply `V_DD` and knee voltage `V_k` (`V_max = V_DD - V_k`), delivering peak RF power `P_out` through a tuned load requires load-line resistance:

`R_opt = V_max^2 / (2 * P_out)`

Notice how low `R_opt` becomes on scaled low-voltage CMOS — requiring an impedance-transforming balun or matching network to step `50 Ohm` down to a few ohms! Under ideal conditions (zero knee, tuned harmonic short): Class-A peaks at `50%`, Class-B at `pi/4 ≈ 78.5%`, and falls linearly with voltage envelope (`eta_B = (pi/4) * (V_out / V_DD)`), so at `6 dB` power back-off (`V_out = V_DD / 2`) Class-B drops to `39.3%`.

## Worked example

A CMOS PA stage operates from `V_DD = 1.8 V` with knee voltage `V_k = 0.2 V` (`V_max = 1.6 V`), targeting `P_out = +23.0 dBm` (`200 mW`) (simplified single-ended load-line estimate):

- Optimal load resistance: **`R_opt = 1.6^2 / (2 * 0.200) = 6.4 Ohm`** (must transform down from `50 Ohm` via a ~`7.8:1` network!).
- If input drive `P_in = 10 mW` (`G = 13.0 dB`) and DC supply draws `P_DC = 480 mW`:
  - **`eta_D = 200 / 480 = 41.7%`**
  - **`PAE = (200 - 10) / 480 = 39.6%`**

## Misconceptions

- Matching a PA for conjugate maximum *small-signal* gain (`S_22*`) instead of large-signal **load-pull `R_opt`**. Small-signal matching hits voltage swing or current limits far below rated output power!
- Ignoring peak-to-average power ratio (PAPR). Modern OFDM/5G waveforms carry `6–10 dB` PAPR, meaning a PA runs at back-off most of the time — where **average efficiency**, not peak saturated efficiency, dictates battery life.

## Checkpoint

An ideal Class-B PA peaks at `78.5%` efficiency at full swing. What is its efficiency at `6 dB` power back-off (half the output voltage swing)? (Answer: `78.5% / 2 = 39.3%`.)

## Frontier

Doherty active load modulation, envelope tracking (ET), and outphasing/digital-polar transmitters flatten the efficiency curve across `6–12 dB` of OFDM back-off while meeting stringent EVM masks with DPD.
