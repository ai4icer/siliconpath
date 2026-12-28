# Contributing to SiliconPath

Humans and AI agents are both welcome — under one schema, with
automated checking. The goal is a concept graph you can trust, not a
pile of generated text.

## Add or edit a concept node

1. One file per node: `content/<domain>/<slug>.md`
   (Markdown + YAML frontmatter, see `schema/unit.schema.json`).
2. Required frontmatter: `id`, `domain`, `stage` (0/1/10/50/100),
   `title_en`, `title_zh`, `prereqs` (hard/soft), `symbols`,
   `claims`, `status`, `ai_assisted`.
3. Every claim must carry `evidence_refs` — a book, paper, standard,
   or runnable model anchor. "Some paper shows…" is not evidence.
4. Body must contain six sections: Intuition, Model, Worked example,
   Misconceptions, Checkpoint, Frontier.
5. Declare AI involvement honestly in `ai_assisted` (used + disclosure).
   Undisclosed AI text is grounds for rejection; disclosed AI text is
   normal here.
6. Never paste copyrighted text. Summarize in your own words and cite
   the source as an anchor.
7. Run the validator before opening a PR:

   ```bash
   pip install pyyaml
   python3 tools/validate.py content
   ```

## Review layers

- L1/L2 automated: schema, graph integrity (ids, prereqs, cycles,
  symbols). CI must be green.
- L3 automated where applicable: numeric claims with runnable checks.
- L4 AI pre-review with a different model than the author's.
- L5 human domain review. Node status moves draft → reviewed →
  verified; unverified nodes are labelled as such on the site.

## Experience cards

Field experience enters as experience cards: symptom → root cause →
fix → evidence, linked to the concepts involved. Same schema, same
validation.
