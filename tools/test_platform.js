#!/usr/bin/env node
/**
 * SiliconPath M8 Automated Platform & L3 Physics Verification Suite.
 * Pure Node.js (stdlib assert/fs/path), zero external npm dependencies.
 *
 * Usage: node tools/test_platform.js
 */
"use strict";

const assert = require("assert");
const fs = require("fs");
const path = require("path");

const ROOT = path.resolve(__dirname, "..");
const data = require(path.join(ROOT, "data.js"));
const lessonsBundle = require(path.join(ROOT, "site", "site-lessons.js"));
const { compilePath } = require(path.join(ROOT, "compiler.js"));
const { REVIEW_INTERVALS_DAYS, nextReviewState, dueReviewItems } = require(path.join(ROOT, "review.js"));
const anim = require(path.join(ROOT, "site", "animations.js"));
const SSearch = require(path.join(ROOT, "site", "search.js"));
const AiLab = require(path.join(ROOT, "site", "ai-lab.js"));

// ============================================================================
// 1. DAG & Path Compiler across all 5 Volume Capstones
// ============================================================================
const byId = {};
data.nodes.forEach(n => { byId[n.id] = n; });

const CAPSTONES = [
  "analog.layout-matching-pvt",
  "pll.frontier-clocking",
  "adc.frontier-converters",
  "rf.frontier-mmwave",
  "digital.ams-soc-verification",
];

CAPSTONES.forEach(capId => {
  assert(byId[capId], `missing capstone node ${capId}`);
  const res = compilePath(data, capId, []);
  assert(res.path.length >= 8, `capstone ${capId} path too short: ${res.path.length}`);
  assert.strictEqual(res.path[res.path.length - 1].id, capId, `path must end at ${capId}`);
  assert(res.micro.length > 0, `capstone ${capId} must include micro-slices`);

  const pos = {};
  res.path.forEach((n, i) => { pos[n.id] = i; });
  res.path.forEach(n => {
    (byId[n.id].prereqs || []).forEach(p => {
      if (p.type === "hard") {
        assert(pos[p.id] !== undefined, `hard prereq ${p.id} missing for ${n.id}`);
        assert(pos[p.id] < pos[n.id], `topo violation: ${p.id} (${pos[p.id]}) >= ${n.id} (${pos[n.id]})`);
      }
    });
  });
});

// Verify cross-domain inclusion & pruning on the 5-volume capstone
const fullSoC = compilePath(data, "digital.ams-soc-verification", []);
const socDomains = new Set(fullSoC.path.map(n => byId[n.id].domain));
assert(socDomains.size >= 4, `expected digital capstone to span >=4 domains, got ${[...socDomains].join(",")}`);
const prunedSoC = compilePath(data, "digital.ams-soc-verification", ["digital.rtl-to-gds-flow"]);
assert(prunedSoC.skipped.includes("digital.rtl-to-gds-flow"), "known node must appear in skipped");
assert(!prunedSoC.path.some(n => n.id === "digital.rtl-to-gds-flow"), "known node must be pruned from path");

// ============================================================================
// 2. Spaced-Review Scheduler (1 / 3 / 7 / 21 days)
// ============================================================================
const t0 = 1_700_000_000_000;
const DAY = 24 * 60 * 60 * 1000;
assert.deepStrictEqual(REVIEW_INTERVALS_DAYS, [1, 3, 7, 21]);
let s = nextReviewState(null, true, t0);
assert.strictEqual(s.step, 0);
assert.strictEqual(s.due, t0 + 1 * DAY);
s = nextReviewState(s, true, t0);
assert.strictEqual(s.step, 1);
assert.strictEqual(s.due, t0 + 3 * DAY);
s = nextReviewState(s, true, t0);
assert.strictEqual(s.step, 2);
assert.strictEqual(s.due, t0 + 7 * DAY);
s = nextReviewState(s, true, t0);
assert.strictEqual(s.step, 3);
assert.strictEqual(s.due, t0 + 21 * DAY);
s = nextReviewState(s, true, t0);
assert.strictEqual(s.step, 3, "interval must cap at 21 days");
s = nextReviewState(s, false, t0);
assert.strictEqual(s.step, 0, "miss must reset to 1 day");
assert.strictEqual(s.due, t0 + 1 * DAY);

