// Adds the same security headers solvinglife-site sends for /bookkeeper/ (copied Dec 13, 2026) and serves the static app.
const CSP = "default-src 'self'; script-src 'self' 'unsafe-inline' https://accounts.google.com https://apis.google.com https://www.gstatic.com; style-src 'self' 'unsafe-inline' https://accounts.google.com https://www.gstatic.com; img-src 'self' data: blob: https://*.googleusercontent.com https://*.gstatic.com https://i.ytimg.com https://fazier.com; font-src 'self' data:; connect-src 'self' https://books.solvinglifewith.com https://sync.solvinglifewith.com https://solvinglife-seo.linaskerbelis.workers.dev https://accounts.google.com https://www.googleapis.com https://content.googleapis.com https://oauth2.googleapis.com; frame-src 'self' blob: https://books.solvinglifewith.com https://accounts.google.com https://docs.google.com https://drive.google.com https://content.googleapis.com https://www.youtube-nocookie.com; media-src 'self' blob: data:; worker-src 'self'; manifest-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self' https://accounts.google.com https://sync.solvinglifewith.com; frame-ancestors 'none'";
const HEADERS = {
  "strict-transport-security": "max-age=31536000",
  "content-security-policy": CSP,
  "permissions-policy": "camera=(self), microphone=(), geolocation=(), payment=(), usb=(), bluetooth=(), serial=(), accelerometer=(), gyroscope=(), magnetometer=(), interest-cohort=()",
  "referrer-policy": "strict-origin-when-cross-origin",
  "x-content-type-options": "nosniff",
  "x-frame-options": "DENY",
};
export default {
  async fetch(req, env) {
    const u = new URL(req.url);
    if (u.pathname === "/bookkeeper") return Response.redirect(u.origin + "/bookkeeper/" + u.search, 307);
    if (!u.pathname.startsWith("/bookkeeper/")) return new Response("Not found", { status: 404 });
    const res = await env.ASSETS.fetch(req);
    const out = new Response(res.body, res);
    for (const [k, v] of Object.entries(HEADERS)) out.headers.set(k, v);
    const p = u.pathname;
    if (p.endsWith("/") || p.endsWith(".html") || p.endsWith("sw.js") || p.endsWith(".webmanifest")) out.headers.set("cache-control", "no-cache");
    return out;
  },
};
