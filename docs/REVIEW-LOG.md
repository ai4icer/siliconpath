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

Known limitation: batch A could not get a different-family reviewer
in this round (alternative routes timed out); it received two
same-family passes plus assistant review. A different-family re-review
of batch A is queued before any node moves to `verified`.