const qTest = {
  b: { step: 0, due: t0 + 5000 },
  a: { step: 1, due: t0 + 1000 },
  future: { step: 2, due: t0 + 999999 },
};
assert.deepStrictEqual(dueReviewItems(qTest, t0 + 10000), ["a", "b"]);

// ============================================================================
// 3. L3 Physics Model Assertions (all 11 real-time Canvas models across 5 volumes)
// ============================================================================
const animList = anim.list();
assert.strictEqual(animList.length, 11, `expected 11 animations, got ${animList.length}`);
const animIds = new Set(animList.map(x => x.id));
const appJsSrc = fs.readFileSync(path.join(ROOT, "site", "app.js"), "utf8");
animList.forEach(a => {
  assert(appJsSrc.includes(`id: "${a.id}"`), `site/app.js renderAnimations() missing gallery entry for ${a.id}`);
});
const P = anim.physics;

// 3.0 millerBodeModel (Vol I Analog Two-Stage Miller Op-Amp)
const milUncomp = P.millerBodeModel({ ccPf: 0.0, rzOhm: 0, gm2Ms: 11.0, clPf: 10.0 });
const milRhp = P.millerBodeModel({ ccPf: 2.0, rzOhm: 0, gm2Ms: 3.5, clPf: 4.0 });
const milNull = P.millerBodeModel({ ccPf: 2.0, rzOhm: 90.909, gm2Ms: 11.0, clPf: 10.0 });
assert(milUncomp.pmDeg < 15, `uncompensated two-stage must have poor PM, got ${milUncomp.pmDeg}`);
assert(milNull.fp1ApproxHz < milUncomp.fp1UncompHz * 0.01, "Miller Cc must push dominant pole down >100x");
assert(milNull.fp2ApproxHz > milUncomp.fp2UncompHz * 50, "Miller Cc must split non-dominant pole up >50x");
assert.strictEqual(milRhp.zeroType, "rhp", "Rz=0 must create RHP feedforward zero");
assert(milRhp.undershootMv > 5, `RHP zero must produce negative initial step undershoot, got ${milRhp.undershootMv} mV`);
assert(milNull.pmDeg >= 58 && milNull.pmDeg <= 72, `Rz=1/gm2 worked-example preset must achieve PM~60-65°, got ${milNull.pmDeg}`);
assert(Math.abs(milNull.ugbwHz / 1e6 - 79.6) <= 10, `worked-example UGBW should be near 79.6 MHz, got ${milNull.ugbwHz / 1e6}`);
assert(milNull.overshootPct < 15, `well-compensated step overshoot should be <15%, got ${milNull.overshootPct}`);

// 3.1 pllLockModel
const pll = P.pllLockModel({ fcHz: 500e3, zeta: 0.707, dfOutHz: 40e6 });
assert(pll.pmDeg >= 64 && pll.pmDeg <= 67, `pllLockModel pmDeg=${pll.pmDeg}`);
const pllLast = pll.samples[pll.samples.length - 1];
assert(Math.abs(pllLast.dfMHz - 40.0) <= 0.4, `pllLockModel final dfMHz=${pllLast.dfMHz}`);
assert(Math.abs(pllLast.phiDeg) < 0.5, `pllLockModel final phiDeg=${pllLast.phiDeg}`);

// 3.2 phaseNoiseModel
const pn = P.phaseNoiseModel({ fBwHz: 527e3, linEqDbc: -150, vco1MDbc: -120 });
assert(Number.isFinite(pn.jitterFs) && pn.jitterFs > 0, `phaseNoiseModel jitterFs=${pn.jitterFs}`);
assert(pn.fOptHz >= 350e3 && pn.fOptHz <= 750e3, `phaseNoiseModel fOptHz=${pn.fOptHz}`);

