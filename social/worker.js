import { PDFDocument, StandardFonts, rgb } from "./vendor/pdf-lib.esm.min.js";
// Solving Life social connector: a private MCP server on Cloudflare Workers (free plan) that posts to the
// business Facebook Page, Instagram, YouTube and TikTok through their official free APIs.
// Secrets live in Cloudflare only (Worker secret ADMIN, KV namespace SL). Nothing secret is in this file.
// Routes (all private ones carry the ADMIN key in the path):
//   GET  /s/<ADMIN>/            setup page: save app keys, connect each network, see status
//   POST /s/<ADMIN>/save        save app keys from the setup page form
//   GET  /s/<ADMIN>/go/<net>    start sign-in with facebook | instagram | google | tiktok | x
//   GET  /cb/<net>              sign-in callback (state must match)
//   POST /mcp/<ADMIN>           MCP endpoint (JSON-RPC over HTTP) used by Claude
//   GET  /m/<driveId>/<sig>.mp4 public read-only stream of one Google Drive video (sig = HMAC of the id with ADMIN), for Facebook/TikTok to fetch
const GV = "v23.0"; // Meta Graph API version
const HOST = "https://social.solvinglifewith.com";
const H = { "content-type": "text/html; charset=utf-8", "x-robots-tag": "noindex", "cache-control": "no-store" };
const J = (o, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { "content-type": "application/json" } });
const esc = s => String(s ?? "").replace(/[&<>"]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));

async function kget(env, k) { const v = await env.SL.get(k); return v ? JSON.parse(v) : null; }
async function kput(env, k, v) { await env.SL.put(k, JSON.stringify(v)); }
async function jfetch(url, opt = {}) {
  const r = await fetch(url, opt); const t = await r.text(); let d; try { d = JSON.parse(t); } catch { d = { raw: t.slice(0, 500) }; }
  if (!r.ok) throw new Error(`${r.status} ${url.split("?")[0]}: ${JSON.stringify(d).slice(0, 600)}`);
  return d;
}
const form = o => new URLSearchParams(Object.entries(o).filter(([, v]) => v !== undefined && v !== null && v !== ""));
const sleep = ms => new Promise(r => setTimeout(r, ms));

export default {
  async fetch(req, env, ctx) {
    const u = new URL(req.url), p = u.pathname.split("/").filter(Boolean);
    try {
      // Public home page: Meta checks this Site URL before the app can be published (must answer 200).
      if (!p.length && (req.method === "GET" || req.method === "HEAD")) return new Response(`<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Solving Life LLC - social posting and e-sign service</title><meta name="description" content="Solving Life LLC's own service for posting to its business pages and for signing documents by link."><style>body{margin:0;background:#FBF6EC;color:#0F172A;font:17px/1.55 system-ui,-apple-system,"Segoe UI",sans-serif}main{max-width:640px;margin:0 auto;padding:48px 20px}h1{font:600 30px/1.15 Georgia,serif;color:#0A1B33;margin:0 0 12px}a{color:#0E7C66}</style></head><body><main><h1>Solving Life LLC</h1><p>This address runs Solving Life LLC's own tools: posting to our own business pages (Facebook, YouTube, TikTok, X) and signing documents by link for our clients. It does not collect data from people who view our posts.</p><p><a href="https://www.solvinglifellc.com/">solvinglifellc.com</a> · <a href="https://www.solvinglifellc.com/privacy">Privacy</a> · <a href="https://www.solvinglifellc.com/terms">Terms</a> · <a href="https://www.solvinglifellc.com/data-deletion">Delete your data</a></p><p>Contact: <a href="mailto:info@solvinglifellc.com">info@solvinglifellc.com</a></p></main></body></html>`, { headers: { "content-type": "text/html; charset=utf-8", "cache-control": "public, max-age=3600" } });
      if (p[0] === "cb" && p[1]) return await callback(p[1], u, env);
      if (p[0] === "m" && p[1] && p[2]) { const id = p[1]; if (p[2].replace(/\.mp4$/, "") !== await sig(env, id)) return new Response("Not found", { status: 404 }); return await driveStream(env, id, req); }
      const di = parseInt(u.searchParams.get("d") || "0", 10) || 0;
      if (p[0] === "up" && /^[a-f0-9]{40}$/.test(p[1] || "") && req.method === "POST") return await driveUp(req, env, p[1]);
      if (p[0] === "sign" && p[1] && p[2] === "doc" && req.method === "GET") return await signDoc(env, p[1], di);
      if (p[0] === "sign" && p[1] && p[2] === "signed" && req.method === "GET") return await signFinal(env, p[1], di, u.searchParams.get("get") || "");
      if (p[0] === "sign" && p[1] && p[2] === "read" && req.method === "GET") return await signRead(env, p[1], di);
      if (p[0] === "sign" && p[1] && !p[2] && (req.method === "GET" || req.method === "POST")) return await signPage(req, env, p[1], ctx);
      if (!env.ADMIN || p[1] !== env.ADMIN) return new Response("Not found", { status: 404 });
      if (p[0] === "s" && req.method === "GET" && !p[2]) return new Response(await setupPage(env, u.searchParams.get("msg")), { headers: H });
      if (p[0] === "s" && p[2] === "save" && req.method === "POST") return await save(req, env);
      if (p[0] === "s" && p[2] === "go" && p[3]) return await startAuth(p[3], env);
      if (p[0] === "s" && p[2] === "tiktok") return new Response(await tiktokPage(env), { headers: H });
      if (p[0] === "s" && p[2] === "reddit") { if (p[3]) { await redditPage(env, req, p[3]); return Response.redirect(new URL(`/s/${env.ADMIN}/reddit`, req.url).toString(), 303); } return new Response(await redditPage(env, req), { headers: H }); }
      if (p[0] === "mcp") return await mcp(req, env);
      return new Response("Not found", { status: 404 });
    } catch (e) {
      return new Response(`<p>Something went wrong: ${esc(e.message)}</p><p><a href="/s/${esc(env.ADMIN)}/">Back to setup</a></p>`, { status: 500, headers: H });
    }
  },
  async scheduled(e, env) {
    if (e && e.cron === "21 9 * * *") return ytQueue(env, 5);
    if (e && e.cron === "7 2 * * 3") return xWeekly(env); // weekly X post (paid per post, so once a week)
    if (e && e.cron === "3 1 * * *") return crossPost(env); // when each YouTube video goes public: Facebook Reel + TikTok draft // daily: upload the next scheduled YouTube videos (API quota ~6 uploads/day)
    // weekly: keep the Instagram token fresh (it lasts 60 days)
    const ig = await kget(env, "tok:instagram"); if (!ig || !ig.access_token) return;
    try { const d = await jfetch(`https://graph.instagram.com/refresh_access_token?grant_type=ig_refresh_token&access_token=${ig.access_token}`); ig.access_token = d.access_token; ig.refreshed = Date.now(); await kput(env, "tok:instagram", ig); } catch (_) {}
  }
};

/* ---------------- setup page ---------------- */
const FIELDS = [
  ["meta_app_id", "Meta app ID (for Facebook and Instagram)"], ["meta_app_secret", "Meta app secret", 1], ["meta_config_id", "Meta login configuration ID (optional; from Facebook Login for Business, Configurations)"],
  ["ig_app_id", "Instagram app ID (from the Instagram use case)"], ["ig_app_secret", "Instagram app secret", 1],
  ["google_client_id", "Google OAuth client ID (for YouTube)"], ["google_client_secret", "Google OAuth client secret", 1],
  ["tiktok_client_key", "TikTok client key"], ["tiktok_client_secret", "TikTok client secret", 1],
  ["x_client_id", "X OAuth 2.0 client ID"], ["x_client_secret", "X OAuth 2.0 client secret", 1]
];
async function setupPage(env, msg) {
  const cfg = (await kget(env, "cfg")) || {}, A = env.ADMIN;
  const st = {}; for (const n of ["facebook", "instagram", "google", "tiktok", "x"]) st[n] = await kget(env, "tok:" + n);
  const row = (n, label, who) => `<tr><td>${label}</td><td>${st[n] ? `<b style="color:#0B6B58">Connected</b> ${esc(who(st[n]) || "")}` : "Not connected"}</td><td><a class="b" href="/s/${A}/go/${n}">${st[n] ? "Reconnect" : "Connect"}</a></td></tr>`;
  return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Solving Life posting setup</title>
<style>body{font:16px/1.5 system-ui,sans-serif;margin:0;color:#0F1B2D}main{max-width:720px;margin:0 auto;padding:24px}h1{font-size:26px}table{width:100%;border-collapse:collapse}td{padding:12px 6px;border-bottom:1px solid #E4E8EE;vertical-align:top}
label{display:block;font-weight:600;margin:14px 0 4px}input{width:100%;box-sizing:border-box;padding:12px;font-size:16px;border:1px solid #CBD2DC;border-radius:10px}.b,button{display:inline-block;background:#0E7C66;color:#fff;border:0;border-radius:10px;padding:12px 18px;font-weight:600;text-decoration:none;font-size:16px}.m{background:#E3F4EE;padding:12px;border-radius:10px}</style></head><body><main>
<h1>Solving Life posting setup</h1>${msg ? `<p class="m">${esc(msg)}</p>` : ""}
<h2>1. Accounts</h2><table>
${row("facebook", "Facebook Page", t => (t.pages || []).map(x => x.name).join(", "))}
${row("instagram", "Instagram", t => t.username ? "@" + t.username : "")}
${row("google", "YouTube", t => t.channel || "")}
${row("tiktok", "TikTok", t => t.name || "")}
${row("x", "X (Twitter)", t => t.username ? "@" + t.username : "")}
</table>
<h2>2. App keys</h2><p>Paste each key from the developer pages. Saved keys show as ●●●●; leave a box empty to keep what is saved.</p>
<form method="post" action="/s/${A}/save">${FIELDS.map(([k, l, sec]) => `<label for="${k}">${l}</label><input id="${k}" name="${k}" autocomplete="off" ${sec ? 'type="password"' : ""} placeholder="${cfg[k] ? (sec ? "●●●● saved" : esc(cfg[k])) : ""}">`).join("")}
<p><button type="submit">Save keys</button></p></form>
<h3>Google (YouTube) shortcut</h3><p>Pick the client_secret_….json file you downloaded from Google Cloud. It fills in both Google boxes and saves.</p>
<p><label class="b" style="display:inline-block;cursor:pointer">Choose Google file<input id="gfile" type="file" accept=".json,application/json" style="display:none"></label></p>
<script>document.getElementById("gfile").onchange=async e=>{try{const j=JSON.parse(await e.target.files[0].text()),w=j.web||j.installed;document.getElementById("google_client_id").value=w.client_id;document.getElementById("google_client_secret").value=w.client_secret;document.querySelector("form").submit()}catch(x){alert("That is not the Google client file.")}};</script>
<h2>3. Addresses the developer pages ask for</h2><p>Redirect / callback addresses:<br>${["facebook", "instagram", "google", "tiktok", "x"].map(n => `<code>${HOST}/cb/${n}</code>`).join("<br>")}</p>
<p>Privacy policy: <code>https://solvinglifewith.com/privacy.html</code><br>Terms: <code>https://solvinglifewith.com/terms.html</code><br>Website: <code>https://solvinglifewith.com</code></p>
</main></body></html>`;
}
async function save(req, env) {
  const f = await req.formData(), cfg = (await kget(env, "cfg")) || {};
  for (const [k] of FIELDS) { const v = (f.get(k) || "").trim(); if (v) cfg[k] = v; }
  await kput(env, "cfg", cfg);
  return Response.redirect(`${HOST}/s/${env.ADMIN}/?msg=${encodeURIComponent("Keys saved. Now tap Connect next to each account.")}`, 303);
}

/* ---------------- sign-in ---------------- */
async function startAuth(n, env) {
  const cfg = (await kget(env, "cfg")) || {}, state = crypto.randomUUID(), cb = `${HOST}/cb/${n}`;
  await env.SL.put("state:" + state, n, { expirationTtl: 900 });
  let url;
  if (n === "facebook") { if (!cfg.meta_app_id) throw new Error("Save the Meta app ID first.");
    url = `https://www.facebook.com/${GV}/dialog/oauth?` + form({ client_id: cfg.meta_app_id, redirect_uri: cb, state, ...(cfg.meta_config_id ? { config_id: cfg.meta_config_id } : { scope: "pages_show_list,pages_read_engagement,pages_manage_posts,business_management,instagram_basic,instagram_content_publish" }) }); }
  else if (n === "instagram") { if (!cfg.ig_app_id) throw new Error("Save the Instagram app ID first.");
    url = "https://www.instagram.com/oauth/authorize?" + form({ client_id: cfg.ig_app_id, redirect_uri: cb, response_type: "code", state, scope: "instagram_business_basic,instagram_business_content_publish" }); }
  else if (n === "google") { if (!cfg.google_client_id) throw new Error("Save the Google client ID first.");
    url = "https://accounts.google.com/o/oauth2/v2/auth?" + form({ client_id: cfg.google_client_id, redirect_uri: cb, response_type: "code", access_type: "offline", prompt: "consent", state, scope: "https://www.googleapis.com/auth/youtube.upload https://www.googleapis.com/auth/youtube.readonly https://www.googleapis.com/auth/youtube https://www.googleapis.com/auth/drive.readonly" }); }
  else if (n === "tiktok") { if (!cfg.tiktok_client_key) throw new Error("Save the TikTok client key first.");
    url = "https://www.tiktok.com/v2/auth/authorize/?" + form({ client_key: cfg.tiktok_client_key, redirect_uri: cb, response_type: "code", state, scope: "user.info.basic,video.upload" }); }
  else if (n === "x") { if (!cfg.x_client_id) throw new Error("Save the X client ID first.");
    const ver = b64u(crypto.getRandomValues(new Uint8Array(48))), ch = b64u(new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(ver))));
    await env.SL.put("pkce:" + state, ver, { expirationTtl: 900 });
    url = "https://x.com/i/oauth2/authorize?" + form({ response_type: "code", client_id: cfg.x_client_id, redirect_uri: cb, scope: "tweet.read tweet.write users.read media.write offline.access", state, code_challenge: ch, code_challenge_method: "S256" }); }
  else throw new Error("Unknown network");
  return Response.redirect(url, 302);
}
async function callback(n, u, env) {
  const state = u.searchParams.get("state"), code = u.searchParams.get("code");
  const want = state && await env.SL.get("state:" + state), ver = n === "x" && state ? await env.SL.get("pkce:" + state) : null;
  if (!want || want !== n) return new Response("This sign-in link has expired. Start again from the setup page.", { status: 400 });
  await env.SL.delete("state:" + state);
  if (!code) return new Response("Sign-in was cancelled: " + esc(u.searchParams.get("error_description") || u.searchParams.get("error") || ""), { status: 400, headers: H });
  const cfg = (await kget(env, "cfg")) || {}, cb = `${HOST}/cb/${n}`; let tok;
  if (n === "facebook") {
    const s = await jfetch(`https://graph.facebook.com/${GV}/oauth/access_token?` + form({ client_id: cfg.meta_app_id, client_secret: cfg.meta_app_secret, redirect_uri: cb, code }));
    const l = await jfetch(`https://graph.facebook.com/${GV}/oauth/access_token?` + form({ grant_type: "fb_exchange_token", client_id: cfg.meta_app_id, client_secret: cfg.meta_app_secret, fb_exchange_token: s.access_token }));
    const pg = await jfetch(`https://graph.facebook.com/${GV}/me/accounts?fields=id,name,access_token,instagram_business_account&limit=50&access_token=${l.access_token}`);
    tok = { user_token: l.access_token, pages: (pg.data || []).map(x => ({ id: x.id, name: x.name, access_token: x.access_token, ig: x.instagram_business_account && x.instagram_business_account.id })) };
  } else if (n === "instagram") {
    const s = await jfetch("https://api.instagram.com/oauth/access_token", { method: "POST", body: form({ client_id: cfg.ig_app_id, client_secret: cfg.ig_app_secret, grant_type: "authorization_code", redirect_uri: cb, code }) });
    const l = await jfetch(`https://graph.instagram.com/access_token?` + form({ grant_type: "ig_exchange_token", client_secret: cfg.ig_app_secret, access_token: s.access_token }));
    const me = await jfetch(`https://graph.instagram.com/${GV}/me?fields=user_id,username&access_token=${l.access_token}`);
    tok = { access_token: l.access_token, user_id: me.user_id || s.user_id, username: me.username, refreshed: Date.now() };
  } else if (n === "google") {
    const t = await jfetch("https://oauth2.googleapis.com/token", { method: "POST", body: form({ client_id: cfg.google_client_id, client_secret: cfg.google_client_secret, redirect_uri: cb, grant_type: "authorization_code", code }) });
    let channel = ""; try { const c = await jfetch("https://www.googleapis.com/youtube/v3/channels?part=snippet&mine=true", { headers: { authorization: "Bearer " + t.access_token } }); channel = c.items && c.items[0] && c.items[0].snippet.title; } catch (_) {}
    tok = { refresh_token: t.refresh_token, channel };
  } else if (n === "tiktok") {
    const t0 = await jfetch("https://open.tiktokapis.com/v2/oauth/token/", { method: "POST", headers: { "content-type": "application/x-www-form-urlencoded" }, body: form({ client_key: cfg.tiktok_client_key, client_secret: cfg.tiktok_client_secret, code, grant_type: "authorization_code", redirect_uri: cb }) });
    const t = (t0 && t0.data && t0.data.access_token) ? t0.data : t0;
    if (!t.access_token) throw new Error("TikTok sign-in failed: " + JSON.stringify(t).slice(0, 300));
    let name = ""; try { const i = await jfetch("https://open.tiktokapis.com/v2/user/info/?fields=display_name", { headers: { authorization: "Bearer " + t.access_token } }); name = i.data && i.data.user && i.data.user.display_name; } catch (_) {}
    tok = { refresh_token: t.refresh_token, access_token: t.access_token, expires: Date.now() + (t.expires_in || 0) * 1000, name };
  } else if (n === "x") {
    const t = await jfetch("https://api.x.com/2/oauth2/token", { method: "POST", headers: { "content-type": "application/x-www-form-urlencoded", authorization: "Basic " + btoa(cfg.x_client_id + ":" + cfg.x_client_secret) }, body: form({ grant_type: "authorization_code", code, redirect_uri: cb, code_verifier: ver || "", client_id: cfg.x_client_id }) });
    if (!t.access_token) throw new Error("X sign-in failed: " + JSON.stringify(t).slice(0, 300));
    let username = ""; try { const me = await jfetch("https://api.x.com/2/users/me", { headers: { authorization: "Bearer " + t.access_token } }); username = me.data && me.data.username; } catch (_) {}
    tok = { access_token: t.access_token, refresh_token: t.refresh_token, expires: Date.now() + (t.expires_in || 0) * 1000, username };
  }
  await kput(env, "tok:" + n, tok);
  return Response.redirect(`${HOST}/s/${env.ADMIN}/?msg=${encodeURIComponent(n + " connected.")}`, 303);
}

/* ---------------- posting ---------------- */
async function page(env, want) {
  const fb = await kget(env, "tok:facebook"); if (!fb || !fb.pages || !fb.pages.length) throw new Error("Facebook is not connected.");
  return (want && fb.pages.find(x => x.id === want || x.name.toLowerCase().includes(String(want).toLowerCase()))) || fb.pages[0];
}
async function fbPost(env, a) {
  const pg = await page(env, a.page), base = `https://graph.facebook.com/${GV}/${pg.id}`;
  if (a.video_url && a.story) { // Facebook Page video story (shows for 24 hours)
    const st = await jfetch(`${base}/video_stories`, { method: "POST", body: form({ upload_phase: "start", access_token: pg.access_token }) });
    await jfetch(`https://rupload.facebook.com/video-upload/${GV}/${st.video_id}`, { method: "POST", headers: { authorization: "OAuth " + pg.access_token, file_url: a.video_url } });
    const fin = await jfetch(`${base}/video_stories`, { method: "POST", body: form({ upload_phase: "finish", video_id: st.video_id, access_token: pg.access_token }) });
    return { network: "facebook", type: "story", page: pg.name, id: fin.post_id || st.video_id };
  }
  if (a.video_url && a.reel) {
    const st = await jfetch(`${base}/video_reels`, { method: "POST", body: form({ upload_phase: "start", access_token: pg.access_token }) });
    await jfetch(`https://rupload.facebook.com/video-upload/${GV}/${st.video_id}`, { method: "POST", headers: { authorization: "OAuth " + pg.access_token, file_url: a.video_url } });
    const fin = await jfetch(`${base}/video_reels`, { method: "POST", body: form({ upload_phase: "finish", video_id: st.video_id, video_state: a.draft ? "DRAFT" : "PUBLISHED", description: a.text, access_token: pg.access_token }) });
    return { network: "facebook", type: "reel", page: pg.name, id: st.video_id, result: fin };
  }
  if (a.video_url) return { network: "facebook", type: "video", page: pg.name, ...(await jfetch(`${base}/videos`, { method: "POST", body: form({ file_url: a.video_url, description: a.text, published: a.draft ? "false" : "true", access_token: pg.access_token }) })) };
  if (a.image_url) return { network: "facebook", type: "photo", page: pg.name, ...(await jfetch(`${base}/photos`, { method: "POST", body: form({ url: a.image_url, caption: a.text, published: a.draft ? "false" : "true", access_token: pg.access_token }) })) };
  return { network: "facebook", type: "post", page: pg.name, ...(await jfetch(`${base}/feed`, { method: "POST", body: form({ message: a.text, link: a.link, published: a.draft ? "false" : "true", access_token: pg.access_token }) })) };
}
async function igPost(env, a) {
  let ig = await kget(env, "tok:instagram"), G = "https://graph.instagram.com";
  if (!ig) { /* Instagram linked to the Facebook Page: posts through the Page's sign-in (no separate Instagram app needed) */
    const fb = await kget(env, "tok:facebook"), p = fb && fb.pages && fb.pages.find(x => x.ig);
    if (!p) throw new Error("Instagram is not connected. Link the Instagram account to the Facebook Page, then tap Connect Facebook again.");
    ig = { user_id: p.ig, access_token: p.access_token, username: p.name + " (Instagram)" }; G = "https://graph.facebook.com"; }
  const base = `${G}/${GV}/${ig.user_id}`, T = ig.access_token;
  const container = async o => (await jfetch(`${base}/media`, { method: "POST", body: form({ ...o, access_token: T }) })).id;
  const ready = async id => { for (let i = 0; i < 40; i++) { const s = await jfetch(`${G}/${GV}/${id}?fields=status_code,status&access_token=${T}`); if (s.status_code === "FINISHED") return; if (s.status_code === "ERROR") throw new Error("Instagram could not process the media: " + (s.status || "")); await sleep(3000); } throw new Error("Instagram is still processing; try publishing again in a minute."); };
  let id;
  if (a.carousel && a.carousel.length) {
    const kids = []; for (const m of a.carousel.slice(0, 10)) { const k = await container(/\.(mp4|mov)(\?|$)/i.test(m) ? { video_url: m, media_type: "VIDEO", is_carousel_item: "true" } : { image_url: m, is_carousel_item: "true" }); await ready(k); kids.push(k); }
    id = await container({ media_type: "CAROUSEL", children: kids.join(","), caption: a.caption });
  } else if (a.video_url) id = await container({ video_url: a.video_url, media_type: a.story ? "STORIES" : "REELS", caption: a.story ? undefined : a.caption, share_to_feed: a.story ? undefined : "true" });
  else if (a.image_url) id = await container(a.story ? { image_url: a.image_url, media_type: "STORIES" } : { image_url: a.image_url, caption: a.caption });
  else throw new Error("Instagram needs image_url, video_url or carousel.");
  await ready(id);
  const pub = await jfetch(`${base}/media_publish`, { method: "POST", body: form({ creation_id: id, access_token: T }) });
  return { network: "instagram", account: ig.username, id: pub.id };
}
async function googleToken(env) {
  const g = await kget(env, "tok:google"), cfg = (await kget(env, "cfg")) || {}; if (!g || !g.refresh_token) throw new Error("YouTube is not connected.");
  return (await jfetch("https://oauth2.googleapis.com/token", { method: "POST", body: form({ client_id: cfg.google_client_id, client_secret: cfg.google_client_secret, refresh_token: g.refresh_token, grant_type: "refresh_token" }) })).access_token;
}
async function ytQueue(env, n) { // KV "ytq": list of youtube_upload argument objects (with drive_id, publish_at, playlist_id); results go to "ytlog"
  const q = (await kget(env, "ytq")) || [], log = (await kget(env, "ytlog")) || [];
  while (n-- > 0 && q.length) { const a = q[0]; try { const r = await ytUpload(env, a); log.push({ at: new Date().toISOString(), title: a.title, id: r.id, publish_at: r.publish_at, playlist: r.playlist }); q.shift(); } catch (err) { log.push({ at: new Date().toISOString(), title: a.title, error: String(err.message).slice(0, 300) }); break; } }
  await kput(env, "ytq", q); await kput(env, "ytlog", log.slice(-200)); return { left: q.length };
}
async function crossPost(env) { // KV "xq": same items as the YouTube schedule; posts the ones whose publish_at has passed
  const q = (await kget(env, "xq")) || [], log = (await kget(env, "xlog")) || [], now = Date.now(), keep = [];
  for (const a of q) {
    if (Date.parse(a.publish_at) > now + 300000) { keep.push(a); continue; }
    const url = a.drive_id ? (await driveLink(env, a)).url : a.video_url, text = a.title + "\n\n" + (a.description || "").replace(/#shorts\s?/g, "");
    const r = { at: new Date().toISOString(), title: a.title };
    if (a.no_facebook) r.facebook = "skipped"; else try { r.facebook = (await fbPost(env, { text, video_url: url, reel: true })).id; } catch (err) { r.facebook = "error: " + String(err.message).slice(0, 200); }
    if (!a.no_facebook) try { r.fb_story = (await fbPost(env, { video_url: url, story: true })).id; } catch (err) { r.fb_story = "error: " + String(err.message).slice(0, 200); }
    r.caption = ttCaption(a); r.video_url = url;
    if (!(await kget(env, "tt_auto"))) r.tiktok = "skipped (owner posts TikTok by hand; KV tt_auto off)"; else try { r.tiktok = (await ttDraft(env, { video_url: url })).publish_id; } catch (err) { r.tiktok = "error: " + String(err.message).slice(0, 200); }
    log.push(r);
  }
  await kput(env, "xq", keep); await kput(env, "xlog", log.slice(-200)); return { left: keep.length };
}
async function xWeekly(env) { // KV "xw": list of weekly X posts {text, video_url?}; posts the first one, logs to "xwlog"
  if (!(await kget(env, "tok:x"))) return { skipped: "X not connected" };
  const q = (await kget(env, "xw")) || [], log = (await kget(env, "xwlog")) || []; if (!q.length) return { left: 0 };
  const a = q.shift(), r = { at: new Date().toISOString(), text: a.text.slice(0, 60) };
  try { r.id = (await xPost(env, a)).id; } catch (err) { r.error = String(err.message).slice(0, 200); q.unshift(a); }
  await kput(env, "xw", q); await kput(env, "xwlog", log.concat(r).slice(-100)); return r;
}
async function ytQ(env, a) {
  if (a.action === "xq_replace") { await kput(env, "xq", a.items || []); return { xq: (a.items || []).length }; }
  if (a.action === "xq_get") return { xq: ((await kget(env, "xq")) || []).length, log: ((await kget(env, "xlog")) || []).slice(-15) };
  if (a.action === "xw_replace") { await kput(env, "xw", a.items || []); return { xw: (a.items || []).length }; }
  if (a.action === "xw_get") return { xw: ((await kget(env, "xw")) || []).map(x => x.text.slice(0, 50)), log: ((await kget(env, "xwlog")) || []).slice(-10) };
  if (a.action === "xw_run") return xWeekly(env);
  if (a.action === "rd_replace") { await kput(env, "rd", a.items || []); return { rd: (a.items || []).length, page: "/s/<ADMIN>/reddit" }; }
  if (a.action === "rd_get") return { rd: (await kget(env, "rd")) || [], pool: ((await kget(env, "rdpool")) || []).length };
  if (a.action === "rd_pool") { await kput(env, "rdpool", a.items || []); return { pool: (a.items || []).length }; }
  if (a.action === "run") return ytQueue(env, Math.min(6, a.n || 1));
  let q = (await kget(env, "ytq")) || [];
  if (a.action === "append") q = q.concat(a.items || []); else if (a.action === "replace") q = a.items || [];
  if (a.action !== "get") await kput(env, "ytq", q);
  return { queued: q.length, next: q.slice(0, 10).map(x => [x.publish_at, x.title]), log: ((await kget(env, "ytlog")) || []).slice(-15) };
}
async function sig(env, id) { const k = await crypto.subtle.importKey("raw", new TextEncoder().encode(env.ADMIN), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]); return [...new Uint8Array(await crypto.subtle.sign("HMAC", k, new TextEncoder().encode("drive:" + id)))].slice(0, 12).map(b => b.toString(16).padStart(2, "0")).join(""); }
async function driveStream(env, id, req) {
  const at = await googleToken(env), h = { authorization: "Bearer " + at }; const rg = req && req.headers.get("range"); if (rg) h.range = rg;
  const r = await fetch(`https://www.googleapis.com/drive/v3/files/${encodeURIComponent(id)}?alt=media&supportsAllDrives=true`, { headers: h });
  if (!r.ok && r.status !== 206) return new Response("Drive error " + r.status, { status: 502 });
  const o = new Headers(); for (const k of ["content-length", "content-range", "accept-ranges"]) { const v = r.headers.get(k); if (v) o.set(k, v); } o.set("content-type", "video/mp4"); o.set("cache-control", "public, max-age=3600");
  return new Response(r.body, { status: r.status, headers: o });
}
async function driveLink(env, a) { if (!/^[\w-]{10,}$/.test(a.drive_id || "")) throw new Error("drive_id looks wrong"); return { url: `${HOST}/m/${a.drive_id}/${await sig(env, a.drive_id)}.mp4` }; }
async function ytApi(env, a) { // YouTube Data API v3 for the channel: playlists, playlistItems, videos (titles/descriptions), channels (branding)
  const m = (a.method || "GET").toUpperCase(); if (!/^[a-zA-Z]+$/.test(a.resource || "")) throw new Error("resource must be like playlists, playlistItems, videos, channels, search");
  const at = await googleToken(env), q = new URLSearchParams(a.query || {});
  const r = await fetch(`https://www.googleapis.com/youtube/v3/${a.resource}?${q}`, { method: m, headers: { authorization: "Bearer " + at, "content-type": "application/json" }, body: m === "GET" || m === "DELETE" ? undefined : JSON.stringify(a.body || {}) });
  const t = await r.text(); if (!r.ok) throw new Error("YouTube " + r.status + ": " + t.slice(0, 600)); return t ? JSON.parse(t) : { ok: true };
}
async function ytUpload(env, a) {
  const at = await googleToken(env), v = a.drive_id ? await fetch(`https://www.googleapis.com/drive/v3/files/${encodeURIComponent(a.drive_id)}?alt=media&supportsAllDrives=true`, { headers: { authorization: "Bearer " + at } }) : await fetch(a.video_url); if (!v.ok) throw new Error("Could not download the video: " + v.status);
  const len = Number(v.headers.get("content-length") || 0), type = (v.headers.get("content-type") || "video/mp4").split(";")[0];
  const bytes = len ? null : await v.arrayBuffer(), size = len || bytes.byteLength; // long videos stream straight through without being held in memory
  const meta = { snippet: { title: (a.title || "").slice(0, 100), description: a.description || "", tags: a.tags || [], categoryId: "27" }, status: a.publish_at ? { privacyStatus: "private", publishAt: a.publish_at, selfDeclaredMadeForKids: false } : { privacyStatus: a.privacy || "public", selfDeclaredMadeForKids: false } };
  const init = await fetch("https://www.googleapis.com/upload/youtube/v3/videos?uploadType=resumable&part=snippet,status", { method: "POST", headers: { authorization: "Bearer " + at, "content-type": "application/json; charset=UTF-8", "x-upload-content-length": String(size), "x-upload-content-type": type }, body: JSON.stringify(meta) });
  if (!init.ok) throw new Error("YouTube refused the upload: " + (await init.text()).slice(0, 500));
  const r = await fetch(init.headers.get("location"), { method: "PUT", headers: { "content-type": type, "content-length": String(size) }, body: bytes || v.body }); const d = await r.json();
  if (!r.ok) throw new Error("YouTube upload failed: " + JSON.stringify(d).slice(0, 500));
  let playlist; if (a.playlist_id && d.id) { try { await ytApi(env, { resource: "playlistItems", method: "POST", query: { part: "snippet" }, body: { snippet: { playlistId: a.playlist_id, resourceId: { kind: "youtube#video", videoId: d.id } } } }); playlist = a.playlist_id; } catch (e) { playlist = "not added: " + e.message.slice(0, 200); } }
  return { network: "youtube", id: d.id, url: "https://youtu.be/" + d.id, privacy: d.status && d.status.privacyStatus, publish_at: d.status && d.status.publishAt, playlist };
}
async function tiktokToken(env, force) {
  const t = await kget(env, "tok:tiktok"), cfg = (await kget(env, "cfg")) || {}; if (!t) throw new Error("TikTok is not connected.");
  if (!force && t.access_token && t.expires > Date.now() + 60000) return t.access_token;
  const n0 = await jfetch("https://open.tiktokapis.com/v2/oauth/token/", { method: "POST", headers: { "content-type": "application/x-www-form-urlencoded" }, body: form({ client_key: cfg.tiktok_client_key, client_secret: cfg.tiktok_client_secret, grant_type: "refresh_token", refresh_token: t.refresh_token }) });
  const n = (n0 && n0.data && n0.data.access_token) ? n0.data : n0;
  if (!n.access_token) throw new Error("TikTok refresh failed, reconnect TikTok: " + JSON.stringify(n).slice(0, 300));
  Object.assign(t, { access_token: n.access_token, refresh_token: n.refresh_token || t.refresh_token, expires: Date.now() + n.expires_in * 1000 }); await kput(env, "tok:tiktok", t); return t.access_token;
}
async function ttDraft(env, a, retried) { // sends the video to the TikTok app's inbox; the owner adds sounds and posts from the app
  try { return await ttDraft1(env, a, await tiktokToken(env, retried)); } catch (e) { if (!retried && /access_token_invalid|401/.test(String(e.message))) return ttDraft(env, a, true); throw e; }
}
async function ttDraft1(env, a, at) {
  // Our own signed Drive links (HOST/m/<id>/<sig>.mp4) are read straight from Drive: a Worker cannot fetch its own address.
  const own = /^https:\/\/social\.solvinglifewith\.com\/m\/([\w-]{10,})\/([0-9a-f]{24})\.mp4$/.exec(a.video_url || "");
  const v = own && own[2] === await sig(env, own[1]) ? await driveStream(env, own[1]) : await fetch(a.video_url);
  if (!v.ok) throw new Error("Could not download the video (" + v.status + ").");
  const bytes = new Uint8Array(await v.arrayBuffer()), size = bytes.byteLength, chunk = size <= 64e6 ? size : 10e6, count = Math.floor(size / chunk) || 1;
  const init = await jfetch("https://open.tiktokapis.com/v2/post/publish/inbox/video/init/", { method: "POST", headers: { authorization: "Bearer " + at, "content-type": "application/json; charset=UTF-8" }, body: JSON.stringify({ source_info: { source: "FILE_UPLOAD", video_size: size, chunk_size: chunk, total_chunk_count: count } }) });
  const url = init.data.upload_url;
  for (let i = 0; i < count; i++) { const s = i * chunk, e = i === count - 1 ? size : s + chunk; const r = await fetch(url, { method: "PUT", headers: { "content-type": "video/mp4", "content-range": `bytes ${s}-${e - 1}/${size}` }, body: bytes.slice(s, e) }); if (!r.ok && r.status !== 206 && r.status !== 201) throw new Error("TikTok upload failed: " + r.status); }
  return { network: "tiktok", publish_id: init.data.publish_id, note: "Sent to the TikTok app inbox. Open TikTok, tap the notification, add a sound if you like, and post." };
}
function b64u(b) { return btoa(String.fromCharCode(...b)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, ""); }
async function xToken(env, force) {
  const t = await kget(env, "tok:x"), cfg = (await kget(env, "cfg")) || {}; if (!t) throw new Error("X is not connected.");
  if (!force && t.expires > Date.now() + 120000) return t.access_token;
  const n = await jfetch("https://api.x.com/2/oauth2/token", { method: "POST", headers: { "content-type": "application/x-www-form-urlencoded", authorization: "Basic " + btoa(cfg.x_client_id + ":" + cfg.x_client_secret) }, body: form({ grant_type: "refresh_token", refresh_token: t.refresh_token, client_id: cfg.x_client_id }) });
  if (!n.access_token) throw new Error("X token refresh failed: " + JSON.stringify(n).slice(0, 200));
  Object.assign(t, { access_token: n.access_token, refresh_token: n.refresh_token || t.refresh_token, expires: Date.now() + n.expires_in * 1000 }); await kput(env, "tok:x", t); return t.access_token;
}
async function xPost(env, a) { // posts text (links removed: X charges more for links) with an optional MP4 video
  const at = await xToken(env), H2 = { authorization: "Bearer " + at };
  let text = String(a.text || "").replace(/https?:\/\/\S+/g, "").replace(/[ \t]+\n/g, "\n").replace(/\n{3,}/g, "\n\n").trim();
  if ([...text].length > 280) text = [...text].slice(0, 277).join("").replace(/\s+\S*$/, "") + "…";
  const body = { text };
  if (a.video_url) {
    const own = /^https:\/\/social\.solvinglifewith\.com\/m\/([\w-]{10,})\/([0-9a-f]{24})\.mp4$/.exec(a.video_url);
    const v = own && own[2] === await sig(env, own[1]) ? await driveStream(env, own[1]) : await fetch(a.video_url);
    if (!v.ok) throw new Error("Could not download the video (" + v.status + ").");
    const bytes = new Uint8Array(await v.arrayBuffer());
    const init = await jfetch("https://api.x.com/2/media/upload/initialize", { method: "POST", headers: { ...H2, "content-type": "application/json" }, body: JSON.stringify({ media_type: "video/mp4", total_bytes: bytes.byteLength, media_category: "tweet_video" }) });
    const id = init.data.id, seg = 4e6;
    for (let i = 0, k = 0; i < bytes.byteLength; i += seg, k++) { const fd = new FormData(); fd.append("segment_index", String(k)); fd.append("media", new Blob([bytes.slice(i, i + seg)], { type: "video/mp4" }), "v.mp4"); const r = await fetch(`https://api.x.com/2/media/upload/${id}/append`, { method: "POST", headers: H2, body: fd }); if (!r.ok) throw new Error("X upload failed: " + r.status + " " + (await r.text()).slice(0, 200)); }
    let fin = await jfetch(`https://api.x.com/2/media/upload/${id}/finalize`, { method: "POST", headers: H2 }), pi = fin.data && fin.data.processing_info;
    for (let n = 0; pi && pi.state !== "succeeded" && n < 30; n++) { if (pi.state === "failed") throw new Error("X video processing failed."); await new Promise(r => setTimeout(r, Math.min(10, pi.check_after_secs || 3) * 1000)); const st = await jfetch(`https://api.x.com/2/media/upload?command=STATUS&media_id=${id}`, { headers: H2 }); pi = st.data && st.data.processing_info; }
    body.media = { media_ids: [id] };
  }
  const p = await jfetch("https://api.x.com/2/tweets", { method: "POST", headers: { ...H2, "content-type": "application/json" }, body: JSON.stringify(body) });
  return { network: "x", id: p.data && p.data.id };
}
// Reddit helper (Reddit's Data API needs manual approval): drafts in KV "rd" = [{id, sub, kind: "post"|"reply", title, text, thread, done}]
// Page /s/<ADMIN>/reddit lists them; "Open in Reddit" opens the subreddit's submit form with title and text filled in.
function ttCaption(a) { // TikTok inbox drafts carry no text, so each video gets a ready caption to paste (max 2200 characters)
  const d = String(a.description || "").replace(/#\w+/g, "").split("\n").filter(l => l.trim() && !/^General info/.test(l)).join("\n").trim();
  const tags = [...new Set((a.tags || []).map(t => "#" + String(t).replace(/[^A-Za-z0-9]/g, "")).filter(t => t.length > 2).concat(["#taxes", "#taxtips", "#moneytips", "#fyp"]))].slice(0, 8).join(" ");
  return (a.title + "\n\n" + d + "\n\n" + tags).slice(0, 2200);
}
async function tiktokPage(env) {
  const log = ((await kget(env, "xlog")) || []).filter(x => x.caption).slice(-7).reverse(), q = ((await kget(env, "xq")) || []).slice(0, 7);
  const card = (h, cap, vid, i) => `<div class="c"><p class="h">${esc(h)}</p><textarea readonly id="c${i}">${esc(cap)}</textarea><p><button onclick="navigator.clipboard.writeText(document.getElementById('c${i}').value);this.textContent='Copied ✓'">Copy caption</button>${vid ? ` <a class="b" href="${esc(vid)}" target="_blank" rel="noopener">Download video</a>` : ""}</p></div>`;
  return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>TikTok captions</title>
<style>body{font:16px/1.45 system-ui,sans-serif;max-width:720px;margin:0 auto;padding:16px;color:#0F1B2D}h1{font-size:24px}.c{border:1px solid #E4E8EE;border-radius:14px;padding:14px;margin:14px 0}.h{font-weight:700;color:#C2410C;margin:0 0 6px}textarea{width:100%;box-sizing:border-box;min-height:170px;font:15px/1.4 system-ui;border:1px solid #CBD2DC;border-radius:10px;padding:10px}button,.b{display:inline-block;font:700 15px system-ui;padding:10px 14px;border-radius:10px;border:0;background:#0F1B2D;color:#fff;text-decoration:none}.b{background:#0f766e}</style></head><body>
<h1>TikTok captions</h1><p>TikTok inbox drafts arrive without text. Open the draft in TikTok, tap the caption box, paste the caption below, then Post. For a whole week at once: download the videos and schedule them in TikTok Studio on a computer.</p>
<h2>Sent to your TikTok inbox</h2>${log.map((x, i) => card(x.at.slice(0, 10) + " · " + x.title, x.caption, x.video_url, "l" + i)).join("") || "<p>Nothing sent yet.</p>"}
<h2>Coming next</h2>${q.map((a, i) => card(String(a.publish_at).slice(0, 10) + " · " + a.title, ttCaption(a), "", "q" + i)).join("")}</body></html>`;
}
async function redditPage(env, req, act) {
  let d = (await kget(env, "rd")) || [], hist = (await kget(env, "rdhist")) || []; // hist = [{t, sub, promo}] of everything marked done, for pacing
  const now = Date.now(), DAY = 864e5, isPromo = x => x.promo === true || (x.kind === "post" && x.promo !== false);
  if (act && act.startsWith("skip-")) { const id = act.slice(5), i = d.findIndex(x => x.id === id && !x.done); if (i >= 0) { const [x] = d.splice(i, 1); d.push(x); await kput(env, "rd", d); } }
  if (act && act.startsWith("done-")) { const id = act.slice(5), was = d.find(x => x.id === id && !x.done); d = d.map(x => x.id === id ? { ...x, done: now } : x);
    if (was) { hist.push({ t: now, sub: String(was.sub || "").replace(/^r\//, "").toLowerCase(), promo: isPromo(was) }); hist = hist.filter(h => now - h.t < 60 * DAY); await kput(env, "rdhist", hist);
      const pool = (await kget(env, "rdpool")) || [], i = pool.findIndex(x => (x.area || "Taxes") === (was.area || "Taxes")), j = i >= 0 ? i : 0; // next topic from the same area
      if (pool.length) { d.push({ ...pool[j], id: pool[j].id || String(now) }); pool.splice(j, 1); await kput(env, "rdpool", pool); } }
    await kput(env, "rd", d.filter(x => !x.done).concat(d.filter(x => x.done).slice(-30))); d = (await kget(env, "rd")) || []; }
  // pacing rules (Reddit's self-promotion guidance + what keeps new accounts out of spam filters)
  const day = hist.filter(h => now - h.t < DAY), wk = hist.filter(h => now - h.t < 7 * DAY), mo = hist.filter(h => now - h.t < 30 * DAY);
  const helpful = mo.filter(h => !h.promo).length, promos = mo.filter(h => h.promo).length, ratioOk = helpful >= 9 * (promos + 1);
  const lastPromo = sub => Math.max(0, ...hist.filter(h => h.promo && h.sub === sub).map(h => h.t)), anyPromo = Math.max(0, ...hist.filter(h => h.promo).map(h => h.t));
  const promoWait = sub => { const a = lastPromo(sub) + 14 * DAY, b = anyPromo + 3 * DAY, w = Math.max(a, b); return w > now ? w : 0; };
  const fmt = t => new Date(t).toLocaleDateString("en-US", { month: "short", day: "numeric" });
  const dayFull = day.length >= 5, promoDay = day.some(h => h.promo);
  const card = x => {
    const sub = String(x.sub || "").replace(/^r\//, ""), sub_u = encodeURIComponent(sub), promo = isPromo(x);
    const wait = promo && !x.done ? promoWait(sub.toLowerCase()) : 0, block = !x.done && ((promo && (wait || !ratioOk || promoDay)) || dayFull);
    const why = !block ? "" : dayFull ? "5 actions today already. Come back tomorrow so the account doesn't look like a bot." : wait ? `Too soon: wait until ${fmt(wait)} (14 days per group, 3 days between any self-promo).` : promoDay ? "One self-promo per day at most." : `Need more helpful answers first: ${helpful} helpful vs ${promos} promo in the last 30 days. Keep 9 to 1.`;
    const open = x.kind === "post" ? `https://www.reddit.com/r/${sub_u}/submit?type=TEXT&title=${encodeURIComponent(x.title || "")}&text=${encodeURIComponent(x.text || "")}` : (x.thread || `https://www.reddit.com/r/${sub_u}/search/?q=${encodeURIComponent(x.search || "")}&sort=new&t=week`);
    const rules = `https://www.reddit.com/r/${sub_u}/about/rules/`;
    return `<div class="c${x.done ? " d" : ""}${block ? " w" : ""}"><p class="h">${x.kind === "post" ? "POST" : "REPLY"} · r/${esc(sub)}${promo ? " · mentions us" : " · helpful only"}${x.done ? " · done" : ""}</p>${x.title ? `<h3>${esc(x.title)}</h3>` : ""}${x.search ? `<p class="s">Find a thread from this week: search “${esc(x.search)}”. Reply only if your answer fits the question exactly.</p>` : ""}${x.note ? `<p class="n">${esc(x.note)}</p>` : ""}${why ? `<p class="n">⏸ ${esc(why)}</p>` : ""}
<textarea id="t${esc(x.id)}">${esc(x.text || "")}</textarea><p class="s">Edit a few words in your own style before posting; Reddit's filters catch identical text.</p>
${x.x ? `<details><summary class="s">X / Facebook short version</summary><textarea readonly id="x${esc(x.id)}" style="min-height:90px">${esc(x.x)}</textarea><p><button onclick="navigator.clipboard.writeText(document.getElementById('x${esc(x.id)}').value);this.textContent='Copied ✓'">Copy short</button> <a class="b" style="background:#111" href="https://x.com/intent/post?text=${encodeURIComponent(x.x)}" target="_blank" rel="noopener">Post on X (filled in)</a></p></details>` : ""}
<p><button onclick="navigator.clipboard.writeText(document.getElementById('t${esc(x.id)}').value);this.textContent='Copied ✓'">Copy text</button> ${x.kind === "post" && !x.done ? `<label class="s"><input type="checkbox" onchange="document.getElementById('o${esc(x.id)}').style.display=this.checked?'inline-block':'none'"> I read <a href="${esc(rules)}" target="_blank" rel="noopener">r/${esc(sub)} rules</a> and self-promo is allowed</label><br><a class="b" id="o${esc(x.id)}" style="display:none" href="${esc(open)}" target="_blank" rel="noopener">Open in Reddit (filled in)</a>` : `<a class="b" href="${esc(open)}" target="_blank" rel="noopener">Open Reddit</a> <a class="b k" href="${esc(rules)}" target="_blank" rel="noopener">Rules</a>`} ${x.done ? "" : `<a class="b g" href="/s/${env.ADMIN}/reddit/done-${esc(x.id)}">Mark done</a> <a class="b k" href="/s/${env.ADMIN}/reddit/skip-${esc(x.id)}">Skip</a>`}</p></div>`;
  };
  const open = d.filter(x => !x.done), all = new URL(req.url).searchParams.has("all");
  // Focus mode: one task at a time, big buttons, 4 steps. The next task is a helpful reply unless a promo post is allowed today.
  const canPromo = !promoDay && ratioOk && !dayFull, next = dayFull ? null : (open.find(x => !isPromo(x)) || (canPromo ? open.find(x => isPromo(x) && !promoWait(String(x.sub || "").replace(/^r\//, "").toLowerCase())) : null));
  const focus = x => { const sub = String(x.sub || "").replace(/^r\//, ""), sub_u = encodeURIComponent(sub), post = x.kind === "post";
    const find = post ? `https://www.reddit.com/r/${sub_u}/about/rules/` : (x.thread || `https://www.reddit.com/r/${sub_u}/search/?q=${encodeURIComponent(x.search || "")}&restrict_sr=1&sort=new&t=month`);
    const go = `https://www.reddit.com/r/${sub_u}/submit?type=TEXT&title=${encodeURIComponent(x.title || "")}&text=${encodeURIComponent(x.text || "")}`;
    return `<div class="f"><p class="h">${post ? "Today: one post in" : "Today: answer someone in"} r/${esc(sub)}</p>${x.title ? `<h2>${esc(x.title)}</h2>` : `<p class="s">Topic: ${esc(x.search || "")}</p>`}
<ol class="st">${post ? `<li><a class="B" href="${esc(find)}" target="_blank" rel="noopener">1 · Read the group's rules</a><span class="s">Skip this post if self-promotion isn't allowed.</span></li><li><a class="B" href="${esc(go)}" target="_blank" rel="noopener">2 · Open Reddit with the post filled in</a></li><li><span class="s">3 · Change a few words so it sounds like you, then Post.</span></li>`
    : `<li><a class="B" href="${esc(find)}" target="_blank" rel="noopener">1 · Find a question</a><span class="s">Pick a recent post where this answer really fits. None fits? Tap "Skip".</span></li><li><button class="B" onclick="navigator.clipboard.writeText(document.getElementById('ft').value);this.textContent='2 · Copied ✓'">2 · Copy the answer</button></li><li><span class="s">3 · In Reddit tap Reply, paste, change a few words, Post.</span></li>`}</ol>
<textarea id="ft">${esc(x.text || "")}</textarea>
<p class="row"><a class="B ok" href="/s/${env.ADMIN}/reddit/done-${esc(x.id)}">✓ I posted it</a><a class="B k" href="/s/${env.ADMIN}/reddit/skip-${esc(x.id)}">Skip</a></p></div>`; };
  const dots = n => Array.from({ length: 3 }, (_, i) => `<span class="dot${i < n ? " on" : ""}"></span>`).join("");
  return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>Reddit helper</title>
<style>body{font:17px/1.45 system-ui,sans-serif;max-width:640px;margin:0 auto;padding:14px;color:#0F1B2D;background:#F8FAFC}h1{font-size:22px;margin:4px 0}h2{font-size:19px;margin:6px 0}.c,.f{background:#fff;border:1px solid #E4E8EE;border-radius:16px;padding:14px;margin:12px 0}.f{border:2px solid #FF4500}.d{opacity:.5}.w{background:#FFF7ED}.h{font-weight:800;color:#C2410C;margin:0}.s{color:#555;font-size:15px;display:block}.n{background:#F1F5F9;border-radius:8px;padding:8px}textarea{width:100%;box-sizing:border-box;min-height:140px;font:15px/1.4 system-ui;border:1px solid #CBD2DC;border-radius:10px;padding:10px}button,.b{display:inline-block;background:#FF4500;color:#fff;border:0;border-radius:10px;padding:10px 14px;font-weight:700;text-decoration:none;font-size:15px;margin:4px 4px 0 0}.B{display:block;text-align:center;background:#FF4500;color:#fff;border:0;border-radius:12px;padding:14px;font:800 17px system-ui;text-decoration:none;margin:6px 0;width:100%;box-sizing:border-box}.ok{background:#0f766e}.k{background:#94A3B8}.g{background:#556}.row{display:flex;gap:8px}.row .B{flex:1}ol.st{padding:0;list-style:none}ol.st li{margin:8px 0}.dot{display:inline-block;width:14px;height:14px;border-radius:50%;background:#E2E8F0;margin-right:6px}.dot.on{background:#0f766e}.m{display:flex;gap:8px}.m div{flex:1;background:#fff;border:1px solid #E4E8EE;border-radius:12px;padding:8px;font-size:14px}.m b{font-size:20px;display:block}.okc{color:#0f766e}.bad{color:#B91C1C}</style></head><body>
<h1>Reddit · u/SolvingLifeLLC</h1>
${all ? "" : `<p>${dots(Math.min(3, day.filter(h => !h.promo).length))} <span class="s" style="display:inline">${day.length >= 3 ? "Goal met for today. More is optional (max 5)." : "Goal: 3 helpful answers a day."}</span></p>
${next ? focus(next) : `<div class="f"><h2>${dayFull ? "All done for today 🎉" : "Nothing waiting"}</h2><p class="s">${dayFull ? "5 actions is the safe daily max. Come back tomorrow." : "Ask Claude for more Reddit drafts."}</p></div>`}
<div class="m"><div><b class="${ratioOk || !promos ? "okc" : "bad"}">${helpful}:${promos}</b>helpful : promo, 30 days (keep 9:1)</div><div><b>${wk.length}</b>actions this week</div><div><b>${open.length}</b>drafts waiting</div></div>
<p><a class="b g" href="?all=1">See all drafts</a></p>`}
${all ? `<p><a class="b g" href="/s/${env.ADMIN}/reddit">← Back to today</a></p>` + (() => { const areas = [...new Set(open.map(x => x.area || "Taxes"))]; return areas.map(a => `<h2>${esc(a)}</h2>` + open.filter(x => (x.area || "Taxes") === a).map(card).join("")).join("") || "<p>No drafts waiting.</p>"; })()
 + `<details><summary><b>How to stay safe</b></summary><ul class="s"><li>One real account, post as yourself, never vote on your own posts.</li><li>Mention our podcast or apps only when it truly answers the question, and say you made it.</li><li>Never paste the same text twice; change a few words.</li><li>If a mod removes something, don't repost it.</li></ul></details>
<h2>Exam talk to watch</h2>${[["Tax questions (r/tax)","subreddit:tax"],["EA / SEE","\"enrolled agent\" exam"],["Series 65","\"series 65\""],["SSDI / EDPNA","SSDI appeal OR EDPNA"],["Customs broker","CBLE OR \"customs broker exam\""],["SIE","\"SIE exam\""]].map(([n, q]) => `<a class="b" href="https://www.reddit.com/search/?q=${encodeURIComponent(q)}&sort=new&t=week" target="_blank" rel="noopener">${esc(n)}</a>`).join("")}
${d.some(x => x.done) ? "<h2>Done</h2>" + d.filter(x => x.done).slice(-10).map(card).join("") : ""}` : ""}
</body></html>`;
}
async function status(env) {
  const o = {}; for (const n of ["facebook", "instagram", "google", "tiktok", "x"]) { let t = await kget(env, "tok:" + n); if (!t && n === "instagram") { const fb = await kget(env, "tok:facebook"), p = fb && fb.pages && fb.pages.find(x => x.ig); if (p) t = { username: "linked to the " + p.name + " Page" }; } o[n === "google" ? "youtube" : n] = t ? (n === "facebook" ? { pages: t.pages.map(x => x.name) } : n === "instagram" ? { username: t.username } : n === "google" ? { channel: t.channel } : n === "x" ? { username: t.username } : { name: t.name }) : "not connected"; }
  return o;
}

/* ---------------- MCP ---------------- */
const TOOLS = [
  { name: "social_status", description: "Show which Solving Life accounts (Facebook Page, Instagram, YouTube, TikTok) are connected.", inputSchema: { type: "object", properties: {} } },
  { name: "facebook_post", description: "(story: true with video_url posts a 24-hour Page story) Post to the Solving Life Facebook Page: text, a link, a photo (image_url), a video (video_url) or a Reel (video_url with reel=true). Media must be a public https URL. Posts publicly unless draft=true.", inputSchema: { type: "object", properties: { text: { type: "string" }, link: { type: "string" }, image_url: { type: "string" }, video_url: { type: "string" }, reel: { type: "boolean" }, story: { type: "boolean" }, draft: { type: "boolean" }, page: { type: "string", description: "Page name or id if more than one" } }, required: ["text"] } },
  { name: "instagram_post", description: "Publish to the Solving Life Instagram: a photo (image_url), a Reel (video_url), a Story (story=true) or a carousel (carousel = list of up to 10 image/video URLs). Media must be a public https URL (JPEG images; MP4 videos).", inputSchema: { type: "object", properties: { caption: { type: "string" }, image_url: { type: "string" }, video_url: { type: "string" }, story: { type: "boolean" }, carousel: { type: "array", items: { type: "string" } } } } },
  { name: "youtube_upload", description: "Upload a video (public https MP4 URL) to the Solving Life YouTube channel. Vertical videos under 3 minutes become Shorts. privacy: public, unlisted or private.", inputSchema: { type: "object", properties: { video_url: { type: "string" }, title: { type: "string" }, description: { type: "string" }, tags: { type: "array", items: { type: "string" } }, privacy: { type: "string", enum: ["public", "unlisted", "private"] }, publish_at: { type: "string", description: "Schedule: ISO time when the video goes public (it stays private until then)" }, playlist_id: { type: "string", description: "Add the video to this playlist" }, drive_id: { type: "string", description: "Google Drive file id of the video (instead of video_url)" } }, required: ["title"] } },
  { name: "drive_video_link", description: "Make a public read-only link (for facebook_post / tiktok_send_to_app video_url) to one video in the Solving Life Google Drive.", inputSchema: { type: "object", properties: { drive_id: { type: "string" } }, required: ["drive_id"] } },
  { name: "youtube_api", description: "Manage the Solving Life YouTube channel through YouTube Data API v3: list/create/update playlists, add videos to playlists (playlistItems), update video titles/descriptions/tags (videos, part=snippet), update channel branding (channels, part=brandingSettings), list uploads (search with forMine=true). Give resource, method, query (e.g. part, mine, id) and body.", inputSchema: { type: "object", properties: { resource: { type: "string" }, method: { type: "string", enum: ["GET", "POST", "PUT", "DELETE"] }, query: { type: "object" }, body: { type: "object" } }, required: ["resource"] } },
  { name: "youtube_queue", description: "Daily auto-upload queue for YouTube (5 a day). action: get (queue + recent log), append (items: youtube_upload argument objects with drive_id or video_url, title, description, tags, playlist_id, publish_at), replace (items), run (upload n now).", inputSchema: { type: "object", properties: { action: { type: "string", enum: ["get", "append", "replace", "run", "xq_get", "xq_replace", "xw_get", "xw_replace", "xw_run", "rd_get", "rd_replace", "rd_pool"] }, items: { type: "array", items: { type: "object" } }, n: { type: "number" } }, required: ["action"] } },
  { name: "x_post", description: "Post to the Solving Life X (Twitter) account: text up to 280 characters (links are removed to keep cost low) and an optional public https MP4 video_url.", inputSchema: { type: "object", properties: { text: { type: "string" }, video_url: { type: "string" } }, required: ["text"] } },
  { name: "hq_ask", description: "Ask the Solving Life HQ assistant (the smart bot inside the HQ dashboard) a question about the business: tasks, leads, clients, money, phone, accounts, history. Returns its answer and any actions it proposes.", inputSchema: { type: "object", properties: { q: { type: "string" }, history: { type: "array", items: { type: "object" } } }, required: ["q"] } },
  { name: "business_mail", description: "Work the Solving Life LLC business mailbox (info@) through HQ. action: search (q = Gmail search, default in:inbox; returns up to 25 threads), thread (id; full messages), send (to, cc, subject, text; optional threadId, inReplyTo, refs to reply in a thread; goes out as Solving Life LLC <info@solvinglifellc.com> with the HQ signature), read | unread | archive | inbox (id), attachment (id = the id of the MESSAGE that holds the file, att = the attachment id from the thread result, name = its file name; saves a copy into the HQ uploads folder in the business Drive and returns its Drive id and link; inline true also returns the file as base64, up to 10 MB). Sending is the owner's message: show him the exact text and get a clear yes first.", inputSchema: { type: "object", properties: { action: { type: "string", enum: ["search", "thread", "send", "read", "unread", "archive", "inbox", "attachment"] }, q: { type: "string" }, id: { type: "string" }, att: { type: "string" }, name: { type: "string" }, inline: { type: "boolean" }, save: { type: "boolean" }, parent: { type: "string" }, to: { type: "string" }, cc: { type: "string" }, subject: { type: "string" }, text: { type: "string" }, threadId: { type: "string" }, inReplyTo: { type: "string" }, refs: { type: "string" } }, required: ["action"] } },
  { name: "hq_api", description: "Call any Solving Life HQ dashboard API as the owner (HQ already holds the business Google, phone and other authorizations). method GET or POST, path starting with /api/, optional query and body. Useful: GET /api/hub (tasks, counts), GET /api/data, GET /api/gw?v=cal (calendar) or v=drive&q=<name or folder id>, POST /api/gw/act {action: event | unevent | mkdir | upload, ...} (upload: file {name, type, data base64 up to 10 MB}, parent folder id), GET /api/inbox, GET /api/ph, GET /api/inv, GET /api/hist, POST /api/hist/add. Anything that sends, posts, pays or deletes needs the owner's clear yes first.", inputSchema: { type: "object", properties: { method: { type: "string", enum: ["GET", "POST"] }, path: { type: "string" }, query: { type: "object" }, body: { type: "object" } }, required: ["path"] } },
  { name: "sign_request", description: "Send a document for signature by private link (works on a phone). Creates one signing link per signer at social.solvinglifewith.com/sign/..., where the signer reads the document, types their full name, ticks the agreement box and presses Sign. The signed record (name, time, network address) is filed as a text file in the business Drive folder given in folder (a Drive folder id) and emailed to the signer with a copy to the business mailbox. send_email true emails each signer their link from the business address: that is the owner's message, so get his clear yes first. Without send_email the links are only returned.", inputSchema: { type: "object", properties: { title: { type: "string" }, doc_url: { type: "string", description: "https link where the signer can read the document" }, statement: { type: "string", description: "What the signer agrees to. Optional." }, signers: { type: "array", items: { type: "object", properties: { name: { type: "string" }, email: { type: "string", description: "Optional. If missing, the signer can type an email or a mobile number on the signing page to receive the code." }, phone: { type: "string", description: "Optional US mobile on file. The signer can get the one-time code by text (sent through the HQ texting line)." }, dob: { type: "string", description: "Optional date of birth on file, YYYY-MM-DD. If given, the signer can confirm identity by typing it (one step, no inbox needed) or still use the emailed code. Only a fingerprint of it is stored." } }, required: ["name"] } }, folder: { type: "string", description: "Drive folder id for the signed record. Optional." }, drive_id: { type: "string", description: "Drive file id of the PDF or Google Doc to seal. The exact PDF is stored, fingerprinted (SHA-256), shown to the signer and filed with the record." }, documents: { type: "array", description: "A packet of up to 8 documents signed in one session: each {title, text (plain text, lines starting with ## are headings; made into a 12-point PDF) or drive_id or doc_url, statement (what the signer agrees to)}. The signer ticks one box per document and signs once. Each document gets its own signed PDF with a certificate.", items: { type: "object" } }, require_code: { type: "boolean", description: "Signer must enter a one-time code emailed to them before signing. Default true." }, send_email: { type: "boolean" } }, required: ["title", "doc_url", "signers"] } },
  { name: "sign_status", description: "Status of signing requests made with sign_request: who has signed, when, and whether the signed record was filed in Drive. Give id for one request, or nothing for the latest 25.", inputSchema: { type: "object", properties: { id: { type: "string" } } } },
  { name: "tiktok_send_to_app", description: "Send a video (public https MP4 URL) to the Solving Life TikTok app's inbox as a draft; the owner finishes and posts it in the TikTok app.", inputSchema: { type: "object", properties: { video_url: { type: "string" } }, required: ["video_url"] } }
];
// HQ bridge: the HQ dashboard (Worker sl-board) is reached through the service binding HQ_APP, never over the internet.
// HQ sits behind Cloudflare Access; a service binding does not pass through Access, so the caller names the user here.
// The MCP endpoint itself is protected by the ADMIN key in its path.
async function hq(env, method, path, query, body) {
  if (!env.HQ_APP) throw new Error("HQ is not linked to this connector yet.");
  path = String(path || ""); if (!/^\/api\/[A-Za-z0-9_\/\-.]*$/.test(path)) throw new Error("path must start with /api/");
  method = String(method || "GET").toUpperCase(); if (method !== "GET" && method !== "POST") throw new Error("GET or POST only");
  const u = new URL("https://hq.internal" + path); for (const [k, v] of Object.entries(query || {})) u.searchParams.set(k, String(v));
  const r = await env.HQ_APP.fetch(new Request(u.toString(), { method, headers: { "cf-access-authenticated-user-email": "info@solvinglifewith.com", "content-type": "application/json", "x-via": "claude-connector" }, body: method === "POST" ? JSON.stringify(body || {}) : undefined }));
  const ct = r.headers.get("content-type") || "", t = await r.text();
  if (/json/.test(ct)) { try { const j = JSON.parse(t); return j; } catch (_) {} }
  return { status: r.status, type: ct, text: t.slice(0, 20000) };
}
const HQ_UPLOADS = "1zTQLMNusrm4Xe0JjD11c_hRpArFenHwH"; // "HQ uploads" folder in the business Drive
async function hqBytes(env, path, query) {
  if (!env.HQ_APP) throw new Error("HQ is not linked to this connector yet.");
  const u = new URL("https://hq.internal" + path); for (const [k, v] of Object.entries(query || {})) u.searchParams.set(k, String(v));
  const r = await env.HQ_APP.fetch(new Request(u.toString(), { method: "GET", headers: { "cf-access-authenticated-user-email": "info@solvinglifewith.com", "x-via": "claude-connector" } }));
  const ct = r.headers.get("content-type") || "";
  if (!r.ok || /json/.test(ct)) { const t = await r.text(); let m = t.slice(0, 300); try { m = JSON.parse(t).error || m; } catch (_) {} throw new Error("HQ did not return the file (" + r.status + "): " + m); }
  return new Uint8Array(await r.arrayBuffer());
}
const extType = n => { const e = (/\.([a-z0-9]{1,5})$/i.exec(n) || [, ""])[1].toLowerCase(); return ({ pdf: "application/pdf", jpg: "image/jpeg", jpeg: "image/jpeg", png: "image/png", gif: "image/gif", csv: "text/csv", txt: "text/plain", html: "text/html", eml: "message/rfc822", doc: "application/msword", docx: "application/vnd.openxmlformats-officedocument.wordprocessingml.document", xls: "application/vnd.ms-excel", xlsx: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", zip: "application/zip" })[e] || "application/octet-stream"; };
async function mailAttachment(env, a) {
  const m = String(a.id || "").trim(), att = String(a.att || "").trim();
  if (!/^[A-Za-z0-9_-]{6,40}$/.test(m) || att.length < 10) throw new Error("attachment needs id (the id of the message that holds the file, from the thread result) and att (the attachment id)");
  const name = String(a.name || "attachment").replace(/[\\/:*?"<>|\r\n]+/g, " ").trim().slice(0, 150) || "attachment";
  const bytes = await hqBytes(env, "/api/gw/att", { m, a: att, n: name });
  if (!bytes.length) throw new Error("HQ returned an empty file");
  if (bytes.length > 10e6) throw new Error("This file is " + Math.round(bytes.length / 1e5) / 10 + " MB; the limit here is 10 MB. Open it in the mailbox instead.");
  const type = extType(name), data = b64bytes(bytes), out = { ok: true, name, type, size: bytes.length, sha256: [...new Uint8Array(await crypto.subtle.digest("SHA-256", bytes))].map(x => x.toString(16).padStart(2, "0")).join("") };
  if (a.save !== false) { const parent = /^[A-Za-z0-9_-]{10,}$/.test(String(a.parent || "")) ? String(a.parent) : HQ_UPLOADS; try { out.drive = await hq(env, "POST", "/api/gw/act", null, { action: "upload", parent, file: { name: "EMAIL ATTACHMENT - " + name, type, data } }); } catch (e) { out.drive = { error: String(e && e.message || e) }; } }
  if (a.inline) out.base64 = data;
  return out;
}
async function bizMail(env, a) {
  const act = String(a.action || "");
  if (act === "attachment") return await mailAttachment(env, a);
  if (act === "search") return await hq(env, "GET", "/api/gw", { v: "mail", q: a.q || "in:inbox" });
  if (act === "thread") return await hq(env, "POST", "/api/gw/act", null, { action: "thread", id: a.id });
  if (act === "send") return await hq(env, "POST", "/api/gw/act", null, { action: "send", to: a.to, cc: a.cc, subject: a.subject, text: a.text, threadId: a.threadId, inReplyTo: a.inReplyTo, refs: a.refs });
  if (["read", "unread", "archive", "inbox"].includes(act)) return await hq(env, "POST", "/api/gw/act", null, { action: act, id: a.id });
  throw new Error("Unknown action " + act);
}
// ---- Signing by link: public page /sign/<token>, records kept in KV, signed record filed in the business Drive through HQ ----
const SIGN_BASE = "https://social.solvinglifewith.com/sign/";
const TURNSTILE_SITEKEY = "0x4AAAAAAGm2T4TMKTRF-03L"; // public site key; the secret lives in the Worker secret TURNSTILE_SECRET
async function humanCheck(env, req, f) {
  if (!env.TURNSTILE_SECRET) return { skipped: true };
  try { const r = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", { method: "POST", body: new URLSearchParams({ secret: env.TURNSTILE_SECRET, response: String(f.get("cf-turnstile-response") || ""), remoteip: req.headers.get("cf-connecting-ip") || "" }) }); const j = await r.json(); return { ok: !!j.success, t: Date.now(), host: j.hostname || "" }; } catch (e) { return { ok: false }; }
}
const b64utf = s => { const b = new TextEncoder().encode(s); let o = ""; for (let i = 0; i < b.length; i++) o += String.fromCharCode(b[i]); return btoa(o); };
const mtTime = t => new Date(t).toLocaleString("en-US", { timeZone: "America/Denver", dateStyle: "long", timeStyle: "short" }) + " Mountain Time";
const signLoc = req => { const c = req.cf || {}; return [c.city, c.region, c.postalCode, c.country].filter(Boolean).join(", ") + (c.latitude ? "; network coordinates " + c.latitude + ", " + c.longitude : "") + (c.timezone ? " (" + c.timezone + ")" : "") + (c.asOrganization ? "; internet provider: " + c.asOrganization + (c.asn ? " (AS" + c.asn + ")" : "") : ""); };
const signDevice = ua => { ua = String(ua || ""); const os = /iPhone|iPad/.test(ua) ? "iPhone/iPad (iOS)" : /Android/.test(ua) ? "Android" : /Windows/.test(ua) ? "Windows" : /Mac OS X/.test(ua) ? "Mac" : /Linux/.test(ua) ? "Linux" : "unknown system"; const br = /Edg\//.test(ua) ? "Edge" : /CriOS|Chrome\//.test(ua) ? "Chrome" : /FxiOS|Firefox\//.test(ua) ? "Firefox" : /Safari\//.test(ua) ? "Safari" : "unknown browser"; return os + ", " + br + (/Mobile/.test(ua) ? ", phone" : ""); };
async function sha256hex(t) { const d = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(t)); return [...new Uint8Array(d)].map(b => b.toString(16).padStart(2, "0")).join(""); }
function signRecordText(r, s) {
  return ["SIGNATURE RECORD - Solving Life LLC", "", "Document: " + r.title, "Document link: " + r.doc_url, "Request id: " + r.id,
    r.doc ? "Sealed document: the signer was shown an exact stored PDF copy, " + r.doc.size + " bytes. SHA-256 fingerprint of that PDF: " + r.doc.sha256 : "Sealed document: none. The signer was given the document link only.",
    r.doc ? "A copy of that exact PDF is filed next to this record. Any change to the PDF changes its fingerprint." : "", "",
    ...(r.docs ? ["DOCUMENTS IN THIS PACKET (each one agreed to separately by its own tick box)", ...r.docs.map((d, i) => (i + 1) + ". " + d.title + " | agreed: " + (s.signed.agreed && s.signed.agreed[i] ? "yes" : "no") + " | statement: " + d.statement + " | sealed PDF " + d.size + " bytes, SHA-256 " + d.sha256), ""] : []),
    "IDENTITY CHECK", s.signed.otp && s.signed.otp.method === "dob" ? "The signer entered a date of birth that matched the date on file with Solving Life LLC, on " + mtTime(s.signed.otp.ok) + ". The date itself is not stored in this record." : s.signed.otp ? "A 6-digit one-time code was sent by " + (s.signed.otp.via === "sms" ? "text message to " : "email to ") + (s.signed.otp.dest || s.email) + (s.signed.otp.supplied ? " (contact given by the signer on the signing page, not on file)" : " (contact on file)") + " on " + mtTime(s.signed.otp.sent) + " and was entered correctly on the signing page on " + mtTime(s.signed.otp.ok) + "." : "No one-time code was required for this request. The signer used the private link sent to " + s.email + ".", "",
    "Statement the signer agreed to:", r.statement, "",
    "Signer (as requested): " + s.name, "Signer email: " + (s.email || "none on file") + (s.email_supplied ? " (given by the signer)" : "") + " | Signer mobile: " + (s.phone || "none on file") + (s.phone_supplied ? " (given by the signer)" : ""), "Full name typed by the signer: " + s.signed.name,
    "Signed: " + mtTime(s.signed.t) + " (" + new Date(s.signed.t).toISOString() + ")",
    "Drawn signature: " + (s.signed.drawn ? "yes, image filed with this record" : "no, typed name only"), "",
    "STAMPS AT SIGNING", "Network address (IP): " + s.signed.ip, "Approximate location from network: " + (s.signed.loc || "not available"),
    "Device: " + signDevice(s.signed.ua), "Browser string: " + s.signed.ua,
    "Device details reported by the browser: " + (s.signed.dev || "not available"),
    "Device model and system reported by the browser: " + (s.signed.model || "not shared by this browser (iPhone and iPad do not share a model name)"),
    "Precise location shared by the signer (GPS, with the signer's permission): " + (s.signed.gps || "not shared"),
    "Human check (Cloudflare Turnstile, blocks automated programs): " + (s.signed.human ? "passed on " + mtTime(s.signed.human) : "not run"),
    "Handwriting data: " + (s.signed.strokes ? s.signed.strokes.n + " strokes, " + s.signed.strokes.pts + " points, drawn in " + s.signed.strokes.ms + " ms; full stroke path with timing and pen pressure is filed with this record" : "none"),
    "Time the signing page was open before signing: " + (s.signed.secs != null ? s.signed.secs + " seconds" : "not available"),
    "Secure connection: " + (s.signed.tls || "yes"), "",
    "LINK HISTORY", "Link emailed: " + (s.emailed ? mtTime(s.emailed) : "not emailed by this system"),
    ...(s.views || []).map((v, i) => "Opened " + (i + 1) + ": " + mtTime(v.t) + "; IP " + v.ip + "; " + (v.loc || "") + "; " + signDevice(v.ua)), "",
    "The signer opened a private link sent to the email above, typed the name shown, ticked the agreement box and pressed Sign.",
    "This is an electronic signature made with the signer's consent to sign electronically."].join("\n");
}
const hexOf = buf => [...new Uint8Array(buf)].map(b => b.toString(16).padStart(2, "0")).join("");
const b64bytes = buf => { const b = new Uint8Array(buf); let o = ""; for (let i = 0; i < b.length; i += 8192) o += String.fromCharCode.apply(null, b.subarray(i, i + 8192)); return btoa(o); };
const isPdf = buf => { const b = new Uint8Array(buf.slice(0, 5)); return b.length === 5 && b[0] === 0x25 && b[1] === 0x50 && b[2] === 0x44 && b[3] === 0x46; };
const docList = r => r.docs || (r.doc ? [{ title: r.title, statement: r.statement, sha256: r.doc.sha256, size: r.doc.size }] : []);
const docKey = (r, i) => r.docs ? "signdoc:" + r.id + ":" + i : "signdoc:" + r.id;
async function textPdf(title, text) {
  const pdf = await PDFDocument.create(), font = await pdf.embedFont(StandardFonts.Helvetica), bold = await pdf.embedFont(StandardFonts.HelveticaBold), ink = rgb(0.04, 0.11, 0.2);
  let pg = pdf.addPage([612, 792]), y = 736;
  const put = (t, size, f, gap) => { const words = pdfSafe(t).split(" "); let line = ""; const flush = () => { if (y < 60) { pg = pdf.addPage([612, 792]); y = 736; } pg.drawText(line, { x: 60, y, size, font: f, color: ink }); y -= size + (gap || 5); line = ""; }; for (const w of words) { const tl = line ? line + " " + w : w; if (f.widthOfTextAtSize(tl, size) > 492 && line) { flush(); line = w; } else line = tl; } if (line) flush(); };
  put(title, 16, bold, 10); y -= 6;
  for (const raw of String(text || "").split("\n")) { const ln = raw.trim(); if (!ln) { y -= 8; continue; } if (ln.startsWith("## ")) { y -= 4; put(ln.slice(3), 13, bold, 6); } else put(ln, 12, font, 5); }
  pdf.setTitle(pdfSafe(title)); return await pdf.save();
}
async function signFinal(env, token, i, mode) {
  if (!/^[a-f0-9]{40}$/.test(token)) return new Response("Not found", { status: 404 });
  const tk = await kget(env, "signtok:" + token); if (!tk) return new Response("Not found", { status: 404 });
  const buf = await env.SL.get("signfinal:" + tk.id + ":" + i, "arrayBuffer"); if (!buf) return new Response("The signed copy is not ready yet. Try again in a minute.", { status: 404 });
  const r = await kget(env, "signreq:" + tk.id), ttl = String((r && ((r.docs && r.docs[i] && r.docs[i].title) || r.title)) || "Signed document");
  const fname = "Signed - " + (pdfSafe(ttl).replace(/[^A-Za-z0-9 ._-]+/g, " ").replace(/\s+/g, " ").trim().slice(0, 90) || "document") + ".pdf";
  // The link in the email opens a page with a clear Download button; ?get=file downloads, ?get=view opens the PDF in the browser.
  if (mode !== "file" && mode !== "view") { const base = SIGN_BASE + token + "/signed?d=" + i; return signShell("Signed copy: " + ttl, `<h1>Your signed copy</h1><div class="c"><p class="ok">Signed by all parties.</p><p><b>${esc(ttl)}</b></p><p>PDF with the signature certificate, ${Math.max(1, Math.round(buf.byteLength / 1024))} KB.</p></div><a class="d" href="${esc(base)}&get=file" download="${esc(fname)}">Download signed PDF</a><p style="text-align:center;margin-top:14px"><a href="${esc(base)}&get=view">Open it in the browser instead</a></p><small>Keep this file for your records. Solving Life LLC keeps the original.</small>`); }
  return new Response(buf, { headers: { "content-type": "application/pdf", "content-disposition": (mode === "file" ? "attachment" : "inline") + "; filename=\"" + fname + "\"", "x-robots-tag": "noindex", "cache-control": "no-store" } });
}
// Private file route into the business Google Drive (through HQ). An owner call makes a one-time ticket (15 minutes);
// the file is then POSTed raw to /up/<token>. No public listing, no reuse.
async function driveTicket(env, a) {
  const name = String(a.name || "").replace(/[\\/:*?"<>|]+/g, " ").trim().slice(0, 180), parent = String(a.parent || "").trim();
  const kind = a.kind === "oc_import" ? "oc_import" : "drive", offer = String(a.offer || "").slice(0, 40);
  if (kind === "oc_import") { if (!offer) throw new Error("offer is required for an outreach import"); const token = [...crypto.getRandomValues(new Uint8Array(20))].map(b => b.toString(16).padStart(2, "0")).join(""); await env.SL.put("upt:" + token, JSON.stringify({ kind, offer }), { expirationTtl: 900 }); return { ok: true, upload_url: "https://social.solvinglifewith.com/up/" + token, kind, offer, expires_in_minutes: 15, how: "POST the CSV text to upload_url once; it goes to HQ outreach import for that offer" }; }
  if (!name || !/^[A-Za-z0-9_-]{10,}$/.test(parent)) throw new Error("name and parent (Drive folder id) are required");
  const token = [...crypto.getRandomValues(new Uint8Array(20))].map(b => b.toString(16).padStart(2, "0")).join("");
  await env.SL.put("upt:" + token, JSON.stringify({ name, parent, type: String(a.type || "application/octet-stream").slice(0, 80) }), { expirationTtl: 900 });
  return { ok: true, upload_url: "https://social.solvinglifewith.com/up/" + token, name, expires_in_minutes: 15, how: "POST the raw file bytes to upload_url once" };
}
async function driveUp(req, env, token) {
  const J = (o, st) => new Response(JSON.stringify(o), { status: st || 200, headers: { "content-type": "application/json", "cache-control": "no-store" } });
  const t = await env.SL.get("upt:" + token, "json");
  if (!t) return J({ ok: false, error: "Upload ticket not found or already used." }, 404);
  await env.SL.delete("upt:" + token);
  const buf = new Uint8Array(await req.arrayBuffer());
  if (!buf.length || buf.length > 9 * 1024 * 1024) return J({ ok: false, error: "File is empty or over 9 MB." }, 400);
  if (t.kind === "oc_import") { try { const r = await hq(env, "POST", "/api/oc/import", null, { offer: t.offer, text: new TextDecoder().decode(buf) }); return J({ ok: !(r && r.error), offer: t.offer, result: r }); } catch (e) { return J({ ok: false, error: String(e.message || e).slice(0, 200) }, 502); } }
  let bin = ""; for (let i = 0; i < buf.length; i += 32768) bin += String.fromCharCode.apply(null, buf.subarray(i, i + 32768));
  try { const r = await hq(env, "POST", "/api/gw/act", null, { action: "upload", parent: t.parent, file: { name: t.name, type: t.type, data: btoa(bin) } }); return J({ ok: !!(r && r.ok), name: t.name, bytes: buf.length, link: r && r.link, msg: r && (r.msg || r.error) }); }
  catch (e) { return J({ ok: false, error: String(e.message || e).slice(0, 200) }, 502); }
}
async function signFetchDoc(env, a, doc_url) {
  const tries = [];
  if (/^[\w-]{10,}$/.test(String(a.drive_id || ""))) { try { const at = await googleToken(env), h = { authorization: "Bearer " + at }, id = encodeURIComponent(a.drive_id);
    tries.push(() => fetch(`https://www.googleapis.com/drive/v3/files/${id}?alt=media&supportsAllDrives=true`, { headers: h }));
    tries.push(() => fetch(`https://www.googleapis.com/drive/v3/files/${id}/export?mimeType=application/pdf`, { headers: h })); } catch (_) {} }
  tries.push(() => fetch(doc_url, { redirect: "follow" }));
  for (const t of tries) { try { const r = await t(); if (!r.ok) continue; const buf = await r.arrayBuffer(); if (buf.byteLength > 0 && buf.byteLength <= 7 * 1024 * 1024 && isPdf(buf)) return buf; } catch (_) {} }
  return null;
}
async function signDoc(env, token, i = 0) {
  if (!/^[a-f0-9]{40}$/.test(token)) return new Response("Not found", { status: 404 });
  const tk = await kget(env, "signtok:" + token); if (!tk) return new Response("Not found", { status: 404 });
  const rq = await kget(env, "signreq:" + tk.id); if (!rq) return new Response("Not found", { status: 404 });
  const buf = await env.SL.get(docKey(rq, i), "arrayBuffer"); if (!buf) return new Response("Not found", { status: 404 });
  return new Response(buf, { headers: { "content-type": "application/pdf", "content-disposition": "inline; filename=\"document.pdf\"", "x-robots-tag": "noindex", "cache-control": "no-store" } });
}
async function signRead(env, token, i = 0) {
  if (!/^[a-f0-9]{40}$/.test(token)) return new Response("Not found", { status: 404 });
  const tk = await kget(env, "signtok:" + token); if (!tk) return new Response("Not found", { status: 404 });
  const r = await kget(env, "signreq:" + tk.id); if (!r || !docList(r)[i]) return new Response("Not found", { status: 404 });
  const back = SIGN_BASE + token, doc = SIGN_BASE + token + "/doc?d=" + i;
  return new Response(`<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>${esc(docList(r)[i].title)}</title><style>
body{margin:0;background:#e9e4d8;color:#0A1B33;font:16px/1.4 system-ui,-apple-system,Segoe UI,Roboto,sans-serif}
.bar{position:sticky;top:0;z-index:5;background:#0A1B33;padding:10px 12px;display:flex;gap:10px;align-items:center}
.bar a.b{flex:1;text-align:center;background:#0E7C66;color:#fff;text-decoration:none;font-weight:700;padding:13px 10px;border-radius:10px}
.bar a.d{color:#fff;font-size:14px;white-space:nowrap}
#pages{max-width:900px;margin:0 auto;padding:10px}canvas{display:block;width:100%;height:auto;background:#fff;margin:0 0 10px;box-shadow:0 1px 4px rgba(0,0,0,.25)}
#msg{padding:18px;text-align:center}.foot{padding:6px 12px 26px;max-width:900px;margin:0 auto}.foot a{display:block;text-align:center;background:#0E7C66;color:#fff;text-decoration:none;font-weight:700;padding:15px;border-radius:10px}
</style></head><body><div class="bar"><a class="b" href="${esc(back)}">&larr; Back to signing</a><a class="d" href="${esc(doc)}" target="_blank" rel="noopener">Open PDF</a></div>
<div id="msg">Loading the document...</div><div id="pages"></div><div class="foot"><a href="${esc(back)}">Done reading. Go to signing</a></div>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.min.js"></script>
<script>(function(){var m=document.getElementById("msg");if(!window.pdfjsLib){m.innerHTML='The viewer did not load. <a href="${esc(doc)}">Open the PDF</a>, then use your browser back button to return.';return}
pdfjsLib.GlobalWorkerOptions.workerSrc="https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.worker.min.js";
pdfjsLib.getDocument("${esc(doc)}").promise.then(function(pdf){m.textContent=pdf.numPages+" page"+(pdf.numPages>1?"s":"")+". Scroll to read.";var box=document.getElementById("pages"),i=1;
function next(){if(i>pdf.numPages)return;pdf.getPage(i).then(function(pg){var w=Math.min(900,window.innerWidth-20),v0=pg.getViewport({scale:1}),sc=(w/v0.width)*Math.min(2,window.devicePixelRatio||1),v=pg.getViewport({scale:sc}),c=document.createElement("canvas");c.width=v.width;c.height=v.height;box.appendChild(c);pg.render({canvasContext:c.getContext("2d"),viewport:v}).promise.then(function(){i++;next()})})}next()
}).catch(function(){m.innerHTML='The document could not be shown here. <a href="${esc(doc)}">Open the PDF</a>, then use your browser back button to return.'})})();</script></body></html>`, { headers: H });
}
// Everything that follows a signature (record text, Drive copies, confirmation email, HQ alert, signed PDFs). It runs after the
// signer's page has already answered, so a dropped connection cannot stop it, and it can be run again: signRepair() re-runs it for
// any signature that has no "fin" time yet. The drawing and stroke data wait in KV "signfin:<id>:<token>" until it is done.
async function signFinish(env, id, token) {
  const r = await kget(env, "signreq:" + id); if (!r) return "no request";
  const s = r.signers.find(x => x.token === token); if (!s || !s.signed) return "not signed"; if (s.signed.fin) return "already done";
  const pay = (await kget(env, "signfin:" + id + ":" + token)) || {}, strokeJson = String(pay.strokeJson || ""), drawn = String(pay.drawn || ""), name = s.signed.name;
  {
      const body0 = signRecordText(r, s), day = new Date(s.signed.t).toLocaleDateString("en-CA", { timeZone: "America/Denver" });
      s.signed.hash = await sha256hex(body0);
      const rec = body0 + "\n\nRecord fingerprint (SHA-256 of the text above): " + s.signed.hash;
      const base = "SIGNED - " + r.title.replace(/[^\p{L}\p{N} ._-]/gu, "").slice(0, 110) + " - " + name.replace(/[^\p{L}\p{N} ._-]/gu, "") + " - " + day;
      if (r.doc && !r.doc.filed) { try { const pdf = await env.SL.get("signdoc:" + r.id, "arrayBuffer"); if (pdf) { await hq(env, "POST", "/api/gw/act", null, { action: "upload", parent: r.folder || undefined, file: { name: "SEALED COPY - " + r.title.replace(/[^\p{L}\p{N} ._-]/gu, "").slice(0, 110) + " - request " + r.id + ".pdf", type: "application/pdf", data: b64bytes(pdf) } }); r.doc.filed = Date.now(); } } catch (_) {} }
      if (strokeJson) { try { await hq(env, "POST", "/api/gw/act", null, { action: "upload", parent: r.folder || undefined, file: { name: base + " - handwriting stroke data.json", type: "application/json", data: b64utf(JSON.stringify({ note: "Each stroke is a list of points [x, y, milliseconds since the page opened, pen pressure 0-1]. Canvas 560 x 170.", signer: name, request: r.id, strokes: JSON.parse(strokeJson) })) } }); } catch (_) {} }
      if (drawn) { try { const bin = atob(drawn), u8 = new Uint8Array(bin.length); for (let i = 0; i < bin.length; i++) u8[i] = bin.charCodeAt(i); await env.SL.put("signimg:" + r.id + ":" + token, u8.buffer); } catch (_) {} }
      if (drawn) { try { await hq(env, "POST", "/api/gw/act", null, { action: "upload", parent: r.folder || undefined, file: { name: base + " - drawn signature.jpg", type: "image/jpeg", data: drawn } }); } catch (_) {} }
      try { const up = await hq(env, "POST", "/api/gw/act", null, { action: "upload", parent: r.folder || undefined, file: { name: base + ".txt", type: "text/plain", data: b64utf(rec) } }); s.signed.filed = up && (up.id || up.fileId || (up.file && up.file.id) || (up.ok ? "yes" : null)); if (!s.signed.filed) s.signed.file_error = JSON.stringify(up).slice(0, 300); } catch (e) { s.signed.file_error = String(e.message || e).slice(0, 300); }
      try { await hq(env, "POST", "/api/gw/act", null, { action: "send", to: s.email || "info@solvinglifewith.com", cc: s.email ? "info@solvinglifewith.com" : undefined, subject: "Signed: " + r.title, text: "This confirms your electronic signature. Keep this email for your records.\n\n" + rec }); } catch (_) {}
      await kput(env, "signreq:" + r.id, r);
      s.signed.fin = Date.now(); await kput(env, "signreq:" + r.id, r);
      await signEvent(env, r, r.signers.every(x => x.signed) ? "complete" : "signed", name);
      await fileSignedPdf(env, r);
  }
  try { await env.SL.delete("signfin:" + id + ":" + token); } catch (_) {}
  return "done";
}
// Finishes signatures whose follow-up work never completed (older than 2 minutes, last 3 days). Called from sign_status and from each signing page view.
async function signRepair(env) {
  const out = []; const ix = (await kget(env, "sign:index")) || [];
  for (const e of ix.filter(x => Date.now() - x.t < 3 * 864e5).slice(0, 40)) { const r = await kget(env, "signreq:" + e.id); if (!r) continue;
    for (const s of r.signers) if (s.signed && !s.signed.fin && !s.signed.filed && s.signed.t > 1796817000000 && Date.now() - s.signed.t > 120000) { try { out.push(e.id + ": " + await signFinish(env, e.id, s.token)); } catch (x) { out.push(e.id + ": " + String(x.message || x).slice(0, 80)); } if (out.length >= 2) return out; } }
  return out;
}
// Tells HQ about a signing event so the Main board shows who has signed and the owner's phone is alerted (HQ POST /api/signevent).
async function signEvent(env, r, event, who) { try { await hq(env, "POST", "/api/signevent", null, { id: r.id, title: r.title, event, who: who || "", signers: r.signers.map(s => ({ name: s.name, signed: s.signed ? s.signed.t : 0 })) }); } catch (_) {} }
async function signRequest(env, a) {
  const title = String(a.title || "").trim().slice(0, 200), doc_url = String(a.doc_url || "").trim();
  if (!title) throw new Error("title is required");
  if (!/^https:\/\/[^\s"<>]+$/.test(doc_url) && !(Array.isArray(a.documents) && a.documents.length)) throw new Error("doc_url must be an https link to the document");
  const signers = (Array.isArray(a.signers) ? a.signers : []).map(s => ({ name: String(s.name || "").trim().slice(0, 120), email: String(s.email || "").trim().toLowerCase().slice(0, 200), dob: /^\d{4}-\d{2}-\d{2}$/.test(String(s.dob || "")) ? String(s.dob) : "", phone: (d => d.length === 11 && d[0] === "1" ? "+" + d : d.length === 10 ? "+1" + d : "")(String(s.phone || "").replace(/\D/g, "")) })).map(s => ({ ...s, email: /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(s.email) ? s.email : "" })).filter(s => s.name);
  if (!signers.length || signers.length > 10) throw new Error("signers: 1 to 10 entries, each with a name (email and phone optional)");
  const statement = String(a.statement || "I have read this document and I sign it. I agree to sign electronically.").trim().slice(0, 1500);
  const id = crypto.randomUUID().replace(/-/g, "").slice(0, 12), t = Date.now();
  const r = { id, title, doc_url, statement, folder: String(a.folder || "").trim().slice(0, 120), t, signers: [], doc: null, otp: a.require_code !== false };
  const many = Array.isArray(a.documents) ? a.documents.slice(0, 8) : null;
  if (many && many.length) { r.docs = []; for (let i = 0; i < many.length; i++) { const d = many[i] || {}, dt = String(d.title || "Document " + (i + 1)).trim().slice(0, 160); let buf = null; try { buf = d.text ? (await textPdf(dt, String(d.text).slice(0, 60000))).buffer : await signFetchDoc(env, { drive_id: d.drive_id }, String(d.doc_url || doc_url)); } catch (_) {} if (!buf) throw new Error("Document " + (i + 1) + " could not be prepared: give text, a drive_id or a direct PDF link"); await env.SL.put("signdoc:" + id + ":" + i, buf); r.docs.push({ title: dt, statement: String(d.statement || "I have read this document and I agree to it.").trim().slice(0, 600), sha256: hexOf(await crypto.subtle.digest("SHA-256", buf)), size: buf.byteLength }); } }
  const docBuf = many && many.length ? null : await signFetchDoc(env, a, doc_url);
  if (docBuf) { await env.SL.put("signdoc:" + id, docBuf); r.doc = { sha256: hexOf(await crypto.subtle.digest("SHA-256", docBuf)), size: docBuf.byteLength }; }
  for (const s of signers) { const token = (crypto.randomUUID() + crypto.randomUUID()).replace(/-/g, "").slice(0, 40); const dobh = s.dob ? await sha256hex(s.dob + ":" + token) : null; r.signers.push({ name: s.name, email: s.email, phone: s.phone, dobh, token, signed: null, emailed: null }); await kput(env, "signtok:" + token, { id }); }
  if (a.send_email) for (const s of r.signers.filter(x => x.email)) {
    try {
      const m = await hq(env, "POST", "/api/gw/act", null, { action: "send", to: s.email, subject: "Signature requested: " + title,
        text: "Hello " + s.name + ",\n\nSolving Life LLC asks you to read and sign this document:\n\n" + title + "\n\nOpen your private signing link:\n" + SIGN_BASE + s.token + "\n\nOn that page you can read the document, type your full name and press Sign. It takes about one minute and works on a phone. You will get a confirmation email with your signature record.\n\nThis link is for you only. Please do not forward it." });
      s.emailed = m && m.ok ? Date.now() : null; if (!s.emailed) s.email_error = JSON.stringify(m).slice(0, 300);
    } catch (e) { s.email_error = String(e.message || e).slice(0, 300); }
  }
  await kput(env, "signreq:" + id, r);
  const ix = (await kget(env, "sign:index")) || []; ix.unshift({ id, title, t }); await kput(env, "sign:index", ix.slice(0, 300));
  await signEvent(env, r, "created");
  return { ok: true, id, title, documents: r.docs ? r.docs.map(d => ({ title: d.title, sha256: d.sha256, bytes: d.size })) : undefined, sealed_document: r.docs ? "see documents" : r.doc ? { sha256: r.doc.sha256, bytes: r.doc.size } : "NOT SEALED: the document could not be fetched as a PDF, so signers only get the link. Give drive_id of a PDF or Google Doc, or a direct https link to a PDF.", email_code_required: r.otp, signers: r.signers.map(s => ({ name: s.name, email: s.email, link: SIGN_BASE + s.token, emailed: !!s.emailed, email_error: s.email_error || undefined })) };
}
async function signStatus(env, a) {
  let repaired = []; try { repaired = await signRepair(env); } catch (_) {}
  const view = r => ({ id: r.id, title: r.title, doc_url: r.doc_url, sealed_document_sha256: r.doc ? r.doc.sha256 : null, signed_pdf: r.signed_pdf || null, email_code_required: !!r.otp, created: mtTime(r.t), signers: r.signers.map(s => ({ name: s.name, email: s.email, link: SIGN_BASE + s.token, emailed: !!s.emailed, signed: s.signed ? { name: s.signed.name, at: mtTime(s.signed.t), filed: s.signed.filed || null, file_error: s.signed.file_error || undefined } : null })) });
  if (a.id) { const r = await kget(env, "signreq:" + String(a.id)); if (!r) throw new Error("No signing request with that id"); return view(r); }
  const ix = (await kget(env, "sign:index")) || [], out = [];
  for (const e of ix.slice(0, 25)) { const r = await kget(env, "signreq:" + e.id); if (r) out.push(view(r)); }
  return { requests: out };
}
function signShell(title, body) {
  return new Response(`<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>${esc(title)}</title><style>
body{margin:0;background:#FBF6EC;color:#0A1B33;font:17px/1.5 system-ui,-apple-system,Segoe UI,Roboto,sans-serif}main{max-width:620px;margin:0 auto;padding:22px 18px 60px}
.b{font-weight:700;letter-spacing:.02em;color:#0E7C66;font-size:15px;margin-bottom:18px}h1{font-size:24px;line-height:1.25;margin:0 0 14px}
.c{background:#fff;border:1px solid #e4dccb;border-radius:14px;padding:18px;margin:16px 0}a.d{display:block;text-align:center;background:#0A1B33;color:#fff;text-decoration:none;padding:14px;border-radius:10px;font-weight:600}
label{display:block;font-weight:600;margin:14px 0 6px}input[type=text]{width:100%;box-sizing:border-box;font:inherit;padding:13px;border:1.5px solid #0A1B33;border-radius:10px}
.k{display:flex;gap:10px;align-items:flex-start;margin:16px 0;font-weight:400}.k input{width:22px;height:22px;margin-top:2px;flex:none}
button{width:100%;font:inherit;font-weight:700;background:#0E7C66;color:#fff;border:0;padding:15px;border-radius:10px;margin-top:6px}small{color:#5b6472;display:block;margin-top:14px}.e{color:#a11;font-weight:600}.ok{color:#0E7C66;font-weight:700}
</style></head><body><main><div class="b">Solving Life LLC</div>${body}</main></body></html>`, { headers: H });
}
const maskDest = d => d.includes("@") ? d.replace(/^(.).*(@.*)$/, "$1***$2") : "(***) ***-" + d.slice(-4);
const pdfSafe = t => String(t == null ? "" : t).replace(/[\u2018\u2019]/g, "'").replace(/[\u201C\u201D]/g, '"').replace(/[\u2013\u2014]/g, "-").replace(/[^\x20-\x7E\xA1-\xFF]/g, "?");
async function signedPdf(env, r, di = 0) {
  const dd = docList(r)[di] || null, dtitle = dd ? dd.title : r.title;
  const src = dd ? await env.SL.get(docKey(r, di), "arrayBuffer") : null;
  const pdf = src ? await PDFDocument.load(src, { ignoreEncryption: true }) : await PDFDocument.create();
  const font = await pdf.embedFont(StandardFonts.Helvetica), bold = await pdf.embedFont(StandardFonts.HelveticaBold), grey = rgb(0.35, 0.35, 0.35), ink = rgb(0.04, 0.11, 0.2);
  if (src) for (const pg of pdf.getPages()) { try { pg.drawText(pdfSafe("Electronically signed through Solving Life LLC. Request " + r.id + ". Original document SHA-256 " + dd.sha256.slice(0, 24) + "... Signature certificate at the end."), { x: 24, y: 9, size: 6, font, color: grey }); } catch (_) {} }
  for (const s of r.signers.filter(x => x.signed)) {
    let pg = pdf.addPage([612, 792]), y = 748;
    const put = (t, size = 9, f = font, color = ink) => { const words = pdfSafe(t).split(" "); let line = ""; const flush = () => { if (y < 48) { pg = pdf.addPage([612, 792]); y = 748; } pg.drawText(line, { x: 48, y, size, font: f, color }); y -= size + 4; line = ""; }; for (const w of words) { const tryLine = line ? line + " " + w : w; if (f.widthOfTextAtSize(tryLine, size) > 516 && line) { flush(); line = w; } else line = tryLine; } if (line) flush(); };
    put("Signature certificate", 18, bold); y -= 4; put("Solving Life LLC  |  " + dtitle, 10, bold); put("Signer: " + s.signed.name + "  |  Signed " + mtTime(s.signed.t), 10); y -= 6;
    try { const img = await env.SL.get("signimg:" + r.id + ":" + s.token, "arrayBuffer"); if (img) { const j = await pdf.embedJpg(img); pg.drawRectangle({ x: 47, y: y - 87, width: 282, height: 87, borderColor: grey, borderWidth: 0.6 }); pg.drawImage(j, { x: 48, y: y - 86, width: 280, height: 85 }); y -= 98; put("Signature as drawn by the signer", 7, font, grey); y -= 4; } } catch (_) {}
    for (const ln of signRecordText(r, s).split("\n").slice(2)) { if (!ln.trim()) { y -= 5; continue; } const head = /^[A-Z][A-Z ]{6,}$/.test(ln.trim()); put(ln, head ? 9.5 : 8.5, head ? bold : font); }
    if (s.signed.hash) { y -= 4; put("Record fingerprint (SHA-256): " + s.signed.hash, 7.5, font, grey); }
  }
  pdf.setTitle(pdfSafe("Signed: " + dtitle)); pdf.setProducer("Solving Life LLC signing"); pdf.setCreationDate(new Date());
  return await pdf.save();
}
async function fileSignedPdf(env, r) {
  const n = r.signers.filter(x => x.signed).length, all = n === r.signers.length, docs = docList(r), count = Math.max(1, docs.length), out = [];
  for (let i = 0; i < count; i++) {
    try { const bytes = await signedPdf(env, r, i), hash = hexOf(await crypto.subtle.digest("SHA-256", bytes)), dt = docs[i] ? docs[i].title : r.title;
      const up = await hq(env, "POST", "/api/gw/act", null, { action: "upload", parent: r.folder || undefined, file: { name: "SIGNED PDF - " + dt.replace(/[^\p{L}\p{N} ._-]/gu, "").slice(0, 110) + " - request " + r.id + " - " + n + " of " + r.signers.length + " signed.pdf", type: "application/pdf", data: b64bytes(bytes) } });
      if (all) await env.SL.put("signfinal:" + r.id + ":" + i, bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
      out.push({ i, title: dt, sha256: hash, link: (up && up.link) || null, ok: !!(up && up.ok) });
    } catch (e) { out.push({ i, error: String(e.message || e).slice(0, 200) }); }
  }
  let copies = null;
  if (all && out.some(o => o.ok)) { copies = {}; for (const s of r.signers) { if (!s.email) { try { if (s.phone) await hq(env, "POST", "/api/inbox/act", null, { action: "reply", id: "sms:" + s.phone, text: "Solving Life LLC: all parties signed \"" + r.title.slice(0, 60) + "\". Your signed copy: " + SIGN_BASE + s.token + "/signed?d=0" }); copies[s.phone || s.name] = !!s.phone; } catch (_) { copies[s.name] = false; } continue; } try { const m = await hq(env, "POST", "/api/gw/act", null, { action: "send", to: s.email, cc: "info@solvinglifewith.com", subject: "Completed: " + r.title + " (signed by all parties)", text: "Hello " + s.name + ",\n\nAll parties have signed. Your signed copies, each with its signature certificate:\n\n" + out.filter(o => o.ok).map(o => o.title + "\n" + SIGN_BASE + s.token + "/signed?d=" + o.i).join("\n\n") + "\n\nPlease download and keep them. Solving Life LLC keeps the originals in its records." }); copies[s.email] = !!(m && m.ok); } catch (_) { copies[s.email] = false; } } }
  const cur = await kget(env, "signreq:" + r.id); if (cur) { cur.signed_pdf = { t: Date.now(), n, complete: all, files: out, copies_emailed: copies }; await kput(env, "signreq:" + r.id, cur); }
}
async function signPage(req, env, token, ctx) {
  if (!/^[a-f0-9]{40}$/.test(token)) return new Response("Not found", { status: 404 });
  const tk = await kget(env, "signtok:" + token); if (!tk) return new Response("Not found", { status: 404 });
  const r = await kget(env, "signreq:" + tk.id); const s = r && r.signers.find(x => x.token === token); if (!s) return new Response("Not found", { status: 404 });
  const done = () => signShell("Signed: " + r.title, `<h1>Signed</h1><div class="c"><p class="ok">Thank you. Your signature is recorded.</p><p><b>${esc(r.title)}</b></p><p>Signed by ${esc(s.signed.name)}<br>${esc(mtTime(s.signed.t))}</p></div><a class="d" href="${esc(r.doc ? SIGN_BASE + token + "/read" : r.doc_url)}"${r.doc ? "" : ' target="_blank" rel="noopener"'}>Open the document</a><small>A confirmation was sent to ${esc(s.email)}. You can close this page.</small>`);
  if (s.signed) return done();
  let err = "", human = null;
  const docHref = r.doc ? SIGN_BASE + token + "/read" : r.doc_url;
  const fp = r.doc ? `<small>Document fingerprint (SHA-256): <span style="word-break:break-all">${esc(r.doc.sha256)}</span></small>` : "";
  if (r.otp && !(s.otp && s.otp.ok)) {
    let note = "";
    if (req.method === "POST") {
      const f = await req.formData(), act = String(f.get("act") || "");
      s.otp = s.otp || { sends: 0, tries: 0 };
      if (act === "dob" && s.dobh) {
        const dob = String(f.get("dob") || "").trim();
        if (s.otp.tries >= 6) note = "Too many wrong tries. Use the emailed code instead.";
        else if (await sha256hex(dob + ":" + token) === s.dobh) { s.otp.ok = Date.now(); s.otp.method = "dob"; await kput(env, "signreq:" + r.id, r); return Response.redirect(SIGN_BASE + token, 303); }
        else { s.otp.tries++; await kput(env, "signreq:" + r.id, r); note = "That date of birth does not match our records. Try again or use the emailed code."; }
      } else if (act === "send") {
        if (s.otp.sends >= 6) note = "Too many codes were requested. Reply to the email you received and we will help.";
        else { const code = String(100000 + (crypto.getRandomValues(new Uint32Array(1))[0] % 900000)); s.otp.h = await sha256hex(code + ":" + token); s.otp.exp = Date.now() + 10 * 60000; s.otp.sent = Date.now(); s.otp.sends++; s.otp.tries = 0; await kput(env, "signreq:" + r.id, r);
          const via = String(f.get("via") || "email") === "sms" ? "sms" : "email", typed = String(f.get("dest") || "").trim(); let dest = "", supplied = false;
          if (via === "sms") { const d0 = (s.phone || typed).replace(/\D/g, ""), n0 = d0.length === 11 && d0[0] === "1" ? d0.slice(1) : d0; if (n0.length === 10) { dest = "+1" + n0; supplied = !s.phone; } }
          else { const em = s.email || typed.toLowerCase(); if (/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(em)) { dest = em; supplied = !s.email; } }
          if (!dest) { s.otp.h = null; await kput(env, "signreq:" + r.id, r); note = via === "sms" ? "Enter a 10-digit US mobile number, or use the email option if your phone is not a US number." : "Enter a valid email address."; }
          else { s.otp.via = via; s.otp.dest = dest; s.otp.supplied = supplied; await kput(env, "signreq:" + r.id, r);
            try { const mm = via === "sms" ? await hq(env, "POST", "/api/inbox/act", null, { action: "reply", id: "sms:" + dest, text: "Solving Life LLC: your signing code is " + code + ". It works for 10 minutes. If you did not ask for it, ignore this text. Msg&data rates may apply. Reply STOP to opt out." }) : await hq(env, "POST", "/api/gw/act", null, { action: "send", to: dest, subject: "Your signing code: " + code, text: "Your one-time code to sign \"" + r.title + "\" is:\n\n" + code + "\n\nIt works for 10 minutes. If you did not ask for it, ignore this email." });
              if (!mm || mm.error || mm.ok === false) throw new Error((mm && (mm.error || mm.msg)) || "not sent");
              note = "We sent a 6-digit code to " + maskDest(dest) + ". Enter it below." + (via === "sms" ? " If the text does not arrive within a minute, use the email option." : ""); }
            catch (e) { s.otp.h = null; s.otp.last_error = String(e.message || e).slice(0, 160); await kput(env, "signreq:" + r.id, r); note = via === "sms" ? "The code could not be sent by text. Use the email option." : "The code could not be sent. Try again in a minute."; } } }
      } else if (act === "check") {
        const code = String(f.get("code") || "").replace(/\D/g, "");
        if (!s.otp.h || Date.now() > (s.otp.exp || 0)) note = "That code has expired. Ask for a new one.";
        else if (s.otp.tries >= 6) note = "Too many wrong tries. Ask for a new code.";
        else if (await sha256hex(code + ":" + token) === s.otp.h) { s.otp.ok = Date.now(); s.otp.method = "code"; s.otp.h = null; if (s.otp.via === "email" && !s.email) { s.email = s.otp.dest; s.email_supplied = true; } if (s.otp.via === "sms" && !s.phone) { s.phone = s.otp.dest; s.phone_supplied = true; } await kput(env, "signreq:" + r.id, r); return Response.redirect(SIGN_BASE + token, 303); }
        else { s.otp.tries++; await kput(env, "signreq:" + r.id, r); note = "That code is not right. Check the newest email and try again."; }
      }
    }
    const sent = s.otp && s.otp.h && Date.now() < (s.otp.exp || 0);
    return signShell("Sign: " + r.title, `<h1>${esc(r.title)}</h1><p>Hello ${esc(s.name)}. Before you sign, we confirm it is you${s.dobh ? "." : " with a one-time code by text or email."}</p>${note ? `<p class="${/sent a 6-digit/.test(note) ? "ok" : "e"}">${esc(note)}</p>` : ""}
${sent ? `<form method="post" class="c"><input type="hidden" name="act" value="check"><label for="cd">6-digit code</label><input id="cd" type="text" name="code" inputmode="numeric" autocomplete="one-time-code" maxlength="8" required><button type="submit" style="margin-top:14px">Continue</button></form>` : ""}
${s.dobh && !sent ? `<form method="post" class="c"><input type="hidden" name="act" value="dob"><label for="dob">Your date of birth</label><input id="dob" type="date" name="dob" required style="width:100%;box-sizing:border-box;font:inherit;padding:13px;border:1.5px solid #0A1B33;border-radius:10px"><button type="submit" style="margin-top:14px">Continue</button></form><p style="text-align:center;margin:6px 0">or</p>` : ""}
<form method="post" class="c" style="margin-top:10px"><input type="hidden" name="act" value="send"><input type="hidden" name="via" value="sms">${s.phone ? "" : `<label for="ph">Your US mobile number (10 digits, for example 303 555 0100)</label><input id="ph" type="tel" name="dest" inputmode="tel" autocomplete="tel" required style="width:100%;box-sizing:border-box;font:inherit;padding:13px;border:1.5px solid #0A1B33;border-radius:10px">`}<button type="submit" style="margin-top:${s.phone ? 0 : 12}px">${sent ? "Text me a new code" : "Text me a code"}${s.phone ? " at " + esc(maskDest(s.phone)) : ""}</button><small>US numbers only. Outside the United States, use the email option below. By pressing the button you agree to receive one text message with a one-time signing code from Solving Life LLC at (720) 640-1644. Message and data rates may apply. Reply STOP to opt out or HELP for help. Consent is not a condition of any purchase. <a href="https://www.solvinglifellc.com/privacy">Privacy</a> and <a href="https://www.solvinglifellc.com/terms">Terms</a>.</small></form>
<form method="post" class="c"><input type="hidden" name="act" value="send"><input type="hidden" name="via" value="email">${s.email ? "" : `<label for="em">Your email</label><input id="em" type="email" name="dest" autocomplete="email" required style="width:100%;box-sizing:border-box;font:inherit;padding:13px;border:1.5px solid #0A1B33;border-radius:10px">`}<button type="submit" style="margin-top:${s.email ? 0 : 12}px;background:#fff;color:#0A1B33;border:1.5px solid #0A1B33">${sent ? "Email me a new code" : "Email me a code"}${s.email ? " at " + esc(maskDest(s.email)) : ""}</button></form>`);
  }
  if (req.method === "GET" && ctx && ctx.waitUntil) ctx.waitUntil(signRepair(env).catch(() => {}));
  if (req.method === "GET") { s.views = s.views || []; if (s.views.length < 25) { s.views.push({ t: Date.now(), ip: req.headers.get("cf-connecting-ip") || "", loc: signLoc(req), ua: (req.headers.get("user-agent") || "").slice(0, 300) }); await kput(env, "signreq:" + r.id, r); } }
  if (req.method === "POST") {
    const f = await req.formData(), name = String(f.get("name") || "").trim().replace(/\s+/g, " ").slice(0, 120);
    if (name.length < 3 || !/\s/.test(name)) err = "Type your full first and last name.";
    else if (f.get("agree") !== "yes") err = "Tick the box to agree before signing.";
    else if (r.docs && !r.docs.every((d, i) => f.get("agree_" + i) === "yes")) err = "Tick the box under each document before signing.";
    else if (!(human = await humanCheck(env, req, f)).skipped && !human.ok) err = "The human check did not pass. Please wait for the check mark, draw your signature again and press Sign.";
    else {
      const draw = String(f.get("draw") || ""), drawn = /^data:image\/jpeg;base64,[A-Za-z0-9+\/=]{200,120000}$/.test(draw) ? draw.split(",")[1] : "";
      const secs = parseInt(String(f.get("secs") || ""), 10);
      const clean = (k, n) => String(f.get(k) || "").replace(/[^\x20-\x7E]/g, "").slice(0, n);
      let strokes = null, strokeJson = ""; try { const raw = String(f.get("strokes") || ""); if (raw && raw.length < 200000) { const a = JSON.parse(raw); if (Array.isArray(a) && a.length) { const pts = a.reduce((n, k) => n + (Array.isArray(k) ? k.length : 0), 0); const first = a[0][0], lastS = a[a.length - 1], last = lastS[lastS.length - 1]; strokes = { n: a.length, pts, ms: Math.max(0, Math.round((last[2] || 0) - (first[2] || 0))) }; strokeJson = raw; } } } catch (_) {}
      s.signed = { name, t: Date.now(), ip: req.headers.get("cf-connecting-ip") || "", loc: signLoc(req), ua: (req.headers.get("user-agent") || "").slice(0, 300), dev: String(f.get("dev") || "").replace(/[^\x20-\x7E]/g, "").slice(0, 300), secs: Number.isFinite(secs) && secs >= 0 && secs < 86400 ? secs : null, tls: (req.cf && req.cf.tlsVersion) || "yes", drawn: !!drawn, agreed: r.docs ? r.docs.map((d, i) => f.get("agree_" + i) === "yes") : null, human: human && human.ok ? human.t : null, model: clean("model", 200), gps: clean("gps", 120), strokes, otp: r.otp && s.otp && s.otp.ok ? { sent: s.otp.sent, ok: s.otp.ok, method: s.otp.method || "code", via: s.otp.via || "email", dest: s.otp.dest || s.email, supplied: !!s.otp.supplied } : null };
      await kput(env, "signreq:" + r.id, r);
      await kput(env, "signfin:" + r.id + ":" + token, { strokeJson, drawn, t: Date.now() });
      if (ctx && ctx.waitUntil) ctx.waitUntil(signFinish(env, r.id, token)); else await signFinish(env, r.id, token);
      return done();
    }
  }
  return signShell("Sign: " + r.title, `<h1>${esc(r.title)}</h1><p>Hello ${esc(s.name)}. Please read the document, then sign below.</p>${r.docs ? "" : `<a class="d" href="${esc(docHref)}"${r.doc ? "" : ' target="_blank" rel="noopener"'}>Read the document</a>${r.doc ? "" : '<small>The document opens in a new tab. Come back to this tab to sign.</small>'}${fp}`}
<form method="post" class="c">${err ? `<p class="e">${esc(err)}</p>` : ""}${r.docs ? `<p><b>${r.docs.length} documents. Read each one and tick its box. You sign once at the end.</b></p>` + r.docs.map((d, i) => `<div style="border:1px solid #e4dccb;border-radius:12px;padding:12px;margin:10px 0"><p style="margin:0 0 8px"><b>${i + 1}. ${esc(d.title)}</b></p><a class="d" style="padding:10px" href="${esc(SIGN_BASE + token + "/read?d=" + i)}">Read</a><label class="k" style="margin:12px 0 0"><input type="checkbox" name="agree_${i}" value="yes" required><span>${esc(d.statement)}</span></label></div>`).join("") : `<p>${esc(r.statement)}</p>`}<label for="n">Type your full name to sign</label><input id="n" type="text" name="name" autocomplete="name" required maxlength="120">
<label>Draw your signature with your finger or mouse</label><canvas id="pad" width="560" height="170" style="width:100%;height:170px;border:1.5px solid #0A1B33;border-radius:10px;background:#fff;touch-action:none"></canvas><p style="margin:6px 0 0"><a href="#" id="clr">Clear</a></p><input type="hidden" name="draw" id="draw"><input type="hidden" name="dev" id="dev"><input type="hidden" name="secs" id="secs"><input type="hidden" name="strokes" id="strokes"><input type="hidden" name="model" id="model"><input type="hidden" name="gps" id="gps">
<label class="k"><input type="checkbox" id="geo"><span>Add my precise location to the record (optional). Your browser will ask for permission.</span></label><small id="geomsg" style="margin-top:-8px"></small>
<label class="k"><input type="checkbox" name="agree" value="yes" required><span>I agree. Typing my name and pressing Sign is my electronic signature.</span></label><div class="cf-turnstile" data-sitekey="${TURNSTILE_SITEKEY}" data-theme="light" style="margin:6px 0 12px"></div><button type="submit">Sign</button></form>
<script src="https://challenges.cloudflare.com/turnstile/v0/api.js" async defer></script>
<script>(function(){var t0=Date.now(),c=document.getElementById("pad"),x=c.getContext("2d"),on=false,ink=false,S=[],cur=null;function bg(){x.fillStyle="#fff";x.fillRect(0,0,c.width,c.height);x.strokeStyle="#0A1B33";x.lineWidth=2.6;x.lineCap="round";x.lineJoin="round";ink=false;S=[]}bg();
function rec(e,p){if(cur&&S.length<400&&cur.length<1500)cur.push([Math.round(p[0]*10)/10,Math.round(p[1]*10)/10,Date.now()-t0,Math.round((e.pressure||0)*100)/100])}
try{if(navigator.userAgentData&&navigator.userAgentData.getHighEntropyValues)navigator.userAgentData.getHighEntropyValues(["model","platform","platformVersion","fullVersionList"]).then(function(v){document.getElementById("model").value=[v.model?"model "+v.model:"",v.platform?"system "+v.platform+" "+(v.platformVersion||""):"",(v.fullVersionList||[]).map(function(b){return b.brand+" "+b.version}).join(", ")].filter(Boolean).join("; ")})}catch(_){}
document.getElementById("geo").addEventListener("change",function(){var m=document.getElementById("geomsg"),g=document.getElementById("gps");g.value="";if(!this.checked){m.textContent="";return}if(!navigator.geolocation){m.textContent="This browser cannot share location.";return}m.textContent="Asking your browser...";navigator.geolocation.getCurrentPosition(function(p){g.value="latitude "+p.coords.latitude.toFixed(6)+", longitude "+p.coords.longitude.toFixed(6)+", accuracy "+Math.round(p.coords.accuracy)+" m";m.textContent="Location added."},function(){m.textContent="Location not shared. You can still sign."},{enableHighAccuracy:true,timeout:15000})});
function pt(e){var r=c.getBoundingClientRect();return[(e.clientX-r.left)*c.width/r.width,(e.clientY-r.top)*c.height/r.height]}
c.addEventListener("pointerdown",function(e){on=true;var p=pt(e);x.beginPath();x.moveTo(p[0],p[1]);cur=[];S.push(cur);rec(e,p);e.preventDefault()});
c.addEventListener("pointermove",function(e){if(!on)return;var p=pt(e);x.lineTo(p[0],p[1]);x.stroke();ink=true;rec(e,p);e.preventDefault()});
["pointerup","pointerleave","pointercancel"].forEach(function(n){c.addEventListener(n,function(){on=false})});
document.getElementById("clr").addEventListener("click",function(e){e.preventDefault();bg()});
document.querySelector("form").addEventListener("submit",function(e){if(!ink){e.preventDefault();alert("Please draw your signature in the box.");return}
document.getElementById("draw").value=c.toDataURL("image/jpeg",0.7);try{document.getElementById("strokes").value=JSON.stringify(S)}catch(_){}document.getElementById("secs").value=Math.round((Date.now()-t0)/1000);
var n=navigator,tz="";try{tz=Intl.DateTimeFormat().resolvedOptions().timeZone}catch(_){}
document.getElementById("dev").value=["screen "+screen.width+"x"+screen.height,"window "+innerWidth+"x"+innerHeight,"pixel ratio "+(window.devicePixelRatio||1),"platform "+(n.platform||""),"language "+(n.language||""),"device time zone "+tz,"touch points "+(n.maxTouchPoints||0)].join("; ")})})();</script>
<small>This private link was sent to ${esc(s.email)}. Recorded with your signature: date and time, network address and internet provider, approximate location, device and browser details, and how your signature was drawn (path, speed and pressure). Precise location is added only if you tick the box. If you would rather sign on paper, reply to the email you received.</small>`);
}

async function mcp(req, env) {
  if (req.method === "GET") return new Response("Method not allowed", { status: 405 });
  if (req.method === "DELETE") return new Response(null, { status: 204 });
  const msg = await req.json(), one = async m => {
    if (m.id === undefined || m.id === null) return null; // notifications
    const ok = result => ({ jsonrpc: "2.0", id: m.id, result }), bad = (code, message) => ({ jsonrpc: "2.0", id: m.id, error: { code, message } });
    if (m.method === "initialize") return ok({ protocolVersion: (m.params && m.params.protocolVersion) || "2025-06-18", capabilities: { tools: {} }, serverInfo: { name: "solving-life-social", version: "1.0.0" }, instructions: "Posts to the Solving Life LLC business accounts and reaches the Solving Life HQ dashboard (business mailbox, calendar, Drive, tasks, HQ assistant). Always show the owner the exact text and media and get a clear yes before calling a tool that posts or sends." });
    if (m.method === "ping") return ok({});
    if (m.method === "tools/list") return ok({ tools: TOOLS });
    if (m.method === "tools/call") {
      const a = (m.params && m.params.arguments) || {}, n = m.params && m.params.name;
      try {
        const out = n === "social_status" ? await status(env) : n === "facebook_post" ? await fbPost(env, a) : n === "instagram_post" ? await igPost(env, a) : n === "youtube_upload" ? await ytUpload(env, a) : n === "youtube_api" ? (String(a.resource || "").startsWith("hq:") ? await hq(env, a.method || "GET", String(a.resource).slice(3), a.query, a.body) : await ytApi(env, a)) : n === "youtube_queue" ? await ytQ(env, a) : n === "drive_video_link" ? await driveLink(env, a) : n === "tiktok_send_to_app" ? await ttDraft(env, a) : n === "x_post" ? await xPost(env, a) : n === "hq_ask" ? await hq(env, "POST", "/api/ask", null, { q: String(a.q || ""), history: a.history || [] }) : n === "business_mail" ? await bizMail(env, a) : n === "hq_api" ? (a.path === "/api/_sign/request" ? await signRequest(env, a.body || {}) : a.path === "/api/_drive/ticket" ? await driveTicket(env, a.body || {}) : a.path === "/api/_sign/status" ? await signStatus(env, a.query || {}) : await hq(env, a.method || "GET", a.path, a.query, a.body)) : n === "sign_request" ? await signRequest(env, a) : n === "sign_status" ? await signStatus(env, a) : null;
        if (out === null) return bad(-32602, "Unknown tool " + n);
        return ok({ content: [{ type: "text", text: JSON.stringify(out, null, 1) }] });
      } catch (e) { return ok({ content: [{ type: "text", text: "Error: " + e.message }], isError: true }); }
    }
    return bad(-32601, "Method not found: " + m.method);
  };
  if (Array.isArray(msg)) { const r = (await Promise.all(msg.map(one))).filter(Boolean); return r.length ? J(r) : new Response(null, { status: 202 }); }
  const r = await one(msg); return r ? J(r) : new Response(null, { status: 202 });
}
