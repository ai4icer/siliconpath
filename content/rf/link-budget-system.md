---
id: rf.link-budget-system
domain: rf
stage: 100
title_en: "RF Link Budget, EVM, and End-to-End Co-Design"
title_zh: RF Link Budget、EVM 与系统协同
prereqs:
  - id: rf.transceiver-architectures
    type: hard
  - id: rf.power-amplifiers
    type: hard
symbols:
  - symbol: FSPL
    meaning: "Free-space path loss"
    unit: "dB"
  - symbol: EVM
    meaning: "Error vector magnitude"
    unit: "%"
  - symbol: IIP3_tot
    meaning: "Cascaded input IIP3"
    unit: "dBm"
claims:
  - text: "Cascaded IIP3 degrades sharply with preceding gain via 1/P_IIP3,tot = 1/P_IIP3,1 + G_1/P_IIP3,2 (uncorrelated worst-case power sum)."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "System EVM sums uncorrelated impairments in power: SNR, integrated LO phase error, PA nonlinearity, and I/Q imbalance."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Every RF spec sits on a seesaw. Turning up LNA gain crushes the mixer's noise figure (Friis wins!) — **at the exact cost of driving the mixer into third-order distortion (`IIP3` crashes!)**. A system architect balances the entire budget end-to-end: antenna → path loss → RX sensitivity/linearity → PLL phase error → ADC quantization → TX PA EVM.

## Model

1. **Cascaded IIP3** (uncorrelated linear-power approximation, all `P_IIP3` in `mW` and gain `G_1` linear):
   `1 / P_IIP3,tot = 1 / P_IIP3,1 + G_1 / P_IIP3,2 + (G_1 * G_2) / P_IIP3,3 + ...`
   (Coherent worst-case uses voltage amplitudes `1/A^2`; power sum above is standard uncorrelated budget shorthand.)
2. **Free-space path loss**: `FSPL = 20*log10(d) + 20*log10(f) - 147.55` (`d` in meters, `f` in `Hz`).
3. **EVM budget** (RMS sum of uncorrelated sources):
   `EVM_tot^2 = EVM_SNR^2 + EVM_PN^2 + EVM_IQ^2 + EVM_PA^2`
   where `EVM_SNR = 10^(-SNR/20)` and integrated LO phase error `phi_rms` (radians) contributes `EVM_PN ≈ phi_rms`.

## Worked example

First compute cascaded `IIP3` for an LNA (`G_1 = 15.0 dB → 31.62`, `IIP3_1 = 0 dBm → 1.0 mW`) driving a Mixer (`IIP3_2 = +10.0 dBm → 10.0 mW`):

`1 / P_IIP3,tot = 1/1.0 + 31.62/10.0 = 4.162 mW^-1` → **`IIP3_tot = 10*log10(1/4.162) = -6.19 dBm`**. Even though the mixer alone is `+10 dBm`, the `15 dB` LNA gain makes the mixer dominate the cascade!

Now check a **64-QAM** EVM budget (`EVM_tot <= 5.62%`, i.e. `-25 dB`, model allocation): if PLL integrated rms phase error is `1.5 deg` (`0.02618 rad → 2.62%`, integration band e.g. `10 kHz–20 MHz`) and channel `SNR = 30 dB` (`3.16%`), the remaining PA + I/Q budget is `sqrt(5.62^2 - 2.62^2 - 3.16^2) = 3.84%` (`-28.3 dB`).

## Misconceptions

- Optimizing LNA `NF`, PLL jitter, and PA `PAE` in isolated silos. Saving `1 dB` on the LNA while forcing `+6 dB` harder linearity on the mixer often hurts total system power and chip area.
- Treating `EVM` terms as linearly additive percentages instead of root-sum-square (RSS) uncorrelated power errors.

## Checkpoint

In a two-stage cascade (LNA `G_1 = 10 dB`, `IIP3_1 = +5 dBm`; Mixer `IIP3_2 = +5 dBm`), which stage dominates the total `IIP3`? (Answer: The mixer! Its input-referred intercept is `5 - 10 = -5 dBm`, `10 dB` lower than the LNA.)

## Frontier

Full-chain behavioral co-simulation (Python / SystemVerilog-RNM / Envelope simulation) links RF front-ends, fractional-N PLLs, and DSP calibration loops before committing a single millimeter-wave mask.
