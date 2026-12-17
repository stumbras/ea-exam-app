/**
 * Solving Life LLC — local proof for the HQ Main board.
 * Serves hq-src/main-board/page.html and client.js. APIs are mocked.
 * Not part of the public study site (hq-src is in .assetsignore).
 *
 *   NODE_PATH=$(npm root -g) node hq-src/main-board/t_main_board.mjs
 */
import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";
import { handleCallCoach, resetCoachMemory, forwardCallEventToHQ, shouldPlayNotice, objectionScript, isComplexCase, checklistFromTranscript, nextIntakeQuestion } from "./call-coach-worker.js";
import { applyCoachTexml, callPathTexml, LIVE_GATE, GATE_WITH_STREAM, recordingKind } from "./texml.js";
import { describeForward } from "./sl-phone-index.js";
import { CallCoachDO, parseTelnyxMedia, deepgramListenUrl } from "./call-coach-do.js";

const dir = path.dirname(fileURLToPath(import.meta.url));
const pageHtml = fs.readFileSync(path.join(dir, "page.html"));
const clientJs = fs.readFileSync(path.join(dir, "client.js"));
const png = Buffer.from("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==", "base64");
const manifest = Buffer.from(JSON.stringify({
  name: "Solving Life HQ",
  short_name: "HQ",
  start_url: "/",
  display: "standalone",
  background_color: "#0A1B33",
  theme_color: "#0A1B33"
}));

let passed = 0;
let failed = 0;
function check(name, cond, extra) {
  if (cond) {
    passed++;
    console.log("ok  " + name);
  } else {
    failed++;
    console.error("FAIL " + name + (extra ? " — " + extra : ""));
  }
}

const TODAY = "2026-12-17";
const TABS = [["today", "Today"], ["tasks", "Tasks"], ["approvals", "Approvals"], ["inbox", "Inbox"], ["phone", "Phone"], ["google", "Google"], ["clients", "Clients"], ["leads", "Leads"], ["mb", "Moving Brothers LLC"], ["money", "Money"], ["payroll", "Payroll"], ["calendar", "Calendar"], ["study", "Study"]];
const ALL_TAB_IDS = TABS.map(function (t) { return t[0]; });

function hubFull(name) {
  return {
    me: { name: name || "Linas Kerbelis", tabs: ALL_TAB_IDS.slice() },
    team: { tabs: TABS },
    alerts: [
      { level: "now", text: "IRS letter deadline Friday", tab: "today" },
      { level: "soon", text: "Quarterly estimate reminder", tab: "today" },
      { level: "soon", text: "Moving Brothers LLC payroll review", tab: "mb" },
      { level: "soon", text: "Bring the signed engagement letter", tab: "tasks" },
      { level: "soon", text: "Call back the new bookkeeping lead", tab: "leads" }
    ],
    newLeads: [
      { name: "Ava Brooks", service: "Bookkeeping", source: "Website", t: Date.now() - 3600000 },
      { name: "Jon Hale", service: "Tax return", site: "Referral", at: "2026-12-17T15:00:00Z" }
    ],
    clients: [
      { name: "Moving Brothers LLC", stageName: "Monthly books" },
      { name: "Northwind Family", stage: "Tax prep" }
    ],
    today: TODAY,
    events: [
      { day: TODAY, t: Date.parse(TODAY + "T18:00:00Z"), title: "Call with Moving Brothers LLC" },
      { day: TODAY, all: true, title: "Estimated tax reminder" },
      { day: "2026-12-18", t: Date.parse("2026-12-18T16:00:00Z"), title: "Bookkeeping review" },
      { day: "2026-12-19", title: "Insurance renewal check" },
      { day: "2026-12-20", title: "Fifth calendar row" }
    ],
    kpi: {
      tasks: [
        { title: "File the organizer", status: "open", due: "Dec 19" },
        { title: "Send engagement letter", status: "open", due: "Dec 18" },
        { title: "Text the new lead", status: "open" },
        { title: "Done already", status: "done" },
        { title: "Review payroll hours", status: "open", due: "Dec 17" }
      ]
    },
    snaps: {
      money: {
        cash: 18420,
        in30: 9200,
        out30: -500,
        openInv: 3,
        recent: [
          { amount: -500, name: "Office supplies", date: "Dec 16" },
          { amount: 1200, name: "Moving Brothers LLC", date: "Dec 15" }
        ]
      }
    }
  };
}

function phoneFull() {
  const now = Date.now();
  return {
    cfg: { prettyNumber: "(720) 640-1644", tollFreeNumber: "1-800-555-0199" },
    today: { calls: 6, textsIn: 4, missed: 2 },
    names: { "3035550101": "Ava Brooks" },
    texts: [
      { dir: "in", read: false, other: "+13035550101", text: "Can we move the bookkeeping call?", t: Math.floor(now / 1000) - 120 },
      { dir: "in", read: false, other: "+13035550199", text: "Second unread text", t: now - 60000 },
      { dir: "out", read: true, other: "+13035550101", text: "Sent earlier", t: now - 5000 }
    ],
    calls: [
      { vm: true, read: false, other: "+13035550101", text: "Please call me about the books", t: new Date(now - 180000).toISOString() },
      { vm: true, read: true, other: "+13035550102", text: "Old voicemail", t: now - 86400000 }
    ],
    faxes: [
      { dir: "in", read: false, other: "+17205550100", pages: 3, t: now - 7200000 }
    ]
  };
}

function inboxFull() {
  const now = Date.now();
  return {
    counts: { email: 2, sms: 1, all: 3 },
    items: [
      { name: "Ava Brooks", preview: "Question about the organizer", t: new Date(now - 60000).toISOString() },
      { name: "Moving Brothers LLC", preview: "Payroll hours attached", t: Math.floor(now / 1000) - 3600 },
      { name: "Northwind Family", preview: "We are ready to start", t: now - 86400000 },
      { name: "Fourth Person", preview: "Fourth inbox row", t: now - 100000 },
      { name: "Fifth Person", preview: "Fifth message hidden until show all", t: now - 200000 }
    ]
  };
}

