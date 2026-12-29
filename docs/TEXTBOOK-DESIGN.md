# Textbook design — learning from AI-era teaching resources

Status: design study, 2026-12-28. Trigger: maintainer feedback that the
200-word concept nodes are a reference layer, not a learnable text.
Goal upgrade: an illustrated, easy-to-learn textbook (PDF) compiled
under graph constraints, keeping machine validation and path
compilation.

## What the best GitHub teaching resources do

Studied: Karpathy *Neural Networks: Zero to Hero* (26.8k stars),
Raschka *Build a Large Language Model (From Scratch)* (110.6k),
mlabonne *LLM Course* (86.0k), plus Crafting Interpreters, Dive into
Deep Learning, fast.ai, Missing Semester patterns.

Common design moves:

1. **Build one real system, end to end.** Karpathy: micrograd →
   makemore → GPT. Raschka: tokenizer → attention → pretrain →
   finetune. The artifact grows; every concept is introduced because
   the current artifact fails without it.
2. **Failure-driven narrative.** Naive attempt → visible bad result
   (loss curve, bug) → concept that fixes it. Definitions come after
   pain, never before.
3. **Spelled-out micro-steps.** "The spelled-out intro" is literally
   Karpathy's title pattern: no skipped algebra, every intermediate
   value shown, dimensions tracked on every diagram (Raschka).
4. **Figure/code/result in one viewport.** D2L: formula + runnable
   code + output chart together. Raschka: a diagram per
   transformation, with shapes annotated.
5. **Whole game first.** fast.ai lesson 1 runs a real classifier;
   theory is unpacked afterwards. Early win, then depth.
6. **Exercises with gradient.** Try-before-answer, faded examples,
   then independent problems; notebooks captured per lecture.
7. **Roadmap + roles.** mlabonne splits Fundamentals / Scientist /
   Engineer tracks; optional parts marked optional.
8. **Toolchain demystification.** Missing Semester teaches the
   implicit engineering skills explicitly.

## Diagnosis of our current format

200-word six-section nodes are flashcards, not an encoding medium:
telegraphic model sections skip scaffolding (cognitive overload),
no narrative arc (why does this concept exist?), no figures (hardware
is spatial + temporal; text-only forces mental rendering), exercise
cliff (30-word example → checkpoint), English density adds extraneous
load for Chinese readers. The graph layer stays — as the machine
layer. The book is the human layer.

## Two-layer architecture (literate graph)

- **Machine layer (exists):** node ids, DAG, claims + evidence,
  checkpoint bank, validator, path compiler, spaced review.
- **Human layer (new):** narrative chapters anchored to node ids
  (`[[pll.phase-noise-and-jitter]]`). CI checks: anchors exist,
  chapter order respects prereq topology, coverage of nodes.
- Book is hand/AI-written prose under graph constraint — never
  mechanically stitched from node bodies.

## Chapter template (6-step narrative, 5,000–7,000 Chinese chars)

1. Opening problem (10%) — concrete engineering pain, no new terms.
2. Naive attempt (15%) — intuitive first design + rough calculation.
3. Visible failure (15%) — boundary condition breaks it, red-flag
   waveform/figure.
4. Concept introduction (30%) — definition, physical picture,
   engineering tradeoff; node anchors here.
5. Multi-view figures (15%) — circuit / waveform / block diagram
   cross-checking the same mechanism.
6. Gradient exercises (15%) — 6 per chapter, 3 intuition : 2 numeric
   : 1 debugging (given a bad waveform, find the fault).

Chapter anchors 6–8 concept nodes + 4–5 micro-nodes. Micro-nodes
become margin pitfall cards and debugging exercises, never mainline
interruptions. Misconceptions sections become the naive-attempt
script. Checkpoint bank feeds spaced review unchanged.

## Figures: diagram-as-code only

- Density: 2–3 figures per core concept; no 600 chars without a
  figure; figure:text area at least 4:6.
- Circuit schematics: Schemdraw scripts, ≤10 components per figure.
- Waveforms: real simulation data (ngspice via PySpice) rendered
  with matplotlib, stimulus above response, aligned.
- Block/state diagrams: D2 or Typst CeTZ, signals labelled with
  units/widths.
- Intuition analogies: flat vector primitives; no AI bitmap art.
- All figures are scripts in git — reproducible, style-consistent.

## Language and toolchain

- Chinese narrative first ("我们" voice, short sentences), terms
  anchored bilingually at first use per chapter, figure labels in
  symbols/English. English edition deferred until Chinese v1 proves
  the loop.
- **Typst** for PDF: millisecond compiles, native Chinese fonts,
  reads YAML/JSON at compile time (graph metadata → margin cards,
  cross-refs), math quality near LaTeX.
- Validation script in CI: anchor existence, DAG order, coverage.

## Route

1. Sample chapter first (one chapter, full pipeline: prose + figure
   scripts + Typst PDF). Validate: reading time 45–60 min with
   exercises, intuition-question accuracy ≥85% for target readers,
   cold build <15 s.
2. Freeze template + figure style from sample feedback.
3. Batch chapters with AI drafting + cross-model review + human
   final pass; graph topology frozen during book production.
4. Full-book coverage gate, symbol index, PDF release.

Risks: two-layer maintenance (freeze topology), bilingual scope
(Chinese v1 only), diagram aesthetics at complexity (≤10 components,
split figures), copyright (zero external screenshots; redraw all
curves from open models).

Analysis by Gemini-class model via advanced-model analysis
(2026-12-28, two rounds), grounded in the repositories above.

See also: [GROK-UNIVERSITY-LESSONS.md](GROK-UNIVERSITY-LESSONS.md)
(2026-12-29) — learner AI-collaboration levels, durable-skill
exercise types, and directing-agents contributor workflow,
adapted from SpaceXSI's Grok University frameworks.

## 文风定版（2026-12-29 定版）

教材面向**高中生直通**：读者只有高中数理基础，也要能一路跟上。
文风取 **Razavi 式初级介绍体**，两条边界：

- **不是学术论文腔**：不堆术语、不装正式、不为显得严谨而绕。
  新术语先用平实语言讲清它是什么、为什么需要它，再给名字
  （现象先于命名）；公式出现前先有直觉，出现后立刻用具体数字
  算一遍。
- **也不是碎片笔记**：每章是完整叙事——问题 → 直觉 → 公式 →
  例题 → 误区 → 练习，环环相扣，读者不需要在别处补上下文。

执行口径：直觉先行、语言平实、数字具体（量级锚定：每个关键
结论都落到一个可感知的数）；理想模型先行、非理想逐层剥开；
误区显式点破（「初看起来似乎……然而……」）；练习带答案与
判分口径。凡高中数理跟不上的推导，要么补 3–8 分钟微切片
前置，要么降为结论加直觉解释，不留跳步。
