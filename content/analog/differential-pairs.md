---
id: analog.differential-pairs
domain: analog
stage: 10
title_en: Differential Pairs and Common-Mode Rejection
title_zh: 差分对与 CMRR
prereqs:
  - id: analog.single-stage-amplifiers
    type: hard
  - id: analog.current-mirrors
    type: hard
symbols:
  - symbol: A_dm
    meaning: Differential-mode voltage gain
    unit: V/V
  - symbol: A_cm
    meaning: Common-mode voltage gain
    unit: V/V
  - symbol: CMRR
    meaning: Common-mode rejection ratio
    unit: dB
claims:
  - text: A symmetric differential pair with ideal tail current source rejects common-mode input variations completely and yields differential gain -g_m * (R_D || r_o) via the half-circuit principle.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
  - text: Practical CMRR is bounded jointly by finite tail current-source impedance R_SS and resistor/transistor mismatch between the two halves.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Single-ended circuits measure voltage against "ground," which on a busy chip bounces constantly with digital switching noise. A differential pair puts two identical transistors side by side sharing one tail current `I_SS`: if both inputs jump up together (common-mode noise), the shared current cannot change, so the difference between outputs stays near zero. Only the **difference** between inputs steers current from one side to the other.

## Model

Assuming matched halves (`M1, M2`, each carrying `I_D = I_SS / 2`):
- **Differential half-circuit**: the shared source node is a virtual AC ground, so `|A_dm| = g_m * (R_D || r_o)` (for differential output `v_out1 - v_out2` over `v_in1 - v_in2`). With a current-mirror active load (5-T OTA), single-ended output gain is still `g_m * (r_on || r_op)`.
- **Common-mode half-circuit**: the tail resistance `R_SS` splits as `2*R_SS` per side. For a resistive load with mismatch `dR_D / R_D`:
  - `A_cm,dm-to-cm ≈ -R_D / (1/g_m + 2*R_SS) * (dR_D / R_D)` (simplified).
  - `CMRR = 20*log10(|A_dm / A_cm|)`.
- Input common-mode range (ICMR): `V_in,cm,min = V_ov,tail + V_GS1`, `V_in,cm,max = min(V_DD, V_out + V_th1)`.

## Worked example

Use a differential pair where each branch matches our reference NMOS (`I_SS = 400 uA`, `I_D = 200 uA/side`, `g_m = 2.00 mS`, `r_o = 50 kOhm`, resistive load `R_D = 3.0 kOhm`, tail mirror `R_SS = 50 kOhm`):
- Differential gain: `|A_dm| = 2.00 mS * (3k || 50k) = 5.66 V/V` (`15.1 dB`).
- Common-mode gain (purely single-ended output, ignoring mismatch): `|A_cm| ≈ R_D / (2*R_SS) = 3k / 100k = 0.030 V/V` (`-30.5 dB`).
- Single-ended CMRR: `15.1 - (-30.5) = 45.6 dB`. With a `1%` load resistor mismatch on a fully differential output, `CMRR` drops roughly to `20*log10(g_m * 2*R_SS / 0.01) = 86 dB` (idealized upper bound without `g_m` mismatch).

## Misconceptions

- Assuming a differential output automatically yields infinite CMRR regardless of matching. Transistor `V_th` and load mismatches convert common-mode wobble directly into differential error.
- Forgetting the **input-referred offset** `V_os ≈ sigma(V_th)` (~`2–3 mV` for a small pair), which sets the DC floor long before thermal noise matters.

## Checkpoint

In a symmetric differential pair, if you replace a simple tail current mirror (`R_SS = 50 kOhm`) with a cascode tail source (`R_SS = 5.1 MOhm`), by how many dB does the ideal common-mode rejection improve (neglecting device mismatch)? (Answer: `20*log10(5.1M / 50k) ≈ 40.2 dB` — though in real silicon, device mismatch caps achievable CMRR far earlier.)

## Frontier

Modern receivers and ADCs pair fully differential signal paths with common-mode feedback (CMFB) loops, chopper stabilization to eliminate `V_os` and `1/f` noise, and cross-quad common-centroid input-pair layouts to maintain `> 70–90 dB` CMRR across temperature.
