// kids-lobby: "who is online" and battle invites for the kids app (Becoming Genius). Owner request Dec 5 2026.
// Separate small Worker so the live solvinglife-seo Worker is not touched. Deployed through the Cloudflare API.
// Privacy: only a hero nickname built here from two fixed word lists, an avatar emoji and a short public key
// are ever shown. No free text, no chat, nothing stored on disk: the list lives in memory and entries expire in 40 s.
const LBA = ["Rocket","Turbo","Cosmic","Mega","Super","Lightning","Galaxy","Ninja","Robo","Captain","Laser","Quantum","Thunder","Pixel","Atomic","Solar","Hyper","Mighty","Brave","Speedy","Clever","Lucky","Jolly","Epic"];
const LBB = ["Panda","Falcon","Dragon","Tiger","Otter","Wizard","Comet","Shark","Fox","Penguin","Phoenix","Rhino","Koala","Wolf","Robot","Eagle","Yeti","Gecko","Lynx","Dolphin","Badger","Cheetah","Owl","Llama"];
const cors = { "access-control-allow-origin": "*", "access-control-allow-methods": "POST, OPTIONS", "access-control-allow-headers": "content-type", "access-control-max-age": "86400" };
const H = { ...cors, "content-type": "application/json", "cache-control": "no-store" };
const J = (o, s) => new Response(JSON.stringify(o), { status: s || 200, headers: H });
const BOT = /bot|crawl|spider|slurp|headless|lighthouse|preview|monitor|curl|wget|python|^$/i;
// Owner Dec 5 2026: "in online use our real nicknames". The name typed in the app is shown, cleaned here:
// letters, digits, spaces only, 16 characters, one or two words, rude words refused. Anything else falls back to the hero name.
const BADW = /(fuck|shit|bitch|cunt|pussy|nigg|nazi|hitler|porn|penis|vagina|whore|slut|rape|bastard|retard|asshole)|^(ass|dick|cock|fag|sex|kill|damn|crap|piss|boob|boobs|tit|tits|butt|poop|poo|pee)$/;
const cleanName = x => { const t = String(x == null ? "" : x).normalize("NFKC").replace(/[^\p{L}\p{N} ]/gu, "").replace(/\s+/g, " ").trim().slice(0, 16).trim(); if (t.length < 2 || /\d{3,}/.test(t) || t.split(" ").length > 2) return ""; if (t.toLowerCase().split(" ").some(w => BADW.test(w)) || BADW.test(t.toLowerCase().replace(/ /g, "")) && /fuck|shit|bitch|cunt|nigg|nazi|porn|whore|slut|rape/.test(t.toLowerCase().replace(/ /g, ""))) return ""; return t; };
const LIVE = 40000, INV = 90000, MAXP = 500;

export class Lobby {
  constructor(state) { this.state = state; this.P = new Map(); this.I = new Map(); }
  async key(id) { const d = await crypto.subtle.digest("SHA-256", new TextEncoder().encode("kids-lobby:" + id)); return [...new Uint8Array(d)].slice(0, 6).map(x => x.toString(16).padStart(2, "0")).join(""); }
  sweep(now) {
    for (const [id, p] of this.P) if (now - p.t > LIVE) this.P.delete(id);
    for (const [id, a] of this.I) { const b = a.filter(x => now - x.t < INV); if (b.length) this.I.set(id, b); else this.I.delete(id); }
  }
  async fetch(req) {
    let b = {}; try { b = JSON.parse(await req.text()); } catch (_) {}
    const id = String(b.id || ""); if (!/^[a-f0-9]{24}$/.test(id)) return J({ err: "id" });
    const now = Date.now(); this.sweep(now);
    const op = String(b.op || "");
    if (op === "bye" || (op === "hi" && b.off)) { this.P.delete(id); this.I.delete(id); return J({ ok: 1, on: [], inv: [], n: 0 }); }
    let me = this.P.get(id);
    if (op === "hi") {
      if (!me) { if (this.P.size >= MAXP) return J({ ok: 1, on: [], inv: [], n: this.P.size }); me = { k: await this.key(id), ch: 0 }; this.P.set(id, me); }
      me.nick = cleanName(b.name) || (LBA[Math.abs(b.a | 0) % LBA.length] + " " + LBB[Math.abs(b.b | 0) % LBB.length]);
      me.av = /^[^\x00-\x7F]{1,8}$/.test(String(b.av || "")) ? String(b.av) : "\u{1F9E0}";
      me.busy = b.busy ? 1 : 0; me.t = now;
      const on = []; for (const [pid, p] of this.P) if (pid !== id) on.push({ k: p.k, nick: p.nick, av: p.av, busy: p.busy });
      on.sort((x, y) => x.busy - y.busy);
      const inv = (this.I.get(id) || []).map(x => ({ k: x.k, nick: x.nick, av: x.av, code: x.code, mode: x.mode }));
      const out = { ok: 1, me: { k: me.k, nick: me.nick }, on: on.slice(0, 30), n: on.length, inv };
      if (me.dec) { out.dec = me.dec; me.dec = ""; }
      return J(out);
    }
    if (!me) return J({ err: "gone" });
    if (op === "ch") {
      const code = String(b.code || ""), mode = String(b.mode || "all").replace(/[^a-z0-9_]/gi, "").slice(0, 16), to = String(b.to || "");
      if (!/^[A-Z]{4}$/.test(code)) return J({ err: "code" });
      if (now - me.ch < 4000) return J({ err: "slow" });
      let tid = ""; for (const [pid, p] of this.P) if (p.k === to) { tid = pid; break; }
      if (!tid || tid === id) return J({ err: "left" });
      if (this.P.get(tid).busy) return J({ err: "busy" });
      const a = (this.I.get(tid) || []).filter(x => x.k !== me.k); if (a.length >= 5) return J({ err: "busy" });
      a.push({ k: me.k, nick: me.nick, av: me.av, code, mode, t: now }); this.I.set(tid, a); me.ch = now;
      return J({ ok: 1 });
    }
    if (op === "no" || op === "yes") {
      const from = String(b.from || ""), a = this.I.get(id) || [], hit = a.find(x => x.k === from);
      this.I.set(id, a.filter(x => x.k !== from));
      if (hit && op === "no") for (const [, p] of this.P) if (p.k === from) p.dec = me.nick;
      return J({ ok: 1 });
    }
    return J({ err: "op" });
  }
}

export default {
  async fetch(req, env) {
    if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
    const u = new URL(req.url);
    if (u.pathname !== "/p" || req.method !== "POST") return J({ err: "bad" }, 404);
    if (BOT.test(req.headers.get("user-agent") || "")) return J({ err: "bad" });
    const len = +(req.headers.get("content-length") || 0); if (len > 700) return J({ err: "big" }, 413);
    return env.LOBBY.get(env.LOBBY.idFromName(u.searchParams.get("r") === "qa" ? "qa" : "kids") /* ?r=qa is a separate room for automated tests, so test players never show to real players */).fetch(req);
  }
};
