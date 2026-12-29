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
(reviewed → verified) remains pending.
