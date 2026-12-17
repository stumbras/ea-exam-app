/**
 * Solving Life LLC. TeXML hooks for sl-board phone.js.
 * With coach and recordCalls both false, the XML is returned unchanged.
 * The public main line may appear in examples. No cell number belongs here.
 */

export const LIVE_GATE = /^\/(v\/(in|after|done|rec|status|bridge|talk|vm|quiet)|s\/in|f\/in|m\/[a-z0-9]+)$/;
export const GATE_WITH_STREAM = /^\/(v\/(in|after|done|rec|status|bridge|talk|vm|quiet|stream)|s\/in|f\/in|m\/[a-z0-9]+)$/;

export function phoneFlags(cfg) {
  const c = cfg || {};
  return {
    coach: c.coach === true,
    recordCalls: c.recordCalls === true,
    notice: c.notice == null || c.notice === "" ? "auto" : String(c.notice)
  };
}

export function applyCoachTexml(xml, cfg) {
  const flags = phoneFlags(cfg);
  const notice = cfg && cfg.noticeSay === true;
  if (!flags.coach && !flags.recordCalls && !notice) return xml;
  let out = String(xml);
  if (notice && cfg.voice) {
    const say = "<Say voice=\"" + xmlEscape(cfg.voice) + "\">" + xmlEscape(cfg.noticeText || "") + "</Say>";
    out = out.replace("<Dial", say + "<Dial");
  }
  if (flags.recordCalls) {
    out = out.replace(/<Dial(?![^>]*\brecord=)/, "<Dial record=\"record-from-answer-dual\" recordingStatusCallback=\"" + xmlEscape(cfg.recUrl || "") + "\"");
  }
  if (flags.coach && cfg.streamUrl) {
    const start = "<Start><Stream url=\"" + xmlEscape(cfg.streamUrl) + "\" track=\"both_tracks\"/></Start>";
    out = out.replace("<Dial", start + "<Dial");
  }
  return out;
}

export function recordingKind(body) {
  const raw = body && (body.RecordingSource || body.recording_source || body.kind || "");
  if (String(raw).toLowerCase() === "voicemail" || String(body && body.action || "").indexOf("/v/done") >= 0) return "voicemail";
  if (String(raw).toLowerCase() === "call" || (body && body.recordCalls)) return "call";
  return "voicemail";
}

function xmlEscape(value) {
  return String(value || "").replace(/[&<>"]/g, function (c) {
    return { "&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;" }[c];
  });
}
