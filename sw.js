// SiliconPath Offline Service Worker (app shell + visited lessons/figures runtime cache)
// CACHE_VERSION and APP_SHELL are automatically synced by tools/build_site_data.py.
const CACHE_VERSION = "53e35a67";
const SHELL_CACHE = `siliconpath-shell-${CACHE_VERSION}`;
const RUNTIME_CACHE = "siliconpath-runtime-v1";

const APP_SHELL = [
  "./",
  "./index.html",
  "./manifest.webmanifest",
  "./site/icons/icon.svg",
  "./site/icons/icon-192.png",
  "./site/icons/icon-512.png",
  "./site/style.css?v=eebb2f70",
  "./data.js?v=9ed840aa",
  "./site/site-lessons.js?v=36b297f2",
  "./compiler.js?v=1abb4bbf",
  "./review.js?v=d96c7cd7",
  "./site/math.js?v=f8b796f8",
  "./site/i18n.js?v=d8e1a092",
  "./site/search.js?v=d6e18026",
  "./site/graph.js?v=7fc5c65c",
  "./site/animations.js?v=a0b02fa7",
  "./site/ai-lab.js?v=010adb52",
  "./site/lesson.js?v=49e8bdc2",
  "./site/app.js?v=898c7a48"
];

self.addEventListener("install", event => {
  event.waitUntil(
    caches.open(SHELL_CACHE)
      .then(cache => cache.addAll(APP_SHELL))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(
        keys
          .filter(k => k.startsWith("siliconpath-shell-") && k !== SHELL_CACHE)
          .map(k => caches.delete(k))
      ))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", event => {
  const req = event.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);

  // 1. Page navigations: network-first with instant offline fallback to cached shell
  if (req.mode === "navigate") {
    event.respondWith(
      fetch(req)
        .then(res => {
          if (res && res.ok) {
            const copy = res.clone();
            caches.open(SHELL_CACHE).then(c => c.put("./index.html", copy));
          }
          return res;
        })
        .catch(() => caches.match("./index.html").then(r => r || caches.match("./")))
    );
    return;
  }

  // 2. Same-origin assets: cache-first for versioned shell & visited SVG figures, network-first for PDFs
  if (url.origin === self.location.origin) {
    if (url.pathname.endsWith(".pdf")) {
      event.respondWith(
        fetch(req)
          .then(res => {
            if (res && res.ok) {
              const copy = res.clone();
              caches.open(RUNTIME_CACHE).then(c => c.put(req, copy));
            }
            return res;
          })
          .catch(() => caches.match(req))
      );
      return;
    }

    event.respondWith(
      caches.match(req).then(cached => {
        if (cached) return cached;
        return fetch(req).then(res => {
          if (res && res.ok && res.type === "basic") {
            const copy = res.clone();
            caches.open(RUNTIME_CACHE).then(c => c.put(req, copy));
          }
          return res;
        });
      })
    );
    return;
  }

  // 3. KaTeX CDN assets (math rendering offline after first visit)
  if (url.hostname === "cdn.jsdelivr.net" && url.pathname.includes("/katex@")) {
    event.respondWith(
      caches.match(req).then(cached => {
        if (cached) return cached;
        return fetch(req).then(res => {
          if (res && (res.ok || res.type === "opaque")) {
            const copy = res.clone();
            caches.open(RUNTIME_CACHE).then(c => c.put(req, copy));
          }
          return res;
        }).catch(() => cached);
      })
    );
  }
});
