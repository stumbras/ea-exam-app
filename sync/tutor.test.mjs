// Tests for sync/tutor.js (POST /api/tutor). Fake QA data only, mocked HQ_AI service binding, in-memory KV. Run: node sync/tutor.test.mjs
import assert from "node:assert/strict";
import { tutor, systemPrompt, userPrompt, denverDay, callMicro, PAID_DAILY, MONTHLY_CAP_USD } from "./tutor.js";

const kv = () => { const m = new Map(); return { m, async get(k, type) { const v = m.has(k) ? m.get(k) : null; return v != null && type === "json" ? JSON.parse(v) : v; }, async put(k, v) { m.set(k, String(v)); }, async delete(k) { m.delete(k); } }; };
const USERS = {
  paid: { access: "full", email: "qa.fake.paid@example.com" },
  free: { access: "trial", email: "qa.fake.free@example.com" },
  expired: { access: "expired", email: "qa.fake.expired@example.com" },
  owner: { access: "full", email: "linaskerbelis@gmail.com" },
  cristy: { access: "full", email: "cristyesplanada@gmail.com" }
};
const accessOf = async sub => USERS[sub];
let calls = [];
// Mock of the HQ worker behind the service binding: records the request, answers {text, usd} ($0.002 a call).
const hq = (reply = () => ({ status: 200, body: { text: "QA Fake answer: choice B ignores the rule.\nSource: Pub. 17, chapter 1", usd: 0.002 } })) => ({ async fetch(req) {
  calls.push({ url: req.url, method: req.method, hook: req.headers.get("x-tutor-hook"), body: JSON.parse(await req.text()) });
  const r = reply(); if (r.throw) throw new Error("binding down"); return new Response(JSON.stringify(r.body), { status: r.status }); } });
const ENV = (extra = {}) => ({ P: kv(), HQ_AI: hq(), TUTOR_HOOK: "qa-fake-hook", ...extra });
const Q = { exam: "ea1", question: "QA Fake: Who must file?", choices: ["QA Fake A", "QA Fake B", "QA Fake C", "QA Fake D"], picked: "QA Fake B", correct: "QA Fake A", explanation: "QA Fake app explanation.", ask: "" };
const NOW = Date.parse("2026-12-07T18:00:00Z");
let pass = 0; const t = async (name, fn) => { calls = []; await fn(); pass++; console.log("PASS " + name); };

await t("missing HQ_AI binding or missing TUTOR_HOOK gives a friendly message and calls nothing", async () => {
  for (const env of [ENV({ HQ_AI: undefined }), ENV({ TUTOR_HOOK: undefined }), ENV({ TUTOR_HOOK: "" })]) {
    const r = await tutor(env, "paid", accessOf, Q, NOW);
    assert.equal(r.status, 503); assert.equal(r.body.code, "off"); assert.match(r.body.msg, /not available yet/); }
  assert.equal(calls.length, 0);
});

await t("paid user gets an answer; HQ gets {exam, system, prompt, user, team} with the hook header", async () => {
  const env = ENV();
  const r = await tutor(env, "paid", accessOf, Q, NOW);
  assert.equal(r.status, 200); assert.equal(r.body.ok, true); assert.match(r.body.text, /Source: Pub\. 17/); assert.equal(r.body.left, PAID_DAILY - 1);
  const c = calls[0]; assert.equal(c.url, "https://sl-board.internal/tx/tutor"); assert.equal(c.method, "POST"); assert.equal(c.hook, "qa-fake-hook");
  assert.deepEqual(Object.keys(c.body).sort(), ["exam", "prompt", "system", "team", "user"]);
  assert.equal(c.body.exam, "ea1"); assert.equal(c.body.user, "paid"); assert.equal(c.body.team, false);
  assert.match(c.body.prompt, /QA Fake app explanation/); assert.match(c.body.prompt, /Student picked: QA Fake B/); assert.match(c.body.system, /Enrolled Agent/);
  assert.equal(env.P.m.get("tucost:2026-12"), "2000"); // usd 0.002 = 2000 micro-dollars
});

await t("free (trial) and expired users are blocked before any API call", async () => {
  for (const u of ["free", "expired"]) { const r = await tutor(ENV(), u, accessOf, Q, NOW);
    assert.equal(r.status, 403); assert.equal(r.body.code, "paid"); assert.match(r.body.msg, /full access/); }
  assert.equal(calls.length, 0);
});

await t("daily limit: paid user stops after " + PAID_DAILY + " a day, next day opens again", async () => {
  const env = ENV();
  for (let i = 0; i < PAID_DAILY; i++) assert.equal((await tutor(env, "paid", accessOf, Q, NOW)).status, 200);
  const r = await tutor(env, "paid", accessOf, Q, NOW); assert.equal(r.status, 429); assert.equal(r.body.code, "daily");
  assert.equal(calls.length, PAID_DAILY);
  assert.equal((await tutor(env, "paid", accessOf, Q, NOW + 864e5)).status, 200);
});

await t("owner and team accounts are unlimited per user but still count toward the monthly cost", async () => {
  const env = ENV();
  for (let i = 0; i < PAID_DAILY + 5; i++) assert.equal((await tutor(env, i % 2 ? "owner" : "cristy", accessOf, Q, NOW)).status, 200);
  assert.equal(+env.P.m.get("tucost:2026-12"), (PAID_DAILY + 5) * 2000);
  assert.ok(![...env.P.m.keys()].some(k => k.startsWith("tu:"))); assert.ok(calls.every(c => c.body.team === true));
});