// 3.2b pfdSpurModel (Vol II Ch 7 Ex 7.1, Ex 7.2 & Ex 7.4 quantitative chain)
const pfdDz = P.pfdSpurModel({ tRstPs: 40, tMinPs: 92.1, mismatchPct: 2.0, kvcoMHzPerV: 200, c2Pf: 5.0 });
assert.strictEqual(pfdDz.hasDeadZone, true, "t_rst=40ps < t_min=92.1ps must trigger dead zone");
assert(Math.abs(pfdDz.deadZoneHalfPs - 52.1) < 1e-6, `Ex 7.1 dead-zone half width must be 52.1 ps, got ${pfdDz.deadZoneHalfPs}`);
const pfdEx72 = P.pfdSpurModel({ fRefMHz: 40, icpUa: 200, tMinPs: 92.1, tRstPs: 292.1, mismatchPct: 2.0, kvcoMHzPerV: 200, c2Pf: 5.0 });
assert.strictEqual(pfdEx72.hasDeadZone, false, "t_on=200ps must eliminate dead zone");
assert(Math.abs(pfdEx72.dtStaticPs - 4.0) < 1e-6, `Ex 7.2 static offset must be 4.0 ps, got ${pfdEx72.dtStaticPs}`);
assert(Math.abs(pfdEx72.dphiStaticDeg - 0.0576) < 0.001, `Ex 7.2 static phase error must be 0.0576 deg, got ${pfdEx72.dphiStaticDeg}`);
assert(pfdEx72.pmLoopDeg >= 58, `nominal C2=5pF loop must maintain healthy PM >= 58 deg, got ${pfdEx72.pmLoopDeg}`);
const pfdOverC2 = P.pfdSpurModel({ fRefMHz: 40, icpUa: 200, tMinPs: 92.1, tRstPs: 220, mismatchPct: 3.0, kvcoMHzPerV: 200, c2Pf: 24.0 });
assert(pfdOverC2.pmLoopDeg < 40, `oversized C2=24pF must erode 3rd-order loop PM below 40 deg, got ${pfdOverC2.pmLoopDeg}`);
const pfdEx74 = P.pfdSpurModel({ fRefMHz: 40, kvcoMHzPerV: 200, vmOverrideMv: 1.0 });
assert(Math.abs(pfdEx74.spur1Dbc - (-52.0412)) < 0.02, `Ex 7.4(1) 1mV ripple @ 200MHz/V, 40MHz must give -52.04 dBc, got ${pfdEx74.spur1Dbc}`);
assert(Math.abs(pfdEx74.vmMax70Uv - 126.49) < 0.15, `Ex 7.4(2) -70 dBc max ripple must be 126.5 uV, got ${pfdEx74.vmMax70Uv}`);

// 3.3 samplingModel
const sm8 = P.samplingModel({ fInMHz: 62, fsMHz: 50, bits: 8 });
const sm10 = P.samplingModel({ fInMHz: 62, fsMHz: 50, bits: 10 });
assert.strictEqual(sm8.aliased, true, "62 MHz @ 50 MS/s must alias");
assert(Math.abs(sm8.fAliasMHz - 12.0) < 1e-6, `fAliasMHz=${sm8.fAliasMHz}`);
assert(Math.abs((sm10.sqnrIdealDb - sm8.sqnrIdealDb) - 12.0412) <= 0.1, `2-bit SQNR step=${sm10.sqnrIdealDb - sm8.sqnrIdealDb}`);

// 3.4 sigmaDeltaModel
for (const order of [0, 1, 2]) {
  const s32 = P.sigmaDeltaModel({ order, osr: 32, amp: 0.5, nFft: 1024 });
  const s64 = P.sigmaDeltaModel({ order, osr: 64, amp: 0.5, nFft: 1024 });
  const expGain = 6 * order + 3;
  assert(Math.abs((s64.sqnrIdealDb - s32.sqnrIdealDb) - expGain) <= 0.2, `SD OSR gain L=${order}`);
}
const sd64 = P.sigmaDeltaModel({ order: 2, osr: 64, amp: 0.5, nFft: 1024 });
assert(Math.abs(sd64.sqnrIdealDb - 85.2) <= 0.5, `SD L=2 OSR=64 sqnr=${sd64.sqnrIdealDb}`);

// 3.3b sarCdacModel (4-bit worked example 1.0V @ 1.6V -> 1010 + MSB reference droop missing codes)
const sarEx = P.sarCdacModel({ vrefV: 1.6, bits: 4, vinV: 1.0, msbDroopPct: 0, compOffsetMv: 0 });
assert.strictEqual(sarEx.binaryStr, "1010", `4-bit SAR 1.0V/1.6V must yield 1010, got ${sarEx.binaryStr}`);
assert.strictEqual(sarEx.missingCodeCount, 0, "ideal SAR must have 0 missing codes");
const sarDroop = P.sarCdacModel({ vrefV: 1.6, bits: 6, vinV: 0.76, msbDroopPct: 10.0, compOffsetMv: 0 });
assert(sarDroop.missingCodeCount >= 2, `10% MSB droop on 6-bit SAR must cause >=2 missing codes, got ${sarDroop.missingCodeCount}`);
assert(Math.abs(sarDroop.minDnlLsb - (-1.0)) < 1e-6, `missing code must show DNL = -1.0 LSB, got ${sarDroop.minDnlLsb}`);

