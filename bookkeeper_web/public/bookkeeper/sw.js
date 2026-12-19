// Solving Life Books offline support (scope /bookkeeper/). App page: network first, saved copy offline. Icons/manifest: cache first.
// Only same-origin /bookkeeper/ files are cached. The data API (books.solvinglifewith.com), Google sign-in and sync.solvinglifewith.com
// are other origins and are never touched or cached here, so no tax IDs or account data are ever in this cache.
const CACHE = "sl-books-v5"; // bump on any release that changes caching; old caches are deleted on activate
const BASE = self.registration.scope;
const PAGES = ["bk.js", "app-core.js", "app-views.js", "app-move.js", "app-ops.js", "app-mod.js", "app-main.js"];
const CORE = [BASE, BASE + "manifest.webmanifest", BASE + "icon-192.png", BASE + "icon-512.png", BASE + "icon-maskable-512.png", BASE + "apple-touch-icon.png", BASE + "favicon-32.png", BASE + "install/", BASE + "sign/"].concat(PAGES.map(function (p) { return BASE + p; }));
self.addEventListener("install", e => { e.waitUntil(caches.open(CACHE).then(c => Promise.all(CORE.map(u => fetch(u, { cache: "no-cache" }).then(r => r.ok && !r.redirected ? c.put(u, r) : null).catch(() => null)))).then(() => self.skipWaiting())); });
self.addEventListener("activate", e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith("sl-books-v") && k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())); });
self.addEventListener("fetch", e => {
  const r = e.request; if (r.method !== "GET") return;
  const u = new URL(r.url); if (u.origin !== self.location.origin || !u.href.startsWith(BASE)) return;
  const path = u.href.split(/[?#]/)[0];
  // App scripts are network-first, same as the page, so a new release is what the phone runs. The saved copy is only for offline.
  if (/\.(js|css)$/.test(path)) {
    e.respondWith((async () => { const c = await caches.open(CACHE);
      try { const res = await fetch(r, { cache: "no-cache" }); if (res && res.ok && !res.redirected) { c.put(r, res.clone()); } if (res && res.ok) return res; } catch (_) {}
      return (await c.match(r)) || new Response("", { status: 503, headers: { "Content-Type": "text/plain; charset=utf-8" } }); })());
    return;
  }
  if (r.mode === "navigate" || path === BASE || path === BASE + "index.html") {
    const key = path === BASE + "index.html" ? BASE : path;
    e.respondWith((async () => { const c = await caches.open(CACHE);
      try { const res = await fetch(r.mode === "navigate" ? key : r, { cache: "no-cache" }); if (res && res.ok && !res.redirected) { c.put(key, res.clone()); } if (res && res.ok) return res; } catch (_) {}
      return (await c.match(key)) || (await c.match(BASE)) || new Response("Offline. Open Solving Life Books once with internet first.", { status: 503, headers: { "Content-Type": "text/plain; charset=utf-8" } }); })());
    return;
  }
  e.respondWith(caches.open(CACHE).then(c => c.match(r).then(hit => hit || fetch(r).then(res => { if (res && res.ok) c.put(r, res.clone()); return res; }))));
});

// Web Push: the server sends an empty push; we fetch the short text with this device's private key (k) and show it.
self.addEventListener("message", e => { if (e.data === "skipWaiting") self.skipWaiting(); if (e.data && e.data.pushk) e.waitUntil(caches.open("sl-books-push").then(c => c.put(BASE + "__pushk", new Response(e.data.pushk)))); });
self.addEventListener("push", e => { e.waitUntil((async () => { let text = "You have an update in Solving Life Books.";
  try { const c = await caches.open("sl-books-push"), r = await c.match(BASE + "__pushk"); if (r) { const k = await r.text(), j = await (await fetch("https://books.solvinglifewith.com/notice?k=" + encodeURIComponent(k), { cache: "no-store" })).json(); if (j.text) text = j.text; } } catch (_) {}
  await self.registration.showNotification("Solving Life Books", { body: text, icon: BASE + "icon-192.png", badge: BASE + "favicon-32.png", tag: "slb" }); })()); });
self.addEventListener("notificationclick", e => { e.notification.close(); e.waitUntil(self.clients.matchAll({ type: "window" }).then(l => { for (const c of l) if (c.url.startsWith(BASE)) return c.focus(); return self.clients.openWindow(BASE); })); });