await t("global monthly cap stops everyone, team included, and resets next month", async () => {
  const env = ENV(); await env.P.put("tucost:2026-12", String(MONTHLY_CAP_USD * 1e6));
  for (const u of ["paid", "owner"]) { const r = await tutor(env, u, accessOf, Q, NOW); assert.equal(r.status, 429); assert.equal(r.body.code, "cap"); }
  assert.equal(calls.length, 0);
  assert.equal((await tutor(env, "paid", accessOf, Q, Date.parse("2027-01-02T18:00:00Z"))).status, 200);
});

await t("year separation: current EA uses tax year 2025 only, next window tax year 2026 only", async () => {
  for (const e of ["ea1", "ea2", "ea3"]) { const s = systemPrompt(e);
    assert.match(s, /tax year 2025 law and amounts ONLY/); assert.match(s, /Do not quote tax year 2026 amounts/); assert.doesNotMatch(s, /Rev\. Proc\. 2025-32/); }
  const n = systemPrompt("ea_next", 2);
  assert.match(n, /tax year 2026 law and amounts ONLY/); assert.match(n, /Do not quote tax year 2025 amounts/); assert.match(n, /Rev\. Proc\. 2025-32/); assert.match(n, /Part 2/);
  const env = ENV();
  await tutor(env, "paid", accessOf, { ...Q, exam: "ea_next", part: 1 }, NOW); assert.match(calls[0].body.system, /tax year 2026 law and amounts ONLY/);
  await tutor(env, "paid", accessOf, Q, NOW); assert.match(calls[1].body.system, /tax year 2025 law and amounts ONLY/);
});

await t("Series 65 and EDPNA prompts name their official sources; every prompt refuses personal advice", async () => {
  assert.match(systemPrompt("s65"), /Uniform Securities Act/); assert.match(systemPrompt("s65"), /NASAA/);
  const e = systemPrompt("edpna"); assert.match(e, /20 CFR Part 404 Subpart R/); assert.match(e, /POMS/); assert.match(e, /HALLEX/);
  for (const x of ["ea1", "ea_next", "s65", "edpna"]) { const s = systemPrompt(x); assert.match(s, /check the official source/); assert.match(s, /Never give tax, legal or investment advice/); assert.match(s, /Source:/); }
});

await t("bad input, HQ errors, a missing usd and long text are handled", async () => {
  let env = ENV();
  assert.equal((await tutor(env, "paid", accessOf, { ...Q, exam: "kids" }, NOW)).status, 400);
  assert.equal((await tutor(env, "paid", accessOf, { exam: "ea1" }, NOW)).status, 400);
  for (const reply of [() => ({ status: 500, body: { error: "QA Fake internal detail" } }), () => ({ status: 200, body: { error: "QA Fake over HQ cap" } })]) {
    env = ENV({ HQ_AI: hq(reply) }); const r = await tutor(env, "paid", accessOf, Q, NOW);
    assert.equal(r.status, 502); assert.doesNotMatch(JSON.stringify(r.body), /QA Fake (internal|over)/);
    assert.equal(env.P.m.get("tu:paid:" + denverDay(NOW)), undefined); } // failed calls do not use up the daily count
  assert.equal((await tutor(ENV({ HQ_AI: hq(() => ({ throw: 1 })) }), "paid", accessOf, Q, NOW)).body.code, "net");
  env = ENV({ HQ_AI: hq(() => ({ status: 200, body: { text: "QA Fake no usd" } })) }); assert.equal((await tutor(env, "paid", accessOf, Q, NOW)).status, 200);
  assert.ok(+env.P.m.get("tucost:2026-12") >= 3500); // no usd from HQ: counted at a high estimate
  assert.equal(callMicro(0.0123, "", ""), 12300);
  assert.ok(userPrompt({ question: "x".repeat(9000), ask: "y".repeat(9000) }).length < 2700);
});

await t("daily limit resets at Denver midnight, not UTC", async () => {
  assert.equal(denverDay(Date.parse("2026-12-08T05:30:00Z")), "2026-12-07"); assert.equal(denverDay(Date.parse("2026-12-08T07:30:00Z")), "2026-12-08");
});

await t("worker route: POST /api/tutor needs sign-in, then answers a paid QA Fake user through the real access check and HQ_AI", async () => {
  const { default: W } = await import("./worker.js");
  const env = ENV({ SECRET: "qa-fake-secret" });
  const b64u = b => btoa(String.fromCharCode(...new Uint8Array(b))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
  const k = await crypto.subtle.importKey("raw", new TextEncoder().encode(env.SECRET), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const p = "qafake1." + (Date.now() + 864e5), tok = p + "." + b64u(await crypto.subtle.sign("HMAC", k, new TextEncoder().encode(p)));
  await env.P.put("s:qafake1", JSON.stringify({ email: "qa.fake.buyer@example.com" })); await env.P.put("g:qa.fake.buyer@example.com", JSON.stringify({ at: 1 }));
  const req = auth => new Request("https://sync.solvinglifewith.com/api/tutor", { method: "POST", headers: { "content-type": "application/json", origin: "https://study.solvinglifewith.com", ...(auth ? { authorization: "Bearer " + tok } : {}) }, body: JSON.stringify(Q) });
  assert.equal((await W.fetch(req(false), env)).status, 401);
  const r = await W.fetch(req(true), env), j = await r.json(); assert.equal(r.status, 200); assert.equal(j.ok, true); assert.equal(r.headers.get("access-control-allow-origin"), "https://study.solvinglifewith.com");
  await env.P.delete("g:qa.fake.buyer@example.com"); // no grant: free preview user (the Dec 2026 free week ended Dec 7)
  assert.equal((await W.fetch(req(true), env)).status, Date.now() < Date.parse("2026-12-07T06:59:59Z") ? 200 : 403);
});

console.log(`\n${pass} tutor tests passed`);
