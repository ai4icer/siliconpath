# SiliconPath

[![validate](https://github.com/ai4icer/siliconpath/actions/workflows/validate.yml/badge.svg)](https://github.com/ai4icer/siliconpath/actions/workflows/validate.yml)

**Learn chip & hardware design as a graph, not a pile of papers.**
**把芯片与硬件设计学成一张图，而不是一堆论文。**

SiliconPath is an open, machine-validated concept graph for hardware
design. Pick a domain, tell it what you already know, and get a
0 → 1 → 10 → 50 → 100 learning path where every step carries intuition,
a model, a worked example, misconceptions, a checkpoint, and evidence
anchors. Humans and AI agents contribute together — under one schema,
with automated error checking.

**Why:** the traditional path is years of whole-course prerequisites
(calculus, physics, analog circuits, signals & systems…) before you
touch a PLL, with heavy repetition and forgetting along the way.
SiliconPath slices prerequisites into just-in-time micro-nodes
(~45–65 for PLL, not semesters), builds in retrieval practice and
spaced review, gates progress on demonstrated mastery, and uses AI as
a Socratic tutor — so a high-school student can grow into a domain
expert by mastery, not by semesters served.

## Status

Live across **all 5 core domains**: **Analog** (12), **PLL** (18), **ADC** (18), **RF Front-Ends** (12), and **Digital & Systems** (12) — **72 concept nodes** (`72/72` full Chinese interactive lessons, `288` auto-graded lesson quizzes) + **52 prerequisite micro-nodes** (`52/52` Chinese micro-slices, `52` auto-graded micro quizzes) = **124 validated nodes, 340 auto-graded questions**, **6 real-time pure-Canvas physics animations**, **38 code-generated XML-valid SVGs**, and **25 bidirectional web↔PDF textbook anchors** ([roadmap](docs/ROADMAP.md)).
Note: PLL & ADC machine nodes are cross-model reviewed; Analog, RF, Digital nodes and Chinese lessons/PDFs are drafts pending cross-model and human domain review.
Site: https://ai4icer.github.io/siliconpath/

## Layout

- `content/<domain>/*.md` — concept nodes (Markdown + YAML frontmatter)
- `lessons/<domain>/*.json` — full Chinese interactive lessons & micro-slices (`340` auto-graded items)
- `site/` — 3-entry landing, pan/zoom DAG graph, lesson renderer, 6 Canvas physics simulations, `site/figs/*.svg`
- `book/` — Typst single-source textbook PDFs (`vol1` analog 24 pp + `vol2` PLL 29 pp) & `anchors.json`
- `schema/unit.schema.json` — the one content schema
- `tools/validate.py` — L1/L2 + `--full` closed-loop validator (anchors, topo order, SVGs, JSON escapes, STATE sync, hashed privacy)
- `tools/test_platform.js` — pure Node platform & L3 physics verification suite (5 capstones, spaced review, 6 physics models, 340 quizzes)
- `tools/make_site_figs.py` — pure-Python deterministic SVG diagram generator

## Validate

```bash
pip install pyyaml
python3 tools/validate.py content
python3 tools/validate.py content --full
node tools/test_platform.js
```

## Contribute

See [CONTRIBUTING.md](CONTRIBUTING.md). AI agents: read
[AGENTS.md](AGENTS.md) first — disclosure and evidence rules are strict.

## License

Content CC BY-SA 4.0, code MIT. See [LICENSE.md](LICENSE.md).
