// In-site lesson renderer + instant grading + slide-over micro-slice drawer
(function () {
  const M = window.SiliconMath;

  function renderRichText(text) {
    return M.format(text);
  }

  function renderBodyBlocks(lines) {
    let html = "";
    let listTag = null;
    function closeList() {
      if (listTag) { html += `</${listTag}>`; listTag = null; }
    }
    (lines || []).forEach(line => {
      const s = String(line).trim();
      if (!s) { closeList(); return; }
      if (s.startsWith("- ")) {
        if (listTag !== "ul") { closeList(); html += "<ul>"; listTag = "ul"; }
        html += `<li>${renderRichText(s.slice(2))}</li>`;
      } else if (/^\d+\.\s+/.test(s)) {
        if (listTag !== "ol") { closeList(); html += "<ol>"; listTag = "ol"; }
        html += `<li>${renderRichText(s.replace(/^\d+\.\s+/, ""))}</li>`;
      } else {
        closeList();
        html += `<p>${renderRichText(s)}</p>`;
      }
    });
    closeList();
    return html;
  }

  function ensureDrawer() {
    let backdrop = document.getElementById("sp-drawer-backdrop");
    let drawer = document.getElementById("sp-drawer");
    if (!backdrop) {
      backdrop = document.createElement("div");
      backdrop.id = "sp-drawer-backdrop";
      backdrop.className = "drawer-backdrop";
      document.body.appendChild(backdrop);
    }
    if (!drawer) {
      drawer = document.createElement("aside");
      drawer.id = "sp-drawer";
      drawer.className = "drawer";
      drawer.setAttribute("role", "dialog");
      drawer.setAttribute("aria-modal", "true");
      drawer.innerHTML = `
        <div class="drawer-head">
          <div>
            <div class="sub" id="sp-drawer-sub">前置微切片</div>
            <h2 id="sp-drawer-title"></h2>
          </div>
          <button class="drawer-close" id="sp-drawer-close" aria-label="关闭">×</button>
        </div>
        <div class="drawer-body" id="sp-drawer-body"></div>
      `;
      document.body.appendChild(drawer);
      const close = () => closeMicroDrawer();
      backdrop.addEventListener("click", close);
      drawer.querySelector("#sp-drawer-close").addEventListener("click", close);
      document.addEventListener("keydown", e => {
        if (e.key === "Escape") closeMicroDrawer();
      });
    }
    return { backdrop, drawer };
  }

  function closeMicroDrawer() {
    const backdrop = document.getElementById("sp-drawer-backdrop");
    const drawer = document.getElementById("sp-drawer");
    if (backdrop) backdrop.classList.remove("open");
    if (drawer) drawer.classList.remove("open");
  }

  function openMicroDrawer(microId, ctx) {
    const { backdrop, drawer } = ensureDrawer();
    const zh = ctx.lessons.zhMicro[microId];
    const card = ctx.lessons.microCards[microId];
    const meta = ctx.byId[microId];
    if (!zh && !card && !meta) return;

    const titleEl = drawer.querySelector("#sp-drawer-title");
    const subEl = drawer.querySelector("#sp-drawer-sub");
    const bodyEl = drawer.querySelector("#sp-drawer-body");

    const titleZh = (zh && zh.title_zh) || (card && card.title_zh) || (meta && meta.title_zh) || microId;
    const titleEn = (zh && zh.title_en) || (card && card.title_en) || (meta && meta.title_en) || "";
    const mins = (zh && zh.minutes) || (card && card.minutes) || (meta && meta.minutes) || 5;
    const isMastered = ctx.isMicroMastered(microId);

    subEl.textContent = `微切片补齐 · 约 ${mins} 分钟 · ${isMastered ? "已掌握 ✓" : "即学即用"}`;
    titleEl.textContent = `${titleZh}`;

    let html = `<p class="muted" style="margin-top:0;font-size:13px">${M.esc(titleEn)} · <code>${M.esc(microId)}</code></p>`;

    if (zh) {
      html += `
        <div class="drawer-block"><h3>直觉 Intuition</h3><p>${renderRichText(zh.intuition)}</p></div>
        <div class="drawer-block"><h3>模型 Model</h3><p>${renderRichText(zh.model)}</p></div>
        <div class="drawer-block worked-box" style="margin:12px 0"><div class="wtitle">算例</div><p style="margin:0">${renderRichText(zh.example)}</p></div>
        <div class="drawer-block callout" style="margin:12px 0"><b class="ctitle">易错陷阱</b><p style="margin:0">${renderRichText(zh.misconception)}</p></div>
        <div class="drawer-block"><h3>它会卡住哪里</h3><p>${renderRichText(zh.where_it_bites)}</p></div>
      `;
      if (zh.quiz) {
        const q = zh.quiz;
        html += `<div class="drawer-block"><h3 style="margin-bottom:8px">过关微自测</h3>
          <div class="quiz-card" id="micro-quiz-card">
            <p class="quiz-prompt">${renderRichText(q.prompt)}</p>`;
        if (q.type === "mcq") {
          html += `<div class="quiz-opts">` + q.options.map((opt, idx) =>
            `<label class="quiz-opt"><input type="radio" name="micro-q" value="${idx}"><span>${renderRichText(opt)}</span></label>`
          ).join("") + `</div>`;
        } else {
          html += `<div class="quiz-num-row">
            <input type="number" step="any" class="quiz-num-input" id="micro-num-in" placeholder="输入数值">
            <span class="muted">${M.esc(q.unit || "")}</span>
          </div>`;
        }
        html += `<div style="margin-top:10px"><button class="btn btn-accent btn-sm" id="micro-check-btn">提交判分</button></div>
            <div class="quiz-fb" id="micro-quiz-fb"></div>
          </div></div>`;
      }
    } else if (card) {
      html += `<div class="callout" style="margin-top:0"><b class="ctitle">站内微切片卡（中文精修版撰写中）</b>
        <p style="margin:0;font-size:13.5px">以下内容已从仓库节点直接加载，无需跳转 GitHub。</p></div>`;
      const labels = [
        ["intuition", "直觉 Intuition"],
        ["model", "模型 Model"],
        ["worked_example", "算例 Worked example"],
        ["misconceptions", "常见误区 Misconceptions"],
        ["where_it_bites", "工程影响 Where it bites"],
      ];
      labels.forEach(([k, label]) => {
        if (card.sections && card.sections[k]) {
          html += `<div class="drawer-block"><h3>${label}</h3><p>${renderRichText(card.sections[k])}</p></div>`;
        }
      });
      if (card.checkpoint) {
        html += `<div class="quiz-card"><p class="quiz-prompt">自测：${renderRichText(card.checkpoint.q)}</p>
          <button class="btn btn-ghost btn-sm" id="micro-reveal-btn">查看参考答案</button>
          <div id="micro-ref-ans" style="display:none;margin-top:8px">
            <p class="quiz-fb ok" style="margin:0 0 8px">${renderRichText(card.checkpoint.a || "对照上方模型自查")}</p>
            <button class="btn btn-accent btn-sm" id="micro-mark-ok">答对了，标记已会</button>
            <button class="btn btn-ghost btn-sm" id="micro-mark-rev">加入复习队列</button>
          </div></div>`;
      }
    } else {
      html += `<p class="muted">该微切片内容正在补充。</p>`;
    }

    bodyEl.innerHTML = html;
    M.upgradeKatex(bodyEl);

    if (zh && zh.quiz) {
      const q = zh.quiz;
      bodyEl.querySelector("#micro-check-btn").addEventListener("click", () => {
        const cardEl = bodyEl.querySelector("#micro-quiz-card");
        const fb = bodyEl.querySelector("#micro-quiz-fb");
        let ok = false;
        if (q.type === "mcq") {
          const picked = bodyEl.querySelector('input[name="micro-q"]:checked');
          if (!picked) { fb.textContent = "请先选择一个选项。"; fb.className = "quiz-fb bad"; return; }
          ok = Number(picked.value) === q.answer;
        } else {
          const val = parseFloat(bodyEl.querySelector("#micro-num-in").value);
          if (!Number.isFinite(val)) { fb.textContent = "请输入有效数值。"; fb.className = "quiz-fb bad"; return; }
          ok = Math.abs(val - q.answer) <= (q.tolerance || 0.5);
        }
        cardEl.classList.toggle("correct", ok);
        cardEl.classList.toggle("wrong", !ok);
        fb.className = "quiz-fb " + (ok ? "ok" : "bad");
        fb.innerHTML = (ok ? "✓ 回答正确！该微切片已标记为掌握。" : "✗ 还差一点，看看解析再试一次：") + " " + renderRichText(q.explanation);
        M.upgradeKatex(fb);
        if (ok) {
          ctx.markMicroMastered(microId);
          subEl.textContent = `微切片补齐 · 约 ${mins} 分钟 · 已掌握 ✓`;
        } else {
          ctx.enqueueReview(microId, false);
        }
      });
    } else if (card && card.checkpoint) {
      const revBtn = bodyEl.querySelector("#micro-reveal-btn");
      if (revBtn) {
        revBtn.addEventListener("click", () => {
          bodyEl.querySelector("#micro-ref-ans").style.display = "block";
        });
        bodyEl.querySelector("#micro-mark-ok").addEventListener("click", () => {
          ctx.markMicroMastered(microId);
          subEl.textContent = `微切片补齐 · 约 ${mins} 分钟 · 已掌握 ✓`;
        });
        bodyEl.querySelector("#micro-mark-rev").addEventListener("click", () => {
          ctx.enqueueReview(microId, false);
          subEl.textContent = `已加入 1/3/7/21 天间隔复习`;
        });
      }
    }

    backdrop.classList.add("open");
    drawer.classList.add("open");
  }

  function renderMicroPills(microIds, ctx) {
    if (!microIds.length) return "";
    const pills = microIds.map(id => {
      const m = ctx.byId[id];
      const zh = ctx.lessons.zhMicro[id];
      const title = (zh && zh.title_zh) || (m && m.title_zh) || id;
      const mins = (zh && zh.minutes) || (m && m.minutes) || 5;
      const done = ctx.isMicroMastered(id);
      return `<button type="button" class="micro-pill ${done ? "mastered" : ""}" data-micro="${M.esc(id)}">
        <span class="dot ${done ? "mastered" : ""}"></span>
        <span>${M.esc(title)}</span>
        <span class="min">${mins} min</span>
      </button>`;
    }).join("");
    return `<div class="micro-strip">
      <div class="micro-strip-title">
        本课内嵌前置微切片（点击直接侧栏补齐，不用跳去学整门课）
        <span>共 ${microIds.length} 片 · 3–8 分钟/片</span>
      </div>
      <div class="micro-pills">${pills}</div>
    </div>`;
  }

  function renderFullLesson(container, lesson, nodeMeta, ctx) {
    const status = ctx.getNodeStatus(lesson.id);
    const statusLabel = status === "mastered" ? "已掌握" : (status === "learning" ? "学习中" : "未学");
    const statusCls = status === "mastered" ? "badge-ok" : "badge-warn";

    // Soft-unlock prerequisite check
    const missingPrereqs = (nodeMeta.prereqs || [])
      .filter(p => p.type === "hard" && ctx.getNodeStatus(p.id) !== "mastered");
    const prereqBanner = missingPrereqs.length
      ? `<div class="prereq-banner">
          <b>提示（软解锁，可自由继续阅读）：</b>以下前置概念尚未通过判分验证，建议顺手点开补齐：
          <div class="prereq-chips">${missingPrereqs.map(p => {
            const target = ctx.byId[p.id];
            return `<a class="chip-link" href="#lesson/${M.esc(p.id)}">${M.esc(target ? target.title_zh : p.id)}</a>`;
          }).join("")}</div>
        </div>`
      : "";

    const ba = lesson.book_anchor;
    const anchorHtml = ba
      ? `<div class="book-anchor-bar">
          <span>📖 同源教材锚点：<b>${M.esc(ba.volume)}</b> · ${M.esc(ba.chapter)}（第 ${ba.page} 页）</span>
          <a class="btn btn-ghost btn-sm" href="${M.esc(ba.pdf)}#page=${ba.page}" target="_blank" rel="noopener">打开对应 PDF</a>
        </div>`
      : "";

    let sectionsHtml = "";
    lesson.sections.forEach(sec => {
      sectionsHtml += `<section class="lesson-section"><h2>${M.esc(sec.heading)}</h2>`;
      if (sec.body) sectionsHtml += renderBodyBlocks(sec.body);
      if (sec.figures && sec.figures.length) {
        sectionsHtml += `<div class="fig-grid">` + sec.figures.map(f =>
          `<figure class="fig-card"><img src="${M.esc(f.src)}" alt="${M.esc(f.caption)}"><figcaption>${renderRichText(f.caption)}</figcaption></figure>`
        ).join("") + `</div>`;
      }
      if (sec.anim_slot) {
        sectionsHtml += `<div class="anim-host" id="anim-${M.esc(sec.anim_slot.id)}" data-anim-id="${M.esc(sec.anim_slot.id)}" data-anim-title="${M.esc(sec.anim_slot.title)}" data-anim-desc="${M.esc(sec.anim_slot.description)}">
          <div class="anim-slot">
            <div class="anim-badge">${M.esc(sec.anim_slot.milestone)} 动画</div>
            <div><h3>${M.esc(sec.anim_slot.title)}</h3><p>${M.esc(sec.anim_slot.description)}</p></div>
          </div>
        </div>`;
      }
      if (sec.callout) {
        sectionsHtml += `<div class="callout"><b class="ctitle">${M.esc(sec.callout.title)}</b><p style="margin:0">${renderRichText(sec.callout.text)}</p></div>`;
      }
      if (sec.worked_example) {
        const w = sec.worked_example;
        sectionsHtml += `<div class="worked-box">
          <div class="wtitle">${M.esc(w.title)}</div>
          <p><b>题目：</b>${renderRichText(w.problem)}</p>
          <p><b>解：</b>${renderRichText(w.solution)}</p>
          <div class="wremark"><b>工程点评：</b>${renderRichText(w.remark)}</div>
        </div>`;
      }
      if (sec.items && sec.items.length) {
        sectionsHtml += sec.items.map(it =>
          `<div class="bait-item"><div class="bait-q">误区：${renderRichText(it.bait)}</div><div class="bait-a"><b>纠偏：</b>${renderRichText(it.truth)}</div></div>`
        ).join("");
      }
      sectionsHtml += `</section>`;
    });

    const symRows = (lesson.symbols || []).map(s =>
      `<tr><td><code>${M.esc(s.symbol)}</code></td><td>${M.esc(s.meaning)}</td><td>${M.esc(s.unit)}</td></tr>`
    ).join("");

    const quizHtml = lesson.quiz.map((q, qi) => {
      let inputHtml = "";
      if (q.type === "mcq") {
        inputHtml = `<div class="quiz-opts">` + q.options.map((opt, oi) =>
          `<label class="quiz-opt"><input type="radio" name="lq-${qi}" value="${oi}"><span>${renderRichText(opt)}</span></label>`
        ).join("") + `</div>`;
      } else {
        inputHtml = `<div class="quiz-num-row">
          <input type="number" step="any" class="quiz-num-input" id="lq-num-${qi}" placeholder="输入数值">
          <span class="muted">${M.esc(q.unit || "")}</span>
        </div>`;
      }
      return `<div class="quiz-card" id="lq-card-${qi}">
        <p class="quiz-prompt">${qi + 1}. ${renderRichText(q.prompt)}</p>
        ${inputHtml}
        <div class="quiz-fb" id="lq-fb-${qi}"></div>
      </div>`;
    }).join("");

    const nextLinks = (lesson.next_ids || []).map(nid => {
      const target = ctx.byId[nid];
      return `<a class="btn btn-accent btn-sm" href="#lesson/${M.esc(nid)}">下一站：${M.esc(target ? target.title_zh : nid)} →</a>`;
    }).join("");

    // Merge declared micro_ids with serves-matched micro-nodes (preserving order & deduping)
    const microSet = new Set(lesson.micro_ids || []);
    ctx.data.micro.forEach(m => {
      if ((m.serves || []).includes(lesson.id)) microSet.add(m.id);
    });
    const mergedMicroIds = Array.from(microSet);

    // Pull evidence anchors from machine layer nodeCards
    const nc = ctx.lessons.nodeCards[lesson.id];
    const hasClaims = Boolean(nc && nc.claims && nc.claims.length);
    const baseNum = (lesson.sections || []).length + 1;
    const symNum = baseNum;
    const claimsNum = baseNum + 1;
    const quizNum = baseNum + (hasClaims ? 2 : 1);
    const claimsHtml = hasClaims
      ? `<section class="lesson-section">
          <h2>${claimsNum}. 证据锚点（Evidence Anchors）</h2>
          <ul style="font-size:13.8px;color:var(--ink-soft)">${nc.claims.map(c =>
            `<li>${M.esc(c.text)} <span class="muted">${(c.evidence_refs || []).map(r => `<code>${M.esc(r)}</code>`).join(" ")}</span></li>`
          ).join("")}</ul>
        </section>`
      : "";

    container.innerHTML = `<div class="lesson-wrap">
      <div class="lesson-crumb">
        <a href="#home">← 首页</a>
        <span><a href="#graph?domain=${M.esc(lesson.domain)}">在图谱中查看</a> · <code>${M.esc(lesson.id)}</code></span>
      </div>
      <div class="lesson-hero">
        <div class="lesson-tags">
          <span class="badge badge-full">中文互动详课</span>
          <span class="badge badge-stage">Stage ${lesson.stage}</span>
          <span class="badge ${statusCls}" id="lesson-status-badge"><span class="dot ${status}"></span>${statusLabel}</span>
          <span class="badge badge-draft">约 ${lesson.reading_minutes} min · 草稿待人工终审</span>
        </div>
        <h1>${M.esc(lesson.title_zh)}</h1>
        <p class="lesson-en">${M.esc(lesson.title_en)}</p>
        ${anchorHtml}
      </div>
      ${prereqBanner}
      ${renderMicroPills(mergedMicroIds, ctx)}
      ${sectionsHtml}
      <section class="lesson-section">
        <h2>${symNum}. 本课符号速查</h2>
        <table class="sym-table"><thead><tr><th>符号</th><th>含义</th><th>单位</th></tr></thead><tbody>${symRows}</tbody></table>
      </section>
      ${claimsHtml}
      <section class="lesson-section" id="quiz-section">
        <h2>${quizNum}. 即时判分过关测试（通过 ≥ ${lesson.pass_score}/${lesson.quiz.length} 题解锁掌握态）</h2>
        ${quizHtml}
        <div style="margin-top:14px;display:flex;gap:10px;flex-wrap:wrap;align-items:center">
          <button class="btn btn-primary" id="lesson-grade-btn">提交全部并判分</button>
          <span class="muted" style="font-size:13px">不靠自报“学完了”，答对才点亮图谱绿色“已掌握”并入间隔复习队列。</span>
        </div>
        <div class="quiz-summary" id="lesson-quiz-summary"></div>
        <div class="next-steps" id="lesson-next-steps">
          <a class="btn btn-ghost btn-sm" href="#graph?domain=${M.esc(lesson.domain)}">返回知识图谱</a>
          ${status === "mastered" ? nextLinks : ""}
        </div>
      </section>
    </div>`;

    container.querySelectorAll("[data-micro]").forEach(btn => {
      btn.addEventListener("click", () => openMicroDrawer(btn.getAttribute("data-micro"), ctx));
    });

    if (window.SiliconAnimations) {
      container.querySelectorAll("[data-anim-id]").forEach(el => {
        window.SiliconAnimations.mount(el, el.getAttribute("data-anim-id"), {
          title: el.getAttribute("data-anim-title"),
          description: el.getAttribute("data-anim-desc"),
        });
      });
    }

    container.querySelector("#lesson-grade-btn").addEventListener("click", () => {
      let score = 0;
      lesson.quiz.forEach((q, qi) => {
        const cardEl = container.querySelector(`#lq-card-${qi}`);
        const fbEl = container.querySelector(`#lq-fb-${qi}`);
        let ok = false;
        let answered = false;
        if (q.type === "mcq") {
          const picked = container.querySelector(`input[name="lq-${qi}"]:checked`);
          if (picked) { answered = true; ok = Number(picked.value) === q.answer; }
        } else {
          const val = parseFloat(container.querySelector(`#lq-num-${qi}`).value);
          if (Number.isFinite(val)) { answered = true; ok = Math.abs(val - q.answer) <= (q.tolerance || 0.5); }
        }
        cardEl.classList.toggle("correct", ok);
        cardEl.classList.toggle("wrong", !ok);
        if (ok) {
          score++;
          fbEl.className = "quiz-fb ok";
          fbEl.innerHTML = "✓ 正确。" + renderRichText(q.explanation);
        } else {
          fbEl.className = "quiz-fb bad";
          fbEl.innerHTML = (answered ? "✗ 有误。" : "✗ 未作答。") + renderRichText(q.explanation);
        }
        M.upgradeKatex(fbEl);
      });

      const passed = score >= lesson.pass_score;
      const sumEl = container.querySelector("#lesson-quiz-summary");
      sumEl.className = "quiz-summary show " + (passed ? "pass" : "fail");
      if (passed) {
        ctx.markNodeMastered(lesson.id);
        sumEl.innerHTML = `🎉 恭喜过关！得分 ${score}/${lesson.quiz.length}。本节点已点亮为「已掌握」并排入 1/3/7/21 天间隔复习队列。`;
        const badge = container.querySelector("#lesson-status-badge");
        badge.className = "badge badge-ok";
        badge.innerHTML = '<span class="dot mastered"></span>已掌握';
        container.querySelector("#lesson-next-steps").innerHTML =
          `<a class="btn btn-ghost btn-sm" href="#graph?domain=${M.esc(lesson.domain)}">返回知识图谱</a>` + nextLinks;
      } else {
        ctx.enqueueReview(lesson.id, false);
        sumEl.innerHTML = `当前得分 ${score}/${lesson.quiz.length}（需至少 ${lesson.pass_score} 题通过）。可回看上方解析再试一次，本节已加入待复习队列。`;
      }
    });

    M.upgradeKatex(container);
  }

  function renderCardFallback(container, nodeMeta, card, ctx) {
    const status = ctx.getNodeStatus(nodeMeta.id);
    const statusLabel = status === "mastered" ? "已掌握" : (status === "learning" ? "学习中" : "未学");
    const statusCls = status === "mastered" ? "badge-ok" : "badge-warn";
    const servingMicro = ctx.data.micro
      .filter(m => (m.serves || []).includes(nodeMeta.id))
      .map(m => m.id);

    const prereqs = (nodeMeta.prereqs || []).map(p => {
      const target = ctx.byId[p.id];
      return `<a class="chip-link" href="#lesson/${M.esc(p.id)}">${M.esc(target ? target.title_zh : p.id)}</a>`;
    }).join("");

    const labels = [
      ["intuition", "直觉 Intuition"],
      ["model", "核心模型 Model"],
      ["worked_example", "算例 Worked example"],
      ["misconceptions", "常见误区 Misconceptions"],
      ["frontier", "前沿延展 Frontier"],
    ];
    let bodyHtml = "";
    if (card && card.sections) {
      labels.forEach(([k, label]) => {
        if (card.sections[k]) {
          bodyHtml += `<section class="lesson-section"><h2>${label}</h2><p>${renderRichText(card.sections[k])}</p></section>`;
        }
      });
    }

    const symRows = ((card && card.symbols) || nodeMeta.symbols || []).map(s =>
      `<tr><td><code>${M.esc(s.symbol)}</code></td><td>${M.esc(s.meaning)}</td><td>${M.esc(s.unit)}</td></tr>`
    ).join("");

    const cp = card && card.checkpoint;
    const cpHtml = cp
      ? `<section class="lesson-section"><h2>自检问题 Checkpoint</h2>
          <p class="quiz-prompt">${renderRichText(cp.q)}</p>
          <p class="muted" style="font-size:13.5px">该节点中文互动详课按路线图持续扩充中；当前可先将本节点加入 1/3/7/21 天间隔复习队列。</p>
          <button class="btn btn-accent btn-sm" id="card-add-review">加入间隔复习队列</button>
          <span id="card-rev-msg" class="muted" style="margin-left:8px;font-size:13px"></span>
        </section>`
      : "";

    const ba = nodeMeta.book_anchor;
    const anchorHtml = ba
      ? `<div class="book-anchor-bar" style="margin-bottom:12px">
          <span>📖 同源教材锚点：<b>${M.esc(ba.volume)}</b> · ${M.esc(ba.chapter)}（第 ${ba.page} 页）</span>
          <a class="btn btn-ghost btn-sm" href="${M.esc(ba.pdf)}#page=${ba.page}" target="_blank" rel="noopener">打开对应 PDF</a>
        </div>`
      : "";

    container.innerHTML = `<div class="lesson-wrap">
      <div class="lesson-crumb">
        <a href="#home">← 首页</a>
        <span><a href="#graph?domain=${M.esc(nodeMeta.domain)}">在图谱中查看</a> · <code>${M.esc(nodeMeta.id)}</code></span>
      </div>
      <div class="lesson-hero">
        <div class="lesson-tags">
          <span class="badge badge-card">结构化节点卡 · 详课编写中</span>
          <span class="badge badge-stage">Stage ${nodeMeta.stage}</span>
          <span class="badge ${statusCls}"><span class="dot ${status}"></span>${statusLabel}</span>
          <span class="badge badge-draft">${M.esc(nodeMeta.status)}</span>
        </div>
        <h1>${M.esc(nodeMeta.title_zh)}</h1>
        <p class="lesson-en">${M.esc(nodeMeta.title_en)}</p>
        ${anchorHtml}
        <div class="callout" style="margin:0"><b class="ctitle">站内直读（无需跳 GitHub）</b>
          <p style="margin:0;font-size:13.5px">该节点中文互动详课按路线图持续扩充中；你也可以直接翻阅 <a href="book/siliconpath-pll-book.pdf" target="_blank" rel="noopener">PLL 卷 PDF 草稿</a> 对应章节，或先去 <a href="#animations">动画实验室</a> 体验实时物理仿真。</p>
        </div>
        ${prereqs ? `<div style="margin-top:12px;font-size:13px;color:var(--muted)">前置节点：</div><div class="prereq-chips">${prereqs}</div>` : ""}
      </div>
      ${renderMicroPills(servingMicro, ctx)}
      ${bodyHtml}
      ${symRows ? `<section class="lesson-section"><h2>符号表</h2><table class="sym-table"><thead><tr><th>符号</th><th>含义</th><th>单位</th></tr></thead><tbody>${symRows}</tbody></table></section>` : ""}
      ${cpHtml}
    </div>`;

    container.querySelectorAll("[data-micro]").forEach(btn => {
      btn.addEventListener("click", () => openMicroDrawer(btn.getAttribute("data-micro"), ctx));
    });

    if (window.SiliconAnimations) {
      container.querySelectorAll("[data-anim-id]").forEach(el => {
        window.SiliconAnimations.mount(el, el.getAttribute("data-anim-id"), {
          title: el.getAttribute("data-anim-title"),
          description: el.getAttribute("data-anim-desc"),
        });
      });
    }
    const revBtn = container.querySelector("#card-add-review");
    if (revBtn) {
      revBtn.addEventListener("click", () => {
        ctx.enqueueReview(nodeMeta.id, false);
        container.querySelector("#card-rev-msg").textContent = "✓ 已加入复习队列";
      });
    }
    M.upgradeKatex(container);
  }

  function render(container, nodeId, ctx, microParam) {
    const nodeMeta = ctx.byId[nodeId];
    if (!nodeMeta || !nodeMeta.stage && nodeMeta.stage !== 0) {
      container.innerHTML = `<div class="panel"><h2>未找到节点</h2><p>找不到 <code>${M.esc(nodeId)}</code>。</p><a class="btn btn-primary btn-sm" href="#home">返回首页</a></div>`;
      return;
    }
    ctx.markNodeLearning(nodeId);
    const full = ctx.lessons.fullLessons[nodeId];
    if (full) {
      renderFullLesson(container, full, nodeMeta, ctx);
    } else {
      renderCardFallback(container, nodeMeta, ctx.lessons.nodeCards[nodeId], ctx);
    }
    if (microParam) {
      setTimeout(() => openMicroDrawer(microParam, ctx), 30);
    }
  }

  window.SiliconLesson = { render, openMicroDrawer, closeMicroDrawer };
})();
