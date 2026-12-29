## Context Pack (目标与上下文边界)

- **Target Node / Volume / Module**: <!-- e.g., pll.loop-bandwidth-tradeoff / Vol II / site/ -->
- **Owned Layer (`docs/COLLAB.md`)**: `[ ] Web / Platform (site/, tools/)` · `[ ] Textbook (book/)` · `[ ] Shared Graph (content/, STATE.md noted)`
- **Summary of Change**:
  - 

## Acceptance Criteria (验收门禁 — 先于合并核验)

- [ ] Quantitative numbers state explicit assumptions (jitter figures include `[f1, f2]` integration band; `K_VCO` in `rad/(s·V)`; model/sim results never presented as silicon measurements).
- [ ] Zero copyrighted prose copied; textbook/paper citations used strictly as `evidence_refs` anchors.
- [ ] `python3 tools/validate.py content` → `PASS`
- [ ] `python3 tools/validate.py content --full` → `PASS (privacy=0)`
- [ ] `node tools/test_platform.js` → `PASS`

## Validation Receipt (粘贴实跑输出)

```text
# Paste output of validate.py (--full) and test_platform.js here
```

## Four-Point Merge Review (合并前四查)

- [ ] **1. File Ownership Diff**: `git diff --name-only` touches only declared files; cross-layer edits recorded in `book/STATE.md`.
- [ ] **2. Clean Worktree**: Zero untracked scratch files, temp screenshots, or stale artifacts committed.
- [ ] **3. Automated Gates Green**: L1/L2 DAG + L3 physics/quiz assertions + negative tests pass.
- [ ] **4. Privacy & NDA Red Line**: Zero foundry-NDA data, personal hostnames, local paths, or secret tokens (`privacy=0`).
