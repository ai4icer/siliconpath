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
        || (route.startsWith("lesson") && target === "lesson")
        || (route === "planner" && target === "planner");
      a.classList.toggle("active", active);
    });
  }

  function renderHome() {
    const stats = data.meta_stats || {
      concept_count: data.nodes.length,
      micro_count: data.micro.length,
      full_lesson_count: Object.keys(lessons.fullLessons).length,
      zh_micro_count: Object.keys(lessons.zhMicro).length,
      pll_pdf_pages: 28,
    };
    appEl.innerHTML = `<section class="hero">
      <div class="kicker">开源 · 机器校验 · 互动教科书 + 概念图谱</div>
      <h1>把芯片设计学成一张图，<br>而不是一堆论文</h1>
      <p class="hero-lead">高中数理起步，<b>直接从第一课开始</b>。每课自带直觉、公式、代码配图、课内 3–8 分钟微切片补齐与即时判分练习；知识图谱负责导航与掌握追踪，全程中文站内阅读。</p>

      <div class="entries-grid">
        <div class="entry-card primary">
          <div class="entry-num">入口 01 · ZERO TO ONE</div>
          <h2>我是零基础，从头学</h2>
          <p>不用先熬完高数大物模电。直接进入 PLL 第一课《为什么需要锁相环》，缺少前置数学或电路概念时，在课内抽屉顺手补齐。</p>
          <a class="btn btn-primary" href="#lesson/pll.what-is-a-pll">直接开始第一课 →</a>
        </div>

        <div class="entry-card">
          <div class="entry-num">入口 02 · CHOOSE DOMAIN</div>
          <h2>我有目标，选领域</h2>
          <p>按芯片核心领域切入可缩放、可点击的概念图谱，查看每个节点是未学、学习中还是已掌握。</p>
          <div class="domain-pills">
            <a class="domain-pill live" href="#graph?domain=pll">PLL（18 节点）</a>
            <a class="domain-pill live" href="#graph?domain=adc">ADC（18 节点）</a>
            <button type="button" class="domain-pill soon" data-soon="模拟基础模块（单级放大/电流镜/OTA/带隙/LDO）：规划于 M3 首批上线。">模拟基础</button>
            <button type="button" class="domain-pill soon" data-soon="RF 前端（LNA/混频器/PA/收发机）：按路线图在核心模拟稳固后扩充。">RF</button>
            <button type="button" class="domain-pill soon" data-soon="数字与系统（时序/时钟网络/SerDes/签核）：规划于卷五。">数字</button>
          </div>
          <div class="domain-note" id="home-domain-note">点击 PLL 或 ADC 直接打开对应图谱。</div>
        </div>

        <div class="entry-card">
          <div class="entry-num">入口 03 · QUICK LOOKUP</div>
          <h2>我来查知识点</h2>
          <p>直接搜索任意概念节点、微切片、中英文标题或符号（如 <code>LC</code>、<code>dBc/Hz</code>、<code>TDC</code>、<code>SAR</code>），秒开站内卡片。</p>
          <div class="search-wrap">
            <input type="search" class="search-input" id="home-search" placeholder="搜知识点，如 相位噪声 / LC / TDC…" autocomplete="off">
            <div class="search-results" id="home-search-results"></div>
          </div>
        </div>
      </div>

      <div class="honest-strip">
        <span><b>当前进度（${stats.full_lesson_count >= 18 && stats.zh_micro_count >= 52 ? "M1 完成" : "M1 骨架"}）：</b>${stats.full_lesson_count} 节 PLL 中文互动详课 + ${stats.zh_micro_count} 片精修中文微切片 + 18 个 ADC 站内节点卡</span>
        <span>·</span>
        <span>诚实标注：草稿未经人工终审</span>
      </div>

      <div class="quick-links">
        <a href="#graph?domain=all">打开双领域全景图谱（36 节点）</a>
        <span>·</span>
        <a href="#planner">路径编译器 &amp; 诊断跳级 &amp; 间隔复习</a>
        <span>·</span>
        <a href="book/siliconpath-pll-book.pdf" target="_blank" rel="noopener">下载 PLL 卷教材 PDF（${stats.pll_pdf_pages} 页草稿）</a>
      </div>
    </section>`;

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
        box.innerHTML = `<div style="padding:10px 12px;font-size:13px;color:var(--muted)">没有匹配“${M.esc(input.value)}”的节点。</div>`;
        box.classList.add("open");
        return;
      }
      box.innerHTML = hits.slice(0, 12).map(h => {
        if (h.kind === "node") {
          return `<button type="button" class="search-item" data-open-node="${M.esc(h.item.id)}">
            <span>${M.esc(h.item.title_zh)}</span>
            <span class="search-meta">${h.item.domain.toUpperCase()} · Stage ${h.item.stage}${h.item.has_full_lesson ? " · 详课" : ""}</span>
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

    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>概念图谱</h1>
          <p>拖拽平移、滚轮缩放；悬停高亮上下游依赖，点击任意节点直接进入站内课程（零外跳 GitHub）。</p>
        </div>
        <span class="badge badge-ok" style="font-size:13px">已掌握 ${masteredCount} / ${totalCount}</span>
      </div>
      <div class="graph-toolbar">
        <div class="filter-group">
          <button class="tab-btn ${domain === "pll" ? "active" : ""}" data-dom="pll">PLL（18）</button>
          <button class="tab-btn ${domain === "adc" ? "active" : ""}" data-dom="adc">ADC（18）</button>
          <button class="tab-btn ${domain === "all" ? "active" : ""}" data-dom="all">双领域全景（36）</button>
        </div>
        <div class="zoom-group">
          <button class="zoom-btn" id="g-out">−</button>
          <span class="zoom-pct" id="g-pct">100%</span>
          <button class="zoom-btn" id="g-in">+</button>
          <button class="zoom-btn" id="g-reset">复位</button>
        </div>
      </div>
      <div class="graph-shell" id="graph-shell"></div>
      <div class="graph-legend">
        <span class="legend-item"><span class="dot"></span>未学</span>
        <span class="legend-item"><span class="dot learning"></span>学习中</span>
        <span class="legend-item"><span class="dot mastered"></span>已掌握（须过即时判分）</span>
        <span class="legend-item"><span class="badge badge-full" style="font-size:10.5px;padding:1px 6px">详课</span>完整中文互动课</span>
        <span class="legend-hint">实线 = 硬前置 · 虚线 = 软前置</span>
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
  }

  function renderPlanner() {
    const sorted = data.nodes.slice().sort((a, b) => a.stage - b.stage || a.id.localeCompare(b.id));
    appEl.innerHTML = `
      <div class="view-header">
        <div>
          <h1>路径编译器 · 诊断 · 间隔复习</h1>
          <p>选择学习目标并勾选已掌握概念，编译器按拓扑顺序输出最短路径与需补微切片，全部链接直开站内课页。</p>
        </div>
      </div>
      <div class="panel">
        <label for="pl-target" style="display:block;font-weight:700;font-size:14px;margin-bottom:6px">我想掌握</label>
        <select id="pl-target">${sorted.map(n =>
          `<option value="${M.esc(n.id)}">[Stage ${n.stage}] ${M.esc(n.title_zh)} · ${M.esc(n.title_en)}</option>`
        ).join("")}</select>
        <div style="margin-top:14px;font-weight:700;font-size:14px">我已掌握的概念（已过关自动勾选，也可临时预演跳过）</div>
        <div class="known-grid" id="pl-known">
          ${sorted.map(n => `<label><input type="checkbox" value="${M.esc(n.id)}" ${ctx.getNodeStatus(n.id) === "mastered" ? "checked" : ""}><span>${M.esc(n.title_zh)} <span class="muted" style="font-size:11px">${n.domain.toUpperCase()}</span></span></label>`).join("")}
        </div>
      </div>
      <div class="panel" id="pl-output"></div>
      <div class="panel">
        <h2>诊断跳级（抽测微切片）</h2>
        <p class="muted" style="margin-top:0;font-size:14px">答对即永久跳过该微切片，答错则进入 1/3/7/21 天间隔复习队列。</p>
        <div id="pl-diag"></div>
      </div>
      <div class="panel">
        <h2>间隔复习队列（1 / 3 / 7 / 21 天）</h2>
        <div id="pl-review"></div>
      </div>`;

    const sel = document.getElementById("pl-target");
    sel.value = "pll.frontier-clocking";
    const outEl = document.getElementById("pl-output");

    function renderPath() {
      const known = Array.from(appEl.querySelectorAll("#pl-known input:checked")).map(cb => cb.value);
      const res = window.compilePath(data, sel.value, known);
      const microLeft = res.micro.filter(m => !ctx.isMicroMastered(m.id));
      const mins = microLeft.reduce((s, m) => s + m.minutes, 0);
      outEl.innerHTML = `<p style="font-size:16px;margin:0 0 8px">学习路径：<b>${res.path.length}</b> 个概念节点`
        + (res.skipped.length ? `（跳过 <b>${res.skipped.length}</b> 个已会）` : "")
        + ` + <b>${microLeft.length}</b> 个待补微切片 ≈ <b>${mins} min</b></p>`
        + `<ol class="path-list">` + res.path.map(n => {
          const st = ctx.getNodeStatus(n.id);
          return `<li><span class="dot ${st}" style="margin-right:6px"></span>
            <a href="#lesson/${M.esc(n.id)}"><b>${M.esc(n.title_zh)}</b></a>
            <span class="muted" style="font-size:12.5px"> · ${M.esc(n.title_en)} · Stage ${n.stage}${n.optional ? " · 可选" : ""}</span></li>`;
        }).join("") + `</ol>`
        + `<details><summary style="cursor:pointer;font-size:14px;color:var(--accent);font-weight:600">展开本路径前置微切片（${microLeft.length} 片，${mins} min）</summary>
          <ul class="micro-list">` + microLeft.map(m =>
          `<li><a href="javascript:void(0)" data-pl-micro="${M.esc(m.id)}">${M.esc(m.title_zh)}</a> — ${m.minutes} min</li>`
        ).join("") + `</ul></details>`;
      outEl.querySelectorAll("[data-pl-micro]").forEach(a => {
        a.addEventListener("click", () => window.SiliconLesson.openMicroDrawer(a.getAttribute("data-pl-micro"), ctx));
      });
    }

    let diagPool = [], diagIdx = 0;
    function renderDiag() {
      const box = document.getElementById("pl-diag");
      if (!diagPool.length) {
        box.innerHTML = `<button class="btn btn-accent btn-sm" id="diag-start">开始诊断（最多 10 题）</button>`;
        box.querySelector("#diag-start").addEventListener("click", () => {
          const known = Array.from(appEl.querySelectorAll("#pl-known input:checked")).map(cb => cb.value);
          const res = window.compilePath(data, sel.value, known);
          diagPool = res.micro.filter(m => m.checkpoint && m.checkpoint.a && !ctx.isMicroMastered(m.id));
          diagPool.sort(() => Math.random() - 0.5);
          diagPool = diagPool.slice(0, 10);
          diagIdx = 0;
          renderDiag();
        });
        return;
      }
      if (diagIdx >= diagPool.length) {
        box.innerHTML = `<p style="font-weight:600">本轮诊断完成。</p><button class="btn btn-ghost btn-sm" id="diag-reset">再来一轮</button>`;
        box.querySelector("#diag-reset").addEventListener("click", () => { diagPool = []; renderDiag(); });
        return;
      }
      const m = diagPool[diagIdx];
      box.innerHTML = `<p class="muted" style="font-size:13px">${diagIdx + 1}/${diagPool.length} · ${M.esc(m.title_zh)}</p>
        <p class="quiz-prompt">${M.format(m.checkpoint.q)}</p>
        <button class="btn btn-ghost btn-sm" id="diag-show">看答案</button>
        <div id="diag-ans" style="margin-top:8px"></div>`;
      box.querySelector("#diag-show").addEventListener("click", () => {
        box.querySelector("#diag-ans").innerHTML = `<p class="quiz-fb ok">${M.format(m.checkpoint.a)}</p>
          <div style="margin-top:8px;display:flex;gap:8px">
            <button class="btn btn-accent btn-sm" id="diag-yes">答对了，跳过</button>
            <button class="btn btn-ghost btn-sm" id="diag-no">不会，加入复习</button>
          </div>`;
        box.querySelector("#diag-yes").addEventListener("click", () => {
          ctx.markMicroMastered(m.id); diagIdx++; renderPath(); renderDiag(); renderReview();
        });
        box.querySelector("#diag-no").addEventListener("click", () => {
          ctx.enqueueReview(m.id, false); diagIdx++; renderDiag(); renderReview();
        });
      });
    }

    function renderReview() {
      const box = document.getElementById("pl-review");
      const due = window.dueReviewItems(state.reviewQueue, Date.now());
      const total = Object.keys(state.reviewQueue).length;
      if (!total) { box.innerHTML = `<p class="muted" style="margin:0;font-size:14px">复习队列为空。完成课程测验或诊断题后会自动排期。</p>`; return; }
      if (!due.length) {
        const next = Math.min(...Object.keys(state.reviewQueue).map(id => state.reviewQueue[id].due));
        box.innerHTML = `<p class="muted" style="margin:0;font-size:14px">共 ${total} 项已排期，下次复习日期：${new Date(next).toLocaleDateString()}。</p>`;
        return;
      }
      const id = due[0];
      const item = byId[id];
      const cp = item && item.checkpoint;
      box.innerHTML = `<p class="muted" style="font-size:13px">当前到期 ${due.length} 项 · <b>${M.esc(item ? item.title_zh : id)}</b></p>
        ${cp ? `<p class="quiz-prompt">${M.format(cp.q)}</p>` : ""}
        <button class="btn btn-ghost btn-sm" id="rev-show">看答案</button>
        <div id="rev-ans" style="margin-top:8px"></div>`;
      box.querySelector("#rev-show").addEventListener("click", () => {
        box.querySelector("#rev-ans").innerHTML = `<p class="quiz-fb ok">${cp && cp.a ? M.format(cp.a) : "打开对应节点自查"}</p>
          <div style="margin-top:8px;display:flex;gap:8px">
            <button class="btn btn-accent btn-sm" id="rev-yes">记得（拉长间隔）</button>
            <button class="btn btn-ghost btn-sm" id="rev-no">忘了（明天重温）</button>
          </div>`;
        box.querySelector("#rev-yes").addEventListener("click", () => { ctx.enqueueReview(id, true); renderReview(); });
        box.querySelector("#rev-no").addEventListener("click", () => { ctx.enqueueReview(id, false); renderReview(); });
      });
    }

    sel.addEventListener("change", renderPath);
    appEl.querySelectorAll("#pl-known input").forEach(cb => cb.addEventListener("change", renderPath));
    renderPath();
    renderDiag();
    renderReview();
  }

  function route() {
    window.SiliconLesson.closeMicroDrawer();
    const { path, params } = parseHash();
    updateNav(path);
    window.scrollTo(0, 0);
    if (path === "graph") {
      renderGraph(params);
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
