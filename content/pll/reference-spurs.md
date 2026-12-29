---
id: pll.reference-spurs
domain: pll
stage: 50
title_en: Reference Spurs and Non-Idealities
title_zh: Reference Spur 与非理想效应
prereqs:
  - id: pll.cp-pll-architecture
    type: hard
symbols:
  - symbol: f_ref
    meaning: Reference frequency
    unit: Hz
  - symbol: delta_I
    meaning: Up/down charge-pump current mismatch
    unit: A
  - symbol: t_on
    meaning: PFD turn-on pulse width
    unit: s
  - symbol: K_vco
    meaning: VCO tuning gain
    unit: rad/(s*V)
claims:
  - text: Charge pump up/down current mismatch and timing skew create periodic control-voltage ripple at the reference frequency, producing reference spurs attenuated by the loop filter.
    evidence_refs: ["book:razavi-design-of-cmos-plls", "book:gardner-phaselock-techniques"]
  - text: Spur power scales with squared phase error and closed-loop transfer gain at offset frequency f_ref.
    evidence_refs: ["book:best-phase-locked-loops"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Even when a charge-pump PLL locks cleanly, small hardware asymmetries repeat every reference cycle. In lock, the phase-frequency detector still fires narrow pulses so the loop stays on track. If up and down currents differ slightly or switch at different times, net charge leaks onto the loop filter every period, nudging the control voltage and creating discrete spectral tones called reference spurs at offsets of multiples of the reference frequency.

## Model

During each reference period T_ref = 1/f_ref, an ideal locked loop delivers equal up and down charge packets. With current mismatch delta_I over effective conduction window t_on, net charge per cycle is delta_Q ≈ delta_I * t_on. Across total loop filter capacitance C_tot, control-voltage ripple is roughly delta_V ≈ delta_Q / C_tot. This periodic ripple modulates the VCO, yielding peak phase modulation delta_phi_pk ≈ delta_f_out / f_ref and first-harmonic spur level 20*log10(delta_phi_pk / 2) dBc.

## Worked example

Suppose f_ref = 10 MHz, delta_I = 5 uA, t_on = 0.2 ns, C_tot = 50 pF, and K_vco = 2*pi * 100 MHz/V. Net charge per cycle is delta_Q = 5e-6 * 0.2e-9 = 1.0e-15 C. Control ripple is delta_V = 1.0e-15 / 50e-12 = 20 uV. Frequency ripple is delta_f_out = 100 MHz/V * 20 uV = 2.0 kHz. Peak phase excursion is 2.0 kHz / 10 MHz = 2.0e-4 rad, giving a spur of 20*log10(1.0e-4) = -80 dBc.

## Misconceptions

Engineers sometimes assume reference spurs vanish completely once the loop locks. In reality, dead-zone avoidance or non-zero PFD reset delay keeps brief current pulses active every cycle, so mismatch and clock skew remain active. Another mistake is assuming a narrower loop bandwidth alone eliminates spurs without considering supply coupling or divider leakage.

## Checkpoint

Why does a larger loop filter capacitor lower reference-spur amplitude for a given charge mismatch per cycle? Which other periodic disturbance paths create spurs at f_ref?

## Frontier

Sub-sampling and bang-bang architectures reduce in-band noise, yet keeping reference spurs low alongside fast settling and PVT variation remains an active design trade-off.
