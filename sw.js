const CACHE = "my-training-shell-v22";
const shell = new URL("index.html", self.registration.scope).href;
const assets = ["manifest.webmanifest", "supabase-config.js"].map(path => new URL(path, self.registration.scope).href);

async function loadShell() {
  // Never send or cache workout deep links or health query parameters.
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 4500);
  try {
    const response = await fetch(shell, {cache:"no-store", signal:controller.signal});
    if (!response.ok || !response.headers.get("content-type")?.includes("text/html"))
      throw new Error("App page unavailable");
    const html = await response.clone().text();
    if (!html.includes('id="restDock"') || !html.includes("</html>"))
      throw new Error("Incomplete or outdated app page");
    return response;
  } finally {
    clearTimeout(timeout);
  }
}

self.addEventListener("install", event => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    await Promise.all([
      cache.addAll(assets.map(url => new Request(url, {cache:"reload"}))),
      loadShell().then(page => cache.put(shell, page))
    ]);
    await self.skipWaiting();
  })());
});

self.addEventListener("activate", event => {
  event.waitUntil((async () => {
    await self.clients.claim();
    const keys = await caches.keys();
    await Promise.all(keys.filter(k => k.startsWith("my-training-") && k !== CACHE).map(k => caches.delete(k)));
  })());
});

async function openApp() {
  const cache = await caches.open(CACHE);
  try {
    const page = await loadShell();
    await cache.put(shell, page.clone()).catch(() => {});
    return page;
  } catch (error) {
    const fallback = await cache.match(shell);
    if (fallback) return fallback;
    throw error;
  }
}

self.addEventListener("fetch", event => {
  const req = event.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  const path = url.origin + url.pathname;
  if (req.mode === "navigate" && (path === self.registration.scope || path === shell)) {
    event.respondWith(openApp());
  } else if (assets.includes(req.url)) {
    event.respondWith(caches.open(CACHE).then(cache => cache.match(req)).then(hit => hit || fetch(req)));
  }
});
