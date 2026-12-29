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

  function isEn() {
    return typeof window !== "undefined" && Boolean(window.SiliconI18n && window.SiliconI18n.isEn());
  }
  function t(zh, en) {
    return isEn() ? en : zh;
  }

  const ANIM_META = [
    {
      id: "miller-bode-step",
      title: "两级 Miller Op-Amp 极点分裂、RHP 零点与阶跃响应",
      title_en: "Two-Stage Miller Op-Amp Pole Splitting, RHP Zero & Step Response",
      subtitle: "Miller 电容 C_c 极点分裂、消零电阻 R_z 与闭环单位增益阶跃振铃仿真",
      subtitle_en: "Miller pole splitting, RHP zero nulling R_z, Bode PM & unity-gain step transient",
    },
    {
      id: "pll-lock",
      title: "PLL 频率跳变锁定过程",
      title_en: "PLL Frequency-Step Lock Transient",
      subtitle: "Type-II 二阶线性环路阶跃响应与实时相位表盘",
      subtitle_en: "Type-II 2nd-order linear step response & live phase-error dial",
    },
    {
      id: "phase-noise-bw",
      title: "相位噪声带宽分工与实时积分抖动",
      title_en: "Phase Noise & Loop-Bandwidth Trade-off",
      subtitle: "10 kHz–20 MHz 积分抖动 U 形谷底与边沿余辉（对齐例 3.2）",
      subtitle_en: "10 kHz–20 MHz integrated RMS jitter U-curve & scope edge persistence",
    },
    {
      id: "sampling-quantization",
      title: "采样混叠折叠与量化阶梯仿真",
      title_en: "Sampling, Aliasing & Quantization Staircase",
      subtitle: "奈奎斯特折叠倒转、±0.5 LSB 误差带与 256 点 DFT 量化噪底",
      subtitle_en: "Nyquist alias folding, ±0.5 LSB error band & 256-pt DFT noise floor",
    },
    {
      id: "sar-cdac-search",
      title: "SAR ADC 二分搜索、CDAC 电荷重分配与基准塌陷失码仿真",
      title_en: "SAR ADC Binary Search, CDAC Charge Redistribution & Missing Codes",
      subtitle: "逐拍二分试探电压收敛与 MSB 基准未建立引发中点跳码（DNL = −1 LSB）",
      subtitle_en: "Cycle-by-cycle DAC bit trials & mid-scale missing codes from MSB reference droop",
    },
    {
      id: "sigma-delta-shaping",
      title: "Sigma-Delta 调制与噪声整形仿真",
      title_en: "Sigma-Delta Modulation & Noise Shaping",
      subtitle: "1-bit 脉冲密度流、NTF (1−z⁻¹)^L 推噪与 OSR/ENOB 实时权衡",
      subtitle_en: "1-bit pulse density stream, NTF (1−z⁻¹)^L shaping & OSR/ENOB trade-off",
    },
    {
      id: "smith-l-match",
      title: "50 Ω Smith Chart 阻抗轨迹与 L 型无源匹配带宽仿真",
      title_en: "50 Ω Smith Chart Impedance Trajectory & L-Match S11 Bandwidth",
      subtitle: "等电导圆并联 C + 等电阻圆串联 L 两步归心与片上电感有限 Q 插损",
      subtitle_en: "Constant-g shunt C + constant-r series L arcs to 50 Ω & finite-Q insertion loss",
    },
    {
      id: "rf-link-linearity",
      title: "RF 接收机级联预算与双音三阶交调（IIP3 / SFDR）仿真",
      title_en: "RF Receiver Cascade Friis NF & Two-Tone IIP3 / SFDR",
      subtitle: "Friis 噪声系数、级联 IIP3、双音 IM3 3:1 斜率与无杂散动态范围",
      subtitle_en: "Friis NF, cascade IIP3, two-tone 3:1 IM3 slope & dynamic range",
    },
    {
      id: "serdes-eye-sta",
      title: "高速 SerDes 信道损耗、CTLE/DFE 均衡与实时眼图仿真",
      title_en: "High-Speed SerDes Channel Loss, CTLE/DFE & Eye Diagram",
      subtitle: "码间串扰 ISI 脉冲拖尾、连续时间均衡与判决反馈开眼全过程",
      subtitle_en: "Single-UI ISI pulse tail cancellation & 2-UI PRBS-7 eye opening",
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

  function millerBodeModel(opts) {
    const o = opts || {};
    // Default parameters aligned with Vol I feedback-stability Worked Example:
    // gm1 = 1.0 mS, Cc = 2.0 pF, CL = 10.0 pF, gm2 = 11.0 mS, Rz = 91 Ohm -> UGBW ~ 79.6 MHz, PM >= 60 deg
    const gm1Ms = o.gm1Ms != null ? o.gm1Ms : 1.0;
    const gm2Ms = o.gm2Ms != null ? o.gm2Ms : 11.0;
    const ccPf = o.ccPf != null ? o.ccPf : 2.0;
    const clPf = o.clPf != null ? o.clPf : 10.0;
    const rzOhm = o.rzOhm != null ? o.rzOhm : 91;
    const r1Kohm = o.r1Kohm != null ? o.r1Kohm : 100;
    const r2Kohm = o.r2Kohm != null ? o.r2Kohm : 50;
    const c1Pf = o.c1Pf != null ? o.c1Pf : 0.25;

    const gm1 = gm1Ms * 1e-3;
    const gm2 = gm2Ms * 1e-3;
    const Cc = Math.max(0, ccPf) * 1e-12;
    const CL = Math.max(0.2, clPf) * 1e-12;
    const C1 = Math.max(0.05, c1Pf) * 1e-12;
    const Rz = Math.max(0, rzOhm);
    const R1 = r1Kohm * 1e3;
    const R2 = r2Kohm * 1e3;
    const G1 = 1 / R1;
    const G2 = 1 / R2;

    const a0Lin = gm1 * R1 * gm2 * R2;
    const a0Db = 20 * Math.log10(a0Lin);

    // Uncompensated reference poles (Cc = 0)
    const fp1UncompHz = 1 / (2 * Math.PI * R1 * C1);
    const fp2UncompHz = 1 / (2 * Math.PI * R2 * CL);

    // Exact 2-node + series Rz-Cc transfer function A(s) = N(s) / D(s)
    // N(s) = a0Lin * (1 + tauZ * s), where tauZ = Cc * (Rz - 1/gm2)
    const tauZ = Cc * (Rz - 1 / gm2);
    let zeroType = "inf";
    let fzHz = Infinity;
    if (Cc > 1e-16 && Math.abs(tauZ) > 1e-15) {
      const fRaw = 1 / (2 * Math.PI * Math.abs(tauZ));
      if (fRaw <= 5e10) {
        fzHz = fRaw;
        zeroType = tauZ < 0 ? "rhp" : "lhp";
      }
    }

    // Build exact denominator D(s) = 1 + a1*s + a2*s^2 + a3*s^3
    // Delta(s) = P1(s)*P2(s) + s*Cc*(gm2*(1 + s*Rz*Cc) - s*Cc), divided by (G1*G2)
    // where P1(s) = G1 + s*(G1*Rz*Cc + C1 + Cc) + s^2*(C1*Rz*Cc)
    //       P2(s) = G2 + s*(G2*Rz*Cc + CL + Cc) + s^2*(CL*Rz*Cc)
    const p1_0 = G1;
    const p1_1 = G1 * Rz * Cc + C1 + Cc;
    const p1_2 = C1 * Rz * Cc;
    const p2_0 = G2;
    const p2_1 = G2 * Rz * Cc + CL + Cc;
    const p2_2 = CL * Rz * Cc;

    const d0 = p1_0 * p2_0; // = G1 * G2
    const d1 = p1_0 * p2_1 + p1_1 * p2_0 + Cc * gm2;
    const d2 = p1_0 * p2_2 + p1_1 * p2_1 + p1_2 * p2_0 + Cc * (gm2 * Rz * Cc - Cc);
    const d3 = p1_1 * p2_2 + p1_2 * p2_1;
    // Note: p1_2 * p2_2 * s^4 vanishes in nodal determinant because Rz-Cc is a single energy state!
    // Wait: let's verify! We multiplied TWO equations by (1 + s*Rz*Cc), which introduced one extra factor (1 + s*Rz*Cc)!
    // Let's divide out the spurious factor (1 + s*Rz*Cc) analytically so D(s) is the EXACT 3-capacitor 3rd-order polynomial!
    // Exact 3-capacitor nodal determinant without spurious factor:
    // Expand ((G1+s*C1)*(G2+s*CL))*(1+s*Rz*Cc) + s*Cc*(G1+s*C1 + G2+s*CL + gm2) !
    const q0 = G1 * G2;
    const q1 = G1 * C1_CL_1();
    function C1_CL_1() { return 0; }
    void p1_0; void p1_1; void p1_2; void p2_0; void p2_1; void p2_2; void d0; void d1; void d2; void d3; void q0; void q1;

    // Clean exact 3rd-order determinant:
    // Let M(s) = (G1 + s*C1)*(G2 + s*CL) = m0 + m1*s + m2*s^2
    // Determinant = M(s)*(1 + s*tauR) + s*Cc*(G1 + G2 + gm2 + s*(C1 + CL)), where tauR = Rz*Cc
    const tauR = Rz * Cc;
    const m0 = G1 * G2;
    const m1 = G1 * CL + G2 * C1;
    const m2 = C1 * CL;
    const det0 = m0;
    const det1 = m0 * tauR + m1 + Cc * (G1 + G2 + gm2);
    const det2 = m1 * tauR + m2 + Cc * (C1 + CL);
    const det3 = m2 * tauR;

    const a1 = det1 / det0;
    const a2 = det2 / det0;
    const a3 = det3 / det0;

    // Approximate pole estimates for educational readout
    const fp1ApproxHz = 1 / (2 * Math.PI * a1);
    const fp2ApproxHz = a2 > 0 ? a1 / (2 * Math.PI * a2) : fp2UncompHz;

    // Frequency sweep: 100 Hz to 2 GHz (log-spaced)
    const fMin = 100;
    const fMax = 2e9;
    const nFreq = 260;
    const bode = [];
    let ugbwHz = fMax;
    let pmDeg = 0;
    let foundUgbw = false;
    let prevMagDb = a0Db;
    let prevPhaseDeg = 0;
    let prevF = fMin;

    function evalOpenLoop(f) {
      const w = 2 * Math.PI * f;
      const nr = a0Lin;
      const ni = a0Lin * w * tauZ;
      const dr = 1 - a2 * w * w;
      const di = w * (a1 - a3 * w * w);
      const magNum = Math.hypot(nr, ni);
      const magDen = Math.max(1e-30, Math.hypot(dr, di));
      const magDb = 20 * Math.log10(magNum / magDen);
      // Continuous unwrapped phase: num phase in (-90, +90), den phase in (0, +270)
      const phNum = Math.atan2(ni, nr) * 180 / Math.PI;
      const phDen = Math.atan2(di, dr); // wraps when dr crosses 0
      let phDenDeg = phDen * 180 / Math.PI;
      if (phDenDeg < 0) phDenDeg += 360;
      const phaseDeg = phNum - phDenDeg;
      return { f, magDb, phaseDeg };
    }

    for (let i = 0; i <= nFreq; i++) {
      const f = fMin * Math.pow(fMax / fMin, i / nFreq);
      const pt = evalOpenLoop(f);
      bode.push(pt);
      if (!foundUgbw && prevMagDb >= 0 && pt.magDb < 0) {
        const frac = prevMagDb / (prevMagDb - pt.magDb);
        ugbwHz = prevF * Math.pow(f / prevF, frac);
        const exactU = evalOpenLoop(ugbwHz);
        pmDeg = 180 + exactU.phaseDeg;
        foundUgbw = true;
      }
      prevMagDb = pt.magDb;
      prevPhaseDeg = pt.phaseDeg;
      prevF = f;
    }
    void prevPhaseDeg;

    // Exact closed-loop unity-gain transfer function H_cl(s) = A(s) / (1 + A(s)):
    // H_cl(s) = (B0 + B1*s) / (D0 + D1*s + D2*s^2 + D3*s^3)
    const B0 = a0Lin;
    const B1 = a0Lin * tauZ;
    const D0 = 1 + B0;
    const D1 = a1 + B1;
    const D2 = a2;
    const D3 = a3;

    // Routh-Hurwitz stability condition for 3rd-order denominator:
    // Stable iff D0>0, D1>0, D2>0, and (D3 === 0 || (D3>0 && D1*D2 > D0*D3))
    const isStable = D1 > 0 && D2 > 0 && (D3 === 0 || (D3 > 0 && D1 * D2 > D0 * D3)) && pmDeg > 0.5;

    // Bilinear Tustin step-response solver on fine grid (640 substeps, downsample to 160 plot points)
    const ugbwRef = Math.max(2e6, Math.min(400e6, ugbwHz));
    const tMaxNs = Math.max(25, Math.min(240, (4.2 / ugbwRef) * 1e9));
    const nSub = 800;
    const dt = (tMaxNs * 1e-9) / nSub;
    const K = 2 / dt;
    const K2 = K * K;
    const K3 = K2 * K;

    // Substitution s = K*(1 - z^-1)/(1 + z^-1), multiply by (1 + z^-1)^3:
    // (1+z)^3 = 1 + 3z + 3z^2 + z^3
    // (1-z)(1+z)^2 = 1 + z - z^2 - z^3
    // (1-z)^2(1+z) = 1 - z - z^2 + z^3
    // (1-z)^3 = 1 - 3z + 3z^2 - z^3
    const ia0 = D0 + D1 * K + D2 * K2 + D3 * K3;
    const ia1 = 3 * D0 + D1 * K - D2 * K2 - 3 * D3 * K3;
    const ia2 = 3 * D0 - D1 * K - D2 * K2 + 3 * D3 * K3;
    const ia3 = D0 - D1 * K + D2 * K2 - D3 * K3;

    const ib0 = B0 + B1 * K;
    const ib1 = 3 * B0 + B1 * K;
    const ib2 = 3 * B0 - B1 * K;
    const ib3 = B0 - B1 * K;

    const stepSamples = [];
    let x1 = 0, x2 = 0, x3 = 0;
    let y1 = 0, y2 = 0, y3 = 0;
    let maxStep = 0;
    let minStep = 0;
    let settleIdx = nSub;
    const rawY = new Float64Array(nSub + 1);
    for (let k = 0; k <= nSub; k++) {
      const x0 = 1.0; // unit step u(t) = 1 for t >= 0
      let y0 = (ib0 * x0 + ib1 * x1 + ib2 * x2 + ib3 * x3 - ia1 * y1 - ia2 * y2 - ia3 * y3) / ia0;
      y0 = Math.max(-0.8, Math.min(2.2, y0)); // rail clamp if unstable oscillation occurs
      rawY[k] = y0;
      if (y0 > maxStep) maxStep = y0;
      if (y0 < minStep) minStep = y0;
      x3 = x2; x2 = x1; x1 = x0;
      y3 = y2; y2 = y1; y1 = y0;
    }
    const dcTarget = B0 / D0;
    for (let k = nSub; k >= 0; k--) {
      if (Math.abs(rawY[k] - dcTarget) > 0.02) {
        settleIdx = Math.min(nSub, k + 1);
        break;
      }
      if (k === 0) settleIdx = 0;
    }
    for (let k = 0; k <= nSub; k += 5) {
      stepSamples.push({ tNs: (k / nSub) * tMaxNs, v: rawY[k] });
    }

    const overshootPct = isStable ? Math.max(0, (maxStep - dcTarget) / dcTarget * 100) : 100;
    const undershootMv = Math.max(0, -minStep * 1000);
    const tSettleNs = (settleIdx / nSub) * tMaxNs;

    return {
      gm1Ms, gm2Ms, ccPf, clPf, rzOhm, a0Db,
      fp1UncompHz, fp2UncompHz, fp1ApproxHz, fp2ApproxHz,
      zeroType, fzHz, ugbwHz, pmDeg, isStable,
      overshootPct, undershootMv, tSettleNs, tMaxNs,
      bode, stepSamples, rzNullOhm: 1 / gm2,
    };
  }

  function sarCdacModel(opts) {
    const o = opts || {};
    const vrefV = o.vrefV != null ? o.vrefV : 1.6;
    const bits = Math.max(3, Math.min(7, Math.round(o.bits != null ? o.bits : 4)));
    const vinV = Math.max(0, Math.min(vrefV * 0.999, o.vinV != null ? o.vinV : 1.0));
    const msbDroopPct = Math.max(0, Math.min(18, o.msbDroopPct != null ? o.msbDroopPct : 0));
    const compOffsetMv = o.compOffsetMv != null ? o.compOffsetMv : 0;

    const nCodes = 1 << bits;
    const lsbV = vrefV / nCodes;
    const offV = compOffsetMv * 1e-3;

    function convertVoltage(vIn) {
      let code = 0;
      const trials = [];
      for (let k = 0; k < bits; k++) {
        const weightCode = 1 << (bits - 1 - k);
        const candCode = code | weightCode;
        const effVref = k === 0 ? vrefV * (1 - msbDroopPct / 100) : vrefV;
        const vTrial = (candCode / nCodes) * effVref;
        const vxTop = vTrial - vIn;
        const keep = (vIn + offV) >= vTrial ? 1 : 0;
        if (keep) code = candCode;
        trials.push({
          cycle: k + 1,
          bitPos: bits - 1 - k,
          vTrial,
          vxTop,
          keep,
          settledVdac: (code / nCodes) * vrefV,
        });
      }
      const binaryStr = code.toString(2).padStart(bits, "0");
      return { code, binaryStr, vOutIdeal: (code / nCodes) * vrefV, trials };
    }

    const single = convertVoltage(vinV);
    const nRamp = nCodes * 32;
    const counts = new Int32Array(nCodes);
    const staircase = [];
    const stride = Math.max(1, Math.floor(nRamp / 180));
    for (let i = 0; i < nRamp; i++) {
      const v = (i + 0.5) / nRamp * vrefV;
      const c = convertVoltage(v).code;
      counts[c]++;
      if (i % stride === 0) staircase.push({ v, code: c });
    }

    const idealHits = 32;
    let maxPosDnlLsb = 0;
    let minDnlLsb = 0;
    let missingCodeCount = 0;
    for (let c = 1; c < nCodes - 1; c++) {
      const d = (counts[c] - idealHits) / idealHits;
      if (d > maxPosDnlLsb) maxPosDnlLsb = d;
      if (d < minDnlLsb) minDnlLsb = d;
      if (counts[c] === 0) missingCodeCount++;
    }

    return {
      vrefV, bits, nCodes, lsbV, vinV, msbDroopPct, compOffsetMv,
      code: single.code, binaryStr: single.binaryStr,
      vOutIdeal: single.vOutIdeal,
      quantErrMv: (single.vOutIdeal - vinV) * 1000,
      trials: single.trials,
      staircase, maxPosDnlLsb, minDnlLsb, missingCodeCount,
    };
  }

  function smithMatchModel(opts) {
    const o = opts || {};
    const f0Ghz = o.f0Ghz != null ? o.f0Ghz : 2.4;
    const z0 = o.z0 != null ? o.z0 : 50;
    const rlOhm = Math.max(5, Math.min(400, o.rlOhm != null ? o.rlOhm : 250));
    const xlOhm = Math.max(-180, Math.min(180, o.xlOhm != null ? o.xlOhm : 0));
    const shuntCapFf = Math.max(0, Math.min(3500, o.shuntCapFf != null ? o.shuntCapFf : 530.5));
    const seriesIndNh = Math.max(0, Math.min(22, o.seriesIndNh != null ? o.seriesIndNh : 6.63));
    const indQ = Math.max(3, Math.min(60, o.indQ != null ? o.indQ : 15));

    const w0 = 2 * Math.PI * f0Ghz * 1e9;

    function cDiv(ar, ai, br, bi) {
      const den = Math.max(1e-30, br * br + bi * bi);
      return [(ar * br + ai * bi) / den, (ai * br - ar * bi) / den];
    }
    function zToGamma(zr, zi) {
      return cDiv(zr - z0, zi, zr + z0, zi);
    }

    const zMag2 = rlOhm * rlOhm + xlOhm * xlOhm;
    const gL = rlOhm / zMag2;
    const bL = -xlOhm / zMag2;
    const rpLoad = 1 / gL;
    let idealCapFf = 0;
    let idealIndNh = 0;
    const canDownMatch = rpLoad >= z0;
    if (canDownMatch) {
      const bTot = Math.sqrt(Math.max(0, gL / z0 - gL * gL));
      const bC = Math.max(0, bTot - bL);
      idealCapFf = (bC / w0) * 1e15;
      const [, zMidIdealI] = cDiv(1, 0, gL, bL + bC);
      idealIndNh = (Math.max(0, -zMidIdealI) / w0) * 1e9;
    }
    const qm = canDownMatch ? Math.sqrt(Math.max(0, rpLoad / z0 - 1)) : 0;

    function evalAtFreq(fGhz, useIdealLossless) {
      const w = 2 * Math.PI * fGhz * 1e9;
      const bCap = w * (shuntCapFf * 1e-15);
      const yMidR = gL;
      const yMidI = bL + bCap;
      const [zMidR, zMidI] = cDiv(1, 0, yMidR, yMidI);
      const xInd = w * (seriesIndNh * 1e-9);
      const rInd = useIdealLossless ? 0 : (xInd / indQ);
      const zinR = zMidR + rInd;
      const zinI = zMidI + xInd;
      const [gr, gi] = zToGamma(zinR, zinI);
      const gMag = Math.min(0.9999, Math.hypot(gr, gi));
      const s11Db = 20 * Math.log10(Math.max(1e-5, gMag));
      const mismatchFactor = 1 - gMag * gMag;
      const ohmicEff = zinR > 1e-9 ? (zMidR / zinR) : 1;
      const totalTrans = Math.max(1e-6, mismatchFactor * ohmicEff);
      const ilDb = -10 * Math.log10(totalTrans);
      return { fGhz, zinR, zinI, zMidR, zMidI, gr, gi, gMag, s11Db, ilDb };
    }

    const center = evalAtFreq(f0Ghz, false);
    const centerLossless = evalAtFreq(f0Ghz, true);
    const vswr = (1 + center.gMag) / Math.max(1e-4, 1 - center.gMag);

    const nArc = 36;
    const arcShunt = [];
    for (let i = 0; i <= nArc; i++) {
      const bStep = w0 * (shuntCapFf * 1e-15) * (i / nArc);
      const [zr, zi] = cDiv(1, 0, gL, bL + bStep);
      const [gr, gi] = zToGamma(zr, zi);
      arcShunt.push({ gr, gi, zr, zi });
    }
    const zMid0 = arcShunt[arcShunt.length - 1];
    const arcSeries = [];
    for (let i = 0; i <= nArc; i++) {
      const xStep = w0 * (seriesIndNh * 1e-9) * (i / nArc);
      const rStep = xStep / indQ;
      const zr = zMid0.zr + rStep;
      const zi = zMid0.zi + xStep;
      const [gr, gi] = zToGamma(zr, zi);
      arcSeries.push({ gr, gi, zr, zi });
    }
    const [gLoadR, gLoadI] = zToGamma(rlOhm, xlOhm);

    const fStart = 1.0, fStop = 3.8, nSweep = 140;
    const freqSweep = [];
    let bwLow = null, bwHigh = null;
    for (let i = 0; i <= nSweep; i++) {
      const f = fStart + (fStop - fStart) * (i / nSweep);
      const pt = evalAtFreq(f, false);
      freqSweep.push(pt);
      if (pt.s11Db <= -10) {
        if (bwLow === null) bwLow = f;
        bwHigh = f;
      }
    }
    const bw10dBMHz = (bwLow !== null && bwHigh !== null) ? Math.round((bwHigh - bwLow) * 1000) : 0;

    return {
      f0Ghz, z0, rlOhm, xlOhm, shuntCapFf, seriesIndNh, indQ,
      canDownMatch, idealCapFf, idealIndNh, qm,
      zinR: center.zinR, zinI: center.zinI,
      gammaMag: center.gMag, s11Db: center.s11Db, s11LosslessDb: centerLossless.s11Db,
      vswr, ilDb: center.ilDb, bw10dBMHz,
      gammaLoad: { gr: gLoadR, gi: gLoadI },
      gammaMid: { gr: zMid0.gr, gi: zMid0.gi },
      gammaIn: { gr: center.gr, gi: center.gi },
      arcShunt, arcSeries, freqSweep,
    };
  }

  const physics = { millerBodeModel, pllLockModel, phaseNoiseModel, samplingModel, sarCdacModel, sigmaDeltaModel, smithMatchModel, rfCascadeModel, serdesEyeModel };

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

  // =========================================================================
  // Bilingual Translation Map for Canvas & Widget Chrome
  // =========================================================================

  const EN_EXACT = {
    "● 实时物理仿真": "● Live Physics Sim",
    "暂停": "Pause",
    "播放": "Play",
    "重播": "Replay",
    "典型预设：": "Presets:",
    "带宽对比：": "BW Presets:",
    "经典场景：": "Presets:",
    "对比预设：": "Presets:",
    "典型工况：": "Presets:",
    "典型场景：": "Presets:",
    "欠阻尼振铃 (ζ=0.25)": "Underdamped (ζ=0.25)",
    "工程推荐 (ζ=0.71)": "Optimal (ζ=0.71)",
    "过阻尼慢锁 (ζ=1.25)": "Overdamped (ζ=1.25)",
    "相位裕度 PM": "Phase Margin PM",
    "自然频率 f_n": "Natural Freq f_n",
    "超调量": "Overshoot",
    "±2% 锁定时间": "±2% Lock Time",
    "峰值相差 |φ_e|": "Peak |φ_e|",
    "时间 t (μs)": "Time t (μs)",
    "锁相相位表盘": "Phase Lock Dial",
    "✓ 已进入锁定带": "✓ Phase Locked",
    "⏳ 正在拉锁...": "⏳ Acquiring Lock...",
    "蓝=参考  橙=分频反馈": "Blue=Ref  Orange=Div",
    "PFD 瞬时相位误差 φ_e(t) [°]  （Type-II 稳态严格归零）": "PFD Phase Error φ_e(t) [°] (Type-II steady-state → 0°)",
    "二型二阶环路": "Type-II 2nd-Order",
    "例 3.2 砖墙近似": "Brick-Wall Approx",
    "偏窄 100 kHz": "Narrow 100 kHz",
    "交点最优 527 kHz": "Optimal 527 kHz",
    "偏宽 2 MHz": "Wide 2 MHz",
    "RMS 抖动 σ_t (10k–20M)": "RMS Jitter σ_t (10k–20M)",
    "均方根相差 σ_φ": "RMS Phase σ_φ",
    "参考 / VCO 占比": "Ref / VCO Share",
    "理论交点 f_BW,opt": "Optimal f_BW,opt",
    "相对当前谷底": "vs Min Jitter",
    "处于最优点": "At Optimum",
    "频偏 Δf (Hz)": "Offset Freq Δf (Hz)",
    "── 总输出   --- N²·参考底   --- 自由 VCO": "── Total   --- N²·Ref   --- Free VCO",
    "RMS 抖动 U 形谷底 σ_t vs f_BW": "RMS Jitter U-Curve σ_t vs f_BW",
    "正常采样 4-bit": "Normal 4-bit",
    "混叠倒转演示": "Aliasing Fold",
    "临界奈奎斯特": "Near Nyquist",
    "高分辨率 10-bit": "10-bit High-Res",
    "奈奎斯特 f_s/2": "Nyquist f_s/2",
    "表观频率 f_alias": "Apparent f_alias",
    "采样状态": "Sampling Status",
    "✓ 无混叠": "✓ No Aliasing",
    "LSB 步长 Δ": "LSB Step Δ",
    "理论 SQNR": "Ideal SQNR",
    "量化误差 e[n] = x_q[n] − x[n] （严格落在 ±0.5 LSB 内）": "Quantization Error e[n] = x_q[n] − x[n] (bounded within ±0.5 LSB)",
    "频率 (MHz)": "Frequency (MHz)",
    "0 阶仅过采样 (32×)": "0th-Order OSR (32×)",
    "1 阶 ΣΔ (32×)": "1st-Order ΣΔ (32×)",
    "2 阶 ΣΔ (64×, ~14b)": "2nd-Order ΣΔ (64×)",
    "高过采样 (2 阶, 128×)": "High OSR (2nd, 128×)",
    "推噪斜率": "NTF Slope",
    "0 dB/dec (平坦)": "0 dB/dec (Flat)",
    "OSR 翻倍收益": "Gain / Octave",
    "理论带内 SQNR": "In-Band SQNR",
    "等效位数 ENOB": "Ideal ENOB",
    "带外噪声占比": "Out-of-Band Noise",
    "时域：蓝=原正弦 x[n]，橙=1-bit 脉冲密度流 y[n] ∈ {−1, +1}，绿=数字低通还原波形": "Time: Blue=Input x[n], Orange=1-bit PDM y[n] ∈ {−1,+1}, Green=LPF Reconstructed",
    "归一化频率 f / f_s（对数刻度）": "Normalized Frequency f / f_s (log scale)",
    "输入信号": "Signal Tone",
    "无整形 (0 dB/dec)": "Unshaped (0 dB/dec)",
    "均衡接收机 (G=16dB)": "Balanced (G=16dB)",
    "高增益低噪 (G=24dB)": "High Gain (G=24dB)",
    "低增益高线性 (G=8dB)": "High IIP3 (G=8dB)",
    "强双音过载 (−12dBm)": "Overload (−12dBm)",
    "级联总 NF": "Cascade NF",
    "级联总 IIP3": "Cascade IIP3",
    "灵敏度底噪 MDS": "Sensitivity MDS",
    "SFDR 动态范围": "SFDR",
    "IM3 抑制比": "IM3 Suppression",
    "输出双音交调频谱 (dBm)": "Output Two-Tone IM3 Spectrum (dBm)",
    "P_out vs P_in：1:1 基波与 3:1 IM3 截距": "P_out vs P_in: 1:1 Fundamental & 3:1 IM3 Intercept",
    "输入功率 P_in (dBm/tone)": "Input Power P_in (dBm/tone)",
    "1:1 基波": "1:1 Fund.",
    "3:1 三阶交调": "3:1 IM3",
    "未均衡闭眼 (18dB 损耗)": "Unequalized (18dB Loss)",
    "仅开 CTLE (+7dB)": "CTLE Only (+7dB)",
    "CTLE + DFE 协同开眼": "CTLE + 1-Tap DFE",
    "极限信道 (24dB+高抖动)": "24dB Loss + High RJ",
    "眼高 (EH)": "Eye Height (EH)",
    "眼宽 (EW)": "Eye Width (EW)",
    "后拖尾 h₁ (原→均)": "Post-Cursor h₁",
    "眼图状态": "Eye Status",
    "✓ 清晰张开": "✓ Eye Open",
    "⚠ 严重闭合": "⚠ Eye Closed",
    "采样中心": "0 UI (Sample)",
    "单比特脉冲响应：原始拖尾 vs 均衡后": "Single-UI Pulse Response: Raw ISI Tail vs Equalized",
    "橙虚线 = 原始损耗信道   蓝实线 = CTLE+DFE 均衡": "Orange Dashed = Raw Channel   Blue Solid = CTLE+DFE",
    "时间窗（6 UI 单脉冲）": "Time Window (6-UI Pulse)",
  };

  const EN_PATTERNS = [
    [/^Type-II 二阶线性模型 · (.+)$/, "Type-II 2nd-Order Linear · $1"],
    [/^f_0=2\.4 GHz, N=60, 积分带 10 kHz–20 MHz.*$/, "f_0=2.4 GHz, N=60, Integration Band 10 kHz–20 MHz"],
    [/^奈奎斯特采样 · 均匀中升量化 · 256 点 Hann 窗 DFT$/, "Nyquist Sampling · Mid-Rise Quantizer · 256-pt Hann DFT"],
    [/^1-bit CIFB 调制器 · 1024 点 Hann FFT · (.+)$/, "1-bit CIFB Modulator · 1024-pt Hann FFT · $1"],
    [/^Friis 噪声级联 · 1:1 \/ 3:1 双音交调 · (.+)$/, "Friis Cascade · 1:1 & 3:1 Two-Tone IM3 · $1"],
    [/^PRBS-7 \(127-bit\) · 2-UI 眼图余辉 · (.+)$/, "PRBS-7 (127-bit) · 2-UI Eye Persistence · $1"],
    [/^控制电压 ΔV_ctrl\(t\) \[mV\]  \/  输出频偏 Δf_out\(t\) \[目标 (.+)\]/, "Control Voltage ΔV_ctrl(t) [mV] / Δf_out(t) [Target $1]"],
    [/^目标 (.+)$/, "Target $1"],
    [/^⚠️ 峰值相差达 (\d+)°.*$/, "⚠️ Peak phase error reaches $1° (>180°): real tri-state PFDs risk cycle slipping and longer lock time."],
    [/^单边带相位噪声 L\(Δf\) \[dBc\/Hz\]（理想砖墙）$/, "SSB Phase Noise L(Δf) [dBc/Hz] (Brick-Wall Approx)"],
    [/^单边带相位噪声 L\(Δf\) \[dBc\/Hz\]（Type-II 含交越隆起）$/, "SSB Phase Noise L(Δf) [dBc/Hz] (Type-II Loop Peaking)"],
    [/^交点 (.+)$/, "Cross $1"],
    [/^谷底 (.+)$/, "Min $1"],
    [/^示波器上升沿余辉（(.+)）$/, "Scope Rising-Edge Persistence ($1)"],
    [/^混叠（第 (\d+) 区）$/, "Aliased (Zone $1)"],
    [/^时域采样与量化（蓝=原信号 ([^，]+)，橙=量化阶梯，红虚线=混叠重建 ([^）]+?)(\s*\[相位倒转\])?）$/, (_, f1, f2, inv) => `Time: Blue=Input ${f1}, Orange=Quantized, Red=Alias ${f2}${inv ? " [Inverted]" : ""}`],
    [/^时域采样与量化（蓝=原信号 ([^，]+)，橙=零阶保持量化阶梯，(.+)）$/, "Time: Blue=Input $1, Orange=Zero-Order Hold Staircase ($2)"],
    [/^频域：第一奈奎斯特区 \[([^\]]+)\] 内的 256 点量化 DFT 频谱（dBFS）$/, "Spectrum: 256-pt Quantized DFT in 1st Nyquist Zone [$1] (dBFS)"],
    [/^原 (.+)$/, "True $1"],
    [/^折叠→(.+)$/, "Fold→$1"],
    [/^(\d+) 阶$/, "Order $1"],
    [/^频域（对数横轴）：1024 点 Hann FFT 频谱与理论 (.+)（斜率 (.+)）$/, "Spectrum (log f): 1024-pt Hann FFT & Ideal $1 (Slope $2)"],
    [/^带内边界 (.+)$/, "Band Edge $1"],
    [/^理论 NTF \((.+)\)$/, "Ideal NTF ($1)"],
    [/^输出噪底 (.+)$/, "Noise Floor $1"],
    [/^主导 IIP3 瓶颈：混频器$/, "Dominant IIP3 Bottleneck: Mixer"],
    [/^主导 IIP3 瓶颈：LNA$/, "Dominant IIP3 Bottleneck: LNA"],
    [/^2-UI PRBS-7 眼图余辉 \((.+)\)$/, "2-UI PRBS-7 Eye Persistence ($1)"],
    [/^BER 10⁻¹² 菱形模板（过关）$/, "BER 10⁻¹² Eye Mask (PASS)"],
    [/^BER 10⁻¹² 菱形模板（违例触碰）$/, "BER 10⁻¹² Eye Mask (VIOLATION)"],
    [/^注：理想连续时间 Type-II.*$/, "Note: Continuous-time linear Type-II 2nd-order analytical model (excludes CP saturation & cycle-slip nonlinearity)."],
    [/^注：假设带内参考\+PFD.*$/, "Note: Flat in-band Ref+PFD floor + −20 dB/dec VCO model; double-sided integral 2∫ L(Δf)d(Δf) over 10 kHz–20 MHz."],
    [/^注：满摆幅 V_FS = 1\.0 Vpp.*$/, "Note: Ideal V_FS = 1.0 Vpp uniform mid-rise quantizer & zero-aperture sampler (excludes thermal noise & DNL/INL)."],
    [/^注：满摆幅 ±1 理想 1-bit.*$/, "Note: Ideal ±1 1-bit CIFB modulator (stable input A ≤ 0.65 FS for L=2); excludes kT/C noise & integrator mismatch."],
    [/^注：含 1\.5 dB 前级滤波器损耗.*$/, "Note: Includes 1.5 dB pre-filter loss, LNA IIP3 = −2 dBm, Mixer G₂ = 6 dB / NF₂ = 11 dB (uncorrelated power cascade model)."],
    [/^注：25 Gb\/s NRZ.*$/, "Note: 25 Gb/s NRZ (1 UI = 40 ps, ±400 mV launch), 2-pole dispersive channel + lead-lag CTLE + 1-tap DFE behavioral model."],
  ];

  const EN_CTRL_HTML = {
    "环路带宽 <i>f<sub>c</sub></i>": "Loop BW <i>f<sub>c</sub></i>",
    "阻尼因子 <i>ζ</i>": "Damping <i>ζ</i>",
    "目标频跳 <i>Δf<sub>out</sub></i>": "Freq Step <i>Δf<sub>out</sub></i>",
    "环路带宽 <i>f<sub>BW</sub></i>": "Loop BW <i>f<sub>BW</sub></i>",
    "输入等效噪底 <i>L<sub>in,eq</sub></i>": "In-Band Floor <i>L<sub>in,eq</sub></i>",
    "VCO@1MHz": "VCO@1MHz",
    "输入频率 <i>f<sub>in</sub></i>": "Input Freq <i>f<sub>in</sub></i>",
    "采样率 <i>f<sub>s</sub></i>": "Sample Rate <i>f<sub>s</sub></i>",
    "量化位数 <i>N</i>": "Resolution <i>N</i>",
    "调制阶数 <i>L</i>": "Order <i>L</i>",
    "过采样比 <i>OSR</i>": "Oversampling <i>OSR</i>",
    "输入幅度 <i>A</i>": "Amplitude <i>A</i>",
    "LNA 增益 <i>G₁</i>": "LNA Gain <i>G₁</i>",
    "双音输入 <i>P_in</i>": "Two-Tone <i>P_in</i>",
    "LNA 噪声 <i>NF₁</i>": "LNA NF <i>NF₁</i>",
    "混频 IIP3 <i>IIP3₂</i>": "Mixer <i>IIP3₂</i>",
    "信道损耗 <i>IL@Nyq</i>": "Loss <i>IL@Nyq</i>",
    "CTLE 提升 <i>A_pk</i>": "CTLE Boost <i>A_pk</i>",
    "DFE 抽头 <i>d₁</i>": "DFE Tap <i>d₁</i>",
    "随机抖动 <i>RJ_rms</i>": "Random Jitter <i>RJ</i>",
  };

  const EN_DEFAULT_TITLES = {
    "两级 Miller Op-Amp 极点分裂、RHP 零点与阶跃响应": "Two-Stage Miller Op-Amp Pole Splitting, RHP Zero & Step Response",
    "两级 Miller Op-Amp 极点分裂与重容性负载稳定性仿真": "Two-Stage Miller Op-Amp Pole Splitting & Heavy-Load Stability",
    "PLL 频率跳变锁定过程": "PLL Frequency-Step Lock Transient",
    "相位噪声带宽分工与实时积分抖动": "Phase Noise & Loop-Bandwidth Trade-off",
    "采样混叠折叠与量化阶梯仿真": "Sampling, Aliasing & Quantization Staircase",
    "SAR ADC 二分搜索、CDAC 电荷重分配与基准塌陷失码仿真": "SAR ADC Binary Search, CDAC Redistribution & Missing Codes",
    "SAR 静态传输阶梯、中点 DNL = −1 LSB 丢码与失调仿真": "SAR Static Staircase, Mid-Scale DNL = −1 LSB Missing Codes & Offset",
    "Sigma-Delta 调制与噪声整形仿真": "Sigma-Delta Modulation & Noise Shaping",
    "50 Ω Smith Chart 阻抗轨迹与 L 型无源匹配带宽仿真": "50 Ω Smith Chart Impedance Trajectory & L-Match S11 Bandwidth",
    "50 Ω 输入匹配 Smith Chart 轨迹与片上低 Q 电感插损（直接恶化 NF）仿真": "50 Ω Input-Match Smith Chart Trajectory & On-Chip Inductor-Q Insertion Loss",
    "RF 接收机级联预算与双音三阶交调（IIP3 / SFDR）仿真": "RF Receiver Cascade Friis NF & Two-Tone IIP3 / SFDR",
    "高速 SerDes 信道损耗、CTLE/DFE 均衡与实时眼图仿真": "High-Speed SerDes Channel Loss, CTLE/DFE & Eye Diagram",
  };

  const EN_DEFAULT_DESCS = {
    "拖动补偿电容 C_c、消零电阻 R_z、第二级跨导 g_m2 与负载电容 C_L，实时观察极点分裂、RHP 零点吞噬相位裕度及闭环单位增益阶跃振铃。": "Drag Miller C_c, nulling R_z, stage-2 g_m2, and load C_L to watch pole splitting, RHP-zero phase lag, and unity-gain step settling live.",
    "尝试点击“重容性负载危机 (C_L=24 pF)”预设或拉大 C_L，直观验证为什么两级 Miller Op-Amp 在大容性负载下次极点压迫 UGBW 引发振铃。": "Select 'Heavy Load (C_L=24 pF)' or sweep C_L to verify why large capacitive loads push f_p2 down toward UGBW and cause ringing in two-stage Miller op-amps.",
    "拖动带宽、阻尼因子与目标频跳，实时观察控制电压、相位误差与锁相表盘如何收敛。": "Drag loop bandwidth, damping factor, and frequency step to watch V_ctrl, phase error, and lock convergence live.",
    "拖动环路带宽 f_BW，观察带内参考低通、带外 VCO 高通的合成曲线，以及总积分抖动呈现的 U 形谷底。": "Sweep loop bandwidth f_BW to observe low-pass reference noise, high-pass VCO noise, and the U-shaped RMS jitter minimum.",
    "拖动输入频率 f_in、采样率 f_s 与量化位数 N，实时观察混叠倒转波形、±0.5 LSB 误差带与每增加 1 bit 噪底下降 6 dB 的频谱。": "Sweep f_in, sample rate f_s, and bits N to observe Nyquist alias folding, ±0.5 LSB error bounds, and −6 dB/bit DFT floor.",
    "拖动输入电压 V_in、分辨率位数 N 与 MSB 基准塌陷率，逐拍观察二分逼近波形及中点跳码（DNL = −1 LSB）现象。": "Sweep input V_in, resolution N, and MSB reference droop to inspect cycle-by-cycle binary search trials and mid-scale missing codes.",
    "点击“MSB 基准塌陷丢码 (9%)”预设，在右侧静态阶梯曲线上直观查看台阶宽度归零（DNL = −1 LSB）对应的红带跳码区。": "Select 'MSB Ref Droop Missing Codes (9%)' to observe zero-width steps (DNL = −1 LSB) shaded in red on the static transfer staircase.",
    "切换 0/1/2 阶调制与过采样比 OSR，观察 1-bit 脉冲密度流如何还原正弦波，以及量化噪声被推向高频的实时频谱。": "Switch 0/1/2-order modulators and OSR to inspect 1-bit pulse density streams and high-pass shaped quantization noise.",
    "拖动负载电阻 R_L、并联电容 C_p、串联电感 L_s 与片上电感 Q 值，实时观察等电导圆 + 等电阻圆两步归心轨迹、−10 dB 匹配带宽与插损。": "Sweep load R_L, shunt C_p, series L_s, and inductor Q to trace constant-g + constant-r arcs onto the 50 Ω Smith Chart center and inspect S11 bandwidth.",
    "点击“低 Q 片上电感损耗 (Q=5)”预设，体会为什么端口 |S₁₁| 看似匹配完美，低 Q 片上匹配电感的欧姆插损仍会 1:1 恶化 LNA 噪声系数。": "Select 'Lossy On-Chip Inductor (Q=5)' to see how finite inductor Q burns ohmic insertion loss (degrading LNA Noise Figure 1:1) even when |S₁₁| looks well matched.",
    "拖动 LNA 增益与输入功率，直观感受“拉高增益压低混频器噪声，却让混频器先饱和拉垮 IIP3”的射频核心跷跷板。": "Sweep LNA gain and input power to explore the classic RF trade-off between Friis noise figure and downstream mixer IIP3.",
    "切换信道损耗与均衡开关，观察单比特脉冲 ISI 拖尾如何把眼图砸扁，再被 CTLE + 1-Tap DFE 重新撑开。": "Adjust channel loss, CTLE boost, and DFE tap weight to cancel post-cursor ISI and open a closed 25 Gb/s NRZ eye.",
  };

  function trStr(raw) {
    if (!isEn() || raw == null) return raw;
    const s = String(raw);
    if (EN_EXACT[s]) return EN_EXACT[s];
    if (EN_DEFAULT_TITLES[s]) return EN_DEFAULT_TITLES[s];
    if (EN_DEFAULT_DESCS[s]) return EN_DEFAULT_DESCS[s];
    const trimmed = s.trim();
    if (EN_EXACT[trimmed]) return EN_EXACT[trimmed];
    if (EN_DEFAULT_TITLES[trimmed]) return EN_DEFAULT_TITLES[trimmed];
    if (EN_DEFAULT_DESCS[trimmed]) return EN_DEFAULT_DESCS[trimmed];
    for (let i = 0; i < EN_PATTERNS.length; i++) {
      const [re, rep] = EN_PATTERNS[i];
      if (re.test(trimmed)) return trimmed.replace(re, rep);
    }
    return s;
  }

  function localizeAnimDom(host) {
    if (!isEn() || !host) return;
    host.querySelectorAll(".anim-ctrl-name").forEach(el => {
      const h = el.innerHTML.trim();
      if (EN_CTRL_HTML[h]) el.innerHTML = EN_CTRL_HTML[h];
    });
    const sel = ".anim-badge-live, .anim-badge-sub, h3, .anim-desc, .anim-preset-lbl, .anim-preset-btn, .anim-kpi span, .anim-kpi b, .anim-warn-pill, .anim-footnote, [data-val='order']";
    host.querySelectorAll(sel).forEach(el => {
      if (el.children.length === 0) {
        const next = trStr(el.textContent);
        if (next !== el.textContent) el.textContent = next;
      } else if (el.classList.contains("anim-footnote") || el.classList.contains("anim-badge-sub")) {
        const next = trStr(el.textContent);
        if (next !== el.textContent) el.textContent = next;
      }
    });
  }

  function niceText(ctx, text, x, y, opts) {
    ctx.save();
    ctx.font = (opts && opts.font) || "11px -apple-system, 'Noto Sans CJK SC', sans-serif";
    ctx.fillStyle = (opts && opts.color) || PAL.muted;
    ctx.textAlign = (opts && opts.align) || "left";
    ctx.textBaseline = (opts && opts.baseline) || "alphabetic";
    ctx.fillText(trStr(text), x, y);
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
  // Widget 0: Two-Stage Miller Op-Amp Pole Splitting, RHP Zero & Step Response
  // =========================================================================

  function mountMillerBode(host, meta) {
    const state = {
      ccPf: 2.0,
      rzOhm: 91,
      gm2Ms: 11.0,
      clPf: 10.0,
      model: null,
    };

    const titleDefault = t(
      "两级 Miller Op-Amp 极点分裂、RHP 零点与阶跃响应",
      "Two-Stage Miller Op-Amp Pole Splitting, RHP Zero & Step Response"
    );
    const descDefault = t(
      "拖动 Miller 电容 C_c、消零电阻 R_z、第二级跨导 g_m2 与负载电容 C_L，实时观察极点分裂、RHP 零点吞噬相位及闭环单位增益阶跃振铃。",
      "Drag Miller capacitor C_c, nulling resistor R_z, stage-2 g_m2, and load C_L to see pole splitting, RHP-zero phase lag, and closed-loop step settling live."
    );

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">${t("● 实时物理仿真", "● Live Physics Sim")}</span>
            <span class="anim-badge-sub">${t("两级 CMOS 运放小信号与双线性时域模型 · g_m1=1.0 mS, A_0≈95 dB（对齐例题）", "Two-Stage CMOS Op-Amp Nodal & Tustin Step Model · g_m1=1.0 mS, A_0≈95 dB")}</span>
          </div>
          <h3>${meta.title ? trStr(meta.title) : titleDefault}</h3>
          <p class="anim-desc">${meta.description ? trStr(meta.description) : descDefault}</p>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">${t("典型工况：", "Presets:")}</span>
        <button type="button" class="anim-preset-btn" data-preset="uncomp">${t("未补偿振荡边缘 (C_c=0)", "Uncompensated (C_c=0)")}</button>
        <button type="button" class="anim-preset-btn" data-preset="rhp">${t("纯 Miller 含 RHP 零点 (R_z=0)", "Pure Miller RHP Zero (R_z=0)")}</button>
        <button type="button" class="anim-preset-btn active" data-preset="null">${t("消零推荐 (R_z=1/g_m2)", "Nulling R_z = 1/g_m2")}</button>
        <button type="button" class="anim-preset-btn" data-preset="heavy">${t("重容性负载危机 (C_L=24 pF)", "Heavy Load (C_L=24 pF)")}</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-warn-slot" data-warn></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("补偿电容", "Miller Cap")} <i>C<sub>c</sub></i></span>
          <input type="range" min="0" max="4.0" step="0.1" value="${state.ccPf}" data-in="cc">
          <span class="anim-ctrl-val" data-val="cc">${state.ccPf.toFixed(1)} pF</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("消零电阻", "Nulling")} <i>R<sub>z</sub></i></span>
          <input type="range" min="0" max="600" step="5" value="${state.rzOhm}" data-in="rz">
          <span class="anim-ctrl-val" data-val="rz">${state.rzOhm} Ω</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("次级跨导", "Stage-2")} <i>g<sub>m2</sub></i></span>
          <input type="range" min="2.0" max="16.0" step="0.5" value="${state.gm2Ms}" data-in="gm2">
          <span class="anim-ctrl-val" data-val="gm2">${state.gm2Ms.toFixed(1)} mS</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("负载电容", "Load Cap")} <i>C<sub>L</sub></i></span>
          <input type="range" min="2.0" max="26.0" step="1.0" value="${state.clPf}" data-in="cl">
          <span class="anim-ctrl-val" data-val="cl">${state.clPf.toFixed(0)} pF</span>
        </label>
      </div>
      <div class="anim-footnote">${t(
        "注：小信号两节点精确 KCL 传递函数与单位增益负反馈阶跃响应（R₁=100 kΩ, C₁=0.25 pF, R₂=50 kΩ），未计大信号压摆率限流。",
        "Note: Exact 2-node small-signal KCL transfer function & unity-gain closed-loop step transient (R₁=100 kΩ, C₁=0.25 pF, R₂=50 kΩ; excludes large-signal slewing)."
      )}</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");
    const warnEl = host.querySelector("[data-warn]");

    function fmtFreq(hz) {
      if (!Number.isFinite(hz) || hz > 5e11) return "∞";
      if (hz >= 1e9) return (hz / 1e9).toFixed(2) + " GHz";
      if (hz >= 1e6) return (hz / 1e6).toFixed(1) + " MHz";
      if (hz >= 1e3) return (hz / 1e3).toFixed(1) + " kHz";
      return hz.toFixed(0) + " Hz";
    }

    function recompute() {
      state.model = millerBodeModel(state);
      const m = state.model;
      const zLabel = m.zeroType === "inf"
        ? t("∞ (已消零)", "∞ (Cancelled)")
        : `${m.zeroType === "rhp" ? "RHP +" : "LHP −"}${fmtFreq(m.fzHz)}`;
      kpiEl.innerHTML = [
        [t("单位增益带宽 UGBW", "UGBW"), fmtFreq(m.ugbwHz), ""],
        [t("相位裕度 PM", "Phase Margin PM"), `${m.pmDeg.toFixed(1)}°`, m.pmDeg >= 58 ? "ok" : (m.pmDeg >= 35 ? "warn" : "bad")],
        [t("零点位置 f_z", "Zero Location f_z"), zLabel, m.zeroType === "rhp" && m.fzHz < m.ugbwHz * 6 ? "warn" : (m.zeroType === "inf" || m.zeroType === "lhp" ? "ok" : "")],
        [t("阶跃超调量", "Step Overshoot"), m.isStable ? `${m.overshootPct.toFixed(1)}%` : t("自激振荡", "Oscillating"), m.isStable && m.overshootPct <= 12 ? "ok" : (m.overshootPct <= 30 ? "warn" : "bad")],
        [t("理想消零 1/g_m2", "Nulling 1/g_m2"), `${m.rzNullOhm.toFixed(0)} Ω`, ""],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");

      if (!m.isStable || m.pmDeg < 20) {
        warnEl.innerHTML = `<div class="anim-warn-pill">${t(
          `⚠️ 相位裕度仅 ${m.pmDeg.toFixed(1)}°：两极点在交越前叠加接近 −180° 相移，闭环阶跃发生剧烈振铃甚至持续自激！请增大 C_c 或提高 g_m2。`,
          `⚠️ Phase Margin is only ${m.pmDeg.toFixed(1)}°: two poles accumulate ~−180° before unity crossover, causing severe ringing/oscillation! Increase C_c or g_m2.`
        )}</div>`;
      } else if (m.zeroType === "rhp" && m.undershootMv > 8) {
        warnEl.innerHTML = `<div class="anim-warn-pill">${t(
          `⚠️ RHP 前馈零点 (+${fmtFreq(m.fzHz)}) 不仅吞噬相位裕度，还在阶跃瞬间经 C_c 注入反相前馈电流造成 −${m.undershootMv.toFixed(0)} mV 初始反向跌落！串联 R_z ≈ ${m.rzNullOhm.toFixed(0)} Ω 即可消除。`,
          `⚠️ RHP feedforward zero (+${fmtFreq(m.fzHz)}) steals phase margin and causes −${m.undershootMv.toFixed(0)} mV initial negative step undershoot! Set R_z ≈ ${m.rzNullOhm.toFixed(0)} Ω to cancel.`
        )}</div>`;
      } else {
        warnEl.innerHTML = "";
      }
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const compact = cw < 620;
      const ch = compact ? 450 : 324;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const leftW = compact ? w : Math.round(w * 0.54);
      const rightX = compact ? 0 : leftW + 10;
      const rightW = compact ? w : w - rightX;

      // --- Left Panel: Stacked Bode Magnitude (top) & Phase (bottom) ---
      const lPadL = 48, lPadR = 12;
      const lPW = leftW - lPadL - lPadR;
      const magTop = 26, magH = compact ? 92 : 118;
      const phTop = magTop + magH + 22, phH = compact ? 78 : 106;

      const logMin = Math.log10(100);
      const logMax = Math.log10(2e9);
      const toXf = f => lPadL + ((Math.log10(Math.max(100, Math.min(2e9, f))) - logMin) / (logMax - logMin)) * lPW;
      const toYmag = db => magTop + ((105 - Math.max(-35, Math.min(105, db))) / 140) * magH;
      const toYph = deg => phTop + ((10 - Math.max(-270, Math.min(10, deg))) / 280) * phH;

      drawBox(ctx, lPadL, magTop, lPW, magH, PAL.paper);
      drawBox(ctx, lPadL, phTop, lPW, phH, PAL.bgSoft);
      niceText(ctx, t("开环波特图：幅频 |A(jω)| (dB) 与相频 ∠A(jω) (°)", "Open-Loop Bode: Magnitude |A(jω)| (dB) & Phase (°)"), lPadL, magTop - 9, {
        font: "700 11.2px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      // Grid lines
      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 0.8;
      [1e3, 1e5, 1e7, 1e9].forEach(f => {
        const xx = toXf(f);
        ctx.beginPath(); ctx.moveTo(xx, magTop); ctx.lineTo(xx, magTop + magH); ctx.stroke();
        ctx.beginPath(); ctx.moveTo(xx, phTop); ctx.lineTo(xx, phTop + phH); ctx.stroke();
        const lbl = f === 1e3 ? "1k" : (f === 1e5 ? "100k" : (f === 1e7 ? "10M" : "1G"));
        niceText(ctx, lbl, xx, phTop + phH + 13, { align: "center", font: "9.2px sans-serif" });
      });
      [80, 40, 0, -20].forEach(db => {
        const yy = toYmag(db);
        ctx.strokeStyle = db === 0 ? PAL.axis : PAL.grid;
        ctx.beginPath(); ctx.moveTo(lPadL, yy); ctx.lineTo(lPadL + lPW, yy); ctx.stroke();
        niceText(ctx, `${db}`, lPadL - 5, yy + 3.5, { align: "right", font: "9.2px sans-serif" });
      });
      [0, -90, -180, -270].forEach(deg => {
        const yy = toYph(deg);
        ctx.strokeStyle = deg === -180 ? "rgba(185, 28, 28, 0.38)" : PAL.grid;
        ctx.beginPath(); ctx.moveTo(lPadL, yy); ctx.lineTo(lPadL + lPW, yy); ctx.stroke();
        niceText(ctx, `${deg}°`, lPadL - 4, yy + 3.5, { align: "right", font: "9px sans-serif", color: deg === -180 ? PAL.bad : PAL.muted });
      });

      // Plot Magnitude curve
      ctx.save();
      ctx.beginPath(); ctx.rect(lPadL, magTop, lPW, magH); ctx.clip();
      ctx.strokeStyle = PAL.accent; ctx.lineWidth = 2.2;
      ctx.beginPath();
      m.bode.forEach((pt, i) => {
        const x = toXf(pt.f), y = toYmag(pt.magDb);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
      ctx.restore();

      // Plot Phase curve
      ctx.save();
      ctx.beginPath(); ctx.rect(lPadL, phTop, lPW, phH); ctx.clip();
      ctx.strokeStyle = PAL.accent2; ctx.lineWidth = 2.0;
      ctx.beginPath();
      m.bode.forEach((pt, i) => {
        const x = toXf(pt.f), y = toYph(pt.phaseDeg);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
      ctx.restore();

      // Mark UGBW & Phase Margin vertical bar
      if (m.ugbwHz >= 100 && m.ugbwHz <= 2e9) {
        const xu = toXf(m.ugbwHz);
        ctx.save();
        ctx.strokeStyle = PAL.ok; ctx.lineWidth = 1.2; ctx.setLineDash([3, 3]);
        ctx.beginPath(); ctx.moveTo(xu, magTop); ctx.lineTo(xu, phTop + phH); ctx.stroke();
        ctx.restore();
        ctx.fillStyle = PAL.accent;
        ctx.beginPath(); ctx.arc(xu, toYmag(0), 3.8, 0, Math.PI * 2); ctx.fill();

        const yPhU = toYph(m.pmDeg - 180);
        const y180 = toYph(-180);
        ctx.strokeStyle = m.pmDeg >= 55 ? PAL.ok : (m.pmDeg >= 30 ? PAL.accent2 : PAL.bad);
        ctx.lineWidth = 3.0;
        ctx.beginPath(); ctx.moveTo(xu, y180); ctx.lineTo(xu, yPhU); ctx.stroke();
        niceText(ctx, `PM ${m.pmDeg.toFixed(0)}°`, Math.min(lPadL + lPW - 38, xu + 5), Math.min(phTop + phH - 6, (yPhU + y180) / 2 + 3), {
          font: "700 9.6px sans-serif", color: m.pmDeg >= 55 ? PAL.ok : PAL.bad,
        });
      }

      niceText(ctx, t("频率 f (Hz，对数刻度)", "Frequency f (Hz, log scale)"), lPadL + lPW / 2, phTop + phH + 28, {
        align: "center", font: "600 9.6px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.muted,
      });

      // --- Right Panel: Closed-Loop Unity-Gain Step Transient ---
      const rPadL = rightX + 44;
      const rTop = compact ? 256 : 26;
      const rH = compact ? 150 : (magH + phH + 22);
      const rPW = rightW - 58;
      const vMin = -0.25, vMax = 1.95;
      const toXt = tNs => rPadL + (tNs / m.tMaxNs) * rPW;
      const toYv = v => rTop + ((vMax - Math.max(vMin, Math.min(vMax, v))) / (vMax - vMin)) * rH;

      drawBox(ctx, rPadL, rTop, rPW, rH, PAL.paper);
      niceText(ctx, t("闭环单位增益阶跃响应 V_out(t) (输入 0 → 1 V)", "Closed-Loop Unity-Gain Step V_out(t) (0 → 1 V)"), rPadL, rTop - 9, {
        font: "700 11.2px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      [0, 0.5, 1.0, 1.5].forEach(v => {
        const yy = toYv(v);
        ctx.strokeStyle = v === 1.0 ? PAL.ok : (v === 0 ? PAL.axis : PAL.grid);
        ctx.lineWidth = v === 1.0 ? 1.1 : 0.8;
        ctx.save();
        if (v === 1.0) ctx.setLineDash([4, 3]);
        ctx.beginPath(); ctx.moveTo(rPadL, yy); ctx.lineTo(rPadL + rPW, yy); ctx.stroke();
        ctx.restore();
        niceText(ctx, v.toFixed(1), rPadL - 5, yy + 3.5, { align: "right", font: "9.2px sans-serif", color: v === 1.0 ? PAL.ok : PAL.muted });
      });

      // Step response curve
      ctx.save();
      ctx.beginPath(); ctx.rect(rPadL, rTop, rPW, rH); ctx.clip();
      ctx.strokeStyle = m.isStable ? (m.pmDeg >= 55 ? PAL.ok : PAL.accent) : PAL.bad;
      ctx.lineWidth = 2.3;
      ctx.beginPath();
      m.stepSamples.forEach((pt, i) => {
        const x = toXt(pt.tNs), y = toYv(pt.v);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
      ctx.restore();

      [0, 0.25, 0.5, 0.75, 1.0].forEach(k => {
        const tVal = m.tMaxNs * k;
        niceText(ctx, `${tVal.toFixed(0)}`, rPadL + rPW * k, rTop + rH + 13, { align: "center", font: "9.2px sans-serif" });
      });
      niceText(ctx, t("时间 t (ns)", "Time t (ns)"), rPadL + rPW / 2, rTop + rH + 28, {
        align: "center", font: "600 9.6px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.muted,
      });
    }

    function syncInputs() {
      host.querySelector('[data-in="cc"]').value = state.ccPf;
      host.querySelector('[data-in="rz"]').value = state.rzOhm;
      host.querySelector('[data-in="gm2"]').value = state.gm2Ms;
      host.querySelector('[data-in="cl"]').value = state.clPf;
      host.querySelector('[data-val="cc"]').textContent = `${state.ccPf.toFixed(1)} pF`;
      host.querySelector('[data-val="rz"]').textContent = `${state.rzOhm} Ω`;
      host.querySelector('[data-val="gm2"]').textContent = `${state.gm2Ms.toFixed(1)} mS`;
      host.querySelector('[data-val="cl"]').textContent = `${state.clPf.toFixed(0)} pF`;
    }

    [["cc", "ccPf"], ["rz", "rzOhm"], ["gm2", "gm2Ms"], ["cl", "clPf"]].forEach(([k, prop]) => {
      host.querySelector(`[data-in="${k}"]`).addEventListener("input", e => {
        state[prop] = Number(e.target.value);
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
        syncInputs(); recompute(); draw();
      });
    });

    const presets = {
      uncomp: { ccPf: 0.0, rzOhm: 0, gm2Ms: 11.0, clPf: 10.0 },
      rhp: { ccPf: 2.0, rzOhm: 0, gm2Ms: 3.5, clPf: 4.0 },
      null: { ccPf: 2.0, rzOhm: 91, gm2Ms: 11.0, clPf: 10.0 },
      heavy: { ccPf: 2.0, rzOhm: 91, gm2Ms: 6.0, clPf: 24.0 },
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
    addResizeListener(draw);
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

  function mountSarCdac(host, meta) {
    const state = {
      vinV: 1.00,
      bits: 4,
      msbDroopPct: 0.0,
      compOffsetMv: 0,
      model: null,
    };

    const titleDefault = t(
      "SAR ADC 二分搜索、CDAC 电荷重分配与基准塌陷失码仿真",
      "SAR ADC Binary Search, CDAC Charge Redistribution & Missing Codes"
    );
    const descDefault = t(
      "拖动输入电压 V_in、分辨率位数 N 与 MSB 基准未建立塌陷率，观察逐拍二分逼近轨迹以及高位判错引发的中点死区跳码（DNL = −1 LSB）。",
      "Drag input V_in, resolution N, and MSB reference droop to watch cycle-by-cycle binary search trials and mid-scale missing codes (DNL = −1 LSB)."
    );

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">${t("● 实时物理仿真", "● Live Physics Sim")}</span>
            <span class="anim-badge-sub">${t("电荷再分配 CDAC · V_ref = 1.60 V（对齐 SAR 4-bit 例题）", "Charge-Redistribution CDAC · V_ref = 1.60 V (Aligned with SAR Example)")}</span>
          </div>
          <h3>${meta.title ? trStr(meta.title) : titleDefault}</h3>
          <p class="anim-desc">${meta.description ? trStr(meta.description) : descDefault}</p>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">${t("经典场景：", "Presets:")}</span>
        <button type="button" class="anim-preset-btn active" data-preset="ex4">${t("例题 4-bit (1.0V→1010)", "4-bit Example (1.0V→1010)")}</button>
        <button type="button" class="anim-preset-btn" data-preset="clean6">${t("理想 6-bit 精细逼近", "Ideal 6-bit Search")}</button>
        <button type="button" class="anim-preset-btn" data-preset="droop">${t("MSB 基准塌陷丢码 (9%)", "MSB Ref Droop Missing Codes (9%)")}</button>
        <button type="button" class="anim-preset-btn" data-preset="offset">${t("比较器失调 (+25 mV)", "Comparator Offset (+25 mV)")}</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-warn-slot" data-warn></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("输入电压", "Input")} <i>V<sub>in</sub></i></span>
          <input type="range" min="0.02" max="1.56" step="0.01" value="${state.vinV}" data-in="vin">
          <span class="anim-ctrl-val" data-val="vin">${state.vinV.toFixed(2)} V</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("分辨率", "Resolution")} <i>N</i></span>
          <input type="range" min="3" max="6" step="1" value="${state.bits}" data-in="bits">
          <span class="anim-ctrl-val" data-val="bits">${state.bits} bit</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("MSB 基准塌陷", "MSB Droop")}</span>
          <input type="range" min="0" max="14" step="0.5" value="${state.msbDroopPct}" data-in="droop">
          <span class="anim-ctrl-val" data-val="droop">${state.msbDroopPct.toFixed(1)}%</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("比较器失调", "Comp Offset")}</span>
          <input type="range" min="-30" max="30" step="2" value="${state.compOffsetMv}" data-in="off">
          <span class="anim-ctrl-val" data-val="off">${state.compOffsetMv >= 0 ? "+" : ""}${state.compOffsetMv} mV</span>
        </label>
      </div>
      <div class="anim-footnote">${t(
        "注：无冗余纯二进制权重 CDAC 行为模型（V_ref = 1.60 V）；演示 MSB 试探期参考未建立残差为何无法被低位二进制电容补救。",
        "Note: Pure binary-weighted CDAC model without sub-radix redundancy (V_ref = 1.60 V), illustrating why an erroneous MSB trial causes irreversible missing codes."
      )}</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");
    const warnEl = host.querySelector("[data-warn]");

    function recompute() {
      state.model = sarCdacModel(state);
      const m = state.model;
      kpiEl.innerHTML = [
        [t("输出二进制码", "Output Code"), `${m.binaryStr} (${m.code})`, "ok"],
        [t("LSB 步长 Δ", "LSB Step Δ"), `${(m.lsbV * 1000).toFixed(1)} mV`, ""],
        [t("DAC 等效输出", "Final V_DAC"), `${m.vOutIdeal.toFixed(3)} V`, ""],
        [t("最差负 DNL", "Worst Min DNL"), `${m.minDnlLsb.toFixed(2)} LSB`, m.minDnlLsb <= -0.98 ? "bad" : (m.minDnlLsb < -0.4 ? "warn" : "ok")],
        [t("全量程丢码数", "Missing Codes"), m.missingCodeCount > 0 ? `${m.missingCodeCount}` : "0", m.missingCodeCount > 0 ? "bad" : "ok"],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");

      warnEl.innerHTML = m.missingCodeCount > 0
        ? `<div class="anim-warn-pill">${t(
            `⚠️ MSB 试探期基准塌陷 ${m.msbDroopPct.toFixed(1)}% 造成 DNL = −1.00 LSB，中点 0111…→1000… 附近出现 ${m.missingCodeCount} 个永久失码！需加亚二进制冗余位或加大片上 V_ref 去耦电容。`,
            `⚠️ ${m.msbDroopPct.toFixed(1)}% MSB reference droop causes DNL = −1.00 LSB and ${m.missingCodeCount} missing code(s) near mid-scale! Fix with sub-radix redundancy or local V_ref decap.`
          )}</div>`
        : "";
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const compact = cw < 620;
      const ch = compact ? 440 : 308;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const leftW = compact ? w : Math.round(w * 0.54);
      const rightX = compact ? 0 : leftW + 10;
      const rightW = compact ? w : w - rightX;

      const lPadL = 46, lPadR = 14, lTop = 30, lH = compact ? 166 : 236;
      const lPW = leftW - lPadL - lPadR;
      const toXc = step => lPadL + (step / (m.bits + 0.4)) * lPW;
      const toYv = v => lTop + lH - (Math.max(0, Math.min(m.vrefV, v)) / m.vrefV) * lH;

      drawBox(ctx, lPadL, lTop, lPW, lH, PAL.paper);
      niceText(ctx, t("逐拍二分试探电压 V_trial[k] vs 输入 V_in", "Cycle-by-Cycle Binary Search V_trial[k] vs V_in"), lPadL, lTop - 10, {
        font: "700 11.2px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      [0, 0.25, 0.5, 0.75, 1.0].forEach(frac => {
        const v = frac * m.vrefV;
        const yy = toYv(v);
        ctx.strokeStyle = frac === 0.5 ? PAL.axis : PAL.grid;
        ctx.lineWidth = 0.8;
        ctx.beginPath(); ctx.moveTo(lPadL, yy); ctx.lineTo(lPadL + lPW, yy); ctx.stroke();
        niceText(ctx, v.toFixed(2), lPadL - 5, yy + 3.5, { align: "right", font: "9.2px sans-serif" });
      });

      const yVin = toYv(m.vinV);
      ctx.save();
      ctx.strokeStyle = PAL.accent2; ctx.lineWidth = 1.6; ctx.setLineDash([5, 3]);
      ctx.beginPath(); ctx.moveTo(lPadL, yVin); ctx.lineTo(lPadL + lPW, yVin); ctx.stroke();
      ctx.restore();
      niceText(ctx, `V_in = ${m.vinV.toFixed(2)} V`, lPadL + 6, Math.max(lTop + 13, yVin - 5), {
        font: "700 9.8px sans-serif", color: PAL.accent2,
      });

      ctx.strokeStyle = PAL.accent; ctx.lineWidth = 2.2;
      ctx.beginPath();
      m.trials.forEach((tr, i) => {
        const x0 = toXc(i + 0.35);
        const x1 = toXc(i + 1.15);
        const y = toYv(tr.vTrial);
        if (i === 0) ctx.moveTo(x0, y); else ctx.lineTo(x0, y);
        ctx.lineTo(x1, y);
      });
      ctx.stroke();

      m.trials.forEach((tr, i) => {
        const xm = toXc(i + 0.75);
        const y = toYv(tr.vTrial);
        ctx.fillStyle = tr.keep ? PAL.ok : PAL.slate;
        ctx.beginPath(); ctx.arc(xm, y, 5.5, 0, Math.PI * 2); ctx.fill();
        niceText(ctx, `b${tr.bitPos}=${tr.keep}`, xm, y < lTop + 22 ? y + 16 : y - 9, {
          align: "center", font: "700 9.5px sans-serif", color: tr.keep ? PAL.ok : PAL.inkSoft,
        });
        niceText(ctx, `${i + 1}`, xm, lTop + lH + 13, { align: "center", font: "9.2px sans-serif" });
      });

      niceText(ctx, t("比较拍次 k (1 = MSB → N = LSB)", "Bit-Trial Cycle k (1 = MSB → N = LSB)"), lPadL + lPW / 2, lTop + lH + 28, {
        align: "center", font: "600 9.6px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.muted,
      });

      const rPadL = rightX + 42;
      const rTop = compact ? 242 : 30;
      const rH = compact ? 156 : 236;
      const rPW = rightW - 56;
      const toXr = v => rPadL + (v / m.vrefV) * rPW;
      const toYc = c => rTop + rH - (c / (m.nCodes - 1)) * rH;

      drawBox(ctx, rPadL, rTop, rPW, rH, PAL.paper);
      niceText(ctx, t("静态传输阶梯 D_out vs V_in（红带=失码区）", "Static Transfer Curve D_out vs V_in"), rPadL, rTop - 10, {
        font: "700 11.2px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      ctx.save();
      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 1.2; ctx.setLineDash([3, 3]);
      ctx.beginPath(); ctx.moveTo(rPadL, rTop + rH); ctx.lineTo(rPadL + rPW, rTop); ctx.stroke();
      ctx.restore();

      if (m.msbDroopPct > 0.5) {
        const vLo = 0.5 * m.vrefV * (1 - m.msbDroopPct / 100) - m.compOffsetMv * 1e-3;
        const vHi = 0.5 * m.vrefV - m.compOffsetMv * 1e-3;
        const xA = Math.max(rPadL, toXr(vLo));
        const xB = Math.min(rPadL + rPW, toXr(vHi));
        if (xB > xA + 1) {
          ctx.fillStyle = "rgba(185, 28, 28, 0.14)";
          ctx.fillRect(xA, rTop, xB - xA, rH);
        }
      }

      ctx.strokeStyle = PAL.accent; ctx.lineWidth = 2.0;
      ctx.beginPath();
      m.staircase.forEach((pt, i) => {
        const x = toXr(pt.v), y = toYc(pt.code);
        if (i === 0) ctx.moveTo(x, y);
        else {
          const prevY = toYc(m.staircase[i - 1].code);
          ctx.lineTo(x, prevY);
          ctx.lineTo(x, y);
        }
      });
      ctx.stroke();

      const cx = toXr(m.vinV), cy = toYc(m.code);
      ctx.fillStyle = PAL.accent2;
      ctx.beginPath(); ctx.arc(cx, cy, 4.8, 0, Math.PI * 2); ctx.fill();

      [0, Math.floor(m.nCodes / 2), m.nCodes - 1].forEach(c => {
        niceText(ctx, `${c}`, rPadL - 5, toYc(c) + 3.5, { align: "right", font: "9.2px sans-serif" });
      });
      [0, 0.8, 1.6].forEach(v => {
        niceText(ctx, `${v.toFixed(1)}`, toXr(v), rTop + rH + 13, { align: "center", font: "9.2px sans-serif" });
      });
      niceText(ctx, t("输入电压 V_in (V)", "Input Voltage V_in (V)"), rPadL + rPW / 2, rTop + rH + 28, {
        align: "center", font: "600 9.6px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.muted,
      });
    }

    function syncInputs() {
      host.querySelector('[data-in="vin"]').value = state.vinV;
      host.querySelector('[data-in="bits"]').value = state.bits;
      host.querySelector('[data-in="droop"]').value = state.msbDroopPct;
      host.querySelector('[data-in="off"]').value = state.compOffsetMv;
      host.querySelector('[data-val="vin"]').textContent = `${state.vinV.toFixed(2)} V`;
      host.querySelector('[data-val="bits"]').textContent = `${state.bits} bit`;
      host.querySelector('[data-val="droop"]').textContent = `${state.msbDroopPct.toFixed(1)}%`;
      host.querySelector('[data-val="off"]').textContent = `${state.compOffsetMv >= 0 ? "+" : ""}${state.compOffsetMv} mV`;
    }

    [["vin", "vinV"], ["bits", "bits"], ["droop", "msbDroopPct"], ["off", "compOffsetMv"]].forEach(([k, prop]) => {
      host.querySelector(`[data-in="${k}"]`).addEventListener("input", e => {
        state[prop] = Number(e.target.value);
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
        syncInputs(); recompute(); draw();
      });
    });

    const presets = {
      ex4: { vinV: 1.00, bits: 4, msbDroopPct: 0.0, compOffsetMv: 0 },
      clean6: { vinV: 1.07, bits: 6, msbDroopPct: 0.0, compOffsetMv: 0 },
      droop: { vinV: 0.76, bits: 6, msbDroopPct: 10.0, compOffsetMv: 0 },
      offset: { vinV: 1.00, bits: 4, msbDroopPct: 0.0, compOffsetMv: 25 },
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
    addResizeListener(draw);
  }

  function mountSmithMatch(host, meta) {
    const state = {
      rlOhm: 250,
      xlOhm: 0,
      shuntCapFf: 531,
      seriesIndNh: 6.63,
      indQ: 15,
      model: null,
    };

    const titleDefault = t(
      "50 Ω Smith Chart 阻抗轨迹与 L 型无源匹配带宽仿真",
      "50 Ω Smith Chart Impedance Trajectory & L-Match S11 Bandwidth"
    );
    const descDefault = t(
      "拖动负载 R_L、并联电容 C_p、串联电感 L_s 与片上电感 Q 值，实时观察等电导圆 + 等电阻圆两步归心轨迹及 −10 dB 匹配带宽与插损。",
      "Sweep load R_L, shunt C_p, series L_s, and inductor Q to trace constant-g + constant-r arcs onto the 50 Ω Smith Chart center and inspect S11 bandwidth."
    );

    host.innerHTML = `<div class="anim-card">
      <div class="anim-head">
        <div>
          <div class="anim-head-meta">
            <span class="anim-badge-live">${t("● 实时物理仿真", "● Live Physics Sim")}</span>
            <span class="anim-badge-sub">${t("f₀ = 2.40 GHz · Z₀ = 50 Ω · 低通并 C 串 L 网络（对齐 250→50 Ω 例题）", "f₀ = 2.40 GHz · Z₀ = 50 Ω · Shunt-C Series-L Network (250→50 Ω Example)")}</span>
          </div>
          <h3>${meta.title ? trStr(meta.title) : titleDefault}</h3>
          <p class="anim-desc">${meta.description ? trStr(meta.description) : descDefault}</p>
        </div>
        <div class="anim-actions">
          <button type="button" class="anim-preset-btn" data-automatch>${t("⚡ 一键匹配 50 Ω", "⚡ Auto-Match 50 Ω")}</button>
        </div>
      </div>
      <div class="anim-presets">
        <span class="anim-preset-lbl">${t("典型场景：", "Presets:")}</span>
        <button type="button" class="anim-preset-btn active" data-preset="ex250">${t("例题 250→50 Ω (Q_m=2)", "250→50 Ω Example (Q_m=2)")}</button>
        <button type="button" class="anim-preset-btn" data-preset="hiq">${t("高变阻比窄带 400→50 Ω", "High-Ratio Narrowband 400→50 Ω")}</button>
        <button type="button" class="anim-preset-btn" data-preset="lowq">${t("低 Q 片上电感损耗 (Q=5)", "Lossy On-Chip Inductor (Q=5)")}</button>
        <button type="button" class="anim-preset-btn" data-preset="mis">${t("失配高反射 (VSWR>3)", "Mismatched (VSWR>3)")}</button>
      </div>
      <div class="anim-kpis" data-kpis></div>
      <div class="anim-warn-slot" data-warn></div>
      <div class="anim-canvas-wrap" data-canvas-wrap>
        <canvas data-canvas></canvas>
      </div>
      <div class="anim-controls">
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("负载电阻", "Load")} <i>R<sub>L</sub></i></span>
          <input type="range" min="50" max="400" step="10" value="${state.rlOhm}" data-in="rl">
          <span class="anim-ctrl-val" data-val="rl">${state.rlOhm} Ω</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("并联电容", "Shunt")} <i>C<sub>p</sub></i></span>
          <input type="range" min="0" max="1500" step="10" value="${state.shuntCapFf}" data-in="cp">
          <span class="anim-ctrl-val" data-val="cp">${Math.round(state.shuntCapFf)} fF</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("串联电感", "Series")} <i>L<sub>s</sub></i></span>
          <input type="range" min="0" max="15.0" step="0.1" value="${state.seriesIndNh}" data-in="ls">
          <span class="anim-ctrl-val" data-val="ls">${state.seriesIndNh.toFixed(2)} nH</span>
        </label>
        <label class="anim-ctrl-row">
          <span class="anim-ctrl-name">${t("电感品质因数", "Inductor")} <i>Q<sub>ind</sub></i></span>
          <input type="range" min="4" max="40" step="1" value="${state.indQ}" data-in="q">
          <span class="anim-ctrl-val" data-val="q">${state.indQ}</span>
        </label>
      </div>
      <div class="anim-footnote">${t(
        "注：橙弧沿等电导圆（并联 C_p），蓝弧沿等电阻圆（串联 L_s + R_ind）；虚线内圆为 |S₁₁| = −10 dB（|Γ| = 0.316）工程合格门线。",
        "Note: Orange arc follows constant-conductance circle (shunt C_p); blue arc follows constant-resistance circle (series L_s + R_ind); inner dashed ring marks |S₁₁| = −10 dB."
      )}</div>
    </div>`;

    const wrap = host.querySelector("[data-canvas-wrap]");
    const canvas = host.querySelector("[data-canvas]");
    const kpiEl = host.querySelector("[data-kpis]");
    const warnEl = host.querySelector("[data-warn]");

    function recompute() {
      state.model = smithMatchModel(state);
      const m = state.model;
      const signJ = m.zinI >= 0 ? "+" : "−";
      kpiEl.innerHTML = [
        [t("输入阻抗 Z_in", "Input Z_in"), `${m.zinR.toFixed(1)}${signJ}j${Math.abs(m.zinI).toFixed(1)} Ω`, Math.abs(m.zinR - 50) <= 10 && Math.abs(m.zinI) <= 10 ? "ok" : ""],
        [t("回波损耗 |S₁₁|", "Return Loss |S₁₁|"), `${m.s11Db.toFixed(1)} dB`, m.s11Db <= -15 ? "ok" : (m.s11Db <= -10 ? "warn" : "bad")],
        ["VSWR", `${m.vswr.toFixed(2)} : 1`, m.vswr <= 1.5 ? "ok" : (m.vswr <= 2.0 ? "warn" : "bad")],
        [t("−10 dB 带宽", "−10 dB BW"), m.bw10dBMHz > 0 ? `${m.bw10dBMHz} MHz` : "0 MHz", m.bw10dBMHz >= 400 ? "ok" : "warn"],
        [t("总插入损耗 IL", "Insertion Loss"), `${m.ilDb.toFixed(2)} dB`, m.ilDb <= 0.8 ? "ok" : (m.ilDb <= 1.8 ? "warn" : "bad")],
      ].map(([k, v, cls]) => `<div class="anim-kpi ${cls}"><span>${k}</span><b>${v}</b></div>`).join("");

      warnEl.innerHTML = m.ilDb > 1.3 && m.s11Db <= -10
        ? `<div class="anim-warn-pill">${t(
            `⚠️ 虽然 |S₁₁| = ${m.s11Db.toFixed(1)} dB 已匹配，但变换品质因数 Q_m = ${m.qm.toFixed(1)} 撞上低 Q 电感（Q_ind = ${m.indQ}），仅电感欧姆发热就白白吞掉 ${m.ilDb.toFixed(2)} dB 功率（在 LNA 前端等同直接恶化 ${m.ilDb.toFixed(2)} dB 噪声系数）！`,
            `⚠️ Even though |S₁₁| = ${m.s11Db.toFixed(1)} dB looks matched, network Q_m = ${m.qm.toFixed(1)} with finite inductor Q_ind = ${m.indQ} burns ${m.ilDb.toFixed(2)} dB in ohmic insertion loss (adding +${m.ilDb.toFixed(2)} dB directly to LNA Noise Figure)!`
          )}</div>`
        : "";
    }

    function draw() {
      const m = state.model;
      const cw = containerWidth(wrap, 740);
      const compact = cw < 620;
      const ch = compact ? 500 : 324;
      const { ctx, w, h } = setupCanvas(canvas, cw, ch);
      ctx.clearRect(0, 0, w, h);

      const leftW = compact ? w : Math.round(w * 0.48);
      const rightX = compact ? 0 : leftW + 8;
      const rightW = compact ? w : w - rightX;

      const scTop = 28;
      const scSize = compact ? Math.min(230, w - 40) : Math.min(leftW - 24, 256);
      const R = scSize / 2;
      const cx = compact ? w / 2 : leftW / 2;
      const cy = scTop + R + 4;
      const gToX = gr => cx + gr * R;
      const gToY = gi => cy - gi * R;

      niceText(ctx, t("Smith Chart 复反射平面 (Z₀ = 50 Ω)", "Smith Chart Γ-Plane (Z₀ = 50 Ω)"), cx, scTop - 8, {
        align: "center", font: "700 11.2px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      ctx.fillStyle = PAL.paper;
      ctx.beginPath(); ctx.arc(cx, cy, R, 0, Math.PI * 2); ctx.fill();

      ctx.save();
      ctx.beginPath(); ctx.arc(cx, cy, R, 0, Math.PI * 2); ctx.clip();

      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 0.9;
      ctx.beginPath(); ctx.moveTo(cx - R, cy); ctx.lineTo(cx + R, cy); ctx.stroke();

      [0.2, 0.5, 1.0, 2.0, 5.0].forEach(r => {
        const cR = r / (r + 1);
        const rad = 1 / (r + 1);
        ctx.strokeStyle = r === 1.0 ? "rgba(11, 107, 203, 0.34)" : PAL.grid;
        ctx.lineWidth = r === 1.0 ? 1.15 : 0.85;
        ctx.beginPath(); ctx.arc(gToX(cR), cy, rad * R, 0, Math.PI * 2); ctx.stroke();
      });

      ctx.save();
      ctx.strokeStyle = "rgba(194, 65, 12, 0.30)"; ctx.lineWidth = 1.1; ctx.setLineDash([3, 3]);
      ctx.beginPath(); ctx.arc(gToX(-0.5), cy, 0.5 * R, 0, Math.PI * 2); ctx.stroke();
      ctx.restore();

      [0.5, -0.5, 1.0, -1.0, 2.0, -2.0].forEach(x => {
        ctx.strokeStyle = PAL.grid; ctx.lineWidth = 0.8;
        ctx.beginPath(); ctx.arc(gToX(1), gToY(1 / x), (1 / Math.abs(x)) * R, 0, Math.PI * 2); ctx.stroke();
      });

      ctx.save();
      ctx.strokeStyle = "rgba(21, 128, 61, 0.48)"; ctx.lineWidth = 1.1; ctx.setLineDash([4, 3]);
      ctx.beginPath(); ctx.arc(cx, cy, 0.3162 * R, 0, Math.PI * 2); ctx.stroke();
      ctx.restore();

      ctx.strokeStyle = PAL.accent2; ctx.lineWidth = 2.5;
      ctx.beginPath();
      m.arcShunt.forEach((pt, i) => {
        const px = gToX(pt.gr), py = gToY(pt.gi);
        if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
      });
      ctx.stroke();

      ctx.strokeStyle = PAL.accent; ctx.lineWidth = 2.5;
      ctx.beginPath();
      m.arcSeries.forEach((pt, i) => {
        const px = gToX(pt.gr), py = gToY(pt.gi);
        if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
      });
      ctx.stroke();
      ctx.restore();

      ctx.strokeStyle = PAL.axis; ctx.lineWidth = 1.3;
      ctx.beginPath(); ctx.arc(cx, cy, R, 0, Math.PI * 2); ctx.stroke();

      ctx.strokeStyle = PAL.ok; ctx.lineWidth = 1.4;
      ctx.beginPath(); ctx.arc(cx, cy, 4.5, 0, Math.PI * 2); ctx.stroke();

      const drawNode = (pt, col, lbl, dy) => {
        const px = gToX(pt.gr), py = gToY(pt.gi);
        ctx.fillStyle = col;
        ctx.beginPath(); ctx.arc(px, py, 4.4, 0, Math.PI * 2); ctx.fill();
        niceText(ctx, lbl, px, py + dy, { align: "center", font: "700 9.6px sans-serif", color: col });
      };
      drawNode(m.gammaLoad, PAL.accent2, "Z_L", -8);
      drawNode(m.gammaMid, "#7c3aed", "Z_mid", 14);
      drawNode(m.gammaIn, m.s11Db <= -10 ? PAL.ok : PAL.bad, "Z_in", -9);

      niceText(ctx, t("橙弧=并 C_p   蓝弧=串 L_s   绿虚圈=−10 dB", "Orange=Shunt C_p   Blue=Series L_s   Green=−10 dB"), cx, cy + R + 18, {
        align: "center", font: "600 9.4px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.muted,
      });

      const rPadL = rightX + 44;
      const rTop = compact ? cy + R + 42 : 28;
      const rH = compact ? 156 : 244;
      const rPW = rightW - 58;
      const toXf = f => rPadL + ((f - 1.0) / 2.8) * rPW;
      const toYs = db => rTop + ((0 - Math.max(-35, Math.min(0, db))) / 35) * rH;

      drawBox(ctx, rPadL, rTop, rPW, rH, PAL.paper);
      niceText(ctx, t("回波损耗频率响应 |S₁₁(f)| (dB)", "Return-Loss Response |S₁₁(f)| (dB)"), rPadL, rTop - 9, {
        font: "700 11.2px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.ink,
      });

      [0, -10, -20, -30].forEach(db => {
        const yy = toYs(db);
        ctx.strokeStyle = db === -10 ? "rgba(21, 128, 61, 0.45)" : PAL.grid;
        ctx.lineWidth = db === -10 ? 1.1 : 0.8;
        ctx.save();
        if (db === -10) ctx.setLineDash([4, 3]);
        ctx.beginPath(); ctx.moveTo(rPadL, yy); ctx.lineTo(rPadL + rPW, yy); ctx.stroke();
        ctx.restore();
        niceText(ctx, `${db}`, rPadL - 5, yy + 3.5, { align: "right", font: "9.2px sans-serif", color: db === -10 ? PAL.ok : PAL.muted });
      });

      const x24 = toXf(2.4);
      ctx.strokeStyle = PAL.grid; ctx.lineWidth = 1;
      ctx.beginPath(); ctx.moveTo(x24, rTop); ctx.lineTo(x24, rTop + rH); ctx.stroke();

      ctx.save();
      ctx.beginPath(); ctx.rect(rPadL, rTop, rPW, rH); ctx.clip();
      ctx.strokeStyle = PAL.accent; ctx.lineWidth = 2.3;
      ctx.beginPath();
      m.freqSweep.forEach((pt, i) => {
        const x = toXf(pt.fGhz), y = toYs(pt.s11Db);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
      ctx.restore();

      ctx.fillStyle = m.s11Db <= -10 ? PAL.ok : PAL.bad;
      ctx.beginPath(); ctx.arc(x24, toYs(m.s11Db), 4.2, 0, Math.PI * 2); ctx.fill();

      [1.0, 1.7, 2.4, 3.1, 3.8].forEach(f => {
        niceText(ctx, f.toFixed(1), toXf(f), rTop + rH + 13, { align: "center", font: "9.2px sans-serif", color: f === 2.4 ? PAL.accent : PAL.muted });
      });
      niceText(ctx, t("频率 f (GHz)", "Frequency f (GHz)"), rPadL + rPW / 2, rTop + rH + 28, {
        align: "center", font: "600 9.6px -apple-system, 'Noto Sans CJK SC', sans-serif", color: PAL.muted,
      });
    }

    function syncInputs() {
      host.querySelector('[data-in="rl"]').value = state.rlOhm;
      host.querySelector('[data-in="cp"]').value = Math.round(state.shuntCapFf);
      host.querySelector('[data-in="ls"]').value = state.seriesIndNh;
      host.querySelector('[data-in="q"]').value = state.indQ;
      host.querySelector('[data-val="rl"]').textContent = `${state.rlOhm} Ω`;
      host.querySelector('[data-val="cp"]').textContent = `${Math.round(state.shuntCapFf)} fF`;
      host.querySelector('[data-val="ls"]').textContent = `${state.seriesIndNh.toFixed(2)} nH`;
      host.querySelector('[data-val="q"]').textContent = `${state.indQ}`;
    }

    [["rl", "rlOhm"], ["cp", "shuntCapFf"], ["ls", "seriesIndNh"], ["q", "indQ"]].forEach(([k, prop]) => {
      host.querySelector(`[data-in="${k}"]`).addEventListener("input", e => {
        state[prop] = Number(e.target.value);
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
        syncInputs(); recompute(); draw();
      });
    });

    host.querySelector("[data-automatch]").addEventListener("click", () => {
      const m = smithMatchModel(state);
      if (m.canDownMatch) {
        state.shuntCapFf = Math.round(m.idealCapFf);
        state.seriesIndNh = Number(m.idealIndNh.toFixed(2));
        host.querySelectorAll("[data-preset]").forEach(b => b.classList.remove("active"));
        syncInputs(); recompute(); draw();
      }
    });

    const presets = {
      ex250: { rlOhm: 250, xlOhm: 0, shuntCapFf: 531, seriesIndNh: 6.63, indQ: 15 },
      hiq: { rlOhm: 400, xlOhm: 0, shuntCapFf: 439, seriesIndNh: 8.77, indQ: 15 },
      lowq: { rlOhm: 300, xlOhm: 0, shuntCapFf: 494, seriesIndNh: 7.41, indQ: 5 },
      mis: { rlOhm: 250, xlOhm: 0, shuntCapFf: 180, seriesIndNh: 3.20, indQ: 15 },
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
    let ok = false;
    if (animId === "miller-bode-step") { mountMillerBode(host, meta); ok = true; }
    else if (animId === "pll-lock") { mountPllLock(host, meta); ok = true; }
    else if (animId === "phase-noise-bw") { mountPhaseNoiseBw(host, meta); ok = true; }
    else if (animId === "sampling-quantization") { mountSamplingQuant(host, meta); ok = true; }
    else if (animId === "sar-cdac-search") { mountSarCdac(host, meta); ok = true; }
    else if (animId === "sigma-delta-shaping") { mountSigmaDelta(host, meta); ok = true; }
    else if (animId === "smith-l-match") { mountSmithMatch(host, meta); ok = true; }
    else if (animId === "rf-link-linearity") { mountRfCascade(host, meta); ok = true; }
    else if (animId === "serdes-eye-sta") { mountSerdesEye(host, meta); ok = true; }
    if (ok && isEn() && typeof MutationObserver !== "undefined") {
      localizeAnimDom(host);
      let busy = false;
      const mo = new MutationObserver(() => {
        if (busy) return;
        busy = true;
        localizeAnimDom(host);
        busy = false;
      });
      mo.observe(host, { childList: true, subtree: true, characterData: true });
      activeCleanups.push(() => mo.disconnect());
    }
    return ok;
  }

  window.SiliconAnimations = { mount, cleanup, list, physics };
})();
