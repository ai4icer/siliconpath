---
id: pll.dco-design
domain: pll
stage: 50
title_en: Digitally Controlled Oscillator
title_zh: DCO 设计与调谐分辨率
prereqs:
  - id: pll.adpll-architecture
    type: hard
  - id: pll.vco-phase-noise
    type: hard
symbols:
  - symbol: f_0
    meaning: Center oscillation frequency
    unit: Hz
  - symbol: df_step
    meaning: Frequency step per LSB
    unit: Hz
  - symbol: L_tank
    meaning: Tank inductance
    unit: H
claims:
  - text: A digitally controlled oscillator tunes its oscillation frequency using switched capacitor banks controlled by digital codes rather than a continuous analog varactor voltage.
    evidence_refs: ["paper:staszewski-2005-all-digital-pll", "book:razavi-rf-microelectronics"]
  - text: Coarse tuning banks provide wide frequency coverage while fine switched capacitor banks set minimum frequency resolution and limit quantization phase noise.
    evidence_refs: ["paper:hajimiri-lee-1998", "book:razavi-design-of-cmos-plls"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

A conventional VCO adjusts oscillation frequency smoothly by changing a continuous control voltage across a varactor. A digitally controlled oscillator replaces that analog control knob with binary-weighted or thermometer-coded capacitor banks switched digitally. Each code change alters the LC tank capacitance by a small amount, stepping the output frequency across a target band.

## Model

For an LC tank with inductance L_tank and total capacitance C_tot, the oscillation frequency is approximately f_osc = 1 / (2*pi*sqrt(L_tank * C_tot)). For a small capacitance change dC << C_tot, differentiating gives fractional frequency shift df/f_0 ≈ -dC / (2*C_tot). Fine capacitor banks with tiny dC set small frequency steps, whereas coarse banks cover wide process and temperature shifts.

## Worked example

Suppose an LC DCO operates near f_0 = 5.0 GHz with total tank capacitance C_tot = 400 fF, and a fine bank switches dC = 0.16 fF per LSB. The fractional frequency step magnitude is 0.16 / (2 * 400) = 2.0e-4. Multiplying by f_0 = 5.0 GHz gives a frequency step of 5.0e9 * 2.0e-4 = 1.0 MHz per LSB.

## Misconceptions

Engineers sometimes assume a single capacitor bank can simultaneously deliver multi-gigahertz tuning range and sub-kilohertz step resolution. In practice, making one bank large enough for wide tuning makes each LSB too coarse, so designers split coarse and fine banks. Another mistake is overlooking switch resistance, which lowers tank quality factor and degrades phase noise.

## Checkpoint

Why do DCO designs typically separate coarse and fine switched-capacitor banks instead of using a single uniform bank? What happens to loop dynamics when the fine-bank step size drifts over temperature?

## Frontier

Ultra-fine fractional capacitor cells, delta-sigma dithered DCO tuning, and millimeter-wave DCOs with high quality-factor passives remain active areas of research.
