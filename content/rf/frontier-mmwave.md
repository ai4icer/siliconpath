---
id: rf.frontier-mmwave
domain: rf
stage: 100
title_en: "Millimeter-Wave Phased Arrays, Doherty, and Digitally Assisted RF"
title_zh: mmWave Phased Array 与 Doherty PA
prereqs:
  - id: rf.link-budget-system
    type: hard
  - id: pll.frontier-clocking
    type: soft
  - id: adc.high-speed-gsps
    type: soft
symbols:
  - symbol: N_elem
    meaning: "Number of array elements"
    unit: "dimensionless"
  - symbol: EIRP
    meaning: "Equivalent isotropically radiated power"
    unit: "dBm"
  - symbol: G_array
    meaning: "Receive array SNR gain"
    unit: "dB"
claims:
  - text: "An N-element coherent TX phased array boosts EIRP by 20*log10(N) relative to a single element (10*log10(N) power sum plus 10*log10(N) spatial beam directivity)."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "An N-element RX phased array improves ideal SNR by 10*log10(N) while steering spatial nulls against directional interferers."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

At `28 GHz` or `60 GHz`, free-space path loss is brutal and a single tiny CMOS transistor can only emit a handful of milliwatts. So instead of shouting louder from one speaker, **phased arrays line up `16` or `64` tiny antennas in unison** — tuning each element's phase shift so waves add constructively straight toward the target like a focused flashlight beam!

## Model

For an ideal `N_elem`-element uniform phased array (ignoring feedline losses, mutual coupling, and phase-shifter quantization):

- **TX total radiated power** rises by `+10*log10(N_elem)` (summing `N_elem` PAs).
- **TX array directivity (beamforming gain)** adds another `+10*log10(N_elem)`.
- **`EIRP = P_elem + G_ant + 20*log10(N_elem)`** (in `dBm`).
- **RX array SNR gain**: signals add coherently (`+20*log10(N_elem)`), uncorrelated element noise adds in power (`+10*log10(N_elem)`), giving net **`G_array = +10*log10(N_elem)`**.

Phase shifting can sit at RF, IF, LO, or digitally per element (hybrid beamforming balances power vs multi-beam flexibility).

## Worked example

Consider a `28 GHz`, `N_elem = 16`-element phased-array front end (ideal lossless array model) where each PA outputs `P_elem = +12.0 dBm` into a `G_ant = +5.0 dBi` patch antenna element:

- Spatial coherent combining term: `20 * log10(16) = +24.08 dB`
- Peak **`EIRP = 12.0 + 5.0 + 24.08 = +41.1 dBm`** (over `12 W` equivalent isotropic power from sixteen `16 mW` CMOS PAs!)
- Receive mode ideal array SNR improvement: **`G_array = 10 * log10(16) = +12.0 dB`**.

## Misconceptions

- Believing a `16`-element RX array improves noise figure by `24 dB` like TX EIRP. Receiver noise across independent LNAs adds in power (`10*log10(N)`), so net RX SNR gain is **`12 dB`**, not `24 dB`.
- Neglecting beam squint in ultra-wideband arrays. Simple constant-phase shifters tilt the beam slightly across frequency when fractional bandwidth grows large; true-time-delay (TTD) elements prevent squint.

## Checkpoint

If you double a phased array from `16` to `32` identical elements (same `P_elem` and `G_ant`), by how many `dB` do ideal TX `EIRP` and ideal RX SNR gain increase? (Answer: TX `EIRP` increases by `+6.0 dB`; RX SNR gain increases by `+3.0 dB`.)

## Frontier

Sub-THz (`100–300 GHz`) CMOS/SiGe phased arrays, stacked transformer Doherty PAs, and hybrid digital-beamforming arrays with per-element auto-calibration power 6G backhaul, satellite terminals, and automotive imaging radar.
