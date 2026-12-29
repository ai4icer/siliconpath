// Interactive pan/zoom/clickable DAG concept graph
(function () {
  const NS = "http://www.w3.org/2000/svg";
  const STAGES = [0, 1, 10, 50, 100];
  const STAGE_NAMES = {
    0: "Stage 0 · 定位地图",
    1: "Stage 1 · 心智模型",
    10: "Stage 10 · 机制与计算",
    50: "Stage 50 · 工程权衡",
    100: "Stage 100 · 前沿架构",
  };
  const NODE_W = 178;
  const NODE_H = 56;
  const COL_GAP = 64;
  const ROW_GAP = 18;
  const PAD_X = 48;
  const PAD_Y = 58;

  function el(tag, attrs, parent) {
    const node = document.createElementNS(NS, tag);
    for (const k in attrs) node.setAttribute(k, attrs[k]);
    if (parent) parent.appendChild(node);
    return node;
  }

  function trunc(s, n) {
    return s && s.length > n ? s.slice(0, n - 1) + "…" : s || "";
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
    const DOMAIN_ORDER = { analog: 0, pll: 1, adc: 2, rf: 3, digital: 4 };
    STAGES.forEach(s => cols[s].sort((a, b) => {
      if (domain === "all") {
        const da = DOMAIN_ORDER[a.domain] != null ? DOMAIN_ORDER[a.domain] : 9;
        const db = DOMAIN_ORDER[b.domain] != null ? DOMAIN_ORDER[b.domain] : 9;
        if (da !== db) return da - db;
      }
      return a.id.localeCompare(b.id);
    }));

    const maxRows = Math.max(1, ...STAGES.map(s => cols[s].length));
    const worldW = PAD_X * 2 + STAGES.length * NODE_W + (STAGES.length - 1) * COL_GAP;
    const worldH = PAD_Y + 26 + maxRows * (NODE_H + ROW_GAP) + 34;

    container.innerHTML = "";
    const svg = el("svg", { class: "graph-svg", role: "img", "aria-label": "SiliconPath 概念图谱" }, container);
    const defs = el("defs", {}, svg);
    function mkArrow(id, color) {
      const mk = el("marker", {
        id, viewBox: "0 0 10 8", refX: "9", refY: "4",
        markerWidth: "6.5", markerHeight: "5.5", orient: "auto"
      }, defs);
      el("path", { d: "M0,0 L10,4 L0,8 Z", fill: color }, mk);
    }
    mkArrow("edge-hard", "#8aa8cc");
    mkArrow("edge-soft", "#c5d0df");
    mkArrow("edge-hi", "#c2410c");

    const viewport = el("g", { id: "sp-viewport" }, svg);

    // Compute positions
    const pos = {};
    STAGES.forEach((st, ci) => {
      const x = PAD_X + ci * (NODE_W + COL_GAP);
      // Column header
      const hdr = el("text", {
        x: x + NODE_W / 2, y: 30,
        "text-anchor": "middle", "font-size": "13", "font-weight": "700", fill: "#c2410c"
      }, viewport);
      hdr.textContent = STAGE_NAMES[st];
      el("line", {
        x1: x + 8, y1: 40, x2: x + NODE_W - 8, y2: 40,
        stroke: "#fed7aa", "stroke-width": "2"
      }, viewport);

      cols[st].forEach((n, ri) => {
        const y = PAD_Y + ri * (NODE_H + ROW_GAP);
        pos[n.id] = { x, y, cx: x + NODE_W / 2, cy: y + NODE_H / 2 };
      });
    });

    // Build adjacency
    const upstream = {};
    const downstream = {};
    nodes.forEach(n => { upstream[n.id] = new Set(); downstream[n.id] = new Set(); });
    const edgeEls = [];
    const edgeLayer = el("g", {}, viewport);
    const nodeLayer = el("g", {}, viewport);

    nodes.forEach(n => {
      (n.prereqs || []).forEach(p => {
        if (!idSet.has(p.id)) return;
        upstream[n.id].add(p.id);
        downstream[p.id].add(n.id);
        const a = pos[p.id], b = pos[n.id];
        const x1 = a.x + NODE_W;
        const y1 = a.cy;
        const x2 = b.x;
        const y2 = b.cy;
        const dx = Math.max(28, (x2 - x1) * 0.45);
        const d = `M ${x1} ${y1} C ${x1 + dx} ${y1}, ${x2 - dx} ${y2}, ${x2 - 2} ${y2}`;
        const path = el("path", {
          d,
          class: "graph-edge",
          stroke: p.type === "soft" ? "#c5d0df" : "#8aa8cc",
          "stroke-width": p.type === "soft" ? "1.3" : "1.7",
          "stroke-dasharray": p.type === "soft" ? "5 4" : "none",
          "marker-end": p.type === "soft" ? "url(#edge-soft)" : "url(#edge-hard)"
        }, edgeLayer);
        edgeEls.push({ from: p.id, to: n.id, type: p.type, el: path });
      });
    });

    const nodeEls = {};
    const palette = {
      unseen: { fill: "#ffffff", stroke: "#cbd5e1", dot: "#94a3b8" },
      learning: { fill: "#fffbeb", stroke: "#d97706", dot: "#d97706" },
      mastered: { fill: "#edf9f1", stroke: "#15803d", dot: "#15803d" },
    };

    nodes.forEach(n => {
      const p = pos[n.id];
      const st = getStatus(n.id);
      const pal = palette[st] || palette.unseen;
      const g = el("g", { class: "graph-node", "data-id": n.id, transform: `translate(${p.x},${p.y})` }, nodeLayer);

      const box = el("rect", {
        class: "node-box",
        width: NODE_W, height: NODE_H, rx: 11, ry: 11,
        fill: pal.fill,
        stroke: n.has_full_lesson && st === "unseen" ? "#c2410c" : pal.stroke,
        "stroke-width": n.has_full_lesson ? "2.1" : "1.5"
      }, g);

      el("circle", { cx: 14, cy: 19, r: 4.5, fill: pal.dot }, g);

      const title = el("text", {
        x: 24, y: 23, "font-size": "12.5", "font-weight": "700", fill: "#17203a"
      }, g);
      title.textContent = trunc(n.title_zh, 12);

      const sub = el("text", {
        x: 13, y: 42, "font-size": "10.2", fill: "#5b6a8c"
      }, g);
      sub.textContent = trunc(n.title_en, 24);

      if (n.has_full_lesson) {
        const pill = el("rect", { x: NODE_W - 40, y: -9, width: 36, height: 17, rx: 8.5, fill: "#c2410c" }, g);
        const pt = el("text", {
          x: NODE_W - 22, y: 3, "text-anchor": "middle", "font-size": "9.5", "font-weight": "700", fill: "#fff"
        }, g);
        pt.textContent = "详课";
      }
      if (domain === "all") {
        const domColors = { analog: "#b45309", pll: "#0b6bcb", adc: "#15803d", rf: "#c2410c", digital: "#4338ca" };
        const tag = el("text", {
          x: NODE_W - 9, y: NODE_H - 7, "text-anchor": "end", "font-size": "8.4", "font-weight": "700",
          fill: domColors[n.domain] || "#8b98b2"
        }, g);
        tag.textContent = n.domain.toUpperCase();
      }

      const tip = el("title", {}, g);
      tip.textContent = `${n.title_zh} · ${n.title_en} (${n.id})`;

      g.addEventListener("mouseenter", () => {
        const active = new Set([n.id, ...upstream[n.id], ...downstream[n.id]]);
        Object.keys(nodeEls).forEach(id => {
          nodeEls[id].classList.toggle("dimmed", !active.has(id));
        });
        edgeEls.forEach(e => {
          const hit = e.from === n.id || e.to === n.id;
          e.el.classList.toggle("dimmed", !hit);
          if (hit) {
            e.el.setAttribute("stroke", "#c2410c");
            e.el.setAttribute("stroke-width", "2.4");
            e.el.setAttribute("marker-end", "url(#edge-hi)");
          }
        });
        box.setAttribute("stroke-width", "2.6");
      });
      g.addEventListener("mouseleave", () => {
        Object.keys(nodeEls).forEach(id => nodeEls[id].classList.remove("dimmed"));
        edgeEls.forEach(e => {
          e.el.classList.remove("dimmed");
          e.el.setAttribute("stroke", e.type === "soft" ? "#c5d0df" : "#8aa8cc");
          e.el.setAttribute("stroke-width", e.type === "soft" ? "1.3" : "1.7");
          e.el.setAttribute("marker-end", e.type === "soft" ? "url(#edge-soft)" : "url(#edge-hard)");
        });
        box.setAttribute("stroke-width", n.has_full_lesson ? "2.1" : "1.5");
      });
      g.addEventListener("click", ev => {
        if (moved) return;
        ev.stopPropagation();
        onSelect(n.id);
      });
      nodeEls[n.id] = g;
    });

    // Pan & Zoom state
    let scale = 1, tx = 0, ty = 0, dragging = false, moved = false, sx = 0, sy = 0, ox = 0, oy = 0;

    function apply() {
      viewport.setAttribute("transform", `translate(${tx.toFixed(1)},${ty.toFixed(1)}) scale(${scale.toFixed(3)})`);
      if (opts.onZoomChange) opts.onZoomChange(Math.round(scale * 100));
    }

    function fitView() {
      const rect = container.getBoundingClientRect();
      const cw = rect.width || 1000;
      const ch = rect.height || 580;
      const minScale = domain === "all" ? 0.27 : 0.45;
      scale = Math.min(1.02, Math.max(minScale, Math.min(cw / worldW, ch / worldH) * 0.94));
      tx = (cw - worldW * scale) / 2;
      ty = Math.max(12, (ch - worldH * scale) / 2);
      apply();
    }

    container.addEventListener("pointerdown", e => {
      dragging = true;
      moved = false;
      sx = e.clientX;
      sy = e.clientY;
      ox = tx;
      oy = ty;
      container.classList.add("dragging");
    });
    window.addEventListener("pointermove", e => {
      if (!dragging) return;
      const dx = e.clientX - sx;
      const dy = e.clientY - sy;
      if (Math.abs(dx) > 4 || Math.abs(dy) > 4) moved = true;
      tx = ox + dx;
      ty = oy + dy;
      apply();
    });
    window.addEventListener("pointerup", () => {
      if (!dragging) return;
      dragging = false;
      container.classList.remove("dragging");
    });

    container.addEventListener("wheel", e => {
      e.preventDefault();
      const rect = container.getBoundingClientRect();
      const mx = e.clientX - rect.left;
      const my = e.clientY - rect.top;
      const factor = e.deltaY < 0 ? 1.12 : 1 / 1.12;
      const next = Math.min(2.2, Math.max(0.25, scale * factor));
      const ratio = next / scale;
      tx = mx - (mx - tx) * ratio;
      ty = my - (my - ty) * ratio;
      scale = next;
      apply();
    }, { passive: false });

    fitView();

    return {
      zoomIn() {
        const rect = container.getBoundingClientRect();
        const mx = (rect.width || 900) / 2, my = (rect.height || 560) / 2;
        const next = Math.min(2.2, scale * 1.18);
        const r = next / scale;
        tx = mx - (mx - tx) * r; ty = my - (my - ty) * r; scale = next;
        apply();
      },
      zoomOut() {
        const rect = container.getBoundingClientRect();
        const mx = (rect.width || 900) / 2, my = (rect.height || 560) / 2;
        const next = Math.max(0.25, scale / 1.18);
        const r = next / scale;
        tx = mx - (mx - tx) * r; ty = my - (my - ty) * r; scale = next;
        apply();
      },
      reset: fitView,
    };
  }

  window.SiliconGraph = { mount };
})();
