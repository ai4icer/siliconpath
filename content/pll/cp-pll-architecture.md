---
id: pll.cp-pll-architecture
domain: pll
stage: 10
title_en: Charge-Pump PLL Architecture
title_zh: Charge-Pump PLL (CP-PLL) 架构
prereqs:
  - id: pll.loop-dynamics-stability
    type: hard
symbols:
  - symbol: I_cp
    meaning: Charge-pump current magnitude
    unit: A
  - symbol: R_p
    meaning: Series damping resistor in the loop filter
    unit: ohm
  - symbol: C_p
    meaning: Main integrating capacitor in the loop filter
    unit: F
claims:
  - text: A charge pump converts digital PFD pulses into current packets that integrate onto a passive filter network, providing wide locking range with a zero-frequency pole.
    evidence_refs: ["book:razavi-design-of-cmos-plls", "book:gardner-phaselock-techniques"]
  - text: Current mismatch, charge injection, and clock feedthrough in the charge pump generate reference spurs and static phase offset near lock.
    evidence_refs: ["book:best-phase-locked-loops"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A charge-pump PLL bridges digital phase comparisons and analog VCO tuning using switched current sources and a passive capacitor network. Instead of relying on a finite-gain op-amp integrator, current pulses charge and discharge capacitors directly, allowing the loop filter to set both a pole at the origin and a stabilizing zero.

## Model

In a standard charge-pump PLL, the PFD drives UP and DN switches connected to currents of magnitude I_cp feeding an impedance Z(s). The classic type-II loop uses a series resistor R_p and capacitor C_p, usually with a smaller high-frequency smoothing capacitor C_s in parallel — which raises the loop to third order. The resistor-capacitor branch creates a stabilizing zero at omega_z = 1 / (R_p * C_p), while C_s attenuates voltage steps at the reference rate.

## Worked example

Suppose a charge pump has I_cp = 100 uA and the main filter branch uses R_p = 10 kohm and C_p = 100 pF. The zero frequency is omega_z = 1 / (R_p * C_p) = 1 / (1e4 * 1e-10) = 1e6 rad/s, or f_z = 1e6 / (2*pi) ≈ 159 kHz. If C_p increases to 200 pF with R_p unchanged, f_z shifts down to approximately 79.6 kHz.

## Misconceptions

A common misconception is that a charge-pump PLL has zero static phase error under all non-idealities. Mismatch between UP and DN currents, switch charge injection, or VCO gate leakage forces a non-zero average phase offset so net charge per cycle balances to zero. Another error is making the auxiliary capacitor C_s too large, which adds phase lag near crossover and erodes stability.

## Checkpoint

How does the resistor R_p help stabilize a charge-pump PLL that includes a main integrating capacitor C_p? What happens to reference spurs when UP and DN currents are mismatched?

## Frontier

Low-voltage CMOS nodes shrink headroom for cascode current mirrors in charge pumps, making compliance voltage and current matching harder to maintain. Active current-steering charge pumps, replica biasing, and digital calibration are widely used to preserve spur performance at low supply voltages.
