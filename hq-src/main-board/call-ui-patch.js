/**
 * Solving Life LLC — Call Coach UI & "Call from" picker logic for sl-board call-ui.js.
 *
 * Step 1: "Send to coach" button, Enter sends, Shift+Enter newline, clears box,
 *         keeps running conversation history.
 * Step 2: "Call from" picker strictly limited to +17206401644 (default) or +18777711040.
 * Step 4 + t656u:
 *   - Subscribes to /api/call-coach/live?stream=1&keepalive=1 over SSE (no 2s polling).
 *   - Displays interim & final live transcript lines immediately.
 *   - Starts streaming a suggestion draft on interim caller speech and finalizes on final
 *     speech via POST /api/call-coach/stream (fast tier claude-haiku-5-5, token-by-token SSE).
 *   - Cancels stale drafts immediately via AbortController + monotonic generation ID so
 *     older suggestions can never overwrite newer ones. No throttle.
 *   - Logs firstWordMs (final transcript timestamp -> first suggestion word rendered).
 */

export const CALL_FROM_OPTIONS = [
  { e164: "+17206401644", label: "Regular (720) 640-1644" },
  { e164: "+18777711040", label: "Toll-Free (877) 771-1040" }
];

export function pickCallerNumber(value) {
  const clean = String(value || "").replace(/[^\d+]/g, "");
  if (clean === "+18777711040" || clean === "18777711040" || clean === "87777711040") return "+18777711040";
  if (clean === "+18777711040") return "+18777711040";
  return "+17206401644";
}

export function normalizeAllowedLine(value) {
  const d = String(value || "").replace(/\D/g, "");
  if (d === "18777711040" || d === "8777711040") return "+18777711040";
  return "+17206401644";
}

/**
 * Pure controller for the Call Coach streaming panel (testable in Node & browser).
 */