// 3.4b smithMatchModel (2.4 GHz 250 Ohm -> 50 Ohm L-match worked example: Qm=2, Cp=530.5fF, Ls=6.63nH)
const smIdeal = P.smithMatchModel({ f0Ghz: 2.4, z0: 50, rlOhm: 250, xlOhm: 0, shuntCapFf: 530.52, seriesIndNh: 6.6315, indQ: 15 });
const smLossy = P.smithMatchModel({ f0Ghz: 2.4, z0: 50, rlOhm: 250, xlOhm: 0, shuntCapFf: 530.52, seriesIndNh: 6.6315, indQ: 5 });
assert(Math.abs(smIdeal.qm - 2.0) < 1e-6, `250->50 Ohm Qm must be 2.0, got ${smIdeal.qm}`);
assert(smIdeal.s11LosslessDb < -40, `exact lossless L-match must achieve S11 < -40 dB, got ${smIdeal.s11LosslessDb}`);
assert(smIdeal.s11Db < -20, `Q=15 L-match must achieve S11 < -20 dB, got ${smIdeal.s11Db}`);
assert(smLossy.ilDb > smIdeal.ilDb + 0.5, `Q=5 inductor must incur >0.5 dB more insertion loss than Q=15 (${smLossy.ilDb} vs ${smIdeal.ilDb})`);

// 3.5 rfCascadeModel
const rf1 = P.rfCascadeModel({ preLossDb: 1.5, lnaGainDb: 16, lnaNfDb: 2.0, lnaIip3Dbm: -2.0, mixerNfDb: 11.0, mixerGainDb: 6.0, mixerIip3Dbm: 10.0, pinDbm: -28, bwMhz: 20 });
const rf2 = P.rfCascadeModel({ preLossDb: 1.5, lnaGainDb: 16, lnaNfDb: 2.0, lnaIip3Dbm: -2.0, mixerNfDb: 11.0, mixerGainDb: 6.0, mixerIip3Dbm: 10.0, pinDbm: -27, bwMhz: 20 });
assert(Math.abs(rf1.nfTotDb - 4.23) <= 0.05, `RF Friis NF=${rf1.nfTotDb}`);
const dIm3Rel = (rf2.poutIm3Dbm - rf2.poutFundLinDbm) - (rf1.poutIm3Dbm - rf1.poutFundLinDbm);
assert(Math.abs(dIm3Rel - 2.0) <= 0.05, `RF 3:1 slope dRel=${dIm3Rel}`);
assert(Math.abs(rf1.sfdrDb - (2 / 3) * (rf1.iip3TotDbm - rf1.mdsDbm)) <= 0.05, `RF SFDR=${rf1.sfdrDb}`);

// 3.5b staTimingModel (Vol V STA Worked Example + Quiz Q1/Q2 + T_clk Hold invariance)
const staEx = P.staTimingModel({ tClkPs: 1000, tCombMaxPs: 760, tCombMinPs: 55, tSkewPs: -40 });
assert.strictEqual(staEx.setupSlackPs, 40, `Vol V STA worked example Setup slack must be +40 ps, got ${staEx.setupSlackPs}`);
assert.strictEqual(staEx.tMinPs, 960, `Vol V STA Quiz Q2 T_min must be 960 ps, got ${staEx.tMinPs}`);
const staHold1G = P.staTimingModel({ tClkPs: 1000, tCombMaxPs: 680, tCombMinPs: 20, tSkewPs: 30 });
const staHold500M = P.staTimingModel({ tClkPs: 2000, tCombMaxPs: 680, tCombMinPs: 20, tSkewPs: 30 });
assert.strictEqual(staHold1G.holdSlackPs, -10, `Vol V STA Quiz Q1 Hold slack must be -10 ps, got ${staHold1G.holdSlackPs}`);
assert.strictEqual(staHold500M.holdSlackPs, -10, "Stretching T_clk from 1000 ps to 2000 ps MUST NOT change Hold slack");
assert.strictEqual(staHold500M.setupSlackPs - staHold1G.setupSlackPs, 1000, "Stretching T_clk by +1000 ps must increase Setup slack by +1000 ps");

