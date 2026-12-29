// SiliconPath SPA router, state store, home 3-entry screen, and planner
(function () {
  const data = typeof SILICONPATH_DATA !== "undefined" ? SILICONPATH_DATA : null;
  const lessons = typeof SILICONPATH_LESSONS !== "undefined" ? SILICONPATH_LESSONS : null;
  const M = window.SiliconMath;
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

  // Unified v2 mastery store (migrating legacy keys seamlessly)
  const stored = loadJSON("siliconpath-state-v2", null);
  const state = stored || {
    nodes: {},
    microMastered: loadJSON("siliconpath-known-micro", []),
    reviewQueue: loadJSON("siliconpath-review", {}),
  };
  if (!stored) {
    const legacyKnown = loadJSON("siliconpath-known", []);
    legacyKnown.forEach(id => { state.nodes[id] = "mastered"; });
  }
  function persist() { saveJSON("siliconpath-state-v2", state); }

  const ctx = {
    data, lessons, byId,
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
  };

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
        || (route.startsWith("lesson") && target === "lesson")
        || (route === "planner" && target === "planner")
        || (route === "books" && target === "books");
      a.classList.toggle("active", active);
    });
  }

  const DOMAINS = [
    { key: "analog", vol: "卷一", volKey: "vol1", pdf: "book/siliconpath-vol1-analog.pdf", name: "模拟基础", desc: "MOS 器件、单级放大、差分对、Phase Margin、Bandgap 与 LDO", start: "analog.landscape" },
    { key: "pll", vol: "卷二", volKey: "pll", pdf: "book/siliconpath-pll-book.pdf", name: "锁相环 PLL", desc: "Phase Noise、Loop Dynamics、Fractional-N 与 ADPLL", start: "pll.what-is-a-pll" },
    { key: "adc", vol: "卷三", volKey: "vol3", pdf: "book/siliconpath-vol3-adc.pdf", name: "数据转换器 ADC", desc: "Sampling、SAR / Pipeline / Sigma-Delta、TI-ADC 与 Calibration", start: "adc.landscape" },
    { key: "rf", vol: "卷四", volKey: "vol4", pdf: "book/siliconpath-vol4-rf.pdf", name: "RF 前端", desc: "Smith Chart、Noise Figure、LNA、Mixer、PA 与 Transceiver", start: "rf.landscape" },
    { key: "digital", vol: "卷五", volKey: "vol5", pdf: "book/siliconpath-vol5-digital.pdf", name: "数字与系统", desc: "STA、CTS / CDC、PDN / IR Drop、SerDes 与 RTL-to-GDSII Sign-Off", start: "digital.landscape" },
  ];

  // Dynamic hero: five-domain concept network on canvas (no external assets).
  // Hubs light up in sequence, pulses travel the prereq edges; static frame
  // under prefers-reduced-motion. Stops itself when the home view unmounts.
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
    const hubs = [
      { label: "模拟", sub: "Analog", color: "#d97706", x: 0.16, y: 0.30 },
      { label: "PLL", sub: "锁相环", color: "#3b5bdb", x: 0.38, y: 0.62 },
      { label: "ADC", sub: "数据转换", color: "#0d9488", x: 0.58, y: 0.28 },
      { label: "RF", sub: "射频前端", color: "#db2777", x: 0.78, y: 0.60 },
      { label: "数字", sub: "Digital", color: "#7c3aed", x: 0.90, y: 0.30 },
    ];
    const sats = ["MOS", "VCO", "SAR", "LNA", "STA", "LDO", "ADPLL", "ΣΔ", "PA", "SerDes", "反馈", "TDC", "采样", "匹配", "CDC"];
    const nodes = hubs.map((h, i) => ({ ...h, hub: true, phase: i * 1.3 }));
    sats.forEach((t, i) => {
      const h = hubs[i % 5], a = (i * 2.4) % (Math.PI * 2), r = 0.13 + (i % 3) * 0.035;
      nodes.push({ label: t, color: h.color, hub: false, phase: i * 0.7,
        x: Math.min(0.96, Math.max(0.04, h.x + Math.cos(a) * r)),
        y: Math.min(0.92, Math.max(0.08, h.y + Math.sin(a) * r * 1.25)) });
    });
    const edges = [];
    sats.forEach((_, i) => edges.push([i % 5, 5 + i]));
    [[0,1],[1,2],[2,3],[3,4],[0,2],[1,3]].forEach(e => edges.push(e));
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
          ctx2d.font = "800 13px system-ui, sans-serif"; ctx2d.textAlign = "center";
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
    const volPagesOf = vk => (volsMeta[vk] && volsMeta[vk].pages) || (vk === "pll" ? stats.pll_pdf_pages : stats[`${vk}_pdf_pages`]) || 0;
    const icon = {
      start: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 3l14 9-14 9V3z"/></svg>',
      map: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="5" cy="6" r="2.5"/><circle cx="19" cy="6" r="2.5"/><circle cx="12" cy="18" r="2.5"/><path d="M7 7.5l3.5 8.5M17 7.5l-3.5 8.5M7.5 6h9"/></svg>',
      search: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>',
    };

    appEl.innerHTML = `
      <section class="home-hero">
        <div>
          <div class="eyebrow"><i>开源</i> AI 时代的芯片设计学习路径</div>
          <h1>人人都能利用 <span class="hl">AI</span><br>设计<span class="hl">芯片</span></h1>
          <p class="hero-en" lang="en">Everyone can design chips with AI.</p>
          <p class="hero-lead">SiliconPath 为 AI 时代而生——从高中生到跨界工程师，借助 AI 学会芯片设计。不是压缩四年课程，而是重构路径本身：概念图谱导航、按需微切片、动画与例题、即时判分验证掌握。</p>
          <div class="hero-actions">
            <a class="btn btn-primary btn-lg" href="#lesson/pll.what-is-a-pll">从第一课开始 →</a>
            <a class="btn btn-ghost btn-lg" href="#graph?domain=all">浏览知识图谱</a>
          </div>
          <div class="hero-stats">
            <div class="stat"><b data-count="${data.nodes.length + data.micro.length}">0</b><span>概念节点</span></div>
            <div class="stat"><b data-count="${data.nodes.length}">0</b><span>节互动课</span></div>
            <div class="stat"><b data-count="${lessonQuiz + microQuiz}">0</b><span>道判分题</span></div>
            <div class="stat"><b data-count="${totalPdfPages}">0</b><span>页五卷教材</span></div>
            <div class="stat"><b data-count="${animCount}">0</b><span>个仿真动画</span></div>
          </div>
        </div>
        <a class="hero-art" href="#graph?domain=all" aria-label="打开五领域知识图谱">
          <canvas id="hero-canvas" role="img" aria-label="五领域概念图谱动态示意：模拟、PLL、ADC、RF、数字节点依次点亮"></canvas>
          <div class="hero-art-cap"><span>${data.nodes.length + data.micro.length} 个节点 · ${edgeCount} 条先修关系 · 五领域</span><span style="color:var(--brand);font-weight:600">打开全景 →</span></div>
        </a>
      </section>

      <section class="entries-grid">
        <div class="entry-card primary">
          <div class="entry-head"><div class="entry-icon">${icon.start}</div><div><div class="entry-num">零基础</div><h2>从头学起</h2></div></div>
          <p>直接进入第一课《PLL 到底在做什么》。遇到没学过的数学或电路概念，点一下就在侧栏补上，学完接着读。</p>
          <div class="entry-foot"><a class="btn btn-accent" href="#lesson/pll.what-is-a-pll">开始第一课</a></div>
        </div>
        <div class="entry-card">
          <div class="entry-head"><div class="entry-icon">${icon.map}</div><div><div class="entry-num">有目标</div><h2>按领域进入</h2></div></div>
          <p>每个领域是一张可缩放的图谱，节点颜色告诉你哪些已经掌握、哪些学到一半。</p>
          <div class="domain-pills entry-foot">
            ${DOMAINS.map(d => `<a class="domain-pill" data-d="${d.key}" href="#graph?domain=${d.key}">${M.esc(d.name)} <small>${data.nodes.filter(n => n.domain === d.key).length}</small></a>`).join("")}
          </div>
        </div>
        <div class="entry-card">
          <div class="entry-head"><div class="entry-icon">${icon.search}</div><div><div class="entry-num">查资料</div><h2>搜一个知识点</h2></div></div>
          <p>按中英文标题或符号搜索概念与微切片，结果直接打开。</p>
          <div class="search-wrap entry-foot">
            <input type="search" class="search-input" id="home-search" placeholder="例如：相位噪声、LNA、TDC…" autocomplete="off">
            <div class="search-results" id="home-search-results"></div>
          </div>
          <div class="search-suggest">${["相位噪声", "SAR", "IIP3", "眼图", "gm/Id"].map(t => `<button type="button" data-suggest="${M.esc(t)}">${M.esc(t)}</button>`).join("")}</div>
        </div>
      </section>

      <section class="home-section">
        <div class="section-head">
          <div><h2>五卷内容</h2><p>每卷从入门一路讲到前沿架构，卷与卷之间用先修关系连起来。</p></div>
          <a class="btn btn-ghost btn-sm" href="#planner">规划我的学习路径 →</a>
        </div>
        <div class="domain-grid">
          ${DOMAINS.map(d => {
            const nodes = data.nodes.filter(n => n.domain === d.key);
            const done = nodes.filter(n => ctx.getNodeStatus(n.id) === "mastered").length;
            const pct = nodes.length ? Math.round((done / nodes.length) * 100) : 0;
            const vPages = volPagesOf(d.volKey);
            const vPdf = (volsMeta[d.volKey] && volsMeta[d.volKey].pdf) || d.pdf;
            return `<div class="domain-card" data-d="${d.key}">
              <div class="dc-vol">${d.vol}${vPages ? ` · PDF ${vPages} 页` : ""}</div>
              <h3>${M.esc(d.name)}</h3>
              <p>${M.esc(d.desc)}</p>
              <div class="dc-meta"><span>${nodes.length} 节课</span><span>已掌握 ${done}</span></div>
              <div class="progress"><i style="width:${pct}%"></i></div>
              <div class="dc-links">
                <a href="#lesson/${d.start}">第一课</a>
                <a href="#graph?domain=${d.key}">图谱</a>
                ${vPages ? `<a href="${M.esc(vPdf)}" target="_blank" rel="noopener">教材 ↗</a>` : ""}
              </div>
            </div>`;
          }).join("")}
        </div>
      </section>

      <section class="home-section">
        <div class="section-head"><div><h2>怎么学</h2><p>每一课按单页节奏推进，掌握程度用判分结果验证。</p></div></div>
        <div class="how-grid">
          <div class="how-step"><div class="n">1</div><h3>单页聚焦，不堆满屏</h3><p>问题开场 → 物理直觉 → 慢镜头推导 → 交互仿真 → 算例与测试，支持分页精读与全文连读。</p></div>
          <div class="how-step"><div class="n">2</div><h3>缺什么当场补什么</h3><p>${data.micro.length} 个 3–8 分钟的前置微切片按需从侧栏滑出，不必先啃完整门高数或模电。</p></div>
          <div class="how-step"><div class="n">3</div><h3>判分过关，按时复习</h3><p>答对过关题，图谱节点才变绿；之后按 1 / 3 / 7 / 21 天自动安排复习，每次换一道题。</p></div>
        </div>
      </section>`;

    initHeroFx();
    appEl.querySelectorAll("[data-suggest]").forEach(btn => {
      btn.addEventListener("click", () => {
        const inp = appEl.querySelector("#home-search");
        inp.value = btn.getAttribute("data-suggest");
        inp.dispatchEvent(new Event("input"));
        inp.focus();
      });
    });
    document.addEventListener("click", ev => {
      const wrap = appEl.querySelector(".search-wrap");
      const res = appEl.querySelector("#home-search-results");
      if (wrap && res && !wrap.contains(ev.target) && !ev.target.hasAttribute("data-suggest")) res.classList.remove("open");
    });

    appEl.querySelectorAll("[data-soon]").forEach(btn => {
      btn.addEventListener("click", () => {
        appEl.querySelector("#home-domain-note").textContent = btn.getAttribute("data-soon");
      });
    });

    const input = appEl.querySelector("#home-search");
    const box = appEl.querySelector("#home-search-results");
    input.addEventListener("input", () => {
      const q = input.value.trim().toLowerCase();
      if (!q) { box.classList.remove("open"); box.innerHTML = ""; return; }
      const hits = [];
      data.nodes.forEach(n => {
        const hay = [n.id, n.title_zh, n.title_en, ...(n.symbols || []).map(s => s.symbol)].join(" ").toLowerCase();
        if (hay.includes(q)) hits.push({ kind: "node", item: n });
      });
      data.micro.forEach(m => {
        const hay = [m.id, m.title_zh, m.title_en].join(" ").toLowerCase();
        if (hay.includes(q)) hits.push({ kind: "micro", item: m });
      });
      if (!hits.length) {
        box.innerHTML = `<div style="padding:10px 12px;font-size:13px;color:var(--muted)">没有找到“${M.esc(input.value)}”，换个关键词试试。</div>`;
        box.classList.add("open");
        return;
      }
      box.innerHTML = hits.slice(0, 12).map(h => {
        if (h.kind === "node") {
          return `<button type="button" class="search-item" data-open-node="${M.esc(h.item.id)}">
            <span>${M.esc(h.item.title_zh)}</span>
            <span class="search-meta">${h.item.domain.toUpperCase()} · Stage ${h.item.stage}</span>
          </button>`;
        }
        return `<button type="button" class="search-item" data-open-micro="${M.esc(h.item.id)}">
          <span>${M.esc(h.item.title_zh)}</span>
          <span class="search-meta">微切片 · ${h.item.minutes} min</span>
        </button>`;
      }).join("");
      box.classList.add("open");
      box.querySelectorAll("[data-open-node]").forEach(el => {
        el.addEventListener("click", () => { location.hash = "#lesson/" + el.getAttribute("data-open-node"); });
      });
      box.querySelectorAll("[data-open-micro]").forEach(el => {
        el.addEventListener("click", () => { window.SiliconLesson.openMicroDrawer(el.getAttribute("data-open-micro"), ctx); });
      });
    });
  }

  function renderGraph(params) {
    const domain = params.get("domain") || "pll";
    const masteredCount = data.nodes.filter(n => (domain === "all" || n.domain === domain) && ctx.getNodeStatus(n.id) === "mastered").length;
    const totalCount = data.nodes.filter(n => domain === "all" || n.domain === domain).length;

    const tabs = [["all", "全部领域"]].concat(DOMAINS.map(d => [d.key, d.name]));
    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>知识图谱</h1>
          <p>每个方块是一节课，箭头表示“先学 → 后学”。拖动平移，滚轮或双指缩放，点击方块进入课程。</p>
        </div>
        <span class="badge badge-ok" style="font-size:13px;padding:5px 12px">已掌握 ${masteredCount} / ${totalCount}</span>
      </div>
      <div class="graph-toolbar">
        <div class="filter-group">
          ${tabs.map(([k, lbl]) => {
            const cnt = k === "all" ? data.nodes.length : data.nodes.filter(n => n.domain === k).length;
            return `<button class="tab-btn ${domain === k ? "active" : ""}" data-dom="${k}" ${k !== "all" ? `data-d="${k}"` : ""}>${M.esc(lbl)} <span style="opacity:.6">${cnt}</span></button>`;
          }).join("")}
        </div>
        <div class="zoom-group">
          <button class="zoom-btn" id="g-out" aria-label="缩小">−</button>
          <span class="zoom-pct" id="g-pct">100%</span>
          <button class="zoom-btn" id="g-in" aria-label="放大">+</button>
          <button class="zoom-btn" id="g-reset">适应</button>
        </div>
      </div>
      <div class="graph-shell" id="graph-shell"></div>
      <div class="graph-legend">
        <span class="legend-item"><span class="dot"></span>未学</span>
        <span class="legend-item"><span class="dot learning"></span>学习中</span>
        <span class="legend-item"><span class="dot mastered"></span>已掌握（判分通过）</span>
        <span class="legend-hint">实线：必修前置 · 虚线：建议前置</span>
      </div>`;

    appEl.querySelectorAll("[data-dom]").forEach(btn => {
      btn.addEventListener("click", () => {
        location.hash = "#graph?domain=" + btn.getAttribute("data-dom");
      });
    });

    const api = window.SiliconGraph.mount(document.getElementById("graph-shell"), {
      data,
      domain,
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
    hint.textContent = window.matchMedia("(pointer: coarse)").matches ? "单指拖动 · 双指缩放" : "拖动平移 · 滚轮缩放";
    document.getElementById("graph-shell").appendChild(hint);
  }

  function renderPlanner() {
    const sorted = data.nodes.slice().sort((a, b) => a.stage - b.stage || a.id.localeCompare(b.id));
    const capstones = [
      { id: "analog.layout-matching-pvt", label: "卷一 · 模拟版图与 PVT 签核" },
      { id: "pll.frontier-clocking", label: "卷二 · 前沿锁相与时钟架构" },
      { id: "adc.frontier-converters", label: "卷三 · 前沿数据转换器" },
      { id: "rf.frontier-mmwave", label: "卷四 · 毫米波相控阵射频" },
      { id: "digital.ams-soc-verification", label: "卷五 · 数模混合全芯片签核" },
    ];
    const domMeta = [
      ["all", "全部"],
      ["analog", "模拟基础"],
      ["pll", "PLL"],
      ["adc", "ADC"],
      ["rf", "RF 前端"],
      ["digital", "数字与系统"],
    ];
    const domLabel = { analog: "ANALOG", pll: "PLL", adc: "ADC", rf: "RF", digital: "DIGITAL" };
    const knownSet = new Set(ctx.knownNodeIds());

    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>学习路径</h1>
          <p>选一个想达到的终点，自动排出要学的课和前置微切片。诊断与复习都用真题判分，不靠自我评估。</p>
        </div>
      </div>
      <div class="panel">
        <div style="font-weight:700;font-size:14px;margin-bottom:10px">选择终点</div>
        <div class="filter-group" id="pl-capstones" style="flex-wrap:wrap;margin-bottom:12px">
          ${capstones.map(c => `<button type="button" class="tab-btn ${c.id === "digital.ams-soc-verification" ? "active" : ""}" data-cap="${M.esc(c.id)}">${M.esc(c.label)}</button>`).join("")}
        </div>
        <label for="pl-target" style="display:block;font-size:13px;color:var(--muted);margin-bottom:6px">或者任选一节课作为终点</label>
        <select id="pl-target">${sorted.map(n =>
          `<option value="${M.esc(n.id)}">[${n.domain.toUpperCase()} · Stage ${n.stage}] ${M.esc(n.title_zh)} · ${M.esc(n.title_en)}</option>`
        ).join("")}</select>
      </div>
      <details class="panel">
        <summary>我已经会的课（勾选后从路径中跳过）</summary>
        <div style="display:flex;justify-content:flex-end;align-items:center;gap:8px;flex-wrap:wrap">
          <div class="filter-group" id="pl-dom-filter" style="flex-wrap:wrap">
            ${domMeta.map(([k, lbl]) => {
              const cnt = k === "all" ? sorted.length : sorted.filter(n => n.domain === k).length;
              return `<button type="button" class="tab-btn ${k === "all" ? "active" : ""}" data-fdom="${k}" style="padding:3px 9px;font-size:12px">${lbl}（${cnt}）</button>`;
            }).join("")}
          </div>
        </div>
        <div class="known-grid" id="pl-known">
          ${sorted.map(n => `<label data-ndom="${M.esc(n.domain)}"><input type="checkbox" value="${M.esc(n.id)}" ${knownSet.has(n.id) ? "checked" : ""}><span>${M.esc(n.title_zh)} <span class="muted" style="font-size:11px">${n.domain.toUpperCase()}</span></span></label>`).join("")}
        </div>
      </details>
      <div class="planner-grid">
      <div class="panel" id="pl-output"></div>
      <div>
      <div class="panel">
        <h2>诊断跳级</h2>
        <p class="muted" style="margin-top:0;font-size:14px">抽测本路径的前置微切片：答对就永久跳过，答错自动加入复习。</p>
        <div id="pl-diag"></div>
      </div>
      <div class="panel">
        <h2>间隔复习</h2>
        <p class="muted" style="margin-top:0;font-size:14px">按 1 / 3 / 7 / 21 天安排，每轮换一道题；答对拉长间隔，答错明天再来。</p>
        <div id="pl-review"></div>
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
        <input type="number" step="any" class="quiz-num-input" id="${prefix}-num-in" placeholder="输入数值">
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
      outEl.innerHTML = `<p style="font-size:16px;margin:0 0 8px">学习路径：<b>${res.path.length}</b> 个概念节点`
        + `（跨领域：<b>${spanDomains.join(" / ")}</b>`
        + (res.skipped.length ? `，跳过 <b>${res.skipped.length}</b> 个已会` : "")
        + `）+ <b>${microLeft.length}</b> 个待补微切片 ≈ <b>${mins} min</b></p>`
        + `<ol class="path-list">` + res.path.map(n => {
          const st = ctx.getNodeStatus(n.id);
          const dom = byId[n.id] ? (domLabel[byId[n.id].domain] || byId[n.id].domain.toUpperCase()) : "";
          return `<li><span class="dot ${st}" style="margin-right:6px"></span>
            <a href="#lesson/${M.esc(n.id)}"><b>${M.esc(n.title_zh)}</b></a>
            <span class="domain-tag" data-d="${M.esc(byId[n.id] ? byId[n.id].domain : "")}" style="font-size:10.5px;padding:1px 8px 1px 6px;margin-left:6px">${M.esc(dom)}</span>
            <span class="muted" style="font-size:12.5px"> · Stage ${n.stage}${n.optional ? " · 建议前置" : ""}</span></li>`;
        }).join("") + `</ol>`
        + `<details><summary style="cursor:pointer;font-size:14px;color:var(--brand);font-weight:600">展开本路径前置微切片（${microLeft.length} 片，${mins} min）</summary>
          <ul class="micro-list">` + microLeft.map(m =>
          `<li><a href="javascript:void(0)" data-pl-micro="${M.esc(m.id)}">${M.esc(m.title_zh)}</a> — ${m.minutes} min</li>`
        ).join("") + `</ul></details>`;
      outEl.querySelectorAll("[data-pl-micro]").forEach(a => {
        a.addEventListener("click", () => window.SiliconLesson.openMicroDrawer(a.getAttribute("data-pl-micro"), ctx));
      });
    }

    let diagPool = [], diagIdx = 0, diagPassed = 0;
    function renderDiag() {
      const box = document.getElementById("pl-diag");
      if (!diagPool.length) {
        box.innerHTML = `<button class="btn btn-accent btn-sm" id="diag-start">开始自动判分诊断（最多 10 题）</button>`;
        box.querySelector("#diag-start").addEventListener("click", () => {
          const known = Array.from(appEl.querySelectorAll("#pl-known input:checked")).map(cb => cb.value);
          const res = window.compilePath(data, sel.value, known);
          diagPool = res.micro.filter(m => lessons.zhMicro[m.id] && lessons.zhMicro[m.id].quiz && !ctx.isMicroMastered(m.id));
          diagPool.sort(() => Math.random() - 0.5);
          diagPool = diagPool.slice(0, 10);
          diagIdx = 0;
          diagPassed = 0;
          if (!diagPool.length) {
            box.innerHTML = `<p class="muted" style="margin:0;font-size:14px">当前路径下的前置微切片已全部通过掌握验证！</p>
              <button class="btn btn-ghost btn-sm" style="margin-top:8px" id="diag-reset">重新检查</button>`;
            box.querySelector("#diag-reset").addEventListener("click", () => { diagPool = []; renderDiag(); });
            return;
          }
          renderDiag();
        });
        return;
      }
      if (diagIdx >= diagPool.length) {
        box.innerHTML = `<p style="font-weight:700;margin:0 0 8px">本轮诊断完成：通过 ${diagPassed}/${diagPool.length} 题（未通过项已排入间隔复习队列）。</p>
          <button class="btn btn-ghost btn-sm" id="diag-reset">再来一轮</button>`;
        box.querySelector("#diag-reset").addEventListener("click", () => { diagPool = []; renderDiag(); });
        return;
      }
      const m = diagPool[diagIdx];
      const q = lessons.zhMicro[m.id].quiz;
      box.innerHTML = `<div class="quiz-card" id="diag-card">
        <p class="muted" style="font-size:13px;margin:0 0 6px">${diagIdx + 1}/${diagPool.length} · 微切片：<b>${M.esc(m.title_zh)}</b>（${m.minutes} min）</p>
        <p class="quiz-prompt">${M.format(q.prompt)}</p>
        ${buildQuizInputHtml(q, "diag")}
        <div style="margin-top:10px;display:flex;gap:8px;align-items:center;flex-wrap:wrap">
          <button class="btn btn-accent btn-sm" id="diag-submit">提交判分</button>
          <button class="btn btn-ghost btn-sm" id="diag-next" style="display:none">${diagIdx + 1 < diagPool.length ? "下一题 →" : "查看本轮结果 →"}</button>
        </div>
        <div class="quiz-fb" id="diag-fb"></div>
      </div>`;
      M.upgradeKatex(box);
      box.querySelector("#diag-submit").addEventListener("click", () => {
        const res = gradeQuizInput(box, q, "diag");
        const fb = box.querySelector("#diag-fb");
        if (!res.answered) {
          fb.className = "quiz-fb bad";
          fb.textContent = q.type === "mcq" ? "请先选择一个选项。" : "请输入有效数值。";
          return;
        }
        box.querySelector("#diag-card").classList.toggle("correct", res.ok);
        box.querySelector("#diag-card").classList.toggle("wrong", !res.ok);
        box.querySelectorAll("input").forEach(el => { el.disabled = true; });
        box.querySelector("#diag-submit").disabled = true;
        box.querySelector("#diag-next").style.display = "";
        fb.className = "quiz-fb " + (res.ok ? "ok" : "bad");
        fb.innerHTML = (res.ok ? "✓ 回答正确！已永久标记为掌握并跳过。" : "✗ 回答有误，已加入 1/3/7/21 天间隔复习队列：") + " " + M.format(q.explanation || "");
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
        return { kind: "概念详课", q: full.quiz[qi], label: `${full.title_zh}（第 ${qi + 1}/${full.quiz.length} 题轮换）` };
      }
      const zh = lessons.zhMicro[id];
      if (zh && zh.quiz) {
        return { kind: "微切片", q: zh.quiz, label: zh.title_zh };
      }
      return null;
    }

    function renderReview() {
      const box = document.getElementById("pl-review");
      const due = window.dueReviewItems(state.reviewQueue, Date.now());
      const allIds = Object.keys(state.reviewQueue).sort((a, b) => state.reviewQueue[a].due - state.reviewQueue[b].due);
      const total = allIds.length;
      if (!total) {
        box.innerHTML = `<p class="muted" style="margin:0;font-size:14px">复习队列为空。完成课程测验或上方诊断题后会自动按 1/3/7/21 天排期。</p>`;
        return;
      }
      const activeId = due.length ? due[0] : (forcedReviewId && state.reviewQueue[forcedReviewId] ? forcedReviewId : null);
      if (!activeId) {
        const next = state.reviewQueue[allIds[0]].due;
        box.innerHTML = `<p class="muted" style="margin:0 0 8px;font-size:14px">共 ${total} 项已排期，当前无到期项，下次复习日期：${new Date(next).toLocaleDateString()}。</p>
          <button class="btn btn-accent btn-sm" id="rev-practice-now">立即抽测已排期项（不等到期）</button>`;
        box.querySelector("#rev-practice-now").addEventListener("click", () => {
          forcedReviewId = allIds[0];
          renderReview();
        });
        return;
      }
      const rq = getReviewQuestion(activeId);
      if (!rq) {
        box.innerHTML = `<p class="muted">暂无可判分题目：${M.esc(activeId)}</p>`;
        return;
      }
      const stepDays = window.REVIEW_INTERVALS_DAYS[(state.reviewQueue[activeId] && state.reviewQueue[activeId].step) || 0];
      box.innerHTML = `<div class="quiz-card" id="rev-card">
        <p class="muted" style="font-size:13px;margin:0 0 6px">${due.length ? `当前到期 ${due.length} 项` : "提前交错抽测"} · ${M.esc(rq.kind)} · <b>${M.esc(rq.label)}</b> · 当前间隔 ${stepDays} 天</p>
        <p class="quiz-prompt">${M.format(rq.q.prompt)}</p>
        ${buildQuizInputHtml(rq.q, "rev")}
        <div style="margin-top:10px;display:flex;gap:8px;align-items:center;flex-wrap:wrap">
          <button class="btn btn-accent btn-sm" id="rev-submit">提交复习判分</button>
          <button class="btn btn-ghost btn-sm" id="rev-next" style="display:none">继续下一项复习 →</button>
        </div>
        <div class="quiz-fb" id="rev-fb"></div>
      </div>`;
      M.upgradeKatex(box);
      box.querySelector("#rev-submit").addEventListener("click", () => {
        const res = gradeQuizInput(box, rq.q, "rev");
        const fb = box.querySelector("#rev-fb");
        if (!res.answered) {
          fb.className = "quiz-fb bad";
          fb.textContent = rq.q.type === "mcq" ? "请先选择一个选项。" : "请输入有效数值。";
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
        fb.innerHTML = (res.ok ? `✓ 巩固成功！下次间隔拉长至 ${nextDays} 天。` : "✗ 有所遗忘，间隔已重置为 1 天（明天重温）：") + " " + M.format(rq.q.explanation || "");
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
    renderPath();
    renderDiag();
    renderReview();
  }

  function renderAnimations() {
    const items = [
      {
        id: "pll-lock",
        title: "1. PLL 频率跳变锁定过程",
        description: "拖动环路带宽 f_c、阻尼因子 ζ 与目标频跳 Δf_out，实时观察控制电压 ΔV_ctrl、PFD 相位误差 φ_e 与锁相表盘如何收敛。",
        links: [
          { href: "#lesson/pll.what-is-a-pll", label: "第 1 课：什么是锁相环" },
          { href: "#lesson/pll.loop-dynamics-stability", label: "环路动力学与稳定性" },
        ],
      },
      {
        id: "phase-noise-bw",
        title: "2. 相位噪声带宽分工与实时积分抖动",
        description: "拖动环路带宽 f_BW，切换“二型二阶环路 / 例 3.2 砖墙近似”，实时计算 10 kHz–20 MHz 积分抖动（fs）与示波器边沿余辉。",
        links: [
          { href: "#lesson/pll.phase-noise-and-jitter", label: "相位噪声与抖动" },
          { href: "#lesson/pll.loop-bandwidth-tradeoff", label: "环路带宽权衡（例 3.2）" },
        ],
      },
      {
        id: "sampling-quantization",
        title: "3. 采样混叠折叠与量化阶梯仿真",
        description: "拖动输入频率 f_in、采样率 f_s 与量化位数 N，直观观察混叠倒转波形、±0.5 LSB 量化误差带与 256 点 DFT 量化噪底。",
        links: [
          { href: "#lesson/adc.sampling-quantization", label: "ADC 详课：采样与量化" },
          { href: "#graph?domain=adc", label: "查看 ADC 概念图谱" },
        ],
      },
      {
        id: "sigma-delta-shaping",
        title: "4. Sigma-Delta 调制与噪声整形仿真",
        description: "切换 0/1/2 阶调制与过采样比 OSR，观察 1-bit 脉冲密度流还原正弦波及 NTF = (1 − z⁻¹)^L 推噪频谱。",
        links: [
          { href: "#lesson/adc.sigma-delta-architecture", label: "Sigma-Delta ADC 架构" },
          { href: "#lesson/adc.hybrid-architectures", label: "混合架构与 Noise-Shaping SAR (NS-SAR)" },
        ],
      },
      {
        id: "rf-link-linearity",
        title: "5. RF 接收机级联预算与双音三阶交调（IIP3 / SFDR）",
        description: "拖动 LNA 增益 G₁ 与输入功率 P_in，直观感受 Friis 噪声系数与混频器 IIP3 的跷跷板及 3:1 交调增长。",
        links: [
          { href: "#lesson/rf.noise-figure-friis", label: "噪声系数与 Friis 级联" },
          { href: "#lesson/rf.linearity-hd-iip3", label: "非线性与 IIP3" },
          { href: "#lesson/rf.link-budget-system", label: "射频链路预算" },
        ],
      },
      {
        id: "serdes-eye-sta",
        title: "6. 高速 SerDes 信道损耗、CTLE/DFE 均衡与实时眼图",
        description: "切换未均衡闭眼与 CTLE + 1-Tap DFE 协同开眼，直观对比单比特脉冲 ISI 拖尾消除与 PRBS-7 眼图余辉。",
        links: [
          { href: "#lesson/digital.high-speed-io-channels", label: "高速信道损耗与 ISI" },
          { href: "#lesson/digital.serdes-equalization", label: "TX FFE / CTLE / DFE 均衡" },
          { href: "#lesson/digital.cdr-link-clocking", label: "CDR 与抖动容限" },
        ],
      },
    ];

    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>动画实验室</h1>
          <p>${items.length} 个可以拖动参数的物理仿真，公式与课程、教材完全一致。改一个参数，看系统怎么变。</p>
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
              <span class="muted" style="font-size:13px">相关课程：</span>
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

    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>五卷同源教材</h1>
          <p>共 ${totalPages} 页 Typst 宽留白排版 PDF，与站内 ${data.nodes.length} 节互动课双向精确到页锚定。</p>
        </div>
      </div>
      <div class="books-shelf">
        ${DOMAINS.map(d => {
          const vm = volsMeta[d.volKey] || {};
          const pdfHref = vm.pdf || d.pdf;
          const pages = vm.pages || 0;
          const vnodes = data.nodes
            .filter(n => n.domain === d.key)
            .sort((a, b) => ((anchorsMap[a.id] && anchorsMap[a.id].page) || 999) - ((anchorsMap[b.id] && anchorsMap[b.id].page) || 999));
          return `<section class="panel book-vol-panel" data-d="${d.key}">
            <div class="book-vol-head">
              <div>
                <span class="domain-tag" data-d="${d.key}">${d.vol} · ${M.esc(d.name)}</span>
                <h2 style="margin:8px 0 4px">${M.esc(vm.label || (d.vol + " " + d.name))}</h2>
                <p class="muted" style="margin:0;font-size:14px">${M.esc(d.desc)} · 共 ${pages} 页 · ${vnodes.length} 个锚定概念</p>
              </div>
              <div style="display:flex;gap:8px;flex-wrap:wrap">
                <a class="btn btn-primary btn-sm" href="${M.esc(pdfHref)}" target="_blank" rel="noopener">打开本卷 PDF（${pages} 页）↗</a>
                <a class="btn btn-ghost btn-sm" href="#lesson/${d.start}">进入互动第一课 →</a>
              </div>
            </div>
            <div class="book-node-grid">
              ${vnodes.map(n => {
                const pg = anchorsMap[n.id] ? anchorsMap[n.id].page : (n.book_anchor && n.book_anchor.page);
                return `<div class="book-node-row">
                  <a class="bn-lesson" href="#lesson/${M.esc(n.id)}">${M.esc(n.title_zh)}</a>
                  ${pg ? `<a class="bn-page" href="${M.esc(pdfHref)}#page=${pg}" target="_blank" rel="noopener">PDF p.${pg} ↗</a>` : ""}
                </div>`;
              }).join("")}
            </div>
          </section>`;
        }).join("")}
      </div>`;
  }

  function route() {
    window.SiliconLesson.closeMicroDrawer();
    if (window.SiliconAnimations) window.SiliconAnimations.cleanup();
    const { path, params } = parseHash();
    updateNav(path);
    window.scrollTo(0, 0);
    if (path === "graph") {
      renderGraph(params);
    } else if (path === "animations") {
      renderAnimations();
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
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", route);
  } else {
    route();
  }
  window.addEventListener("load", () => {
    setTimeout(() => M.upgradeKatex(appEl), 120);
  });
})();