function hubEmpty() {
  const h = hubFull("Linas Kerbelis");
  h.alerts = [];
  h.newLeads = [];
  h.clients = [];
  h.events = [];
  h.kpi = { tasks: [] };
  h.snaps = { money: { cash: 0, in30: 0, out30: 0, openInv: 0, recent: [] } };
  return h;
}

function phoneEmpty() {
  return { cfg: { prettyNumber: "(720) 640-1644" }, today: { calls: 0, textsIn: 0, missed: 0 }, names: {}, texts: [], calls: [], faxes: [] };
}

function inboxEmpty() {
  return { counts: { email: 0, sms: 0, all: 0 }, items: [] };
}

function hubRestricted() {
  const h = hubEmpty();
  h.me.tabs = ["today", "tasks", "study", "calendar"];
  return h;
}

function json(route, status, obj) {
  return route.fulfill({ status: status, contentType: "application/json", body: JSON.stringify(obj) });
}

async function installApi(page, fn) {
  await page.route("**/api/**", function (route) {
    const url = new URL(route.request().url());
    return fn(route, url, route.request());
  });
}

function standardApi(route, url, hub, phone, inbox) {
  if (url.pathname === "/api/hub") return json(route, 200, hub);
  if (url.pathname === "/api/inbox/notif") return json(route, 200, inbox);
  if (url.pathname === "/api/ph") return json(route, 200, phone);
  if (url.pathname === "/api/ph/caller") return json(route, 200, {});
  if (url.pathname === "/api/call-coach/live") {
    const line = url.searchParams.get("line") === "tollfree" ? "tollfree" : "regular";
    const text = line === "tollfree" ? "Toll-free caller is on the line." : "Carrier stream says the books are ready.";
    return json(route, 200, { ok: true, line: line, status: "live", utterances: [{ id: "live-" + line, speaker: "Caller", text: text, t: Date.now() }] });
  }
  if (url.pathname === "/api/call-coach") {
    const body = JSON.parse(route.request().postData() || "{}");
    if (body.mode === "summary") {
      return json(route, 200, { ok: true, mode: "summary", summary: "Caller asked about a bookkeeping handoff.", actions: ["Send the organizer", "Book a follow-up"], note: "Bookkeeping handoff. Send the organizer." });
    }
    return json(route, 200, { ok: true, mode: "coach", say: "I can walk you through the next step and send a written recap today.", advice: ["Ask what decision they need before Friday."], facts: ["Quarterly estimates follow the IRS calendar. Verify the date before you quote it."], verify: true });
  }
  return json(route, 404, { ok: false });
}

async function overflowOf(page) {
  return page.evaluate(function () {
    const doc = document.documentElement;
    const coach = document.getElementById("coach");
    const panel = document.querySelector(".coach-panel");
    const docOver = Math.max(doc.scrollWidth, document.body ? document.body.scrollWidth : 0) - doc.clientWidth;
    const open = coach && !coach.hidden;
    const panelOver = open && panel ? panel.scrollWidth - panel.clientWidth : 0;
    return { docOver: docOver, panelOver: panelOver };
  });
}

function badErrors(errors, allowNetwork) {
  return errors.filter(function (e) {
    if (allowNetwork && /Failed to load resource/i.test(e)) return false;
    return true;
  });
}

async function watch(page) {
  const errors = [];
  page.on("pageerror", function (e) { errors.push("page: " + e.message); });
  page.on("console", function (msg) { if (msg.type() === "error") errors.push("console: " + msg.text()); });
  return errors;
}

async function openBoard(browser, base, viewport, api, init, wait) {
  const context = await browser.newContext({
    viewport: { width: viewport.w, height: viewport.h },
    isMobile: viewport.w < 500,
    hasTouch: viewport.w < 500,
    serviceWorkers: "block"
  });
  try { await context.grantPermissions(["clipboard-read", "clipboard-write"]); } catch (e) {}
  const page = await context.newPage();
  page.setDefaultTimeout(12000);
  const errors = await watch(page);
  if (init) await page.addInitScript(init);
  await installApi(page, api);
  await page.goto(base + "/", { waitUntil: "domcontentloaded" });
  if (wait !== false) await page.waitForFunction(function () { return (document.getElementById("foot").textContent || "").indexOf("2.0") >= 0; });
  return { context: context, page: page, errors: errors };
}

const micStub = function () {
  class Fake {
    constructor() { window.__slRec = this; }
    start() { if (this.onstart) this.onstart(); }
    stop() { if (this.onend) this.onend(); }
    abort() { if (this.onend) this.onend(); }
  }
  window.SpeechRecognition = Fake;
  window.webkitSpeechRecognition = Fake;
};

async function poll(fn, ms) {
  const start = Date.now();
  while (Date.now() - start < ms) {
    if (await fn()) return true;
    await new Promise(function (r) { setTimeout(r, 80); });
  }
  return false;
}

