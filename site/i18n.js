// SiliconPath bilingual ZH / EN i18n helper (persisted in localStorage, defaults to browser language)
(function () {
  "use strict";

  const STORAGE_KEY = "siliconpath-lang";

  function detectInitialLang() {
    try {
      const qs = new URLSearchParams(location.search || "");
      const qLang = qs.get("lang");
      if (qLang === "en" || qLang === "zh") {
        localStorage.setItem(STORAGE_KEY, qLang);
        return qLang;
      }
    } catch (e) {}
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved === "en" || saved === "zh") return saved;
    } catch (e) {}
    const navLang = (typeof navigator !== "undefined" && (navigator.language || (navigator.languages && navigator.languages[0]))) || "zh";
    return /^zh\b/i.test(navLang) ? "zh" : "en";
  }

  let currentLang = detectInitialLang();

  const DOMAIN_META = {
    analog: {
      vol_zh: "卷一",
      vol_en: "Vol I",
      name_zh: "模拟基础",
      name_en: "Analog Basics",
      label_zh: "卷一 模拟基础",
      label_en: "Vol I · Analog IC Basics",
      desc_zh: "MOS 器件、单级放大、差分对、Phase Margin、Bandgap 与 LDO",
      desc_en: "MOS physics, single-stage amps, diff pairs, Phase Margin, Bandgap & LDO",
    },
    pll: {
      vol_zh: "卷二",
      vol_en: "Vol II",
      name_zh: "锁相环 PLL",
      name_en: "PLL & Clocking",
      label_zh: "卷二 锁相环 PLL",
      label_en: "Vol II · PLL & Frequency Synthesis",
      desc_zh: "Phase Noise、Loop Dynamics、Fractional-N 与 ADPLL",
      desc_en: "Phase noise, loop dynamics, VCOs, Fractional-N & ADPLL",
    },
    adc: {
      vol_zh: "卷三",
      vol_en: "Vol III",
      name_zh: "数据转换器 ADC",
      name_en: "Data Converters",
      label_zh: "卷三 数据转换器",
      label_en: "Vol III · Data Converters (ADC / DAC)",
      desc_zh: "Sampling、SAR / Pipeline / Sigma-Delta、TI-ADC 与 Calibration",
      desc_en: "Sampling, SAR / Pipeline / Sigma-Delta, TI-ADC & calibration",
    },
    rf: {
      vol_zh: "卷四",
      vol_en: "Vol IV",
      name_zh: "RF 前端",
      name_en: "RF Front-Ends",
      label_zh: "卷四 射频前端",
      label_en: "Vol IV · RF Front-Ends",
      desc_zh: "Smith Chart、Noise Figure、LNA、Mixer、PA 与 Transceiver",
      desc_en: "Smith Chart, Noise Figure, LNA, Mixer, PA & Transceiver",
    },
    digital: {
      vol_zh: "卷五",
      vol_en: "Vol V",
      name_zh: "数字与系统",
      name_en: "Digital & Systems",
      label_zh: "卷五 数字与系统",
      label_en: "Vol V · Digital & Mixed-Signal Systems",
      desc_zh: "STA、CTS / CDC、PDN / IR Drop、SerDes 与 RTL-to-GDSII Sign-Off",
      desc_en: "STA, CTS / CDC, PDN / IR Drop, SerDes & RTL-to-GDSII Sign-Off",
    },
  };

  const VOL_KEY_TO_DOMAIN = { vol1: "analog", pll: "pll", vol3: "adc", vol4: "rf", vol5: "digital" };

  function getLang() {
    return currentLang;
  }

  function isEn() {
    return currentLang === "en";
  }

  function t(zh, en) {
    return currentLang === "en" ? en : zh;
  }

  function titleOf(item) {
    if (!item) return "";
    return currentLang === "en" ? (item.title_en || item.title_zh || item.id || "") : (item.title_zh || item.title_en || item.id || "");
  }

  function subTitleOf(item) {
    if (!item) return "";
    return currentLang === "en" ? (item.title_zh || "") : (item.title_en || "");
  }

  function domainInfo(key) {
    const k = VOL_KEY_TO_DOMAIN[key] || key;
    const m = DOMAIN_META[k];
    if (!m) return { vol: "", name: String(key || "").toUpperCase(), label: String(key || ""), desc: "" };
    return {
      vol: isEn() ? m.vol_en : m.vol_zh,
      name: isEn() ? m.name_en : m.name_zh,
      label: isEn() ? m.label_en : m.label_zh,
      desc: isEn() ? m.desc_en : m.desc_zh,
    };
  }

  function syncChrome() {
    if (typeof document === "undefined") return;
    document.documentElement.lang = isEn() ? "en" : "zh-CN";
    const sub = document.querySelector(".brand-sub");
    if (sub) sub.textContent = t("芯片设计互动教科书", "Interactive IC Design Textbook");
    const nav = document.querySelector(".navlinks");
    if (nav) nav.setAttribute("aria-label", t("主导航", "Primary navigation"));
    const navMap = {
      home: ["首页", "Home"],
      lesson: ["第一课", "Lesson 1"],
      graph: ["概念图谱", "Concept Graph"],
      animations: ["动画实验室", "Simulations"],
      "ai-lab": ["AI 演练", "AI Lab"],
      planner: ["学习路径", "Study Path"],
      books: ["五卷教材", "5 Volumes"],
    };
    document.querySelectorAll(".navlinks a[data-nav]").forEach(a => {
      const pair = navMap[a.getAttribute("data-nav")];
      if (pair) a.textContent = t(pair[0], pair[1]);
    });
    const fl = document.querySelector("[data-i18n='footer-license']");
    if (fl) fl.textContent = t("内容 CC BY-SA 4.0 · 代码 MIT", "Content CC BY-SA 4.0 · Code MIT");
    const fp = document.querySelector("[data-i18n='footer-privacy']");
    if (fp) fp.textContent = t("学习进度只保存在本机浏览器 · ", "Progress stays in your browser · ");
    const fb = document.querySelector("[data-i18n='footer-backup']");
    if (fb) fb.textContent = t("备份进度", "Backup");
    const btn = document.getElementById("lang-toggle");
    if (btn) {
      btn.textContent = isEn() ? "中文" : "EN";
      btn.setAttribute("aria-label", isEn() ? "切换到中文" : "Switch to English");
      btn.setAttribute("title", isEn() ? "切换到中文" : "Switch to English");
    }
    const sbtn = document.getElementById("global-search-btn");
    if (sbtn) {
      const lbl = sbtn.querySelector(".search-trigger-lbl");
      if (lbl) lbl.textContent = t("搜索", "Search");
      sbtn.setAttribute("aria-label", t("站内中英双查搜索（按 / 或 Ctrl+K 打开）", "Search concepts (press / or Ctrl+K)"));
      sbtn.setAttribute("title", t("站内搜索（/ 或 Ctrl+K）", "Search (/ or Ctrl+K)"));
    }
  }

  function setLang(lang) {
    const next = lang === "en" ? "en" : "zh";
    currentLang = next;
    try { localStorage.setItem(STORAGE_KEY, next); } catch (e) {}
    syncChrome();
    if (typeof window !== "undefined") {
      window.dispatchEvent(new CustomEvent("siliconpath:langchange", { detail: { lang: next } }));
    }
  }

  function toggleLang() {
    setLang(isEn() ? "zh" : "en");
  }

  function bindChrome() {
    syncChrome();
    const btn = document.getElementById("lang-toggle");
    if (btn && !btn.dataset.bound) {
      btn.dataset.bound = "1";
      btn.addEventListener("click", toggleLang);
    }
  }

  if (typeof document !== "undefined") {
    if (document.readyState === "loading") {
      document.addEventListener("DOMContentLoaded", bindChrome);
    } else {
      bindChrome();
    }
  }

  const api = { getLang, isEn, t, titleOf, subTitleOf, domainInfo, setLang, toggleLang, syncChrome, bindChrome, DOMAIN_META };
  if (typeof window !== "undefined") window.SiliconI18n = api;
  if (typeof module !== "undefined") module.exports = api;
})();
