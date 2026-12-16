// Moving Brothers LLC Crew Safety Course: records server (Cloudflare Worker + D1).
// Movers: POST /sync, POST /login, GET /invite?c=. Managers (Google sign-in, admin list in D1): POST /admin/*.
// Built by Solving Life LLC, Dec 15 2026. Source of truth: repo stumbras/ea-exam-app, folder movers-api/.
const ORIGINS = ["https://study.solvinglifewith.com"];
const CLIENT_ID = "184315933690-kq6qmc1qjsi177ht716s3ignsn0osd4u.apps.googleusercontent.com";
const FIRST_ADMINS = ["mindaugaskerbelis@gmail.com", "movingbrothersllc@gmail.com", "linaskerbelis@gmail.com", "info@solvinglifellc.com"];
const ROLES = ["Mover", "Driver", "Mover & Driver"];

const SCHEMA = [
  `CREATE TABLE IF NOT EXISTS movers (id TEXT PRIMARY KEY, email TEXT, first TEXT, last TEXT, dob TEXT, role TEXT, prog TEXT, exam TEXT, signed TEXT, cert TEXT, history TEXT, invite TEXT, created INTEGER, updated INTEGER, archived INTEGER DEFAULT 0)`,
  `CREATE INDEX IF NOT EXISTS movers_email ON movers(email)`,
  `CREATE TABLE IF NOT EXISTS admins (email TEXT PRIMARY KEY, added_by TEXT, added INTEGER)`,
  `CREATE TABLE IF NOT EXISTS invites (code TEXT PRIMARY KEY, name TEXT, contact TEXT, by_email TEXT, created INTEGER, used INTEGER DEFAULT 0)`,
  `CREATE TABLE IF NOT EXISTS log (t INTEGER, who TEXT, what TEXT)`,
  `CREATE TABLE IF NOT EXISTS deleted (id TEXT PRIMARY KEY, t INTEGER, who TEXT)`,
];
let ready = false;
async function setup(env) {
  if (ready) return;
  for (const s of SCHEMA) await env.DB.prepare(s).run();
  try { await env.DB.prepare("ALTER TABLE movers ADD COLUMN edited INTEGER DEFAULT 0").run() } catch (e) {}
  try { await env.DB.prepare("ALTER TABLE movers ADD COLUMN road TEXT").run() } catch (e) {}
  const n = await env.DB.prepare("SELECT COUNT(*) n FROM admins").first();
  if (!n.n) for (const e of FIRST_ADMINS) await env.DB.prepare("INSERT OR IGNORE INTO admins VALUES (?,?,?)").bind(e, "setup", Date.now()).run();
  ready = true;
}

function cors(req) {
  const o = req.headers.get("origin") || "";
  return { "Access-Control-Allow-Origin": ORIGINS.includes(o) ? o : ORIGINS[0], "Access-Control-Allow-Methods": "GET,POST,OPTIONS", "Access-Control-Allow-Headers": "content-type,authorization", "Access-Control-Max-Age": "86400", Vary: "Origin" };
}
const json = (req, o, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { "content-type": "application/json", "cache-control": "no-store", ...cors(req) } });
const clean = (s, n = 80) => String(s == null ? "" : s).replace(/[\u0000-\u001f<>]/g, "").trim().slice(0, n);
const okEmail = e => /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(e) && e.length <= 120;
const okDob = d => /^\d{4}-\d{2}-\d{2}$/.test(d);
const J = (s, d) => { try { return s ? JSON.parse(s) : d } catch (e) { return d } };
const small = (o, max) => { const s = JSON.stringify(o == null ? null : o); return s.length <= max ? s : null };

