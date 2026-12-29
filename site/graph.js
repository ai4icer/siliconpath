// Interactive pan/zoom/clickable DAG concept graph (v2: domain colors, wrapped titles, pinch zoom)
(function () {
  const NS = "http://www.w3.org/2000/svg";
  const STAGES = [0, 1, 10, 50, 100];
  const STAGE_NAMES_ZH = {
    0: ["STAGE 0", "领域地图"],
    1: ["STAGE 1", "心智模型"],
    10: ["STAGE 10", "机制与计算"],
    50: ["STAGE 50", "工程权衡"],
    100: ["STAGE 100", "前沿架构"],
  };
  const STAGE_NAMES_EN = {
    0: ["STAGE 0", "Landscape"],
    1: ["STAGE 1", "Mental Model"],
    10: ["STAGE 10", "Mechanism & Math"],
    50: ["STAGE 50", "Trade-offs"],
    100: ["STAGE 100", "Frontier"],
  };
  const DOMAIN_COLOR = { analog: "#d97706", pll: "#3b5bdb", adc: "#0d9488", rf: "#db2777", digital: "#7c3aed" };
  const DOMAIN_ORDER = { analog: 0, pll: 1, adc: 2, rf: 3, digital: 4 };
  const NODE_W = 218;
  const NODE_H = 62;
  const COL_GAP = 72;
  const ROW_GAP = 14;
  const PAD_X = 36;
  const HEAD_H = 64;
  const PAD_BOTTOM = 28;

  function el(tag, attrs, parent) {
    const node = document.createElementNS(NS, tag);
    for (const k in attrs) node.setAttribute(k, attrs[k]);
    if (parent) parent.appendChild(node);
    return node;
  }

  // Approximate text width: CJK = 1em, Latin ≈ 0.56em.
  function textUnits(str) {
    let u = 0;
    for (const ch of str) u += /[\u2E80-\u9FFF\uFF00-\uFFEF\u3000-\u303F]/.test(ch) ? 1 : 0.56;
    return u;
  }
  function wrapTitle(str, maxUnits, maxLines) {
    const tokens = String(str || "").match(/[A-Za-z0-9.+&/_-]+|\s+|./g) || [];
    const lines = [];
    let cur = "";
    let curU = 0;
    let idx = 0;
    while (idx < tokens.length) {
      const tok = tokens[idx];
      const u = textUnits(tok);
      // Keep closing punctuation attached to the previous line instead of starting line 2 with '、'
      if (/^[、，,：:）)]$/.test(tok) && cur) {
        cur += tok;
        curU += u;
        idx++;
        continue;
      }
      if (!cur && /^\s+$/.test(tok)) {
        idx++;
        continue;
      }
      if (curU + u > maxUnits && cur) {
        lines.push(cur.trimEnd());
        cur = "";
        curU = 0;
        if (lines.length === maxLines) break;
        continue;
      }
      cur += tok;
      curU += u;
      idx++;
    }
    if (lines.length < maxLines && cur.trim()) lines.push(cur.trim());
    if (idx < tokens.length && lines.length) {
      const restTokens = tokens.slice(idx);
      if (restTokens.some(t => t.trim())) {
        let last = lines[lines.length - 1];
        const ltoks = last.match(/[A-Za-z0-9.+&/_-]+|\s+|./g) || [];
        while (ltoks.length && textUnits(ltoks.join("").trimEnd() + "…") > maxUnits) ltoks.pop();
        lines[lines.length - 1] = ltoks.join("").replace(/[、，：:（(\s]+$/, "") + "…";
      }
    }
    return lines;
  }
  function truncUnits(str, maxUnits) {
    if (textUnits(str) <= maxUnits) return str;
    let s = str;
    while (s.length && textUnits(s + "…") > maxUnits) s = s.slice(0, -1);
    return s + "…";
  }

  function mount(container, opts) {
    const data = opts.data;
    const domain = opts.domain || "pll";
    const getStatus = opts.getStatus;
    const onSelect = opts.onSelect;

    const nodes = data.nodes.filter(n => domain === "all" || n.domain === domain);
    const idSet = new Set(nodes.map(n => n.id));
    const cols = {};
    STAGES.forEach(s => (cols[s] = []));
    nodes.forEach(n => cols[n.stage].push(n));
    STAGES.forEach(s => cols[s].sort((a, b) => {
      if (domain === "all") {
        const da = DOMAIN_ORDER[a.domain] != null ? DOMAIN_ORDER[a.domain] : 9;
        const db = DOMAIN_ORDER[b.domain] != null ? DOMAIN_ORDER[b.domain] : 9;
        if (da !== db) return da - db;
      }
      return a.id.localeCompare(b.id);
    }));

    // In the all-domain panorama, split crowded stages into sub-columns so the map stays wide, not tall.
    const ROWS_CAP = domain === "all" ? 8 : Infinity;
    const SUB_GAP = 22;
    const nSub = {};
    const rowsPer = {};
    STAGES.forEach(s => {
      nSub[s] = Math.max(1, Math.ceil(cols[s].length / ROWS_CAP));
      rowsPer[s] = Math.max(1, Math.ceil(cols[s].length / nSub[s]));
    });
    const stageX = {};
    const stageW = {};
    let cursor = PAD_X;
    STAGES.forEach(s => {
      stageX[s] = cursor;
      stageW[s] = nSub[s] * NODE_W + (nSub[s] - 1) * SUB_GAP;
      cursor += stageW[s] + COL_GAP;
    });
    const maxRows = Math.max(1, ...STAGES.map(s => rowsPer[s]));
    const worldW = cursor - COL_GAP + PAD_X;
    const worldH = HEAD_H + maxRows * (NODE_H + ROW_GAP) - ROW_GAP + PAD_BOTTOM;

    const isEn = opts.lang === "en" || Boolean(window.SiliconI18n && window.SiliconI18n.isEn());
    const STAGE_NAMES = isEn ? STAGE_NAMES_EN : STAGE_NAMES_ZH;

    container.innerHTML = "";
    const svg = el("svg", { class: "graph-svg", role: "img", "aria-label": isEn ? "SiliconPath Concept Graph" : "SiliconPath 知识图谱" }, container);
    const defs = el("defs", {}, svg);
    function mkArrow(id, color) {
      const mk = el("marker", { id, viewBox: "0 0 10 10", refX: "8.5", refY: "5", markerWidth: "7", markerHeight: "7", orient: "auto" }, defs);
      el("path", { d: "M1,1.5 L8.5,5 L1,8.5", fill: "none", stroke: color, "stroke-width": "1.6", "stroke-linecap": "round", "stroke-linejoin": "round" }, mk);
    }
    mkArrow("edge-hard", "#b6c0cf");
    mkArrow("edge-soft", "#cfd6e1");
    mkArrow("edge-hi", "#3b5bdb");
    const shadow = el("filter", { id: "node-shadow", x: "-10%", y: "-20%", width: "120%", height: "150%" }, defs);
    el("feDropShadow", { dx: "0", dy: "1", stdDeviation: "1.2", "flood-color": "#0f172a", "flood-opacity": "0.06" }, shadow);

    const viewport = el("g", {}, svg);

    const pos = {};
    STAGES.forEach((st, ci) => {
      const x = stageX[st];
      const bandW = stageW[st];
      el("rect", {
        x: x - 12, y: 8, width: bandW + 24, height: worldH - 16, rx: 16,
        fill: ci % 2 === 0 ? "rgba(241,245,249,0.55)" : "rgba(241,245,249,0.25)",
      }, viewport);
      const [en, zh] = STAGE_NAMES[st];
      const t1 = el("text", { x: x + 2, y: 32, "font-size": "10.5", "font-weight": "700", fill: "#94a3b8", "letter-spacing": "1.2" }, viewport);
      t1.textContent = en;
      const t2 = el("text", { x: x + 2, y: 50, "font-size": "14", "font-weight": "800", fill: "#0f172a" }, viewport);
      t2.textContent = zh;
      const cnt = el("text", { x: x + bandW - 2, y: 50, "text-anchor": "end", "font-size": "11.5", "font-weight": "600", fill: "#94a3b8" }, viewport);
      cnt.textContent = cols[st].length ? (isEn ? `${cols[st].length} ${cols[st].length === 1 ? "node" : "nodes"}` : `${cols[st].length} 节`) : "";
      cols[st].forEach((n, ri) => {
        const sub = Math.floor(ri / rowsPer[st]);
        const row = ri % rowsPer[st];
        const nx = x + sub * (NODE_W + SUB_GAP);
        const y = HEAD_H + row * (NODE_H + ROW_GAP);
        pos[n.id] = { x: nx, y, cx: nx + NODE_W / 2, cy: y + NODE_H / 2 };
      });
    });

    const upstream = {};
    const downstream = {};
    nodes.forEach(n => { upstream[n.id] = new Set(); downstream[n.id] = new Set(); });
    const edgeEls = [];
    const edgeLayer = el("g", {}, viewport);
    const nodeLayer = el("g", {}, viewport);

    function edgeStyle(e, hi) {
      if (hi) {
        e.el.setAttribute("stroke", "#3b5bdb");
        e.el.setAttribute("stroke-width", "2");
        e.el.setAttribute("marker-end", "url(#edge-hi)");
      } else {
        e.el.setAttribute("stroke", e.type === "soft" ? "#d5dbe4" : "#b6c0cf");
        e.el.setAttribute("stroke-width", e.type === "soft" ? "1.2" : "1.4");
        e.el.setAttribute("marker-end", e.type === "soft" ? "url(#edge-soft)" : "url(#edge-hard)");
      }
    }

    nodes.forEach(n => {
      (n.prereqs || []).forEach(p => {
        if (!idSet.has(p.id)) return;
        upstream[n.id].add(p.id);
        downstream[p.id].add(n.id);
        const a = pos[p.id], b = pos[n.id];
        let d;
        if (a.x >= b.x) {
          const xa = a.x + NODE_W, xb = b.x + NODE_W;
          const bend = 26 + (a.x - b.x) * 0.15;
          d = `M ${xa} ${a.cy} C ${xa + bend} ${a.cy}, ${xb + bend} ${b.cy}, ${xb + 2} ${b.cy}`;
        } else {
          const x1 = a.x + NODE_W, y1 = a.cy, x2 = b.x - 3, y2 = b.cy;
          const dx = Math.max(30, (x2 - x1) * 0.5);
          d = `M ${x1} ${y1} C ${x1 + dx} ${y1}, ${x2 - dx} ${y2}, ${x2} ${y2}`;
        }
        const path = el("path", { d, class: "graph-edge", "stroke-dasharray": p.type === "soft" ? "4 4" : "none" }, edgeLayer);
        const rec = { from: p.id, to: n.id, type: p.type, el: path };
        edgeStyle(rec, false);
        edgeEls.push(rec);
      });
    });

    const palette = {
      unseen: { fill: "#ffffff", stroke: "#e2e8f0", dot: "#cbd5e1" },
      learning: { fill: "#fffbeb", stroke: "#fcd34d", dot: "#f59e0b" },
      mastered: { fill: "#f0fdf4", stroke: "#86efac", dot: "#22c55e" },
    };

    const nodeEls = {};
    nodes.forEach(n => {
      const p = pos[n.id];
      const st = getStatus(n.id);
      const pal = palette[st] || palette.unseen;
      const dc = DOMAIN_COLOR[n.domain] || "#3b5bdb";
      const g = el("g", { class: "graph-node", "data-id": n.id, transform: `translate(${p.x},${p.y})` }, nodeLayer);

      const box = el("rect", {
        class: "node-box", width: NODE_W, height: NODE_H, rx: 10, ry: 10,
        fill: pal.fill, stroke: pal.stroke, "stroke-width": "1.2", filter: "url(#node-shadow)",
      }, g);
      el("rect", { x: 0, y: 12, width: 3.5, height: NODE_H - 24, rx: 1.75, fill: dc }, g);
      el("circle", { cx: NODE_W - 13, cy: 13, r: 4, fill: pal.dot }, g);

      const primaryTitle = isEn ? (n.title_en || n.title_zh || n.id) : (n.title_zh || n.id);
      const secondaryTitle = isEn ? (n.title_zh || "") : (n.title_en || "");
      const lines = wrapTitle(primaryTitle, 13.6, 2);
      if (lines.length >= 2) {
        lines.forEach((ln, i) => {
          const t = el("text", { x: 14, y: 25 + i * 18, "font-size": "13", "font-weight": "700", fill: "#0f172a" }, g);
          t.textContent = ln;
        });
      } else {
        const t = el("text", { x: 14, y: 26, "font-size": "13", "font-weight": "700", fill: "#0f172a" }, g);
        t.textContent = lines[0] || "";
        const sub = el("text", { x: 14, y: 45, "font-size": "10.5", fill: "#64748b" }, g);
        sub.textContent = truncUnits(secondaryTitle, 15.5);
      }
      if (domain === "all") {
        const tag = el("text", {
          x: NODE_W - 22, y: 17, "text-anchor": "end", "font-size": "8.8", "font-weight": "800",
          fill: dc, "letter-spacing": "0.5",
        }, g);
        tag.textContent = n.domain.toUpperCase();
      }

      const tip = el("title", {}, g);
      tip.textContent = `${n.title_zh} · ${n.title_en}`;

      g.addEventListener("mouseenter", () => {
        const active = new Set([n.id, ...upstream[n.id], ...downstream[n.id]]);
        Object.keys(nodeEls).forEach(id => nodeEls[id].classList.toggle("dimmed", !active.has(id)));
        edgeEls.forEach(e => {
          const hit = e.from === n.id || e.to === n.id;
          e.el.classList.toggle("dimmed", !hit);
          edgeStyle(e, hit);
        });
        box.setAttribute("stroke", dc);
        box.setAttribute("stroke-width", "1.8");
      });
      g.addEventListener("mouseleave", () => {
        Object.keys(nodeEls).forEach(id => nodeEls[id].classList.remove("dimmed"));
        edgeEls.forEach(e => { e.el.classList.remove("dimmed"); edgeStyle(e, false); });
        box.setAttribute("stroke", pal.stroke);
        box.setAttribute("stroke-width", "1.2");
      });
      g.addEventListener("click", ev => {
        if (moved) return;
        ev.stopPropagation();
        onSelect(n.id);
      });
      nodeEls[n.id] = g;
    });

    // ---- Pan & zoom (mouse, wheel, touch pinch) ----
    let scale = 1, tx = 0, ty = 0, moved = false;
    const MIN = 0.25, MAX = 2.2;
    const pointers = new Map();
    let panStart = null;
    let pinchStart = null;

    function apply() {
      viewport.setAttribute("transform", `translate(${tx.toFixed(1)},${ty.toFixed(1)}) scale(${scale.toFixed(3)})`);
      if (opts.onZoomChange) opts.onZoomChange(Math.round(scale * 100));
    }
    function zoomAt(mx, my, next) {
      next = Math.min(MAX, Math.max(MIN, next));
      const r = next / scale;
      tx = mx - (mx - tx) * r;
      ty = my - (my - ty) * r;
      scale = next;
      apply();
    }
    function fitView() {
      const rect = container.getBoundingClientRect();
      const cw = rect.width || 1000;
      const ch = rect.height || 580;
      if (cw < 700) {
        // Narrow screens: readable scale anchored at the start of the graph; users pan/pinch to explore.
        scale = Math.max(0.55, Math.min(0.72, ch / worldH));
        tx = 8;
        ty = Math.max(8, (ch - worldH * scale) / 2);
      } else {
        const fit = Math.min(cw / worldW, ch / worldH) * 0.96;
        scale = Math.min(1.05, Math.max(domain === "all" ? 0.3 : 0.45, fit));
        tx = (cw - worldW * scale) / 2;
        ty = Math.max(10, (ch - worldH * scale) / 2);
      }
      apply();
    }

    container.addEventListener("pointerdown", e => {
      pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
      moved = false;
      if (pointers.size === 1) {
        panStart = { x: e.clientX, y: e.clientY, tx, ty };
        container.classList.add("dragging");
      } else if (pointers.size === 2) {
        const [a, b] = [...pointers.values()];
        const rect = container.getBoundingClientRect();
        pinchStart = {
          dist: Math.hypot(a.x - b.x, a.y - b.y),
          scale,
          mx: (a.x + b.x) / 2 - rect.left,
          my: (a.y + b.y) / 2 - rect.top,
        };
        panStart = null;
      }
    });
    window.addEventListener("pointermove", e => {
      if (!pointers.has(e.pointerId)) return;
      pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
      if (pointers.size === 2 && pinchStart) {
        const [a, b] = [...pointers.values()];
        const dist = Math.hypot(a.x - b.x, a.y - b.y);
        moved = true;
        zoomAt(pinchStart.mx, pinchStart.my, pinchStart.scale * (dist / Math.max(1, pinchStart.dist)));
      } else if (pointers.size === 1 && panStart) {
        const dx = e.clientX - panStart.x;
        const dy = e.clientY - panStart.y;
        if (Math.abs(dx) > 4 || Math.abs(dy) > 4) moved = true;
        tx = panStart.tx + dx;
        ty = panStart.ty + dy;
        apply();
      }
    });
    function endPointer(e) {
      pointers.delete(e.pointerId);
      if (pointers.size < 2) pinchStart = null;
      if (pointers.size === 1) {
        const [p] = [...pointers.values()];
        panStart = { x: p.x, y: p.y, tx, ty };
      }
      if (!pointers.size) {
        panStart = null;
        container.classList.remove("dragging");
      }
    }
    window.addEventListener("pointerup", endPointer);
    window.addEventListener("pointercancel", endPointer);

    container.addEventListener("wheel", e => {
      e.preventDefault();
      const rect = container.getBoundingClientRect();
      zoomAt(e.clientX - rect.left, e.clientY - rect.top, scale * (e.deltaY < 0 ? 1.12 : 1 / 1.12));
    }, { passive: false });

    fitView();

    function centerZoom(f) {
      const rect = container.getBoundingClientRect();
      zoomAt((rect.width || 900) / 2, (rect.height || 560) / 2, scale * f);
    }
    return {
      zoomIn() { centerZoom(1.18); },
      zoomOut() { centerZoom(1 / 1.18); },
      reset: fitView,
    };
  }

  window.SiliconGraph = { mount };
})();
