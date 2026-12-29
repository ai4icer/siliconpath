// SiliconPath M2 — Pure Canvas/SVG Real-Time Physics Animations
// Zero video files, zero AI bitmaps, zero external JS libraries.
// Linear/ideal textbook models for intuition building (not silicon measurements).
(function () {
  "use strict";

  const PAL = {
    paper: "#ffffff",
    bgSoft: "#faf9f5",
    ink: "#17203a",
    inkSoft: "#33415f",
    muted: "#5b6a8c",
    grid: "#ebe7dc",
    axis: "#c5bfb0",
    accent: "#0b6bcb",
    accentSoft: "rgba(11, 107, 203, 0.14)",
    accent2: "#c2410c",
    accent2Soft: "rgba(194, 65, 12, 0.14)",
    ok: "#15803d",
    okSoft: "rgba(21, 128, 61, 0.11)",
    bad: "#b91c1c",
    badSoft: "rgba(185, 28, 28, 0.12)",
    slate: "#94a3b8",
  };

  const ANIM_META = [
    {
      id: "pll-lock",
      title: "PLL 频率跳变锁定过程",
      subtitle: "Type-II 二阶线性环路阶跃响应与实时相位表盘",
    },
    {
      id: "phase-noise-bw",
      title: "相位噪声带宽分工与实时积分抖动",
      subtitle: "10 kHz–20 MHz 积分抖动 U 形谷底与边沿余辉（对齐例 3.2）",
    },
    {
      id: "sampling-quantization",
      title: "采样混叠折叠与量化阶梯仿真",
      subtitle: "奈奎斯特折叠倒转、±0.5 LSB 误差带与 256 点 DFT 量化噪底",
    },
    {
      id: "sigma-delta-shaping",
      title: "Sigma-Delta 调制与噪声整形仿真",
      subtitle: "1-bit 脉冲密度流、NTF (1−z⁻¹)^L 推噪与 OSR/ENOB 实时权衡",
    },
    {
      id: "rf-link-linearity",
      title: "RF 接收机级联预算与双音三阶交调（IIP3 / SFDR）仿真",
      subtitle: "Friis 噪声系数、级联 IIP3、双音 IM3 3:1 斜率与无杂散动态范围",
    },
    {
      id: "serdes-eye-sta",
      title: "高速 SerDes 信道损耗、CTLE/DFE 均衡与实时眼图仿真",
      subtitle: "码间串扰 ISI 脉冲拖尾、连续时间均衡与判决反馈开眼全过程",
    },
  ];

  const activeCleanups = [];

  function cleanup() {
    while (activeCleanups.length) {
      const fn = activeCleanups.pop();
      try { fn(); } catch (e) {}
    }
  }

  function list() {
    return ANIM_META.slice();
  }

  // =========================================================================
  // Pure Physics Models (browser + Node testable)
  // =========================================================================

  function pllLockModel(opts) {
    const fcHz = opts.fcHz;
    const zeta = opts.zeta;
    const dfOutHz = opts.dfOutHz;
    const N = opts.N != null ? opts.N : 60;
    const fRefHz = opts.fRefHz != null ? opts.fRefHz : 40e6;
    const kvcoHzPerV = opts.kvcoHzPerV != null ? opts.kvcoHzPerV : 200e6;

    const kvcoRad = 2 * Math.PI * kvcoHzPerV; // rad/(s*V)
    const omegaC = 2 * Math.PI * fcHz;
    const u = Math.sqrt(2 * zeta * zeta + Math.sqrt(4 * Math.pow(zeta, 4) + 1));
    const omegaN = omegaC / u;
    const fnHz = omegaN / (2 * Math.PI);
    const pmDeg = Math.atan(2 * zeta * u) * 180 / Math.PI;
    const fzHz = fnHz / (2 * zeta);
    const dvFinalV = (2 * Math.PI * dfOutHz) / kvcoRad;
    const dwRef = (2 * Math.PI * dfOutHz) / N;

    function evalAt(t) {
      let ef, phiRad;
      if (zeta < 0.9999) {
        const sq = Math.sqrt(1 - zeta * zeta);
        const wd = omegaN * sq;
        const d = Math.exp(-zeta * omegaN * t);
        ef = d * (Math.cos(wd * t) - (zeta / sq) * Math.sin(wd * t));
        phiRad = (dwRef / wd) * d * Math.sin(wd * t);
      } else if (zeta <= 1.0001) {
        const d = Math.exp(-omegaN * t);
        ef = d * (1 - omegaN * t);
        phiRad = dwRef * t * d;
      } else {
        const sq = Math.sqrt(zeta * zeta - 1);
        const wr = omegaN * sq;
        const s1 = zeta - sq;
        const s2 = zeta + sq;
        const E1 = Math.exp(-s1 * omegaN * t);
        const E2 = Math.exp(-s2 * omegaN * t);
        ef = 0.5 * (E1 + E2) - (zeta / (2 * sq)) * (E1 - E2);
        phiRad = (dwRef / (2 * wr)) * (E1 - E2);
      }
      const y = 1 - ef;
      const dfMHz = y * (dfOutHz / 1e6);
      const dvMv = y * dvFinalV * 1000;
      const phiDeg = phiRad * 180 / Math.PI;
      return { t, y, dfMHz, dvMv, phiRad, phiDeg };
    }

    const tMax = Math.max(8e-6, Math.min(60e-6, 9 / (Math.min(zeta, 1.0) * omegaN)));
    const nPts = 360;
    const samples = [];
    let maxY = 0;
    let peakPhiDeg = 0;
    let lastOutsideIdx = 0;
    for (let i = 0; i <= nPts; i++) {
      const t = (tMax * i) / nPts;
      const s = evalAt(t);
      samples.push(s);
      if (s.y > maxY) maxY = s.y;
      if (Math.abs(s.phiDeg) > peakPhiDeg) peakPhiDeg = Math.abs(s.phiDeg);
      if (Math.abs(s.y - 1) > 0.02) lastOutsideIdx = i;
    }

    const overshootPct = Math.max(0, (maxY - 1) * 100);
    const tLockUs = (samples[lastOutsideIdx].t) * 1e6;
    const cycleSlipRisk = peakPhiDeg > 180;

    return {
      fcHz, zeta, dfOutHz, N, fRefHz, kvcoHzPerV, kvcoRad,
      omegaC, omegaN, fnHz, pmDeg, fzHz, dvFinalV, dvFinalMv: dvFinalV * 1000,
      dwRef, tMax, samples, overshootPct, tLockUs, peakPhiDeg, cycleSlipRisk,
      evalAt,
    };
  }

  function evalPhaseNoisePoint(cfg) {
    const fBwHz = cfg.fBwHz;
    const linEqDbc = cfg.linEqDbc != null ? cfg.linEqDbc : -150;
    const vco1MDbc = cfg.vco1MDbc != null ? cfg.vco1MDbc : -120;
    const N = cfg.N != null ? cfg.N : 60;
    const f0Hz = cfg.f0Hz != null ? cfg.f0Hz : 2.4e9;
    const f1Hz = cfg.f1Hz != null ? cfg.f1Hz : 10e3;
    const f2Hz = cfg.f2Hz != null ? cfg.f2Hz : 20e6;
    const mode = cfg.mode || "type2";
    const zeta = cfg.zeta != null ? cfg.zeta : 0.707;

    const linOutDbc = linEqDbc + 20 * Math.log10(N);
    const lIn = Math.pow(10, linOutDbc / 10);
    const lVco1M = Math.pow(10, vco1MDbc / 10);
    const fOptHz = 1e6 * Math.pow(10, (vco1MDbc - linOutDbc) / 20);

    const nPts = 320;
    const freqs = [];
    const refPsd = [];
    const vcoPsd = [];
    const totPsd = [];
    const freeVcoPsd = [];
    const logF1 = Math.log10(f1Hz);
    const logF2 = Math.log10(f2Hz);

    const uScale = Math.sqrt(2 * zeta * zeta + Math.sqrt(4 * Math.pow(zeta, 4) + 1));
    const fn = fBwHz / uScale;

    for (let i = 0; i <= nPts; i++) {
      const f = Math.pow(10, logF1 + ((logF2 - logF1) * i) / nPts);
      const lVco = lVco1M * Math.pow(1e6 / f, 2);
      let refTerm, vcoTerm;
      if (mode === "brickwall") {
        refTerm = f <= fBwHz ? lIn : 0;
        vcoTerm = f > fBwHz ? lVco : 0;
      } else {
        const u = f / fn;
        const twoZetaU = 2 * zeta * u;
        const denom = Math.pow(1 - u * u, 2) + twoZetaU * twoZetaU;
        const hLp2 = (1 + twoZetaU * twoZetaU) / denom;
        const hHp2 = Math.pow(u, 4) / denom;
        refTerm = lIn * hLp2;
        vcoTerm = lVco * hHp2;
      }
      freqs.push(f);
      freeVcoPsd.push(lVco);
      refPsd.push(refTerm);
      vcoPsd.push(vcoTerm);
      totPsd.push(refTerm + vcoTerm);
    }

    let varRef = 0;
    let varVco = 0;
    if (mode === "brickwall") {
      varRef = 2 * lIn * Math.max(0, Math.min(fBwHz, f2Hz) - f1Hz);
      varVco = 2 * lVco1M * 1e12 * Math.max(0, 1 / Math.max(fBwHz, f1Hz) - 1 / f2Hz);
    } else {
      for (let i = 1; i < freqs.length; i++) {
        const df = freqs[i] - freqs[i - 1];
        varRef += (refPsd[i - 1] + refPsd[i]) * df; // includes factor 2 * 0.5
        varVco += (vcoPsd[i - 1] + vcoPsd[i]) * df;
      }
    }

    const varTot = Math.max(1e-30, varRef + varVco);
    const sigmaPhiRad = Math.sqrt(varTot);
    const sigmaPhiDeg = (sigmaPhiRad * 180) / Math.PI;
    const jitterFs = (sigmaPhiRad / (2 * Math.PI * f0Hz)) * 1e15;
    const refFrac = varRef / varTot;
    const vcoFrac = varVco / varTot;

    return {
      fBwHz, linEqDbc, linOutDbc, vco1MDbc, N, f0Hz, f1Hz, f2Hz, mode, zeta,
      lIn, lVco1M, fOptHz, freqs, freeVcoPsd, refPsd, vcoPsd, totPsd,
      varRef, varVco, varTot, sigmaPhiRad, sigmaPhiDeg, jitterFs, refFrac, vcoFrac,
    };
  }

  function phaseNoiseModel(opts) {
    const pt = evalPhaseNoisePoint(opts);
    const sweepMin = 30e3;
    const sweepMax = 4e6;
    const nSweep = 55;
    const uCurve = [];
    let minJitterFs = Infinity;
    let fBestModeHz = pt.fOptHz;
    const sweepList = [];
    for (let i = 0; i <= nSweep; i++) {
      sweepList.push(sweepMin * Math.pow(sweepMax / sweepMin, i / nSweep));
    }
    if (pt.fOptHz >= sweepMin && pt.fOptHz <= sweepMax) sweepList.push(pt.fOptHz);
    if (opts.fBwHz >= sweepMin && opts.fBwHz <= sweepMax) sweepList.push(opts.fBwHz);
    sweepList.sort((a, b) => a - b);
    for (let i = 0; i < sweepList.length; i++) {
      const fBw = sweepList[i];
      const s = evalPhaseNoisePoint(Object.assign({}, opts, { fBwHz: fBw }));
      uCurve.push({ fBwHz: fBw, jitterFs: s.jitterFs });
      if (s.jitterFs < minJitterFs) {
        minJitterFs = s.jitterFs;
        fBestModeHz = fBw;
      }
    }
    return Object.assign({}, pt, { uCurve, minJitterFs, fBestModeHz });
  }

  function samplingModel(opts) {
    const fInMHz = opts.fInMHz;
    const fsMHz = opts.fsMHz;
    const bits = opts.bits;
    const vfs = opts.vfs != null ? opts.vfs : 1.0;
    const nDft = opts.nDft != null ? opts.nDft : 256;

    const fNyqMHz = fsMHz / 2;
    const zone = fInMHz <= 0 ? 1 : Math.floor((fInMHz - 1e-12) / fNyqMHz) + 1;
    const rem = ((fInMHz % fsMHz) + fsMHz) % fsMHz;
    let fAliasMHz, inverted;
    if (rem <= fNyqMHz) {
      fAliasMHz = rem;
      inverted = false;
    } else {
      fAliasMHz = fsMHz - rem;
      inverted = true;
    }
    const aliased = fInMHz > fNyqMHz + 1e-9;

    const levels = Math.pow(2, bits);
    const lsb = vfs / levels;
    const amp = vfs / 2;

    function quantize(v) {
      let idx = Math.floor((v + amp) / lsb);
      if (idx < 0) idx = 0;
      if (idx >= levels) idx = levels - 1;
      return -amp + (idx + 0.5) * lsb;
    }

    const sqnrIdealDb = 6.0206 * bits + 1.7609;
    const rmsNoiseV = lsb / Math.sqrt(12);

    const xRaw = new Array(nDft);
    const xQ = new Array(nDft);
    const err = new Array(nDft);
    const win = new Array(nDft);
    let sumW = 0;
    let maxErr = 0;
    for (let n = 0; n < nDft; n++) {
      const v = amp * Math.sin(2 * Math.PI * (fInMHz / fsMHz) * n);
      const q = quantize(v);
      const e = q - v;
      const w = 0.5 * (1 - Math.cos((2 * Math.PI * n) / (nDft - 1)));
      xRaw[n] = v;
      xQ[n] = q;
      err[n] = e;
      win[n] = w;
      sumW += w;
      if (Math.abs(e) > maxErr) maxErr = Math.abs(e);
    }

    const half = nDft / 2;
    const magDb = new Array(half + 1);
    const binFreqsMHz = new Array(half + 1);
    let peakBin = 1;
    let peakDb = -Infinity;
    for (let k = 0; k <= half; k++) {
      let re = 0;
      let im = 0;
      const cStep = (-2 * Math.PI * k) / nDft;
      for (let n = 0; n < nDft; n++) {
        const s = xQ[n] * win[n];
        const ang = cStep * n;
        re += s * Math.cos(ang);
        im += s * Math.sin(ang);
      }
      const scale = (k === 0 || k === half) ? (amp * sumW) : (amp * sumW * 0.5);
      const mag = Math.hypot(re, im) / scale;
      const db = Math.max(-110, 20 * Math.log10(Math.max(mag, 1e-6)));
      magDb[k] = db;
      binFreqsMHz[k] = (k * fsMHz) / nDft;
      if ((k > 0 || fAliasMHz < 0.1) && db > peakDb) {
        peakDb = db;
        peakBin = k;
      }
    }

    const peakFreqMHz = binFreqsMHz[peakBin];

    return {
      fInMHz, fsMHz, bits, vfs, nDft, fNyqMHz, zone, fAliasMHz, inverted, aliased,
      levels, lsb, amp, quantize, sqnrIdealDb, rmsNoiseV,
      xRaw, xQ, err, maxErr, magDb, binFreqsMHz, peakBin, peakDb, peakFreqMHz,
    };
  }

  function fftRadix2(re, im) {
    const n = re.length;
    for (let i = 1, j = 0; i < n; i++) {
      let bit = n >> 1;
      for (; j & bit; bit >>= 1) j ^= bit;
      j ^= bit;
      if (i < j) {
        let t = re[i]; re[i] = re[j]; re[j] = t;
        t = im[i]; im[i] = im[j]; im[j] = t;
      }
    }
    for (let len = 2; len <= n; len <<= 1) {
      const ang = (-2 * Math.PI) / len;
      const wlenRe = Math.cos(ang);
      const wlenIm = Math.sin(ang);
      for (let i = 0; i < n; i += len) {
        let wRe = 1;
        let wIm = 0;
        const halfLen = len >> 1;
        for (let j = 0; j < halfLen; j++) {
          const uRe = re[i + j];
          const uIm = im[i + j];
          const vRe = re[i + j + halfLen] * wRe - im[i + j + halfLen] * wIm;
          const vIm = re[i + j + halfLen] * wIm + im[i + j + halfLen] * wRe;
          re[i + j] = uRe + vRe;
          im[i + j] = uIm + vIm;
          re[i + j + halfLen] = uRe - vRe;
          im[i + j + halfLen] = uIm - vIm;
          const nxtRe = wRe * wlenRe - wIm * wlenIm;
          wIm = wRe * wlenIm + wIm * wlenRe;
          wRe = nxtRe;
        }
      }
    }
  }

  function sigmaDeltaModel(opts) {
    const order = opts.order != null ? opts.order : 1;
    const osr = opts.osr != null ? opts.osr : 32;
    const amp = opts.amp != null ? opts.amp : 0.5;
    const nFft = opts.nFft != null ? opts.nFft : 1024;

    const bandBin = Math.max(2, Math.floor(nFft / (2 * osr)));
    const kSig = Math.max(1, Math.min(5, Math.floor(bandBin * 0.45)));
    const x = new Array(nFft);
    const y = new Array(nFft);

    // Deterministic PRNG for tiny TPDF dither in order=0 baseline
    let seed = 13379;
    function rand() {
      seed = (seed * 16807) % 2147483647;
      return (seed - 1) / 2147483646;
    }

    let u1 = 0;
    let u2 = 0;
    let yp = 0;
    for (let n = 0; n < nFft; n++) {
      const xv = amp * Math.sin((2 * Math.PI * kSig * n) / nFft);
      x[n] = xv;
      if (order === 0) {
        const dith = (rand() - rand()) * 0.25;
        y[n] = xv + dith >= 0 ? 1 : -1;
      } else if (order === 1) {
        u1 += xv - yp;
        yp = u1 >= 0 ? 1 : -1;
        y[n] = yp;
      } else {
        // Boser-Wooley 2nd-order CIFB: exact Y = X + (1 - z^-1)^2 E
        u1 += xv - yp;
        u2 += u1 - yp;
        yp = u2 >= 0 ? 1 : -1;
        y[n] = yp;
      }
    }

    // Simple centered moving-average LPF reconstruction of 1-bit PDM stream
    const winW = Math.max(5, Math.min(41, Math.round(osr * 0.75)));
    const halfW = Math.floor(winW / 2);
    const yFilt = new Array(nFft);
    for (let n = 0; n < nFft; n++) {
      let acc = 0;
      let cnt = 0;
      for (let d = -halfW; d <= halfW; d++) {
        const idx = (n + d + nFft) % nFft;
        acc += y[idx];
        cnt++;
      }
      yFilt[n] = acc / cnt;
    }

    // Hann-windowed radix-2 FFT
    const re = new Float64Array(nFft);
    const im = new Float64Array(nFft);
    let sumW = 0;
    for (let n = 0; n < nFft; n++) {
      const w = 0.5 * (1 - Math.cos((2 * Math.PI * n) / (nFft - 1)));
      re[n] = y[n] * w;
      im[n] = 0;
      sumW += w;
    }
    fftRadix2(re, im);

    const half = nFft / 2;
    const fNorm = new Array(half + 1);
    const magDb = new Array(half + 1);
    let inBandNoisePwr = 0;
    let totalNoisePwr = 0;
    for (let k = 0; k <= half; k++) {
      fNorm[k] = k / nFft;
      const scale = (k === 0 || k === half) ? sumW : (sumW * 0.5);
      const mag = Math.hypot(re[k], im[k]) / scale;
      magDb[k] = Math.max(-115, 20 * Math.log10(Math.max(mag, 1e-6)));
      if (k >= 1 && Math.abs(k - kSig) > 2) {
        const pwr = mag * mag;
        totalNoisePwr += pwr;
        if (k <= bandBin) inBandNoisePwr += pwr;
      }
    }

    const oobNoisePct = totalNoisePwr > 0 ? ((1 - inBandNoisePwr / totalNoisePwr) * 100) : 0;
    const slopeDbPerDec = 20 * order;
    const gainPerOctDb = 6 * order + 3;
    const sqnrBase = 6.0206 + 1.7609; // 1-bit ideal full-scale sine: 7.7815 dB
    let sqnrIdealDb;
    if (order === 0) {
      sqnrIdealDb = sqnrBase + 10 * Math.log10(osr);
    } else if (order === 1) {
      sqnrIdealDb = sqnrBase - 10 * Math.log10((Math.PI * Math.PI) / 3) + 30 * Math.log10(osr);
    } else {
      sqnrIdealDb = sqnrBase - 10 * Math.log10(Math.pow(Math.PI, 4) / 5) + 50 * Math.log10(osr);
    }
    const enobIdeal = Math.max(1, (sqnrIdealDb - 1.7609) / 6.0206);

    return {
      order, osr, amp, nFft, bandBin, fBandNorm: 1 / (2 * osr), kSig,
      x, y, yFilt, fNorm, magDb,
      slopeDbPerDec, gainPerOctDb, sqnrIdealDb, enobIdeal, oobNoisePct,
    };
  }

  function rfCascadeModel(opts) {
    const o = opts || {};
    const preLossDb = o.preLossDb != null ? o.preLossDb : 1.5;
    const lnaGainDb = o.lnaGainDb != null ? o.lnaGainDb : 16.0;
    const lnaNfDb = o.lnaNfDb != null ? o.lnaNfDb : 2.0;
    const lnaIip3Dbm = o.lnaIip3Dbm != null ? o.lnaIip3Dbm : -2.0;
    const mixerNfDb = o.mixerNfDb != null ? o.mixerNfDb : 11.0;
    const mixerGainDb = o.mixerGainDb != null ? o.mixerGainDb : 6.0;
    const mixerIip3Dbm = o.mixerIip3Dbm != null ? o.mixerIip3Dbm : 10.0;
    const pinDbm = o.pinDbm != null ? o.pinDbm : -28.0;
    const bwMhz = o.bwMhz != null ? o.bwMhz : 20.0;

    const dbToLin = d => Math.pow(10, d / 10);
    const linToDb = x => 10 * Math.log10(Math.max(x, 1e-30));

    // Passive matched pre-filter at T0=290K: F0 = L0, G0 = 1/L0
    const f0 = dbToLin(preLossDb);
    const g0 = 1 / f0;
    const f1 = dbToLin(lnaNfDb);
    const g1 = dbToLin(lnaGainDb);
    const f2 = dbToLin(mixerNfDb);

    const nfFilterTerm = f0;
    const nfLnaTerm = (f1 - 1) / g0;
    const nfMixerTerm = (f2 - 1) / (g0 * g1);
    const fTot = nfFilterTerm + nfLnaTerm + nfMixerTerm;
    const nfTotDb = linToDb(fTot);

    // Uncorrelated power-referred cascaded IIP3
    const pIip3LnaMw = dbToLin(lnaIip3Dbm);
    const pIip3MixerMw = dbToLin(mixerIip3Dbm);
    const invLna = g0 / pIip3LnaMw;
    const invMixer = (g0 * g1) / pIip3MixerMw;
    const pIip3TotMw = 1 / (invLna + invMixer);
    const iip3TotDbm = linToDb(pIip3TotMw);
    const gTotDb = -preLossDb + lnaGainDb + mixerGainDb;
    const oip3TotDbm = iip3TotDbm + gTotDb;
    const p1dbTotDbm = iip3TotDbm - 9.6;

    // Sensitivity noise floor & SFDR
    const mdsDbm = -174.0 + 10 * Math.log10(bwMhz * 1e6) + nfTotDb;
    const sfdrDb = (2 / 3) * (iip3TotDbm - mdsDbm);

    // Output tone powers at pinDbm (small-signal cubic + smooth saturation)
    const poutFundLinDbm = pinDbm + gTotDb;
    const poutIm3Dbm = 3 * poutFundLinDbm - 2 * oip3TotDbm;
    const compDb = 10 * Math.log10(1 + dbToLin(pinDbm - (p1dbTotDbm + 6.0)));
    const poutFundDbm = poutFundLinDbm - compDb;
    const im3RelDbc = poutFundLinDbm - poutIm3Dbm; // exact 2*(IIP3 - Pin)
    const mixerDominatesIip3 = invMixer >= invLna;

    return {
      preLossDb, lnaGainDb, lnaNfDb, lnaIip3Dbm, mixerNfDb, mixerGainDb, mixerIip3Dbm, pinDbm, bwMhz,
      fTot, nfTotDb, nfFilterTerm, nfLnaTerm, nfMixerTerm,
      gTotDb, iip3TotDbm, oip3TotDbm, p1dbTotDbm,
      mdsDbm, sfdrDb,
      poutFundLinDbm, poutFundDbm, poutIm3Dbm, compDb, im3RelDbc, mixerDominatesIip3,
    };
  }

  function serdesEyeModel(opts) {
    const o = opts || {};
    const dataRateGbps = o.dataRateGbps != null ? o.dataRateGbps : 25;
    const channelLossDb = o.channelLossDb != null ? o.channelLossDb : 18;
    const ctleBoostDb = o.ctleBoostDb != null ? o.ctleBoostDb : 6;
    const dfeTap1Mv = o.dfeTap1Mv != null ? o.dfeTap1Mv : 45;
    const rjRmsPs = o.rjRmsPs != null ? o.rjRmsPs : 0.7;

    const sps = 16; // samples per UI
    const uiPs = 1000 / dataRateGbps;
    const dt = uiPs / sps;
    const nBits = 127; // PRBS-7 maximal length sequence
    const bits = new Array(nBits);
    let lfsr = 0x7f;
    for (let i = 0; i < nBits; i++) {
      const bit = lfsr & 1;
      bits[i] = bit ? 1 : -1;
      const fb = ((lfsr >> 0) ^ (lfsr >> 1)) & 1;
      lfsr = (lfsr >> 1) | (fb << 6);
    }

    // Calibrate causal 2-pole dispersive channel so magnitude at Nyquist (f_Nyq = R_b/2) = -channelLossDb
    const wNyq = Math.PI / uiPs; // rad/ps
    const gainTarget = Math.pow(10, -channelLossDb / 20);
    // Two identical poles |H(jw)| = 1 / (1 + (w*tau)^2) = gainTarget -> tau = sqrt(1/gainTarget - 1) / wNyq
    const tauCh = Math.sqrt(Math.max(0.05, (1 / gainTarget) - 1)) / wNyq;
    const alphaCh = 1 - Math.exp(-dt / tauCh);

    function applyChannel(sig) {
      let s1 = 0, s2 = 0;
      const out = new Float64Array(sig.length);
      for (let i = 0; i < sig.length; i++) {
        s1 += alphaCh * (sig[i] - s1);
        s2 += alphaCh * (s1 - s2);
        out[i] = s2;
      }
      return out;
    }

    // Causal discrete CTLE: exact unity DC gain + high-pass peaking boostLin = 10^(ctleBoostDb/20)
    // H(s) = 1 + (boostLin - 1) * (s / (s + wZ))  =>  |H(0)| = 1.000, |H(inf)| = boostLin
    const wZ = wNyq * 0.28;
    const boostLin = Math.pow(10, ctleBoostDb / 20);
    const alphaHp = Math.exp(-wZ * dt);
    const kPeak = Math.max(0, boostLin - 1) * 1.15;
    function applyCtle(sig) {
      if (ctleBoostDb <= 0.05) return Float64Array.from(sig);
      const out = new Float64Array(sig.length);
      let lp = 0;
      for (let i = 0; i < sig.length; i++) {
        lp = alphaHp * lp + (1 - alphaHp) * sig[i];
        const hp = sig[i] - lp;
        out[i] = sig[i] + kPeak * hp;
      }
      return out;
    }

    // 1. Single-bit isolated pulse response (launch +/-400 mV -> 800 mVpp pulse on 0 baseline)
    const nPulseBits = 12;
    const pIn = new Float64Array(nPulseBits * sps);
    const pStart = 2 * sps;
    for (let k = 0; k < sps; k++) pIn[pStart + k] = 400; // mV
    const pRaw = applyChannel(pIn);
    const pCtle = applyCtle(pRaw);
    // Find peak cursor index
    let peakIdx = pStart;
    for (let i = pStart; i < pCtle.length; i++) {
      if (pCtle[i] > pCtle[peakIdx]) peakIdx = i;
    }
    const h0Mv = pCtle[peakIdx];
    const hPost1RawMv = pRaw[Math.min(pRaw.length - 1, peakIdx + sps)];
    const hPost1CtleMv = pCtle[Math.min(pCtle.length - 1, peakIdx + sps)];
    // Idealized post-cursor sample subtraction from 1-tap DFE
    const hPost1EqMv = hPost1CtleMv - dfeTap1Mv;
    const pEq = Float64Array.from(pCtle);
    if (dfeTap1Mv > 0) {
      for (let i = 0; i < sps; i++) {
        const idx = peakIdx + Math.floor(sps * 0.5) + i;
        if (idx < pEq.length) pEq[idx] -= dfeTap1Mv;
      }
    }

    // 2. Full PRBS-7 stream (2 cycles so startup settles cleanly)
    const totalBits = nBits * 2;
    const stream = new Float64Array(totalBits * sps);
    for (let b = 0; b < totalBits; b++) {
      const val = bits[b % nBits] * 400; // +/-400 mV launch
      for (let k = 0; k < sps; k++) stream[b * sps + k] = val;
    }
    const chOut = applyChannel(stream);
    const ctleOut = applyCtle(chOut);

    // Sample-centered 1-tap DFE subtraction across settled 2nd PRBS-7 repetition
    const eqOut = Float64Array.from(ctleOut);
    const startBit = nBits;
    // Align bit window around the cursor peak of the isolated pulse response
    const sampShift = (peakIdx - pStart);
    let prevDec = bits[(startBit - 1) % nBits];
    for (let b = startBit; b < totalBits; b++) {
      const bCenter = b * sps + sampShift;
      const bStart = bCenter - Math.floor(sps * 0.5);
      for (let k = 0; k < sps; k++) {
        const idx = bStart + k;
        if (idx >= 0 && idx < eqOut.length) {
          eqOut[idx] -= dfeTap1Mv * prevDec;
        }
      }
      if (bCenter >= 0 && bCenter < eqOut.length) {
        prevDec = eqOut[bCenter] >= 0 ? 1 : -1;
      }
    }
    const offset = ((sampShift - Math.floor(sps * 0.5)) % sps + sps) % sps;

    // Fold 2-UI eye traces over the settled PRBS-7 cycle
    const eyeTraces = [];
    const midOff = Math.floor(sps * 0.5);
    const traceLen = 2 * sps + 1;
    let minPosAtCenter = Infinity;
    let maxNegAtCenter = -Infinity;
    let bestCenterK = sps;
    // Search best sampling phase across 1 UI
    let bestHeight = -Infinity;
    for (let ph = 0; ph < sps; ph++) {
      let loP = Infinity, hiN = -Infinity;
      for (let b = startBit + 2; b < totalBits - 3; b++) {
        const v = eqOut[b * sps + offset + ph];
        if (v >= 0) { if (v < loP) loP = v; }
        else { if (v > hiN) hiN = v; }
      }
      const eh = (loP < Infinity && hiN > -Infinity) ? (loP - hiN) : -200;
      if (eh > bestHeight) { bestHeight = eh; bestCenterK = ph; minPosAtCenter = loP; maxNegAtCenter = hiN; }
    }
    const rjPenaltyMv = rjRmsPs * 14.06 * (bestHeight > 0 ? (bestHeight / uiPs) * 0.12 : 0);
    const eyeHeightMv = Math.max(0, bestHeight - rjPenaltyMv);

    // Measure horizontal eye width (fraction of 1 UI where traces stay open around bestCenterK)
    let openCols = 0;
    for (let ph = 0; ph < sps; ph++) {
      let loP = Infinity, hiN = -Infinity;
      for (let b = startBit + 2; b < totalBits - 3; b++) {
        const v = eqOut[b * sps + offset + ph];
        if (v >= 0) { if (v < loP) loP = v; }
        else { if (v > hiN) hiN = v; }
      }
      if (loP - hiN > 20) openCols++;
    }
    const eyeWidthRawUi = openCols / sps;
    const rjUi = (14.06 * rjRmsPs) / uiPs;
    const eyeWidthUi = Math.max(0, eyeWidthRawUi - rjUi * 0.55);
    const eyeWidthPs = eyeWidthUi * uiPs;

    const traceStartOff = (bestCenterK + sps - Math.floor(sps)) % sps;
    for (let b = startBit + 2; b < totalBits - 3; b += 1) {
      const seg = new Float64Array(traceLen);
      const base = b * sps + offset + bestCenterK - sps;
      for (let k = 0; k < traceLen; k++) {
        const idx = base + k;
        seg[k] = (idx >= 0 && idx < eqOut.length) ? eqOut[idx] : 0;
      }
      eyeTraces.push(seg);
    }
    void midOff; void minPosAtCenter; void maxNegAtCenter; void traceStartOff;

    // Extract 6-UI pulse windows aligned at peakIdx - 1.5*sps
    const pWinLen = 6 * sps;
    const pWinStart = Math.max(0, peakIdx - Math.floor(1.5 * sps));
    const pulseRaw = Array.from(pRaw.slice(pWinStart, pWinStart + pWinLen));
    const pulseEq = Array.from(pEq.slice(pWinStart, pWinStart + pWinLen));
    const peakInWin = peakIdx - pWinStart;

    return {
      dataRateGbps, channelLossDb, ctleBoostDb, dfeTap1Mv, rjRmsPs,
      uiPs, sps, eyeHeightMv, eyeWidthPs, eyeWidthUi,
      h0Mv, hPost1RawMv, hPost1CtleMv, hPost1EqMv,
      isOpen: eyeHeightMv > 40 && eyeWidthUi > 0.15,
      eyeTraces, pulseRaw, pulseEq, peakInWin,
    };
  }

  const physics = { pllLockModel, phaseNoiseModel, samplingModel, sigmaDeltaModel, rfCascadeModel, serdesEyeModel };

  // Expose immediately for Node unit tests
  if (typeof module !== "undefined" && module.exports) {
    module.exports = { mount, cleanup, list, physics };
  }
  if (typeof window === "undefined" || typeof document === "undefined") {
    return;
  }

  // =========================================================================
  // Browser Canvas Utilities
  // =========================================================================

  function setupCanvas(canvas, logicalW, logicalH) {
    const w = Math.max(300, Math.round(logicalW));
    const h = Math.max(200, Math.round(logicalH));
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.round(w * dpr);
    canvas.height = Math.round(h * dpr);
    canvas.style.width = w + "px";
    canvas.style.height = h + "px";
    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    return { ctx, w, h };
  }

  function containerWidth(el, fallback) {
    const w = el && el.clientWidth ? el.clientWidth : 0;
    return w >= 120 ? Math.min(760, w) : (fallback || 740);
  }

  function niceText(ctx, text, x, y, opts) {
    ctx.save();
    ctx.font = (opts && opts.font) || "11px -apple-system, 'Noto Sans CJK SC', sans-serif";
    ctx.fillStyle = (opts && opts.color) || PAL.muted;
    ctx.textAlign = (opts && opts.align) || "left";
    ctx.textBaseline = (opts && opts.baseline) || "alphabetic";
    ctx.fillText(text, x, y);
    ctx.restore();
  }

  function drawBox(ctx, x, y, w, h, fill) {
    ctx.fillStyle = fill || PAL.paper;
    ctx.fillRect(x, y, w, h);
    ctx.strokeStyle = PAL.axis;
    ctx.lineWidth = 1;
    ctx.strokeRect(x, y, w, h);
  }

  function addResizeListener(fn) {
    let t = null;
    const handler = () => {
      clearTimeout(t);
      t = setTimeout(fn, 80);
    };
    window.addEventListener("resize", handler);
    activeCleanups.push(() => {
      clearTimeout(t);
      window.removeEventListener("resize", handler);
    });
  }

  // =========================================================================
  // Widget 1: PLL Locking Dynamics
  // =========================================================================

  function mountPllLock(host, meta) {
    const state = {
      fcKHz: 500,
      zeta: 0.71,
      dfMHz: 40,
      playing: true,
      progress: 0.78, // initial frame already clearly shows step & convergence
      rafId: null,
      lastTs: 0,
      model: null,
    };

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">● 实时物理仿真</span>
            <span class="anim-badge-sub">Type-II 二阶线性模型 · f_ref=40 MHz, N=60, K_VCO=2π×200 MHz/V</span>
          </div>
          <h3>${meta.title || "PLL 频率跳变锁定过程"}</h3>
          <p class="anim-desc">${meta.description || "拖动带宽、阻尼因子与目标频跳，实时观察控制电压、相位误差与锁相表盘如何收敛。"}</p>
        </div>
        <div class="anim-actions">
          <button type="button" class="anim-preset-btn" data-play-toggle>暂停</button>
          <button type="button" class="anim-preset-btn" data-replay>重播</button>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">典型预设：</span>
        <button type="button" class="anim-preset-btn" data-preset="under">欠阻尼振铃 (ζ=0.25)</button>
        <button type="button" class="anim-preset-btn active" data-preset="opt">工程推荐 (ζ=0.71)</button>
        <button type="button" class="anim-preset-btn" data-preset="over">过阻尼慢锁 (ζ=1.25)</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-warn-slot" data-warn></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">环路带宽 <i>f<sub>c</sub></i></span>
          <input type="range" min="100" max="2000" step="25" value="${state.fcKHz}" data-in="fc">
          <span class="anim-ctrl-val" data-val="fc">${state.fcKHz} kHz</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">阻尼因子 <i>ζ</i></span>
          <input type="range" min="0.20" max="1.40" step="0.01" value="${state.zeta}" data-in="zeta">
          <span class="anim-ctrl-val" data-val="zeta">${state.zeta.toFixed(2)}</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">目标频跳 <i>Δf<sub>out</sub></i></span>
          <input type="range" min="10" max="100" step="5" value="${state.dfMHz}" data-in="df">
          <span class="anim-ctrl-val" data-val="df">${state.dfMHz} MHz</span>
        </label>
      </div>
      <div class="anim-footnote">注：理想连续时间 Type-II 二阶线性模型（未计入高阶极点、电荷泵饱和与真实 PFD 周跳非线性），仅作物理直觉与参数量级演示。</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");
    const warnEl = host.querySelector("[data-warn]");
    const playBtn = host.querySelector("[data-play-toggle]");

    function recompute() {
      state.model = pllLockModel({
        fcHz: state.fcKHz * 1e3,
        zeta: state.zeta,
        dfOutHz: state.dfMHz * 1e6,
      });
      const m = state.model;
      kpiEl.innerHTML = [
        ["相位裕度 PM", `${m.pmDeg.toFixed(1)}°`, m.pmDeg >= 55 ? "ok" : (m.pmDeg >= 35 ? "warn" : "bad")],
        ["自然频率 f_n", `${(m.fnHz / 1e3).toFixed(0)} kHz`, ""],
        ["超调量", `${m.overshootPct.toFixed(1)}%`, m.overshootPct > 25 ? "warn" : ""],
        ["±2% 锁定时间", `${m.tLockUs.toFixed(2)} μs`, ""],
        ["峰值相差 |φ_e|", `${m.peakPhiDeg.toFixed(1)}°`, m.cycleSlipRisk ? "bad" : "ok"],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");

      warnEl.innerHTML = m.cycleSlipRisk
        ? `<div class="anim-warn-pill">⚠️ 峰值相差达 ${m.peakPhiDeg.toFixed(0)}°（&gt; 180°），真实三态 PFD 可能触发周跳（Cycle Slip），实际锁定时间会明显长于线性模型。</div>`
        : "";
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const compact = cw < 560;
      const ch = compact ? 430 : 352;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const dialW = compact ? 0 : Math.min(210, Math.round(w * 0.28));
      const plotAreaW = w - dialW - (compact ? 14 : 22);
      const padL = 56;
      const padR = 14;
      const pw = Math.max(180, plotAreaW - padL - padR);

      const topY = 26;
      const topH = compact ? 118 : 134;
      const botY = topY + topH + 38;
      const botH = compact ? 102 : 114;

      const tMaxUs = m.tMax * 1e6;
      const curT = state.progress * m.tMax;
      const cur = m.evalAt(curT);

      // --- Top Plot: Control Voltage / Frequency Step ---
      const yMinV = -0.1 * m.dvFinalMv;
      const maxSampleY = Math.max(1.22, ...m.samples.map(s => s.y + 0.08));
      const yMaxV = maxSampleY * m.dvFinalMv;
      const toX = t => padL + (t / m.tMax) * pw;
      const toYv = mv => topY + topH - ((mv - yMinV) / (yMaxV - yMinV)) * topH;

      drawBox(ctx, padL, topY, pw, topH, PAL.paper);
      niceText(ctx, `控制电压 ΔV_ctrl(t) [mV]  /  输出频偏 Δf_out(t) [目标 ${state.dfMHz} MHz]`, padL, topY - 8, {
        font: "700 11.5px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      // Grid lines
      ctx.strokeStyle = PAL.grid;
      ctx.lineWidth = 1;
      for (let i = 1; i <= 4; i++) {
        const gy = topY + (topH * i) / 5;
        ctx.beginPath(); ctx.moveTo(padL, gy); ctx.lineTo(padL + pw, gy); ctx.stroke();
      }
      for (let i = 1; i <= 4; i++) {
        const gx = padL + (pw * i) / 5;
        ctx.beginPath(); ctx.moveTo(gx, topY); ctx.lineTo(gx, topY + topH); ctx.stroke();
      }

      // +-2% lock band around target
      const bandTop = toYv(m.dvFinalMv * 1.02);
      const bandBot = toYv(m.dvFinalMv * 0.98);
      ctx.fillStyle = PAL.okSoft;
      ctx.fillRect(padL, bandTop, pw, Math.max(2, bandBot - bandTop));

      // Target dashed line
      ctx.save();
      ctx.strokeStyle = PAL.ok;
      ctx.setLineDash([5, 4]);
      ctx.lineWidth = 1.2;
      const tyTarget = toYv(m.dvFinalMv);
      ctx.beginPath(); ctx.moveTo(padL, tyTarget); ctx.lineTo(padL + pw, tyTarget); ctx.stroke();
      ctx.restore();
      niceText(ctx, `目标 ${m.dvFinalMv.toFixed(0)} mV`, padL + pw - 4, tyTarget - 4, {
        align: "right", color: PAL.ok, font: "600 10px -apple-system, 'Noto Sans CJK SC', sans-serif",
      });

      // Y-axis ticks
      niceText(ctx, "0", padL - 6, toYv(0) + 3, { align: "right", font: "10.5px sans-serif" });
      niceText(ctx, m.dvFinalMv.toFixed(0), padL - 6, tyTarget + 3, { align: "right", font: "10.5px sans-serif", color: PAL.ok });
      niceText(ctx, yMaxV.toFixed(0), padL - 6, topY + 9, { align: "right", font: "10.5px sans-serif" });

      // Faint full preview curve
      ctx.save();
      ctx.strokeStyle = "rgba(11, 107, 203, 0.20)";
      ctx.lineWidth = 1.6;
      ctx.beginPath();
      m.samples.forEach((s, i) => {
        const x = toX(s.t), y = toYv(s.dvMv);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
      ctx.restore();

      // Animated trace up to curT
      ctx.save();
      ctx.strokeStyle = PAL.accent;
      ctx.lineWidth = 2.5;
      ctx.beginPath();
      m.samples.forEach((s, i) => {
        if (s.t > curT) return;
        const x = toX(s.t), y = toYv(s.dvMv);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.lineTo(toX(curT), toYv(cur.dvMv));
      ctx.stroke();
      ctx.restore();

      // Playhead line & dot
      const px = toX(curT);
      const py = toYv(cur.dvMv);
      ctx.save();
      ctx.strokeStyle = "rgba(23, 32, 58, 0.22)";
      ctx.setLineDash([3, 3]);
      ctx.beginPath(); ctx.moveTo(px, topY); ctx.lineTo(px, topY + topH); ctx.stroke();
      ctx.restore();
      ctx.fillStyle = PAL.accent;
      ctx.beginPath(); ctx.arc(px, py, 4.5, 0, Math.PI * 2); ctx.fill();
      ctx.strokeStyle = "#fff"; ctx.lineWidth = 1.5; ctx.stroke();

      // Lock time marker
      if (m.tLockUs <= tMaxUs) {
        const lx = toX(m.tLockUs * 1e-6);
        ctx.save();
        ctx.strokeStyle = PAL.ok;
        ctx.lineWidth = 1;
        ctx.setLineDash([2, 3]);
        ctx.beginPath(); ctx.moveTo(lx, topY); ctx.lineTo(lx, topY + topH); ctx.stroke();
        ctx.restore();
        niceText(ctx, `t_lock≈${m.tLockUs.toFixed(1)}μs`, Math.min(lx + 3, padL + pw - 62), topY + topH - 6, {
          color: PAL.ok, font: "600 9.8px sans-serif",
        });
      }

      // --- Bottom Plot: PFD Phase Error ---
      const phiAbsMax = Math.max(40, m.peakPhiDeg * 1.18);
      const toYp = deg => botY + botH / 2 - (deg / phiAbsMax) * (botH * 0.45);
      // Use symmetric or mostly positive range based on undershoot
      const phiMin = Math.min(-phiAbsMax * 0.42, ...m.samples.map(s => s.phiDeg)) * 1.15;
      const phiMax = Math.max(phiAbsMax * 0.85, ...m.samples.map(s => s.phiDeg)) * 1.12;
      const mapYp = deg => botY + botH - ((deg - phiMin) / (phiMax - phiMin)) * botH;
      void toYp;

      drawBox(ctx, padL, botY, pw, botH, PAL.paper);
      niceText(ctx, "PFD 瞬时相位误差 φ_e(t) [°]  （Type-II 稳态严格归零）", padL, botY - 8, {
        font: "700 11.5px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      ctx.strokeStyle = PAL.grid;
      ctx.lineWidth = 1;
      for (let i = 1; i <= 4; i++) {
        const gx = padL + (pw * i) / 5;
        ctx.beginPath(); ctx.moveTo(gx, botY); ctx.lineTo(gx, botY + botH); ctx.stroke();
      }
      const y0 = mapYp(0);
      ctx.save();
      ctx.strokeStyle = PAL.slate;
      ctx.setLineDash([4, 3]);
      ctx.beginPath(); ctx.moveTo(padL, y0); ctx.lineTo(padL + pw, y0); ctx.stroke();
      ctx.restore();
      niceText(ctx, "0°", padL - 6, y0 + 3, { align: "right", font: "10.5px sans-serif" });
      niceText(ctx, `${phiMax.toFixed(0)}°`, padL - 6, botY + 10, { align: "right", font: "10.5px sans-serif" });
      niceText(ctx, `${phiMin.toFixed(0)}°`, padL - 6, botY + botH - 2, { align: "right", font: "10.5px sans-serif" });

      // Full preview
      ctx.save();
      ctx.strokeStyle = "rgba(194, 65, 12, 0.22)";
      ctx.lineWidth = 1.6;
      ctx.beginPath();
      m.samples.forEach((s, i) => {
        const x = toX(s.t), y = mapYp(s.phiDeg);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
      ctx.restore();

      // Animated trace
      ctx.save();
      ctx.strokeStyle = PAL.accent2;
      ctx.lineWidth = 2.4;
      ctx.beginPath();
      m.samples.forEach((s, i) => {
        if (s.t > curT) return;
        const x = toX(s.t), y = mapYp(s.phiDeg);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.lineTo(toX(curT), mapYp(cur.phiDeg));
      ctx.stroke();
      ctx.restore();

      const py2 = mapYp(cur.phiDeg);
      ctx.save();
      ctx.strokeStyle = "rgba(23, 32, 58, 0.22)";
      ctx.setLineDash([3, 3]);
      ctx.beginPath(); ctx.moveTo(px, botY); ctx.lineTo(px, botY + botH); ctx.stroke();
      ctx.restore();
      ctx.fillStyle = PAL.accent2;
      ctx.beginPath(); ctx.arc(px, py2, 4.5, 0, Math.PI * 2); ctx.fill();
      ctx.strokeStyle = "#fff"; ctx.lineWidth = 1.5; ctx.stroke();

      // X-axis labels
      for (let i = 0; i <= 5; i++) {
        const tTick = (tMaxUs * i) / 5;
        niceText(ctx, `${tTick.toFixed(1)}`, padL + (pw * i) / 5, botY + botH + 15, {
          align: "center", font: "10.5px sans-serif",
        });
      }
      niceText(ctx, "时间 t (μs)", padL + pw / 2, botY + botH + 29, {
        align: "center", font: "11px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.inkSoft,
      });

      // --- Right Panel: Phase Dial ---
      if (!compact) {
        const dx = plotAreaW + 6;
        const dw = dialW - 10;
        const dy = topY;
        const dh = botY + botH - topY;
        ctx.fillStyle = PAL.bgSoft;
        ctx.strokeStyle = PAL.grid;
        ctx.lineWidth = 1;
        ctx.beginPath();
        if (ctx.roundRect) ctx.roundRect(dx, dy, dw, dh, 10);
        else ctx.rect(dx, dy, dw, dh);
        ctx.fill();
        ctx.stroke();

        niceText(ctx, "锁相相位表盘", dx + dw / 2, dy + 22, {
          align: "center", font: "700 12px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
        });

        const cx = dx + dw / 2;
        const cy = dy + 114;
        const r = Math.min(62, dw * 0.36);

        ctx.strokeStyle = "#d9d4c6";
        ctx.lineWidth = 2;
        ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.stroke();

        // Ticks
        for (let i = 0; i < 12; i++) {
          const a = (i * Math.PI) / 6;
          ctx.strokeStyle = i % 3 === 0 ? PAL.muted : "#d9d4c6";
          ctx.lineWidth = i % 3 === 0 ? 1.5 : 1;
          ctx.beginPath();
          ctx.moveTo(cx + (r - 6) * Math.cos(a), cy + (r - 6) * Math.sin(a));
          ctx.lineTo(cx + r * Math.cos(a), cy + r * Math.sin(a));
          ctx.stroke();
        }

        // Phase error arc (visual exaggeration clamped cleanly for display if > 360)
        const baseAng = -Math.PI / 2;
        const errAng = Math.max(-Math.PI * 1.15, Math.min(Math.PI * 1.15, (cur.phiDeg * Math.PI) / 180));
        if (Math.abs(errAng) > 0.02) {
          ctx.fillStyle = Math.abs(cur.phiDeg) < 2 ? PAL.okSoft : PAL.accent2Soft;
          ctx.beginPath();
          ctx.moveTo(cx, cy);
          ctx.arc(cx, cy, r * 0.72, baseAng, baseAng + errAng, errAng < 0);
          ctx.closePath();
          ctx.fill();
        }

        // Reference vector (blue, fixed at 12 o'clock)
        ctx.strokeStyle = PAL.accent;
        ctx.lineWidth = 3;
        ctx.beginPath();
        ctx.moveTo(cx, cy);
        ctx.lineTo(cx + r * 0.86 * Math.cos(baseAng), cy + r * 0.86 * Math.sin(baseAng));
        ctx.stroke();

        // Feedback Div vector (orange, converging toward Ref)
        const divAng = baseAng + errAng;
        ctx.strokeStyle = Math.abs(cur.phiDeg) < 2 ? PAL.ok : PAL.accent2;
        ctx.lineWidth = 3;
        ctx.beginPath();
        ctx.moveTo(cx, cy);
        ctx.lineTo(cx + r * 0.78 * Math.cos(divAng), cy + r * 0.78 * Math.sin(divAng));
        ctx.stroke();

        ctx.fillStyle = PAL.ink;
        ctx.beginPath(); ctx.arc(cx, cy, 4, 0, Math.PI * 2); ctx.fill();

        niceText(ctx, "Ref", cx, cy - r - 6, { align: "center", font: "700 10.5px sans-serif", color: PAL.accent });

        // Readouts
        const lockedNow = Math.abs(cur.y - 1) <= 0.02 && Math.abs(cur.phiDeg) < 3;
        niceText(ctx, lockedNow ? "✓ 已进入锁定带" : "⏳ 正在拉锁...", cx, dy + 196, {
          align: "center", font: "700 11.5px -apple-system, 'Noto Sans CJK SC', sans-serif",
          color: lockedNow ? PAL.ok : PAL.accent2,
        });
        niceText(ctx, `t = ${(curT * 1e6).toFixed(2)} μs`, cx, dy + 220, { align: "center", font: "600 11px monospace", color: PAL.ink });
        niceText(ctx, `Δf = ${cur.dfMHz.toFixed(1)} MHz`, cx, dy + 238, { align: "center", font: "600 11px monospace", color: PAL.accent });
        niceText(ctx, `φ_e = ${cur.phiDeg.toFixed(1)}°`, cx, dy + 256, { align: "center", font: "600 11px monospace", color: PAL.accent2 });
        niceText(ctx, "蓝=参考  橙=分频反馈", cx, dy + 276, { align: "center", font: "10px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.muted });
      }
    }

    function tick(ts) {
      if (!state.lastTs) state.lastTs = ts;
      const dt = Math.min(0.05, (ts - state.lastTs) / 1000);
      state.lastTs = ts;
      if (state.playing) {
        state.progress += dt / 3.4;
        if (state.progress > 1) state.progress = 0;
      }
      draw();
      state.rafId = requestAnimationFrame(tick);
    }

    function updateLabels() {
      host.querySelector('[data-val="fc"]').textContent = `${state.fcKHz} kHz`;
      host.querySelector('[data-val="zeta"]').textContent = `${state.zeta.toFixed(2)}`;
      host.querySelector('[data-val="df"]').textContent = `${state.dfMHz} MHz`;
      host.querySelector('[data-in="fc"]').value = state.fcKHz;
      host.querySelector('[data-in="zeta"]').value = state.zeta;
      host.querySelector('[data-in="df"]').value = state.dfMHz;
    }

    host.querySelector('[data-in="fc"]').addEventListener("input", e => {
      state.fcKHz = Number(e.target.value); updateLabels(); recompute(); draw();
    });
    host.querySelector('[data-in="zeta"]').addEventListener("input", e => {
      state.zeta = Number(e.target.value); updateLabels(); recompute(); draw();
      host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
    });
    host.querySelector('[data-in="df"]').addEventListener("input", e => {
      state.dfMHz = Number(e.target.value); updateLabels(); recompute(); draw();
    });

    const presets = {
      under: { fcKHz: 500, zeta: 0.25, dfMHz: 40 },
      opt: { fcKHz: 500, zeta: 0.71, dfMHz: 40 },
      over: { fcKHz: 500, zeta: 1.25, dfMHz: 40 },
    };
    host.querySelectorAll("[data-preset]").forEach(btn => {
      btn.addEventListener("click", () => {
        const p = presets[btn.getAttribute("data-preset")];
        if (!p) return;
        state.fcKHz = p.fcKHz; state.zeta = p.zeta; state.dfMHz = p.dfMHz;
        state.progress = 0; state.playing = true; playBtn.textContent = "暂停";
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.toggle("active", b === btn));
        updateLabels(); recompute(); draw();
      });
    });

    playBtn.addEventListener("click", () => {
      state.playing = !state.playing;
      playBtn.textContent = state.playing ? "暂停" : "播放";
    });
    host.querySelector("[data-replay]").addEventListener("click", () => {
      state.progress = 0; state.playing = true; playBtn.textContent = "暂停";
    });

    recompute();
    draw();
    state.rafId = requestAnimationFrame(tick);
    activeCleanups.push(() => { if (state.rafId) cancelAnimationFrame(state.rafId); });
    addResizeListener(draw);
  }

  // =========================================================================
  // Widget 2: Phase Noise Bandwidth Split & Live RMS Jitter
  // =========================================================================

  function mountPhaseNoiseBw(host, meta) {
    const state = {
      fBwHz: 527e3,
      linEqDbc: -150,
      vco1MDbc: -120,
      mode: "type2",
      rafId: null,
      phase: 0,
      lastTs: 0,
      model: null,
    };

    const LOG_MIN = Math.log10(30e3);
    const LOG_MAX = Math.log10(4e6);
    const bwToSlider = hz => Math.round(((Math.log10(hz) - LOG_MIN) / (LOG_MAX - LOG_MIN)) * 1000);
    const sliderToBw = v => Math.pow(10, LOG_MIN + (v / 1000) * (LOG_MAX - LOG_MIN));

    // Deterministic pseudo-random Gaussian samples for oscilloscope edge persistence
    const edgeOffsets = [];
    let seed = 4219;
    function rand() { seed = (seed * 16807) % 2147483647; return (seed - 1) / 2147483646; }
    for (let i = 0; i < 42; i++) {
      const u1 = Math.max(1e-6, rand());
      const u2 = rand();
      edgeOffsets.push(Math.sqrt(-2 * Math.log(u1)) * Math.cos(2 * Math.PI * u2));
    }

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">● 实时物理仿真</span>
            <span class="anim-badge-sub">f_0=2.4 GHz, N=60, 积分带 10 kHz–20 MHz（对齐 Ch3 例 3.2）</span>
          </div>
          <h3>${meta.title || "相位噪声带宽分工与实时积分抖动"}</h3>
          <p class="anim-desc">${meta.description || "拖动环路带宽 f_BW，观察带内参考低通、带外 VCO 高通的合成曲线，以及总积分抖动呈现的 U 形谷底。"}</p>
        </div>
        <div class="anim-actions">
          <button type="button" class="anim-preset-btn active" data-mode="type2">二型二阶环路</button>
          <button type="button" class="anim-preset-btn" data-mode="brickwall">例 3.2 砖墙近似</button>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">带宽对比：</span>
        <button type="button" class="anim-preset-btn" data-bw="100000">偏窄 100 kHz</button>
        <button type="button" class="anim-preset-btn active" data-bw="527000">交点最优 527 kHz</button>
        <button type="button" class="anim-preset-btn" data-bw="2000000">偏宽 2 MHz</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">环路带宽 <i>f<sub>BW</sub></i></span>
          <input type="range" min="0" max="1000" step="1" value="${bwToSlider(state.fBwHz)}" data-in="bw">
          <span class="anim-ctrl-val" data-val="bw">527 kHz</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">输入等效噪底 <i>L<sub>in,eq</sub></i></span>
          <input type="range" min="-160" max="-140" step="1" value="${state.linEqDbc}" data-in="lin">
          <span class="anim-ctrl-val" data-val="lin">${state.linEqDbc} dBc/Hz</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">VCO @ 1 MHz</span>
          <input type="range" min="-130" max="-110" step="1" value="${state.vco1MDbc}" data-in="vco">
          <span class="anim-ctrl-val" data-val="vco">${state.vco1MDbc} dBc/Hz</span>
        </label>
      </div>
      <div class="anim-footnote">注：假设带内参考+PFD 噪底平坦、VCO 按 −20 dB/dec 滚降；积分为双边对称 2∫<sub>10k</sub><sup>20M</sup> L(Δf) d(Δf) 模型估算值，非硅测数据。</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");

    function fmtHz(hz) {
      return hz >= 1e6 ? `${(hz / 1e6).toFixed(2)} MHz` : `${(hz / 1e3).toFixed(0)} kHz`;
    }

    function recompute() {
      state.model = phaseNoiseModel({
        fBwHz: state.fBwHz,
        linEqDbc: state.linEqDbc,
        vco1MDbc: state.vco1MDbc,
        mode: state.mode,
      });
      const m = state.model;
      const pctAbove = m.minJitterFs > 0 ? ((m.jitterFs / m.minJitterFs - 1) * 100) : 0;
      kpiEl.innerHTML = [
        ["RMS 抖动 σ_t (10k–20M)", `${m.jitterFs.toFixed(1)} fs`, pctAbove < 8 ? "ok" : (pctAbove < 35 ? "warn" : "bad")],
        ["均方根相差 σ_φ", `${m.sigmaPhiDeg.toFixed(3)}°`, ""],
        ["参考 / VCO 占比", `${Math.round(m.refFrac * 100)}% / ${Math.round(m.vcoFrac * 100)}%`, ""],
        ["理论交点 f_BW,opt", fmtHz(m.fOptHz), ""],
        ["相对当前谷底", pctAbove < 1 ? "处于最优点" : `+${pctAbove.toFixed(0)}%`, pctAbove < 8 ? "ok" : "warn"],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const compact = cw < 580;
      const ch = compact ? 470 : 345;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const leftW = compact ? w - 16 : Math.round(w * 0.63);
      const padL = 52;
      const padT = 28;
      const pw = leftW - padL - 12;
      const ph = compact ? 200 : (h - padT - 42);

      // --- Left Panel: Log-Log PSD ---
      const xMin = Math.log10(m.f1Hz);
      const xMax = Math.log10(m.f2Hz);
      const yMin = -155;
      const yMax = -80;
      const toX = f => padL + ((Math.log10(f) - xMin) / (xMax - xMin)) * pw;
      const toY = db => padT + ph - ((Math.max(yMin, Math.min(yMax, db)) - yMin) / (yMax - yMin)) * ph;
      const linDb = v => v > 1e-20 ? 10 * Math.log10(v) : -200;

      drawBox(ctx, padL, padT, pw, ph, PAL.paper);
      niceText(ctx, `单边带相位噪声 L(Δf) [dBc/Hz]（${m.mode === "brickwall" ? "理想砖墙" : "Type-II 含交越隆起"}）`, padL, padT - 9, {
        font: "700 11.5px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      // Grid
      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 1;
      [-140, -125, -110, -95].forEach(db => {
        const y = toY(db);
        ctx.beginPath(); ctx.moveTo(padL, y); ctx.lineTo(padL + pw, y); ctx.stroke();
        niceText(ctx, `${db}`, padL - 6, y + 3, { align: "right", font: "10.5px sans-serif" });
      });
      niceText(ctx, "-155", padL - 6, padT + ph + 3, { align: "right", font: "10.5px sans-serif" });
      niceText(ctx, "-80", padL - 6, padT + 8, { align: "right", font: "10.5px sans-serif" });

      [10e3, 100e3, 1e6, 10e6, 20e6].forEach(f => {
        const x = toX(f);
        ctx.strokeStyle = PAL.grid;
        ctx.beginPath(); ctx.moveTo(x, padT); ctx.lineTo(x, padT + ph); ctx.stroke();
        const lbl = f >= 1e6 ? `${f / 1e6}M` : `${f / 1e3}k`;
        niceText(ctx, lbl, x, padT + ph + 15, { align: "center", font: "10.5px sans-serif" });
      });
      niceText(ctx, "频偏 Δf (Hz)", padL + pw / 2, padT + ph + 30, { align: "center", font: "11px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.inkSoft });

      // Filled Ref & VCO contributions
      ctx.save();
      ctx.beginPath();
      ctx.moveTo(toX(m.freqs[0]), padT + ph);
      m.freqs.forEach((f, i) => ctx.lineTo(toX(f), toY(linDb(m.refPsd[i]))));
      ctx.lineTo(toX(m.freqs[m.freqs.length - 1]), padT + ph);
      ctx.closePath();
      ctx.fillStyle = PAL.accentSoft;
      ctx.fill();

      ctx.beginPath();
      ctx.moveTo(toX(m.freqs[0]), padT + ph);
      m.freqs.forEach((f, i) => ctx.lineTo(toX(f), toY(linDb(m.vcoPsd[i]))));
      ctx.lineTo(toX(m.freqs[m.freqs.length - 1]), padT + ph);
      ctx.closePath();
      ctx.fillStyle = PAL.accent2Soft;
      ctx.fill();
      ctx.restore();

      // Reference & Free VCO dashed asymptotes
      ctx.save();
      ctx.setLineDash([5, 4]);
      ctx.lineWidth = 1.4;
      ctx.strokeStyle = PAL.accent;
      ctx.beginPath();
      const yRef = toY(m.linOutDbc);
      ctx.moveTo(padL, yRef); ctx.lineTo(padL + pw, yRef); ctx.stroke();

      ctx.strokeStyle = PAL.accent2;
      ctx.beginPath();
      m.freqs.forEach((f, i) => {
        const x = toX(f), y = toY(linDb(m.freeVcoPsd[i]));
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
      ctx.restore();

      // Optimal crossover vertical line
      if (m.fOptHz >= m.f1Hz && m.fOptHz <= m.f2Hz) {
        const ox = toX(m.fOptHz);
        ctx.save();
        ctx.strokeStyle = PAL.ok;
        ctx.setLineDash([4, 3]);
        ctx.lineWidth = 1.3;
        ctx.beginPath(); ctx.moveTo(ox, padT); ctx.lineTo(ox, padT + ph); ctx.stroke();
        ctx.restore();
        niceText(ctx, `交点 ${fmtHz(m.fOptHz)}`, ox + 3, padT + 14, { color: PAL.ok, font: "700 10px sans-serif" });
      }

      // Active f_BW vertical cursor
      const bx = toX(m.fBwHz);
      ctx.save();
      ctx.strokeStyle = PAL.bad;
      ctx.lineWidth = 1.7;
      ctx.beginPath(); ctx.moveTo(bx, padT); ctx.lineTo(bx, padT + ph); ctx.stroke();
      ctx.restore();
      niceText(ctx, `f_BW=${fmtHz(m.fBwHz)}`, Math.min(bx + 4, padL + pw - 74), padT + ph - 8, {
        color: PAL.bad, font: "700 10px sans-serif",
      });

      // Total output PSD curve
      ctx.save();
      ctx.strokeStyle = PAL.ink;
      ctx.lineWidth = 2.6;
      ctx.beginPath();
      m.freqs.forEach((f, i) => {
        const x = toX(f), y = toY(linDb(m.totPsd[i]));
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
      ctx.restore();

      // Compact inline legend on white pill so it never crowds border ticks
      ctx.fillStyle = "rgba(255,255,255,0.88)";
      ctx.fillRect(padL + 4, padT + 4, 212, 16);
      niceText(ctx, "── 总输出   --- N²·参考底   --- 自由 VCO", padL + 8, padT + 16, {
        font: "600 10px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.inkSoft,
      });

      // --- Right Panel Top: U-Curve ---
      const rx = compact ? padL : leftW + 14;
      const rw = compact ? pw : (w - rx - 14);
      const uTop = compact ? padT + ph + 52 : padT;
      const uH = compact ? 110 : 158;

      drawBox(ctx, rx, uTop, rw, uH, PAL.paper);
      niceText(ctx, "RMS 抖动 U 形谷底 σ_t vs f_BW", rx, uTop - 9, {
        font: "700 11.2px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      const uMinF = Math.log10(30e3);
      const uMaxF = Math.log10(4e6);
      const jVals = m.uCurve.map(p => p.jitterFs);
      const jMin = Math.max(0, Math.min(...jVals) * 0.82);
      const jMax = Math.max(jMin + 100, Math.max(...jVals) * 1.08);
      const toUx = f => rx + ((Math.log10(f) - uMinF) / (uMaxF - uMinF)) * rw;
      const toUy = j => uTop + uH - ((j - jMin) / (jMax - jMin)) * uH;

      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 1;
      [0.25, 0.5, 0.75].forEach(frac => {
        const y = uTop + uH * frac;
        ctx.beginPath(); ctx.moveTo(rx, y); ctx.lineTo(rx + rw, y); ctx.stroke();
      });

      ctx.strokeStyle = PAL.accent; ctx.lineWidth = 2.2;
      ctx.beginPath();
      m.uCurve.forEach((p, i) => {
        const x = toUx(p.fBwHz), y = toUy(p.jitterFs);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();

      // Valley dot
      const vx = toUx(m.fBestModeHz), vy = toUy(m.minJitterFs);
      ctx.fillStyle = PAL.ok;
      ctx.beginPath(); ctx.arc(vx, vy, 4.5, 0, Math.PI * 2); ctx.fill();
      niceText(ctx, `谷底 ${m.minJitterFs.toFixed(1)} fs`, Math.max(rx + 4, Math.min(vx - 30, rx + rw - 72)), vy - 8, {
        color: PAL.ok, font: "700 9.8px sans-serif",
      });

      // Active pulsing dot
      const cxDot = toUx(m.fBwHz), cyDot = toUy(m.jitterFs);
      const pulse = 6 + 3 * (0.5 + 0.5 * Math.sin(state.phase * 4));
      ctx.fillStyle = "rgba(185, 28, 28, 0.18)";
      ctx.beginPath(); ctx.arc(cxDot, cyDot, pulse, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = PAL.bad;
      ctx.beginPath(); ctx.arc(cxDot, cyDot, 4.5, 0, Math.PI * 2); ctx.fill();
      ctx.strokeStyle = "#fff"; ctx.lineWidth = 1.4; ctx.stroke();

      niceText(ctx, "30k", rx + 2, uTop + uH + 13, { font: "9.8px sans-serif" });
      niceText(ctx, "500k", toUx(500e3), uTop + uH + 13, { align: "center", font: "9.8px sans-serif" });
      niceText(ctx, "4M", rx + rw - 2, uTop + uH + 13, { align: "right", font: "9.8px sans-serif" });
      niceText(ctx, `${jMax.toFixed(0)}fs`, rx + 3, uTop + 11, { font: "9.5px sans-serif" });

      // --- Right Panel Bottom: Oscilloscope Clock Edge Jitter Persistence ---
      const eTop = uTop + uH + 34;
      const eH = compact ? 72 : Math.max(76, (padT + ph) - eTop);
      drawBox(ctx, rx, eTop, rw, eH, "#10182b");
      niceText(ctx, `示波器上升沿余辉（σ_t=${m.jitterFs.toFixed(0)} fs）`, rx + 6, eTop + 14, {
        font: "600 10px -apple-system, 'Noto Sans CJK SC', sans-serif", color: "#cbd5e1",
      });

      const midX = rx + rw / 2;
      const spreadPx = Math.min(rw * 0.24, Math.max(2.5, (m.jitterFs / 350) * rw * 0.14));
      const yLow = eTop + eH - 12;
      const yHigh = eTop + 26;
      const slopeHalf = 10;

      // Subtle animated edge traces
      edgeOffsets.forEach((g, idx) => {
        const wobble = Math.sin(state.phase * 2.1 + idx * 1.7) * 0.12;
        const dx = (g + wobble) * spreadPx;
        ctx.strokeStyle = idx % 5 === 0 ? "rgba(56, 189, 248, 0.34)" : "rgba(56, 189, 248, 0.13)";
        ctx.lineWidth = 1.2;
        ctx.beginPath();
        ctx.moveTo(rx + 6, yLow);
        ctx.lineTo(midX + dx - slopeHalf, yLow);
        ctx.lineTo(midX + dx + slopeHalf, yHigh);
        ctx.lineTo(rx + rw - 6, yHigh);
        ctx.stroke();
      });
      // Ideal center edge
      ctx.strokeStyle = "#fde047";
      ctx.lineWidth = 1.3;
      ctx.beginPath();
      ctx.moveTo(midX - slopeHalf, yLow);
      ctx.lineTo(midX + slopeHalf, yHigh);
      ctx.stroke();
    }

    function tick(ts) {
      if (!state.lastTs) state.lastTs = ts;
      state.phase += Math.min(0.05, (ts - state.lastTs) / 1000);
      state.lastTs = ts;
      draw();
      state.rafId = requestAnimationFrame(tick);
    }

    function syncInputs() {
      host.querySelector('[data-in="bw"]').value = bwToSlider(state.fBwHz);
      host.querySelector('[data-val="bw"]').textContent = fmtHz(state.fBwHz);
      host.querySelector('[data-val="lin"]').textContent = `${state.linEqDbc} dBc/Hz`;
      host.querySelector('[data-val="vco"]').textContent = `${state.vco1MDbc} dBc/Hz`;
    }

    host.querySelector('[data-in="bw"]').addEventListener("input", e => {
      state.fBwHz = sliderToBw(Number(e.target.value));
      host.querySelectorAll("[data-bw]").forEach(b => b.classList.remove("active"));
      syncInputs(); recompute(); draw();
    });
    host.querySelector('[data-in="lin"]').addEventListener("input", e => {
      state.linEqDbc = Number(e.target.value); syncInputs(); recompute(); draw();
    });
    host.querySelector('[data-in="vco"]').addEventListener("input", e => {
      state.vco1MDbc = Number(e.target.value); syncInputs(); recompute(); draw();
    });

    host.querySelectorAll("[data-bw]").forEach(btn => {
      btn.addEventListener("click", () => {
        state.fBwHz = Number(btn.getAttribute("data-bw"));
        host.querySelectorAll("[data-bw]").forEach(b => b.classList.toggle("active", b === btn));
        syncInputs(); recompute(); draw();
      });
    });
    host.querySelectorAll("[data-mode]").forEach(btn => {
      btn.addEventListener("click", () => {
        state.mode = btn.getAttribute("data-mode");
        host.querySelectorAll("[data-mode]").forEach(b => b.classList.toggle("active", b === btn));
        recompute(); draw();
      });
    });

    recompute();
    draw();
    state.rafId = requestAnimationFrame(tick);
    activeCleanups.push(() => { if (state.rafId) cancelAnimationFrame(state.rafId); });
    addResizeListener(draw);
  }

  // =========================================================================
  // Widget 3: Sampling, Quantization & Aliasing Folding
  // =========================================================================

  function mountSamplingQuant(host, meta) {
    const state = {
      fInMHz: 12,
      fsMHz: 50,
      bits: 4,
      playing: true,
      tOffsetNs: 0,
      rafId: null,
      lastTs: 0,
      model: null,
    };

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">● 实时物理仿真</span>
            <span class="anim-badge-sub">奈奎斯特采样 · 均匀中升量化 · 256 点 Hann 窗 DFT</span>
          </div>
          <h3>${meta.title || "采样混叠折叠与量化阶梯仿真"}</h3>
          <p class="anim-desc">${meta.description || "拖动输入频率 f_in、采样率 f_s 与量化位数 N，实时观察混叠倒转波形、±0.5 LSB 误差带与每增加 1 bit 噪底下降 6 dB 的频谱。"}</p>
        </div>
        <div class="anim-actions">
          <button type="button" class="anim-preset-btn" data-play-toggle>暂停</button>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">经典场景：</span>
        <button type="button" class="anim-preset-btn active" data-preset="normal">正常采样 4-bit</button>
        <button type="button" class="anim-preset-btn" data-preset="alias">混叠倒转演示</button>
        <button type="button" class="anim-preset-btn" data-preset="nyq">临界奈奎斯特</button>
        <button type="button" class="anim-preset-btn" data-preset="hi">高分辨率 10-bit</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">输入频率 <i>f<sub>in</sub></i></span>
          <input type="range" min="2" max="90" step="1" value="${state.fInMHz}" data-in="fin">
          <span class="anim-ctrl-val" data-val="fin">${state.fInMHz} MHz</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">采样率 <i>f<sub>s</sub></i></span>
          <input type="range" min="20" max="100" step="2" value="${state.fsMHz}" data-in="fs">
          <span class="anim-ctrl-val" data-val="fs">${state.fsMHz} MHz</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">量化位数 <i>N</i></span>
          <input type="range" min="2" max="12" step="1" value="${state.bits}" data-in="bits">
          <span class="anim-ctrl-val" data-val="bits">${state.bits} bit</span>
        </label>
      </div>
      <div class="anim-footnote">注：满摆幅 V_FS = 1.0 Vpp 理想均匀量化与瞬时理想采样，不含孔径抖动、比较器热噪声及 INL/DNL 非线性。</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");
    const playBtn = host.querySelector("[data-play-toggle]");

    function recompute() {
      state.model = samplingModel({
        fInMHz: state.fInMHz,
        fsMHz: state.fsMHz,
        bits: state.bits,
      });
      const m = state.model;
      const lsbStr = m.lsb >= 1e-3 ? `${(m.lsb * 1e3).toFixed(2)} mV` : `${(m.lsb * 1e6).toFixed(1)} μV`;
      kpiEl.innerHTML = [
        ["奈奎斯特 f_s/2", `${m.fNyqMHz.toFixed(1)} MHz`, ""],
        ["表观频率 f_alias", `${m.fAliasMHz.toFixed(1)} MHz`, m.aliased ? "bad" : "ok"],
        ["采样状态", m.aliased ? `混叠（第 ${m.zone} 区）` : "✓ 无混叠", m.aliased ? "bad" : "ok"],
        ["LSB 步长 Δ", lsbStr, ""],
        ["理论 SQNR", `${m.sqnrIdealDb.toFixed(1)} dB`, ""],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const ch = 395;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const padL = 52;
      const padR = 16;
      const pw = w - padL - padR;

      // 1. Time Domain Plot
      const tTop = 26;
      const tH = 132;
      const winNs = 200;
      const toXt = ns => padL + (ns / winNs) * pw;
      const toYv = v => tTop + tH / 2 - (v / (m.amp * 1.18)) * (tH / 2);

      drawBox(ctx, padL, tTop, pw, tH, PAL.paper);
      niceText(ctx, m.aliased
        ? `时域采样与量化（蓝=原信号 ${m.fInMHz} MHz，橙=量化阶梯，红虚线=混叠重建 ${m.fAliasMHz.toFixed(1)} MHz${m.inverted ? " [相位倒转]" : ""}）`
        : `时域采样与量化（蓝=原信号 ${m.fInMHz} MHz，橙=零阶保持量化阶梯，0–200 ns）`,
        padL, tTop - 8, { font: "700 11px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink }
      );

      // Quantization horizontal grid (when N <= 5 so crisp and uncluttered)
      if (m.bits <= 5) {
        ctx.strokeStyle = "#f1ede2";
        ctx.lineWidth = 1;
        for (let k = 0; k < m.levels; k++) {
          const lv = -m.amp + (k + 0.5) * m.lsb;
          const y = toYv(lv);
          ctx.beginPath(); ctx.moveTo(padL, y); ctx.lineTo(padL + pw, y); ctx.stroke();
        }
      }
      ctx.strokeStyle = PAL.grid;
      ctx.beginPath(); ctx.moveTo(padL, toYv(0)); ctx.lineTo(padL + pw, toYv(0)); ctx.stroke();

      niceText(ctx, "+0.5V", padL - 6, toYv(0.5) + 3, { align: "right", font: "10px sans-serif" });
      niceText(ctx, "0", padL - 6, toYv(0) + 3, { align: "right", font: "10px sans-serif" });
      niceText(ctx, "−0.5V", padL - 6, toYv(-0.5) + 3, { align: "right", font: "10px sans-serif" });

      // Smooth analog input x(t)
      const fInGHz = m.fInMHz * 1e-3;
      const tOff = state.tOffsetNs;
      ctx.strokeStyle = PAL.accent;
      ctx.lineWidth = 1.8;
      ctx.beginPath();
      for (let i = 0; i <= 260; i++) {
        const ns = (winNs * i) / 260;
        const v = m.amp * Math.sin(2 * Math.PI * fInGHz * (ns + tOff));
        const x = toXt(ns), y = toYv(v);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      }
      ctx.stroke();

      // Alias reconstruction dashed curve (exact match through sample dots!)
      if (m.aliased) {
        const fAlGHz = m.fAliasMHz * 1e-3;
        const sign = m.inverted ? -1 : 1;
        // Phase alignment at t=0: for sample time n*Ts, sin(2π f_in (nTs + tOff)) = sin(2π f_in tOff ± 2π f_alias nTs)
        ctx.save();
        ctx.strokeStyle = PAL.bad;
        ctx.setLineDash([5, 4]);
        ctx.lineWidth = 2;
        ctx.beginPath();
        for (let i = 0; i <= 220; i++) {
          const ns = (winNs * i) / 220;
          const phi = 2 * Math.PI * (fInGHz * tOff + sign * fAlGHz * ns);
          const v = m.amp * Math.sin(phi);
          const x = toXt(ns), y = toYv(v);
          if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
        }
        ctx.stroke();
        ctx.restore();
      }

      // Discrete sample points & ZOH staircase
      const tsNs = 1000 / m.fsMHz;
      const samplePts = [];
      for (let k = 0; k * tsNs <= winNs + 0.01; k++) {
        const ns = k * tsNs;
        const v = m.amp * Math.sin(2 * Math.PI * fInGHz * (ns + tOff));
        const q = m.quantize(v);
        samplePts.push({ ns, v, q, e: q - v });
      }

      ctx.strokeStyle = PAL.accent2;
      ctx.lineWidth = 1.9;
      ctx.beginPath();
      samplePts.forEach((p, idx) => {
        const x = toXt(Math.min(winNs, p.ns));
        const y = toYv(p.q);
        if (idx === 0) ctx.moveTo(x, y);
        else {
          const prevY = toYv(samplePts[idx - 1].q);
          ctx.lineTo(x, prevY);
          ctx.lineTo(x, y);
        }
        if (idx === samplePts.length - 1) ctx.lineTo(padL + pw, y);
      });
      ctx.stroke();

      samplePts.forEach(p => {
        if (p.ns > winNs) return;
        const x = toXt(p.ns), y = toYv(p.q);
        ctx.fillStyle = m.aliased ? PAL.bad : PAL.accent2;
        ctx.beginPath(); ctx.arc(x, y, 3.6, 0, Math.PI * 2); ctx.fill();
        ctx.strokeStyle = "#fff"; ctx.lineWidth = 1; ctx.stroke();
      });

      // 2. Quantization Error Strip
      const eTop = tTop + tH + 22;
      const eH = 44;
      drawBox(ctx, padL, eTop, pw, eH, PAL.bgSoft);
      niceText(ctx, "量化误差 e[n] = x_q[n] − x[n] （严格落在 ±0.5 LSB 内）", padL, eTop - 6, {
        font: "600 10.5px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.inkSoft,
      });
      const toYe = e => eTop + eH / 2 - (e / (m.lsb * 0.65)) * (eH / 2);
      ctx.save();
      ctx.strokeStyle = PAL.slate;
      ctx.setLineDash([3, 3]);
      ctx.beginPath();
      ctx.moveTo(padL, toYe(m.lsb / 2)); ctx.lineTo(padL + pw, toYe(m.lsb / 2));
      ctx.moveTo(padL, toYe(-m.lsb / 2)); ctx.lineTo(padL + pw, toYe(-m.lsb / 2));
      ctx.stroke();
      ctx.restore();
      niceText(ctx, "+½LSB", padL - 5, toYe(m.lsb / 2) + 3, { align: "right", font: "9.5px sans-serif" });
      niceText(ctx, "−½LSB", padL - 5, toYe(-m.lsb / 2) + 3, { align: "right", font: "9.5px sans-serif" });

      ctx.strokeStyle = PAL.accent2;
      ctx.lineWidth = 1.4;
      samplePts.forEach(p => {
        if (p.ns > winNs) return;
        const x = toXt(p.ns), y0 = toYe(0), y1 = toYe(p.e);
        ctx.beginPath(); ctx.moveTo(x, y0); ctx.lineTo(x, y1); ctx.stroke();
        ctx.fillStyle = PAL.accent2;
        ctx.beginPath(); ctx.arc(x, y1, 2.2, 0, Math.PI * 2); ctx.fill();
      });

      // 3. Frequency Domain Spectrum + Folding Arrow
      const fTop = eTop + eH + 30;
      const fH = h - fTop - 32;
      const fMaxPlot = Math.max(100, m.fInMHz + 10);
      const toXf = mhz => padL + (mhz / fMaxPlot) * pw;
      const toYd = db => fTop + fH - ((Math.max(-100, Math.min(5, db)) - (-100)) / 105) * fH;

      drawBox(ctx, padL, fTop, pw, fH, PAL.paper);
      niceText(ctx, `频域：第一奈奎斯特区 [0, ${m.fNyqMHz.toFixed(1)} MHz] 内的 256 点量化 DFT 频谱（dBFS）`, padL, fTop - 8, {
        font: "700 11px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      // Shaded first Nyquist zone
      const nyqX = toXf(m.fNyqMHz);
      ctx.fillStyle = "rgba(11, 107, 203, 0.06)";
      ctx.fillRect(padL, fTop, Math.max(0, nyqX - padL), fH);

      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 1;
      [0, -20, -40, -60, -80].forEach(db => {
        const y = toYd(db);
        ctx.beginPath(); ctx.moveTo(padL, y); ctx.lineTo(padL + pw, y); ctx.stroke();
        niceText(ctx, `${db}`, padL - 6, y + 3, { align: "right", font: "10px sans-serif" });
      });

      // Nyquist wall
      ctx.save();
      ctx.strokeStyle = PAL.accent;
      ctx.setLineDash([5, 4]);
      ctx.lineWidth = 1.5;
      ctx.beginPath(); ctx.moveTo(nyqX, fTop); ctx.lineTo(nyqX, fTop + fH); ctx.stroke();
      ctx.restore();
      niceText(ctx, `f_s/2 = ${m.fNyqMHz.toFixed(0)}`, Math.min(nyqX + 4, padL + pw - 58), fTop + 13, {
        color: PAL.accent, font: "700 10px sans-serif",
      });

      // Draw DFT spectrum inside [0, f_s/2]
      ctx.strokeStyle = PAL.ink;
      ctx.lineWidth = 1.4;
      ctx.beginPath();
      m.binFreqsMHz.forEach((fmhz, k) => {
        const x = toXf(fmhz);
        const y = toYd(m.magDb[k]);
        if (k === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();

      // Highlight aliased peak stem
      const peakX = toXf(m.fAliasMHz);
      const peakY = toYd(0);
      ctx.strokeStyle = m.aliased ? PAL.bad : PAL.ok;
      ctx.lineWidth = 2.4;
      ctx.beginPath(); ctx.moveTo(peakX, fTop + fH); ctx.lineTo(peakX, peakY + 6); ctx.stroke();

      // If aliased, show true f_in stem + folding arc across f_s/2
      if (m.aliased) {
        const trueX = toXf(m.fInMHz);
        ctx.save();
        ctx.strokeStyle = PAL.slate;
        ctx.setLineDash([4, 3]);
        ctx.lineWidth = 2;
        ctx.beginPath(); ctx.moveTo(trueX, fTop + fH); ctx.lineTo(trueX, peakY + 6); ctx.stroke();
        ctx.restore();
        niceText(ctx, `原 ${m.fInMHz} MHz`, Math.min(trueX, padL + pw - 34), peakY + 14, {
          align: "center", color: PAL.muted, font: "700 9.8px sans-serif",
        });

        // Curved crimson folding arrow
        const midX = (trueX + peakX) / 2;
        const ctrlY = Math.max(fTop + 6, peakY - 12);
        ctx.save();
        ctx.strokeStyle = PAL.bad;
        ctx.lineWidth = 1.8;
        ctx.beginPath();
        ctx.moveTo(trueX, peakY + 16);
        ctx.quadraticCurveTo(midX, ctrlY, peakX + 5, peakY + 16);
        ctx.stroke();
        // Arrowhead at peakX
        ctx.fillStyle = PAL.bad;
        ctx.beginPath();
        ctx.moveTo(peakX, peakY + 16);
        ctx.lineTo(peakX + 8, peakY + 11);
        ctx.lineTo(peakX + 8, peakY + 21);
        ctx.closePath();
        ctx.fill();
        ctx.restore();

        ctx.fillStyle = "rgba(255,255,255,0.86)";
        ctx.fillRect(Math.max(padL + 2, peakX - 24), peakY + 4, 48, 12);
        niceText(ctx, `折叠→${m.fAliasMHz.toFixed(0)} MHz`, Math.max(padL + 36, peakX), peakY + 13, {
          align: "center", color: PAL.bad, font: "700 9.8px sans-serif",
        });
      } else {
        ctx.fillStyle = "rgba(255,255,255,0.88)";
        ctx.fillRect(Math.max(padL + 4, peakX - 22), peakY + 4, 44, 12);
        niceText(ctx, `${m.fInMHz} MHz`, Math.max(padL + 26, peakX), peakY + 13, {
          align: "center", color: PAL.ok, font: "700 9.8px sans-serif",
        });
      }

      // Ideal noise floor guide (-SQNR - 10log10(N/2)) approximate average per DFT bin
      const binFloorDb = Math.max(-98, -m.sqnrIdealDb - 10 * Math.log10(m.nDft / 2) + 6);
      ctx.save();
      ctx.strokeStyle = PAL.accent2;
      ctx.setLineDash([2, 3]);
      ctx.lineWidth = 1;
      const bfY = toYd(binFloorDb);
      ctx.beginPath(); ctx.moveTo(padL, bfY); ctx.lineTo(nyqX, bfY); ctx.stroke();
      ctx.restore();

      // Frequency ticks
      const step = fMaxPlot <= 110 ? 20 : 25;
      for (let f = 0; f <= fMaxPlot; f += step) {
        niceText(ctx, `${f}`, toXf(f), fTop + fH + 14, { align: "center", font: "10px sans-serif" });
      }
      niceText(ctx, "频率 (MHz)", padL + pw / 2, fTop + fH + 28, {
        align: "center", font: "11px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.inkSoft,
      });
    }

    function tick(ts) {
      if (!state.lastTs) state.lastTs = ts;
      const dt = Math.min(0.05, (ts - state.lastTs) / 1000);
      state.lastTs = ts;
      if (state.playing) {
        state.tOffsetNs = (state.tOffsetNs + dt * 26) % 10000;
      }
      draw();
      state.rafId = requestAnimationFrame(tick);
    }

    function syncInputs() {
      host.querySelector('[data-in="fin"]').value = state.fInMHz;
      host.querySelector('[data-in="fs"]').value = state.fsMHz;
      host.querySelector('[data-in="bits"]').value = state.bits;
      host.querySelector('[data-val="fin"]').textContent = `${state.fInMHz} MHz`;
      host.querySelector('[data-val="fs"]').textContent = `${state.fsMHz} MHz`;
      host.querySelector('[data-val="bits"]').textContent = `${state.bits} bit`;
    }

    ["fin", "fs", "bits"].forEach(key => {
      host.querySelector(`[data-in="${key}"]`).addEventListener("input", e => {
        const val = Number(e.target.value);
        if (key === "fin") state.fInMHz = val;
        else if (key === "fs") state.fsMHz = val;
        else state.bits = val;
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
        syncInputs(); recompute(); draw();
      });
    });

    const presets = {
      normal: { fInMHz: 12, fsMHz: 50, bits: 4 },
      alias: { fInMHz: 35, fsMHz: 50, bits: 5 },
      nyq: { fInMHz: 24, fsMHz: 50, bits: 4 },
      hi: { fInMHz: 12, fsMHz: 50, bits: 10 },
    };
    host.querySelectorAll("[data-preset]").forEach(btn => {
      btn.addEventListener("click", () => {
        const p = presets[btn.getAttribute("data-preset")];
        if (!p) return;
        state.fInMHz = p.fInMHz; state.fsMHz = p.fsMHz; state.bits = p.bits;
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.toggle("active", b === btn));
        syncInputs(); recompute(); draw();
      });
    });

    playBtn.addEventListener("click", () => {
      state.playing = !state.playing;
      playBtn.textContent = state.playing ? "暂停" : "播放";
    });

    recompute();
    draw();
    state.rafId = requestAnimationFrame(tick);
    activeCleanups.push(() => { if (state.rafId) cancelAnimationFrame(state.rafId); });
    addResizeListener(draw);
  }

  // =========================================================================
  // Widget 4: Sigma-Delta Modulation & Noise Shaping
  // =========================================================================

  function mountSigmaDelta(host, meta) {
    const OSR_STEPS = [4, 8, 16, 32, 64, 128];
    const state = {
      order: 1,
      osrIdx: 3, // OSR = 32
      amp: 0.5,
      playing: true,
      scroll: 0,
      rafId: null,
      lastTs: 0,
      model: null,
    };

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">● 实时物理仿真</span>
            <span class="anim-badge-sub">1-bit CIFB 调制器 · 1024 点 Hann FFT · NTF = (1 − z⁻¹)<sup>L</sup></span>
          </div>
          <h3>${meta.title || "Sigma-Delta 调制与噪声整形仿真"}</h3>
          <p class="anim-desc">${meta.description || "切换 0/1/2 阶调制与过采样比 OSR，观察 1-bit 脉冲密度流如何还原正弦波，以及量化噪声被推向高频的实时频谱。"}</p>
        </div>
        <div class="anim-actions">
          <button type="button" class="anim-preset-btn" data-play-toggle>暂停</button>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">对比预设：</span>
        <button type="button" class="anim-preset-btn" data-preset="o0">0 阶仅过采样 (32×)</button>
        <button type="button" class="anim-preset-btn active" data-preset="o1">1 阶 ΣΔ (32×)</button>
        <button type="button" class="anim-preset-btn" data-preset="o2">2 阶 ΣΔ (64×, ~14b)</button>
        <button type="button" class="anim-preset-btn" data-preset="o2h">高过采样 (2 阶, 128×)</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">调制阶数 <i>L</i></span>
          <input type="range" min="0" max="2" step="1" value="${state.order}" data-in="order">
          <span class="anim-ctrl-val" data-val="order">${state.order} 阶</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">过采样比 <i>OSR</i></span>
          <input type="range" min="0" max="5" step="1" value="${state.osrIdx}" data-in="osr">
          <span class="anim-ctrl-val" data-val="osr">${OSR_STEPS[state.osrIdx]}×</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">输入幅度 <i>A</i></span>
          <input type="range" min="0.15" max="0.65" step="0.05" value="${state.amp}" data-in="amp">
          <span class="anim-ctrl-val" data-val="amp">${state.amp.toFixed(2)} FS</span>
        </label>
      </div>
      <div class="anim-footnote">注：满摆幅 ±1 理想 1-bit 量化与 CIFB 环路（2 阶稳定区 A ≤ 0.65 FS），理论 SQNR/ENOB 未计入热噪声与积分器失配。</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");
    const playBtn = host.querySelector("[data-play-toggle]");

    function recompute() {
      const osr = OSR_STEPS[state.osrIdx];
      state.model = sigmaDeltaModel({ order: state.order, osr, amp: state.amp, nFft: 1024 });
      const m = state.model;
      kpiEl.innerHTML = [
        ["推噪斜率", m.order === 0 ? "0 dB/dec (平坦)" : `+${m.slopeDbPerDec} dB/dec`, m.order >= 1 ? "ok" : "warn"],
        ["OSR 翻倍收益", `+${m.gainPerOctDb} dB / oct`, ""],
        ["理论带内 SQNR", `${m.sqnrIdealDb.toFixed(1)} dB`, m.sqnrIdealDb >= 70 ? "ok" : ""],
        ["等效位数 ENOB", `${m.enobIdeal.toFixed(1)} bit`, m.enobIdeal >= 11 ? "ok" : ""],
        ["带外噪声占比", `${m.oobNoisePct.toFixed(1)}%`, m.oobNoisePct >= 95 ? "ok" : ""],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const ch = 390;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const padL = 52;
      const padR = 18;
      const pw = w - padL - padR;

      // --- Top Plot: Time-domain 1-bit PDM stream + input + LPF reconstruction ---
      const tTop = 26;
      const tH = 136;
      const winN = 180;
      const startN = Math.floor(state.scroll) % m.nFft;
      const toXt = i => padL + (i / (winN - 1)) * pw;
      const toYv = v => tTop + tH / 2 - (v / 1.24) * (tH / 2);

      drawBox(ctx, padL, tTop, pw, tH, PAL.paper);
      niceText(ctx, `时域：蓝=原正弦 x[n]，橙=1-bit 脉冲密度流 y[n] ∈ {−1, +1}，绿=数字低通还原波形`, padL, tTop - 8, {
        font: "700 11px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 1;
      ctx.beginPath();
      ctx.moveTo(padL, toYv(1)); ctx.lineTo(padL + pw, toYv(1));
      ctx.moveTo(padL, toYv(0)); ctx.lineTo(padL + pw, toYv(0));
      ctx.moveTo(padL, toYv(-1)); ctx.lineTo(padL + pw, toYv(-1));
      ctx.stroke();
      niceText(ctx, "+1", padL - 6, toYv(1) + 3, { align: "right", font: "10px sans-serif" });
      niceText(ctx, "0", padL - 6, toYv(0) + 3, { align: "right", font: "10px sans-serif" });
      niceText(ctx, "−1", padL - 6, toYv(-1) + 3, { align: "right", font: "10px sans-serif" });

      // 1-bit PDM step waveform
      ctx.strokeStyle = "rgba(194, 65, 12, 0.58)";
      ctx.lineWidth = 1.15;
      ctx.beginPath();
      for (let i = 0; i < winN; i++) {
        const idx = (startN + i) % m.nFft;
        const x = toXt(i);
        const y = toYv(m.y[idx]);
        if (i === 0) ctx.moveTo(x, y);
        else {
          const prevY = toYv(m.y[(startN + i - 1) % m.nFft]);
          ctx.lineTo(x, prevY);
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();

      // Original sine input
      ctx.strokeStyle = PAL.accent;
      ctx.lineWidth = 2.0;
      ctx.beginPath();
      for (let i = 0; i < winN; i++) {
        const idx = (startN + i) % m.nFft;
        const x = toXt(i), y = toYv(m.x[idx]);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      }
      ctx.stroke();

      // Decimated moving-average reconstruction
      ctx.strokeStyle = PAL.ok;
      ctx.lineWidth = 2.1;
      ctx.beginPath();
      for (let i = 0; i < winN; i++) {
        const idx = (startN + i) % m.nFft;
        const x = toXt(i), y = toYv(m.yFilt[idx]);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      }
      ctx.stroke();

      // --- Bottom Plot: Log-frequency PSD showing noise shaping ---
      const fTop = tTop + tH + 34;
      const fH = h - fTop - 32;
      const fMin = 1 / m.nFft;
      const fMax = 0.5;
      const logMin = Math.log10(fMin);
      const logMax = Math.log10(fMax);
      const yMin = -105;
      const yMax = 5;
      const toXf = fn => padL + ((Math.log10(Math.max(fMin, fn)) - logMin) / (logMax - logMin)) * pw;
      const toYd = db => fTop + fH - ((Math.max(yMin, Math.min(yMax, db)) - yMin) / (yMax - yMin)) * fH;

      drawBox(ctx, padL, fTop, pw, fH, PAL.paper);
      niceText(ctx, `频域（对数横轴）：1024 点 Hann FFT 频谱与理论 NTF = |1 − z⁻¹|^${m.order}（斜率 +${m.slopeDbPerDec} dB/dec）`, padL, fTop - 8, {
        font: "700 11px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      // Shaded green signal band [fMin, f_s/(2*OSR)]
      const bandX = toXf(m.fBandNorm);
      ctx.fillStyle = PAL.okSoft;
      ctx.fillRect(padL, fTop, Math.max(0, bandX - padL), fH);

      // Grid
      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 1;
      [0, -20, -40, -60, -80, -100].forEach(db => {
        const y = toYd(db);
        ctx.beginPath(); ctx.moveTo(padL, y); ctx.lineTo(padL + pw, y); ctx.stroke();
        niceText(ctx, `${db}`, padL - 6, y + 3, { align: "right", font: "10px sans-serif" });
      });
      [[1 / 512, "f_s/512"], [1 / 128, "f_s/128"], [1 / 32, "f_s/32"], [1 / 8, "f_s/8"], [0.5, "f_s/2"]].forEach(([fn, lbl]) => {
        const x = toXf(fn);
        ctx.strokeStyle = PAL.grid;
        ctx.beginPath(); ctx.moveTo(x, fTop); ctx.lineTo(x, fTop + fH); ctx.stroke();
        niceText(ctx, lbl, x, fTop + fH + 14, { align: "center", font: "10px sans-serif" });
      });
      niceText(ctx, "归一化频率 f / f_s（对数刻度）", padL + pw / 2, fTop + fH + 28, {
        align: "center", font: "11px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.inkSoft,
      });

      // Cutoff wall f_B = f_s/(2*OSR)
      ctx.save();
      ctx.strokeStyle = PAL.ok;
      ctx.setLineDash([5, 4]);
      ctx.lineWidth = 1.5;
      ctx.beginPath(); ctx.moveTo(bandX, fTop); ctx.lineTo(bandX, fTop + fH); ctx.stroke();
      ctx.restore();
      niceText(ctx, `带内边界 f_s/${2 * m.osr}`, Math.min(bandX + 4, padL + pw - 86), fTop + 14, {
        color: PAL.ok, font: "700 9.8px sans-serif",
      });

      // Actual 1024-pt FFT spectrum
      ctx.strokeStyle = PAL.ink;
      ctx.lineWidth = 1.3;
      ctx.beginPath();
      for (let k = 1; k < m.fNorm.length; k++) {
        const x = toXf(m.fNorm[k]);
        const y = toYd(m.magDb[k]);
        if (k === 1) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      }
      ctx.stroke();

      // Highlight signal tone marker
      const sx = toXf(m.fNorm[m.kSig]);
      const sy = toYd(m.magDb[m.kSig]);
      ctx.fillStyle = PAL.accent;
      ctx.beginPath(); ctx.arc(sx, sy, 4, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = "rgba(255,255,255,0.88)";
      ctx.fillRect(sx + 5, sy - 9, 44, 13);
      niceText(ctx, "输入信号", sx + 7, sy + 1, { color: PAL.accent, font: "700 9.5px -apple-system, 'Noto Sans CJK SC', sans-serif" });

      // Theoretical NTF slope overlay (dashed orange)
      const baseDb = -28 - (m.order === 2 ? 12 : (m.order === 1 ? 6 : 0));
      ctx.save();
      ctx.strokeStyle = PAL.accent2;
      ctx.setLineDash([5, 4]);
      ctx.lineWidth = 1.9;
      ctx.beginPath();
      for (let i = 0; i <= 140; i++) {
        const fn = fMin * Math.pow(fMax / fMin, i / 140);
        const ntfMag = Math.pow(2 * Math.sin(Math.PI * fn), m.order);
        const db = baseDb + 20 * Math.log10(Math.max(ntfMag, 1e-5));
        const x = toXf(fn), y = toYd(db);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      }
      ctx.stroke();
      ctx.restore();
      niceText(ctx, m.order === 0 ? "无整形 (0 dB/dec)" : `理论 NTF (+${m.slopeDbPerDec} dB/dec)`, padL + pw - 6, fTop + 14, {
        align: "right", color: PAL.accent2, font: "700 9.8px -apple-system, 'Noto Sans CJK SC', sans-serif",
      });
    }

    function tick(ts) {
      if (!state.lastTs) state.lastTs = ts;
      const dt = Math.min(0.05, (ts - state.lastTs) / 1000);
      state.lastTs = ts;
      if (state.playing) {
        state.scroll = (state.scroll + dt * 22) % 1024;
      }
      draw();
      state.rafId = requestAnimationFrame(tick);
    }

    function syncInputs() {
      host.querySelector('[data-in="order"]').value = state.order;
      host.querySelector('[data-in="osr"]').value = state.osrIdx;
      host.querySelector('[data-in="amp"]').value = state.amp;
      host.querySelector('[data-val="order"]').textContent = `${state.order} 阶`;
      host.querySelector('[data-val="osr"]').textContent = `${OSR_STEPS[state.osrIdx]}×`;
      host.querySelector('[data-val="amp"]').textContent = `${state.amp.toFixed(2)} FS`;
    }

    host.querySelector('[data-in="order"]').addEventListener("input", e => {
      state.order = Number(e.target.value);
      host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
      syncInputs(); recompute(); draw();
    });
    host.querySelector('[data-in="osr"]').addEventListener("input", e => {
      state.osrIdx = Number(e.target.value);
      host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
      syncInputs(); recompute(); draw();
    });
    host.querySelector('[data-in="amp"]').addEventListener("input", e => {
      state.amp = Number(e.target.value);
      host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
      syncInputs(); recompute(); draw();
    });

    const presets = {
      o0: { order: 0, osrIdx: 3, amp: 0.5 },
      o1: { order: 1, osrIdx: 3, amp: 0.5 },
      o2: { order: 2, osrIdx: 4, amp: 0.5 },
      o2h: { order: 2, osrIdx: 5, amp: 0.5 },
    };
    host.querySelectorAll("[data-preset]").forEach(btn => {
      btn.addEventListener("click", () => {
        const p = presets[btn.getAttribute("data-preset")];
        if (!p) return;
        state.order = p.order; state.osrIdx = p.osrIdx; state.amp = p.amp;
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.toggle("active", b === btn));
        syncInputs(); recompute(); draw();
      });
    });

    playBtn.addEventListener("click", () => {
      state.playing = !state.playing;
      playBtn.textContent = state.playing ? "暂停" : "播放";
    });

    recompute();
    draw();
    state.rafId = requestAnimationFrame(tick);
    activeCleanups.push(() => { if (state.rafId) cancelAnimationFrame(state.rafId); });
    addResizeListener(draw);
  }

  function mountRfCascade(host, meta) {
    const state = {
      lnaGainDb: 16,
      pinDbm: -28,
      lnaNfDb: 2.0,
      mixerIip3Dbm: 10,
      model: null,
      phase: 0,
      rafId: null,
      lastTs: 0,
    };

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">● 实时物理仿真</span>
            <span class="anim-badge-sub">Friis 噪声级联 · 1:1 / 3:1 双音交调 · T = 290 K, BW = 20 MHz</span>
          </div>
          <h3>${meta.title || "RF 接收机级联预算与双音三阶交调（IIP3 / SFDR）仿真"}</h3>
          <p class="anim-desc">${meta.description || "拖动 LNA 增益与输入功率，直观感受“拉高增益压低混频器噪声，却让混频器先饱和拉垮 IIP3”的射频核心跷跷板。"}</p>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">典型工况：</span>
        <button type="button" class="anim-preset-btn active" data-preset="bal">均衡接收机 (G=16dB)</button>
        <button type="button" class="anim-preset-btn" data-preset="hg">高增益低噪 (G=24dB)</button>
        <button type="button" class="anim-preset-btn" data-preset="hl">低增益高线性 (G=8dB)</button>
        <button type="button" class="anim-preset-btn" data-preset="ov">强双音过载 (−12dBm)</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">LNA 增益 <i>G₁</i></span>
          <input type="range" min="4" max="28" step="1" value="${state.lnaGainDb}" data-in="g1">
          <span class="anim-ctrl-val" data-val="g1">${state.lnaGainDb} dB</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">双音输入 <i>P_in</i></span>
          <input type="range" min="-60" max="-5" step="1" value="${state.pinDbm}" data-in="pin">
          <span class="anim-ctrl-val" data-val="pin">${state.pinDbm} dBm</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">LNA 噪声 <i>NF₁</i></span>
          <input type="range" min="0.8" max="6.0" step="0.2" value="${state.lnaNfDb}" data-in="nf1">
          <span class="anim-ctrl-val" data-val="nf1">${state.lnaNfDb.toFixed(1)} dB</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">混频 IIP3 <i>IIP3₂</i></span>
          <input type="range" min="0" max="22" step="1" value="${state.mixerIip3Dbm}" data-in="m3">
          <span class="anim-ctrl-val" data-val="m3">${state.mixerIip3Dbm >= 0 ? "+" : ""}${state.mixerIip3Dbm} dBm</span>
        </label>
      </div>
      <div class="anim-footnote">注：含 1.5 dB 前级滤波器损耗、LNA IIP3 = −2 dBm、混频器 G₂ = 6 dB / NF₂ = 11 dB，按无相关三次非线性功率级联模型估算（非硅测数据）。</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");

    function recompute() {
      state.model = rfCascadeModel({
        preLossDb: 1.5,
        lnaGainDb: state.lnaGainDb,
        lnaNfDb: state.lnaNfDb,
        lnaIip3Dbm: -2.0,
        mixerNfDb: 11.0,
        mixerGainDb: 6.0,
        mixerIip3Dbm: state.mixerIip3Dbm,
        pinDbm: state.pinDbm,
        bwMhz: 20.0,
      });
      const m = state.model;
      kpiEl.innerHTML = [
        ["级联总 NF", `${m.nfTotDb.toFixed(2)} dB`, m.nfTotDb <= 4.6 ? "ok" : (m.nfTotDb >= 6.5 ? "bad" : "warn")],
        ["级联总 IIP3", `${m.iip3TotDbm >= 0 ? "+" : ""}${m.iip3TotDbm.toFixed(2)} dBm`, m.iip3TotDbm >= -6 ? "ok" : "warn"],
        ["灵敏度底噪 MDS", `${m.mdsDbm.toFixed(1)} dBm`, ""],
        ["SFDR 动态范围", `${m.sfdrDb.toFixed(1)} dB`, m.sfdrDb >= 62 ? "ok" : ""],
        ["IM3 抑制比", `${m.im3RelDbc.toFixed(1)} dBc`, m.im3RelDbc >= 40 ? "ok" : (m.im3RelDbc < 20 ? "bad" : "warn")],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const compact = cw < 620;
      const ch = compact ? 420 : 320;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const leftW = compact ? w : Math.round(w * 0.49);
      const rightX = compact ? 0 : leftW + 10;
      const rightW = compact ? w : w - rightX;

      // --- Left Panel: Two-Tone RF/IF Output Spectrum ---
      const lPadL = 46, lPadR = 14, lTop = 30, lH = compact ? 156 : 244;
      const lPW = leftW - lPadL - lPadR;
      const minD = m.mdsDbm + m.gTotDb - 14;
      const maxD = Math.max(m.oip3TotDbm + 4, m.poutFundLinDbm + 10);
      const toYs = db => lTop + lH - Math.max(0, Math.min(1, (db - minD) / (maxD - minD))) * lH;

      drawBox(ctx, lPadL, lTop, lPW, lH, PAL.paper);
      niceText(ctx, "输出双音交调频谱 (dBm)", lPadL, lTop - 10, {
        font: "700 11.5px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      const outFloorDbm = m.mdsDbm + m.gTotDb;
      const yFloor = toYs(outFloorDbm);
      ctx.fillStyle = "rgba(148, 163, 184, 0.14)";
      ctx.fillRect(lPadL, yFloor, lPW, lTop + lH - yFloor);
      // Shimmering noise floor
      ctx.strokeStyle = PAL.slate;
      ctx.lineWidth = 1.2;
      ctx.beginPath();
      for (let i = 0; i <= 48; i++) {
        const xx = lPadL + (i / 48) * lPW;
        const jit = Math.sin(i * 1.9 + state.phase * 4) * 1.4 + Math.cos(i * 3.1 - state.phase * 2.5) * 1.1;
        const yy = Math.min(lTop + lH - 2, Math.max(lTop + 2, yFloor + jit));
        if (i === 0) ctx.moveTo(xx, yy); else ctx.lineTo(xx, yy);
      }
      ctx.stroke();
      niceText(ctx, `输出噪底 ${outFloorDbm.toFixed(0)} dBm`, lPadL + 6, Math.max(lTop + 14, yFloor + 12), {
        font: "600 9.1px sans-serif", color: PAL.muted,
      });

      // Y ticks
      for (let i = 0; i <= 4; i++) {
        const db = minD + ((maxD - minD) * i) / 4;
        const yy = toYs(db);
        ctx.strokeStyle = PAL.grid; ctx.lineWidth = 0.8;
        ctx.beginPath(); ctx.moveTo(lPadL, yy); ctx.lineTo(lPadL + lPW, yy); ctx.stroke();
        niceText(ctx, db.toFixed(0), lPadL - 5, yy + 3.5, { align: "right", font: "9.8px sans-serif" });
      }

      // Draw 4 tones: 2f1-f2, f1, f2, 2f2-f1
      const tones = [
        { u: 0.22, db: m.poutIm3Dbm, col: PAL.accent2, lbl: "IM3\n2f₁−f₂", w: 4 },
        { u: 0.41, db: m.poutFundDbm, col: PAL.accent, lbl: "f₁", w: 5.5 },
        { u: 0.59, db: m.poutFundDbm, col: PAL.accent, lbl: "f₂", w: 5.5 },
        { u: 0.78, db: m.poutIm3Dbm, col: PAL.accent2, lbl: "IM3\n2f₂−f₁", w: 4 },
      ];
      tones.forEach(t => {
        const x = lPadL + t.u * lPW;
        const y = toYs(Math.max(t.db, minD));
        ctx.strokeStyle = t.col;
        ctx.lineWidth = t.w;
        ctx.beginPath(); ctx.moveTo(x, lTop + lH); ctx.lineTo(x, y); ctx.stroke();
        ctx.fillStyle = t.col;
        ctx.beginPath(); ctx.arc(x, y, t.w * 0.65, 0, Math.PI * 2); ctx.fill();
        niceText(ctx, t.lbl.replace("\n", " "), x, lTop + lH + 15, { align: "center", font: "700 9.4px sans-serif", color: t.col });
      });

      // ΔP bracket between fund and IM3
      const yF = toYs(m.poutFundDbm);
      const yI = toYs(Math.max(m.poutIm3Dbm, minD + 2));
      if (m.im3RelDbc > 3) {
        const bx = lPadL + 0.89 * lPW;
        ctx.strokeStyle = PAL.ok; ctx.lineWidth = 1.4;
        ctx.beginPath(); ctx.moveTo(bx, yF); ctx.lineTo(bx, yI); ctx.stroke();
        ctx.beginPath(); ctx.moveTo(bx - 4, yF); ctx.lineTo(bx + 4, yF); ctx.stroke();
        ctx.beginPath(); ctx.moveTo(bx - 4, yI); ctx.lineTo(bx + 4, yI); ctx.stroke();
        niceText(ctx, `ΔP ${m.im3RelDbc.toFixed(0)}dB`, bx - 6, Math.max(lTop + 14, (yF + yI) / 2), {
          align: "right", font: "700 9.4px sans-serif", color: PAL.ok,
        });
      }
      niceText(ctx, `主导 IIP3 瓶颈：${m.mixerDominatesIip3 ? "混频器" : "LNA"}`, lPadL + lPW / 2, lTop + lH + 31, {
        align: "center", font: "600 9.8px -apple-system, 'Noto Sans CJK SC', sans-serif", color: m.mixerDominatesIip3 ? PAL.accent2 : PAL.accent,
      });

      // --- Right Panel: 1:1 Fundamental vs 3:1 IM3 Intercept Plot ---
      const rPadL = rightX + 46, rPadR = 16, rTop = compact ? 228 : 30, rH = compact ? 154 : 244;
      const rPW = rightW - 62;
      const xMin = -65, xMax = Math.max(15, Math.ceil(m.iip3TotDbm + 10));
      const yMin = -80, yMax = Math.max(30, Math.ceil(m.oip3TotDbm + 12));
      const toXr = p => rPadL + ((p - xMin) / (xMax - xMin)) * rPW;
      const toYr = p => rTop + rH - ((p - yMin) / (yMax - yMin)) * rH;

      drawBox(ctx, rPadL, rTop, rPW, rH, PAL.paper);
      niceText(ctx, "P_out vs P_in：1:1 基波与 3:1 IM3 截距", rPadL, rTop - 10, {
        font: "700 11.5px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      // Grid
      for (let p = -60; p <= xMax; p += 20) {
        const xx = toXr(p);
        ctx.strokeStyle = PAL.grid; ctx.lineWidth = 0.8;
        ctx.beginPath(); ctx.moveTo(xx, rTop); ctx.lineTo(xx, rTop + rH); ctx.stroke();
        niceText(ctx, `${p}`, xx, rTop + rH + 14, { align: "center", font: "9.4px sans-serif" });
      }
      for (let p = -60; p <= yMax; p += 30) {
        const yy = toYr(p);
        ctx.strokeStyle = PAL.grid; ctx.lineWidth = 0.8;
        ctx.beginPath(); ctx.moveTo(rPadL, yy); ctx.lineTo(rPadL + rPW, yy); ctx.stroke();
        niceText(ctx, `${p}`, rPadL - 5, yy + 3.5, { align: "right", font: "9.4px sans-serif" });
      }
      niceText(ctx, "输入功率 P_in (dBm/tone)", rPadL + rPW / 2, rTop + rH + 31, {
        align: "center", font: "600 9.8px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.inkSoft,
      });

      // Clip plotting area
      ctx.save();
      ctx.beginPath(); ctx.rect(rPadL, rTop, rPW, rH); ctx.clip();

      // Linear 1:1 extrapolated fundamental (dashed blue)
      ctx.strokeStyle = "rgba(11,107,203,0.45)"; ctx.lineWidth = 1.6; ctx.setLineDash([4, 3]);
      ctx.beginPath(); ctx.moveTo(toXr(xMin), toYr(xMin + m.gTotDb)); ctx.lineTo(toXr(xMax), toYr(xMax + m.gTotDb)); ctx.stroke();
      // Actual compressed fundamental (solid blue)
      ctx.strokeStyle = PAL.accent; ctx.lineWidth = 2.3; ctx.setLineDash([]);
      ctx.beginPath();
      for (let i = 0; i <= 80; i++) {
        const pi = xMin + ((xMax - xMin) * i) / 80;
        const po = pi + m.gTotDb - 10 * Math.log10(1 + Math.pow(10, (pi - (m.p1dbTotDbm + 6.0)) / 10));
        if (i === 0) ctx.moveTo(toXr(pi), toYr(po)); else ctx.lineTo(toXr(pi), toYr(po));
      }
      ctx.stroke();

      // 3:1 IM3 line (orange)
      ctx.strokeStyle = PAL.accent2; ctx.lineWidth = 2.0; ctx.setLineDash([5, 3]);
      ctx.beginPath();
      ctx.moveTo(toXr(xMin), toYr(3 * (xMin + m.gTotDb) - 2 * m.oip3TotDbm));
      ctx.lineTo(toXr(xMax), toYr(3 * (xMax + m.gTotDb) - 2 * m.oip3TotDbm));
      ctx.stroke();
      ctx.setLineDash([]);

      // Operating point cursor
      const cx = toXr(m.pinDbm);
      ctx.strokeStyle = "rgba(21,128,61,0.45)"; ctx.lineWidth = 1.3;
      ctx.beginPath(); ctx.moveTo(cx, rTop); ctx.lineTo(cx, rTop + rH); ctx.stroke();
      ctx.fillStyle = PAL.accent; ctx.beginPath(); ctx.arc(cx, toYr(m.poutFundDbm), 4.5, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = PAL.accent2; ctx.beginPath(); ctx.arc(cx, toYr(m.poutIm3Dbm), 4.5, 0, Math.PI * 2); ctx.fill();

      // IIP3/OIP3 intercept marker
      const ix = toXr(m.iip3TotDbm), iy = toYr(m.oip3TotDbm);
      ctx.fillStyle = PAL.ok; ctx.beginPath(); ctx.arc(ix, iy, 5, 0, Math.PI * 2); ctx.fill();
      const lblX = Math.min(rPadL + rPW - 58, Math.max(rPadL + 6, ix - 22));
      const lblY = Math.max(rTop + 16, iy - 10);
      ctx.fillStyle = "rgba(255,255,255,0.9)";
      ctx.fillRect(lblX - 2, lblY - 9, 56, 12);
      niceText(ctx, `IIP3 ${m.iip3TotDbm.toFixed(1)}`, lblX, lblY, {
        font: "700 9.4px sans-serif", color: PAL.ok,
      });

      // MDS horizontal line
      ctx.strokeStyle = PAL.slate; ctx.lineWidth = 1.2; ctx.setLineDash([3, 3]);
      const ym = toYr(outFloorDbm);
      ctx.beginPath(); ctx.moveTo(rPadL, ym); ctx.lineTo(rPadL + rPW, ym); ctx.stroke();
      ctx.restore();

      niceText(ctx, "1:1 基波", rPadL + 8, rTop + 15, { font: "700 9.4px sans-serif", color: PAL.accent });
      niceText(ctx, "3:1 IM3", rPadL + 60, rTop + 15, { font: "700 9.4px sans-serif", color: PAL.accent2 });
    }

    function tick(ts) {
      if (!state.lastTs) state.lastTs = ts;
      const dt = Math.min(0.05, (ts - state.lastTs) / 1000);
      state.lastTs = ts;
      state.phase += dt;
      draw();
      state.rafId = requestAnimationFrame(tick);
    }

    function syncInputs() {
      host.querySelector('[data-in="g1"]').value = state.lnaGainDb;
      host.querySelector('[data-in="pin"]').value = state.pinDbm;
      host.querySelector('[data-in="nf1"]').value = state.lnaNfDb;
      host.querySelector('[data-in="m3"]').value = state.mixerIip3Dbm;
      host.querySelector('[data-val="g1"]').textContent = `${state.lnaGainDb} dB`;
      host.querySelector('[data-val="pin"]').textContent = `${state.pinDbm} dBm`;
      host.querySelector('[data-val="nf1"]').textContent = `${state.lnaNfDb.toFixed(1)} dB`;
      host.querySelector('[data-val="m3"]').textContent = `${state.mixerIip3Dbm >= 0 ? "+" : ""}${state.mixerIip3Dbm} dBm`;
    }

    [["g1", "lnaGainDb"], ["pin", "pinDbm"], ["nf1", "lnaNfDb"], ["m3", "mixerIip3Dbm"]].forEach(([k, prop]) => {
      host.querySelector(`[data-in="${k}"]`).addEventListener("input", e => {
        state[prop] = Number(e.target.value);
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
        syncInputs(); recompute(); draw();
      });
    });

    const presets = {
      bal: { lnaGainDb: 16, pinDbm: -28, lnaNfDb: 2.0, mixerIip3Dbm: 10 },
      hg: { lnaGainDb: 24, pinDbm: -28, lnaNfDb: 1.4, mixerIip3Dbm: 10 },
      hl: { lnaGainDb: 8, pinDbm: -28, lnaNfDb: 2.0, mixerIip3Dbm: 14 },
      ov: { lnaGainDb: 16, pinDbm: -12, lnaNfDb: 2.0, mixerIip3Dbm: 10 },
    };
    host.querySelectorAll("[data-preset]").forEach(btn => {
      btn.addEventListener("click", () => {
        const p = presets[btn.getAttribute("data-preset")];
        if (!p) return;
        Object.assign(state, p);
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.toggle("active", b === btn));
        syncInputs(); recompute(); draw();
      });
    });

    recompute();
    draw();
    state.rafId = requestAnimationFrame(tick);
    activeCleanups.push(() => { if (state.rafId) cancelAnimationFrame(state.rafId); });
    addResizeListener(draw);
  }

  function mountSerdesEye(host, meta) {
    const state = {
      dataRateGbps: 25,
      channelLossDb: 18,
      ctleBoostDb: 6,
      dfeTap1Mv: 55,
      rjRmsPs: 0.7,
      model: null,
      sweep: 0,
      rafId: null,
      lastTs: 0,
    };

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">● 实时物理仿真</span>
            <span class="anim-badge-sub">PRBS-7 (127-bit) · 2-UI 眼图余辉 · CTLE + 1-Tap DFE</span>
          </div>
          <h3>${meta.title || "高速 SerDes 信道损耗、CTLE/DFE 均衡与实时眼图仿真"}</h3>
          <p class="anim-desc">${meta.description || "切换信道损耗与均衡开关，观察单比特脉冲 ISI 拖尾如何把眼图砸扁，再被 CTLE + 1-Tap DFE 重新撑开。"}</p>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">典型场景：</span>
        <button type="button" class="anim-preset-btn" data-preset="closed">未均衡闭眼 (18dB 损耗)</button>
        <button type="button" class="anim-preset-btn" data-preset="ctle">仅开 CTLE (+7dB)</button>
        <button type="button" class="anim-preset-btn active" data-preset="both">CTLE + DFE 协同开眼</button>
        <button type="button" class="anim-preset-btn" data-preset="hard">极限信道 (24dB+高抖动)</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">信道损耗 <i>IL@Nyq</i></span>
          <input type="range" min="4" max="26" step="1" value="${state.channelLossDb}" data-in="loss">
          <span class="anim-ctrl-val" data-val="loss">${state.channelLossDb} dB</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">CTLE 提升 <i>A_pk</i></span>
          <input type="range" min="0" max="12" step="1" value="${state.ctleBoostDb}" data-in="ctle">
          <span class="anim-ctrl-val" data-val="ctle">+${state.ctleBoostDb} dB</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">DFE 抽头 <i>d₁</i></span>
          <input type="range" min="0" max="110" step="5" value="${state.dfeTap1Mv}" data-in="dfe">
          <span class="anim-ctrl-val" data-val="dfe">${state.dfeTap1Mv} mV</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">随机抖动 <i>RJ_rms</i></span>
          <input type="range" min="0.2" max="1.8" step="0.1" value="${state.rjRmsPs}" data-in="rj">
          <span class="anim-ctrl-val" data-val="rj">${state.rjRmsPs.toFixed(1)} ps</span>
        </label>
      </div>
      <div class="anim-footnote">注：25 Gb/s NRZ（1 UI = 40 ps，发射 ±400 mV），两极点色散信道 + 连续时间 Lead-Lag CTLE + 理想 1-Tap 判决反馈模型（非硅测波形）。</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");

    function recompute() {
      state.model = serdesEyeModel({
        dataRateGbps: state.dataRateGbps,
        channelLossDb: state.channelLossDb,
        ctleBoostDb: state.ctleBoostDb,
        dfeTap1Mv: state.dfeTap1Mv,
        rjRmsPs: state.rjRmsPs,
      });
      const m = state.model;
      kpiEl.innerHTML = [
        ["眼高 (EH)", `${m.eyeHeightMv.toFixed(0)} mV`, m.eyeHeightMv >= 140 ? "ok" : (m.eyeHeightMv < 40 ? "bad" : "warn")],
        ["眼宽 (EW)", `${m.eyeWidthUi.toFixed(2)} UI`, m.eyeWidthUi >= 0.4 ? "ok" : (m.eyeWidthUi < 0.15 ? "bad" : "warn")],
        ["Main-cursor h₀", `${m.h0Mv.toFixed(0)} mV`, ""],
        ["后拖尾 h₁ (原→均)", `${m.hPost1RawMv.toFixed(0)}→${m.hPost1EqMv.toFixed(0)} mV`, Math.abs(m.hPost1EqMv) < Math.abs(m.hPost1RawMv) ? "ok" : "warn"],
        ["眼图状态", m.isOpen ? "✓ 清晰张开" : "⚠ 严重闭合", m.isOpen ? "ok" : "bad"],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const compact = cw < 620;
      const ch = compact ? 420 : 316;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const leftW = compact ? w : Math.round(w * 0.54);
      const rightX = compact ? 0 : leftW + 10;
      const rightW = compact ? w : w - rightX;

      // --- Left Panel: 2-UI Persistence Eye Diagram ---
      const lPadL = 48, lPadR = 12, lTop = 30, lH = compact ? 160 : 240;
      const lPW = leftW - lPadL - lPadR;
      const vLim = 460;
      const toXe = k => lPadL + (k / (2 * m.sps)) * lPW;
      const toYe = mv => lTop + lH / 2 - Math.max(-1, Math.min(1, mv / vLim)) * (lH * 0.46);

      drawBox(ctx, lPadL, lTop, lPW, lH, "#0f172a");
      niceText(ctx, `2-UI PRBS-7 眼图余辉 (${m.dataRateGbps} Gb/s · 1 UI = ${m.uiPs.toFixed(0)} ps)`, lPadL, lTop - 10, {
        font: "700 11.3px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      // Faint dark-scope grid
      ctx.strokeStyle = "rgba(148,163,184,0.18)";
      ctx.lineWidth = 0.8;
      for (let i = 0; i <= 4; i++) {
        const xx = lPadL + (lPW * i) / 4;
        ctx.beginPath(); ctx.moveTo(xx, lTop); ctx.lineTo(xx, lTop + lH); ctx.stroke();
      }
      [-300, -150, 0, 150, 300].forEach(mv => {
        const yy = toYe(mv);
        ctx.beginPath(); ctx.moveTo(lPadL, yy); ctx.lineTo(lPadL + lPW, yy); ctx.stroke();
        niceText(ctx, `${mv}`, lPadL - 5, yy + 3.5, { align: "right", font: "9.4px sans-serif" });
      });

      // Draw all folded eye traces (subtle phosphor glow)
      ctx.save();
      ctx.beginPath(); ctx.rect(lPadL, lTop, lPW, lH); ctx.clip();
      ctx.lineWidth = 1.25;
      ctx.strokeStyle = m.isOpen ? "rgba(56, 189, 248, 0.24)" : "rgba(251, 146, 60, 0.28)";
      m.eyeTraces.forEach(tr => {
        ctx.beginPath();
        for (let k = 0; k < tr.length; k++) {
          const x = toXe(k), y = toYe(tr[k]);
          if (k === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
        }
        ctx.stroke();
      });
      // Highlight 1 animated sweep trace
      const hiIdx = Math.floor(state.sweep) % m.eyeTraces.length;
      const hi = m.eyeTraces[hiIdx];
      if (hi) {
        ctx.strokeStyle = m.isOpen ? "rgba(186, 230, 253, 0.92)" : "rgba(254, 215, 170, 0.92)";
        ctx.lineWidth = 2.0;
        ctx.beginPath();
        for (let k = 0; k < hi.length; k++) {
          const x = toXe(k), y = toYe(hi[k]);
          if (k === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
        }
        ctx.stroke();
      }
      // Diamond BER 10^-12 mask target in center
      const mx = lPadL + lPW * 0.5, my = lTop + lH * 0.5;
      const mw = lPW * 0.12, mh = lH * 0.10;
      ctx.strokeStyle = m.isOpen ? "rgba(74, 222, 128, 0.8)" : "rgba(248, 113, 113, 0.85)";
      ctx.lineWidth = 1.4;
      ctx.beginPath();
      ctx.moveTo(mx, my - mh); ctx.lineTo(mx + mw, my); ctx.lineTo(mx, my + mh); ctx.lineTo(mx - mw, my);
      ctx.closePath(); ctx.stroke();
      ctx.restore();

      ["−1 UI", "−0.5", "采样中心", "+0.5", "+1 UI"].forEach((lbl, i) => {
        niceText(ctx, lbl, lPadL + (lPW * i) / 4, lTop + lH + 15, { align: "center", font: "9.3px sans-serif", color: i === 2 ? PAL.accent : PAL.muted });
      });
      niceText(ctx, `BER 10⁻¹² 菱形模板（${m.isOpen ? "过关" : "违例触碰"}）`, lPadL + lPW / 2, lTop + lH + 31, {
        align: "center", font: "600 9.6px -apple-system, 'Noto Sans CJK SC', sans-serif", color: m.isOpen ? PAL.ok : PAL.bad,
      });

      // --- Right Panel: Single-UI Pulse Response (Raw vs CTLE+DFE) ---
      const rPadL = rightX + 42, rPadR = 14, rTop = compact ? 230 : 30, rH = compact ? 150 : 240;
      const rPW = rightW - 56;
      const nP = m.pulseRaw.length;
      const toXp = i => rPadL + (i / (nP - 1)) * rPW;
      const maxP = Math.max(360, m.h0Mv * 1.18, ...m.pulseRaw);
      const minP = Math.min(-100, ...m.pulseEq) * 1.1;
      const toYp = v => rTop + rH - ((v - minP) / (maxP - minP)) * rH;

      drawBox(ctx, rPadL, rTop, rPW, rH, PAL.paper);
      niceText(ctx, "单比特脉冲响应：原始拖尾 vs 均衡后", rPadL, rTop - 10, {
        font: "700 11.3px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      const y0 = toYp(0);
      ctx.strokeStyle = PAL.axis; ctx.lineWidth = 1.0;
      ctx.beginPath(); ctx.moveTo(rPadL, y0); ctx.lineTo(rPadL + rPW, y0); ctx.stroke();
      niceText(ctx, "0", rPadL - 5, y0 + 3.5, { align: "right", font: "9.3px sans-serif" });
      niceText(ctx, `${maxP.toFixed(0)}`, rPadL - 5, rTop + 10, { align: "right", font: "9.3px sans-serif" });

      // Raw channel pulse (orange dashed)
      ctx.save();
      ctx.strokeStyle = PAL.accent2; ctx.lineWidth = 2.0; ctx.setLineDash([4, 3]);
      ctx.beginPath();
      m.pulseRaw.forEach((v, i) => {
        if (i === 0) ctx.moveTo(toXp(i), toYp(v)); else ctx.lineTo(toXp(i), toYp(v));
      });
      ctx.stroke();
      // Equalized pulse (blue solid)
      ctx.strokeStyle = PAL.accent; ctx.lineWidth = 2.3; ctx.setLineDash([]);
      ctx.beginPath();
      m.pulseEq.forEach((v, i) => {
        if (i === 0) ctx.moveTo(toXp(i), toYp(v)); else ctx.lineTo(toXp(i), toYp(v));
      });
      ctx.stroke();
      ctx.restore();

      // Mark h0 and h1 cursors
      const xH0 = toXp(m.peakInWin);
      const xH1 = toXp(Math.min(nP - 1, m.peakInWin + m.sps));
      ctx.fillStyle = PAL.accent; ctx.beginPath(); ctx.arc(xH0, toYp(m.h0Mv), 4.2, 0, Math.PI * 2); ctx.fill();
      niceText(ctx, "h₀", xH0, Math.max(rTop + 14, toYp(m.h0Mv) - 7), { align: "center", font: "700 9.6px sans-serif", color: PAL.accent });
      ctx.fillStyle = PAL.accent2; ctx.beginPath(); ctx.arc(xH1, toYp(m.hPost1RawMv), 3.6, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = PAL.ok; ctx.beginPath(); ctx.arc(xH1, toYp(m.hPost1EqMv), 4.0, 0, Math.PI * 2); ctx.fill();
      niceText(ctx, "h₁", xH1 + 8, toYp(m.hPost1EqMv) + 4, { font: "700 9.4px sans-serif", color: PAL.ok });

      niceText(ctx, "橙虚线 = 原始损耗信道   蓝实线 = CTLE+DFE 均衡", rPadL + rPW / 2, rTop + rH + 15, {
        align: "center", font: "600 9.3px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.inkSoft,
      });
      niceText(ctx, "时间窗（6 UI 单脉冲）", rPadL + rPW / 2, rTop + rH + 31, {
        align: "center", font: "600 9.6px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.muted,
      });
    }

    function tick(ts) {
      if (!state.lastTs) state.lastTs = ts;
      const dt = Math.min(0.05, (ts - state.lastTs) / 1000);
      state.lastTs = ts;
      state.sweep += dt * 12;
      draw();
      state.rafId = requestAnimationFrame(tick);
    }

    function syncInputs() {
      host.querySelector('[data-in="loss"]').value = state.channelLossDb;
      host.querySelector('[data-in="ctle"]').value = state.ctleBoostDb;
      host.querySelector('[data-in="dfe"]').value = state.dfeTap1Mv;
      host.querySelector('[data-in="rj"]').value = state.rjRmsPs;
      host.querySelector('[data-val="loss"]').textContent = `${state.channelLossDb} dB`;
      host.querySelector('[data-val="ctle"]').textContent = `+${state.ctleBoostDb} dB`;
      host.querySelector('[data-val="dfe"]').textContent = `${state.dfeTap1Mv} mV`;
      host.querySelector('[data-val="rj"]').textContent = `${state.rjRmsPs.toFixed(1)} ps`;
    }

    [["loss", "channelLossDb"], ["ctle", "ctleBoostDb"], ["dfe", "dfeTap1Mv"], ["rj", "rjRmsPs"]].forEach(([k, prop]) => {
      host.querySelector(`[data-in="${k}"]`).addEventListener("input", e => {
        state[prop] = Number(e.target.value);
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
        syncInputs(); recompute(); draw();
      });
    });

    const presets = {
      closed: { channelLossDb: 18, ctleBoostDb: 0, dfeTap1Mv: 0, rjRmsPs: 0.7 },
      ctle: { channelLossDb: 18, ctleBoostDb: 7, dfeTap1Mv: 0, rjRmsPs: 0.7 },
      both: { channelLossDb: 18, ctleBoostDb: 6, dfeTap1Mv: 55, rjRmsPs: 0.7 },
      hard: { channelLossDb: 24, ctleBoostDb: 8, dfeTap1Mv: 55, rjRmsPs: 1.3 },
    };
    host.querySelectorAll("[data-preset]").forEach(btn => {
      btn.addEventListener("click", () => {
        const p = presets[btn.getAttribute("data-preset")];
        if (!p) return;
        Object.assign(state, p);
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.toggle("active", b === btn));
        syncInputs(); recompute(); draw();
      });
    });

    recompute();
    draw();
    state.rafId = requestAnimationFrame(tick);
    activeCleanups.push(() => { if (state.rafId) cancelAnimationFrame(state.rafId); });
    addResizeListener(draw);
  }

  function mount(host, animId, opts) {
    if (!host) return false;
    const meta = opts || {};
    if (animId === "pll-lock") { mountPllLock(host, meta); return true; }
    if (animId === "phase-noise-bw") { mountPhaseNoiseBw(host, meta); return true; }
    if (animId === "sampling-quantization") { mountSamplingQuant(host, meta); return true; }
    if (animId === "sigma-delta-shaping") { mountSigmaDelta(host, meta); return true; }
    if (animId === "rf-link-linearity") { mountRfCascade(host, meta); return true; }
    if (animId === "serdes-eye-sta") { mountSerdesEye(host, meta); return true; }
    return false;
  }

  window.SiliconAnimations = { mount, cleanup, list, physics };
})();
