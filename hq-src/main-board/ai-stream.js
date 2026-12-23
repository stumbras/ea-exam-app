/**
 * Solving Life LLC — Streaming & separate coach-cap extension for sl-board ai.js.
 *
 * Uses the exact same model configuration as ai.js (claude-haiku-5-5 fast tier,
 * claude-sonnet-5-5 smart tier, ephemeral prompt caching, Gemini fallback).
 * Existing ai.js ask() callers keep their shared ai:cfg caps ($3/day, $90/month) unchanged.
 * Live call coaching uses its own daily runaway guard in ph:cfg.coachDayCap (default $20/day),
 * tracked in KV under coach:use:YYYY-MM so heavy call days never trip shared HQ AI limits.
 */

export const AI_DEFAULTS = {
  model: "claude-haiku-5-5",
  smart: "claude-sonnet-5-5",
  dayCap: 3,
  monthCap: 90,
  coachDayCap: 20,
  inRate: 1,
  outRate: 5,
  smartIn: 3,
  smartOut: 15,
  gemini: "gemini-flash-latest"
};

function mstMonth() { return new Date(Date.now() - 7 * 36e5).toISOString().slice(0, 7); }
function mstDay() { return new Date(Date.now() - 7 * 36e5).toISOString().slice(0, 10); }

async function kvGet(env, key, fallback) {
  if (!env || !env.HQ || typeof env.HQ.get !== "function") return fallback;
  return (await env.HQ.get(key, "json")) || fallback;
}

export async function coachDayCap(env) {
  const phCfg = await kvGet(env, "ph:cfg", {});
  const n = Number(phCfg && phCfg.coachDayCap);
  return Number.isFinite(n) && n > 0 && n <= 200 ? n : AI_DEFAULTS.coachDayCap;
}

export async function coachCapReached(env) {
  const cap = await coachDayCap(env);
  const use = await kvGet(env, "coach:use:" + mstMonth(), { usd: 0, days: {} });
  return ((use.days && use.days[mstDay()]) || 0) >= cap;
}

export async function recordCoachUsage(env, inTok, outTok, smart) {
  if (!env || !env.HQ || typeof env.HQ.put !== "function") return;
  const aiCfg = Object.assign({}, AI_DEFAULTS, await kvGet(env, "ai:cfg", {}));
  const key = "coach:use:" + mstMonth();
  const use = await kvGet(env, key, { month: mstMonth(), usd: 0, calls: 0, inTok: 0, outTok: 0, days: {}, gemini: 0, blocked: 0 });
  const cost = (inTok * (smart ? aiCfg.smartIn : aiCfg.inRate) + outTok * (smart ? aiCfg.smartOut : aiCfg.outRate)) / 1e6;
  use.usd = +(Number(use.usd || 0) + cost).toFixed(6);
  use.calls = (use.calls || 0) + 1;
  use.inTok = (use.inTok || 0) + inTok;
  use.outTok = (use.outTok || 0) + outTok;
  use.days = use.days || {};
  use.days[mstDay()] = +(Number(use.days[mstDay()] || 0) + cost).toFixed(6);
  await env.HQ.put(key, JSON.stringify(use));
}

/**
 * Streams tokens from Anthropic Messages API (fast tier by default, prompt caching on system)
 * with fallback to Gemini if Anthropic is unavailable or the coach cap is reached.
 * Calls onDelta(textChunk) as each token arrives and returns { text, via, firstTokenMs, totalMs }.
 */
export async function askStream(env, opts, onDelta) {
  const t0 = Date.now();
  const system = opts.system || "";
  const prompt = opts.prompt || "";
  const max = opts.max || 150;
  const smart = opts.smart === true;
  const signal = opts.signal;
  const fetcher = (env && env.__fetch) || fetch;
  const aiCfg = Object.assign({}, AI_DEFAULTS, await kvGet(env, "ai:cfg", {}));
  const blocked = await coachCapReached(env);

  if (env && env.ANTHROPIC_KEY && !blocked) {
    try {
      const res = await fetcher("https://api.anthropic.com/v1/messages", {
        method: "POST",
        signal: signal,
        headers: {
          "x-api-key": env.ANTHROPIC_KEY,
          "anthropic-version": "2023-06-01",
          "content-type": "application/json"
        },
        body: JSON.stringify({
          model: smart ? aiCfg.smart : aiCfg.model,
          max_tokens: max,
          stream: true,
          system: [{ type: "text", text: system, cache_control: { type: "ephemeral" } }],
          messages: [{ role: "user", content: prompt }]
        })
      });
      if (res.ok && res.body) {
        const reader = res.body.getReader();
        const dec = new TextDecoder();
        let buf = "";
        let full = "";
        let firstTokenMs = null;
        let inTok = 0;
        let outTok = 0;
        while (true) {
          const step = await reader.read();
          if (step.done) break;
          buf += dec.decode(step.value, { stream: true });
          const lines = buf.split("\n");
          buf = lines.pop() || "";
          for (let i = 0; i < lines.length; i++) {
            const line = lines[i].trim();
            if (!line.startsWith("data:")) continue;
            const raw = line.slice(5).trim();
            if (!raw || raw === "[DONE]") continue;
            let ev;
            try { ev = JSON.parse(raw); } catch (e) { continue; }
            if (ev.type === "message_start" && ev.message && ev.message.usage) {
              inTok = ev.message.usage.input_tokens || 0;
            } else if (ev.type === "content_block_delta" && ev.delta && ev.delta.type === "text_delta" && ev.delta.text) {
              if (firstTokenMs === null) firstTokenMs = Date.now() - t0;
              full += ev.delta.text;
              if (typeof onDelta === "function") onDelta(ev.delta.text);
            } else if (ev.type === "message_delta" && ev.usage) {
              outTok = ev.usage.output_tokens || outTok;
            }
          }
        }
        await recordCoachUsage(env, inTok, outTok, smart).catch(function () {});
        return { text: full.trim(), via: "claude", firstTokenMs: firstTokenMs, totalMs: Date.now() - t0 };
      }
    } catch (e) {
      if (signal && signal.aborted) throw e;
    }
  }

  // Reaching the coach daily cap stops coach suggestions. It never switches to Gemini.
  if (blocked) throw new Error("Coach daily cap reached.");

  // Fallback to Gemini only when Claude fails or is unavailable (cap not reached)
  if (env && env.GEMINI_KEY) {
    const res = await fetcher(
      "https://generativelanguage.googleapis.com/v1beta/models/" + aiCfg.gemini + ":generateContent",
      {
        method: "POST",
        signal: signal,
        headers: { "content-type": "application/json", "x-goog-api-key": env.GEMINI_KEY },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: system }] },
          contents: [{ role: "user", parts: [{ text: prompt }] }],
          generationConfig: { maxOutputTokens: max }
        })
      }
    );
    const data = await res.json().catch(function () { return {}; });
    if (res.ok) {
      const text = ((((data.candidates || [])[0] || {}).content || {}).parts || [])
        .map(function (p) { return p.text || ""; }).join("").trim();
      const firstTokenMs = Date.now() - t0;
      if (text && typeof onDelta === "function") onDelta(text);
      return { text: text, via: "gemini", firstTokenMs: firstTokenMs, totalMs: Date.now() - t0 };
    }
  }

  throw new Error(blocked ? "Coach daily cap reached." : "No AI available right now (cap reached or keys missing).");
}
