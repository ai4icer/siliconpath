# Review log

Status ladder: `draft` → `reviewed` (L4 cross-model AI review passed)
→ `verified` (L5 human domain review). Reviewer must differ from the
authoring model where routing allows; exceptions are noted.

## 2026-12-28 — PLL 18 nodes, draft → reviewed

Authoring: Gemini-class model (10 nodes), GLM-class model (5 nodes),
maintainer's assistant (3 nodes). All nodes disclosed as AI-drafted.

Cross-review (claims, model, worked example; arithmetic rechecked):

| batch | nodes | reviewer | verdict |
|---|---|---|---|
| A foundations | landscape, what-is-a-pll, phase-noise-and-jitter, divider-and-pfd, loop-dynamics-stability, cp-pll-architecture | Gemini-class (same family as author; two independent passes) + maintainer's assistant | 5 pass, 1 fix |
| B architecture | vco-phase-noise, loop-bandwidth-tradeoff, reference-spurs, fractional-n-sigma-delta, adpll-architecture, tdc-fundamentals | DeepSeek-class (cross-model) | 6 pass |
| C advanced | dco-design, digital-loop-filter, background-calibration, injection-locking, modeling-verification, frontier-clocking | Gemini-class (cross-model vs GLM author) | 6 pass |

Fix applied: `pll.landscape` — first claim conflated DLL/CDR under
"phase-locked loops"; reworded to clocking loops, checkpoint made
directly answerable from the body.

Known limitation at the time: batch A could not get a different-family
reviewer in this round (alternative routes timed out); it received two
same-family passes plus assistant review. Resolved later the same day
— see batch A re-review entry below.

## 2026-12-28 — 52 micro-nodes, draft → reviewed

Authoring: Gemini-class model (48 slices), GLM-class model (4 slices),
maintainer's assistant editing and arithmetic-checking every slice.

Cross-review: Kimi-class model (different family from both authors)
reviewed all 52 slices in 8 batches — claims, model, worked example
and checkpoint answer re-derived per slice. Verdict: 52/52 pass,
no fixes required. One approximation noted as acceptable: PN-junction
"~60 mV per decade" rule labelled as rough in the text.

Human verification (reviewed → verified) remains pending for both
concept and micro nodes.

## 2026-12-28 — batch A different-family re-review

Reviewer: GLM-class model (different family from the Gemini-class
author), claims/model/example/checkpoint re-derived for all 6 nodes.
Verdict: 5 pass, 1 fix. Fix applied: `pll.cp-pll-architecture` called
the R_p/C_p/C_s filter "second-order"; with C_s the loop is third
order — wording corrected to type-II loop plus smoothing capacitor.
All 18 concept nodes now have different-family cross-review.

## 2026-12-28 — ADC domain, 18 nodes draft → reviewed

Authoring: GLM-class model drafts, maintainer's assistant rewriting
and arithmetic-checking (fixed a confused SAR example, a pipeline
self-correction artifact, a garbled low-power formula).
Cross-review: Kimi-class reviewer 6/6 pass; Gemini-class reviewer
11 pass + 1 fix (pipeline threshold convention clarified: input
range ±V_ref/2, thresholds ±V_ref/4). All 18 promoted to reviewed.

## 2026-12-29 — analog domain, 12 nodes draft → reviewed

Authoring: Antigravity (Gemini-class) M3 drafts. Cross-review: GLM-class
model (different family) in 4 batches of 3, claims/model/worked
example/checkpoint re-derived per node. Verdict: 12/12 pass, no fixes
required. Maintainer spot-checked formulas. RF and digital domains
(12 draft each) remain for the next batches. Human verification
Human verification (reviewed → verified) remains pending.

## 2026-12-31 — RF & digital domains, 24 nodes draft → reviewed

Authoring: Antigravity (Gemini-class) M3 drafts across RF (12 nodes) and Digital (12 nodes),
plus 24 corresponding lesson bundles and 96 quiz items.

Review & arithmetic verification: Python symbolic/numeric re-derivation + same-session
Antigravity audit across all 24 `.md` nodes and 24 `.json` lessons (note: separate
different-family subagent calls were blocked by the unattended Pachat workspace hook,
so this round relied on independent script re-derivation plus clean-room audit rather than
an external model family). Verdict: 22 pass, 2 fixes applied:

- `rf.linearity-hd-iip3`: Model line cited `sqrt(4/3)` vs `sqrt(0.145 * 4/3)`, which gives
  `8.39 dB` instead of `9.64 dB`. Corrected to `A_IIP3 = sqrt(4/3 * |a_1/a_3|)` vs
  `A_1dB = sqrt(0.145 * |a_1/a_3|)` (`10*log10((4/3)/0.145) = 9.64 dB`).
- `digital.ams-soc-verification`: Worked example (`FC = 95.0%, Y = 0.85`) rounded
  `1 - 0.85^0.05 = 0.008093` to `8,092 DPM` instead of `8,093 DPM`; corrected in both
  the concept node and `lessons/digital/ams-soc-verification.json`.

All 24 RF and Digital nodes promoted `draft` → `reviewed`. Human L5 domain verification
(`reviewed` → `verified`) remains pending.
