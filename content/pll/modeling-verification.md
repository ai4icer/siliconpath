---
id: pll.modeling-verification
domain: pll
stage: 100
title_en: Behavioral Modeling and Verification
title_zh: PLL 行为级建模与验证
prereqs:
  - id: pll.loop-bandwidth-tradeoff
    type: hard
  - id: pll.reference-spurs
    type: hard
symbols:
  - symbol: L(f)
    meaning: Single-sideband phase noise at offset f
    unit: dBc/Hz
  - symbol: sigma_t
    meaning: RMS time jitter
    unit: s
claims:
  - text: Behavioral models that capture phase-domain dynamics, quantization, and noise sources can predict PLL jitter and spur performance orders of magnitude faster than transistor-level simulation.
    evidence_refs: ["book:gardner-phaselock-techniques", "book:best-phase-locked-loops"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Simulating a full PLL at transistor level means resolving picosecond edges over microseconds of lock time — a hopeless computational mismatch. Behavioral modeling sidesteps this by abstracting each block to its essential transfer function and noise contribution: the loop is just a feedback system acting on phase. Verification then asks two questions: does the linear model predict the right bandwidth and stability, and do the added nonlinearities — TDC quantization, DCO truncation, sigma-delta dither — produce the observed spurs and jitter?

## Model

In the phase domain, each block contributes: phase detector and divider add noise floors and multiply reference noise by N; the loop filter applies its transfer function including coefficient quantization; the oscillator integrates frequency to phase, adding free-running phase noise shaped by the high-pass error transfer function 1 - H(s). Closed-loop output phase noise is approximately S_out(f) = |H(f)|^2 * N^2 * S_ref + |1 - H(f)|^2 * S_osc + contributor terms, where H(s) is the low-pass closed-loop response. Verification metrics include lock time, RMS jitter from integrated phase noise (band stated), and spur levels at multiples of the reference frequency.

## Worked example

A 2 GHz output has flat phase noise L(f) = -100 dBc/Hz from 1 MHz to 10 MHz offset. Integrating: double-sideband phase power = 2 * 1e-10 * 9e6 = 1.8e-3 rad^2. RMS phase deviation is sqrt(1.8e-3) ≈ 0.0424 rad. RMS time jitter is sigma_t = 0.0424 / (2*pi*2e9) ≈ 3.37 ps. A behavioral model matching this number within 10% across corners gives confidence before silicon.

## Misconceptions

- That linear models suffice near band edges; TDC and DCO quantization creates limit cycles invisible to linear analysis.
- That matching RMS jitter alone validates a model; spur locations reveal nonlinearity classes that jitter hides.

## Checkpoint

Why does the oscillator's own noise appear high-pass filtered at the output? Which model ingredients must be added before fractional spurs can appear in simulation?

## Frontier

Machine-learning surrogates and event-driven phase-domain simulators now explore PVT corners exhaustively within hours.
