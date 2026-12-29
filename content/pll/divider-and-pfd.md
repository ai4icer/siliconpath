---
id: pll.divider-and-pfd
domain: pll
stage: 10
title_en: Frequency Dividers and PFD Basics
title_zh: Divider 与 PFD 基础
prereqs:
  - id: pll.what-is-a-pll
    type: hard
symbols:
  - symbol: f_vco
    meaning: Voltage-controlled oscillator output frequency
    unit: Hz
  - symbol: f_div
    meaning: Divided feedback clock frequency
    unit: Hz
  - symbol: delta_phi
    meaning: Phase difference between reference and divided clocks
    unit: rad
claims:
  - text: Frequency dividers scale oscillator frequency down to the comparison band; divider noise referred to the output grows with the division ratio.
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
  - text: A tri-state phase-frequency detector provides wide pull-in range and unambiguous polarity across both phase and frequency offsets.
    evidence_refs: ["book:gardner-phaselock-techniques"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A high-frequency oscillator usually runs too fast for direct phase comparison against a low-frequency reference. Frequency dividers step the oscillator signal down to a manageable comparison rate, while a phase-frequency detector measures whether the feedback edge leads or lags the reference edge and steers the loop toward lock even when frequencies initially differ.

## Model

A divide-by-N counter reduces a VCO clock at frequency f_vco to f_div = f_vco / N. A classic tri-state phase-frequency detector uses two edge-triggered flip-flops with an AND-reset path to generate UP and DN pulses based on rising edges of the reference and divided clocks. When f_ref exceeds f_div, UP pulses dominate; when f_div exceeds f_ref, DN pulses dominate, driving frequency acquisition.

## Worked example

Consider a VCO running at f_vco = 3.2 GHz with a divider ratio N = 80. The divided clock frequency is f_div = 3.2 GHz / 80 = 40 MHz. If the reference clock is f_ref = 40.4 MHz, the frequency offset before lock is 40.4 MHz - 40 MHz = +0.4 MHz (400 kHz), causing net positive phase error accumulation that produces extra UP activity until the loop locks at f_vco = 40.4 MHz * 80 = 3.232 GHz.

## Misconceptions

Beginners often treat a phase detector and a phase-frequency detector as interchangeable. A simple multiplier or XOR phase detector has limited lock range and cannot tell frequency sign reliably far from lock, whereas a tri-state PFD adds frequency-difference direction. Designers also overlook minimum reset pulse width in PFD logic, which can cause dead zones or excessive reference spurs near lock.

## Checkpoint

How do UP and DN pulse widths behave when the reference edge arrives earlier than the divided feedback edge? Why does divider noise scale with N when referred to the VCO output?

## Frontier

Multi-modulus dividers and prescalers operating above tens of gigahertz face strict timing margins between high-speed front-end flip-flops and programmable counters. Retiming and pulse-swallow or dual-modulus techniques remain central in wideband fractional-N synthesizers.