export function createCoachController(opts) {
  const o = opts || {};
  const fetchFn = o.fetch || globalThis.fetch;
  const onRender = o.onRender || function () {};
  const onMetric = o.onMetric || function () {};
  const history = []; // finalized lines: { speaker, text, t, id? }
  let interimLine = null; // { speaker, text, t } | null
  let activeCtrl = null;
  let genId = 0;
  let currentSuggestion = "";
  let previousSuggestions = [];
  let lastMetric = null;

  function buildTranscriptPayload() {
    const list = history.slice(-12).map(function (r) {
      return { speaker: r.speaker, text: r.text };
    });
    if (interimLine && interimLine.text) {
      list.push({ speaker: interimLine.speaker, text: interimLine.text });
    }
    return list;
  }

  function cancelActive() {
    if (activeCtrl) {
      try { activeCtrl.abort(); } catch (e) {}
      activeCtrl = null;
    }
  }

  async function requestSuggestion(params) {
    const p = params || {};
    const isInterim = p.isInterim === true;
    const finalAt = Number(p.finalAt) || Date.now();
    const caller = p.caller || "";
    const transcript = buildTranscriptPayload();
    if (!transcript.length) return null;

    // Cancel any older in-flight draft immediately so stale suggestions never overwrite newer ones
    cancelActive();
    const myGen = ++genId;
    const ctrl = typeof AbortController !== "undefined" ? new AbortController() : null;
    activeCtrl = ctrl;

    let streamed = "";
    let firstWordMs = null;

    onRender({
      genId: myGen,
      status: isInterim ? "drafting" : "thinking",
      isInterim: isInterim,
      text: streamed,
      history: history.slice(),
      interim: interimLine,
      previous: previousSuggestions.slice()
    });

    try {
      const res = await fetchFn("/api/call-coach/stream", {
        method: "POST",
        credentials: "same-origin",
        signal: ctrl ? ctrl.signal : undefined,
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          transcript: transcript,
          caller: caller,
          isInterim: isInterim,
          finalAt: finalAt
        })
      });

      if (myGen !== genId) return null; // superseded before headers arrived

      if (!res || !res.ok) {
        onRender({ genId: myGen, status: "error", text: "Coach unavailable right now.", history: history.slice(), interim: interimLine, previous: previousSuggestions.slice() });
        return null;
      }

      if (res.body && typeof res.body.getReader === "function") {
        const reader = res.body.getReader();
        const dec = new TextDecoder();
        let buf = "";
        while (true) {
          const step = await reader.read();
          if (step.done) break;
          if (myGen !== genId) {
            try { reader.cancel(); } catch (e) {}
            return null;
          }
          buf += dec.decode(step.value, { stream: true });
          const parts = buf.split("\n");
          buf = parts.pop() || "";
          for (let i = 0; i < parts.length; i++) {
            const line = parts[i].trim();
            if (!line.startsWith("data:")) continue;
            let ev;
            try { ev = JSON.parse(line.slice(5).trim()); } catch (e) { continue; }
            if (myGen !== genId) return null;
            if (ev.type === "delta" && ev.text) {
              if (firstWordMs === null) {
                firstWordMs = Math.max(0, Date.now() - finalAt);
                lastMetric = { firstWordMs: firstWordMs, isInterim: isInterim, at: Date.now() };
                onMetric(lastMetric);
              }
              streamed += ev.text;
              currentSuggestion = streamed;
              onRender({
                genId: myGen,
                status: isInterim ? "draft" : "streaming",
                isInterim: isInterim,
                text: streamed,
                firstWordMs: firstWordMs,
                history: history.slice(),
                interim: interimLine,
                previous: previousSuggestions.slice()
              });
            } else if (ev.type === "done") {
              if (firstWordMs === null && ev.firstWordMs != null) {
                firstWordMs = ev.firstWordMs;
                lastMetric = { firstWordMs: firstWordMs, isInterim: isInterim, at: Date.now() };
                onMetric(lastMetric);
              }
              const finalTxt = streamed || (ev.say ? ("Say: " + ev.say + (ev.advice && ev.advice.length ? "\n" + ev.advice.map(function (t, idx) { return "Tip " + (idx + 1) + ": " + t; }).join("\n") : "")) : "");
              currentSuggestion = finalTxt;
              if (!isInterim && finalTxt) {
                previousSuggestions.unshift({ text: finalTxt, firstWordMs: firstWordMs, t: Date.now() });
                if (previousSuggestions.length > 5) previousSuggestions.pop();
              }
              onRender({
                genId: myGen,
                status: isInterim ? "draft-ready" : "done",
                isInterim: isInterim,
                text: finalTxt,
                firstWordMs: firstWordMs,
                history: history.slice(),
                interim: interimLine,
                previous: previousSuggestions.slice()
              });
            } else if (ev.type === "error") {
              onRender({ genId: myGen, status: "error", text: ev.error || "Coach error.", history: history.slice(), interim: interimLine, previous: previousSuggestions.slice() });
            }
          }
        }
      }
      return { genId: myGen, text: currentSuggestion, firstWordMs: firstWordMs, isInterim: isInterim };
    } catch (e) {
      if (ctrl && ctrl.signal && ctrl.signal.aborted) return null;
      if (myGen === genId) {
        onRender({ genId: myGen, status: "error", text: "Coach request failed.", history: history.slice(), interim: interimLine, previous: previousSuggestions.slice() });
      }
      return null;
    } finally {
      if (activeCtrl === ctrl) activeCtrl = null;
    }
  }

  function addManualText(text, caller) {
    const clean = String(text || "").trim();
    if (!clean) return null;
    const now = Date.now();
    interimLine = null;
    history.push({ speaker: "Caller", text: clean, t: now, manual: true });
    return requestSuggestion({ isInterim: false, finalAt: now, caller: caller || "" });
  }

  function onLiveInterim(row, caller) {
    if (!row || !row.text) return null;
    interimLine = { speaker: row.speaker === "Me" ? "Me" : "Caller", text: String(row.text).trim(), t: row.t || Date.now() };
    onRender({ genId: genId, status: "interim-transcript", text: currentSuggestion, history: history.slice(), interim: interimLine, previous: previousSuggestions.slice() });
    // Start drafting immediately on caller interim speech
    if (interimLine.speaker === "Caller" && interimLine.text.length >= 4) {
      return requestSuggestion({ isInterim: true, finalAt: interimLine.t, caller: caller || "" });
    }
    return null;
  }

  function onLiveFinal(row, caller) {
    if (!row || !row.text) return null;
    const entry = { id: row.id || String(Date.now()), speaker: row.speaker === "Me" ? "Me" : "Caller", text: String(row.text).trim(), t: row.t || Date.now() };
    if (!history.some(function (h) { return h.id && h.id === entry.id; })) {
      history.push(entry);
      if (history.length > 40) history.shift();
    }
    interimLine = null;
    onRender({ genId: genId, status: "final-transcript", text: currentSuggestion, history: history.slice(), interim: null, previous: previousSuggestions.slice() });
    // Finalize immediately when caller finishes speaking (no throttle)
    if (entry.speaker === "Caller") {
      return requestSuggestion({ isInterim: false, finalAt: entry.t, caller: caller || "" });
    }
    return null;
  }

  return {
    addManualText: addManualText,
    onLiveInterim: onLiveInterim,
    onLiveFinal: onLiveFinal,
    requestSuggestion: requestSuggestion,
    cancelActive: cancelActive,
    getHistory: function () { return history.slice(); },
    getInterim: function () { return interimLine; },
    getLastMetric: function () { return lastMetric; },
    getGenId: function () { return genId; }
  };
}
