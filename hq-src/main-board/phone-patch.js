/**
 * Solving Life LLC — Phone patch helpers for sl-board phone.js.
 *
 * Step 2: Outbound "Call from" allowlist (+17206401644 or +18777711040) for
 *         action==="call" (/texml/calls) and /tx/v/bridge (?from=).
 * Step 3: Prescreened answer mode "screen" (off unless chosen in ph:cfg):
 *         - /tx/v/in     -> Gather caller name & reason (/v/screen)
 *         - /tx/v/screen -> save screened text to ph:live, push "Name: reason — tap to answer",
 *                           ring HQ via existing K() Dial
 *         - /tx/v/after  -> if unanswered, fall back to existing AI intake with screened text
 *                           as caller's first line.
 * Existing modes ("ai", "ring", "hq", "hqcells") remain byte-identical.
 */

import { allowedCallerId, applyCoachTexml, screenGatherTexml, MAIN_LINE } from "./texml.js";
import { shouldPlayNotice, NOTICE_TEXT } from "./call-coach-worker.js";

export const PHONE_MODES = ["ai", "ring", "hq", "hqcells", "screen"];

export function wrapDialWithCoach(dialXml, cfg, hookQuery, fromNumber, callSid, gateHost) {
  if (!cfg || (!cfg.coach && !cfg.recordCalls)) return dialXml;
  const host = gateHost || "https://sl-phone.linaskerbelis.workers.dev";
  const noticeSay = cfg.recordCalls === true && shouldPlayNotice({ RECORDING_NOTICE: cfg.notice || "auto" }, fromNumber || "");
  return applyCoachTexml(dialXml, {
    coach: cfg.coach === true,
    recordCalls: cfg.recordCalls === true,
    noticeSay: noticeSay,
    voice: cfg.voiceEn || cfg.voice || "Telnyx.KokoroTTS.af_heart",
    noticeText: NOTICE_TEXT,
    recUrl: host + "/v/crec" + (hookQuery || ""),
    ctxUrl: host + "/v/ctx" + (hookQuery || "") + (callSid ? "&call=" + encodeURIComponent(callSid) : "")
  });
}

export function buildBridgeTexml(toNumber, fromParam, cfg, hookQuery, callSid, gateHost) {
  if (!toNumber) return "<Say>Missing number.</Say><Hangup/>";
  const callerId = allowedCallerId(fromParam, (cfg && cfg.number) || MAIN_LINE);
  const raw = '<Say>Connecting.</Say><Dial callerId="' + xmlEsc(callerId) + '"><Number>' + xmlEsc(toNumber) + "</Number></Dial>";
  return wrapDialWithCoach(raw, cfg, hookQuery, toNumber, callSid, gateHost);
}

export function buildScreenPromptTexml(cfg, hookQuery, gateHost) {
  const host = gateHost || "https://sl-phone.linaskerbelis.workers.dev";
  return screenGatherTexml({
    screenUrl: host + "/v/screen" + (hookQuery || ""),
    voice: (cfg && (cfg.voiceEn || cfg.voice)) || "Telnyx.KokoroTTS.af_heart"
  });
}

/**
 * Formats the push notification body for prescreened calls:
 * e.g. "Thomas: question about a failed filing — tap to answer"
 */
export function formatScreenPush(knownName, fromNumber, speechResult) {
  const who = String(knownName || "").trim() || formatUs(fromNumber) || "Unknown caller";
  const said = String(speechResult || "").replace(/\s+/g, " ").trim().slice(0, 140);
  if (!said) return who + " — tap to answer";
  return who + ": " + said + " — tap to answer";
}

/**
 * Handles /tx/v/screen: saves screened speech to ph:live, pushes to HQ & phone,
 * and returns the existing K() Dial TeXML (wrapped with wrapDialWithCoach).
 */
export async function handleScreenCallback(deps, opts) {
  const speech = String(opts.speechResult || "").replace(/\s+/g, " ").trim().slice(0, 400);
  const from = opts.from || "";
  const sid = opts.callSid || "";
  const cfg = opts.cfg || {};
  const ringSec = Math.min(40, Math.max(15, Number(cfg.ring) || 25));
  const knownName = deps.lookupName ? await deps.lookupName(from) : "";
  const pushBody = formatScreenPush(knownName, from, speech);

  if (deps.liveStart) {
    await deps.liveStart({
      sid: sid,
      from: from,
      name: knownName,
      screened: speech,
      ring: ringSec,
      mode: "screen"
    });
  }
  if (deps.logCall) {
    await deps.logCall({ id: sid, status: "screened, ringing HQ", text: speech });
  }
  if (deps.notify) {
    await deps.notify("Incoming call (prescreened)", pushBody);
  }

  const targets = deps.getTargets ? await deps.getTargets() : [];
  const cells = deps.getCells ? deps.getCells(cfg) : [];
  if (!targets.length && !cells.length) {
    // No HQ targets online -> go straight to /v/after AI fallback
    return '<Redirect method="POST">' + xmlEsc((opts.gateHost || "https://sl-phone.linaskerbelis.workers.dev") + "/v/after" + (opts.hookQuery || "")) + "</Redirect>";
  }
  const dialXml = deps.buildDial(cfg, targets, cells, ringSec - 3, (opts.gateHost || "https://sl-phone.linaskerbelis.workers.dev") + "/v/after" + (opts.hookQuery || ""));
  return wrapDialWithCoach(dialXml, cfg, opts.hookQuery, from, sid, opts.gateHost);
}

/**
 * Handles /tx/v/after fallback for mode "screen" when Linas ignores or misses the call:
 * passes the screened speech into the existing AI intake as the caller's first line.
 */
export async function handleScreenAfterFallback(deps, liveRow, fromNumber, callSid) {
  const screened = (liveRow && liveRow.screened) || "";
  if (deps.liveEnd) await deps.liveEnd(callSid);
  if (deps.logCall) await deps.logCall({ id: callSid, status: "missed after screen, AI intake" });
  const turn = await deps.voiceTurn(callSid, fromNumber || (liveRow && liveRow.from) || "", screened);
  return {
    screened: screened,
    say: "Thanks for holding! Everyone is with a client right now, so I am the virtual assistant. " + ((turn && turn.say) || "")
  };
}

function formatUs(n) {
  const m = /^\+1(\d{3})(\d{3})(\d{4})$/.exec(String(n || ""));
  return m ? "(" + m[1] + ") " + m[2] + "-" + m[3] : String(n || "");
}

function xmlEsc(v) {
  return String(v || "").replace(/[&<>"]/g, function (c) {
    return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c];
  });
}
