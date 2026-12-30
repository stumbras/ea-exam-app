/**
 * Solving Life LLC — Live Call Coach routes for the HQ Worker sl-board.
 *
 * Reference module. Shipping this study repo does not deploy sl-board.
 * Do not run wrangler deploy from this repo to publish these routes.
 *
 * AI connection:
 * - Uses HQ's existing connected Claude API through ai.js and env.ANTHROPIC_KEY.
 * - Live suggestions: fast tier (claude-haiku-5-5) via ai.js askStream()/ask(),
 *   streaming token-by-token over SSE, capped at ~150 tokens (1 say line + <=2 tips).
 * - After-call summaries: smart tier (claude-sonnet-5-5) via ai.js ask().
 * - Separate daily runaway guard in ph:cfg.coachDayCap (default $20/day), so Claude
 *   API credits are used first without tripping the shared $3/day ai:cfg cap.
 *
 * Transcription & recording:
 * - TeXML calls use Telnyx built-in <Start><Transcription> (Deepgram nova-3, English,
 *   interimResults="true", callback /v/ctx). No separate DEEPGRAM_KEY needed.
 * - Browser (WebRTC) calls use Call Control webhook /v/cc on call.answered to send
 *   transcription_start and record_start via TELNYX_KEY (only when switches are on).
 * - /v/crec accepts both TeXML form and Call Control JSON call.recording.saved,
 *   downloads the mp3 immediately, transcribes with Workers AI Whisper (base64),
 *   saves audio in KV phm:call:<id> for 120 days, stores the Telnyx recording id
 *   (not the expiring URL), and writes the D1 call_coach row with a smart-tier summary.
 * - Voicemail /v/rec is untouched. CallCoachDO (/v/stream) stays bound but unused.
 */

export const ALL_PARTY_CODES = new Set([
  "209", "213", "279", "310", "323", "341", "408", "415", "424", "442", "510", "530", "559", "562", "619", "626", "628", "650", "657", "661", "669", "707", "714", "747", "760", "805", "818", "831", "858", "909", "916", "925", "949", "951",
  "203", "475", "860", "959",
  "302",
  "239", "305", "321", "352", "386", "407", "561", "689", "727", "754", "772", "786", "813", "850", "863", "904", "941", "954",
  "217", "224", "309", "312", "331", "447", "464", "618", "630", "708", "773", "779", "815", "847", "872",
  "240", "301", "410", "443", "667",
  "339", "351", "413", "508", "617", "774", "781", "857", "978",
  "231", "248", "269", "313", "517", "586", "616", "734", "810", "906", "947", "989",
  "406",
  "702", "725", "775",
  "603",
  "215", "223", "267", "272", "412", "445", "484", "570", "610", "717", "724", "814", "835", "878",
  "206", "253", "360", "425", "509", "564"
]);

export const NOTICE_TEXT = "This call with Solving Life LLC may be recorded for quality and records.";

export const OBJECTION_ANSWERS = {
  cost: "We give a written quote before we start, so you know the fee up front.",
  scam: "Solving Life LLC is a family-owned Colorado business in Denver. We do not represent clients before the IRS, and you can review our written terms before paying anything.",
  timeline: "Once your documents are in, we review the file and confirm your expected timeline in writing."
};


export function objectionScript(kind) {
  const k = String(kind || "").toLowerCase();
  if (k.indexOf("cost") >= 0 || k.indexOf("price") >= 0 || k.indexOf("fee") >= 0) return OBJECTION_ANSWERS.cost;
  if (k.indexOf("scam") >= 0 || k.indexOf("legit") >= 0 || k.indexOf("real") >= 0) return OBJECTION_ANSWERS.scam;
  if (k.indexOf("time") >= 0 || k.indexOf("long") >= 0 || k.indexOf("when") >= 0) return OBJECTION_ANSWERS.timeline;
  return OBJECTION_ANSWERS.cost;
}

export const SYSTEM = [
  "You are the live call coach for Solving Life LLC in Denver, Colorado.",
  "Always write Solving Life LLC in full. Reply in English only.",
  "Never claim Enrolled Agent, Certifying Acceptance Agent, or IRS representation status before licensing.",
  "Never say official, guaranteed, or IRS-approved. Never name any tax software vendor.",
  "Never mention files, code, variables, or internal names.",
  "Never ask for or repeat a full Social Security number, a bank number, a card number, or a password.",
  "For live coaching: be concise and fast. Output plain short lines ONLY:",
  "Say: <one short natural sentence to say right now>",
  "Tip 1: <one short practical tip>",
  "Tip 2: <optional second short tip, max 2 tips total>",
  "For after-call summary: return ONLY compact JSON with keys summary (string) and actions (array of up to 6 short strings)."
].join(" ");

export const SYSTEM_JSON = [
  "You are the live call coach for Solving Life LLC in Denver, Colorado.",
  "Always write Solving Life LLC in full. Reply in English only.",
  "Never claim Enrolled Agent, Certifying Acceptance Agent, or IRS representation status before licensing.",
  "Never say official, guaranteed, or IRS-approved. Never name any tax software vendor.",
  "Never mention files, code, variables, or internal names.",
  "Never ask for or repeat a full Social Security number, a bank number, a card number, or a password.",
  "Return ONLY JSON. For coaching use keys: say (one short sentence), advice (array of at most 2 short tips).",
  "For summary use keys: summary (string), actions (array of up to 6 short strings)."
].join(" ");

const memory = new Map();
const savedCalls = new Map();
const sseListeners = new Map(); // line -> Set<(eventName, data) => void>

export function resetCoachMemory() {
  memory.clear();
  savedCalls.clear();
  sseListeners.clear();
}

export function subscribeLive(line, fn) {
  const key = line === "tollfree" ? "tollfree" : "regular";
  if (!sseListeners.has(key)) sseListeners.set(key, new Set());
  sseListeners.get(key).add(fn);
  return function unsubscribe() {
    const set = sseListeners.get(key);
    if (set) set.delete(fn);
  };
}