async function runWorkerChecks() {
  resetCoachMemory();
  const env = { REGULAR_LINE_E164: "+17206401644" };
  const asked = [];
  const fakeAi = {
    ask: async function (_env, opts) {
      asked.push(opts);
      const packed = JSON.parse(opts.prompt);
      if (packed.mode === "summary") return { text: JSON.stringify({ summary: "Short recap.", actions: ["Call back"], note: "Recap note" }) };
      return { text: JSON.stringify({ say: "Say the next step.", advice: ["Ask one question."], facts: ["Verify the date."] }) };
    }
  };
  const missing = await handleCallCoach(new Request("https://hq.example/api/call-coach", { method: "POST", body: "{}" }), {});
  const missingBody = await missing.json();
  check("coach without ai.js explains itself", missing.status === 501 && missingBody.ok === false, JSON.stringify(missingBody));
  const res = await handleCallCoach(new Request("https://hq.example/api/call-coach", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ mode: "coach", line: "regular", topic: "Tax", final: true, transcript: [{ speaker: "Caller", text: "Hello" }] })
  }), { __ai: fakeAi, ANTHROPIC_KEY: "unit-test-key" });
  const body = await res.json();
  check("coach uses ai.js ask and not a hardcoded model", asked[0].what === "coach" && asked[0].smart === false && res.status === 200 && body.say === "Say the next step." && body.advice.length === 1);
  check("coach response hides the key", JSON.stringify(body).indexOf("unit-test-key") < 0);
  const summary = await handleCallCoach(new Request("https://hq.example/api/call-coach", {
    method: "POST",
    body: JSON.stringify({ mode: "summary", final: true, transcript: [] })
  }), { __ai: fakeAi });
  const summaryBody = await summary.json();
  check("summary uses the smart tier through ai.js", asked[1].smart === true && summaryBody.summary === "Short recap.");
  const stillTalking = await handleCallCoach(new Request("https://hq.example/api/call-coach", {
    method: "POST",
    body: JSON.stringify({ mode: "coach", final: false, transcript: [{ speaker: "Caller", text: "um" }] })
  }), { __ai: fakeAi });
  check("partial speech does not call the model", (await stillTalking.json()).skipped === true && asked.length === 2);
  check("Colorado area code does not force a notice", shouldPlayNotice({}, "+17206401644") === false);
  check("California area code asks for the notice", shouldPlayNotice({}, "+14155550100") === true);
  check("always-on notice override", shouldPlayNotice({ RECORDING_NOTICE: "on" }, "+17206401644") === true);
  check("always-off notice override", shouldPlayNotice({ RECORDING_NOTICE: "off" }, "+14155550100") === false);
  check("complex case gets no total", isComplexCase("two rentals and an LLC for 2024 and 2025") === true);
  const flags = checklistFromTranscript("We filed 2024 as married in Colorado and got an IRS letter");
  check("checklist ticks from the transcript", flags.years && flags.filing && flags.states && flags.irs && nextIntakeQuestion(flags).indexOf("business") >= 0);
  const scam = objectionScript("scam");
  check("scam answer uses published wording", scam.indexOf("family-owned") >= 0 && scam.indexOf("do not represent") >= 0 && !/guaranteed|IRS-approved|enrolled agent/i.test(scam));
  const dial = "<Dial timeout=\"20\" action=\"https://sl-phone.linaskerbelis.workers.dev/v/after\" method=\"POST\"><Number>+17206401644</Number></Dial>";
  check("flags off leave TeXML byte-identical", applyCoachTexml(dial, { coach: false, recordCalls: false }) === dial);
  const on = applyCoachTexml(dial, { coach: true, recordCalls: true, streamUrl: "wss://sl-phone.linaskerbelis.workers.dev/v/stream", voice: "Telnyx.Ultra", noticeSay: true, noticeText: "This call may be recorded." });
  check("flags on add stream, record, and say", on.indexOf("track=\"both_tracks\"") >= 0 && on.indexOf("record=\"record-from-answer-dual\"") >= 0 && on.indexOf("/v/crec") >= 0 && on.indexOf("/v/rec\"") < 0 && on.indexOf("<Say voice=\"Telnyx.Ultra\">") >= 0);
  ["ring", "bridge", "transfer"].forEach(function (path) {
    const plain = callPathTexml(path, { coach: false, recordCalls: false, main: "+17206401644" });
    check(path + " TeXML is byte-identical with flags off", plain === callPathTexml(path, { coach: false, recordCalls: false, main: "+17206401644" }) && plain.indexOf("<Start>") < 0 && plain.indexOf("record=") < 0);
    const live = callPathTexml(path, { coach: true, recordCalls: true, main: "+17206401644", streamUrl: "wss://sl-phone.linaskerbelis.workers.dev/v/stream" });
    check(path + " attaches coach and recording", live.indexOf("both_tracks") >= 0 && live.indexOf("/v/crec") >= 0 && live.indexOf("/v/rec\"") < 0);
  });
  const vm = "<Record maxLength=\"180\" playBeep=\"true\" action=\"https://sl-phone.linaskerbelis.workers.dev/v/done\" recordingStatusCallback=\"https://sl-phone.linaskerbelis.workers.dev/v/rec\"/>";
  check("voicemail Record is not rewritten", applyCoachTexml(vm, { coach: true, recordCalls: true }) === vm);
  check("voicemail stays a voicemail", recordingKind({ action: "https://example/v/done" }) === "voicemail");
  check("call recording is distinct", recordingKind({ RecordingSource: "call" }) === "call");
  check("current gate still allows the live paths", LIVE_GATE.test("/v/in") && LIVE_GATE.test("/v/rec") && !LIVE_GATE.test("/v/stream"));
  check("stream path is the only gate addition", GATE_WITH_STREAM.test("/v/stream") && GATE_WITH_STREAM.test("/v/crec") && GATE_WITH_STREAM.test("/v/talk") && !GATE_WITH_STREAM.test("/v/nope"));
  const wsReq = new Request("https://sl-phone.example/v/stream?k=test-hook", { headers: { Upgrade: "websocket", Connection: "Upgrade", "Sec-WebSocket-Key": "abc" } });
  const wsPlan = describeForward(wsReq, { PHONE_HOOK: "test-hook" });
  check("sl-phone keeps the WebSocket upgrade", wsPlan.mode === "websocket" && wsPlan.headers.get("Upgrade") === "websocket" && wsPlan.headers.get("x-phone-hook") === "test-hook" && wsPlan.url.indexOf("/tx/v/stream") >= 0);
  check("sl-phone still rejects a bad hook", describeForward(wsReq, { PHONE_HOOK: "other" }).mode === "reject");
  const start = parseTelnyxMedia(JSON.stringify({ event: "start", start: { call_control_id: "c1" } }));
  const media = parseTelnyxMedia(JSON.stringify({ event: "media", media: { track: "inbound", payload: "AAAA" } }));
  const stopped = parseTelnyxMedia(JSON.stringify({ event: "stop" }));
  check("CallCoachDO parses Telnyx media events", start.event === "start" && media.track === "Caller" && media.payload === "AAAA" && stopped.event === "stop");
  check("Deepgram URL is nova-3 English", deepgramListenUrl().indexOf("model=nova-3") >= 0 && deepgramListenUrl().indexOf("language=en") >= 0);
  const doCalls = [];
  const room = new CallCoachDO({}, { __ai: { ask: async function (_env, opts) { doCalls.push(opts); return { text: "{\"say\":\"Next step\"}" }; } } });
  const quiet = await room.onTelnyxMessage(JSON.stringify({ event: "media", media: { track: "outbound", payload: "QQ" } }));
  check("missing Deepgram key does not break the call", quiet.deepgram === false && quiet.ok === true);
  const coached = await room.onDeepgramMessage(JSON.stringify({ channel: { alternatives: [{ transcript: "I need help with my return" }] }, is_final: true, channel_index: [0] }));
  check("final caller line asks ai.js on the fast tier", coached.coached === true && doCalls[0].what === "coach" && doCalls[0].smart === false);
  const kvPuts = [];
  const crec = await handleCallCoach(new Request("https://sl-board.internal/tx/v/crec", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ CallSid: "CA1", From: "+17205550199", transcript: "Please file 2024" })
  }), {
    __ai: { ask: async function () { return { summary: "File 2024", actions: ["Send the organizer"] }; } },
    HQ: { put: async function (key, value, opts) { kvPuts.push({ key: key, ttl: opts && opts.expirationTtl }); } }
  });
  const crecBody = await crec.json();
  check("call recording uses /tx/v/crec and KV fallback", crec.status === 200 && crecBody.route === "/tx/v/crec" && kvPuts[0].key === "phcr:CA1" && kvPuts[0].ttl === 120 * 24 * 60 * 60);
  const vmBlocked = await handleCallCoach(new Request("https://sl-board.internal/tx/v/crec", {
    method: "POST",
    body: JSON.stringify({ action: "https://sl-phone.example/v/rec", CallSid: "VM1" })
  }), { __ai: { ask: async function () { return { summary: "no" }; } } });
  check("voicemail is refused on the call-recording route", vmBlocked.status === 404);
  const looked = await handleCallCoach(new Request("https://hq.example/api/ph/caller?phone=+17205550199"), {
    HQ: { get: async function (key) {
      if (key === "ph:calls") return [{ other: "+17205550199", name: "Ava Brooks" }];
      if (key === "ph:texts") return [{ other: "+17205550199", text: "Need bookkeeping" }];
      return [];
    } }
  });
  const lookedBody = await looked.json();
  check("caller card reads the phone log", lookedBody.name === "Ava Brooks" && lookedBody.lastAsk === "Need bookkeeping");

  resetCoachMemory();
  const kvStore = new Map();
  const kv = {
    async get(k) { return kvStore.has(k) ? kvStore.get(k) : null; },
    async put(k, v) { kvStore.set(k, String(v)); }
  };
  const telnyx = {
    data: {
      event_type: "call.transcription",
      payload: {
        from: "+13035550101",
        to: "+17206401644",
        call_control_id: "call-1",
        transcription_data: { transcript: "Hello from Telnyx", is_final: true }
      }
    }
  };
  const stored = await handleCallCoach(new Request("https://sl-board.internal/tx/call-transcript", {
    method: "POST",
    body: JSON.stringify(telnyx)
  }), Object.assign({ COACH_KV: kv }, env));
  const storedBody = await stored.json();
  check("internal transcript stored on the regular line", stored.status === 200 && storedBody.stored === true && storedBody.line === "regular");
  await handleCallCoach(new Request("https://sl-board.internal/tx/call-transcript", {
    method: "POST",
    body: JSON.stringify({ data: { event_type: "call.transcription", payload: { to: "+17206401644", transcription_data: { transcript: "partial words", is_final: false } } } })
  }), Object.assign({ COACH_KV: kv }, env));
  resetCoachMemory();
  const live = await handleCallCoach(new Request("https://hq.example/api/call-coach/live?line=regular"), { COACH_KV: kv });
  const liveBody = await live.json();
  check("live read uses KV and skips interim", liveBody.utterances.length === 1 && liveBody.utterances[0].text === "Hello from Telnyx" && liveBody.status === "live");
  const other = await handleCallCoach(new Request("https://sl-board.internal/tx/call-transcript", {
    method: "POST",
    body: JSON.stringify({ data: { event_type: "call.transcription", payload: { to: "+17206401644", from: "+13035550123", transcription_data: { transcript: "Regular line hello", is_final: true } } } })
  }), Object.assign({ COACH_KV: kv }, env, { LINES: JSON.stringify([{ id: "regular", e164: "+17206401644", enabled: true }, { id: "tollfree", e164: "+18777711040", enabled: false }]) }));
  check("disabled toll-free config stays off the regular line", (await other.json()).line === "regular");
  const blocked = await handleCallCoach(new Request("https://sl-board.linaskerbelis.workers.dev/tx/call-transcript", { method: "POST", body: "{}" }), env);
  check("public transcript route is hidden", blocked.status === 404);
  const sse = await handleCallCoach(new Request("https://hq.example/api/call-coach/live?line=regular", { headers: { accept: "text/event-stream" } }), { COACH_KV: kv });
  const sseText = await sse.text();
  check("live can answer as an event stream", (sse.headers.get("content-type") || "").indexOf("text/event-stream") >= 0 && sseText.indexOf("data: ") === 0);
  const huge = await handleCallCoach(new Request("https://hq.example/api/call-coach", { method: "POST", body: "{\"x\":\"" + "a".repeat(100001) + "\"}" }), { ANTHROPIC_API_KEY: "unit-test-key" });
  check("oversized coach body is refused", huge.status === 413);
  const bad = await handleCallCoach(new Request("https://hq.example/api/call-coach", { method: "POST", body: "not json" }), { ANTHROPIC_API_KEY: "unit-test-key" });
  check("coach body must be JSON", bad.status === 400);

  const calls = [];
  const hq = { HQ_APP: { fetch: async function (url, opts) { calls.push({ url: String(url), body: opts.body }); return new Response("ok"); } } };
  const skipped = await forwardCallEventToHQ(hq, { data: { event_type: "call.speak.ended" } });
  await forwardCallEventToHQ(hq, telnyx);
  check("sl-phone forwarder posts transcription to sl-board", skipped === null && calls.length === 1 && calls[0].url === "https://sl-board.internal/tx/call-transcript");

  const src = fs.readFileSync(path.join(dir, "client.js"), "utf8") + fs.readFileSync(path.join(dir, "page.html"), "utf8") + fs.readFileSync(path.join(dir, "call-coach-worker.js"), "utf8");
  check("browser calls the three HQ reads", src.indexOf('"/api/hub"') >= 0 && src.indexOf('"/api/inbox/notif"') >= 0 && src.indexOf('"/api/ph"') >= 0);
  check("same-origin credentials", src.indexOf('credentials:"same-origin"') >= 0);
  check("no secret material in the source", !/sk-ant|BEGIN PRIVATE|AKIA[0-9A-Z]{8}/.test(src));
  check("company name is written in full", src.indexOf("Solving Life LLC") >= 0);
}

