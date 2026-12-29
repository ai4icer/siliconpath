---
id: pll.digital-loop-filter
domain: pll
stage: 50
title_en: Digital Loop Filter Design
title_zh: DLF 数字环路滤波器
prereqs:
  - id: pll.adpll-architecture
    type: hard
symbols:
  - symbol: K_p
    meaning: Proportional path gain of the digital loop filter
    unit: dimensionless
  - symbol: K_i
    meaning: Integral path gain of the digital loop filter
    unit: rad/s
  - symbol: omega_c
    meaning: Unity-gain crossover (loop bandwidth)
    unit: rad/s
claims:
  - text: A digital proportional-integral loop filter lets the designer set loop bandwidth and phase margin independently of analog component tolerances.
    evidence_refs: ["paper:staszewski-2005-all-digital-pll", "book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

The loop filter is the PLL's conscience: it decides how aggressively the loop reacts to phase error and how much memory of past errors it keeps. In an all-digital PLL the filter is just arithmetic on a digital phase error word. The proportional path reacts instantly to the current error, while the integral path accumulates error over time so that steady-state phase error is driven to zero even when the DCO center frequency drifts.

## Model

A digital PI filter produces the DCO control increment u[n] = K_p*e[n] + K_i*sum(e[k]). With phase detector gain K_pd, DCO gain K_vco, and division by N, the open-loop response is L(s) = (K_pd*K_vco / N) * (K_p + K_i/s) * (1/s). Placing the filter zero omega_z = K_i/K_p well below the crossover omega_c yields approximately omega_c ≈ (K_pd*K_vco*K_p)/N, and a phase margin near 60-70 degrees when omega_c/omega_z ≈ 10. In discrete time the update rate must be well above omega_c, and quantization of e[n] adds a dead zone that dither must break up.

## Worked example

Suppose K_pd*K_vco = 2e8 rad/s per rad of error, N = 40, and the target bandwidth is 1 MHz, i.e. omega_c = 2*pi*1e6 ≈ 6.28e6 rad/s. Then K_p = omega_c*N/(K_pd*K_vco) = 6.28e6*40 / 2e8 ≈ 1.257. Choosing omega_z = omega_c/10 = 6.28e5 rad/s gives K_i = K_p*omega_z = 1.257*6.28e5 ≈ 7.9e5 rad/s. These two coefficients, stored as fixed-point words, fully define the filter.

## Misconceptions

- That a higher K_i always speeds lock-up; beyond a point it degrades phase margin and causes ringing or instability.
- That digital filters are exactly linear; finite word length creates limit cycles that a continuous model misses.

## Checkpoint

Derive the phase margin penalty if omega_z is moved to omega_c/3 instead of omega_c/10. How does reference-rate sampling delay further erode that margin?

## Frontier

Research explores gear-shifting gains during acquisition versus tracking, and machine-learning-assisted coefficient tuning across PVT corners in ADPLLs.
