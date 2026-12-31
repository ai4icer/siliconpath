---
id: rf.lo-phase-noise-mixing
domain: rf
stage: 50
title_en: "Reciprocal Mixing, Blockers, and LO Phase Noise Budget"
title_zh: Reciprocal Mixing、Blocker 与 LO 相噪
prereqs:
  - id: rf.mixers-downconversion
    type: hard
  - id: pll.vco-phase-noise
    type: soft
  - id: pll.loop-bandwidth-tradeoff
    type: soft
symbols:
  - symbol: L(Delta f)
    meaning: "SSB LO phase noise density"
    unit: "dBc/Hz"
  - symbol: P_blk
    meaning: "Adjacent blocker power"
    unit: "dBm"
  - symbol: P_sig
    meaning: "Desired weak signal power"
    unit: "dBm"
claims:
  - text: "Reciprocal mixing convolves a strong adjacent blocker with the LO phase-noise skirt, lifting the in-band noise floor by P_blk + L(Delta f) + 10*log10(BW)."
    evidence_refs: ["book:razavi-rf-microelectronics", "book:razavi-design-of-cmos-plls"]
  - text: "Blocker offsets beyond the PLL loop bandwidth fall directly on the free-running VCO phase-noise requirement."
    evidence_refs: ["book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

Imagine trying to listen to a quiet friend while a brass band blasts three meters away — even if the band sits on a different channel, any "fuzzy halo" (phase noise skirt) on your local oscillator splatters the brass band's energy straight on top of your friend's voice! That is **reciprocal mixing**, and it directly links the RF receiver spec sheet to the PLL/VCO phase-noise design target.

## Model

In the frequency domain, mixing multiplies signals in time — meaning it **convolves** the RF spectrum with the LO spectrum. If a strong unmodulated or narrowband blocker of power `P_blk` sits at offset `Delta f` from the desired weak signal `P_sig` (channel bandwidth `BW`), the blocker transfers the LO's phase-noise skirt directly into the channel:

`P_noise,rm = P_blk + L(Delta f) + 10*log10(BW)`

To keep demodulated `SNR >= SNR_req` (considering reciprocal mixing alone before adding thermal noise headroom), the LO SSB phase noise at offset `Delta f` must satisfy:

`L(Delta f) <= P_sig - P_blk - SNR_req - 10*log10(BW)`

## Worked example

Consider a narrowband wireless standard (`BW = 200 kHz`, `10*log10(BW) = 53.0 dB-Hz`, model budget): desired signal `P_sig = -85.0 dBm`, required `SNR_req = 12.0 dB`, and an adjacent blocker `P_blk = -25.0 dBm` (`60 dB` stronger!) sitting at offset `Delta f = 3.0 MHz`.

Maximum allowed LO phase noise at `3.0 MHz` offset:

`L(3 MHz) <= -85.0 - (-25.0) - 12.0 - 53.0 = -125.0 dBc/Hz`

Because `3.0 MHz` is typically outside a `100–500 kHz` fractional-N PLL loop bandwidth, **the free-running LC-VCO tank `Q` and power must meet `-125 dBc/Hz` (plus `3–6 dB` margin for thermal noise!)**.

## Misconceptions

- Believing a sharper baseband digital filter can fix reciprocal mixing. Once the noisy LO skirt drags blocker energy *inside* the desired channel during mixing, it overlaps `P_sig` permanently and no downstream filter can remove it.
- Specifying only integrated PLL jitter for a blocker-heavy RF receiver. Integrated jitter controls modulation EVM, while **spot phase noise `L(Delta f)` at specific blocker offsets** governs reciprocal mixing!

## Checkpoint

If the blocker power `P_blk` increases by `+6 dB` while `P_sig`, `BW`, and `SNR_req` stay fixed, how must the required LO phase noise `L(Delta f)` change? (Answer: It must become `6 dB` lower / cleaner, e.g. from `-125` to `-131 dBc/Hz`.)

## Frontier

Multi-core LC-VCO arrays and Class-F / harmonic-shaped tanks push CMOS oscillator FoM past `190 dBc/Hz`, meeting demanding 5G/cellular blocker masks without external resonators.
