// Solving Life Tax Pro simulator access (private: the owner, the team, tax school students and partner offices only).
// The simulator code and cases are never readable in the public site or repo: the build gzips each bundle and encrypts it
// with AES-256-GCM (sim/<b>-<v>.bin on the study site, 12-byte IV first). The key lives only in KV "simcfg" = {v, key}.
// This worker decrypts once per version and caches the JavaScript in KV "simb:<b>:<v>". A signed-in account gets them only when its email is
// on the list: ALWAYS (owner and team) or KV "sim:<email>" = {at, note, until?} added by an admin.
// Routes (Bearer session token): GET /sim/ok -> {ok, email}; GET /sim/bundle?b=pro|classic -> JavaScript;
// GET /admin/sim -> {list}; POST /admin/sim {email, on, note, days?} (ADMINS only).
const okMail = e => /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(e);

export async function simEmail(env, sub) { const w = await env.P.get("s:" + sub, "json"); return String((w && w.email) || "").toLowerCase(); }

export async function simAllowed(env, email, always) {
  if (!email) return false;
  if ((always || []).includes(email)) return true;
  const g = await env.P.get("sim:" + email, "json");
  return !!g && (!g.until || g.until > Date.now());
}

const SIM_SRC = "https://study.solvinglifewith.com/sim/";
export async function simBundle(env, b, fetcher = fetch) {
  const cfg = await env.P.get(b === "qb" ? "simcfg-qb" : "simcfg", "json"); if (!cfg || !cfg.v || !cfg.key) return null;
  const ck = "simb:" + b + ":" + cfg.v, hit = await env.P.get(ck); if (hit) return hit;
  const r = await fetcher(SIM_SRC + b + "-" + cfg.v + ".bin"); if (!r.ok) return null;
  const buf = new Uint8Array(await r.arrayBuffer()), raw = Uint8Array.from(atob(cfg.key), c => c.charCodeAt(0));
  const key = await crypto.subtle.importKey("raw", raw, "AES-GCM", false, ["decrypt"]);
  const gz = await crypto.subtle.decrypt({ name: "AES-GCM", iv: buf.slice(0, 12) }, key, buf.slice(12));
  const js = await new Response(new Blob([gz]).stream().pipeThrough(new DecompressionStream("gzip"))).text();
  await env.P.put(ck, js); return js;
}

export async function simRoute(req, env, u, sub, J, cors, admins, always) {
  const email = await simEmail(env, sub);
  if (u.pathname === "/sim/ok") return J(req, { ok: await simAllowed(env, email, always), email });
  if (u.pathname === "/sim/bundle") {
    if (!(await simAllowed(env, email, always))) return J(req, { error: "This simulator is for Solving Life Tax partners and tax school students. Ask us to add " + (email || "your account") + "." }, 403);
    const q = u.searchParams.get("b"), b = q === "classic" || q === "qb" ? q : "pro";
    const js = await simBundle(env, b);
    if (!js) return J(req, { error: "The simulator is being updated. Try again in a few minutes." }, 503);
    return new Response(js, { headers: { ...cors(req), "content-type": "text/javascript; charset=utf-8", "cache-control": "private, no-store", "x-robots-tag": "noindex" } });
  }
  if (u.pathname === "/admin/sim") {
    if (!admins.includes(email)) return J(req, { error: "Not an admin." }, 403);
    if (req.method === "POST") {
      const { email: e, on, note, days } = await req.json().catch(() => ({})); const m = String(e || "").trim().toLowerCase();
      if (!okMail(m)) return J(req, { error: "Type a valid email address." }, 400);
      if (on === false) await env.P.delete("sim:" + m);
      else await env.P.put("sim:" + m, JSON.stringify({ at: Date.now(), note: String(note || "").slice(0, 120), ...(+days > 0 ? { until: Date.now() + days * 864e5 } : {}) }));
    }
    const list = []; let cursor;
    do { const r = await env.P.list({ prefix: "sim:", cursor }); for (const k of r.keys) list.push({ email: k.name.slice(4), ...((await env.P.get(k.name, "json")) || {}) }); cursor = r.list_complete ? null : r.cursor; } while (cursor);
    return J(req, { always, list });
  }
  return J(req, { error: "Not found" }, 404);
}
