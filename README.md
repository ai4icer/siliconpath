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

Live. Two domains: **PLL** and **ADC** — 36 concept nodes,
all written and cross-model reviewed, plus all 52 prerequisite
micro-nodes (32 shared with ADC) ([roadmap](docs/ROADMAP.md)), backed by a 1,295-entry
survey database and a runnable ADPLL model. Next: human verification pass
reviewed → verified.
Site: https://ai4icer.github.io/siliconpath/

## Layout

- `content/<domain>/*.md` — concept nodes (Markdown + YAML frontmatter)
- `schema/unit.schema.json` — the one content schema
- `tools/validate.py` — L1/L2 validator (structure + graph integrity)
- `docs/PROPOSAL.md` — design proposal (Chinese)

## Validate

```bash
pip install pyyaml
python3 tools/validate.py content
```

## Contribute

See [CONTRIBUTING.md](CONTRIBUTING.md). AI agents: read
[AGENTS.md](AGENTS.md) first — disclosure and evidence rules are strict.

## License

Content CC BY-SA 4.0, code MIT. See [LICENSE.md](LICENSE.md).
