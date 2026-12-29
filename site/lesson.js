// In-site paged & full-scroll lesson renderer + instant grading + slide-over micro-slice drawer
(function () {
  const M = window.SiliconMath;

  function renderRichText(text) {
    return M.format(text);
  }

  function i18n() {
    return window.SiliconI18n || {
      isEn: () => false,
      t: (zh) => zh,
      titleOf: (x) => (x && (x.title_zh || x.title_en || x.id)) || "",
      subTitleOf: (x) => (x && x.title_en) || "",
      domainInfo: (k) => ({ vol: "", name: String(k || "").toUpperCase(), label: String(k || ""), desc: "" }),
    };
  }

  let tocObserver = null;
  let keyHandler = null;

  function loadViewMode() {
    try { return localStorage.getItem("siliconpath-lesson-mode") || "paged"; }
    catch (e) { return "paged"; }
  }
  function saveViewMode(mode) {
    try { localStorage.setItem("siliconpath-lesson-mode", mode); } catch (e) {}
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
          <button class="drawer-close" id="sp-drawer-close" aria-label="Close">×</button>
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
    const I = i18n();
    const { backdrop, drawer } = ensureDrawer();
    const zh = ctx.lessons.zhMicro[microId];
    const card = ctx.lessons.microCards[microId];
    const meta = ctx.byId[microId];
    if (!zh && !card && !meta) return;

    const titleEl = drawer.querySelector("#sp-drawer-title");
    const subEl = drawer.querySelector("#sp-drawer-sub");
    const bodyEl = drawer.querySelector("#sp-drawer-body");
    const closeBtn = drawer.querySelector("#sp-drawer-close");
    if (closeBtn) closeBtn.setAttribute("aria-label", I.t("关闭", "Close"));

    const titlePrimary = I.isEn()
      ? ((card && card.title_en) || (zh && zh.title_en) || (meta && meta.title_en) || microId)
      : ((zh && zh.title_zh) || (card && card.title_zh) || (meta && meta.title_zh) || microId);
    const titleSecondary = I.isEn()
      ? ((zh && zh.title_zh) || (meta && meta.title_zh) || "")
      : ((zh && zh.title_en) || (card && card.title_en) || (meta && meta.title_en) || "");
    const mins = (zh && zh.minutes) || (card && card.minutes) || (meta && meta.minutes) || 5;
    const isMastered = ctx.isMicroMastered(microId);

    subEl.textContent = I.t(
      `微切片补齐 · 约 ${mins} 分钟 · ${isMastered ? "已掌握 ✓" : "即学即用"}`,
      `Micro-Slice · ~${mins} min · ${isMastered ? "Mastered ✓" : "Just-in-Time"}`
    );
    titleEl.textContent = titlePrimary;

    let html = `<p class="muted" style="margin-top:0;font-size:13px">${M.esc(titleSecondary)}</p>`;

    // In EN mode, show the native English sections from content/foundations/*.md when available!
    if (I.isEn() && card && card.sections) {
      const labels = [
        ["intuition", "Intuition"],
        ["model", "Model"],
        ["worked_example", "Worked Example"],
        ["misconceptions", "Misconceptions"],
        ["where_it_bites", "Where It Bites"],
      ];
      labels.forEach(([k, label]) => {
        if (card.sections[k]) {
          html += `<div class="drawer-block"><h3>${label}</h3><p>${renderRichText(card.sections[k])}</p></div>`;
        }
      });
      if (card.checkpoint) {
        html += `<div class="quiz-card"><p class="quiz-prompt">Checkpoint: ${renderRichText(card.checkpoint.q)}</p>
          <button class="btn btn-ghost btn-sm" id="micro-reveal-btn">Show Reference Answer</button>
          <div id="micro-ref-ans" style="display:none;margin-top:10px">
            <p class="quiz-fb ok" style="margin:0 0 10px">${renderRichText(card.checkpoint.a || "Verify against the model above.")}</p>
            <button class="btn btn-accent btn-sm" id="micro-mark-ok">Got It — Mark Mastered</button>
            <button class="btn btn-ghost btn-sm" id="micro-mark-rev">Add to Spaced Review</button>
          </div></div>`;
      }
    } else if (zh) {
      html += `
        <div class="drawer-block"><h3>${I.t("物理直觉", "Intuition")}</h3><p>${renderRichText(zh.intuition)}</p></div>
        <div class="drawer-block"><h3>${I.t("核心关系", "Model")}</h3><p>${renderRichText(zh.model)}</p></div>
        <div class="drawer-block worked-box" style="margin:16px 0"><div class="wtitle">${I.t("快速算例", "Worked Example")}</div><p style="margin:0">${renderRichText(zh.example)}</p></div>
        <div class="drawer-block callout" style="margin:16px 0"><b class="ctitle">${I.t("易错陷阱", "Common Pitfall")}</b><p style="margin:0">${renderRichText(zh.misconception)}</p></div>
        <div class="drawer-block"><h3>${I.t("工程落点", "Where It Bites")}</h3><p>${renderRichText(zh.where_it_bites)}</p></div>
      `;
      if (zh.quiz) {
        const q = zh.quiz;
        html += `<div class="drawer-block"><h3 style="margin-bottom:8px">${I.t("过关微自测", "Quick Check")}</h3>
          <div class="quiz-card" id="micro-quiz-card">
            <p class="quiz-prompt">${renderRichText(q.prompt)}</p>`;
        if (q.type === "mcq") {
          html += `<div class="quiz-opts">` + q.options.map((opt, idx) =>
            `<label class="quiz-opt"><input type="radio" name="micro-q" value="${idx}"><span>${renderRichText(opt)}</span></label>`
          ).join("") + `</div>`;
        } else {
          html += `<div class="quiz-num-row">
            <input type="number" step="any" class="quiz-num-input" id="micro-num-in" placeholder="${I.t("输入数值", "Enter value")}">
            <span class="muted">${M.esc(q.unit || "")}</span>
          </div>`;
        }
        html += `<div style="margin-top:12px"><button class="btn btn-accent btn-sm" id="micro-check-btn">${I.t("提交判分", "Check Answer")}</button></div>
            <div class="quiz-fb" id="micro-quiz-fb"></div>
          </div></div>`;
      }
    } else if (card) {
      const labels = [
        ["intuition", I.t("物理直觉", "Intuition")],
        ["model", I.t("核心模型", "Model")],
        ["worked_example", I.t("工程算例", "Worked Example")],
        ["misconceptions", I.t("常见误区", "Misconceptions")],
        ["where_it_bites", I.t("工程影响", "Where It Bites")],
      ];
      labels.forEach(([k, label]) => {
        if (card.sections && card.sections[k]) {
          html += `<div class="drawer-block"><h3>${label}</h3><p>${renderRichText(card.sections[k])}</p></div>`;
        }
      });
      if (card.checkpoint) {
        html += `<div class="quiz-card"><p class="quiz-prompt">${I.t("自测：", "Check: ")}${renderRichText(card.checkpoint.q)}</p>
          <button class="btn btn-ghost btn-sm" id="micro-reveal-btn">${I.t("查看参考答案", "Show Answer")}</button>
          <div id="micro-ref-ans" style="display:none;margin-top:10px">
            <p class="quiz-fb ok" style="margin:0 0 10px">${renderRichText(card.checkpoint.a || I.t("对照上方模型自查", "Check against the model above"))}</p>
            <button class="btn btn-accent btn-sm" id="micro-mark-ok">${I.t("答对了，标记已掌握", "Mark Mastered")}</button>
            <button class="btn btn-ghost btn-sm" id="micro-mark-rev">${I.t("加入复习队列", "Add to Review")}</button>
          </div></div>`;
      }
    } else {
      html += `<p class="muted">${I.t("暂无微切片详情。", "No micro-slice details yet.")}</p>`;
    }

    bodyEl.innerHTML = html;
    M.upgradeKatex(bodyEl);

    const checkBtn = bodyEl.querySelector("#micro-check-btn");
    if (checkBtn && zh && zh.quiz) {
      const q = zh.quiz;
      checkBtn.addEventListener("click", () => {
        const cardEl = bodyEl.querySelector("#micro-quiz-card");
        const fb = bodyEl.querySelector("#micro-quiz-fb");
        let ok = false;
        if (q.type === "mcq") {
          const picked = bodyEl.querySelector('input[name="micro-q"]:checked');
          if (!picked) { fb.textContent = I.t("请先选择一个选项。", "Please select an option."); fb.className = "quiz-fb bad"; return; }
          ok = Number(picked.value) === q.answer;
        } else {
          const val = parseFloat(bodyEl.querySelector("#micro-num-in").value);
          if (!Number.isFinite(val)) { fb.textContent = I.t("请输入有效数值。", "Please enter a valid number."); fb.className = "quiz-fb bad"; return; }
          ok = Math.abs(val - q.answer) <= (q.tolerance || 0.5);
        }
        cardEl.classList.toggle("correct", ok);
        cardEl.classList.toggle("wrong", !ok);
        fb.className = "quiz-fb " + (ok ? "ok" : "bad");
        fb.innerHTML = (ok
          ? I.t("✓ 回答正确！该微切片已标记为掌握。", "✓ Correct! Micro-slice marked Mastered.")
          : I.t("✗ 还差一点，看看解析再试一次：", "✗ Not quite — review the explanation and try again:")) + " " + renderRichText(q.explanation);
        M.upgradeKatex(fb);
        if (ok) {
          ctx.markMicroMastered(microId);
          subEl.textContent = I.t(
            `微切片补齐 · 约 ${mins} 分钟 · 已掌握 ✓`,
            `Micro-Slice · ~${mins} min · Mastered ✓`
          );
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
          subEl.textContent = I.t(
            `微切片补齐 · 约 ${mins} 分钟 · 已掌握 ✓`,
            `Micro-Slice · ~${mins} min · Mastered ✓`
          );
        });
        bodyEl.querySelector("#micro-mark-rev").addEventListener("click", () => {
          ctx.enqueueReview(microId, false);
          subEl.textContent = I.t("已加入 1/3/7/21 天间隔复习", "Scheduled for 1/3/7/21-day spaced review");
        });
      }
    }

    backdrop.classList.add("open");
    drawer.classList.add("open");
  }

  // Split dense sections into calm, digestible single-screen pages
  function buildLessonPages(lesson, nc) {
    const I = i18n();
    const pages = [];

    (lesson.sections || []).forEach(sec => {
      const cleanHeading = String(sec.heading || "").replace(/^\s*\d+[.、]\s*/, "");
      const obstacles = sec.obstacles || (sec.obstacle ? [sec.obstacle] : []);
      const hasDeriv = Boolean(sec.derivation && Array.isArray(sec.derivation.steps) && sec.derivation.steps.length);
      const hasWorked = Boolean(sec.worked_example);
      const hasFigsOrAnim = Boolean((sec.figures && sec.figures.length) || sec.anim_slot);

      const splitWorked = hasWorked && (hasDeriv || hasFigsOrAnim);

      let mainHtml = "";
      if (sec.body) mainHtml += renderBodyBlocks(sec.body);
      if (obstacles.length) {
        mainHtml += obstacles.map(ob =>
          `<div class="obstacle-box">
            <div class="ob-q">${renderRichText(ob.q)}</div>
            <div class="ob-a">${renderRichText(ob.a)}</div>
          </div>`
        ).join("");
      }
      if (sec.figures && sec.figures.length) {
        mainHtml += `<div class="fig-grid">` + sec.figures.map(f =>
          `<figure class="fig-card"><img src="${M.esc(f.src)}" alt="${M.esc(f.caption)}"><figcaption>${renderRichText(f.caption)}</figcaption></figure>`
        ).join("") + `</div>`;
      }
      if (sec.anim_slot) {
        mainHtml += `<div class="anim-host" id="anim-${M.esc(sec.anim_slot.id)}" data-anim-id="${M.esc(sec.anim_slot.id)}" data-anim-title="${M.esc(sec.anim_slot.title)}" data-anim-desc="${M.esc(sec.anim_slot.description)}">
          <div class="anim-slot">
            <div class="anim-badge">${I.t("交互仿真", "Interactive Sim")}</div>
            <div><h3>${M.esc(sec.anim_slot.title)}</h3><p>${M.esc(sec.anim_slot.description)}</p></div>
          </div>
        </div>`;
      }
      if (hasDeriv) {
        const d = sec.derivation;
        mainHtml += `<div class="deriv-box">
          <div class="dtitle">${renderRichText(d.title || I.t("慢镜头推导 · 公式是怎么一步步长出来的？", "Step-by-Step Derivation"))}</div>
          <ol class="deriv-steps">${d.steps.map((st, idx) =>
            `<li><span class="dstep-n">${idx + 1}</span><div class="dstep-body">${renderRichText(st)}</div></li>`
          ).join("")}</ol>
          ${d.check ? `<div class="deriv-check"><b>${I.t("极限与量纲自检：", "Sanity Check: ")}</b>${renderRichText(d.check)}</div>` : ""}
        </div>`;
      }
      if (!splitWorked && sec.callout) {
        mainHtml += `<div class="callout"><b class="ctitle">${M.esc(sec.callout.title)}</b><p style="margin:0">${renderRichText(sec.callout.text)}</p></div>`;
      }
      if (!splitWorked && hasWorked) {
        const w = sec.worked_example;
        mainHtml += `<div class="worked-box">
          <div class="wtitle">${M.esc(w.title)}</div>
          <p><b>${I.t("题目：", "Problem: ")}</b>${renderRichText(w.problem)}</p>
          <p><b>${I.t("求解：", "Solution: ")}</b>${renderRichText(w.solution)}</p>
          <div class="wremark"><b>${I.t("工程点评：", "Engineering Note: ")}</b>${renderRichText(w.remark)}</div>
        </div>`;
      }
      if (sec.items && sec.items.length) {
        mainHtml += sec.items.map(it =>
          `<div class="bait-item"><div class="bait-q">${renderRichText(it.bait)}</div><div class="bait-a">${renderRichText(it.truth)}</div></div>`
        ).join("");
      }

      pages.push({
        id: `step-${pages.length}`,
        shortLabel: cleanHeading.length > 14 ? cleanHeading.slice(0, 14) + "…" : cleanHeading,
        heading: cleanHeading,
        kind: "content",
        html: mainHtml,
      });

      if (splitWorked) {
        const w = sec.worked_example;
        let exHtml = `<div class="worked-box worked-standalone">
          <div class="wtitle">${M.esc(w.title)}</div>
          <p><b>${I.t("题目：", "Problem: ")}</b>${renderRichText(w.problem)}</p>
          <p><b>${I.t("求解：", "Solution: ")}</b>${renderRichText(w.solution)}</p>
          <div class="wremark"><b>${I.t("工程点评：", "Engineering Note: ")}</b>${renderRichText(w.remark)}</div>
        </div>`;
        if (sec.callout) {
          exHtml += `<div class="callout"><b class="ctitle">${M.esc(sec.callout.title)}</b><p style="margin:0">${renderRichText(sec.callout.text)}</p></div>`;
        }
        pages.push({
          id: `step-${pages.length}`,
          shortLabel: I.t("工程算例精讲", "Worked Example"),
          heading: I.t("工程算例与量级手算", "Worked Example & Numbers"),
          kind: "example",
          html: exHtml,
        });
      }
    });

    // Final Page: Interactive Quiz + quiet collapsible Symbol & Reference Drawer
    const syms = (I.isEn() && nc && nc.symbols && nc.symbols.length) ? nc.symbols : (lesson.symbols || []);
    const symRows = syms.map(s =>
      `<tr><td><code>${M.esc(s.symbol)}</code></td><td>${M.esc(s.meaning)}</td><td>${M.esc(s.unit)}</td></tr>`
    ).join("");
    const hasClaims = Boolean(nc && nc.claims && nc.claims.length);
    const refDrawerHtml = (symRows || hasClaims)
      ? `<details class="ref-drawer">
          <summary>${I.t(`查阅本课符号速查表${hasClaims ? "与参考出处" : ""}`, `Symbols${hasClaims ? " & Reference Anchors" : ""}`)}</summary>
          <div class="ref-drawer-body">
            ${symRows ? `<table class="sym-table"><thead><tr><th>${I.t("符号", "Symbol")}</th><th>${I.t("物理含义", "Meaning")}</th><th>${I.t("单位", "Unit")}</th></tr></thead><tbody>${symRows}</tbody></table>` : ""}
            ${hasClaims ? `<div class="claims-wrap"><div class="claims-head">${I.t("参考教材与文献锚点", "Reference Anchors")}</div><ul class="claims-list">${nc.claims.map(c =>
              `<li>${M.esc(c.text)} ${(c.evidence_refs || []).map(r => `<code>${M.esc(r)}</code>`).join(" ")}</li>`
            ).join("")}</ul></div>` : ""}
          </div>
        </details>`
      : "";

    const quizCardsHtml = lesson.quiz.map((q, qi) => {
      let inputHtml = "";
      if (q.type === "mcq") {
        inputHtml = `<div class="quiz-opts">` + q.options.map((opt, oi) =>
          `<label class="quiz-opt"><input type="radio" name="lq-${qi}" value="${oi}"><span>${renderRichText(opt)}</span></label>`
        ).join("") + `</div>`;
      } else {
        inputHtml = `<div class="quiz-num-row">
          <input type="number" step="any" class="quiz-num-input" id="lq-num-${qi}" placeholder="${I.t("输入数值", "Enter value")}">
          <span class="muted">${M.esc(q.unit || "")}</span>
        </div>`;
      }
      return `<div class="quiz-card" id="lq-card-${qi}">
        <p class="quiz-prompt"><span class="q-idx">${I.t(`第 ${qi + 1} 题`, `Q${qi + 1}`)}</span>${renderRichText(q.prompt)}</p>
        ${inputHtml}
        <div class="quiz-fb" id="lq-fb-${qi}"></div>
      </div>`;
    }).join("");

    const quizPageHtml = `
      <p class="quiz-sub">${I.t(
        `答对 ${lesson.pass_score} / ${lesson.quiz.length} 题即标记为「已掌握」，并自动排入 1 / 3 / 7 / 21 天间隔复习。`,
        `Score at least ${lesson.pass_score} / ${lesson.quiz.length} to mark Mastered and schedule 1 / 3 / 7 / 21-day spaced review.`
      )}</p>
      ${quizCardsHtml}
      <div class="quiz-actions">
        <button class="btn btn-accent" id="lesson-grade-btn">${I.t("提交并判分", "Submit & Grade")}</button>
      </div>
      <div class="quiz-summary" id="lesson-quiz-summary"></div>
      ${refDrawerHtml}
    `;

    pages.push({
      id: "quiz-section",
      shortLabel: I.t("过关测试", "Quiz"),
      heading: I.t("过关测试", "Checkpoint Quiz"),
      kind: "quiz",
      html: quizPageHtml,
    });

    return pages;
  }

  function renderFullLesson(container, lesson, nodeMeta, ctx) {
    const I = i18n();
    if (tocObserver) { tocObserver.disconnect(); tocObserver = null; }
    if (keyHandler) { document.removeEventListener("keydown", keyHandler); keyHandler = null; }

    const status = ctx.getNodeStatus(lesson.id);
    const statusLabel = status === "mastered"
      ? I.t("已掌握", "Mastered")
      : (status === "learning" ? I.t("学习中", "Learning") : I.t("未学", "Unseen"));
    const statusCls = status === "mastered" ? "badge-ok" : "badge-warn";
    const domInfo = I.domainInfo(lesson.domain);

    const missingPrereqs = (nodeMeta.prereqs || [])
      .filter(p => p.type === "hard" && ctx.getNodeStatus(p.id) !== "mastered");

    const microSet = new Set(lesson.micro_ids || []);
    ctx.data.micro.forEach(m => {
      if ((m.serves || []).includes(lesson.id)) microSet.add(m.id);
    });
    const mergedMicroIds = Array.from(microSet);

    const bookIcon = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="flex:none"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>';
    const ba = lesson.book_anchor;
    const nc = ctx.lessons.nodeCards[lesson.id];
    const pages = buildLessonPages(lesson, nc);
    const nextLinks = (lesson.next_ids || []).map(nid => {
      const target = ctx.byId[nid];
      return `<a class="btn btn-accent btn-sm" href="#lesson/${M.esc(nid)}">${I.t("下一课：", "Next Lesson: ")}${M.esc(I.titleOf(target) || nid)} →</a>`;
    }).join("");

    let viewMode = loadViewMode();
    let curPage = 0;

    const microPillsHtml = mergedMicroIds.map(id => {
      const m = ctx.byId[id];
      const zh = ctx.lessons.zhMicro[id];
      const mc = ctx.lessons.microCards[id];
      const title = I.isEn()
        ? ((mc && mc.title_en) || (zh && zh.title_en) || (m && m.title_en) || id)
        : ((zh && zh.title_zh) || (m && m.title_zh) || id);
      const mins = (zh && zh.minutes) || (m && m.minutes) || 5;
      const done = ctx.isMicroMastered(id);
      return `<button type="button" class="micro-pill ${done ? "mastered" : ""}" data-micro="${M.esc(id)}">
        <span class="dot ${done ? "mastered" : ""}"></span>
        <span>${M.esc(title)}</span>
        <span class="min">${mins}m</span>
      </button>`;
    }).join("");

    const prereqInlineHtml = missingPrereqs.length
      ? `<div class="prereq-inline">${I.t("建议先修：", "Suggested prereq: ")}${missingPrereqs.map(p => {
          const target = ctx.byId[p.id];
          return `<a href="#lesson/${M.esc(p.id)}">${M.esc(I.titleOf(target) || p.id)}</a>`;
        }).join(" · ")}</div>`
      : "";

    const baLabel = ba ? (I.isEn() ? `${domInfo.vol} ${domInfo.name} · p.${ba.page} ↗` : `${ba.volume} · 第 ${ba.page} 页 ↗`) : "";

    container.innerHTML = `<div class="lesson-layout">
      <aside class="lesson-toc" aria-label="${I.t("本课导航", "Lesson navigation")}">
        <div class="toc-title">${I.t("本课进度", "Lesson Progress")}</div>
        ${pages.map((p, idx) =>
          `<button type="button" class="toc-item ${p.kind === "quiz" ? "quiz" : ""}" data-step-idx="${idx}">
            <span class="toc-num">${idx + 1}</span><span>${M.esc(p.heading)}</span>
          </button>`
        ).join("")}
      </aside>

      <article class="lesson-wrap">
        <div class="lesson-topbar">
          <div class="lesson-crumb">
            <a href="#home">${I.t("首页", "Home")}</a>
            <span class="sep">/</span>
            <a href="#graph?domain=${M.esc(lesson.domain)}">${M.esc(domInfo.name)}</a>
          </div>
          <div class="mode-switch" role="group" aria-label="${I.t("阅读模式", "Reading mode")}">
            <button type="button" class="mode-btn ${viewMode === "paged" ? "active" : ""}" data-mode="paged">${I.t("分页精读", "Paged")}</button>
            <button type="button" class="mode-btn ${viewMode === "full" ? "active" : ""}" data-mode="full">${I.t("全文连读", "Full Scroll")}</button>
          </div>
        </div>

        <header class="lesson-hero">
          <div class="lesson-tags">
            <span class="domain-tag" data-d="${M.esc(lesson.domain)}">${M.esc(domInfo.name)}</span>
            <span class="badge ${statusCls}" id="lesson-status-badge"><span class="dot ${status}"></span>${statusLabel}</span>
            <span class="badge">${I.t(`约 ${lesson.reading_minutes} 分钟`, `~${lesson.reading_minutes} min`)}</span>
            <span class="badge">${I.t(`共 ${pages.length} 页`, `${pages.length} pages`)}</span>
          </div>
          <h1>${M.esc(I.titleOf(lesson))}</h1>
          <p class="lesson-en">${M.esc(I.subTitleOf(lesson))}</p>

          <div class="lesson-utility-row">
            ${mergedMicroIds.length ? `<button type="button" class="util-chip" id="toggle-micro-tray">${I.t(`前置补给微切片（${mergedMicroIds.length}）▾`, `Micro-Slices (${mergedMicroIds.length}) ▾`)}</button>` : ""}
            ${ba ? `<a class="util-chip" href="${M.esc(ba.pdf)}#page=${ba.page}" target="_blank" rel="noopener">${bookIcon}<span>${M.esc(baLabel)}</span></a>` : ""}
            ${prereqInlineHtml}
          </div>
          ${I.isEn() ? `<div class="en-prose-note">Lesson prose is currently in Chinese; English navigation, prerequisite micro-slices, symbols &amp; textbook page links are active.</div>` : ""}
          ${mergedMicroIds.length ? `<div class="micro-tray" id="lesson-micro-tray" hidden><div class="micro-pills">${microPillsHtml}</div></div>` : ""}
        </header>

        <div class="step-progress" id="lesson-step-bar">
          ${pages.map((p, idx) =>
            `<button type="button" class="step-tab" data-step-idx="${idx}">
              <span class="sn">${idx + 1}</span><span class="sl">${M.esc(p.shortLabel)}</span>
            </button>`
          ).join("")}
        </div>

        <div class="lesson-pages" id="lesson-pages">
          ${pages.map((p, idx) => `
            <section class="lesson-sheet ${p.kind === "quiz" ? "quiz-sheet" : ""}" id="${p.id}" data-page-idx="${idx}">
              <div class="sheet-eyebrow">${I.t(`第 ${idx + 1} / ${pages.length} 页`, `Page ${idx + 1} of ${pages.length}`)}</div>
              <h2 class="sheet-title"><span class="sec-num">${idx + 1}</span><span>${M.esc(p.heading)}</span></h2>
              <div class="sheet-body">${p.html}</div>
              <footer class="sheet-pager" data-pager="${idx}">
                <div class="pager-left">
                  ${idx > 0
                    ? `<button type="button" class="btn btn-ghost btn-sm" data-goto="${idx - 1}">${I.t("← 上一页", "← Previous")}</button>`
                    : `<a class="btn btn-ghost btn-sm" href="#graph?domain=${M.esc(lesson.domain)}">${I.t("← 知识图谱", "← Concept Graph")}</a>`}
                </div>
                <span class="pager-pos">${idx + 1} / ${pages.length}</span>
                <div class="pager-right" id="pager-right-${idx}">
                  ${idx + 1 < pages.length
                    ? `<button type="button" class="btn btn-primary btn-sm" data-goto="${idx + 1}">${I.t("下一页：", "Next: ")}${M.esc(pages[idx + 1].shortLabel)} →</button>`
                    : `<div class="next-steps" id="lesson-next-steps">
                        <a class="btn btn-ghost btn-sm" href="#graph?domain=${M.esc(lesson.domain)}">${I.t("返回图谱", "Back to Graph")}</a>
                        ${status === "mastered" ? nextLinks : ""}
                      </div>`}
                </div>
              </footer>
            </section>
          `).join("")}
        </div>
      </article>
    </div>`;

    const trayBtn = container.querySelector("#toggle-micro-tray");
    const trayEl = container.querySelector("#lesson-micro-tray");
    if (trayBtn && trayEl) {
      trayBtn.addEventListener("click", () => {
        const open = trayEl.hasAttribute("hidden");
        if (open) trayEl.removeAttribute("hidden");
        else trayEl.setAttribute("hidden", "");
        trayBtn.classList.toggle("open", open);
      });
    }

    container.querySelectorAll("[data-micro]").forEach(btn => {
      btn.addEventListener("click", () => openMicroDrawer(btn.getAttribute("data-micro"), ctx));
    });

    const mountedAnims = new Set();
    function mountVisibleAnimations() {
      if (!window.SiliconAnimations) return;
      container.querySelectorAll(".lesson-sheet:not([hidden]) [data-anim-id]").forEach(el => {
        const aid = el.getAttribute("data-anim-id");
        if (mountedAnims.has(el)) return;
        mountedAnims.add(el);
        window.SiliconAnimations.mount(el, aid, {
          title: el.getAttribute("data-anim-title"),
          description: el.getAttribute("data-anim-desc"),
        });
      });
    }

    function applyViewState(scrollToSheet) {
      const sheets = Array.from(container.querySelectorAll(".lesson-sheet"));
      const tocBtns = Array.from(container.querySelectorAll(".lesson-toc [data-step-idx]"));
      const stepTabs = Array.from(container.querySelectorAll(".step-tab"));
      const stepBar = container.querySelector("#lesson-step-bar");

      container.querySelectorAll(".mode-btn").forEach(b => {
        b.classList.toggle("active", b.getAttribute("data-mode") === viewMode);
      });

      if (viewMode === "paged") {
        if (stepBar) stepBar.removeAttribute("hidden");
        sheets.forEach((sh, idx) => {
          if (idx === curPage) sh.removeAttribute("hidden");
          else sh.setAttribute("hidden", "");
        });
        container.querySelectorAll(".sheet-pager").forEach(p => p.removeAttribute("hidden"));
        container.querySelectorAll(".sheet-eyebrow").forEach(e => e.removeAttribute("hidden"));
        tocBtns.forEach((b, idx) => b.classList.toggle("active", idx === curPage));
        stepTabs.forEach((b, idx) => {
          b.classList.toggle("active", idx === curPage);
          b.classList.toggle("done", idx < curPage);
        });
        if (tocObserver) { tocObserver.disconnect(); tocObserver = null; }
        if (scrollToSheet) {
          const target = stepBar || container.querySelector(".lesson-hero");
          if (target) target.scrollIntoView({ behavior: "smooth", block: "start" });
        }
      } else {
        if (stepBar) stepBar.setAttribute("hidden", "");
        sheets.forEach(sh => sh.removeAttribute("hidden"));
        container.querySelectorAll(".sheet-pager").forEach((p, idx) => {
          if (idx + 1 < pages.length) p.setAttribute("hidden", "");
          else p.removeAttribute("hidden");
        });
        container.querySelectorAll(".sheet-eyebrow").forEach(e => e.setAttribute("hidden", ""));
        if ("IntersectionObserver" in window && !tocObserver) {
          tocObserver = new IntersectionObserver(entries => {
            entries.forEach(en => {
              if (en.isIntersecting) {
                const pi = Number(en.target.getAttribute("data-page-idx"));
                tocBtns.forEach((b, idx) => b.classList.toggle("active", idx === pi));
              }
            });
          }, { rootMargin: "-20% 0px -68% 0px" });
          sheets.forEach(sh => tocObserver.observe(sh));
        }
      }
      mountVisibleAnimations();
    }

    container.querySelectorAll("[data-mode]").forEach(btn => {
      btn.addEventListener("click", () => {
        viewMode = btn.getAttribute("data-mode");
        saveViewMode(viewMode);
        applyViewState(false);
      });
    });

    container.querySelectorAll("[data-step-idx]").forEach(btn => {
      btn.addEventListener("click", () => {
        const idx = Number(btn.getAttribute("data-step-idx"));
        if (viewMode === "paged") {
          curPage = idx;
          applyViewState(true);
        } else {
          const sh = container.querySelector(`[data-page-idx="${idx}"]`);
          if (sh) sh.scrollIntoView({ behavior: "smooth", block: "start" });
        }
      });
    });

    container.querySelectorAll("[data-goto]").forEach(btn => {
      btn.addEventListener("click", () => {
        curPage = Number(btn.getAttribute("data-goto"));
        applyViewState(true);
      });
    });

    keyHandler = e => {
      if (viewMode !== "paged") return;
      if (!document.body.contains(container) || !container.querySelector(".lesson-pages")) {
        document.removeEventListener("keydown", keyHandler);
        return;
      }
      const tag = (e.target && e.target.tagName) || "";
      if (tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT") return;
      if (document.getElementById("sp-drawer") && document.getElementById("sp-drawer").classList.contains("open")) return;
      if (e.key === "ArrowRight" && curPage + 1 < pages.length) {
        curPage++;
        applyViewState(true);
      } else if (e.key === "ArrowLeft" && curPage > 0) {
        curPage--;
        applyViewState(true);
      }
    };
    document.addEventListener("keydown", keyHandler);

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
          fbEl.innerHTML = I.t("✓ 正确。", "✓ Correct. ") + renderRichText(q.explanation);
        } else {
          fbEl.className = "quiz-fb bad";
          fbEl.innerHTML = (answered ? I.t("✗ 有误。", "✗ Incorrect. ") : I.t("✗ 未作答。", "✗ Unanswered. ")) + renderRichText(q.explanation);
        }
        M.upgradeKatex(fbEl);
      });

      const passed = score >= lesson.pass_score;
      const sumEl = container.querySelector("#lesson-quiz-summary");
      sumEl.className = "quiz-summary show " + (passed ? "pass" : "fail");
      if (passed) {
        ctx.markNodeMastered(lesson.id);
        sumEl.innerHTML = I.t(
          `过关！得分 ${score} / ${lesson.quiz.length}。本课已标记为「已掌握」，并安排了 1 / 3 / 7 / 21 天后的复习。`,
          `Passed! Score ${score} / ${lesson.quiz.length}. Marked Mastered and scheduled for 1 / 3 / 7 / 21-day spaced review.`
        );
        const badge = container.querySelector("#lesson-status-badge");
        badge.className = "badge badge-ok";
        badge.innerHTML = `<span class="dot mastered"></span>${I.t("已掌握", "Mastered")}`;
        const ns = container.querySelector("#lesson-next-steps");
        if (ns) {
          ns.innerHTML = `<a class="btn btn-ghost btn-sm" href="#graph?domain=${M.esc(lesson.domain)}">${I.t("返回图谱", "Back to Graph")}</a>` + nextLinks;
        }
      } else {
        ctx.enqueueReview(lesson.id, false);
        sumEl.innerHTML = I.t(
          `当前得分 ${score} / ${lesson.quiz.length}（需至少 ${lesson.pass_score} 题通过）。可回看解析再试一次，本节已加入待复习队列。`,
          `Score ${score} / ${lesson.quiz.length} (need ${lesson.pass_score} to pass). Review the explanations and retry — added to your spaced-review queue.`
        );
      }
    });

    M.upgradeKatex(container);
    applyViewState(false);
  }

  function renderCardFallback(container, nodeMeta, card, ctx) {
    const I = i18n();
    const status = ctx.getNodeStatus(nodeMeta.id);
    const statusLabel = status === "mastered"
      ? I.t("已掌握", "Mastered")
      : (status === "learning" ? I.t("学习中", "Learning") : I.t("未学", "Unseen"));
    const statusCls = status === "mastered" ? "badge-ok" : "badge-warn";
    const servingMicro = ctx.data.micro
      .filter(m => (m.serves || []).includes(nodeMeta.id))
      .map(m => m.id);

    const labels = [
      ["intuition", I.t("物理直觉", "Intuition")],
      ["model", I.t("核心模型", "Model")],
      ["worked_example", I.t("工程算例", "Worked Example")],
      ["misconceptions", I.t("常见误区", "Misconceptions")],
      ["frontier", I.t("前沿延展", "Frontier")],
    ];
    let bodyHtml = "";
    if (card && card.sections) {
      labels.forEach(([k, label]) => {
        if (card.sections[k]) {
          bodyHtml += `<section class="lesson-sheet"><h2>${label}</h2><p>${renderRichText(card.sections[k])}</p></section>`;
        }
      });
    }

    const ba = nodeMeta.book_anchor;
    const domInfo = I.domainInfo(nodeMeta.domain);
    const fbBookIcon = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="flex:none"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>';
    const anchorHtml = ba
      ? `<a class="util-chip" href="${M.esc(ba.pdf)}#page=${ba.page}" target="_blank" rel="noopener">${fbBookIcon}<span>${M.esc(I.isEn() ? `${domInfo.vol} ${domInfo.name} · p.${ba.page} ↗` : `${ba.volume} · 第 ${ba.page} 页 ↗`)}</span></a>`
      : "";

    container.innerHTML = `<div class="lesson-wrap">
      <div class="lesson-crumb"><a href="#home">${I.t("← 首页", "← Home")}</a> / <a href="#graph?domain=${M.esc(nodeMeta.domain)}">${I.t("返回知识图谱", "Concept Graph")}</a></div>
      <div class="lesson-hero">
        <div class="lesson-tags">
          <span class="badge badge-stage">Stage ${nodeMeta.stage}</span>
          <span class="badge ${statusCls}"><span class="dot ${status}"></span>${statusLabel}</span>
        </div>
        <h1>${M.esc(I.titleOf(nodeMeta))}</h1>
        <p class="lesson-en">${M.esc(I.subTitleOf(nodeMeta))}</p>
        <div class="lesson-utility-row">${anchorHtml}</div>
      </div>
      ${servingMicro.length ? `<div class="micro-tray"><div class="micro-pills">${servingMicro.map(id => `<button type="button" class="micro-pill" data-micro="${M.esc(id)}">${M.esc(I.titleOf(ctx.byId[id]) || id)}</button>`).join("")}</div></div>` : ""}
      ${bodyHtml}
    </div>`;

    container.querySelectorAll("[data-micro]").forEach(btn => {
      btn.addEventListener("click", () => openMicroDrawer(btn.getAttribute("data-micro"), ctx));
    });
    M.upgradeKatex(container);
  }

  function render(container, nodeId, ctx, microParam) {
    const I = i18n();
    const nodeMeta = ctx.byId[nodeId];
    if (!nodeMeta || (!nodeMeta.stage && nodeMeta.stage !== 0)) {
      container.innerHTML = `<div class="panel"><h2>${I.t("未找到节点", "Node Not Found")}</h2><p>${I.t("找不到", "Could not find")} <code>${M.esc(nodeId)}</code>.</p><a class="btn btn-primary btn-sm" href="#home">${I.t("返回首页", "Back to Home")}</a></div>`;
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
