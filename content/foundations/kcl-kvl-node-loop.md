---
id: foundations.kcl-kvl-node-loop
domain: foundations
kind: micro
stage: 0
minutes: 4
title_en: KCL and KVL
title_zh: 基尔霍夫定律与节点方程
prereqs: []
symbols:
  - symbol: I
    meaning: Branch current
    unit: A
  - symbol: V
    meaning: Node/branch voltage
    unit: V
claims:
  - text: KCL (charge conservation) holds at every node; KVL (energy conservation) around every loop.
    evidence_refs: ["book:sedra-smith-microelectronic-circuits"]
status: reviewed
ai_assisted:
  used: true
  disclosure: "Drafted by AI, pending human domain review."
---

## Intuition

Charge cannot pile up at a junction, and returning to the same point means the same voltage. Two bookkeeping rules solve almost any circuit.

## Model

KCL: sum of currents into a node = 0. KVL: signed voltages around a loop sum to 0. Resistor branch: I = (V_a - V_b)/R. Pick a ground, write node equations, solve.

## Worked example

Node X tied via 1.5 kohm to 3.0 V and via 1.5 kohm to 0 V: (3 - V_X)/1500 + (0 - V_X)/1500 = 0 gives V_X = 1.5 V.

## Misconceptions

Mixing node voltages with branch voltages; sign slips on currents leaving a node.

## Checkpoint

Node tied via 1 kohm to 2.0 V and via 1 kohm to 0 V, no other current. Node voltage? (Answer: 1.0 V.)

## Where it bites

Wrong KCL at the loop-filter capacitor node means wrong pole/zero locations and broken stability.
