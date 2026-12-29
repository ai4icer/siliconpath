# Contributing to SiliconPath

SiliconPath maintains a machine-validated concept graph and five-volume
single-source interactive textbook for IC and hardware design. Every
node, prerequisite edge, worked example, figure, and textbook anchor is
checked automatically in CI.

## Add or edit a concept node

1. One file per node: `content/<domain>/<slug>.md`
   (Markdown + YAML frontmatter, see `schema/unit.schema.json`).
2. Required frontmatter fields: `id`, `domain`, `stage` (0/1/10/50/100),
   `title_en`, `title_zh`, `prereqs` (hard/soft), `symbols`,
   `claims`, `status`, `ai_assisted`.
3. Every claim must carry `evidence_refs` — a textbook, paper, standard,
   or runnable model anchor.
4. Body must contain six sections: Intuition, Model, Worked example,
   Misconceptions, Checkpoint, and Frontier (or Where it bites for
   foundations micro-nodes).
5. Never paste copyrighted text. Write original explanations, state
   assumptions next to numbers (including integration bandwidth for
   jitter), and cite sources as anchors.
6. Run the full validation suite before opening a PR:

   ```bash
   pip install pyyaml
   python3 tools/validate.py content
   python3 tools/validate.py content --full
   node tools/test_platform.js
   ```

## Quality gates

- **L1/L2 structural & graph integrity**: schema compliance, valid node
  IDs, acyclic hard/soft prerequisite DAG, symbol definitions.
- **L3 quantitative & physics checks**: runnable assertions across path
  compilation, spaced-review scheduling, physics models, and quiz grading.
- **Single-source web ↔ PDF sync**: every concept node is anchored in
  topological order to its corresponding textbook volume and page in
  `book/anchors.json`.
