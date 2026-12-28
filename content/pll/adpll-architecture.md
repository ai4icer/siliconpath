---
id: pll.adpll-architecture
domain: pll
stage: 50
title_en: All-Digital PLL Architecture
title_zh: 全数字 PLL 架构
prereqs:
  - id: pll.loop-dynamics-stability
    type: hard
symbols:
  - symbol: phi_e[k]
    meaning: Discrete-time phase error at reference sample k
    unit: rad
  - symbol: K_p
    meaning: Proportional digital loop gain
    unit: dimensionless
  - symbol: K_i
    meaning: Integral digital loop gain
    unit: dimensionless
claims:
  - text: An all-digital PLL replaces analog charge pumps and large capacitors with time-to-digital phase quantization, a digital loop filter, and a digitally controlled oscillator.
    evidence_refs: ["paper:staszewski-2005-all-digital-pll", "book:razavi-design-of-cmos-plls"]
  - text: Discrete-time operation sampled at the reference clock introduces sampling delay that constrains stable loop bandwidth relative to the reference frequency.
    evidence_refs: ["book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Analog charge-pump PLLs rely on large loop-filter capacitors and analog current sources that occupy significant silicon area and suffer from leakage and process variation. An all-digital PLL moves loop filtering and control into the digital domain. Phase difference is digitized at each reference edge, processed by a digital filter, and used to set discrete frequency steps on a digitally controlled oscillator.

## Model

At reference sample index k, a time-to-digital converter measures phase error phi_e[k] between reference and retimed feedback edges. A discrete-time proportional-integral loop filter computes a tuning word u[k] = K_p * phi_e[k] + K_i * sum(phi_e[m]), which drives a digitally controlled oscillator whose frequency steps in discrete increments. Because updates occur once per reference period T_ref = 1/f_ref, sampled-data phase lag limits loop bandwidth compared with continuous-time designs.

## Worked example

Suppose an ADPLL operates at f_ref = 40 MHz, so T_ref = 25 ns. Over four consecutive cycles, measured phase errors are 0.04, 0.02, 0.01, and 0.00 rad, with K_p = 50 and K_i = 10. The cumulative sum at index 3 is 0.04 + 0.02 + 0.01 + 0.00 = 0.07 rad. Thus u[3] = 50*0.00 + 10*0.07 = 0.70, showing how the integral term stays positive even after instantaneous phase error reaches zero.

## Misconceptions

Beginners often think replacing analog blocks with digital logic automatically removes all analog noise. In fact, DCO supply/thermal noise and TDC quantization/jitter still limit phase noise, and discrete tuning steps introduce quantization effects. Another mistake is ignoring reference-rate sampling delay when choosing large digital loop gains.

## Checkpoint

Why does the integral term in a digital loop filter remain non-zero even when the current phase error sample is zero? What sets the maximum stable loop bandwidth relative to f_ref?

## Frontier

Synthesizable ADPLLs, low-power IoT clocking, and digital calibration of DCO step nonlinearity remain central areas of research and production design.
