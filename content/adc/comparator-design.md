---
id: adc.comparator-design
domain: adc
stage: 50
title_en: Comparator Design
title_zh: StrongARM 动态 Comparator 设计
prereqs:
  - id: adc.flash-architecture
    type: hard
symbols:
  - symbol: tau
    meaning: Regeneration time constant C/g_m
    unit: s
  - symbol: V_os
    meaning: Input-referred offset
    unit: V
  - symbol: t_dec
    meaning: Decision time
    unit: s
claims:
  - text: Regenerative comparators resolve exponentially, t_dec = tau*ln(V_logic/V_initial).
    evidence_refs: ["book:razavi-principles-of-data-conversion"]
  - text: Offset and metastability limit flash resolution; preamps and cancellation help.
    evidence_refs: ["book:murmann-data-converters"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

One question — above or below threshold — answered from microvolts to full logic swing in a fraction of a clock. Positive feedback grows a tiny imbalance exponentially, like a rumor in a small town.

## Model

Latch regeneration: tau = C/g_m, t_dec = tau*ln(V_logic/V_initial). Smaller inputs take logarithmically longer; exactly zero is metastable. Offset V_os must stay well under 0.5 LSB or be cancelled/calibrated. Kickback noise disturbs the input at decision time.

## Worked example

tau = 1 ns, V_initial = 1 mV to 1 V: t_dec = ln(1000) ≈ 6.9 ns. A 5 ns budget risks metastability; doubling g_m halves tau and t_dec to ~3.5 ns.

## Misconceptions

Offset-free is not error-free: noise and finite regeneration time still flip decisions on tiny inputs.

## Checkpoint

tau = 0.5 ns, 10 mV to 1 V: decision time?

## Frontier

Noise-aware comparators dominate high-speed power; time-domain amplification replaces voltage preamps.