function mergeProg(a, b) {
  const o = { ...(a || {}) };
  for (const k of Object.keys(b || {})) {
    if (!/^m\d{1,2}$/.test(k)) continue;
    const x = o[k], y = b[k] || {};
    if (!x) { o[k] = y; continue }
    o[k] = { done: !!(x.done || y.done), best: Math.max(x.best || 0, y.best || 0), max: Math.max(x.max || 0, y.max || 0), last: (y.at || 0) > (x.at || 0) ? y.last : x.last, tries: Math.max(x.tries || 0, y.tries || 0), secs: Math.max(x.secs || 0, y.secs || 0), at: Math.max(x.at || 0, y.at || 0) };
  }
  return o;
}
const newer = (a, b) => (!a ? b : !b ? a : (b.at || 0) >= (a.at || 0) ? b : a);
function examMerge(a, b) {
  if (!a) return b || null; if (!b) return a;
  return { tries: Math.max(a.tries || 0, b.tries || 0), best: Math.max(a.best || 0, b.best || 0), last: (b.at || 0) >= (a.at || 0) ? b.last : a.last, passed: !!(a.passed || b.passed), at: Math.max(a.at || 0, b.at || 0), secs: Math.max(a.secs || 0, b.secs || 0) };
}
function pub(r) {
  return { road: J(r.road, []), edited: r.edited || 0, id: r.id, email: r.email, first: r.first, last: r.last, dob: r.dob, role: r.role, prog: J(r.prog, {}), exam: J(r.exam, null), signed: J(r.signed, null), cert: J(r.cert, null), history: J(r.history, []), invite: r.invite, created: r.created, updated: r.updated, archived: r.archived };
}

async function moverSync(req, env, b) {
  const id = clean(b.id, 40), u = b.user || {};
  if (!/^[a-f0-9]{24}$/.test(id)) return json(req, { ok: false, err: "id" }, 400);
  let email = clean(u.email, 120).toLowerCase(), first = clean(u.first, 60), last = clean(u.last, 60), dob = clean(u.dob, 10), role = ROLES.includes(u.role) ? u.role : "Mover";
  if (!okEmail(email) || !first || !last || !okDob(dob)) return json(req, { ok: false, err: "user" }, 400);
  const prog = small(b.prog || {}, 8000), exam = small(b.exam, 1000), signed = small(b.signed, 600), cert = small(b.cert, 600), hist = small(b.history || [], 8000);
  if (prog == null || exam == null || signed == null || cert == null || hist == null) return json(req, { ok: false, err: "size" }, 413);
  const gone = await env.DB.prepare("SELECT id FROM deleted WHERE id=?").bind(id).first();
  if (gone) return json(req, { ok: false, err: "deleted" }, 410);
  const cur = await env.DB.prepare("SELECT * FROM movers WHERE id=?").bind(id).first();
  const now = Date.now();
  if (!cur) {
    const inv = clean(b.invite, 16);
    await env.DB.prepare("INSERT INTO movers (id,email,first,last,dob,role,prog,exam,signed,cert,history,invite,created,updated) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)")
      .bind(id, email, first, last, dob, role, prog, exam, signed, cert, hist, inv, now, now).run();
    if (inv) await env.DB.prepare("UPDATE invites SET used=used+1 WHERE code=?").bind(inv).run();
    return json(req, { ok: true, prog: J(prog, {}) });
  }
  // same person only: email and date of birth must match the stored record
  // a manager may have corrected the name, email or date of birth: the phone that holds this record id takes the office copy
  if (cur.email !== email || cur.dob !== dob) {
    if (cur.edited && b.edited !== cur.edited) return json(req, { ok: false, err: "edited", user: { first: cur.first, last: cur.last, email: cur.email, dob: cur.dob, role: cur.role }, edited: cur.edited }, 409);
    return json(req, { ok: false, err: "owner" }, 403);
  }
  // a yearly refresher (longer history on the phone) starts a fresh round: take the phone's copy as is
  const fresh = J(hist, []).length > J(cur.history, []).length;
  const mp = fresh ? J(prog, {}) : mergeProg(J(cur.prog, {}), J(prog, {}));
  const ex = fresh ? J(exam, null) : examMerge(J(cur.exam, null), J(exam, null)), sg = fresh ? J(signed, null) : newer(J(cur.signed, null), J(signed, null)), ct = fresh ? J(cert, null) : newer(J(cur.cert, null), J(cert, null));
  const hs = J(hist, []).length >= J(cur.history, []).length ? hist : cur.history;
  if (cur.edited && b.edited !== cur.edited) { first = cur.first; last = cur.last; role = cur.role }
  await env.DB.prepare("UPDATE movers SET first=?,last=?,role=?,prog=?,exam=?,signed=?,cert=?,history=?,updated=? WHERE id=?")
    .bind(first, last, role, JSON.stringify(mp), JSON.stringify(ex), JSON.stringify(sg), JSON.stringify(ct), hs, now, id).run();
  return json(req, { ok: true, prog: mp, exam: ex, signed: sg, cert: ct, user: { first, last, email, dob, role }, edited: cur.edited || 0 });
}
async function moverLogin(req, env, b) {
  const email = clean(b.email, 120).toLowerCase(), dob = clean(b.dob, 10);
  if (!okEmail(email) || !okDob(dob)) return json(req, { ok: false }, 400);
  const r = await env.DB.prepare("SELECT * FROM movers WHERE email=? AND dob=? AND archived=0 ORDER BY updated DESC LIMIT 1").bind(email, dob).first();
  if (!r) return json(req, { ok: false });
  const p = pub(r);
  return json(req, { ok: true, id: p.id, user: { first: p.first, last: p.last, dob: p.dob, email: p.email, role: p.role }, prog: p.prog, exam: p.exam, signed: p.signed, cert: p.cert, history: p.history });
}

