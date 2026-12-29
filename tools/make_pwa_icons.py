#!/usr/bin/env python3
"""Generate SiliconPath PWA icons (SVG + 192/512/maskable-512 PNG) via code.

Design:
  - Deep slate emblem (#0f172a) with subtle top glow
  - Stylized manifesto initial '人' ("人人都能利用 AI 设计芯片") doubling as
    the SiliconPath branching graph path
  - Five domain color dots: Analog (#d97706), PLL (#3b5bdb), ADC (#0d9488),
    RF (#db2777), Digital (#7c3aed)
"""
import pathlib
import shutil
import struct
import subprocess
import tempfile
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent
ICON_DIR = ROOT / "site" / "icons"


def build_icon_svg(maskable=False):
    # Safe zone for maskable icons is central 80% circle (r <= 204 around 256,256)
    bg_rx = 0 if maskable else 112
    scale = 0.74 if maskable else 0.90
    tx = 256 * (1 - scale)
    ty = 256 * (1 - scale)

    # Five domain color dots placed along the geometric '人' strokes
    # Left sweeping stroke (pie): (256, 114) -> (188, 250) -> (112, 386)
    # Right diagonal leg (na):    (226, 198) -> (312, 294) -> (400, 386)
    dots = [
        (256, 114, 24, "#3b5bdb", "PLL"),
        (203, 261, 20, "#d97706", "Analog"),
        (112, 384, 24, "#db2777", "RF"),
        (301, 289, 20, "#0d9488", "ADC"),
        (400, 384, 24, "#7c3aed", "Digital"),
    ]
    dots_svg = []
    for cx, cy, r, col, _ in dots:
        dots_svg.append(
            f'<circle cx="{cx}" cy="{cy}" r="{r + 10}" fill="{col}" opacity="0.24"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{col}" stroke="#0f172a" stroke-width="5"/>'
        )

    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <defs>
    <radialGradient id="spGlow" cx="50%" cy="22%" r="72%">
      <stop offset="0%" stop-color="#1e293b"/>
      <stop offset="60%" stop-color="#0f172a"/>
      <stop offset="100%" stop-color="#090f1d"/>
    </radialGradient>
    <linearGradient id="strokeGrad" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#ffffff"/>
      <stop offset="100%" stop-color="#e2e8f0"/>
    </linearGradient>
    <linearGradient id="ringGrad" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#d97706"/>
      <stop offset="25%" stop-color="#3b5bdb"/>
      <stop offset="50%" stop-color="#0d9488"/>
      <stop offset="75%" stop-color="#db2777"/>
      <stop offset="100%" stop-color="#7c3aed"/>
    </linearGradient>
  </defs>

  <rect width="512" height="512" rx="{bg_rx}" fill="url(#spGlow)"/>
  {'' if maskable else '<rect x="12" y="12" width="488" height="488" rx="102" fill="none" stroke="url(#ringGrad)" stroke-width="4" opacity="0.45"/>'}

  <g transform="translate({tx:.1f}, {ty:.1f}) scale({scale})">
    <!-- Subtle orbital circuit arc -->
    <circle cx="256" cy="264" r="168" fill="none" stroke="#334155" stroke-width="3" stroke-dasharray="10 14" opacity="0.65"/>

    <!-- Stylized manifesto initial '人' (left sweep + right leg) -->
    <path d="M 256 114 C 242 198, 198 296, 112 384" fill="none" stroke="url(#strokeGrad)" stroke-width="34" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M 228 194 C 266 254, 326 324, 400 384" fill="none" stroke="url(#strokeGrad)" stroke-width="34" stroke-linecap="round" stroke-linejoin="round"/>

    <!-- Five domain color dots -->
    {''.join(dots_svg)}
  </g>
</svg>
'''
    ET.fromstring(svg)
    return svg


def render_png(svg_path, png_path, size):
    chrome = shutil.which("google-chrome") or shutil.which("chromium") or shutil.which("chromium-browser")
    if not chrome:
        raise RuntimeError("No Chromium/Chrome binary found to rasterize PWA icons.")
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False, encoding="utf-8") as tf:
        tf.write(
            "<!DOCTYPE html><html><head><meta charset='utf-8'>"
            f"<style>html,body{{margin:0;padding:0;width:{size}px;height:{size}px;overflow:hidden;background:transparent;}}"
            f"img{{display:block;width:{size}px;height:{size}px;}}</style></head>"
            f"<body><img src='file://{svg_path.resolve()}'></body></html>"
        )
        html_path = pathlib.Path(tf.name)
    try:
        subprocess.run(
            [
                chrome,
                "--headless=new",
                "--no-sandbox",
                "--disable-gpu",
                "--hide-scrollbars",
                "--default-background-color=00000000",
                "--force-device-scale-factor=1",
                f"--window-size={size},{size}",
                "--virtual-time-budget=1200",
                f"--screenshot={png_path}",
                f"file://{html_path.resolve()}",
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    finally:
        html_path.unlink(missing_ok=True)

    raw = png_path.read_bytes()
    assert raw[:8] == b"\x89PNG\r\n\x1a\n", f"Invalid PNG signature in {png_path}"
    w, h = struct.unpack(">II", raw[16:24])
    assert (w, h) == (size, size), f"Expected {size}x{size}, got {w}x{h}"
    return len(raw)


def main():
    ICON_DIR.mkdir(parents=True, exist_ok=True)
    svg_std = ICON_DIR / "icon.svg"
    svg_mask = ICON_DIR / "icon-maskable.svg"
    svg_std.write_text(build_icon_svg(maskable=False), encoding="utf-8")
    svg_mask.write_text(build_icon_svg(maskable=True), encoding="utf-8")

    b192 = render_png(svg_std, ICON_DIR / "icon-192.png", 192)
    b512 = render_png(svg_std, ICON_DIR / "icon-512.png", 512)
    bmask = render_png(svg_mask, ICON_DIR / "icon-maskable-512.png", 512)
    svg_mask.unlink(missing_ok=True)

    print(
        f"OK: generated site/icons/icon.svg, icon-192.png ({b192}B), "
        f"icon-512.png ({b512}B), icon-maskable-512.png ({bmask}B)"
    )


if __name__ == "__main__":
    main()
