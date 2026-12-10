// Tests for sync/sim.js (private simulator access). Fake QA data only, in-memory KV. Run: node sync/sim.test.mjs
import assert from "node:assert/strict";
import { simRoute, simAllowed, simBundle } from "./sim.js";
import { gzipSync } from "node:zlib";
const kv = () => { const m = new Map(); return { m, async get(k, t) { const v = m.has(k) ? m.get(k) : null; return v != null && t === "json" ? JSON.parse(v) : v; }, async put(k, v) { m.set(k, String(v)); }, async delete(k) { m.delete(k); }, async list({ prefix }) { return { keys: [...m.keys()].filter(k => k.startsWith(prefix)).map(name => ({ name })), list_complete: true }; } }; };
const J = (req, o, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { "content-type": "application/json" } });
const cors = () => ({ "access-control-allow-origin": "https://study.solvinglifewith.com" });
const ADM = ["qa.fake.admin@example.com"], ALW = ["qa.fake.owner@example.com"];
const env = { P: kv() };
await env.P.put("s:owner", JSON.stringify({ email: "qa.fake.owner@example.com" })); await env.P.put("s:admin", JSON.stringify({ email: "qa.fake.admin@example.com" }));
await env.P.put("s:stud", JSON.stringify({ email: "qa.fake.student@example.com" })); const rawKey = crypto.getRandomValues(new Uint8Array(32)), iv = crypto.getRandomValues(new Uint8Array(12));
const ck = await crypto.subtle.importKey("raw", rawKey, "AES-GCM", false, ["encrypt"]);
const ct = new Uint8Array(await crypto.subtle.encrypt({ name: "AES-GCM", iv }, ck, gzipSync("window.QA_FAKE=1;")));
const bin = new Uint8Array(12 + ct.length); bin.set(iv); bin.set(ct, 12);
await env.P.put("simcfg", JSON.stringify({ v: "t1", key: btoa(String.fromCharCode(...rawKey)) }));
globalThis.fetch = async url => url.endsWith("/pro-t1.bin") ? new Response(bin) : new Response("no", { status: 404 });
const go = (path, sub, init) => { const u = new URL("https://sync.example" + path); return simRoute(new Request(u, init), env, u, sub, J, cors, ADM, ALW); };
let r = await go("/sim/bundle?b=pro", "stud"); assert.equal(r.status, 403);
r = await go("/sim/bundle?b=pro", "owner"); assert.equal(r.status, 200); assert.equal(await r.text(), "window.QA_FAKE=1;"); assert.match(r.headers.get("cache-control"), /no-store/);
r = await go("/sim/bundle?b=classic", "owner"); assert.equal(r.status, 503);
r = await go("/admin/sim", "stud", { method: "POST", body: JSON.stringify({ email: "qa.fake.student@example.com" }) }); assert.equal(r.status, 403);
r = await go("/admin/sim", "admin", { method: "POST", body: JSON.stringify({ email: "QA.Fake.Student@example.com", note: "QA Fake tax school" }) }); assert.equal(r.status, 200); assert.equal((await r.json()).list.length, 1);
r = await go("/sim/ok", "stud"); assert.equal((await r.json()).ok, true);
r = await go("/sim/bundle", "stud"); assert.equal(r.status, 200);
await env.P.put("sim:qa.fake.expired@example.com", JSON.stringify({ at: 1, until: 2 })); assert.equal(await simAllowed(env, "qa.fake.expired@example.com", ALW), false);
r = await go("/admin/sim", "admin", { method: "POST", body: JSON.stringify({ email: "qa.fake.student@example.com", on: false }) }); assert.equal((await r.json()).list.length, 1);
r = await go("/sim/ok", "stud"); assert.equal((await r.json()).ok, false);
assert.equal(await env.P.get("simb:pro:t1"), "window.QA_FAKE=1;"); // cached after first decrypt
console.log("PASS sim access: 11 checks");
