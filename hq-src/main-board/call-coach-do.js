/**
 * STATUS (Step 7): RETAINED BOUND BUT UNUSED.
 * Live transcription now uses Telnyx's built-in Deepgram nova-3 transcription
 * (<Start><Transcription> on TeXML calls and transcription_start on browser calls),
 * which needs no DEEPGRAM_KEY and no WebSocket Durable Object.
 * CallCoachDO remains exported and bound on sl-board so no destructive DO migration is needed.
 */
/**
 * Solving Life LLC. Durable Object for one live call.
 * sl-board declares this class. It is not deployed from this repo.
 * No secrets and no cell numbers belong in this file.
 *
 * Telnyx opens the media WebSocket from <Start><Stream track="both_tracks">.
 * Deepgram nova-3 is used only when env.DEEPGRAM_KEY is set. Without that
 * secret the call continues and the Gather transcription is unchanged.
 */

export const DEEPGRAM_LISTEN = "wss://api.deepgram.com/v1/listen?model=nova-3&language=en&encoding=mulaw&sample_rate=8000&channels=2&multichannel=true&interim_results=true";

export function deepgramListenUrl() {
  return DEEPGRAM_LISTEN;
}

export function parseTelnyxMedia(raw) {
  let msg = raw;
  if (typeof raw === "string") {
    try { msg = JSON.parse(raw); } catch (e) { return null; }
  }
  if (!msg || typeof msg !== "object") return null;
  const event = String(msg.event || "");
  if (event !== "start" && event !== "media" && event !== "stop") return null;
  const media = msg.media || {};
  const start = msg.start || {};
  const track = String(media.track || start.media_format && "" || "inbound");
  return {
    event: event,
    track: track === "outbound" ? "Me" : "Caller",
    payload: String(media.payload || ""),
    callId: String(start.call_control_id || msg.stream_id || "")
  };
}

export function parseDeepgramMessage(raw) {
  let msg = raw;
  if (typeof raw === "string") {
    try { msg = JSON.parse(raw); } catch (e) { return { text: "", final: false }; }
  }
  const alt = msg && msg.channel && msg.channel.alternatives && msg.channel.alternatives[0];
  const text = String((alt && alt.transcript) || (msg && msg.transcript) || "").replace(/\s+/g, " ").trim();
  const who = msg && msg.channel_index && msg.channel_index[0] === 1 ? "Me" : "Caller";
  return { text: text, final: !!(msg && (msg.is_final === true || msg.speech_final === true)), speaker: who };
}

export class CallCoachDO {
  constructor(state, env) {
    this.state = state;
    this.env = env || {};
    this.clients = new Set();
    this.lines = [];
    this.deepgram = null;
    this.callId = "";
  }

  async fetch(request) {
    const upgrade = request.headers.get("Upgrade") || "";
    if (upgrade.toLowerCase() !== "websocket") {
      return new Response(JSON.stringify({ ok: true, lines: this.lines.slice(-40) }), {
        headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" }
      });
    }
    const Pair = globalThis.WebSocketPair;
    if (!Pair) return new Response("WebSocket is not available", { status: 501 });
    const pair = new Pair();
    const client = pair[0];
    const server = pair[1];
    server.accept();
    const role = new URL(request.url).searchParams.get("role");
    if (role === "hq") this.attachBrowser(server);
    else this.attachTelnyx(server);
    return new Response(null, { status: 101, webSocket: client });
  }

  attachBrowser(ws) {
    this.clients.add(ws);
    const drop = () => this.clients.delete(ws);
    ws.addEventListener("close", drop);
    ws.addEventListener("error", drop);
    try { ws.send(JSON.stringify({ type: "hello", lines: this.lines.slice(-40) })); } catch (e) {}
  }

  attachTelnyx(ws) {
    const self = this;
    ws.addEventListener("message", function (ev) {
      self.onTelnyxMessage(ev.data).catch(function () {});
    });
    ws.addEventListener("close", function () { self.closeDeepgram(); });
  }

  async onTelnyxMessage(raw) {
    const msg = parseTelnyxMedia(raw);
    if (!msg) return { ok: false, ignored: true };
    if (msg.callId) this.callId = msg.callId;
    if (msg.event === "stop") {
      this.closeDeepgram();
      this.broadcast({ type: "stop", callId: this.callId });
      return { ok: true, event: "stop" };
    }
    if (msg.event === "start") {
      this.broadcast({ type: "start", callId: this.callId });
      return { ok: true, event: "start", deepgram: !!this.env.DEEPGRAM_KEY };
    }
    if (!this.env.DEEPGRAM_KEY) return { ok: true, event: "media", deepgram: false };
    await this.ensureDeepgram();
    if (this.deepgram && msg.payload) {
      try { this.deepgram.send(msg.payload); } catch (e) {}
    }
    return { ok: true, event: "media", deepgram: true, track: msg.track };
  }

  async onDeepgramMessage(raw) {
    const heard = parseDeepgramMessage(raw);
    if (!heard.text) return { ok: true, empty: true };
    const line = { speaker: heard.speaker, text: heard.text, t: Date.now() };
    if (heard.final) this.lines.push(line);
    this.broadcast({ type: "line", line: line, final: heard.final });
    if (!heard.final || heard.speaker !== "Caller") return { ok: true, coached: false };
    const ai = this.env.__ai;
    if (!ai || typeof ai.ask !== "function") return { ok: true, coached: false };
    const result = await ai.ask(this.env, {
      system: "You are the live call coach for Solving Life LLC. Return JSON with say, advice, and facts. English only.",
      prompt: heard.text,
      max: 400,
      smart: false,
      what: "coach",
      json: true
    });
    const text = typeof result === "string" ? result : (result && (result.text || result.say) || "");
    this.broadcast({ type: "coach", text: text });
    return { ok: true, coached: true };
  }

  async ensureDeepgram() {
    if (this.deepgram || !this.env.DEEPGRAM_KEY) return;
    if (typeof this.env.openDeepgram === "function") {
      this.deepgram = await this.env.openDeepgram(deepgramListenUrl(), this.env.DEEPGRAM_KEY);
      return;
    }
    this.deepgram = null;
  }

  closeDeepgram() {
    if (this.deepgram && typeof this.deepgram.close === "function") {
      try { this.deepgram.close(); } catch (e) {}
    }
    this.deepgram = null;
  }

  broadcast(obj) {
    const data = JSON.stringify(obj);
    this.clients.forEach(function (ws) {
      try { ws.send(data); } catch (e) {}
    });
  }
}