// 3.6 serdesEyeModel
const eyeClosed = P.serdesEyeModel({ channelLossDb: 18, ctleBoostDb: 0, dfeTap1Mv: 0, rjRmsPs: 0.7 });
const eyeOpen = P.serdesEyeModel({ channelLossDb: 18, ctleBoostDb: 7, dfeTap1Mv: 55, rjRmsPs: 0.7 });
assert.strictEqual(eyeClosed.isOpen, false, "unequalized 18dB eye must be closed");
assert(eyeClosed.eyeHeightMv < 60, `unequalized EH=${eyeClosed.eyeHeightMv}`);
assert.strictEqual(eyeOpen.isOpen, true, "CTLE+DFE eye must be open");
assert(eyeOpen.eyeHeightMv > 180, `equalized EH=${eyeOpen.eyeHeightMv}`);
assert(eyeOpen.eyeHeightMv - eyeClosed.eyeHeightMv > 120, "CTLE+DFE must open eye by >120 mV");
assert(Math.abs(eyeOpen.hPost1EqMv) < Math.abs(eyeOpen.hPost1RawMv), "DFE must reduce post-cursor ISI");

// ============================================================================
// 4. Full Lesson + Micro Quiz & Content Hygiene Audit
// Counts are data-driven (content grows over time); floors guard against
// accidental deletions, cross-checks guard against bundle drift.
// ============================================================================
assert(data.nodes.length >= 72, `expected >=72 concept nodes, got ${data.nodes.length}`);
assert(data.micro.length >= 52, `expected >=52 micro-nodes, got ${data.micro.length}`);
const missingLessons = data.nodes.filter(n => !n.has_full_lesson).map(n => n.id);
assert.strictEqual(missingLessons.length, 0, `missing full lessons: ${missingLessons.join(",")}`);

const fullLessons = lessonsBundle.fullLessons || {};
const zhMicro = lessonsBundle.zhMicro || {};
assert.strictEqual(Object.keys(fullLessons).length, data.nodes.length,
  `fullLessons (${Object.keys(fullLessons).length}) must cover every concept node (${data.nodes.length})`);
assert.strictEqual(Object.keys(zhMicro).length, data.micro.length,
  `zhMicro (${Object.keys(zhMicro).length}) must cover every micro-node (${data.micro.length})`);
data.micro.forEach(m => assert(zhMicro[m.id], `zhMicro missing entry for micro-node ${m.id}`));

function validateQuizItem(q, ctxLabel) {
  assert(q && (q.type === "mcq" || q.type === "numeric"), `${ctxLabel}: bad quiz type ${q && q.type}`);
  assert(typeof q.prompt === "string" && q.prompt.trim().length > 0, `${ctxLabel}: empty prompt`);
  assert(typeof q.explanation === "string" && q.explanation.trim().length > 0, `${ctxLabel}: empty explanation`);
  if (q.type === "mcq") {
    assert(Array.isArray(q.options) && q.options.length >= 3, `${ctxLabel}: mcq needs >=3 options`);
    assert(Number.isInteger(q.answer) && q.answer >= 0 && q.answer < q.options.length, `${ctxLabel}: bad mcq answer ${q.answer}`);
  } else {
    assert(Number.isFinite(q.answer), `${ctxLabel}: non-finite numeric answer`);
    assert(Number.isFinite(q.tolerance) && q.tolerance > 0, `${ctxLabel}: bad tolerance ${q.tolerance}`);
  }
}

