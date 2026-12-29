---
id: pll.fractional-n-sigma-delta
domain: pll
stage: 50
title_en: Fractional-N and Sigma-Delta Modulation
title_zh: Fractional-N 与 Sigma-Delta 调制
prereqs:
  - id: pll.divider-and-pfd
    type: hard
  - id: pll.reference-spurs
    type: hard
symbols:
  - symbol: N_f
    meaning: Fractional division ratio
    unit: dimensionless
  - symbol: alpha
    meaning: Fractional part of the division ratio
    unit: dimensionless
  - symbol: L
    meaning: Sigma-delta modulator order
    unit: dimensionless
claims:
  - text: Time-varying integer division averages to a fractional ratio while sigma-delta noise shaping pushes quantization noise toward high frequencies for loop-filter suppression.
    evidence_refs: ["book:razavi-design-of-cmos-plls", "book:gardner-phaselock-techniques"]
  - text: Higher-order sigma-delta modulators suppress in-band fractional spurs and noise at the expense of steeper out-of-band quantization noise growth.
    evidence_refs: ["book:best-phase-locked-loops"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

An integer-N PLL can only step its output frequency in multiples of the reference frequency, forcing a trade-off between fine channel spacing and wide loop bandwidth. Fractional-N division overcomes this by switching the divider modulus across cycles so its average equals a non-integer value. A sigma-delta modulator controls that switching sequence to break repeating patterns and push quantization noise out where the loop filter attenuates it.

## Model

With fractional ratio N_f = N + alpha where 0 <= alpha < 1, the average output frequency is f_out = N_f * f_ref. The instantaneous divider modulus fluctuates around N_f, generating divider phase error whose spectrum is shaped by the modulator order L. An L-th order quantization noise transfer function scales as |1 - z^-1|^L, rising at 20L dB/decade with frequency while remaining small near DC.

## Worked example

Suppose f_ref = 25 MHz and we synthesize f_out = 2.4125 GHz. The required fractional ratio is N_f = 2.4125e9 / 25e6 = 96.5, so N = 96 and alpha = 0.5. Alternating the divider between 96 and 97 over 100 cycles (50 each) sums to 50*97 + 50*96 = 9650, and 9650 / 100 = 96.5. Multiplying by 25 MHz gives 2412.5 MHz = 2.4125 GHz, with channel resolution now set by the modulator word, not by f_ref.

## Misconceptions

A common misconception is that any pseudo-random sequence eliminates fractional spurs. Periodic limit cycles in a digital accumulator still produce tones if not dithered or properly ordered. Another error is choosing a high modulator order blindly, which amplifies high-frequency quantization noise and can overload the loop filter or TDC.

## Checkpoint

How does increasing the sigma-delta modulator order alter the trade-off between in-band noise and high-frequency quantization noise? Why can alpha = 0.5 be a worst case for fractional spurs?

## Frontier

Digital fractional spurs from accumulator truncation and non-linear phase-detector interaction continue to motivate spur-cancellation and background calibration techniques.