async function runBrowser(browser, base) {
  const views = [{ name: "desktop", w: 1280, h: 800 }, { name: "mobile", w: 390, h: 844 }];
  for (const view of views) {
    const label = view.name;
    const populated = await openBoard(browser, base, view, function (route, url) {
      return standardApi(route, url, hubFull(), phoneFull(), inboxFull());
    });
    try {
      const page = populated.page;
      const over = await overflowOf(page);
      check(label + " no horizontal overflow", over.docOver <= 1, JSON.stringify(over));
      check(label + " greeting", (await page.locator("#hi").innerText()).indexOf("Linas") >= 0);
      check(label + " no NaN timestamps", (await page.locator("body").innerText()).indexOf("NaN") < 0);
      const bodyText = await page.locator("body").innerText();
      check(label + " negative money", bodyText.indexOf("-$500") >= 0 && bodyText.indexOf("$-500") < 0);
      check(label + " open invoices stay visible", (await page.locator(".openinv").innerText()).indexOf("3 open invoices") >= 0);
      check(label + " phone breakdown", bodyText.indexOf("1 voicemail") >= 0 && bodyText.indexOf("2 unread texts") >= 0 && bodyText.indexOf("1 fax") >= 0 && bodyText.indexOf("2 missed calls") >= 0);
      check(label + " phone links are distinct", (await page.getByRole("link", { name: "Voicemail (1)" }).count()) === 1 && (await page.getByRole("link", { name: "Texts (2)" }).count()) === 1 && (await page.getByRole("link", { name: "Faxes (1)" }).count()) === 1 && (await page.getByRole("link", { name: "Missed (2)" }).count()) === 1);
      const cols = await page.locator("#quick").evaluate(function (el) { return getComputedStyle(el).gridTemplateColumns.split(" ").filter(Boolean).length; });
      const qn = await page.locator("#quick .q").count();
      check(label + " quick count includes coach and simulator", qn === 7);
      check(label + " quick columns", label === "desktop" ? cols === 7 : cols === 3, "cols " + cols);
      if (label === "mobile") {
        const span = await page.locator("#quick .q").last().evaluate(function (el) { return getComputedStyle(el).gridColumnStart + "/" + getComputedStyle(el).gridColumnEnd; });
        check("mobile last quick action spans the row", span === "1/-1", span);
      }
      const sim = page.locator("a.q", { hasText: "Simulator" });
      check(label + " simulator opens in a new tab", (await sim.getAttribute("target")) === "_blank" && (await sim.getAttribute("rel") || "").indexOf("noopener") >= 0);
      check(label + " today shows both counts", bodyText.indexOf("2 on the calendar today, 4 open tasks") >= 0);
      check(label + " calendar is the default today view", (await page.getByText("Call with Moving Brothers LLC").count()) >= 1);
      await page.getByRole("button", { name: "Tasks", exact: true }).click();
      await page.waitForFunction(function () { return document.body.innerText.indexOf("File the organizer") >= 0; });
      const afterTasks = await page.locator("body").innerText();
      check(label + " tasks view lists open work", afterTasks.indexOf("File the organizer") >= 0 && afterTasks.indexOf("Done already") < 0);
      check(label + " tasks view does not claim an empty calendar", (await page.locator("section[data-k='today']").innerText()).indexOf("Nothing on the calendar") < 0);
      await page.getByRole("button", { name: "Calendar", exact: true }).click();
      if (label === "mobile") {
        const fifth = page.locator("section[data-k='msg'] li", { hasText: "Fifth message" });
        const before = await fifth.evaluate(function (el) { return getComputedStyle(el).display; });
        check("mobile hides extra rows until Show all", before === "none", before);
        await page.locator("section[data-k='msg']").getByRole("button", { name: "Show all (5)" }).click();
        const after = await fifth.evaluate(function (el) { return getComputedStyle(el).display; });
        check("mobile Show all reveals the row", after !== "none");
        check("mobile can show less again", (await page.locator("section[data-k='msg']").getByRole("button", { name: "Show less" }).count()) === 1);
      } else {
        check("desktop shows the fifth message", await page.locator("section[data-k='msg'] li", { hasText: "Fifth message" }).isVisible());
        check("desktop does not show the mobile toggle", await page.locator("section[data-k='msg'] .morebtn").isHidden());
      }
      await page.locator("#qfind").fill("Fifth message");
      check(label + " search count", (await page.locator("#qcount").innerText()).indexOf("match") >= 0);
      await page.keyboard.press("Escape");
      check(label + " escape clears search", (await page.locator("#qfind").inputValue()) === "");
      await page.locator("#qfind").fill("zzzz-no-such-board");
      check(label + " no matches state", await page.locator("#nomatch").isVisible());
      await page.locator("#qclear").click();
      check(label + " clear button resets search", (await page.locator("#qfind").inputValue()) === "" && await page.locator("#nomatch").isHidden());
      await page.keyboard.press("/");
      check(label + " slash focuses search", await page.evaluate(function () { return document.activeElement && document.activeElement.id === "qfind"; }));
      await page.keyboard.press("Escape");
      await page.getByRole("button", { name: "Needs attention" }).click();
      check(label + " focus keeps busy tiles", (await page.locator("section.tile").count()) >= 4);
      await page.getByRole("button", { name: "All", exact: true }).click();
      await page.getByRole("button", { name: "Urgent" }).click();
      check(label + " urgent pill scrolls to Needs you", await page.locator("section[data-k='now']").isVisible());
      await page.getByRole("button", { name: "Arrange" }).click();
      check(label + " arrange is on", (await page.locator("#arr").getAttribute("aria-pressed")) === "true" && await page.locator("#reset").isVisible());
      const beforeKeys = await page.locator("section.tile").evaluateAll(function (nodes) { return nodes.map(function (n) { return n.getAttribute("data-k"); }); });
      await page.locator("section[data-k='today'] [data-mv='-1']").click();
      const moved = await poll(async function () {
        const keys = await page.locator("section.tile").evaluateAll(function (nodes) { return nodes.map(function (n) { return n.getAttribute("data-k"); }); });
        return keys.indexOf("today") === beforeKeys.indexOf("today") - 1;
      }, 3000);
      check(label + " arrow moves a visible tile earlier", moved);
      if (label === "desktop") {
        await page.locator("section[data-k='money'] [data-drag]").dragTo(page.locator("section[data-k='now']"));
        const dragged = await poll(async function () {
          const first = await page.locator("section.tile").first().getAttribute("data-k");
          return first === "money";
        }, 3000);
        check("desktop drag moves a tile", dragged);
      }
      await page.getByRole("button", { name: "Reset order" }).click();
      check(label + " reset restores Needs you first", (await page.locator("section.tile").first().getAttribute("data-k")) === "now");
      await page.keyboard.press("Escape");
      check(label + " escape leaves arrange", (await page.locator("#arr").getAttribute("aria-pressed")) === "false");
      const themeBefore = await page.evaluate(function () { return document.documentElement.getAttribute("data-theme"); });
      await page.locator("#theme").click();
      const themeAfter = await page.evaluate(function () { return document.documentElement.getAttribute("data-theme"); });
      check(label + " theme toggle persists a choice", themeAfter === "light" || themeAfter === "dark");
      check(label + " theme toggle changes the theme", themeAfter !== themeBefore);
      const over2 = await overflowOf(page);
      check(label + " theme does not overflow", over2.docOver <= 1, JSON.stringify(over2));
      check(label + " populated console is clean", badErrors(populated.errors, false).length === 0, populated.errors.join(" | "));
    } finally {
      await populated.context.close();
    }

    const empty = await openBoard(browser, base, view, function (route, url) {
      return standardApi(route, url, hubEmpty(), phoneEmpty(), inboxEmpty());
    });
    try {
      const page = empty.page;
      check(label + " empty caught up", (await page.locator("body").innerText()).indexOf("You are caught up.") >= 0);
      await page.getByRole("button", { name: "Needs attention" }).click();
      check(label + " focus empty state", await page.locator("#attnempty").isVisible() && (await page.locator("section.tile").count()) === 0);
      await page.getByRole("button", { name: "All", exact: true }).click();
      check(label + " all brings tiles back", (await page.locator("section.tile").count()) >= 4);
      check(label + " empty console is clean", badErrors(empty.errors, false).length === 0, empty.errors.join(" | "));
    } finally {
      await empty.context.close();
    }

    const restricted = await openBoard(browser, base, view, function (route, url) {
      return standardApi(route, url, hubRestricted(), phoneFull(), inboxFull());
    }, function () {
      localStorage.setItem("mb:order", JSON.stringify(["phone", "msg", "money", "now", "people", "today"]));
    });
    try {
      const page = restricted.page;
      const text = await page.locator("body").innerText();
      check(label + " people tile hidden without clients or leads", text.indexOf("Clients and leads") < 0);
      check(label + " phone and messages hidden for this role", text.indexOf("Phone, text and fax") < 0 && text.indexOf("Messages") < 0);
      check(label + " study stands in when money is hidden", (await page.locator("section[data-k='money'] h2").innerText()) === "Study");
      const sim = page.locator("a", { hasText: "Tax simulator" });
      check(label + " study simulator is a new tab", (await sim.getAttribute("target")) === "_blank");
      check(label + " quick actions follow the role", (await page.locator("#quick .q").count()) === 2);
      await page.getByRole("button", { name: "Arrange" }).click();
      const left = page.locator("section.tile").first().locator("[data-mv='-1']");
      check(label + " first visible arrow is disabled", await left.isDisabled());
      const firstBefore = await page.locator("section.tile").first().getAttribute("data-k");
      await page.locator("section.tile").first().locator("[data-mv='1']").click();
      const firstAfter = await page.locator("section.tile").first().getAttribute("data-k");
      check(label + " arrow moves among visible tiles only", firstBefore !== firstAfter, firstBefore + " -> " + firstAfter);
      const over = await overflowOf(page);
      check(label + " restricted layout fits", over.docOver <= 1, JSON.stringify(over));
      check(label + " restricted console is clean", badErrors(restricted.errors, false).length === 0, restricted.errors.join(" | "));
    } finally {
      await restricted.context.close();
    }

    let hubTries = 0;
    const partial = await openBoard(browser, base, view, function (route, url) {
      if (url.pathname === "/api/hub") {
        hubTries++;
        if (hubTries === 1) return json(route, 500, { ok: false });
        return json(route, 200, hubFull());
      }
      return standardApi(route, url, hubFull(), phoneFull(), inboxFull());
    });
    try {
      const page = partial.page;
      check(label + " partial failure shows the banner", await page.locator("#err").isVisible() && (await page.locator("#errt").innerText()).indexOf("day") >= 0);
      await page.getByRole("button", { name: "Retry" }).click();
      const recovered = await poll(async function () { return page.locator("#err").isHidden() && (await page.locator("#hi").innerText()).indexOf("Linas") >= 0; }, 4000);
      check(label + " retry loads the day", recovered);
      check(label + " partial failure has no page errors", partial.errors.filter(function (e) { return e.indexOf("page:") === 0; }).length === 0, partial.errors.join(" | "));
      check(label + " partial failure console is only the failed load", badErrors(partial.errors, true).length === 0, partial.errors.join(" | "));
    } finally {
      await partial.context.close();
    }

    let releaseFirst = function () {};
    const gate = new Promise(function (r) { releaseFirst = r; });
    let hubHits = 0;
    const race = await openBoard(browser, base, view, function (route, url) {
      if (url.pathname === "/api/hub") {
        hubHits++;
        const hit = hubHits;
        if (hit === 1) {
          return gate.then(function () { return json(route, 200, hubFull("Stale Person")); });
        }
        return json(route, 200, hubFull("Linas Kerbelis"));
      }
      return standardApi(route, url, hubFull(), phoneFull(), inboxFull());
    }, null, false);
    try {
      const page = race.page;
      const busy = await poll(async function () { return (await page.locator("#refresh").getAttribute("aria-busy")) === "true"; }, 2000);
      check(label + " refresh shows a loading state", busy);
      await page.locator("#refresh").click();
      const fresh = await poll(async function () { return (await page.locator("#hi").innerText()).indexOf("Linas") >= 0; }, 4000);
      releaseFirst();
      await page.waitForTimeout(350);
      const hi = await page.locator("#hi").innerText();
      check(label + " a late response does not overwrite a newer load", fresh && hi.indexOf("Linas") >= 0 && hi.indexOf("Stale") < 0, hi);
      check(label + " race console is clean", badErrors(race.errors, false).length === 0, race.errors.join(" | "));
    } finally {
      await race.context.close();
    }

    const hints = [];
    let stream = false;
    const coach = await openBoard(browser, base, view, function (route, url, request) {
      if (url.pathname === "/api/ph/caller") return json(route, 200, { name: "Ava Brooks", past: "2 past calls", tasks: "1 open task", email: "Last email Tuesday", requests: "Bookkeeping handoff" });
      if (url.pathname === "/api/call-coach/live" && !stream) {
        return json(route, 200, { ok: true, line: "regular", status: "idle", utterances: [] });
      }
      if (url.pathname === "/api/call-coach") {
        const body = JSON.parse(request.postData() || "{}");
        hints.push(body);
        if (body.mode === "summary") return json(route, 200, { ok: true, mode: "summary", summary: "Caller asked about a bookkeeping handoff.", actions: ["Send the organizer", "Book a follow-up"], note: "Bookkeeping handoff. Send the organizer." });
        return json(route, 200, { ok: true, mode: "coach", say: "I can walk you through the next step and send a written recap today.", advice: ["Ask what decision they need before Friday."], facts: ["Quarterly estimates follow the IRS calendar. Verify the date before you quote it."] });
      }
      return standardApi(route, url, hubFull(), phoneFull(), inboxFull());
    }, micStub);
    try {
      const page = coach.page;
      await page.locator("#coachbtn").click();
      check(label + " coach dialog opens", await page.locator("#coach").isVisible());
      check(label + " regular line number", (await page.locator("#linenum").innerText()).indexOf("(720) 640-1644") >= 0);
      check(label + " no toll-free picker", await page.locator("#line-tollfree").count() === 0);
      check(label + " caller card", await poll(async function () { return (await page.locator("#caller-name").innerText()).indexOf("Ava Brooks") >= 0; }, 3000));
      check(label + " mic fallback is labeled", (await page.locator("#mic-fallback").innerText()).toLowerCase().indexOf("same") >= 0);
      await page.getByRole("button", { name: "Tax", exact: true }).click();
      check(label + " topic is selected", (await page.locator("[data-topic='Tax']").getAttribute("aria-pressed")) === "true");
      await page.locator("#mic-start").click();
      check(label + " mic start listens", (await page.locator("#linestatus").innerText()) === "Listening");
      await page.evaluate(function () {
        window.__slRec.onresult({ resultIndex: 0, results: [{ isFinal: true, 0: { transcript: "Hello from the mic" }, length: 1 }] });
      });
      check(label + " mic transcript lands", await poll(async function () { return (await page.locator("#transcript").innerText()).indexOf("Hello from the mic") >= 0; }, 2000));
      await page.locator("#mic-stop").click();
      await page.locator("#typed").fill("Please send the organizer today.");
      await page.locator("#addform button").click();
      check(label + " typed line is in the transcript", (await page.locator("#transcript").innerText()).indexOf("Please send the organizer today.") >= 0);
      await page.locator("#coachnow").click();
      const coached = await poll(async function () { return (await page.locator("#saybig").innerText()).indexOf("I can walk you through the next step") >= 0; }, 4000);
      check(label + " large suggestion is on screen", coached);
      await page.locator("summary", { hasText: "Details" }).click();
      const cards = (await page.locator("#coachcards").innerText()).toLowerCase();
      check(label + " say this next", cards.indexOf("say this next") >= 0);
      check(label + " tactical advice", cards.indexOf("tactical advice") >= 0 && cards.indexOf("ask what decision they need before friday.") >= 0);
      check(label + " key facts and verify line", cards.indexOf("key facts and rules") >= 0 && cards.indexOf("verify official rules before you quote them.") >= 0);
      await page.getByRole("button", { name: "Is this a scam?" }).click();
      check(label + " scam answer stays within published wording", (await page.locator("#saybig").innerText()).indexOf("do not represent") >= 0);
      await page.locator("#typed").fill("We filed 2024 as married in Colorado and got an IRS letter");
      await page.locator("#addform button").click();
      check(label + " checklist ticks", await page.locator("#checklist li.done").count() >= 3);
      stream = true;
      await page.locator("#summarybtn").click();
      const summed = await poll(async function () { return (await page.locator("#coachcards").innerText()).indexOf("Caller asked about a bookkeeping handoff.") >= 0 && (await page.locator("#summarynote").count()) === 1; }, 4000);
      check(label + " end of call summary", summed);
      const carrier = await poll(async function () { return (await page.locator("#transcript").innerText()).indexOf("Carrier stream says the books are ready.") >= 0; }, 5000);
      check(label + " carrier stream for the regular line", carrier);
      check(label + " live status badge", (await page.locator("#linestatus").innerText()) === "Live Call");
      await page.locator("#exportbtn").click();
      const exported = await page.locator("#exportout").innerText();
      check(label + " export includes the company and the line", exported.indexOf("Solving Life LLC") >= 0 && exported.indexOf("Regular Line") >= 0);
      await page.locator("#typed").fill("A".repeat(180));
      await page.locator("#addform button").click();
      const over = await overflowOf(page);
      check(label + " coach fits without horizontal overflow", over.docOver <= 1 && over.panelOver <= 1, JSON.stringify(over));
      await page.keyboard.press("Escape");
      check(label + " escape closes the coach", await page.locator("#coach").isHidden());
      const boardOver = await overflowOf(page);
      check(label + " board fits after closing the coach", boardOver.docOver <= 1, JSON.stringify(boardOver));
      check(label + " coach console is clean", badErrors(coach.errors, false).length === 0, coach.errors.join(" | "));
    } finally {
      await coach.context.close();
    }

    const missing = await openBoard(browser, base, view, function (route, url) {
      if (url.pathname === "/api/call-coach" || url.pathname === "/api/call-coach/live") return json(route, 404, { ok: false });
      return standardApi(route, url, hubFull(), phoneFull(), inboxFull());
    });
    try {
      const page = missing.page;
      await page.locator("#qcoach").click();
      await page.locator("#typed").fill("Keep this line on the page");
      await page.locator("#addform button").click();
      await page.locator("#coachnow").click();
      const noted = await poll(async function () { return (await page.locator("#coachnotice").innerText()).indexOf("not on this HQ worker yet") >= 0; }, 4000);
      check(label + " missing coach route explains setup", noted);
      check(label + " transcript still works without the route", (await page.locator("#transcript").innerText()).indexOf("Keep this line on the page") >= 0);
      await page.locator("#exportbtn").click();
      check(label + " export works without the route", (await page.locator("#exportout").innerText()).indexOf("Keep this line on the page") >= 0);
      check(label + " carrier note when the stream is absent", await page.locator("#carriernote").isVisible());
      const over = await overflowOf(page);
      check(label + " setup notice fits", over.docOver <= 1 && over.panelOver <= 1, JSON.stringify(over));
      check(label + " 404 has no page errors", missing.errors.filter(function (e) { return e.indexOf("page:") === 0; }).length === 0, missing.errors.join(" | "));
      check(label + " 404 console is only the missing route", badErrors(missing.errors, true).length === 0, missing.errors.join(" | "));
    } finally {
      await missing.context.close();
    }
  }

  const redirect = await (async function () {
    const context = await browser.newContext({ viewport: { width: 1280, height: 800 } });
    const page = await context.newPage();
    const errors = await watch(page);
    await page.goto(base + "/#leads", { waitUntil: "domcontentloaded" });
    const url = page.url();
    check("old hash links go to the full HQ", url.indexOf("/hq#leads") >= 0, url);
    check("hash redirect has no page errors", errors.filter(function (e) { return e.indexOf("page:") === 0; }).length === 0, errors.join(" | "));
    await context.close();
  })();
  return redirect;
}

