---
id: pll.landscape
domain: pll
stage: 0
title_en: PLL Landscape and Clocking Taxonomy
title_zh: PLL 全景与 Clocking 分类
prereqs: []
symbols:
  - symbol: f_ref
    meaning: Reference clock frequency
    unit: Hz
  - symbol: f_out
    meaning: Synthesized output clock frequency
    unit: Hz
  - symbol: N
    meaning: Effective frequency multiplication ratio
    unit: dimensionless
claims:
  - text: Clocking loops — PLLs for synthesis, DLLs for skew alignment, CDRs for clock recovery — share one feedback principle while trading loop bandwidth against noise filtering.
    evidence_refs: ["book:gardner-phaselock-techniques", "book:best-phase-locked-loops"]
  - text: Integer-N, fractional-N, and delay-locked architectures differ in how they generate frequency ratios and suppress jitter across wide frequency ranges.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Modern chips rarely run on a single raw crystal clock. A phase-locked loop acts like a disciplined metronome that tracks a steady low-frequency reference and multiplies or aligns it for high-speed logic, radios, and serial links. Seeing the broader clocking taxonomy clarifies why designers choose a charge-pump synthesizer in one place, a delay-locked loop for deskewing, or a clock-and-data recovery loop on a high-speed lane.

## Model

In a basic frequency synthesizer, a feedback loop compares a divided output clock against a stable reference at frequency f_ref. At steady lock, the phase error averages to zero and the output frequency satisfies f_out = N * f_ref. Wide-bandwidth loops pass reference and divider noise toward the output while attenuating oscillator noise, whereas narrow-bandwidth loops filter reference noise but leave oscillator phase noise unattenuated at offset frequencies above the loop bandwidth.

## Worked example

Suppose a system provides a reference clock f_ref = 25 MHz and requires a synthesized clock f_out = 2.4 GHz. Using f_out = N * f_ref, the required integer division ratio is N = 2400 MHz / 25 MHz = 96. If a second domain needs f_out = 1.6 GHz from the same 25 MHz reference, the ratio becomes 1600 MHz / 25 MHz = 64. Selecting N = 96 sets the channel spacing to 25 MHz in a plain integer-N loop.

## Misconceptions

A common misconception is that every clocking loop multiplies frequency. Delay-locked loops align phase without an oscillator pole or frequency multiplication, and clock-and-data recovery loops extract timing from data transitions rather than a periodic reference. Another mistake is assuming a wider loop bandwidth always improves jitter; high bandwidth can amplify high-frequency reference or sigma-delta quantization noise.

## Checkpoint

Which loop would you pick to multiply a 25 MHz crystal to 2.4 GHz, which to deskew a clock across a die, and which to recover timing from a serial data stream? How does increasing N in an integer-N loop affect step resolution and in-band reference noise?

## Frontier

As systems-on-chip integrate dozens of voltage and frequency islands, all-digital PLLs and sub-sampling topologies push for lower power, smaller area, and finer fractional resolution. Machine-assisted calibration and digitally controlled oscillators increasingly replace analog loop components in scaled CMOS processes.
