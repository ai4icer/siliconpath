// SiliconPath SPA router, bilingual ZH/EN views, state store, dynamic manifesto home, and planner
(function () {
  const data = typeof SILICONPATH_DATA !== "undefined" ? SILICONPATH_DATA : null;
  const lessons = typeof SILICONPATH_LESSONS !== "undefined" ? SILICONPATH_LESSONS : null;
  const M = window.SiliconMath;
  const I = window.SiliconI18n || {
    isEn: () => false,
    t: (zh) => zh,
    titleOf: (x) => (x && (x.title_zh || x.title_en || x.id)) || "",
    subTitleOf: (x) => (x && x.title_en) || "",
    domainInfo: (k) => ({ vol: "", name: String(k || "").toUpperCase(), label: String(k || ""), desc: "" }),
    syncChrome: () => {},
  };
  const appEl = document.getElementById("app");

  const byId = {};
  data.nodes.forEach(n => { byId[n.id] = n; });
  data.micro.forEach(m => { byId[m.id] = m; });

  function loadJSON(key, fb) {
    try { return JSON.parse(localStorage.getItem(key) || "null") || fb; }
    catch (e) { return fb; }
  }
  function saveJSON(key, val) {
    try { localStorage.setItem(key, JSON.stringify(val)); } catch (e) {}
  }

  const stored = loadJSON("siliconpath-state-v2", null);
  const state = stored || {
    nodes: {},
    microMastered: loadJSON("siliconpath-known-micro", []),
    reviewQueue: loadJSON("siliconpath-review", {}),
    aiAuditPassed: [],
    readinessBlocker: "trust-ai",
  };
  if (!Array.isArray(state.aiAuditPassed)) state.aiAuditPassed = [];
  if (!state.readinessBlocker) state.readinessBlocker = "trust-ai";
  if (!stored) {
    const legacyKnown = loadJSON("siliconpath-known", []);
    legacyKnown.forEach(id => { state.nodes[id] = "mastered"; });
  }
  function persist() { saveJSON("siliconpath-state-v2", state); }

  const DOMAINS = [
    { key: "analog", volKey: "vol1", pdf: "book/siliconpath-vol1-analog.pdf", start: "analog.landscape" },
    { key: "pll", volKey: "pll", pdf: "book/siliconpath-pll-book.pdf", start: "pll.what-is-a-pll" },
    { key: "adc", volKey: "vol3", pdf: "book/siliconpath-vol3-adc.pdf", start: "adc.landscape" },
    { key: "rf", volKey: "vol4", pdf: "book/siliconpath-vol4-rf.pdf", start: "rf.landscape" },
    { key: "digital", volKey: "vol5", pdf: "book/siliconpath-vol5-digital.pdf", start: "digital.landscape" },
  ];

  const domainSeqCache = {};
  function getDomainSequence(domain) {
    if (domainSeqCache[domain]) return domainSeqCache[domain];
    const domNodes = data.nodes.filter(n => n.domain === domain);
    const domMap = {};
    domNodes.forEach(n => { domMap[n.id] = n; });
    const sortByBook = (a, b) =>
      ((a.book_anchor && a.book_anchor.page) || 999) - ((b.book_anchor && b.book_anchor.page) || 999)
      || (a.stage - b.stage)
      || a.id.localeCompare(b.id);

    const domCfg = DOMAINS.find(d => d.key === domain);
    const seq = [];
    const seen = new Set();
    const pushNode = id => {
      if (!id || seen.has(id) || !domMap[id]) return false;
      seen.add(id);
      seq.push(domMap[id]);
      return true;
    };

    if (domCfg && domCfg.start) pushNode(domCfg.start);
    const fullLessons = (lessons && lessons.fullLessons) || {};

    // Breadth-first follow same-domain next_ids so Lesson 1 -> Lesson 2 matches natural progression
    let cursor = 0;
    while (cursor < seq.length) {
      const cur = seq[cursor++];
      const fl = fullLessons[cur.id];
      const nextIds = (fl && fl.next_ids) || [];
      nextIds
        .filter(id => domMap[id] && !seen.has(id))
        .sort((a, b) => sortByBook(domMap[a], domMap[b]))
        .forEach(pushNode);
    }

    // Append any remaining domain nodes (e.g., stage-0 overview if start was stage-1) in book/stage order
    domNodes.slice().sort(sortByBook).forEach(n => pushNode(n.id));
    domainSeqCache[domain] = seq;
    return seq;
  }

  function getNextVolumeStart(domain) {
    const idx = DOMAINS.findIndex(d => d.key === domain);
    if (idx === -1 || idx + 1 >= DOMAINS.length) return null;
    return DOMAINS[idx + 1];
  }

  const ctx = {
    data, lessons, byId, DOMAINS,
    getDomainSequence,
    getNextVolumeStart,
    getNodeStatus(id) { return state.nodes[id] || "unseen"; },
    markNodeLearning(id) {
      if (!state.nodes[id]) { state.nodes[id] = "learning"; persist(); }
    },
    markNodeMastered(id) {
      state.nodes[id] = "mastered";
      state.reviewQueue[id] = window.nextReviewState(state.reviewQueue[id] || null, true, Date.now());
      persist();
    },
    isMicroMastered(id) { return state.microMastered.includes(id); },
    markMicroMastered(id) {
      if (!state.microMastered.includes(id)) state.microMastered.push(id);
      state.reviewQueue[id] = window.nextReviewState(state.reviewQueue[id] || null, true, Date.now());
      persist();
    },
    enqueueReview(id, remembered) {
      state.reviewQueue[id] = window.nextReviewState(state.reviewQueue[id] || null, remembered, Date.now());
      persist();
    },
    knownNodeIds() {
      return Object.keys(state.nodes).filter(id => state.nodes[id] === "mastered");
    },
    getAiAuditPassed() {
      return state.aiAuditPassed.slice();
    },
    markAiAuditPassed(id) {
      if (!state.aiAuditPassed.includes(id)) {
        state.aiAuditPassed.push(id);
        persist();
      }
    },
    getReadinessBlocker() {
      return state.readinessBlocker || "trust-ai";
    },
    setReadinessBlocker(bid) {
      state.readinessBlocker = bid;
      persist();
    },
    exportProgressData() {
      return {
        schema: "siliconpath-progress-v2",
        exportedAt: new Date().toISOString(),
        nodes: state.nodes,
        microMastered: state.microMastered,
        reviewQueue: state.reviewQueue,
        aiAuditPassed: state.aiAuditPassed,
        readinessBlocker: state.readinessBlocker,
      };
    },
    importProgressData(payload) {
      if (!payload || typeof payload !== "object" || typeof payload.nodes !== "object") {
        throw new Error("Invalid SiliconPath progress backup JSON");
      }
      Object.entries(payload.nodes || {}).forEach(([k, v]) => {
        if (byId[k] && (v === "learning" || v === "mastered" || v === "unseen")) {
          state.nodes[k] = v;
        }
      });
      if (Array.isArray(payload.microMastered)) {
        payload.microMastered.forEach(id => {
          if (byId[id] && !state.microMastered.includes(id)) state.microMastered.push(id);
        });
      }
      if (payload.reviewQueue && typeof payload.reviewQueue === "object") {
        Object.entries(payload.reviewQueue).forEach(([id, rq]) => {
          if (rq && Number.isFinite(rq.due) && Number.isInteger(rq.step)) {
            state.reviewQueue[id] = { step: rq.step, due: rq.due };
          }
        });
      }
      if (Array.isArray(payload.aiAuditPassed)) {
        payload.aiAuditPassed.forEach(id => {
          if (typeof id === "string" && !state.aiAuditPassed.includes(id)) state.aiAuditPassed.push(id);
        });
      }
      if (typeof payload.readinessBlocker === "string") {
        state.readinessBlocker = payload.readinessBlocker;
      }
      persist();
    },
  };

  const searchIndex = window.SiliconSearch ? window.SiliconSearch.initGlobal(data, lessons, ctx) : [];

  function parseHash() {
    const raw = (location.hash || "#home").slice(1);
    const [path, qs] = raw.split("?");
    const params = new URLSearchParams(qs || "");
    return { path: path || "home", params };
  }

  function updateNav(route) {
    document.querySelectorAll(".navlinks a").forEach(a => {
      const target = a.getAttribute("data-nav");
      const active = (route === "home" && target === "home")
        || (route === "graph" && target === "graph")
        || (route === "animations" && target === "animations")
        || (route === "ai-lab" && target === "ai-lab")
        || (route.startsWith("lesson") && target === "lesson")
        || (route === "planner" && target === "planner")
        || (route === "books" && target === "books");
      a.classList.toggle("active", active);
    });
  }

  // Dynamic hero: five-domain concept network on canvas (no external assets).
  function initHeroFx() {
    const canvas = appEl.querySelector("#hero-canvas");
    const counters = appEl.querySelectorAll("[data-count]");
    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    counters.forEach(el => {
      const target = parseInt(el.getAttribute("data-count"), 10) || 0;
      if (reduced || !target) { el.textContent = target; return; }
      const t0 = performance.now(), dur = 1300;
      const tick = now => {
        if (!el.isConnected) return;
        const k = Math.min(1, (now - t0) / dur);
        el.textContent = Math.round(target * (1 - Math.pow(1 - k, 3)));
        if (k < 1) requestAnimationFrame(tick);
      };
      requestAnimationFrame(tick);
    });
    if (!canvas) return;
    const ctx2d = canvas.getContext("2d");
    const en = I.isEn();
    const hubs = en
      ? [
          { label: "Analog", sub: "Vol I", color: "#d97706", x: 0.16, y: 0.30 },
          { label: "PLL", sub: "Vol II", color: "#3b5bdb", x: 0.38, y: 0.62 },
          { label: "ADC", sub: "Vol III", color: "#0d9488", x: 0.58, y: 0.28 },
          { label: "RF", sub: "Vol IV", color: "#db2777", x: 0.78, y: 0.60 },
          { label: "Digital", sub: "Vol V", color: "#7c3aed", x: 0.90, y: 0.30 },
        ]
      : [
          { label: "模拟", sub: "Analog", color: "#d97706", x: 0.16, y: 0.30 },
          { label: "PLL", sub: "锁相环", color: "#3b5bdb", x: 0.38, y: 0.62 },
          { label: "ADC", sub: "数据转换", color: "#0d9488", x: 0.58, y: 0.28 },
          { label: "RF", sub: "射频前端", color: "#db2777", x: 0.78, y: 0.60 },
          { label: "数字", sub: "Digital", color: "#7c3aed", x: 0.90, y: 0.30 },
        ];
    const sats = en
      ? ["MOS", "VCO", "SAR", "LNA", "STA", "LDO", "ADPLL", "ΣΔ", "PA", "SerDes", "Miller", "TDC", "S/H", "Smith", "CDC"]
      : ["MOS", "VCO", "SAR", "LNA", "STA", "LDO", "ADPLL", "ΣΔ", "PA", "SerDes", "反馈", "TDC", "采样", "匹配", "CDC"];
    const nodes = hubs.map((h, i) => ({ ...h, hub: true, phase: i * 1.3 }));
    sats.forEach((t, i) => {
      const h = hubs[i % 5], a = (i * 2.4) % (Math.PI * 2), r = 0.13 + (i % 3) * 0.035;
      nodes.push({
        label: t, color: h.color, hub: false, phase: i * 0.7,
        x: Math.min(0.96, Math.max(0.04, h.x + Math.cos(a) * r)),
        y: Math.min(0.92, Math.max(0.08, h.y + Math.sin(a) * r * 1.25)),
      });
    });
    const edges = [];
    sats.forEach((_, i) => edges.push([i % 5, 5 + i]));
    [[0, 1], [1, 2], [2, 3], [3, 4], [0, 2], [1, 3]].forEach(e => edges.push(e));
    let W = 0, H = 0;
    function resize() {
      const r = canvas.getBoundingClientRect(), dpr = Math.min(2, window.devicePixelRatio || 1);
      W = r.width; H = r.height;
      canvas.width = Math.round(W * dpr); canvas.height = Math.round(H * dpr);
      ctx2d.setTransform(dpr, 0, 0, dpr, 0, 0);
    }
    resize();
    const pos = (n, t) => [n.x * W + Math.sin(t / 1600 + n.phase) * 4, n.y * H + Math.cos(t / 1900 + n.phase) * 4];
    function draw(t) {
      ctx2d.clearRect(0, 0, W, H);
      const litHub = Math.floor(t / 1400) % 5;
      edges.forEach(([a, b], i) => {
        const [x1, y1] = pos(nodes[a], t), [x2, y2] = pos(nodes[b], t);
        ctx2d.strokeStyle = "rgba(148,163,184,0.35)"; ctx2d.lineWidth = 1.2;
        ctx2d.beginPath(); ctx2d.moveTo(x1, y1); ctx2d.lineTo(x2, y2); ctx2d.stroke();
        if (!reduced) {
          const k = ((t / 2600) + i * 0.17) % 1;
          ctx2d.fillStyle = nodes[a].color;
          ctx2d.beginPath(); ctx2d.arc(x1 + (x2 - x1) * k, y1 + (y2 - y1) * k, 2.2, 0, 7); ctx2d.fill();
        }
      });
      nodes.forEach((n, i) => {
        const [x, y] = pos(n, t), lit = n.hub && i === litHub;
        if (n.hub) {
          ctx2d.fillStyle = lit ? n.color : "#ffffff";
          ctx2d.strokeStyle = n.color; ctx2d.lineWidth = 2;
          ctx2d.beginPath(); ctx2d.arc(x, y, lit ? 27 : 24, 0, 7); ctx2d.fill(); ctx2d.stroke();
          ctx2d.fillStyle = lit ? "#ffffff" : n.color;
          ctx2d.font = `800 ${en && n.label.length > 4 ? 11 : 13}px system-ui, sans-serif`; ctx2d.textAlign = "center";
          ctx2d.fillText(n.label, x, y + 1);
          ctx2d.font = "600 9px system-ui, sans-serif";
          ctx2d.fillStyle = lit ? "rgba(255,255,255,0.85)" : "#94a3b8";
          ctx2d.fillText(n.sub, x, y + 13);
        } else {
          ctx2d.fillStyle = "#ffffff"; ctx2d.strokeStyle = n.color; ctx2d.lineWidth = 1.3;
          ctx2d.beginPath(); ctx2d.arc(x, y, 3.4, 0, 7); ctx2d.fill(); ctx2d.stroke();
          ctx2d.fillStyle = "#64748b"; ctx2d.font = "600 9.5px system-ui, sans-serif"; ctx2d.textAlign = "center";
          ctx2d.fillText(n.label, x, y - 8);
        }
      });
    }
    if (reduced) { draw(0); return; }
    const frame = t => {
      if (!canvas.isConnected) return;
      if (canvas.getBoundingClientRect().width !== W) resize();
      draw(t);
      requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
  }

  function renderHome() {
    const lessonQuiz = Object.values(lessons.fullLessons).reduce((sum, l) => sum + ((l.quiz || []).length), 0);
    const microQuiz = Object.values(lessons.zhMicro).filter(m => m.quiz).length;
    const animCount = window.SiliconAnimations ? window.SiliconAnimations.list().length : 0;
    const edgeCount = data.nodes.reduce((sum, n) => sum + (n.prereqs || []).length, 0);
    const stats = data.meta_stats || {};
    const volsMeta = (lessons.anchors && lessons.anchors.volumes) || stats.volumes || {};
    const totalPdfPages = stats.total_pdf_pages || 0;
    const totalNodes = data.nodes.length + data.micro.length;
    const totalQuizzes = lessonQuiz + microQuiz;
    const volPagesOf = vk => (volsMeta[vk] && volsMeta[vk].pages) || (vk === "pll" ? stats.pll_pdf_pages : stats[`${vk}_pdf_pages`]) || 0;
    const icon = {
      start: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 3l14 9-14 9V3z"/></svg>',
      map: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="5" cy="6" r="2.5"/><circle cx="19" cy="6" r="2.5"/><circle cx="12" cy="18" r="2.5"/><path d="M7 7.5l3.5 8.5M17 7.5l-3.5 8.5M7.5 6h9"/></svg>',
      search: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>',
    };
    const suggestTerms = I.isEn()
      ? ["Miller", "Smith Chart", "Phase Noise", "SAR", "gm/Id"]
      : ["米勒", "Smith Chart", "相位噪声", "SAR", "眼图"];

    appEl.innerHTML = `
      <section class="home-hero">
        <div>
          <div class="eyebrow"><i>${I.t("开源", "Open Source")}</i> ${I.t("AI 时代的芯片设计学习路径", "Chip Design Learning Path for the AI Era")}</div>
          ${I.isEn()
            ? `<h1>Everyone can design <span class="hl">chips</span><br>with <span class="hl">AI</span></h1>
               <p class="hero-en" lang="zh-CN">人人都能利用 AI 设计芯片</p>`
            : `<h1>人人都能利用 <span class="hl">AI</span><br>设计<span class="hl">芯片</span></h1>
               <p class="hero-en" lang="en">Everyone can design chips with AI.</p>`}
          <p class="hero-lead">${I.t(
            "SiliconPath 为 AI 时代而生——从高中生到跨界工程师，借助 AI 学会芯片设计。不是压缩四年课程，而是重构路径本身：概念图谱导航、按需微切片、动画与例题、即时判分验证掌握。",
            "Built for the AI era — from high schoolers to cross-disciplinary engineers. Instead of cramming four years of prerequisites, SiliconPath rebuilds the path: concept-graph navigation, just-in-time micro-slices, interactive simulations, worked examples, and auto-graded mastery checks."
          )}</p>
          <div class="hero-actions">
            <a class="btn btn-primary btn-lg" href="#lesson/pll.what-is-a-pll">${I.t("从第一课开始 →", "Start Lesson 1 →")}</a>
            <a class="btn btn-ghost btn-lg" href="#graph?domain=all">${I.t("浏览知识图谱", "Explore Concept Graph")}</a>
            <a class="btn btn-ghost btn-lg" href="#ai-lab">${I.t("AI 芯片审校演练", "Design with AI Lab")}</a>
          </div>
          <div class="hero-stats">
            <div class="stat"><b data-count="${totalNodes}">0</b><span>${I.t("概念节点", "Nodes")}</span></div>
            <div class="stat"><b data-count="${data.nodes.length}">0</b><span>${I.t("节互动课", "Lessons")}</span></div>
            <div class="stat"><b data-count="${totalQuizzes}">0</b><span>${I.t("道判分题", "Quizzes")}</span></div>
            <div class="stat"><b data-count="${totalPdfPages}">0</b><span>${I.t("页五卷教材", "PDF Pages")}</span></div>
            <div class="stat"><b data-count="${animCount}">0</b><span>${I.t("个仿真动画", "Simulations")}</span></div>
          </div>
        </div>
        <a class="hero-art" href="#graph?domain=all" aria-label="${I.t("打开五领域知识图谱", "Open five-domain concept graph")}">
          <canvas id="hero-canvas" role="img" aria-label="${I.t("五领域概念图谱动态示意：模拟、PLL、ADC、RF、数字节点依次点亮", "Animated five-domain concept network: Analog, PLL, ADC, RF, and Digital")}"></canvas>
          <div class="hero-art-cap"><span>${I.t(`${totalNodes} 个节点 · ${edgeCount} 条先修关系 · 五领域`, `${totalNodes} nodes · ${edgeCount} prereq edges · 5 domains`)}</span><span style="color:var(--brand);font-weight:600">${I.t("打开全景 →", "Full Map →")}</span></div>
        </a>
      </section>

      <section class="entries-grid">
        <div class="entry-card primary">
          <div class="entry-head"><div class="entry-icon">${icon.start}</div><div><div class="entry-num">${I.t("零基础", "Beginner")}</div><h2>${I.t("从头学起", "Start from Scratch")}</h2></div></div>
          <p>${I.t("直接进入第一课《PLL 到底在做什么》。遇到没学过的数学或电路概念，点一下就在侧栏补上，学完接着读。", "Jump straight into Lesson 1: What a PLL Does. Unfamiliar math or circuit prerequisite? Open a 3–8 min micro-slice in the drawer without losing your place.")}</p>
          <div class="entry-foot"><a class="btn btn-accent" href="#lesson/pll.what-is-a-pll">${I.t("开始第一课", "Start Lesson 1")}</a></div>
        </div>
        <div class="entry-card">
          <div class="entry-head"><div class="entry-icon">${icon.map}</div><div><div class="entry-num">${I.t("有目标", "Goal-Driven")}</div><h2>${I.t("按领域进入", "Pick a Domain")}</h2></div></div>
          <p>${I.t("每个领域是一张可缩放的图谱，节点颜色告诉你哪些已经掌握、哪些学到一半。", "Each domain is a zoomable DAG map — node colors show what you have mastered and what is in progress.")}</p>
          <div class="domain-pills entry-foot">
            ${DOMAINS.map(d => {
              const info = I.domainInfo(d.key);
              return `<a class="domain-pill" data-d="${d.key}" href="#graph?domain=${d.key}">${M.esc(info.name)} <small>${data.nodes.filter(n => n.domain === d.key).length}</small></a>`;
            }).join("")}
          </div>
        </div>
        <div class="entry-card">
          <div class="entry-head"><div class="entry-icon">${icon.search}</div><div><div class="entry-num">${I.t("查资料", "Lookup")}</div><h2>${I.t("搜一个知识点", "Look Up a Concept")}</h2></div></div>
          <p>${I.t("中英双查节点标题、术语与别名（如 Miller / 米勒、Smith Chart），支持键盘 ↑↓ 选择直达课页。", "Instant bilingual lookup by title, alias, or symbol (e.g., Miller, Smith Chart, gm/Id) — keyboard ↑↓ & Enter to jump straight to the lesson.")}</p>
          <div class="search-wrap entry-foot">
            <input type="search" class="search-input" id="home-search" placeholder="${I.t("搜 Miller / 米勒、Smith Chart、TDC、眼图…", "Try Miller, Smith Chart, Phase Noise, TDC…")}" autocomplete="off">
            <div class="search-results" id="home-search-results"></div>
          </div>
          <div class="search-suggest">${suggestTerms.map(t => `<button type="button" data-suggest="${M.esc(t)}">${M.esc(t)}</button>`).join("")}</div>
        </div>
      </section>

      <section class="home-section">
        <div class="section-head">
          <div><h2>${I.t("五卷内容", "Five Volumes")}</h2><p>${I.t("每卷从入门一路讲到前沿架构，卷与卷之间用先修关系连起来。", "Each volume walks from fundamentals to frontier architectures, connected across domains by prerequisite edges.")}</p></div>
          <a class="btn btn-ghost btn-sm" href="#planner">${I.t("规划我的学习路径 →", "Build My Study Path →")}</a>
        </div>
        <div class="domain-grid">
          ${DOMAINS.map(d => {
            const info = I.domainInfo(d.key);
            const nodes = data.nodes.filter(n => n.domain === d.key);
            const done = nodes.filter(n => ctx.getNodeStatus(n.id) === "mastered").length;
            const pct = nodes.length ? Math.round((done / nodes.length) * 100) : 0;
            const vPages = volPagesOf(d.volKey);
            const vPdf = (volsMeta[d.volKey] && volsMeta[d.volKey].pdf) || d.pdf;
            return `<div class="domain-card" data-d="${d.key}">
              <div class="dc-vol">${info.vol}${vPages ? (I.isEn() ? ` · PDF ${vPages} pp` : ` · PDF ${vPages} 页`) : ""}</div>
              <h3>${M.esc(info.name)}</h3>
              <p>${M.esc(info.desc)}</p>
              <div class="dc-meta"><span>${I.t(`${nodes.length} 节课`, `${nodes.length} lessons`)}</span><span>${I.t(`已掌握 ${done}`, `Mastered ${done}`)}</span></div>
              <div class="progress"><i style="width:${pct}%"></i></div>
              <div class="dc-links">
                <a href="#lesson/${d.start}">${I.t("第一课", "Lesson 1")}</a>
                <a href="#graph?domain=${d.key}">${I.t("图谱", "Graph")}</a>
                ${vPages ? `<a href="${M.esc(vPdf)}" target="_blank" rel="noopener">${I.t("教材 ↗", "PDF ↗")}</a>` : ""}
              </div>
            </div>`;
          }).join("")}
        </div>
      </section>

      <section class="home-section">
        <div class="section-head"><div><h2>${I.t("怎么学", "How It Works")}</h2><p>${I.t("每一课按单页节奏推进，掌握程度用判分结果验证。", "One focused page per step; mastery is verified by auto-graded checks, never self-reporting.")}</p></div></div>
        <div class="how-grid">
          <div class="how-step"><div class="n">1</div><h3>${I.t("单页聚焦，不堆满屏", "One Idea per Page")}</h3><p>${I.t("问题开场 → 物理直觉 → 慢镜头推导 → 交互仿真 → 算例与测试，支持分页精读与全文连读。", "Problem hook → intuition → step-by-step derivation → live physics simulation → worked example & quiz, in Paged or Full Scroll mode.")}</p></div>
          <div class="how-step"><div class="n">2</div><h3>${I.t("缺什么当场补什么", "Just-in-Time Prerequisites")}</h3><p>${I.t(`${data.micro.length} 个 3–8 分钟的前置微切片按需从侧栏滑出，不必先啃完整门高数或模电。`, `${data.micro.length} bite-sized 3–8 min prerequisite micro-slices slide open in-place — no semester-long detours.`)}</p></div>
          <div class="how-step"><div class="n">3</div><h3>${I.t("判分过关，按时复习", "Verified Mastery & Review")}</h3><p>${I.t("答对过关题，图谱节点才变绿；之后按 1 / 3 / 7 / 21 天自动安排复习，每次换一道题。", "Pass the checkpoint quiz to turn the graph node green; spaced review automatically schedules 1 / 3 / 7 / 21-day checks with rotating questions.")}</p></div>
        </div>
      </section>`;

    initHeroFx();
    const input = appEl.querySelector("#home-search");
    const box = appEl.querySelector("#home-search-results");
    const widget = window.SiliconSearch
      ? window.SiliconSearch.attachWidget(input, box, { index: searchIndex, ctx, limit: 12 })
      : null;

    appEl.querySelectorAll("[data-suggest]").forEach(btn => {
      btn.addEventListener("click", () => {
        input.value = btn.getAttribute("data-suggest");
        if (widget) widget.renderQuery(input.value);
        else input.dispatchEvent(new Event("input"));
        input.focus();
      });
    });
    document.addEventListener("click", ev => {
      const wrap = appEl.querySelector(".search-wrap");
      const res = appEl.querySelector("#home-search-results");
      if (wrap && res && !wrap.contains(ev.target) && !ev.target.hasAttribute("data-suggest")) {
        if (widget) widget.closeBox();
        else res.classList.remove("open");
      }
    });
  }

  function renderGraph(params) {
    const domain = params.get("domain") || "pll";
    const masteredCount = data.nodes.filter(n => (domain === "all" || n.domain === domain) && ctx.getNodeStatus(n.id) === "mastered").length;
    const totalCount = data.nodes.filter(n => domain === "all" || n.domain === domain).length;

    const tabs = [["all", I.t("全部领域", "All Domains")]].concat(DOMAINS.map(d => [d.key, I.domainInfo(d.key).name]));
    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>${I.t("知识图谱", "Concept Graph")}</h1>
          <p>${I.t("每个方块是一节课，箭头表示“先学 → 后学”。拖动平移，滚轮或双指缩放，点击方块进入课程。", "Each card is a lesson; arrows show prerequisite flow. Drag to pan, scroll or pinch to zoom, click any node to open.")}</p>
        </div>
        <span class="badge badge-ok" style="font-size:13px;padding:5px 12px">${I.t(`已掌握 ${masteredCount} / ${totalCount}`, `Mastered ${masteredCount} / ${totalCount}`)}</span>
      </div>
      <div class="graph-toolbar">
        <div class="filter-group">
          ${tabs.map(([k, lbl]) => {
            const cnt = k === "all" ? data.nodes.length : data.nodes.filter(n => n.domain === k).length;
            return `<button class="tab-btn ${domain === k ? "active" : ""}" data-dom="${k}" ${k !== "all" ? `data-d="${k}"` : ""}>${M.esc(lbl)} <span style="opacity:.6">${cnt}</span></button>`;
          }).join("")}
        </div>
        <div class="zoom-group">
          <button class="zoom-btn" id="g-out" aria-label="${I.t("缩小", "Zoom out")}">−</button>
          <span class="zoom-pct" id="g-pct">100%</span>
          <button class="zoom-btn" id="g-in" aria-label="${I.t("放大", "Zoom in")}">+</button>
          <button class="zoom-btn" id="g-reset">${I.t("适应", "Fit")}</button>
        </div>
      </div>
      <div class="graph-shell" id="graph-shell"></div>
      <div class="graph-legend">
        <span class="legend-item"><span class="dot"></span>${I.t("未学", "Unseen")}</span>
        <span class="legend-item"><span class="dot learning"></span>${I.t("学习中", "Learning")}</span>
        <span class="legend-item"><span class="dot mastered"></span>${I.t("已掌握（判分通过）", "Mastered (Quiz Passed)")}</span>
        <span class="legend-hint">${I.t("实线：必修前置 · 虚线：建议前置", "Solid: Hard prereq · Dashed: Soft prereq")}</span>
      </div>`;

    appEl.querySelectorAll("[data-dom]").forEach(btn => {
      btn.addEventListener("click", () => {
        location.hash = "#graph?domain=" + btn.getAttribute("data-dom");
      });
    });

    const api = window.SiliconGraph.mount(document.getElementById("graph-shell"), {
      data,
      domain,
      lang: I.isEn() ? "en" : "zh",
      getStatus: ctx.getNodeStatus,
      onSelect: id => { location.hash = "#lesson/" + id; },
      onZoomChange: pct => {
        const el = document.getElementById("g-pct");
        if (el) el.textContent = pct + "%";
      },
    });
    document.getElementById("g-in").addEventListener("click", api.zoomIn);
    document.getElementById("g-out").addEventListener("click", api.zoomOut);
    document.getElementById("g-reset").addEventListener("click", api.reset);
    const hint = document.createElement("div");
    hint.className = "graph-hint";
    hint.textContent = window.matchMedia("(pointer: coarse)").matches
      ? I.t("单指拖动 · 双指缩放", "Drag to pan · Pinch to zoom")
      : I.t("拖动平移 · 滚轮缩放", "Drag to pan · Scroll to zoom");
    document.getElementById("graph-shell").appendChild(hint);
  }

  function renderPlanner() {
    const sorted = data.nodes.slice().sort((a, b) => a.stage - b.stage || a.id.localeCompare(b.id));
    const capstones = [
      { id: "analog.layout-matching-pvt", label: I.t("卷一 · 模拟版图与 PVT 签核", "Vol I · Analog Layout & PVT Sign-Off") },
      { id: "pll.frontier-clocking", label: I.t("卷二 · 前沿锁相与时钟架构", "Vol II · Frontier Clocking & PLL") },
      { id: "adc.frontier-converters", label: I.t("卷三 · 前沿数据转换器", "Vol III · Frontier Data Converters") },
      { id: "rf.frontier-mmwave", label: I.t("卷四 · 毫米波相控阵射频", "Vol IV · mmWave Phased Arrays") },
      { id: "digital.ams-soc-verification", label: I.t("卷五 · 数模混合全芯片签核", "Vol V · AMS SoC Sign-Off") },
    ];
    const domMeta = [["all", I.t("全部", "All")]].concat(DOMAINS.map(d => [d.key, I.domainInfo(d.key).name]));
    const domLabel = { analog: "ANALOG", pll: "PLL", adc: "ADC", rf: "RF", digital: "DIGITAL" };
    const knownSet = new Set(ctx.knownNodeIds());

    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>${I.t("学习路径", "Study Path Compiler")}</h1>
          <p>${I.t("选一个想达到的终点，自动排出要学的课和前置微切片。诊断与复习都用真题判分，不靠自我评估。", "Pick a target node to compile your minimal prerequisite path and micro-slices. Placement and spaced review are always auto-graded.")}</p>
        </div>
      </div>
      <div class="panel">
        <div style="font-weight:700;font-size:14px;margin-bottom:10px">${I.t("选择终点", "Pick a Goal")}</div>
        <div class="filter-group" id="pl-capstones" style="flex-wrap:wrap;margin-bottom:12px">
          ${capstones.map(c => `<button type="button" class="tab-btn ${c.id === "digital.ams-soc-verification" ? "active" : ""}" data-cap="${M.esc(c.id)}">${M.esc(c.label)}</button>`).join("")}
        </div>
        <label for="pl-target" style="display:block;font-size:13px;color:var(--muted);margin-bottom:6px">${I.t("或者任选一节课作为终点", "Or choose any single concept node")}</label>
        <select id="pl-target">${sorted.map(n =>
          `<option value="${M.esc(n.id)}">[${n.domain.toUpperCase()} · Stage ${n.stage}] ${M.esc(I.titleOf(n))}</option>`
        ).join("")}</select>
      </div>
      <details class="panel">
        <summary>${I.t("我已经会的课（勾选后从路径中跳过）", "Nodes I already know (check to prune from path)")}</summary>
        <div style="display:flex;justify-content:flex-end;align-items:center;gap:8px;flex-wrap:wrap">
          <div class="filter-group" id="pl-dom-filter" style="flex-wrap:wrap">
            ${domMeta.map(([k, lbl]) => {
              const cnt = k === "all" ? sorted.length : sorted.filter(n => n.domain === k).length;
              return `<button type="button" class="tab-btn ${k === "all" ? "active" : ""}" data-fdom="${k}" style="padding:3px 9px;font-size:12px">${M.esc(lbl)} (${cnt})</button>`;
            }).join("")}
          </div>
        </div>
        <div class="known-grid" id="pl-known">
          ${sorted.map(n => `<label data-ndom="${M.esc(n.domain)}"><input type="checkbox" value="${M.esc(n.id)}" ${knownSet.has(n.id) ? "checked" : ""}><span>${M.esc(I.titleOf(n))} <span class="muted" style="font-size:11px">${n.domain.toUpperCase()}</span></span></label>`).join("")}
        </div>
      </details>
      <div class="planner-grid">
      <div class="panel" id="pl-output"></div>
      <div>
      <div class="panel">
        <h2>${I.t("诊断跳级", "Diagnostic Placement")}</h2>
        <p class="muted" style="margin-top:0;font-size:14px">${I.t("抽测本路径的前置微切片：答对就永久跳过，答错自动加入复习。", "Quiz prerequisite micro-slices on your path: pass to skip permanently, miss to enqueue for spaced review.")}</p>
        <div id="pl-diag"></div>
      </div>
      <div class="panel">
        <h2>${I.t("间隔复习", "Spaced Review")}</h2>
        <p class="muted" style="margin-top:0;font-size:14px">${I.t("按 1 / 3 / 7 / 21 天安排，每轮换一道题；答对拉长间隔，答错明天再来。", "Scheduled on 1 / 3 / 7 / 21-day intervals with rotating questions.")}</p>
        <div id="pl-review"></div>
      </div>
      <div class="panel">
        <h2>${I.t("进度备份与跨设备迁移", "Progress Backup & Device Sync")}</h2>
        <p class="muted" style="margin-top:0;font-size:14px">${I.t("无需注册账号，一键导出本地学习记录与复习队列（JSON），在手机桌面 PWA 或另一台电脑导入即可无缝续学。", "No account required — export your mastery & spaced-review state as JSON to back up or continue on your mobile PWA.")}</p>
        <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center">
          <button type="button" class="btn btn-ghost btn-sm" id="pl-export-btn">${I.t("导出进度 JSON", "Export Progress JSON")}</button>
          <button type="button" class="btn btn-ghost btn-sm" id="pl-import-btn">${I.t("导入备份 JSON", "Import Backup JSON")}</button>
          <input type="file" id="pl-import-file" accept="application/json,.json" hidden>
        </div>
        <div class="quiz-fb" id="pl-backup-fb"></div>
      </div>
      </div>
      </div>`;

    const sel = document.getElementById("pl-target");
    sel.value = "digital.ams-soc-verification";
    const outEl = document.getElementById("pl-output");

    function syncCapButtons() {
      appEl.querySelectorAll("[data-cap]").forEach(b => {
        b.classList.toggle("active", b.getAttribute("data-cap") === sel.value);
      });
    }

    appEl.querySelectorAll("[data-cap]").forEach(btn => {
      btn.addEventListener("click", () => {
        sel.value = btn.getAttribute("data-cap");
        syncCapButtons();
        renderPath();
      });
    });

    appEl.querySelectorAll("[data-fdom]").forEach(btn => {
      btn.addEventListener("click", () => {
        const dom = btn.getAttribute("data-fdom");
        appEl.querySelectorAll("[data-fdom]").forEach(b => b.classList.toggle("active", b === btn));
        appEl.querySelectorAll("#pl-known label").forEach(lbl => {
          lbl.style.display = (dom === "all" || lbl.getAttribute("data-ndom") === dom) ? "" : "none";
        });
      });
    });

    function buildQuizInputHtml(q, prefix) {
      if (q.type === "mcq") {
        return `<div class="quiz-opts">` + q.options.map((opt, idx) =>
          `<label class="quiz-opt"><input type="radio" name="${prefix}-q" value="${idx}"><span>${M.format(opt)}</span></label>`
        ).join("") + `</div>`;
      }
      return `<div class="quiz-num-row">
        <input type="number" step="any" class="quiz-num-input" id="${prefix}-num-in" placeholder="${I.t("输入数值", "Enter value")}">
        <span class="muted">${M.esc(q.unit || "")}</span>
      </div>`;
    }

    function gradeQuizInput(box, q, prefix) {
      if (q.type === "mcq") {
        const picked = box.querySelector(`input[name="${prefix}-q"]:checked`);
        if (!picked) return { answered: false, ok: false };
        return { answered: true, ok: Number(picked.value) === q.answer };
      }
      const val = parseFloat(box.querySelector(`#${prefix}-num-in`).value);
      if (!Number.isFinite(val)) return { answered: false, ok: false };
      return { answered: true, ok: Math.abs(val - q.answer) <= (q.tolerance || 0.5) };
    }

    function renderPath() {
      const known = Array.from(appEl.querySelectorAll("#pl-known input:checked")).map(cb => cb.value);
      const res = window.compilePath(data, sel.value, known);
      const microLeft = res.micro.filter(m => !ctx.isMicroMastered(m.id));
      const mins = microLeft.reduce((s, m) => s + m.minutes, 0);
      const spanDomains = Array.from(new Set(res.path.map(n => byId[n.id].domain.toUpperCase())));
      outEl.innerHTML = `<p style="font-size:16px;margin:0 0 8px">${I.t(
        `学习路径：<b>${res.path.length}</b> 个概念节点（跨领域：<b>${spanDomains.join(" / ")}</b>${res.skipped.length ? `，跳过 <b>${res.skipped.length}</b> 个已会` : ""}）+ <b>${microLeft.length}</b> 个待补微切片 ≈ <b>${mins} min</b>`,
        `Compiled Path: <b>${res.path.length}</b> concepts (${spanDomains.join(" / ")}${res.skipped.length ? `, ${res.skipped.length} pruned` : ""}) + <b>${microLeft.length}</b> micro-slices ≈ <b>${mins} min</b>`
      )}</p>`
        + `<ol class="path-list">` + res.path.map(n => {
          const st = ctx.getNodeStatus(n.id);
          const meta = byId[n.id] || n;
          const dom = meta.domain ? (domLabel[meta.domain] || meta.domain.toUpperCase()) : "";
          return `<li><span class="dot ${st}" style="margin-right:6px"></span>
            <a href="#lesson/${M.esc(n.id)}"><b>${M.esc(I.titleOf(meta))}</b></a>
            <span class="domain-tag" data-d="${M.esc(meta.domain || "")}" style="font-size:10.5px;padding:1px 8px 1px 6px;margin-left:6px">${M.esc(dom)}</span>
            <span class="muted" style="font-size:12.5px"> · Stage ${n.stage}${n.optional ? I.t(" · 建议前置", " · Soft prereq") : ""}</span></li>`;
        }).join("") + `</ol>`
        + `<details><summary style="cursor:pointer;font-size:14px;color:var(--brand);font-weight:600">${I.t(`展开本路径前置微切片（${microLeft.length} 片，${mins} min）`, `Show Prerequisite Micro-Slices (${microLeft.length}, ${mins} min)`)}</summary>
          <ul class="micro-list">` + microLeft.map(m =>
          `<li><a href="javascript:void(0)" data-pl-micro="${M.esc(m.id)}">${M.esc(I.titleOf(m))}</a> — ${m.minutes} min</li>`
        ).join("") + `</ul></details>`;
      outEl.querySelectorAll("[data-pl-micro]").forEach(a => {
        a.addEventListener("click", () => window.SiliconLesson.openMicroDrawer(a.getAttribute("data-pl-micro"), ctx));
      });
    }

    let diagPool = [], diagIdx = 0, diagPassed = 0;
    function renderDiag() {
      const box = document.getElementById("pl-diag");
      if (!diagPool.length) {
        box.innerHTML = `<button class="btn btn-accent btn-sm" id="diag-start">${I.t("开始自动判分诊断（最多 10 题）", "Start Placement Quiz (up to 10 Qs)")}</button>`;
        box.querySelector("#diag-start").addEventListener("click", () => {
          const known = Array.from(appEl.querySelectorAll("#pl-known input:checked")).map(cb => cb.value);
          const res = window.compilePath(data, sel.value, known);
          diagPool = res.micro.filter(m => lessons.zhMicro[m.id] && lessons.zhMicro[m.id].quiz && !ctx.isMicroMastered(m.id));
          diagPool.sort(() => Math.random() - 0.5);
          diagPool = diagPool.slice(0, 10);
          diagIdx = 0;
          diagPassed = 0;
          if (!diagPool.length) {
            box.innerHTML = `<p class="muted" style="margin:0;font-size:14px">${I.t("当前路径下的前置微切片已全部通过掌握验证！", "All prerequisite micro-slices on this path are already mastered!")}</p>
              <button class="btn btn-ghost btn-sm" style="margin-top:8px" id="diag-reset">${I.t("重新检查", "Recheck")}</button>`;
            box.querySelector("#diag-reset").addEventListener("click", () => { diagPool = []; renderDiag(); });
            return;
          }
          renderDiag();
        });
        return;
      }
      if (diagIdx >= diagPool.length) {
        box.innerHTML = `<p style="font-weight:700;margin:0 0 8px">${I.t(`本轮诊断完成：通过 ${diagPassed}/${diagPool.length} 题（未通过项已排入间隔复习队列）。`, `Placement complete: ${diagPassed}/${diagPool.length} passed (missed items queued for review).`)}</p>
          <button class="btn btn-ghost btn-sm" id="diag-reset">${I.t("再来一轮", "Run Again")}</button>`;
        box.querySelector("#diag-reset").addEventListener("click", () => { diagPool = []; renderDiag(); });
        return;
      }
      const m = diagPool[diagIdx];
      const q = lessons.zhMicro[m.id].quiz;
      box.innerHTML = `<div class="quiz-card" id="diag-card">
        <p class="muted" style="font-size:13px;margin:0 0 6px">${diagIdx + 1}/${diagPool.length} · ${I.t("微切片", "Micro-Slice")}: <b>${M.esc(I.titleOf(m))}</b> (${m.minutes} min)</p>
        <p class="quiz-prompt">${M.format(q.prompt)}</p>
        ${buildQuizInputHtml(q, "diag")}
        <div style="margin-top:10px;display:flex;gap:8px;align-items:center;flex-wrap:wrap">
          <button class="btn btn-accent btn-sm" id="diag-submit">${I.t("提交判分", "Submit")}</button>
          <button class="btn btn-ghost btn-sm" id="diag-next" style="display:none">${diagIdx + 1 < diagPool.length ? I.t("下一题 →", "Next →") : I.t("查看本轮结果 →", "View Summary →")}</button>
        </div>
        <div class="quiz-fb" id="diag-fb"></div>
      </div>`;
      M.upgradeKatex(box);
      box.querySelector("#diag-submit").addEventListener("click", () => {
        const res = gradeQuizInput(box, q, "diag");
        const fb = box.querySelector("#diag-fb");
        if (!res.answered) {
          fb.className = "quiz-fb bad";
          fb.textContent = q.type === "mcq" ? I.t("请先选择一个选项。", "Please pick an option.") : I.t("请输入有效数值。", "Please enter a number.");
          return;
        }
        box.querySelector("#diag-card").classList.toggle("correct", res.ok);
        box.querySelector("#diag-card").classList.toggle("wrong", !res.ok);
        box.querySelectorAll("input").forEach(el => { el.disabled = true; });
        box.querySelector("#diag-submit").disabled = true;
        box.querySelector("#diag-next").style.display = "";
        fb.className = "quiz-fb " + (res.ok ? "ok" : "bad");
        fb.innerHTML = (res.ok
          ? I.t("✓ 回答正确！已永久标记为掌握并跳过。", "✓ Correct! Marked Mastered and skipped.")
          : I.t("✗ 回答有误，已加入 1/3/7/21 天间隔复习队列：", "✗ Missed — queued for 1/3/7/21-day spaced review:")) + " " + M.format(q.explanation || "");
        M.upgradeKatex(fb);
        if (res.ok) { diagPassed++; ctx.markMicroMastered(m.id); }
        else { ctx.enqueueReview(m.id, false); }
        renderPath();
        renderReview();
      });
      box.querySelector("#diag-next").addEventListener("click", () => { diagIdx++; renderDiag(); });
    }

    let forcedReviewId = null;
    function getReviewQuestion(id) {
      const full = lessons.fullLessons[id];
      if (full && full.quiz && full.quiz.length) {
        const step = (state.reviewQueue[id] && state.reviewQueue[id].step) || 0;
        const qi = step % full.quiz.length;
        return { kind: I.t("概念详课", "Lesson"), q: full.quiz[qi], label: `${I.titleOf(full)} (${qi + 1}/${full.quiz.length})` };
      }
      const zh = lessons.zhMicro[id];
      if (zh && zh.quiz) {
        return { kind: I.t("微切片", "Micro-Slice"), q: zh.quiz, label: I.titleOf(byId[id] || zh) };
      }
      return null;
    }

    function renderReview() {
      const box = document.getElementById("pl-review");
      const due = window.dueReviewItems(state.reviewQueue, Date.now());
      const allIds = Object.keys(state.reviewQueue).sort((a, b) => state.reviewQueue[a].due - state.reviewQueue[b].due);
      const total = allIds.length;
      if (!total) {
        box.innerHTML = `<p class="muted" style="margin:0;font-size:14px">${I.t("复习队列为空。完成课程测验或上方诊断题后会自动按 1/3/7/21 天排期。", "Review queue is empty. Complete a lesson quiz or placement check to schedule 1/3/7/21-day reviews.")}</p>`;
        return;
      }
      const activeId = due.length ? due[0] : (forcedReviewId && state.reviewQueue[forcedReviewId] ? forcedReviewId : null);
      if (!activeId) {
        const next = state.reviewQueue[allIds[0]].due;
        box.innerHTML = `<p class="muted" style="margin:0 0 8px;font-size:14px">${I.t(`共 ${total} 项已排期，当前无到期项，下次复习日期：${new Date(next).toLocaleDateString()}。`, `${total} item(s) scheduled, none due now. Next due: ${new Date(next).toLocaleDateString()}.`)}</p>
          <button class="btn btn-accent btn-sm" id="rev-practice-now">${I.t("立即抽测已排期项（不等到期）", "Practice Scheduled Item Now")}</button>`;
        box.querySelector("#rev-practice-now").addEventListener("click", () => {
          forcedReviewId = allIds[0];
          renderReview();
        });
        return;
      }
      const rq = getReviewQuestion(activeId);
      if (!rq) {
        box.innerHTML = `<p class="muted">${I.t("暂无可判分题目：", "No graded question for ")}${M.esc(activeId)}</p>`;
        return;
      }
      const stepDays = window.REVIEW_INTERVALS_DAYS[(state.reviewQueue[activeId] && state.reviewQueue[activeId].step) || 0];
      box.innerHTML = `<div class="quiz-card" id="rev-card">
        <p class="muted" style="font-size:13px;margin:0 0 6px">${due.length ? I.t(`当前到期 ${due.length} 项`, `${due.length} due`) : I.t("提前交错抽测", "Early Practice")} · ${M.esc(rq.kind)} · <b>${M.esc(rq.label)}</b> · ${I.t(`当前间隔 ${stepDays} 天`, `${stepDays}d interval`)}</p>
        <p class="quiz-prompt">${M.format(rq.q.prompt)}</p>
        ${buildQuizInputHtml(rq.q, "rev")}
        <div style="margin-top:10px;display:flex;gap:8px;align-items:center;flex-wrap:wrap">
          <button class="btn btn-accent btn-sm" id="rev-submit">${I.t("提交复习判分", "Submit Review")}</button>
          <button class="btn btn-ghost btn-sm" id="rev-next" style="display:none">${I.t("继续下一项复习 →", "Next Review →")}</button>
        </div>
        <div class="quiz-fb" id="rev-fb"></div>
      </div>`;
      M.upgradeKatex(box);
      box.querySelector("#rev-submit").addEventListener("click", () => {
        const res = gradeQuizInput(box, rq.q, "rev");
        const fb = box.querySelector("#rev-fb");
        if (!res.answered) {
          fb.className = "quiz-fb bad";
          fb.textContent = rq.q.type === "mcq" ? I.t("请先选择一个选项。", "Please pick an option.") : I.t("请输入有效数值。", "Please enter a number.");
          return;
        }
        box.querySelector("#rev-card").classList.toggle("correct", res.ok);
        box.querySelector("#rev-card").classList.toggle("wrong", !res.ok);
        box.querySelectorAll("input").forEach(el => { el.disabled = true; });
        box.querySelector("#rev-submit").disabled = true;
        box.querySelector("#rev-next").style.display = "";
        ctx.enqueueReview(activeId, res.ok);
        const nextDays = window.REVIEW_INTERVALS_DAYS[state.reviewQueue[activeId].step];
        fb.className = "quiz-fb " + (res.ok ? "ok" : "bad");
        fb.innerHTML = (res.ok
          ? I.t(`✓ 巩固成功！下次间隔拉长至 ${nextDays} 天。`, `✓ Reinforced! Next interval extended to ${nextDays} days.`)
          : I.t("✗ 有所遗忘，间隔已重置为 1 天（明天重温）：", "✗ Reset to 1-day interval (review tomorrow):")) + " " + M.format(rq.q.explanation || "");
        M.upgradeKatex(fb);
      });
      box.querySelector("#rev-next").addEventListener("click", () => {
        if (!due.length) {
          const curIdx = allIds.indexOf(activeId);
          forcedReviewId = allIds[(curIdx + 1) % allIds.length];
        } else {
          forcedReviewId = null;
        }
        renderReview();
      });
    }

    sel.addEventListener("change", () => { syncCapButtons(); renderPath(); });
    appEl.querySelectorAll("#pl-known input").forEach(cb => cb.addEventListener("change", renderPath));

    const expBtn = document.getElementById("pl-export-btn");
    const impBtn = document.getElementById("pl-import-btn");
    const impFile = document.getElementById("pl-import-file");
    const backupFb = document.getElementById("pl-backup-fb");
    if (expBtn) {
      expBtn.addEventListener("click", () => {
        const payload = ctx.exportProgressData();
        const blob = new Blob([JSON.stringify(payload, null, 2)], { type: "application/json" });
        const url = URL.createObjectURL(blob);
        const a = document.createElement("a");
        a.href = url;
        a.download = `siliconpath-progress-${new Date().toISOString().slice(0, 10)}.json`;
        document.body.appendChild(a);
        a.click();
        a.remove();
        setTimeout(() => URL.revokeObjectURL(url), 500);
        backupFb.className = "quiz-fb ok";
        backupFb.textContent = I.t("✓ 已导出进度备份文件。", "✓ Progress backup JSON downloaded.");
      });
    }
    if (impBtn && impFile) {
      impBtn.addEventListener("click", () => impFile.click());
      impFile.addEventListener("change", () => {
        const file = impFile.files && impFile.files[0];
        if (!file) return;
        const reader = new FileReader();
        reader.onload = () => {
          try {
            const parsed = JSON.parse(String(reader.result || ""));
            ctx.importProgressData(parsed);
            renderPlanner();
            const fb2 = document.getElementById("pl-backup-fb");
            if (fb2) {
              fb2.className = "quiz-fb ok";
              fb2.textContent = I.t(
                `✓ 导入成功：当前共掌握 ${ctx.knownNodeIds().length} 课、${state.microMastered.length} 个微切片。`,
                `✓ Backup merged: ${ctx.knownNodeIds().length} lessons & ${state.microMastered.length} micro-slices mastered.`
              );
            }
          } catch (err) {
            backupFb.className = "quiz-fb bad";
            backupFb.textContent = I.t("✗ 无法解析该备份 JSON 文件，请检查文件格式。", "✗ Invalid backup JSON file.");
          }
        };
        reader.readAsText(file);
      });
    }

    renderPath();
    renderDiag();
    renderReview();
  }

  function renderAnimations() {
    const items = [
      {
        id: "miller-bode-step",
        title: I.t("1. 两级 Miller Op-Amp 极点分裂、RHP 零点与阶跃响应", "1. Two-Stage Miller Op-Amp Pole Splitting, RHP Zero & Step"),
        description: I.t(
          "拖动补偿电容 C_c、消零电阻 R_z、次级跨导 g_m2 与负载电容 C_L，实时观察极点分裂、RHP 零点相移及闭环单位增益阶跃建立。",
          "Sweep Miller C_c, nulling R_z, stage-2 g_m2, and load C_L to observe pole splitting, RHP-zero phase lag, and unity-gain step transient."
        ),
        links: [
          { href: "#lesson/analog.feedback-stability", label: I.t("负反馈与 Phase Margin", "Feedback & Phase Margin") },
          { href: "#lesson/analog.ota-and-opamp", label: I.t("OTA 与两级 Miller Op-Amp", "OTA & Two-Stage Miller Op-Amp") },
        ],
      },
      {
        id: "pll-lock",
        title: I.t("2. PLL 频率跳变锁定过程", "2. PLL Frequency-Step Lock Transient"),
        description: I.t(
          "拖动环路带宽 f_c、阻尼因子 ζ 与目标频跳 Δf_out，实时观察控制电压 ΔV_ctrl、PFD 相位误差 φ_e 与锁相表盘如何收敛。",
          "Drag loop bandwidth f_c, damping factor ζ, and frequency step Δf_out to watch control voltage ΔV_ctrl, phase error φ_e, and lock convergence live."
        ),
        links: [
          { href: "#lesson/pll.what-is-a-pll", label: I.t("第 1 课：什么是锁相环", "Lesson 1: What a PLL Does") },
          { href: "#lesson/pll.loop-dynamics-stability", label: I.t("环路动力学与稳定性", "Loop Dynamics & Stability") },
        ],
      },
      {
        id: "phase-noise-bw",
        title: I.t("3. 相位噪声带宽分工与实时积分抖动", "3. Phase Noise & Loop-Bandwidth Trade-off"),
        description: I.t(
          "拖动环路带宽 f_BW，切换“二型二阶环路 / 例 3.2 砖墙近似”，实时计算 10 kHz–20 MHz 积分抖动（fs）与示波器边沿余辉。",
          "Sweep loop bandwidth f_BW to see in-band reference vs out-of-band VCO noise balance and live 10 kHz–20 MHz integrated RMS jitter (fs)."
        ),
        links: [
          { href: "#lesson/pll.phase-noise-and-jitter", label: I.t("相位噪声与抖动", "Phase Noise & Jitter") },
          { href: "#lesson/pll.loop-bandwidth-tradeoff", label: I.t("环路带宽权衡", "Loop-Bandwidth Trade-off") },
        ],
      },
      {
        id: "pfd-cp-spur",
        title: I.t("4. PFD 死区、电荷泵失配与参考杂散频谱仿真", "4. PFD Dead Zone, CP Mismatch & Reference Spur Simulator"),
        description: I.t(
          "拖动复位延迟 t_rst、电荷泵失配率 ΔI/I_CP、VCO 增益 K_VCO 与并联电容 C₂，实时观察死区盲区、控制线微伏纹波与 ±f_ref 参考杂散边带（对齐卷二第 7 章）。",
          "Drag reset delay t_rst, CP mismatch ΔI/I_CP, VCO gain K_VCO, and shunt C₂ to inspect PFD dead zone, microvolt V_ctrl ripple, and ±f_ref reference spurs (Vol II Ch 7)."
        ),
        links: [
          { href: "#lesson/pll.divider-and-pfd", label: I.t("Divider 与 PFD 死区", "Divider & PFD Dead Zone") },
          { href: "#lesson/pll.reference-spurs", label: I.t("参考杂散与非理想效应", "Reference Spurs & Non-Idealities") },
        ],
      },
      {
        id: "sampling-quantization",
        title: I.t("5. 采样混叠折叠与量化阶梯仿真", "5. Sampling, Aliasing & Quantization"),
        description: I.t(
          "拖动输入频率 f_in、采样率 f_s 与量化位数 N，直观观察混叠倒转波形、±0.5 LSB 量化误差带与 256 点 DFT 量化噪底。",
          "Vary input frequency f_in, sample rate f_s, and resolution N to observe Nyquist aliasing, ±0.5 LSB error band, and 256-pt DFT quantization floor."
        ),
        links: [
          { href: "#lesson/adc.sampling-quantization", label: I.t("ADC 详课：采样与量化", "Sampling & Quantization") },
          { href: "#graph?domain=adc", label: I.t("查看 ADC 概念图谱", "ADC Concept Graph") },
        ],
      },
      {
        id: "sar-cdac-search",
        title: I.t("6. SAR ADC 二分搜索、CDAC 电荷重分配与基准塌陷失码", "6. SAR Binary Search, CDAC Redistribution & Missing Codes"),
        description: I.t(
          "拖动输入电压 V_in、位数 N 与 MSB 基准塌陷率，逐拍观察二分试探收敛过程以及高位误判引发的中点死区跳码（DNL = −1 LSB）。",
          "Explore cycle-by-cycle SAR binary search trials and see why incomplete MSB reference settling causes irreversible mid-scale missing codes."
        ),
        links: [
          { href: "#lesson/adc.sar-architecture", label: I.t("SAR ADC 与 CDAC 架构", "SAR ADC & CDAC") },
          { href: "#lesson/adc.calibration-dnl-inl", label: I.t("DNL、INL 与数字校准", "DNL, INL & Calibration") },
        ],
      },
      {
        id: "sigma-delta-shaping",
        title: I.t("7. Sigma-Delta 调制与噪声整形仿真", "7. Sigma-Delta Noise Shaping"),
        description: I.t(
          "切换 0/1/2 阶调制与过采样比 OSR，观察 1-bit 脉冲密度流还原正弦波及 NTF = (1 − z⁻¹)^L 推噪频谱。",
          "Switch 0/1/2-order modulators and OSR to inspect 1-bit pulse density streams and NTF = (1 − z⁻¹)^L high-pass noise shaping."
        ),
        links: [
          { href: "#lesson/adc.sigma-delta-architecture", label: I.t("Sigma-Delta ADC 架构", "Sigma-Delta ADC") },
          { href: "#lesson/adc.hybrid-architectures", label: I.t("混合架构与 Noise-Shaping SAR (NS-SAR)", "Hybrid & Noise-Shaping SAR") },
        ],
      },
      {
        id: "smith-l-match",
        title: I.t("8. 50 Ω Smith Chart 阻抗轨迹与 L 型无源匹配带宽", "8. 50 Ω Smith Chart Impedance Trajectory & L-Match S11"),
        description: I.t(
          "拖动负载 R_L、并联电容 C_p、串联电感 L_s 与电感 Q 值，观察等电导圆 + 等电阻圆两步归心轨迹、−10 dB 带宽与欧姆插损。",
          "Trace shunt-C constant-g and series-L constant-r arcs onto the 50 Ω Smith Chart center and inspect S11 bandwidth vs inductor-Q loss."
        ),
        links: [
          { href: "#lesson/rf.impedance-matching-smith", label: I.t("阻抗匹配与 Smith Chart", "Impedance Matching & Smith Chart") },
          { href: "#lesson/rf.lna-design", label: I.t("LNA 源极电感退化", "LNA Inductive Degeneration") },
        ],
      },
      {
        id: "rf-link-linearity",
        title: I.t("9. RF 接收机级联预算与双音三阶交调（IIP3 / SFDR）", "9. RF Cascade Friis NF & Two-Tone IIP3 / SFDR"),
        description: I.t(
          "拖动 LNA 增益 G₁ 与输入功率 P_in，直观感受 Friis 噪声系数与混频器 IIP3 的跷跷板及 3:1 交调增长。",
          "Sweep LNA gain G₁ and input power P_in to explore the Friis noise-figure vs mixer IIP3 trade-off and 3:1 IM3 intercept."
        ),
        links: [
          { href: "#lesson/rf.noise-figure-friis", label: I.t("噪声系数与 Friis 级联", "Noise Figure & Friis") },
          { href: "#lesson/rf.linearity-hd-iip3", label: I.t("非线性与 IIP3", "Nonlinearity & IIP3") },
          { href: "#lesson/rf.link-budget-system", label: I.t("射频链路预算", "RF Link Budget") },
        ],
      },
      {
        id: "sta-setup-hold",
        title: I.t("10. STA 静态时序分析：Setup / Hold 时间窗与时钟偏斜仿真", "10. Static Timing Analysis (STA): Setup vs Hold & Clock Skew"),
        description: I.t(
          "拖动时钟周期 T_clk、长短路径组合逻辑延迟与时钟偏斜 t_skew，直观验证为什么拉长 T_clk（降频）能救 Setup 却丝毫改不了 Hold 裕量。",
          "Sweep clock period T_clk, max/min combinational delays, and clock skew t_skew to see why stretching T_clk rescues Setup yet leaves same-edge Hold unchanged."
        ),
        links: [
          { href: "#lesson/digital.static-timing-analysis", label: I.t("STA 静态时序分析", "Static Timing Analysis") },
          { href: "#lesson/digital.clock-tree-cdc", label: I.t("CTS 时钟树与 CDC", "CTS & Clock-Domain Crossing") },
        ],
      },
      {
        id: "serdes-eye-sta",
        title: I.t("11. 高速 SerDes 信道损耗、CTLE/DFE 均衡与实时眼图", "11. High-Speed SerDes Channel, CTLE/DFE & Eye Diagram"),
        description: I.t(
          "切换未均衡闭眼与 CTLE + 1-Tap DFE 协同开眼，直观对比单比特脉冲 ISI 拖尾消除与 PRBS-7 眼图余辉。",
          "Compare a closed 18 dB channel eye against CTLE + 1-tap DFE equalization across single-bit ISI pulse response and PRBS-7 eye persistence."
        ),
        links: [
          { href: "#lesson/digital.high-speed-io-channels", label: I.t("高速信道损耗与 ISI", "High-Speed Channels & ISI") },
          { href: "#lesson/digital.serdes-equalization", label: I.t("TX FFE / CTLE / DFE 均衡", "SerDes Equalization") },
          { href: "#lesson/digital.cdr-link-clocking", label: I.t("CDR 与抖动容限", "CDR & Jitter Tolerance") },
        ],
      },
    ];

    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>${I.t("动画实验室", "Interactive Physics Simulations")}</h1>
          <p>${I.t(`${items.length} 个可以拖动参数的物理仿真，公式与课程、教材完全一致。改一个参数，看系统怎么变。`, `${items.length} real-time parameterizable Canvas simulations matching the textbook formulas. Drag a slider and watch the physics react.`)}</p>
        </div>
      </div>
      <div class="anim-index">
        ${items.map(it => `<button type="button" class="chip-link" data-jump="lab-sec-${M.esc(it.id)}">${M.esc(it.title.replace(/^\d+\.\s*/, ""))}</button>`).join("")}
      </div>
      <div class="anim-lab-list">
        ${items.map(it => `
          <section class="anim-lab-section" id="lab-sec-${M.esc(it.id)}">
            <div class="anim-host" id="lab-${M.esc(it.id)}"></div>
            <div class="anim-lab-links">
              <span class="muted" style="font-size:13px">${I.t("相关课程：", "Related lessons:")}</span>
              ${it.links.map(l => `<a class="chip-link" href="${M.esc(l.href)}">${M.esc(l.label)} →</a>`).join("")}
            </div>
          </section>
        `).join("")}
      </div>`;

    appEl.querySelectorAll("[data-jump]").forEach(btn => {
      btn.addEventListener("click", () => {
        const el = document.getElementById(btn.getAttribute("data-jump"));
        if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
      });
    });

    if (window.SiliconAnimations) {
      items.forEach(it => {
        window.SiliconAnimations.mount(document.getElementById("lab-" + it.id), it.id, {
          title: it.title,
          description: it.description,
        });
      });
    }
  }

  function renderBooks() {
    const stats = data.meta_stats || {};
    const volsMeta = (lessons.anchors && lessons.anchors.volumes) || stats.volumes || {};
    const anchorsMap = (lessons.anchors && lessons.anchors.anchors) || {};
    const totalPages = stats.total_pdf_pages || Object.values(volsMeta).reduce((s, v) => s + (v.pages || 0), 0);
    const expCount = (lessons.experienceCards && lessons.experienceCards.length) || 0;

    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>${I.t("五卷同源教材", "Five-Volume Textbook Shelf")}</h1>
          <p>${I.t(`共 ${totalPages} 页 Typst 宽留白排版 PDF，与站内 ${data.nodes.length} 节互动课双向精确到页锚定。`, `${totalPages} pages of spacious Typst PDFs across 5 volumes, bidirectionally page-anchored to all ${data.nodes.length} interactive lessons.`)}</p>
        </div>
        ${expCount ? `<div><a class="btn btn-ghost btn-sm" href="#debug">${I.t(`实战排障图鉴（${expCount} 张）→`, `Silicon Debug Atlas (${expCount}) →`)}</a></div>` : ""}
      </div>
      <div class="books-shelf">
        ${DOMAINS.map(d => {
          const info = I.domainInfo(d.key);
          const vm = volsMeta[d.volKey] || {};
          const pdfHref = vm.pdf || d.pdf;
          const pages = vm.pages || 0;
          const vnodes = data.nodes
            .filter(n => n.domain === d.key)
            .sort((a, b) => ((anchorsMap[a.id] && anchorsMap[a.id].page) || 999) - ((anchorsMap[b.id] && anchorsMap[b.id].page) || 999));
          return `<section class="panel book-vol-panel" data-d="${d.key}">
            <div class="book-vol-head">
              <div>
                <span class="domain-tag" data-d="${d.key}">${info.vol} · ${M.esc(info.name)}</span>
                <h2 style="margin:8px 0 4px">${M.esc(I.isEn() ? info.label : (vm.label || info.label))}</h2>
                <p class="muted" style="margin:0;font-size:14px">${M.esc(info.desc)} · ${I.t(`共 ${pages} 页 · ${vnodes.length} 个锚定概念`, `${pages} pages · ${vnodes.length} anchored concepts`)}</p>
              </div>
              <div style="display:flex;gap:8px;flex-wrap:wrap">
                <a class="btn btn-primary btn-sm" href="${M.esc(pdfHref)}" target="_blank" rel="noopener">${I.t(`打开本卷 PDF（${pages} 页）↗`, `Open PDF (${pages} pp) ↗`)}</a>
                <a class="btn btn-ghost btn-sm" href="#lesson/${d.start}">${I.t("进入互动第一课 →", "Start Lesson 1 →")}</a>
              </div>
            </div>
            <div class="book-node-grid">
              ${vnodes.map(n => {
                const pg = anchorsMap[n.id] ? anchorsMap[n.id].page : (n.book_anchor && n.book_anchor.page);
                return `<div class="book-node-row">
                  <a class="bn-lesson" href="#lesson/${M.esc(n.id)}">${M.esc(I.titleOf(n))}</a>
                  ${pg ? `<a class="bn-page" href="${M.esc(pdfHref)}#page=${pg}" target="_blank" rel="noopener">PDF p.${pg} ↗</a>` : ""}
                </div>`;
              }).join("")}
            </div>
          </section>`;
        }).join("")}
      </div>`;
  }

  function route() {
    I.syncChrome();
    if (window.SiliconSearch) window.SiliconSearch.closeModal();
    window.SiliconLesson.closeMicroDrawer();
    document.body.classList.remove("has-thumb-bar");
    const staleBar = document.getElementById("sp-mobile-thumb-bar");
    if (staleBar) staleBar.remove();
    if (window.SiliconAnimations) window.SiliconAnimations.cleanup();
    const { path, params } = parseHash();
    updateNav(path);
    window.scrollTo(0, 0);
    if (path === "graph") {
      renderGraph(params);
    } else if (path === "animations") {
      renderAnimations();
    } else if (path === "ai-lab" || path === "debug") {
      updateNav("ai-lab");
      if (window.SiliconAiLab) window.SiliconAiLab.render(appEl, ctx, params, path === "debug");
    } else if (path === "books") {
      renderBooks();
    } else if (path.startsWith("lesson/")) {
      const nodeId = path.slice("lesson/".length);
      window.SiliconLesson.render(appEl, nodeId, ctx, params.get("micro"));
    } else if (path === "planner") {
      renderPlanner();
    } else {
      renderHome();
    }
  }

  window.addEventListener("hashchange", route);
  window.addEventListener("siliconpath:langchange", route);
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", route);
  } else {
    route();
  }
  window.addEventListener("load", () => {
    setTimeout(() => M.upgradeKatex(appEl), 120);
    if ("serviceWorker" in navigator && (location.protocol === "https:" || location.hostname === "localhost" || location.hostname === "127.0.0.1")) {
      navigator.serviceWorker.register("./sw.js").catch(() => {});
    }
  });
})();
