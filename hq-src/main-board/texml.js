/**
 * Solving Life LLC. TeXML hooks for sl-board phone.js.
 * With coach and recordCalls both false, the XML is returned unchanged.
 * Only the two Solving Life LLC business lines are allowed for outbound caller ID.
 * No cell numbers, secrets, or Telnyx account IDs belong here.
 */

export const LIVE_GATE = /^\/(v\/(in|after|done|rec|status|bridge|talk|vm|quiet)|s\/in|f\/in|m\/[a-z0-9]+)$/;
export const GATE_WITH_STREAM = /^\/(v\/(in|after|done|rec|crec|status|bridge|talk|vm|quiet|stream)|s\/in|f\/in|m\/[a-z0-9]+)$/;
export const GATE_V2 = /^\/(v\/(in|after|done|rec|crec|ctx|screen|cc|status|bridge|talk|vm|quiet|stream)|s\/in|f\/in|m\/[a-z0-9]+)$/;

const GATE_HOST = "https://sl-phone.linaskerbelis.workers.dev";
export const MAIN_LINE = "+17206401644";
export const TOLLFREE_LINE = "+18777711040";
export const ALLOWED_CALLER_IDS = [MAIN_LINE, TOLLFREE_LINE];

export function allowedCallerId(value, fallback) {
  const clean = normalizeUs(value);
  if (ALLOWED_CALLER_IDS.indexOf(clean) >= 0) return clean;
  const fb = normalizeUs(fallback);
  if (ALLOWED_CALLER_IDS.indexOf(fb) >= 0) return fb;
  return MAIN_LINE;
}

export function phoneFlags(cfg) {
  const c = cfg || {};
  const dayCap = Number(c.coachDayCap);
  return {
    coach: c.coach === true,
    recordCalls: c.recordCalls === true,
    notice: c.notice == null || c.notice === "" ? "auto" : String(c.notice),
    coachDayCap: Number.isFinite(dayCap) && dayCap > 0 && dayCap <= 200 ? dayCap : 20
  };
}

/**
 * Wraps a TeXML <Dial> with optional recording notice, dual-channel call recording (/v/crec),
 * and Telnyx built-in Deepgram nova-3 live transcription (/v/ctx).
 * When coach and recordCalls are both false (the default), returns xml byte-identically.
 */
export function applyCoachTexml(xml, cfg) {
  const flags = phoneFlags(cfg);
  const notice = cfg && cfg.noticeSay === true;
  if (!flags.coach && !flags.recordCalls && !notice) return xml;
  let out = String(xml);
  if (notice && cfg.voice) {
    const say = '<Say voice="' + xmlEscape(cfg.voice) + '">' + xmlEscape(cfg.noticeText || "") + "</Say>";
    out = out.replace("<Dial", say + "<Dial");
  }
  if (flags.recordCalls) {
    const rec = cfg.recUrl || (GATE_HOST + "/v/crec");
    out = out.replace(
      /<Dial(?![^>]*\brecord=)/,
      '<Dial record="record-from-answer-dual" recordingStatusCallback="' + xmlEscape(rec) + '"'
    );
  }
  if (flags.coach) {
    const ctxUrl = (cfg && cfg.ctxUrl) || (GATE_HOST + "/v/ctx");
    const start = '<Start><Transcription transcriptionEngine="Deepgram" model="deepgram/nova-3" language="en" interimResults="true" transcriptionCallback="' + xmlEscape(ctxUrl) + '"/></Start>';
    out = out.replace("<Dial", start + "<Dial");
  }
  return out;
}

/**
 * Prescreen Gather TeXML for mode "screen" (off unless explicitly selected in ph:cfg).
 */
export function screenGatherTexml(cfg) {
  const c = cfg || {};
  const actionUrl = c.screenUrl || (GATE_HOST + "/v/screen");
  const voice = c.voice || "Telnyx.KokoroTTS.af_heart";
  const prompt = c.prompt || "Please say your name and why you are calling.";
  return (
    '<Gather input="speech" action="' + xmlEscape(actionUrl) + '" method="POST" speechTimeout="1" timeout="8" language="en-US" transcriptionEngine="Deepgram" model="deepgram/nova-3">' +
    '<Say voice="' + xmlEscape(voice) + '">' + xmlEscape(prompt) + "</Say>" +
    "</Gather>" +
    '<Redirect method="POST">' + xmlEscape(actionUrl) + "</Redirect>"
  );
}

export function callPathTexml(path, cfg) {
  const c = cfg || {};
  const main = allowedCallerId(c.from || c.callerId || c.main, MAIN_LINE);
  const timeout = c.ring || (path === "bridge" ? 30 : 20);
  const action = path === "bridge" ? "/v/bridge" : "/v/after";
  const number = path === "bridge" ? (c.to || main) : (path === "transfer" ? (c.forward || main) : main);
  const callerId = path === "ring" ? "" : ' callerId="' + xmlEscape(main) + '"';
  const dial = '<Dial timeout="' + timeout + '"' + callerId + ' action="' + GATE_HOST + action + '" method="POST"><Number>' + xmlEscape(number) + "</Number></Dial>";
  return applyCoachTexml(dial, c);
}

export function recordingKind(body) {
  const raw = body && (body.RecordingSource || body.recording_source || body.kind || "");
  if (String(raw).toLowerCase() === "voicemail" || String(body && body.action || "").indexOf("/v/done") >= 0) return "voicemail";
  if (String(raw).toLowerCase() === "call" || (body && body.recordCalls)) return "call";
  return "voicemail";
}

function normalizeUs(value) {
  const raw = String(value || "").replace(/[^\d+]/g, "");
  if (/^\+1\d{10}$/.test(raw)) return raw;
  const d = raw.replace(/\D/g, "");
  if (d.length === 10) return "+1" + d;
  if (d.length === 11 && d[0] === "1") return "+" + d;
  return "";
}

function xmlEscape(value) {
  return String(value || "").replace(/[&<>"]/g, function (c) {
    return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c];
  });
}