async function adminWho(req, env) {
  const tok = (req.headers.get("authorization") || "").replace(/^Bearer\s+/i, "");
  if (!tok || tok.length > 4000) return null;
  const r = await fetch("https://oauth2.googleapis.com/tokeninfo?id_token=" + encodeURIComponent(tok));
  if (!r.ok) return null;
  const g = await r.json();
  if (g.aud !== CLIENT_ID || !["accounts.google.com", "https://accounts.google.com"].includes(g.iss) || +g.exp * 1000 < Date.now() || String(g.email_verified) !== "true") return null;
  const em = String(g.email || "").toLowerCase();
  const a = await env.DB.prepare("SELECT email FROM admins WHERE email=?").bind(em).first();
  return a ? { email: em, name: g.name || "" } : { email: em, denied: true };
}
async function admin(req, env, path, b) {
  const who = await adminWho(req, env);
  if (!who) return json(req, { ok: false, err: "signin" }, 401);
  if (who.denied) return json(req, { ok: false, err: "notadmin", email: who.email }, 403);
  const log = what => env.DB.prepare("INSERT INTO log VALUES (?,?,?)").bind(Date.now(), who.email, what.slice(0, 300)).run();
  if (path === "/admin/me") {
    const ad = await env.DB.prepare("SELECT email,added_by,added FROM admins ORDER BY added").all();
    return json(req, { ok: true, me: who, admins: ad.results });
  }
  if (path === "/admin/roster") {
    const rs = await env.DB.prepare("SELECT * FROM movers WHERE archived=0 ORDER BY last,first").all();
    const rm = await env.DB.prepare("SELECT id,first,last,email,role,updated FROM movers WHERE archived=1 ORDER BY updated DESC LIMIT 200").all();
    const inv = await env.DB.prepare("SELECT * FROM invites ORDER BY created DESC LIMIT 200").all();
    return json(req, { ok: true, movers: rs.results.map(pub), removed: rm.results, invites: inv.results, at: Date.now() });
  }
  if (path === "/admin/invite") {
    const a = new Uint8Array(6); crypto.getRandomValues(a);
    const code = [...a].map(x => "23456789ABCDEFGHJKMNPQRSTUVWXYZ"[x % 31]).join("");
    await env.DB.prepare("INSERT INTO invites (code,name,contact,by_email,created) VALUES (?,?,?,?,?)").bind(code, clean(b.name, 80), clean(b.contact, 120), who.email, Date.now()).run();
    await log("invite " + code);
    return json(req, { ok: true, code });
  }
  if (path === "/admin/addadmin") {
    const e = clean(b.email, 120).toLowerCase();
    if (!okEmail(e)) return json(req, { ok: false, err: "email" }, 400);
    await env.DB.prepare("INSERT OR IGNORE INTO admins VALUES (?,?,?)").bind(e, who.email, Date.now()).run();
    await log("add manager " + e);
    return json(req, { ok: true });
  }
  if (path === "/admin/removeadmin") {
    const e = clean(b.email, 120).toLowerCase();
    if (e === who.email) return json(req, { ok: false, err: "self" }, 400);
    const n = await env.DB.prepare("SELECT COUNT(*) n FROM admins").first();
    if (n.n <= 1) return json(req, { ok: false, err: "last" }, 400);
    await env.DB.prepare("DELETE FROM admins WHERE email=?").bind(e).run();
    await log("remove manager " + e);
    return json(req, { ok: true });
  }
  if (path === "/admin/archive") {
    const id = clean(b.id, 40);
    await env.DB.prepare("UPDATE movers SET archived=? WHERE id=?").bind(b.undo ? 0 : 1, id).run();
    await log((b.undo ? "restore " : "archive ") + id);
    return json(req, { ok: true });
  }
  if (path === "/admin/edit") {
    const id = clean(b.id, 40), email = clean(b.email, 120).toLowerCase(), first = clean(b.first, 60), last = clean(b.last, 60), dob = clean(b.dob, 10), role = ROLES.includes(b.role) ? b.role : "";
    if (!okEmail(email) || !first || !last || !okDob(dob) || !role) return json(req, { ok: false, err: "fields" }, 400);
    const cur = await env.DB.prepare("SELECT id FROM movers WHERE id=?").bind(id).first();
    if (!cur) return json(req, { ok: false, err: "missing" }, 404);
    const now = Date.now();
    await env.DB.prepare("UPDATE movers SET first=?,last=?,email=?,dob=?,role=?,edited=?,updated=? WHERE id=?").bind(first, last, email, dob, role, now, now, id).run();
    await log("edit " + id + " -> " + first + " " + last + " " + email + " " + role);
    return json(req, { ok: true });
  }
  if (path === "/admin/road") {
    // behind-the-wheel road check signed off by a manager (kept as a list, newest last)
    const id = clean(b.id, 40);
    const cur = await env.DB.prepare("SELECT road FROM movers WHERE id=?").bind(id).first();
    if (!cur) return json(req, { ok: false, err: "missing" }, 404);
    const items = Array.isArray(b.items) ? b.items.slice(0, 20).map(x => !!x) : [];
    const rec = { at: Date.now(), by: who.email, byName: clean(b.byName, 80), pass: !!b.pass, items, notes: clean(b.notes, 600), truck: clean(b.truck, 40) };
    const list = J(cur.road, []); list.push(rec); while (list.length > 10) list.shift();
    await env.DB.prepare("UPDATE movers SET road=?,updated=? WHERE id=?").bind(JSON.stringify(list), Date.now(), id).run();
    await log("road check " + id + " " + (rec.pass ? "passed" : "needs practice"));
    return json(req, { ok: true, road: list });
  }
  if (path === "/admin/delete") {
    const id = clean(b.id, 40);
    const cur = await env.DB.prepare("SELECT first,last,email FROM movers WHERE id=?").bind(id).first();
    if (!cur) return json(req, { ok: false, err: "missing" }, 404);
    await env.DB.prepare("DELETE FROM movers WHERE id=?").bind(id).run();
    await env.DB.prepare("INSERT OR REPLACE INTO deleted VALUES (?,?,?)").bind(id, Date.now(), who.email).run();
    await log("delete forever " + id + " " + cur.first + " " + cur.last + " " + cur.email);
    return json(req, { ok: true });
  }
  if (path === "/admin/log") {
    const rs = await env.DB.prepare("SELECT * FROM log ORDER BY t DESC LIMIT 200").all();
    return json(req, { ok: true, log: rs.results });
  }
  return json(req, { ok: false, err: "path" }, 404);
}

export default {
  async fetch(req, env) {
    const url = new URL(req.url), path = url.pathname.replace(/\/+$/, "") || "/";
    if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors(req) });
    try {
      await setup(env);
      if (req.method === "GET" && path === "/") return json(req, { ok: true, app: "Moving Brothers LLC Crew Safety Course records" });
      if (req.method === "GET" && path === "/invite") {
        const r = await env.DB.prepare("SELECT code,name FROM invites WHERE code=?").bind(clean(url.searchParams.get("c"), 16)).first();
        return json(req, { ok: !!r, name: r ? r.name : "" });
      }
      if (req.method !== "POST") return json(req, { ok: false }, 405);
      const len = +(req.headers.get("content-length") || 0); if (len > 40000) return json(req, { ok: false, err: "size" }, 413);
      const b = await req.json().catch(() => ({}));
      if (path === "/sync") return moverSync(req, env, b);
      if (path === "/login") return moverLogin(req, env, b);
      if (path.startsWith("/admin/")) return admin(req, env, path, b);
      return json(req, { ok: false }, 404);
    } catch (e) { return json(req, { ok: false, err: "server" }, 500) }
  },
};
