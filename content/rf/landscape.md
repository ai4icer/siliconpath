---
id: rf.landscape
domain: rf
stage: 0
title_en: "RF Front-End Landscape and Transceiver Metrics"
title_zh: RF 前端全景与 Transceiver 指标
prereqs: []
symbols:
  - symbol: f_c
    meaning: "Carrier frequency"
    unit: "Hz"
  - symbol: NF
    meaning: "Noise figure"
    unit: "dB"
  - symbol: IIP3
    meaning: "Input-referred third-order intercept point"
    unit: "dBm"
claims:
  - text: "Receiver sensitivity is bounded by the thermal noise floor (-174 dBm/Hz at 290 K), channel bandwidth, receiver noise figure, and minimum required SNR."
    evidence_refs: ["book:razavi-rf-microelectronics"]
  - text: "RF front-end design simultaneously optimizes impedance matching, noise figure, linearity, gain, power, and adjacent-channel blocker resilience."
    evidence_refs: ["book:razavi-rf-microelectronics"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI (Antigravity) for SiliconPath, pending cross-model and human domain review."
---

## Intuition

An antenna intercepts microwatt-to-picowatt whispers from kilometers away right next to milliwatt interferers screaming on adjacent channels. The RF front end acts as a selective, ultra-quiet doorway: it matches energy cleanly from the antenna, lifts faint signals above internal electronic hiss, shifts them to a comfortable frequency for filtering and digitization, and transmits modulated energy back out efficiently.

## Model

Unlike baseband analog blocks driven by high-impedance voltages, RF stages exchange power across standardized reference impedances (typically `50 Ohm`). Thermal noise power spectral density available from a matched resistor at `T = 290 K` is `kT = -174.0 dBm/Hz`. Thus the receiver sensitivity floor is:

`P_sens = -174 dBm/Hz + 10*log10(BW) + NF + SNR_min`

where `BW` is the effective noise bandwidth in `Hz`, `NF` is total cascaded noise figure in `dB`, and `SNR_min` is the demodulator threshold in `dB`. At the upper end of dynamic range, nonlinearity (`IIP3`, `P_1dB`) and LO phase noise (reciprocal mixing) determine how large an interferer the front end can tolerate before blocking the weak desired channel.

## Worked example

Consider a `20 MHz` wireless channel at `T = 290 K` with receiver `NF = 5.0 dB` and demodulator requirement `SNR_min = 15.0 dB` (model budget, excluding implementation loss). Noise bandwidth factor is `10*log10(20e6) = 73.0 dB-Hz`, giving noise floor `-101.0 dBm`, receiver input-referred noise `-96.0 dBm`, and minimum sensitivity `P_sens = -96.0 + 15.0 = -81.0 dBm`. Improving `NF` by `2 dB` lowers the sensitivity floor directly by `2 dB` (roughly `+26%` free-space range).

## Misconceptions

- Treating RF design as just "faster op-amps". Voltage gain without power matching, S-parameters, and blocker linearity breaks down once wavelengths approach package/trace dimensions or front-end losses dominate.
- Assuming lower `NF` alone guarantees a good receiver. If a nearby strong blocker saturates the LNA or mixes with noisy LO skirts, weak signals vanish despite a textbook `1 dB` noise figure.

## Checkpoint

At `T = 290 K`, if a receiver has `BW = 1 MHz`, `NF = 6.0 dB`, and requires `SNR_min = 12.0 dB`, what is its theoretical sensitivity `P_sens` in `dBm`? (Answer: `-174 + 60 + 6 + 12 = -96.0 dBm`.)

## Frontier

Modern wireless and radar SoCs unify RF CMOS front ends with PLL synthesizers, high-speed ADCs, and digital pre-distortion/calibration across sub-6 GHz Wi-Fi/5G and 28–140 GHz phased-array millimeter-wave links.
