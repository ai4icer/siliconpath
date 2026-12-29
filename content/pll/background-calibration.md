---
id: pll.background-calibration
domain: pll
stage: 100
title_en: Background Calibration
title_zh: Background Calibration 后台校准
prereqs:
  - id: pll.fractional-n-sigma-delta
    type: hard
  - id: pll.tdc-fundamentals
    type: hard
  - id: pll.dco-design
    type: hard
symbols:
  - symbol: K_dco_est
    meaning: Estimated DCO gain used by the loop
    unit: Hz/code
  - symbol: K_tdc_est
    meaning: Estimated TDC gain
    unit: s/code
claims:
  - text: Continuously estimating DCO and TDC gain in the background keeps the closed-loop transfer function close to its design target over process, voltage, and temperature variation.
    evidence_refs: ["paper:staszewski-2005-all-digital-pll", "book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A PLL's dynamics depend on the gains of its building blocks: the TDC converting phase error to a number, and the DCO converting a number to frequency. Both gains vary substantially with process corner, supply voltage, and temperature. If the loop assumes the wrong gains, its actual bandwidth may be several times higher or lower than intended. Background calibration measures these gains while the loop keeps running, so the loop filter can normalize itself rather than trusting a one-time factory trim.

## Model

Let the loop use estimates K_tdc_est and K_dco_est. The realized open-loop gain is proportional to the true product K_tdc*K_dco, so a gain error in the estimate shifts the loop bandwidth by roughly the same factor. Calibration closes this gap: for DCO gain, apply a small known perturbation to the DCO code and measure the resulting frequency deviation averaged over many cycles, correlating against the dither sequence to reject loop noise. For TDC gain, inject a known phase step or compare against the DCO period itself. The loop filter coefficients are then divided by the estimates, making the closed-loop poles nominally process-independent.

## Worked example

A calibration engine dithers the DCO by 64 codes. Over 1024 measurement windows the average frequency change is 12.8 MHz, so K_dco_est = 12.8 MHz / 64 = 200 kHz per code. If the loop needs to correct a frequency error of 1.6 MHz, the feed-forward code step is 1.6 MHz / 200 kHz = 8 codes. Had the loop assumed a nominal 160 kHz/code, it would have commanded 10 codes and overshot the target by 25%, slowing settling and raising spurious content.

## Misconceptions

- That calibration can run on raw single-shot measurements; averaging over thousands of cycles is required because instantaneous period measurements are dominated by jitter.
- That calibrating once at startup suffices; temperature drift during operation shifts DCO gain by tens of percent.

## Checkpoint

If the dither amplitude is doubled, how does the variance of the gain estimate change for a fixed measurement time? What spur risk does the dither itself introduce?

## Frontier

Recent work co-designs dither amplitude with fractional spurious suppression, and applies least-mean-squares adapters that track gain drift continuously.
