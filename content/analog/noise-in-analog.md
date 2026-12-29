---
id: analog.noise-in-analog
domain: analog
stage: 10
title_en: Noise Analysis and Input-Referred Noise
title_zh: 模拟噪声分析与 Input-Referred Noise
prereqs:
  - id: analog.single-stage-amplifiers
    type: hard
symbols:
  - symbol: v_n,in
    meaning: Input-referred noise voltage spectral density
    unit: V/sqrt(Hz)
  - symbol: gamma
    meaning: MOS thermal noise excess factor
    unit: dimensionless
  - symbol: f_c
    meaning: Flicker noise corner frequency
    unit: Hz
claims:
  - text: A MOSFET channel generates thermal noise current PSD 4*k*T*gamma*g_m (gamma ≈ 2/3 long-channel, larger in short-channel devices) plus 1/f flicker noise inversely proportional to W*L.
    evidence_refs: ["book:razavi-design-of-analog-cmos-ics"]
  - text: Dividing output noise by the square of voltage gain yields input-referred noise, allowing fair SNR comparison directly against the input signal amplitude.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath M3, pending cross-model and human domain review."
---

## Intuition

Every resistor jiggles with random thermal electron motion, and every transistor adds channel thermal hiss plus slow `1/f` trap-release rumble. Output noise alone cannot tell you if an amplifier is "quiet" — a huge gain makes output noise look huge even when the amplifier is excellent. Dividing output noise back to the input (`input-referred noise`) puts noise and your tiny input signal on the exact same ruler.

## Model

One-sided power spectral densities at temperature `T` (Kelvin; `k*T ≈ 4.14e-21 J` at `300 K`):
- Resistor thermal noise: `S_v,R = 4*k*T*R` (`V^2/Hz`), or `S_i,R = 4*k*T / R` (`A^2/Hz`).
- MOSFET channel thermal noise: `S_i,d = 4*k*T*gamma*g_m` (`gamma ≈ 2/3` long-channel saturation; commonly `1.0–1.5` in deep submicron).
- MOSFET `1/f` flicker noise: `S_v,f = K / (Cox * W * L * f)`.
- **Input-referred noise of a CS stage** with active current-source load (`g_m2`):
  `S_v,in = 4*k*T*gamma * (1/g_m1 + g_m2 / g_m1^2)`.
  Notice the classic analog rule: **input transistor wants high `g_m1`, active load wants low `g_m2` (larger `V_ov2`)**.
- Total RMS noise over noise bandwidth `BW_n` (for first-order LP pole `f_p`, `BW_n = (pi/2) * f_p`): `v_n,rms = sqrt(integral S_v,in(f) df)`.

## Worked example

At `T = 300 K` with our reference NMOS (`g_m1 = 2.00 mS`, `gamma = 2/3`, ideal noiseless load):
- Channel current noise: `S_i,d = 4 * 4.142e-21 * (2/3) * 2.0e-3 = 2.209e-23 A^2/Hz`.
- Input-referred voltage noise: `v_n,in = sqrt(S_i,d) / g_m1 = sqrt(4*k*T*gamma / g_m1) = 2.35 nV/sqrt(Hz)`.
- Over a `1 MHz` flat bandwidth, `v_n,rms = 2.35 nV * sqrt(1e6) = 2.35 uV_rms` (equivalent to a `~333 Ohm` resistor's thermal noise!). Adding a noisy active load with `g_m2 = g_m1` doubles power (`+3 dB`), raising `v_n,in` to `3.33 nV/sqrt(Hz)`.

## Misconceptions

- Summing uncorrelated noise voltages linearly (`v1 + v2`) instead of in power (`sqrt(v1^2 + v2^2)`).
- Believing a cascode device significantly increases thermal noise. At low-to-medium frequencies, its source sees high impedance `r_o1`, so its own drain noise circulates locally and contributes very little to the output!

## Checkpoint

In a CS amplifier with active current-source load, keeping `g_m1` fixed, how should you adjust the **load transistor's** `V_ov2` (`g_m2/I_D`) to lower total input-referred thermal noise? (Answer: Increase `V_ov2` — lowering `g_m2` for the same bias current `I_D` — because the load contributes `g_m2 / g_m1^2` to `S_v,in`.)

## Frontier

Precision sensor front ends combine PMOS input pairs (historically lower `1/f` noise in many bulk CMOS nodes) with large gate area, chopping, or auto-zeroing to push `f_c` below `10 Hz`, reaching sub-`1 nV/sqrt(Hz)` noise floors inside milliwatt budgets.
