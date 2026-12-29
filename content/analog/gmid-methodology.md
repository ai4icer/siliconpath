---
id: analog.gmid-methodology
domain: analog
stage: 100
title_en: The gm/Id Design Methodology
title_zh: gm/Id 方法学与 Transistor Sizing
prereqs:
  - id: analog.single-stage-amplifiers
    type: hard
  - id: analog.ota-and-opamp
    type: soft
symbols:
  - symbol: g_m/I_D
    meaning: Transconductance efficiency
    unit: V^-1
  - symbol: I_D/W
    meaning: Current density (inversion level proxy)
    unit: A/m
  - symbol: f_T
    meaning: Intrinsic transit frequency
    unit: Hz
claims:
  - text: Choosing gm/Id and channel length L uniquely determines inversion level, intrinsic gain gm*ro, current density Id/W, and transit frequency f_T from pre-characterized PDK tables.
    evidence_refs: ["book:jespers-murmann-systematic-design-gmid"]
  - text: Moderate inversion (typically gm/Id ≈ 10-15 V^-1) balances power efficiency, intrinsic gain, and speed for most low-voltage CMOS analog stages.
    evidence_refs: ["book:jespers-murmann-systematic-design-gmid"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Trying to size a 28 nm or 5 nm transistor with textbook `mu_n*Cox` is like navigating a modern highway with a 1950s paper map — velocity saturation and short-channel effects warp every constant. The **`g_m/I_D` method** flips the workflow upside down: instead of guessing `W/L` and praying, you **simulate one unit transistor once** to build lookup curves indexed by `g_m/I_D` ("how much gain-per-amp efficiency do I want?") and `L`, then read `I_D/W`, `g_m*r_o`, and `f_T` directly off the chart!

## Model

Four universal normalized metrics (independent of `W` to first order):
1. **Efficiency** `g_m / I_D` (`V^-1`): equals `2 / V_ov` in long-channel strong inversion (`5–10 V^-1`), peaks near `1 / (n*V_T) ≈ 25–30 V^-1` in weak inversion.
2. **Intrinsic gain** `g_m * r_o`: rises with both `L` and `g_m / I_D`.
3. **Speed** `f_T ≈ g_m / (2*pi * C_gg)`: rises sharply as `g_m / I_D` drops toward strong inversion (and `L` shrinks).
4. **Current density** `I_D / W`: once target `g_m` is picked from noise/GBW specs, compute `I_D = g_m / (g_m/I_D)` and `W = I_D / (I_D/W)` in two lines — **zero iterations**!

## Worked example

Suppose an OTA input pair needs `g_m = 2.00 mS` (set by noise `2.35 nV/sqrt(Hz)` and `UGBW`):
- Strong inversion choice (`g_m/I_D = 10 V^-1`, `V_ov = 0.20 V`): requires `I_D = 2.00 mS / 10 = 200 uA`.
- Moderate inversion choice (`g_m/I_D = 18 V^-1`): requires `I_D = 2.00 mS / 18 = 111.1 uA` — **saving `44.4%` static power** while keeping `g_m` and thermal noise floor unchanged!
- The price: `W` increases significantly (since `I_D/W` drops), parasitic `C_gg` grows, and `f_T` decreases — trading speed and area for power efficiency.

## Misconceptions

- Believing `g_m/I_D` is only an academic trick. Production analog teams across ADC, PLL, RF, and PMIC groups rely on `g_m/I_D` lookup tables specifically because SPICE models hide exact `mu_eff` and `V_th` anyway.
- Pushing *every* transistor into weak inversion (`g_m/I_D > 20`). Input pairs love high `g_m/I_D`, whereas **current mirrors and active loads** want low `g_m/I_D` (`6–10 V^-1`) for better mismatch and lower load noise!

## Checkpoint

An amplifier stage requires `g_m = 2.00 mS`. If you shift its operating point from `g_m/I_D = 10 V^-1` to `g_m/I_D = 18 V^-1`, how much bias current `I_D` is needed, and what two device properties get worse as the tradeoff? (Answer: `I_D = 111.1 uA` (`44.4%` lower); gate width `W`/capacitance `C_gg` increases and transit frequency `f_T` decreases.)

## Frontier

Automated analog sizing flows combine pre-built multi-corner `g_m/I_D` Python/MATLAB lookup tables with constrained optimization (PVT + Monte Carlo) so first-pass transistor dimensions hit target specs within a single simulation iteration.