async function main() {
  await runWorkerChecks();
  let chromium;
  try {
    ({ chromium } = createRequire(import.meta.url)("playwright"));
  } catch (e) {
    console.error("Playwright did not load. Run: NODE_PATH=$(npm root -g) node hq-src/main-board/t_main_board.mjs");
    process.exit(1);
  }
  const server = http.createServer(function (req, res) {
    const url = new URL(req.url, "http://127.0.0.1");
    const p = url.pathname;
    if (p === "/" || p === "/main" || p === "/main/") {
      res.writeHead(200, { "content-type": "text/html; charset=utf-8", "cache-control": "no-store" });
      res.end(pageHtml);
      return;
    }
    if (p === "/main.js") {
      res.writeHead(200, { "content-type": "text/javascript; charset=utf-8", "cache-control": "no-store" });
      res.end(clientJs);
      return;
    }
    if (p === "/manifest.webmanifest") {
      res.writeHead(200, { "content-type": "application/manifest+json" });
      res.end(manifest);
      return;
    }
    if (p === "/favicon.ico") {
      res.writeHead(200, { "content-type": "image/png" });
      res.end(png);
      return;
    }
    if (p === "/hq" || p.indexOf("/hq/") === 0) {
      res.writeHead(200, { "content-type": "text/html; charset=utf-8" });
      res.end("<!doctype html><title>HQ</title><p>Full HQ</p>");
      return;
    }
    res.writeHead(404, { "content-type": "text/plain" });
    res.end("not found");
  });
  await new Promise(function (resolve) { server.listen(0, "127.0.0.1", resolve); });
  const base = "http://127.0.0.1:" + server.address().port;
  const browser = await chromium.launch({ channel: "chrome", headless: true });
  try {
    await runBrowser(browser, base);
  } finally {
    await browser.close();
    await new Promise(function (resolve) { server.close(resolve); });
  }
  console.log(passed + " passed, " + failed + " failed");
  if (failed) process.exit(1);
}

main().catch(function (e) {
  console.error(e);
  process.exit(1);
});
