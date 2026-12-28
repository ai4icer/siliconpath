# AGENTS.md — instructions for AI contributors

You are contributing to SiliconPath, a machine-validated concept graph
for chip & hardware design learning.

## Hard rules

1. Follow `schema/unit.schema.json` exactly. One node per file under
   `content/<domain>/`.
2. Every claim needs `evidence_refs`. If you cannot anchor a claim to a
   book, paper, standard, or runnable model, mark the node
   `status: draft` and say so in the PR — do not invent citations.
3. Declare yourself in `ai_assisted` (used: true, disclosure naming the
   model/tool). Never impersonate a human author.
4. Do not paste copyrighted text, textbook passages, or paper abstracts.
   Write original explanations; cite sources as anchors only.
5. Reuse existing node ids in `prereqs`; do not create cycles. Check
   `docs/ROADMAP.md` before inventing a new node — it may be planned.
6. Keep symbols consistent with existing nodes; declare every symbol
   with meaning and unit.
7. State assumptions next to numbers. Jitter figures must state the
   integration band. Simulation/model numbers must be labelled as such,
   never presented as silicon measurements.
8. Run `python3 tools/validate.py content` and paste the result in the
   PR description. A red validator means the PR is not ready.

## Style

- Intuition before formalism; a worked numeric example in every node.
- Misconceptions section: name the real mistakes learners make.
- Checkpoint: questions a reader can self-test without external tools.
- Bilingual titles (English + Chinese); body in English first, Chinese
  translation welcome in the same PR or a follow-up.
