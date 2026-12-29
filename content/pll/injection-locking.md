---
id: pll.injection-locking
domain: pll
stage: 100
title_en: Injection-Locked Clocking
title_zh: Injection Locking 注入锁定
prereqs:
  - id: pll.loop-bandwidth-tradeoff
    type: hard
  - id: pll.dco-design
    type: hard
symbols:
  - symbol: f_L
    meaning: Single-sided injection locking range
    unit: Hz
  - symbol: Q
    meaning: Loaded quality factor of the oscillator tank
    unit: dimensionless
claims:
  - text: An oscillator injected with a periodic signal locks to it within a range proportional to (f0/2Q) times the injection-to-oscillation current ratio, enabling low-power frequency division and clock distribution.
    evidence_refs: ["book:razavi-rf-microelectronics", "book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

An oscillator prefers to run at its own natural frequency, but a periodic signal coupled into it acts like a rhythmic push on a swing: if the pusher's rhythm is close enough to the natural rhythm, the swing abandons its own frequency and follows the pusher exactly. This is injection locking. In clocking systems it lets one clean clock source discipline many local oscillators, or let a divider be built from an oscillator rather than a power-hungry flip-flop chain.

## Model

Adler's equation describes the phase phi of a locked oscillator: d(phi)/dt = omega_0 - omega_inj - (omega_0/2Q)*(I_inj/I_osc)*sin(phi). A steady solution exists only while |f_0 - f_inj| <= f_L, giving the single-sided locking range f_L = (f_0/2Q)*(I_inj/I_osc). Inside the range the oscillator's phase sits at sin(phi) = (f_0 - f_inj)/f_L, so locking also suppresses the oscillator's own phase noise near the carrier. The trade-off is that a wider lock range demands lower Q or stronger injection, both of which cost power or noise.

## Worked example

An 8 GHz LC oscillator with Q = 10 is injection-locked with I_inj/I_osc = 0.1. The locking range is f_L = (8e9 / 20) * 0.1 = 40 MHz. If the free-running frequency drifts ±25 MHz across a temperature sweep, the oscillator stays locked since 25 MHz < 40 MHz, with worst-case static phase offset sin(phi) = 25/40 = 0.625, i.e. phi ≈ 38.7 degrees. Halving Q to 5 would widen the range to 80 MHz but degrade free-running phase noise.

## Misconceptions

- That injection locking requires feedback; it is a one-way nonlinear phenomenon, not a loop with a phase detector.
- That a locked oscillator is always cleaner; outside the lock range, pulling produces spurious sidebands.

## Checkpoint

Compute the injection current ratio needed to double the lock range at fixed Q. What happens to output phase noise as the operating point approaches the lock-range edge?

## Frontier

Current research uses sub-sampled injection and multi-phase injection-locked clock distribution to push jitter below 50 fs RMS in advanced nodes (reported values; check integration band when comparing).
