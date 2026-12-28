// KaTeX-enhanced math renderer with zero-dependency offline/fallback TeX->HTML.
(function () {
  function escHtml(s) {
    return String(s)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function extractBrace(str, idx) {
    if (str[idx] !== "{") return null;
    let depth = 0;
    for (let i = idx; i < str.length; i++) {
      if (str[i] === "{") depth++;
      else if (str[i] === "}") {
        depth--;
        if (depth === 0) return [str.slice(idx + 1, i), i + 1];
      }
    }
    return null;
  }

  const GREEK = {
    "\\alpha": "α", "\\beta": "β", "\\gamma": "γ", "\\delta": "δ",
    "\\epsilon": "ε", "\\varepsilon": "ε", "\\zeta": "ζ", "\\eta": "η",
    "\\theta": "θ", "\\kappa": "κ", "\\lambda": "λ", "\\mu": "μ",
    "\\nu": "ν", "\\xi": "ξ", "\\pi": "π", "\\rho": "ρ", "\\sigma": "σ",
    "\\tau": "τ", "\\phi": "φ", "\\varphi": "φ", "\\psi": "ψ", "\\chi": "χ",
    "\\omega": "ω", "\\Delta": "Δ", "\\Omega": "Ω", "\\Gamma": "Γ",
    "\\Sigma": "Σ", "\\Phi": "Φ", "\\Psi": "Ψ", "\\Lambda": "Λ",
    "\\Theta": "Θ", "\\Pi": "Π"
  };

  function texFallback(tex) {
    let s = tex.trim();
    // Handle \text{}, \mathrm{}, \mathbf{}
    for (const cmd of ["\\text", "\\mathrm", "\\mathbf", "\\operatorname"]) {
      let out = "", i = 0;
      while (i < s.length) {
        if (s.startsWith(cmd + "{", i)) {
          const ex = extractBrace(s, i + cmd.length);
          if (ex) {
            out += cmd === "\\mathbf" ? "<b>" + escHtml(ex[0]) + "</b>" : "<span>" + escHtml(ex[0]) + "</span>";
            i = ex[1];
            continue;
          }
        }
        out += s[i++];
      }
      s = out;
    }
    s = s.replace(/\\mathcal\{L\}/g, "ℒ");
    s = s.replace(/\\overline\{([^}]+)\}/g, "<span style='text-decoration:overline'>$1</span>");
    // \frac{a}{b}
    for (let pass = 0; pass < 3; pass++) {
      let out = "", i = 0;
      while (i < s.length) {
        if (s.startsWith("\\frac", i)) {
          let j = i + 5;
          while (s[j] === " ") j++;
          const num = extractBrace(s, j);
          if (num) {
            let k = num[1];
            while (s[k] === " ") k++;
            const den = extractBrace(s, k);
            if (den) {
              out += `<span class="mfrac"><span class="mnum">${num[0]}</span><span class="mden">${den[0]}</span></span>`;
              i = den[1];
              continue;
            }
          }
        }
        out += s[i++];
      }
      s = out;
    }
    // \sqrt{...}
    let sout = "", si = 0;
    while (si < s.length) {
      if (s.startsWith("\\sqrt{", si)) {
        const ex = extractBrace(s, si + 5);
        if (ex) {
          sout += "√(" + ex[0] + ")";
          si = ex[1];
          continue;
        }
      }
      sout += s[si++];
    }
    s = sout;

    s = s.replace(/\\left|\\right|\\big|\\displaystyle|\\limits/g, "");
    s = s.replace(/\\implies/g, "⇒").replace(/\\iff/g, "⇔")
      .replace(/\\approx/g, "≈").replace(/\\equiv/g, "≡")
      .replace(/\\propto/g, "∝").replace(/\\times/g, "×")
      .replace(/\\cdot/g, "·").replace(/\\pm/g, "±")
      .replace(/\\div/g, "÷").replace(/\\sim/g, "∼")
      .replace(/\\gg/g, "≫").replace(/\\ll/g, "≪")
      .replace(/\\ge/g, "≥").replace(/\\le/g, "≤")
      .replace(/\\neq/g, "≠").replace(/\\to/g, "→")
      .replace(/\\int/g, "∫").replace(/\\sum/g, "∑")
      .replace(/\\infty/g, "∞").replace(/\\partial/g, "∂")
      .replace(/\\^\circ|\^\\circ/g, "°")
      .replace(/\\log/g, "log").replace(/\\ln/g, "ln")
      .replace(/\\sin/g, "sin").replace(/\\cos/g, "cos")
      .replace(/\\tan/g, "tan").replace(/\\exp/g, "exp")
      .replace(/\\arcsin/g, "arcsin").replace(/\\arctan/g, "arctan")
      .replace(/\\quad|\\qquad|\\,|\\;|\\:|\\!|\\\s/g, " ")
      .replace(/\\%/g, "%");

    Object.keys(GREEK).forEach(k => {
      s = s.split(k).join(GREEK[k]);
    });

    // Subscripts and superscripts
    s = s.replace(/\^\{([^}]+)\}/g, "<sup>$1</sup>");
    s = s.replace(/_\{([^}]+)\}/g, "<sub>$1</sub>");
    s = s.replace(/\^([A-Za-z0-9+\-°])/g, "<sup>$1</sup>");
    s = s.replace(/_([A-Za-z0-9])/g, "<sub>$1</sub>");
    return s;
  }

  function formatInlineMarkdown(raw) {
    // Preserve $...$ and $$...$$ spans while escaping plain text
    const spans = [];
    let s = String(raw || "");
    s = s.replace(/\$\$([\s\S]+?)\$\$/g, (_, tex) => {
      const idx = spans.length;
      spans.push({ display: true, tex });
      return `\u0000MATH${idx}\u0000`;
    });
    s = s.replace(/\$([^$\n]+?)\$/g, (_, tex) => {
      const idx = spans.length;
      spans.push({ display: false, tex });
      return `\u0000MATH${idx}\u0000`;
    });
    s = escHtml(s);
    s = s.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
    s = s.replace(/`([^`]+)`/g, "<code>$1</code>");
    s = s.replace(/\u0000MATH(\d+)\u0000/g, (_, idxStr) => {
      const sp = spans[Number(idxStr)];
      const encoded = escHtml(sp.tex);
      return sp.display
        ? `<span class="math-display" data-tex="${encoded}">${texFallback(sp.tex)}</span>`
        : `<span class="math-inline" data-tex="${encoded}">${texFallback(sp.tex)}</span>`;
    });
    return s;
  }

  function upgradeWithKatex(root) {
    if (!window.katex || !root) return;
    root.querySelectorAll("[data-tex]").forEach(el => {
      const tex = el.getAttribute("data-tex");
      const displayMode = el.classList.contains("math-display");
      try {
        window.katex.render(tex, el, { displayMode, throwOnError: false, strict: false });
      } catch (e) {
        // Keep fallback HTML silently
      }
    });
  }

  window.SiliconMath = {
    format: formatInlineMarkdown,
    upgradeKatex: upgradeWithKatex,
    esc: escHtml,
  };
})();