function broadcast(line, eventName, data) {
  const key = line === "tollfree" ? "tollfree" : "regular";
  const set = sseListeners.get(key);
  if (!set || !set.size) return;
  set.forEach(function (fn) {
    try { fn(eventName, data); } catch (e) {}
  });
}

export function parseModelJson(text) {
  let s = String(text || "").trim();
  s = s.replace(/^\`\`\`(?:json)?/i, "").replace(/\`\`\`$/i, "").trim();
  const i = s.indexOf("{");
  const j = s.lastIndexOf("}");
  if (i < 0 || j < i) throw new Error("model did not return JSON");
  return JSON.parse(s.slice(i, j + 1));
}

export function parseFastCoachText(text) {
  const raw = String(text || "").trim();
  if (!raw) return { say: "", advice: [] };
  if (raw.startsWith("{")) {
    try {
      const obj = parseModelJson(raw);
      return { say: clip(obj.say, 300), advice: asList(obj.advice, 2, 160) };
    } catch (e) {}
  }
  const lines = raw.split(/\r?\n/).map(function (l) { return l.trim(); }).filter(Boolean);
  let say = "";
  const advice = [];
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    if (/^say:/i.test(l) && !say) {
      say = clip(l.replace(/^say:\s*/i, ""), 300);
    } else if (/^(tip\s*\d*|advice|note)\s*[:\-]/i.test(l) && advice.length < 2) {
      advice.push(clip(l.replace(/^(tip\s*\d*|advice|note)\s*[:\-]\s*/i, ""), 160));
    } else if (/^[-*•]\s+/.test(l) && advice.length < 2) {
      advice.push(clip(l.replace(/^[-*•]\s+/, ""), 160));
    } else if (!say) {
      say = clip(l, 300);
    } else if (advice.length < 2) {
      advice.push(clip(l, 160));
    }
  }
  return { say: say, advice: advice.slice(0, 2) };
}

export function coachLines(env) {
  const source = env && env.LINES;
  let parsed = null;
  if (typeof source === "string" && source.trim()) {
    try { parsed = JSON.parse(source); } catch (e) { parsed = null; }
  } else if (Array.isArray(source)) parsed = source;
  const fallback = [{ id: "regular", label: "Regular Line", e164: (env && env.REGULAR_LINE_E164) || "+17206401644", enabled: true }];
  const rows = Array.isArray(parsed) && parsed.length ? parsed : fallback;
  return rows.map(function (row) {
    return {
      id: String(row.id || "regular"),
      label: String(row.label || "Regular Line"),
      e164: String(row.e164 || ""),
      enabled: row.enabled !== false
    };
  }).filter(function (row) { return row.enabled && row.e164; });
}

export function lineForPayload(env, payload) {
  const body = payload && typeof payload === "object" ? payload : {};
  const lines = coachLines(env || {});
  const hint = String(body.line || body.sl_line || "").toLowerCase();
  const hinted = lines.filter(function (row) { return row.id === hint; })[0];
  if (hinted) return hinted.id;
  const nums = [body.to, body.to_number, body.from, body.from_number];
  for (let i = 0; i < nums.length; i++) {
    const hit = lines.filter(function (row) { return sameLine(nums[i], row.e164); })[0];
    if (hit) return hit.id;
  }
  return lines[0] ? lines[0].id : "regular";
}

export function noticeMode(env) {
  const raw = env && env.RECORDING_NOTICE != null && String(env.RECORDING_NOTICE).trim() !== "" ? String(env.RECORDING_NOTICE).toLowerCase() : "auto";
  if (raw === "on" || raw === "always" || raw === "1" || raw === "true") return "on";
  if (raw === "off" || raw === "0" || raw === "false") return "off";
  return "auto";
}

export function areaCode(number) {
  let d = digits(number);
  if (d.length === 11 && d[0] === "1") d = d.slice(1);
  return d.length >= 10 ? d.slice(0, 3) : "";
}

export function shouldPlayNotice(env, callerNumber) {
  const mode = noticeMode(env);
  if (mode === "on") return true;
  if (mode === "off") return false;
  return ALL_PARTY_CODES.has(areaCode(callerNumber));
}

export function isComplexCase(text) {
  const t = String(text || "").toLowerCase();
  const years = (t.match(/20\d{2}/g) || []).filter(function (y, i, a) { return a.indexOf(y) === i; });
  if (years.length > 1) return true;
  if (/\brentals?\b/.test(t) && !/\bno rentals?\b/.test(t)) return true;
  if (/\bllcs?\b|\bpartnership\b|\bs corp\b|\bs-corp\b|more than one business|two businesses/.test(t)) return true;
  return false;
}

export function checklistFromTranscript(text) {
  const t = String(text || "").toLowerCase();
  return {
    years: /20\d{2}|tax year/.test(t),
    filing: /filing status|\bsingle\b|\bmarried\b|head of household/.test(t),
    businesses: /business|\bllc\b|self-employed|\bgig\b/.test(t),
    states: /\b(state|colorado|california|florida|texas|arizona|new york)\b/.test(t),
    rentals: /\brental/.test(t),
    irs: /irs letter|cp2000|irs notice/.test(t)
  };
}

export function nextIntakeQuestion(flags) {
  const items = [
    ["years", "Which tax years do you need filed?"],
    ["filing", "What is your filing status?"],
    ["businesses", "How many businesses are in the return?"],
    ["states", "Which states do you need to file?"],
    ["rentals", "Do you have any rental properties?"],
    ["irs", "Have you received any IRS letters?"]
  ];
  for (let i = 0; i < items.length; i++) {
    if (!flags || !flags[items[i][0]]) return items[i][1];
  }
  return "Would you like us to send a written quote and next steps?";
}

/**
 * Builds the plain-English coach prompt with ZERO file names, variable names, or internal identifiers.
 */
export function buildCoachPrompt(opts) {
  const o = opts || {};
  const transcript = (Array.isArray(o.transcript) ? o.transcript : []).slice(-12).map(function (row) {
    return (row && row.speaker === "Me" ? "Me" : "Caller") + ": " + clip(row && row.text, 350);
  });
  const joined = transcript.join("\n");
  const complex = isComplexCase(joined);
  const nextQ = nextIntakeQuestion(checklistFromTranscript(joined));
  const parts = [];
  if (o.caller) parts.push("Caller: " + clip(o.caller, 80));
  if (o.notes) parts.push("Context: " + clip(o.notes, 240));
  if (o.isInterim) parts.push("Status: Caller is still speaking (draft a quick response).");
  parts.push("Recent conversation:\n" + (joined || "Caller: (no words yet)"));
  parts.push("Next intake question to ask: " + nextQ);
  parts.push(complex
    ? "Pricing guidance: Never quote a total on this call; offer a written quote."
    : "Pricing guidance: Never invent a price on this call; offer a written quote if asked.");
  return { prompt: parts.join("\n\n"), complex: complex, nextQ: nextQ };
}

export function streamingStartPlan(callControlId, wsBase) {
  return ["inbound_track", "outbound_track"].map(function (track) {
    const who = track === "outbound_track" ? "outbound" : "inbound";
    return {
      path: "/v2/calls/" + encodeURIComponent(callControlId) + "/actions/streaming_start",
      body: { stream_url: wsBase + "?track=" + who + "&call=" + encodeURIComponent(callControlId), stream_track: track }
    };
  });
}

export function transcriptionStartPlan(callControlId) {
  return {
    path: "/v2/calls/" + encodeURIComponent(callControlId) + "/actions/transcription_start",
    body: {
      transcription_engine: "Deepgram",
      transcription_engine_config: {
        model: "deepgram/nova-3",
        language: "en",
        interim_results: true
      },
      transcription_tracks: "both"
    }
  };
}

export function recordStartPlan(callControlId) {
  return { path: "/v2/calls/" + encodeURIComponent(callControlId) + "/actions/record_start", body: { format: "mp3", channels: "dual" } };
}

export function tagTrack(track) {
  return track === "outbound" || track === "outbound_track" ? "Me" : "Caller";
}

export function readDeepgramTranscript(message) {
  const msg = message && typeof message === "object" ? message : {};
  const alt = msg.channel && msg.channel.alternatives && msg.channel.alternatives[0];
  const text = String((alt && alt.transcript) || msg.transcript || "").replace(/\s+/g, " ").trim();
  return { text: text, final: msg.is_final === true || msg.speech_final === true };
}

/**
 * Parses both TeXML form-encoded recording callbacks and Call Control JSON call.recording.saved.
 */
export function parseRecordingPayload(body) {
  const b = body && typeof body === "object" ? body : {};
  // Call Control JSON format
  const data = b.data && typeof b.data === "object" ? b.data : null;
  if (data && (data.event_type === "call.recording.saved" || (data.payload && data.payload.recording_urls))) {
    const p = data.payload || {};
    const urls = p.recording_urls || {};
    return {
      format: "call_control",
      callId: String(p.call_control_id || p.call_session_id || p.call_leg_id || p.recording_id || "call"),
      recordingId: String(p.recording_id || ""),
      mp3Url: String(urls.mp3 || urls.wav || ""),
      from: String(p.from || ""),
      to: String(p.to || ""),
      name: String(p.name || ""),
      action: "/v/crec",
      transcript: String(p.transcript || "")
    };
  }
  // TeXML form or flat JSON format
  const rawUrl = String(b.RecordingUrl || b.recording_url || "");
  return {
    format: "texml",
    callId: String(b.CallSid || b.callId || b.call_control_id || b.RecordingSid || "call"),
    recordingId: String(b.RecordingSid || b.recording_id || ""),
    mp3Url: rawUrl ? (rawUrl.endsWith(".mp3") || rawUrl.indexOf("?") >= 0 ? rawUrl : rawUrl + ".mp3") : "",
    from: String(b.From || b.from || ""),
    to: String(b.To || b.to || ""),
    name: String(b.name || ""),
    action: String(b.action || ""),
    transcript: String(b.transcript || "")
  };
}

export async function handleCallCoach(request, env) {
  const url = new URL(request.url);
  const path = url.pathname;
  if (path === "/api/call-coach") {
    if (request.method !== "POST") return json({ ok: false, error: "POST only" }, 405);
    return coach(request, env || {});
  }
  if (path === "/api/call-coach/stream") {
    if (request.method !== "POST") return json({ ok: false, error: "POST only" }, 405);
    return coachStream(request, env || {});
  }
  if (path === "/api/call-coach/live") {
    if (request.method !== "GET") return json({ ok: false, error: "GET only" }, 405);
    return live(request, env || {});
  }
  if (path === "/api/ph/caller") {
    if (request.method !== "GET") return json({ ok: false, error: "GET only" }, 405);
    return callerCard(request, env || {});
  }
  if (path === "/tx/v/crec") {
    if (!isInternal(request)) return json({ ok: false, error: "Not found" }, 404);
    if (request.method !== "POST") return json({ ok: false, error: "POST only" }, 405);
    return saveCallRecording(request, env || {});
  }
  if (path === "/tx/v/ctx" || path === "/tx/call-transcript") {
    if (!isInternal(request)) return json({ ok: false, error: "Not found" }, 404);
    if (request.method !== "POST") return json({ ok: false, error: "POST only" }, 405);
    return ingest(request, env || {});
  }
  if (path === "/tx/v/cc") {
    if (!isInternal(request)) return json({ ok: false, error: "Not found" }, 404);
    if (request.method !== "POST") return json({ ok: false, error: "POST only" }, 405);
    return handleCallControl(request, env || {});
  }
  if (path === "/tx/v/stream") {
    const ns = env && env.CALL_COACH;
    if (!ns || typeof ns.idFromName !== "function") return json({ ok: false, error: "CallCoachDO is not bound. The call continues." }, 501);
    const id = ns.idFromName(url.searchParams.get("call") || "live");
    return ns.get(id).fetch(request);
  }
  return null;
}

/**
 * Call Control webhook handler (/tx/v/cc) for HQ browser (WebRTC) calls.
 * Gated by ph:cfg switches (coach, recordCalls) which default to false.
 */
export async function isInboundTexmlDuplicate(env, payload, now) {
  const p = payload && typeof payload === "object" ? payload : {};
  const dir = String(p.direction || "").toLowerCase();
  if (dir === "incoming" || dir === "inbound") {
    return { duplicate: true, reason: "incoming_direction" };
  }
  const kv = env && (env.HQ || env.COACH_KV);
  if (kv && typeof kv.get === "function") {
    const live = (await kv.get("ph:live", "json")) || {};
    const tNow = Number(now) || Date.now();
    const list = Array.isArray(live) ? live : Object.values(live);
    for (let i = 0; i < list.length; i++) {
      const row = list[i];
      if (!row || typeof row !== "object" || row.end) continue;
      const age = tNow - Number(row.t || 0);
      if (age < 0 || age > 60 * 1000) continue;
      if (sameLine(row.from, p.from) || sameLine(row.from, p.to)) {
        return { duplicate: true, reason: "recent_ph_live" };
      }
    }
  }
  return { duplicate: false, reason: "" };
}

async function handleCallControl(request, env) {
  const parsed = await readJson(request);
  if (parsed.error) return parsed.error;
  const body = parsed.body || {};
  const data = body.data && typeof body.data === "object" ? body.data : {};
  const payload = data.payload && typeof data.payload === "object" ? data.payload : {};
  const event = String(data.event_type || body.event_type || "");

  if (event === "call.recording.saved") {
    return saveCallRecordingFromBody(body, env);
  }
  if (event === "call.transcription") {
    return ingestFromBody(body, env);
  }
  if (event === "call.hangup" || event === "call.ended") {
    const line = lineForPayload(env, payload);
    await setCallFlags(env, line, { status: "idle", transcriptOn: false, recordingOn: false, coachTier: "fast" });
    return json({ ok: true, event: event, status: "idle", transcriptOn: false, recordingOn: false });
  }
  if (event === "call.answered") {
    const dup = await isInboundTexmlDuplicate(env, payload, Date.now());
    if (dup.duplicate) {
      return json({ ok: true, event: event, skipped: true, duplicate: true, reason: dup.reason });
    }
    const cfg = (env.HQ && typeof env.HQ.get === "function" ? await env.HQ.get("ph:cfg", "json") : null) || {};
    const coachOn = cfg.coach === true;
    const recordOn = cfg.recordCalls === true;
    if (!coachOn && !recordOn) return json({ ok: true, event: event, skipped: true });
    const ccid = String(payload.call_control_id || "");
    if (!ccid || !env.TELNYX_KEY) return json({ ok: true, event: event, skipped: true, reason: !ccid ? "no_call_control_id" : "no_telnyx_key" });
    const fetcher = (env && env.__fetch) || fetch;
    const started = [];
    const line = lineForPayload(env, payload);
    if (coachOn) {
      const plan = transcriptionStartPlan(ccid);
      const r = await fetcher("https://api.telnyx.com" + plan.path, {
        method: "POST",
        headers: { authorization: "Bearer " + env.TELNYX_KEY, "content-type": "application/json", accept: "application/json" },
        body: JSON.stringify(plan.body)
      });
      if (r.ok) started.push("transcription");
    }
    if (recordOn) {
      const plan = recordStartPlan(ccid);
      const r = await fetcher("https://api.telnyx.com" + plan.path, {
        method: "POST",
        headers: { authorization: "Bearer " + env.TELNYX_KEY, "content-type": "application/json", accept: "application/json" },
        body: JSON.stringify(plan.body)
      });
      if (r.ok) started.push("recording");
    }
    const txOn = started.indexOf("transcription") >= 0;
    const recOn = started.indexOf("recording") >= 0;
    const tier = (await coachCapHit(env)) ? "cap" : "fast";
    await setCallFlags(env, line, {
      status: txOn ? "listening" : "idle",
      transcriptOn: txOn,
      recordingOn: recOn,
      coachTier: tier
    });
    return json({ ok: true, event: event, started: started, transcriptOn: txOn, recordingOn: recOn, coachTier: tier });
  }
  return json({ ok: true, event: event, ignored: true });
}

export async function forwardCallEventToHQ(env, telnyxBody) {
  if (!env || !env.HQ_APP || typeof env.HQ_APP.fetch !== "function") {
    throw new Error("HQ_APP binding missing");
  }
  const data = telnyxBody && telnyxBody.data ? telnyxBody.data : {};
  const event = String(data.event_type || (telnyxBody && telnyxBody.event_type) || "");
  const keep = event === "call.transcription" || event === "call.answered" || event === "call.hangup" || event === "call.initiated" || event === "call.recording.saved";
  if (!keep) return null;
  return env.HQ_APP.fetch("https://sl-board.internal/tx/v/cc", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify(telnyxBody || {})
  });
}

async function callerCard(request, env) {
  const phone = new URL(request.url).searchParams.get("phone") || "";
  return json(await lookupCaller(env, phone));
}

export async function lookupCaller(env, phone) {
  const last10 = digits(phone).slice(-10);
  const card = { phone: phone, name: "", past: "", tasks: "", email: "", requests: "", lastAsk: "" };
  if (env.LLC && typeof env.LLC.prepare === "function" && last10) {
    try {
      const row = await env.LLC.prepare("SELECT caller_name, summary, topic FROM call_coach WHERE from_number LIKE ? ORDER BY created_at DESC LIMIT 1").bind("%" + last10).first();
      if (row) {
        card.name = row.caller_name || "";
        card.past = row.summary || "";
        card.lastAsk = row.topic || "";
      }
    } catch (e) {}
  }
  if (env.HQ && typeof env.HQ.get === "function" && last10) {
    const calls = (await env.HQ.get("ph:calls", "json")) || [];
    const texts = (await env.HQ.get("ph:texts", "json")) || [];
    const leads = (await env.HQ.get("leads", "json")) || [];
    calls.concat(texts, leads).filter(function (row) {
      return digits(row && (row.other || row.phone || row.from || "")).slice(-10) === last10;
    }).forEach(function (hit) {
      card.name = card.name || hit.name || "";
      card.tasks = card.tasks || hit.tasks || "";
      card.email = card.email || hit.email || "";
      card.lastAsk = card.lastAsk || hit.text || hit.ask || hit.summary || "";
    });
    if (calls.length) card.past = card.past || (calls.length + " past calls");
  }
  card.requests = card.lastAsk;
  return card;
}

async function readBodyFlexible(request) {
  const ct = (request.headers.get("content-type") || "").toLowerCase();
  if (ct.includes("application/x-www-form-urlencoded")) {
    const raw = await request.text();
    if (raw.length > 100000) return { error: json({ ok: false, error: "Payload too large" }, 413) };
    return { body: Object.fromEntries(new URLSearchParams(raw).entries()) };
  }
  return readJson(request);
}

function bytesToBase64(buf) {
  const bytes = new Uint8Array(buf);
  let bin = "";
  for (let i = 0; i < bytes.length; i += 32768) {
    bin += String.fromCharCode.apply(null, bytes.subarray(i, i + 32768));
  }
  return btoa(bin);
}

async function saveCallRecording(request, env) {
  const parsed = await readBodyFlexible(request);
  if (parsed.error) return parsed.error;
  return saveCallRecordingFromBody(parsed.body || {}, env);
}

async function saveCallRecordingFromBody(body, env) {
  const info = parseRecordingPayload(body);
  if (info.action.indexOf("/v/crec") < 0 && info.action.indexOf("/v/rec") >= 0) {
    return json({ ok: false, error: "Voicemail stays on /v/rec" }, 404);
  }
  const callId = info.callId;
  const fetcher = (env && env.__fetch) || fetch;
  let audioBytes = null;
  let contentType = "audio/mpeg";
  if (info.mp3Url) {
    try {
      const mp3Res = await fetcher(info.mp3Url);
      if (mp3Res && mp3Res.ok) {
        contentType = (mp3Res.headers && mp3Res.headers.get("content-type")) || "audio/mpeg";
        audioBytes = await mp3Res.arrayBuffer();
      }
    } catch (e) {}
  }

  let transcript = info.transcript;
  if (!transcript && audioBytes && env.AI && typeof env.AI.run === "function") {
    try {
      const b64 = bytesToBase64(audioBytes);
      const heard = await env.AI.run("@cf/openai/whisper-large-v3-turbo", { audio: b64 });
      transcript = clip(heard && heard.text, 12000);
    } catch (e) {}
  }

  let summary = "";
  let actions = [];
  const ai = await askAi(env, {
    system: SYSTEM_JSON,
    prompt: "Summarize this finished call for Solving Life LLC in plain English. Return JSON with keys summary and actions.\n\nTranscript:\n" + (transcript || "(no transcript available)"),
    max: 800,
    smart: true,
    what: "coach",
    json: true,
    live: true
  });
  if (ai && !ai.error) {
    let data = ai;
    if (!data.summary && (data.text || typeof data === "string")) {
      try { data = parseModelJson(typeof data === "string" ? data : data.text); } catch (e) { data = {}; }
    }
    summary = clip(data.summary, 1200);
    actions = asList(data.actions, 6, 180);
  }

  const created = new Date().toISOString();
  let storageKey = "";
  if (env.CALL_RECORDINGS && typeof env.CALL_RECORDINGS.put === "function" && audioBytes) {
    storageKey = "calls/" + callId + ".mp3";
    await env.CALL_RECORDINGS.put(storageKey, audioBytes, {
      httpMetadata: { contentType: contentType },
      customMetadata: { recordingId: info.recordingId }
    });
  } else if (env.HQ && typeof env.HQ.put === "function") {
    if (audioBytes) {
      storageKey = "phm:call:" + callId;
      await env.HQ.put(storageKey, audioBytes, {
        expirationTtl: 120 * 24 * 60 * 60,
        metadata: { type: contentType, name: "call.mp3", recordingId: info.recordingId }
      });
    }
    // Store metadata with recordingId (never the expiring Telnyx download URL)
    await env.HQ.put("phcr:" + callId, JSON.stringify({
      id: callId,
      recordingId: info.recordingId,
      audioKey: storageKey,
      from: info.from,
      created: created
    }), { expirationTtl: 120 * 24 * 60 * 60 });
  }

  // Deduplicate call_coach rows by call (one row per conversation)
  let rowId = callId;
  const fromLast10 = digits(info.from).slice(-10);
  const dedupeWindowMs = 5 * 60 * 1000;
  const nowMs = Date.now();
  if (env.LLC && typeof env.LLC.prepare === "function") {
    if (fromLast10) {
      try {
        const existing = await env.LLC.prepare(
          "SELECT id, created_at FROM call_coach WHERE id = ? OR from_number LIKE ? ORDER BY created_at DESC LIMIT 1"
        ).bind(callId, "%" + fromLast10).first();
        if (existing && existing.id) {
          const exMs = Date.parse(existing.created_at || "") || 0;
          if (existing.id === callId || (exMs && Math.abs(nowMs - exMs) <= dedupeWindowMs)) {
            rowId = existing.id;
          }
        }
      } catch (e) {}
    }
    await env.LLC.prepare(
      "INSERT OR REPLACE INTO call_coach (id, from_number, caller_name, transcript, summary, actions_json, r2_key, created_at, owner_only) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)"
    ).bind(rowId, info.from, info.name, transcript, summary, JSON.stringify(actions), storageKey || info.recordingId, created).run();
  } else {
    if (fromLast10) {
      for (const [k, v] of savedCalls.entries()) {
        if (k === callId || (sameLine(v.from, info.from) && Math.abs(nowMs - (v.t || 0)) <= dedupeWindowMs)) {
          rowId = k;
          break;
        }
      }
    }
    savedCalls.set(rowId, {
      id: rowId,
      from: info.from,
      t: nowMs,
      recordingId: info.recordingId,
      audioKey: storageKey,
      transcript: transcript,
      summary: summary,
      actions: actions
    });
  }

  // Update ph:calls so the HQ call log row shows the audio play button and summary
  if (env.HQ && typeof env.HQ.get === "function" && typeof env.HQ.put === "function") {
    try {
      const calls = (await env.HQ.get("ph:calls", "json")) || [];
      const audioId = storageKey.startsWith("phm:") ? storageKey.slice(4) : "";
      const cleanTx = transcript ? transcript.replace(/\b\d{3}-\d{2}-\d{4}\b/g, "[removed]") : "";
      let hit = calls.find(function (c) {
        if (!c) return false;
        if (c.id === rowId || c.id === callId) return true;
        return fromLast10 && sameLine(c.other, info.from) && Math.abs(nowMs - Number(c.t || 0)) <= 30 * 60 * 1000;
      });
      if (hit) {
        if (audioId) hit.audio = audioId;
        if (summary) hit.summary = summary;
        if (cleanTx) hit.transcript = cleanTx;
        if (info.recordingId) hit.recordingId = info.recordingId;
      } else {
        calls.unshift({
          id: rowId,
          dir: "in",
          other: info.from,
          status: "recorded",
          t: nowMs,
          audio: audioId || undefined,
          summary: summary || undefined,
          transcript: cleanTx || undefined,
          recordingId: info.recordingId || undefined
        });
        if (calls.length > 200) calls.length = 200;
      }
      await env.HQ.put("ph:calls", JSON.stringify(calls));
    } catch (e) {}
  }

  return json({
    ok: true,
    id: rowId,
    deduped: rowId !== callId,
    format: info.format,
    recordingId: info.recordingId,
    audioKey: storageKey,
    route: "/tx/v/crec",
    transcript: transcript,
    summary: summary,
    r2: storageKey.startsWith("calls/")
  });
}

async function coachCapHit(env) {
  try {
    const m = await import("./ai-stream.js");
    return await m.coachCapReached(env);
  } catch (e) {
    return false;
  }
}

async function askAi(env, opts) {
  if (opts && opts.what === "coach" && await coachCapHit(env)) return { error: "Coach daily cap reached." };
  const ai = env && env.__ai;
  if (!ai || typeof ai.ask !== "function") {
    try {
      const loaded = await import("./ai.js");
      return loaded.ask(env, opts);
    } catch (e) {
      return { error: "Coach uses ai.js ask() with feature tag coach. This copy does not include ai.js." };
    }
  }
  return ai.ask(env, opts);
}

async function askAiStream(env, opts, onDelta) {
  const ai = env && env.__ai;
  if (ai && typeof ai.askStream === "function") {
    return ai.askStream(env, opts, onDelta);
  }
  if (ai && typeof ai.ask === "function") {
    const t0 = Date.now();
    const res = await ai.ask(env, opts);
    const txt = typeof res === "string" ? res : (res && (res.text || res.say) || "");
    if (txt && typeof onDelta === "function") onDelta(txt);
    return { text: txt, via: (res && res.via) || "claude", firstTokenMs: Date.now() - t0, totalMs: Date.now() - t0 };
  }
  try {
    const loaded = await import("./ai-stream.js");
    return loaded.askStream(env, opts, onDelta);
  } catch (e) {
    throw new Error("Streaming AI helper unavailable.");
  }
}

/**
 * Streaming SSE endpoint (/api/call-coach/stream) for instant token-by-token coaching.
 * Uses fast tier (claude-haiku-5-5) via ai.js, ~150 tokens max, no throttle, separate $20/day cap.
 */
async function coachStream(request, env) {
  const parsed = await readJson(request);
  if (parsed.error) return parsed.error;
  const body = parsed.body || {};
  const isInterim = body.isInterim === true || body.final === false;
  const finalAt = Number(body.finalAt) || 0;
  const built = buildCoachPrompt({
    transcript: body.transcript,
    caller: body.caller,
    notes: body.notes,
    isInterim: isInterim
  });

  const enc = new TextEncoder();
  const tStart = Date.now();

  const stream = new ReadableStream({
    async start(controller) {
      let firstChunkAt = 0;
      const send = function (obj) {
        controller.enqueue(enc.encode("data: " + JSON.stringify(obj) + "\n\n"));
      };
      try {
        const res = await askAiStream(env, {
          system: SYSTEM,
          prompt: built.prompt,
          max: 150,
          smart: false,
          what: "coach",
          live: true,
          signal: request.signal
        }, function (chunk) {
          if (!firstChunkAt) firstChunkAt = Date.now();
          send({ type: "delta", text: chunk, isInterim: isInterim });
        });
        const parsedOut = parseFastCoachText(res.text);
        if (built.complex && !parsedOut.say) {
          parsedOut.say = "This needs a written quote. I will not give a total on this call.";
        }
        const totalMs = Date.now() - tStart;
        const firstWordMs = firstChunkAt ? (finalAt ? Math.max(0, firstChunkAt - finalAt) : (firstChunkAt - tStart)) : totalMs;
        send({
          type: "done",
          ok: true,
          isInterim: isInterim,
          via: res.via || "claude",
          say: parsedOut.say,
          advice: parsedOut.advice,
          firstWordMs: firstWordMs,
          totalMs: totalMs
        });
        if (!isInterim) {
          await logCoachLatency(env, {
            firstWordMs: firstWordMs,
            totalMs: totalMs,
            via: res.via || "claude",
            model: "claude-haiku-5-5"
          }).catch(function () {});
        }
      } catch (e) {
        if (!request.signal || !request.signal.aborted) {
          send({ type: "error", ok: false, error: String((e && e.message) || "Coach stream failed.") });
        }
      } finally {
        try { controller.close(); } catch (e) {}
      }
    }
  });

  return new Response(stream, {
    status: 200,
    headers: {
      "content-type": "text/event-stream; charset=utf-8",
      "cache-control": "no-store",
      "x-accel-buffering": "no"
    }
  });
}

async function coach(request, env) {
  const parsed = await readJson(request);
  if (parsed.error) return parsed.error;
  const body = parsed.body;
  const mode = body.mode === "summary" ? "summary" : "coach";
  const isInterim = body.isInterim === true || body.final === false;
  const built = buildCoachPrompt({
    transcript: body.transcript,
    caller: body.caller,
    notes: body.notes,
    isInterim: isInterim
  });
  let result;
  try {
    result = await askAi(env, {
      system: mode === "summary" ? SYSTEM_JSON : SYSTEM_JSON,
      prompt: mode === "summary"
        ? "Summarize this call for Solving Life LLC in plain English. Return JSON with keys summary and actions.\n\n" + built.prompt
        : built.prompt,
      max: mode === "summary" ? 800 : 150,
      smart: mode === "summary",
      what: "coach",
      json: true,
      live: true
    });
  } catch (e) {
    return json({ ok: false, error: "The coach could not reach the AI service." }, 502);
  }
  if (result && result.error && !result.text && !result.say && !result.summary) return json({ ok: false, error: result.error }, 501);
  const text = typeof result === "string" ? result : (result && (result.text || result.content) || "");
  let data = result && typeof result === "object" && (result.say || result.summary) ? result : null;
  if (!data) {
    try { data = parseModelJson(text); } catch (e) { data = parseFastCoachText(text); }
  }
  if (built.complex && !data.say) data.say = "This needs a written quote. I will not give a total on this call.";
  if (mode === "summary") {
    return json({ ok: true, mode: "summary", summary: clip(data.summary, 1200), actions: asList(data.actions, 6, 180), note: clip(data.note || data.summary, 1200) });
  }
  return json({ ok: true, mode: "coach", isInterim: isInterim, say: clip(data.say, 300), advice: asList(data.advice, 2, 160), verify: true });
}

async function live(request, env) {
  const url = new URL(request.url);
  const line = url.searchParams.get("line") === "tollfree" ? "tollfree" : "regular";
  const snap = snapshot(await loadStore(env, line), line);
  const accept = request.headers.get("accept") || "";
  const preferStream = url.searchParams.get("stream") === "1" || (accept.indexOf("text/event-stream") === 0);
  if (preferStream) {
    // Immediate SSE snapshot (and live push if keepalive=1 is requested)
    if (url.searchParams.get("keepalive") === "1") {
      const enc = new TextEncoder();
      let unsub = null;
      const body = new ReadableStream({
        start(controller) {
          controller.enqueue(enc.encode("event: snapshot\ndata: " + JSON.stringify(snap) + "\n\n"));
          unsub = subscribeLive(line, function (ev, payload) {
            try { controller.enqueue(enc.encode("event: " + ev + "\ndata: " + JSON.stringify(payload) + "\n\n")); } catch (e) {}
          });
          if (request.signal) {
            request.signal.addEventListener("abort", function () {
              if (unsub) unsub();
              try { controller.close(); } catch (e) {}
            });
          }
        },
        cancel() { if (unsub) unsub(); }
      });
      return new Response(body, {
        headers: { "content-type": "text/event-stream; charset=utf-8", "cache-control": "no-store", "x-accel-buffering": "no" }
      });
    }
    return new Response("data: " + JSON.stringify(snap) + "\n\n", {
      headers: { "content-type": "text/event-stream; charset=utf-8", "cache-control": "no-store" }
    });
  }
  return json(snap);
}

async function ingest(request, env) {
  const parsed = await readBodyFlexible(request);
  if (parsed.error) return parsed.error;
  return ingestFromBody(parsed.body || {}, env);
}

async function ingestFromBody(body, env) {
  const data = body && body.data && typeof body.data === "object" ? body.data : {};
  const payload = data.payload && typeof data.payload === "object" ? data.payload : (body.payload && typeof body.payload === "object" ? body.payload : body);
  const event = String(data.event_type || body.event_type || "");
  const line = lineForPayload(env, payload);
  if (event === "call.hangup" || event === "call.ended") {
    await setCallFlags(env, line, { status: "idle", transcriptOn: false, recordingOn: false, coachTier: "fast" });
    return json({ ok: true, line: line, status: "idle" });
  }
  if (event === "call.answered" || event === "call.initiated") {
    const cfg = (env && env.HQ && typeof env.HQ.get === "function" ? await env.HQ.get("ph:cfg", "json") : null) || {};
    await setCallFlags(env, line, { status: "listening", transcriptOn: true, recordingOn: cfg.recordCalls === true, coachTier: "fast" });
    return json({ ok: true, line: line, status: "listening" });
  }
  if (event && event !== "call.transcription") return json({ ok: true, ignored: true });
  const row = utteranceFrom(payload, line);
  if (!row) return json({ ok: true, line: line, stored: false });
  if (row.final) {
    await appendUtterance(env, line, row);
    broadcast(line, "transcript", row);
  } else {
    await setInterim(env, line, row);
    broadcast(line, "interim", row);
  }
  return json({ ok: true, line: line, stored: true, final: row.final, id: row.id });
}

function utteranceFrom(payload, line) {
  const td = payload.transcription_data && typeof payload.transcription_data === "object" ? payload.transcription_data : {};
  const text = String(td.transcript || td.text || payload.TranscriptionText || payload.transcript || "").replace(/\s+/g, " ").trim();
  if (!text) return null;
  const isFinalRaw = td.is_final !== undefined ? td.is_final : (payload.is_final !== undefined ? payload.is_final : payload.IsFinal);
  const isFinal = isFinalRaw === undefined ? true : (isFinalRaw === true || String(isFinalRaw).toLowerCase() === "true");
  const track = String(td.track || payload.track || payload.Track || "").toLowerCase();
  const speaker = track.indexOf("outbound") >= 0 || track === "self" || track === "agent" ? "Me" : "Caller";
  const stamp = Date.now();
  const id = [payload.call_control_id || payload.CallSid || line, td.transcription_id || payload.timestamp || stamp, text.slice(0, 24)].join(":");
  return { id: id, speaker: speaker, text: text.slice(0, 2000), final: isFinal, t: stamp };
}

export async function logCoachLatency(env, entry) {
  const kv = env && (env.HQ || env.COACH_KV);
  if (!kv || typeof kv.get !== "function" || typeof kv.put !== "function") return;
  const cur = (await kv.get("ph:cc:lat", "json")) || [];
  const list = Array.isArray(cur) ? cur : [];
  list.push({
    t: Date.now(),
    firstWordMs: Math.max(0, Number(entry && entry.firstWordMs) || 0),
    totalMs: Math.max(0, Number(entry && entry.totalMs) || 0),
    via: String((entry && entry.via) || "claude"),
    model: String((entry && entry.model) || "claude-haiku-5-5")
  });
  const trimmed = list.slice(-20);
  await kv.put("ph:cc:lat", JSON.stringify(trimmed));
}

async function ensureRecFlag(env, store) {
  if (!store.recordingOn && env && env.HQ && typeof env.HQ.get === "function") {
    try {
      const cfg = (await env.HQ.get("ph:cfg", "json")) || {};
      if (cfg.recordCalls === true) store.recordingOn = true;
    } catch (e) {}
  }
}

async function appendUtterance(env, line, row) {
  const store = await loadStore(env, line);
  const wasOff = !store.transcriptOn;
  store.status = "listening";
  store.transcriptOn = true;
  await ensureRecFlag(env, store);
  store.updated = Date.now();
  store.interim = null;
  if (!store.utterances.some(function (u) { return u.id === row.id; })) {
    store.utterances.push({ id: row.id, speaker: row.speaker, text: row.text, t: row.t, final: true });
    if (store.utterances.length > 80) store.utterances = store.utterances.slice(-80);
  }
  await saveStore(env, line, store);
  if (wasOff) broadcast(line, "status", { status: store.status, line: line, transcriptOn: true, recordingOn: !!store.recordingOn, coachTier: store.coachTier || "fast" });
}

async function setInterim(env, line, row) {
  const store = await loadStore(env, line);
  const wasOff = !store.transcriptOn;
  store.status = "listening";
  store.transcriptOn = true;
  await ensureRecFlag(env, store);
  store.updated = Date.now();
  store.interim = { id: row.id, speaker: row.speaker, text: row.text, t: row.t, final: false };
  await saveStore(env, line, store);
  if (wasOff) broadcast(line, "status", { status: store.status, line: line, transcriptOn: true, recordingOn: !!store.recordingOn, coachTier: store.coachTier || "fast" });
}

async function setCallFlags(env, line, patch) {
  const store = await loadStore(env, line);
  if (patch.status !== undefined) store.status = patch.status;
  if (patch.transcriptOn !== undefined) store.transcriptOn = !!patch.transcriptOn;
  if (patch.recordingOn !== undefined) store.recordingOn = !!patch.recordingOn;
  if (patch.coachTier !== undefined) store.coachTier = String(patch.coachTier || "fast");
  store.updated = Date.now();
  if (store.status === "idle") store.interim = null;
  await saveStore(env, line, store);
  broadcast(line, "status", {
    status: store.status,
    line: line,
    transcriptOn: !!store.transcriptOn,
    recordingOn: !!store.recordingOn,
    coachTier: store.coachTier || "fast"
  });
}

function snapshot(store, line) {
  return {
    ok: true,
    line: line,
    status: store.status || "idle",
    transcriptOn: !!store.transcriptOn,
    recordingOn: !!store.recordingOn,
    coachTier: store.coachTier || "fast",
    updated: store.updated || 0,
    interim: store.interim || null,
    utterances: Array.isArray(store.utterances) ? store.utterances : []
  };
}

function storeKey(line) {
  return "ph:cc:lines:" + (line === "tollfree" ? "tollfree" : "regular");
}

async function loadStore(env, line) {
  const kv = env && (env.HQ || env.COACH_KV);
  if (kv && typeof kv.get === "function") {
    const found = await kv.get(storeKey(line), "json");
    if (typeof found === "string") { try { return Object.assign(blank(), JSON.parse(found)); } catch (e) {} }
    if (found && typeof found === "object") return Object.assign(blank(), found);
  }
  return memory.get(line) || blank();
}

async function saveStore(env, line, row) {
  memory.set(line, row);
  const kv = env && (env.HQ || env.COACH_KV);
  if (kv && typeof kv.put === "function") {
    await kv.put(storeKey(line), JSON.stringify(row), { expirationTtl: 6 * 60 * 60 });
  }
}

function blank() {
  return { status: "idle", transcriptOn: false, recordingOn: false, coachTier: "fast", updated: 0, interim: null, utterances: [] };
}

function sameLine(a, b) {
  const da = digits(a);
  const db = digits(b);
  if (!da || !db) return false;
  return da === db || (da.length >= 10 && db.length >= 10 && da.slice(-10) === db.slice(-10));
}

function digits(value) {
  return String(value || "").replace(/\D/g, "");
}

function clip(value, max) {
  return String(value == null ? "" : value).replace(/\s+/g, " ").trim().slice(0, max);
}

function asList(value, max, each) {
  const list = Array.isArray(value) ? value : (typeof value === "string" && value.trim() ? [value] : []);
  return list.map(function (item) { return clip(item, each); }).filter(Boolean).slice(0, max);
}

function isInternal(request) {
  return new URL(request.url).hostname === "sl-board.internal";
}

async function readJson(request) {
  const raw = await request.text();
  if (raw.length > 100000) return { error: json({ ok: false, error: "Payload too large" }, 413) };
  try {
    return { body: raw ? JSON.parse(raw) : {} };
  } catch (e) {
    return { error: json({ ok: false, error: "Expected JSON" }, 400) };
  }
}

function json(obj, status) {
  return new Response(JSON.stringify(obj), {
    status: status || 200,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" }
  });
}
