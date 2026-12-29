---
id: foundations.prediction-before-simulation-ai
domain: foundations
kind: micro
stage: 0
minutes: 5
title_en: Predict Before You Simulate or Ask AI
title_zh: 先预期、后仿真与 AI
prereqs: []
symbols:
  - symbol: gm
    meaning: Transconductance
    unit: S
  - symbol: CL
    meaning: Load capacitance
    unit: F
  - symbol: GBW
    meaning: Gain-bandwidth product
    unit: Hz
claims:
  - text: A first-order hand prediction of magnitude, direction, and pass criterion, written before simulation or AI use, turns a discrepancy into a debuggable signal instead of an accepted result.
    evidence_refs: ["book:gray-analysis-and-design-of-analog-ics"]
status: draft
ai_assisted:
  used: true
  disclosure: "Drafted by Gemini Flash Latest, maintainer-edited; pending cross-model and human domain review."
---

## Intuition

When starting out in hardware design, it is tempting to jump straight into running SPICE simulations or querying AI tools until something looks right. But if you do not know roughly what answer to expect before the experiment, you cannot distinguish a genuine result from a simulator setup error or an AI hallucination. Simulators and neural networks do not understand physics; they execute mathematics on the inputs you provide. Predicting first turns you from a passive spectator into an active debugger of your tools.

## Model

Use a four-step closed loop before accepting any simulation or AI result:

1. **Predict:** write down the expected order of magnitude, the direction of change (for example, bandwidth should drop as load increases), and a pass/fail criterion, before touching the tool.
2. **Execute:** run the simulation, or submit a structured prompt to the AI.
3. **Compare:** quantify the discrepancy by sign and factor: is it off by 2x, 10x, or 100x?
4. **Reconcile:** find the physical reason for any mismatch — wrong bias point, hidden parasitics, a misread unit — before the result enters a design conclusion.

## Worked example

A single-stage OTA has gm = 1 mS driving CL = 1 pF. Before opening the simulator, the first-order gain-bandwidth product is GBW = gm / (2*pi*CL) = 1e-3 / (2*pi*1e-12) ≈ 159 MHz. Your mental benchmark is about 160 MHz.

Now suppose the AC simulation reports a unity-gain bandwidth of only 16 MHz. With the anchor written down, this is immediately a 10x discrepancy to explain, not a number to accept or blindly tweak transistor sizes against. Reconciling usually finds something mundane: the load was set to 10 pF instead of 1 pF, or the input pair is not in saturation so the actual gm is far below the intended 1 mS.

## Misconceptions

That SPICE or an AI model is inherently smarter than a hand calculation and should be treated as ground truth. That a prediction must be accurate to three decimal places to be useful; order of magnitude plus trend catches most major flaws. That prompt engineering or automated parameter sweeps can compensate for missing fundamentals; sweeping a flawed setup only consumes compute and hides the physics.

## Checkpoint

The same OTA is scaled to gm = 0.5 mS and CL = 5 pF. Predict the GBW, and say what you do if an AI copilot claims 1.59 GHz. (Answer: GBW = 0.5e-3 / (2*pi*5e-12) ≈ 15.9 MHz. The AI claim is 100x too high, so reject it and reconcile the units — picofarads misread as tens of femtofarads is the classic slip — then re-ask with explicit units and your 16 MHz baseline stated.)

## Where it bites

Simulators evaluate the netlist you provided, not the circuit you intended to draw, and AI tools answer the prompt you wrote, not the problem you meant. Automated flows can produce thousands of passing DRC/LVS lines on a circuit whose transistors sit in the triode region. A thirty-second magnitude check before the run is what separates a caught typo from months of debugging silicon that never had a chance.