function scanStrings(val, ctxLabel) {
  if (typeof val === "string") {
    assert(!/[\x00-\x1f]/.test(val), `${ctxLabel}: control char found`);
    assert(!/\\n(?![a-zA-Z])/.test(val), `${ctxLabel}: literal \\n leak found`);
    assert(!/github\.com\/[^"'\s]+\/blob\//.test(val), `${ctxLabel}: forbidden github blob link`);
  } else if (Array.isArray(val)) {
    val.forEach((x, i) => scanStrings(x, `${ctxLabel}[${i}]`));
  } else if (val && typeof val === "object") {
    Object.entries(val).forEach(([k, v]) => scanStrings(v, `${ctxLabel}.${k}`));
  }
}

let lessonQuizCount = 0;
let microQuizCount = 0;
let animMounts = 0;
let figRefs = 0;
let obstacleCount = 0;
let derivationCount = 0;
let anchoredLessons = 0;

Object.entries(fullLessons).forEach(([id, lesson]) => {
  scanStrings(lesson, id);
  assert(Array.isArray(lesson.quiz) && lesson.quiz.length === 4, `${id}: expected 4 quiz items`);
  assert(lesson.pass_score >= 1 && lesson.pass_score <= lesson.quiz.length, `${id}: invalid pass_score`);
  assert(lesson.book_anchor && lesson.book_anchor.page >= 1, `${id}: missing PDF book_anchor`);
  anchoredLessons++;
  lesson.quiz.forEach((q, i) => { validateQuizItem(q, `${id}.quiz[${i}]`); lessonQuizCount++; });
  let lessonFigs = 0;
  (lesson.sections || []).forEach(sec => {
    if (sec.obstacle || (sec.obstacles && sec.obstacles.length)) obstacleCount++;
    if (sec.derivation && Array.isArray(sec.derivation.steps) && sec.derivation.steps.length >= 2) derivationCount++;
    if (sec.figures) {
      sec.figures.forEach(fig => {
        figRefs++;
        lessonFigs++;
        assert(fs.existsSync(path.join(ROOT, fig.src)), `${id}: missing figure ${fig.src}`);
      });
    }
    if (sec.anim_slot) {
      animMounts++;
      assert(animIds.has(sec.anim_slot.id), `${id}: unknown anim_slot ${sec.anim_slot.id}`);
    }
  });
  assert(lessonFigs >= 1, `${id}: lesson has 0 SVG figures!`);
});
assert.strictEqual(anchoredLessons, data.nodes.length, `expected ${data.nodes.length} PDF-anchored lessons, got ${anchoredLessons}`);
assert(obstacleCount >= data.nodes.length, `expected >=72 obstacle cards across lessons, got ${obstacleCount}`);
assert(derivationCount >= data.nodes.length, `expected >=72 slow-motion derivations across lessons, got ${derivationCount}`);

Object.entries(zhMicro).forEach(([id, item]) => {
  scanStrings(item, id);
  validateQuizItem(item.quiz, `${id}.quiz`);
  microQuizCount++;
});

const totalQuizzes = lessonQuizCount + microQuizCount;
assert.strictEqual(lessonQuizCount, data.nodes.length * 4, `expected ${data.nodes.length * 4} lesson quizzes (4/lesson), got ${lessonQuizCount}`);
assert.strictEqual(microQuizCount, data.micro.length, `expected ${data.micro.length} micro quizzes (1/micro), got ${microQuizCount}`);
assert.strictEqual(totalQuizzes, lessonQuizCount + microQuizCount, `total quizzes ${totalQuizzes} != lesson+micro`);
assert(totalQuizzes >= 340, `expected >=340 total quizzes, got ${totalQuizzes}`);
assert.strictEqual(animMounts, 23, `expected 23 anim_slot mounts, got ${animMounts}`);

// ============================================================================
// 5. Bilingual Instant Search & Alias Recall Audit
// ============================================================================
const searchIndex = SSearch.buildIndex(data, lessonsBundle);
assert.strictEqual(searchIndex.length, data.nodes.length + data.micro.length, "search index must cover all nodes + micro");

const SEARCH_CASES = [
  ["Miller", "analog.ota-and-opamp"],
  ["米勒", "analog.ota-and-opamp"],
  ["密勒", "analog.ota-and-opamp"],
  ["Smith Chart", "rf.impedance-matching-smith"],
  ["史密斯圆图", "rf.impedance-matching-smith"],
  ["smithchart", "rf.impedance-matching-smith"],
  ["gm/Id", "analog.gmid-methodology"],
  ["gmid", "analog.gmid-methodology"],
  ["眼图", "digital.high-speed-io-channels"],
  ["IIP3", "rf.linearity-hd-iip3"],
  ["TDC", "pll.tdc-fundamentals"],
  ["LDO", "analog.ldo-regulator"],
  ["Setup", "digital.static-timing-analysis"],
  ["建立时间", "digital.static-timing-analysis"],
  ["相位噪声", "pll.phase-noise-and-jitter"],
  ["波特图", "analog.feedback-stability"],
  ["sar cap", "adc.sar-architecture"],
  ["零简并点", "analog.bandgap-reference"],
  ["WPE", "analog.layout-matching-pvt"],
  ["噪声折叠", "pll.fractional-n-sigma-delta"],
  ["Bondwire", "rf.lna-design"],
  ["Error Propagation", "digital.serdes-equalization"],
  ["CMFB", "analog.ota-and-opamp"],
  ["鉴相死区", "pll.divider-and-pfd"],
  ["Kickback", "adc.comparator-design"],
  ["总线撕裂", "digital.clock-tree-cdc"],
];

SEARCH_CASES.forEach(([q, expectedId]) => {
  const hits = SSearch.search(searchIndex, q, 10);
  assert(hits.length > 0, `search("${q}") returned 0 hits`);
  assert(
    hits.slice(0, 5).some(h => h.id === expectedId),
    `search("${q}") top-5 [${hits.slice(0, 5).map(h => h.id).join(", ")}] missing ${expectedId}`
  );
});

// ============================================================================
// 6. AI Collaboration Lab & 10-Skill Durable AI-IC Audit Suite
// ============================================================================
assert.strictEqual(AiLab.MATURITY_LEVELS.length, 5, "expected 5 AI collaboration maturity levels (L1-L5)");
assert.strictEqual(AiLab.READINESS_BLOCKERS.length, 4, "expected 4 readiness blocker prescriptions");
assert.strictEqual(AiLab.FAULT_CHALLENGES.length, 10, "expected 10 graded AI-IC durable-skill & fault-audit challenges");
const faultDomains = new Set(AiLab.FAULT_CHALLENGES.map(c => c.domain));
assert.strictEqual(faultDomains.size, 5, "planted-fault audits must cover all 5 volumes");
AiLab.FAULT_CHALLENGES.forEach(ch => {
  assert(byId[ch.lessonId], `audit challenge ${ch.id} references unknown lessonId ${ch.lessonId}`);
  const okRes = AiLab.gradeChallenge(ch, ch.answer);
  assert.strictEqual(okRes.answered && okRes.ok, true, `audit challenge ${ch.id} must pass on true answer`);
  const badVal = ch.type === "mcq" ? (ch.answer + 1) % ch.options_zh.length : ch.answer + (ch.tolerance * 5 + 10);
  const badRes = AiLab.gradeChallenge(ch, badVal);
  assert.strictEqual(badRes.ok, false, `audit challenge ${ch.id} must reject wrong answer`);
});

// ============================================================================
// 7. Experience Cards Coverage & Node-Anchor Audit
// ============================================================================
const expCards = lessonsBundle.experienceCards || [];
assert.strictEqual(expCards.length, 20, `expected 20 experience cards, got ${expCards.length}`);
const expDomains = new Set(expCards.map(c => c.domain));
assert.strictEqual(expDomains.size, 5, "experience cards must span all 5 domains");
["analog", "pll", "adc", "rf", "digital"].forEach(dk => {
  const cnt = expCards.filter(c => c.domain === dk).length;
  assert.strictEqual(cnt, 4, `expected 4 experience cards in domain ${dk}, got ${cnt}`);
});
expCards.forEach(c => {
  scanStrings(c, c.id);
  assert(Array.isArray(c.nodes) && c.nodes.length >= 1, `${c.id}: empty nodes`);
  c.nodes.forEach(nid => assert(byId[nid], `${c.id}: unknown node ${nid}`));
  assert(Array.isArray(c.evidence_refs) && c.evidence_refs.length >= 1, `${c.id}: missing evidence_refs`);
});

console.log(
  `PASS (test_platform): 5/5 capstone paths, review 1/3/7/21d ok, ` +
  `${animList.length}/${animList.length} L3 physics models ok, ${data.nodes.length} lessons + ${data.micro.length} micro = ${totalQuizzes} auto-graded quizzes ok ` +
  `(figs=${figRefs}, animMounts=${animMounts}, search=${SEARCH_CASES.length}/${SEARCH_CASES.length}, aiAudits=${AiLab.FAULT_CHALLENGES.length}/10, expCards=${expCards.length})`
);
