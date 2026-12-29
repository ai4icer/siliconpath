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
    const pllCount = data.nodes.filter(n => n.domain === "pll").length;
    const adcCount = data.nodes.filter(n => n.domain === "adc").length;
    const analogCount = data.nodes.filter(n => n.domain === "analog").length;
    const rfCount = data.nodes.filter(n => n.domain === "rf").length;
    const digitalCount = data.nodes.filter(n => n.domain === "digital").length;
    const fullCount = data.nodes.filter(n => n.has_full_lesson).length;
    const animCount = window.SiliconAnimations ? window.SiliconAnimations.list().length : 0;
    const vol1Pages = stats.vol1_pdf_pages || 0;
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
            <a class="domain-pill live" href="#graph?domain=analog">模拟基础（${analogCount}）</a>
            <a class="domain-pill live" href="#graph?domain=pll">PLL（${pllCount}）</a>
            <a class="domain-pill live" href="#graph?domain=adc">ADC（${adcCount}）</a>
            <a class="domain-pill live" href="#graph?domain=rf">RF 前端（${rfCount}）</a>
            <a class="domain-pill live" href="#graph?domain=digital">数字与系统（${digitalCount}）</a>
          </div>
          <div class="domain-note" id="home-domain-note">全部 5 大核心领域均已点亮，点击任意入口直开概念图谱。</div>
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
        <span><b>当前进度（M7 五大领域全亮）：</b>${fullCount}/${data.nodes.length} 节中文互动详课 · ${stats.zh_micro_count} 片微切片 · ${animCount} 个实时动画 · ${stats.anchored_node_count || 0} 处网页↔PDF 双向精确锚点</span>
        <span>·</span>
        <span>诚实标注：草稿未经人工终审</span>
      </div>

      <div class="quick-links">
        <a href="#graph?domain=all">五领域全景图谱（${data.nodes.length} 节点）</a>
        <span>·</span>
        <a href="#animations">动画实验室（${animCount} 个仿真）</a>
        <span>·</span>
        <a href="#planner">路径与复习</a>
        ${vol1Pages ? `<span>·</span><a href="book/siliconpath-vol1-analog.pdf" target="_blank" rel="noopener">卷一模拟基础 PDF（${vol1Pages} 页）</a>` : ""}
        <span>·</span>
        <a href="book/siliconpath-pll-book.pdf" target="_blank" rel="noopener">卷二 PLL PDF（${stats.pll_pdf_pages} 页）</a>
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
          <button class="tab-btn ${domain === "pll" ? "active" : ""}" data-dom="pll">PLL（${data.nodes.filter(n => n.domain === "pll").length}）</button>
          <button class="tab-btn ${domain === "analog" ? "active" : ""}" data-dom="analog">模拟基础（${data.nodes.filter(n => n.domain === "analog").length}）</button>
          <button class="tab-btn ${domain === "adc" ? "active" : ""}" data-dom="adc">ADC（${data.nodes.filter(n => n.domain === "adc").length}）</button>
          <button class="tab-btn ${domain === "rf" ? "active" : ""}" data-dom="rf">RF 前端（${data.nodes.filter(n => n.domain === "rf").length}）</button>
          <button class="tab-btn ${domain === "digital" ? "active" : ""}" data-dom="digital">数字与系统（${data.nodes.filter(n => n.domain === "digital").length}）</button>
          <button class="tab-btn ${domain === "all" ? "active" : ""}" data-dom="all">五领域全景（${data.nodes.length}）</button>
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
          { href: "#lesson/adc.hybrid-architectures", label: "混合架构与噪声整形 SAR" },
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
          <p>${items.length} 个纯 Canvas 实时物理仿真（零视频文件、零外部库），所有公式与教材及互动课严格同源。</p>
        </div>
        <span class="badge badge-full" style="font-size:13px">M7 · ${items.length} 个交互仿真</span>
      </div>
      <div class="anim-lab-list">
        ${items.map(it => `
          <section class="anim-lab-section">
            <div class="anim-host" id="lab-${M.esc(it.id)}"></div>
            <div class="anim-lab-links">
              <span class="muted" style="font-size:13px">对应互动课：</span>
              ${it.links.map(l => `<a class="chip-link" href="${M.esc(l.href)}">${M.esc(l.label)} →</a>`).join("")}
            </div>
          </section>
        `).join("")}
      </div>`;

    if (window.SiliconAnimations) {
      items.forEach(it => {
        window.SiliconAnimations.mount(document.getElementById("lab-" + it.id), it.id, {
          title: it.title,
          description: it.description,
        });
      });
    }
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
