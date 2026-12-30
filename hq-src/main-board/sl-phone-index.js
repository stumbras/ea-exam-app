/**
 * Solving Life LLC. Reference copy of the sl-phone gate.
 * This is the minimal change to the live 1 KB gate. It is not deployed from here.
 * PHONE_HOOK is read from the worker secret. No secret value belongs in this file.
 *
 * Added routes:
 * - /v/ctx    : Telnyx built-in <Start><Transcription> callback -> /tx/v/ctx
 * - /v/screen : Prescreened Gather callback (mode "screen")     -> /tx/v/screen
 * - /v/cc     : Telnyx Call Control webhook (browser calls)     -> /tx/v/cc
 * - /v/crec   : Call recording callback (TeXML + Call Control)  -> /tx/v/crec
 * - /v/stream : Retained unused WebSocket pass-through          -> /tx/v/stream
 *
 * Query params: passes both ?to= and ?from= through so /v/bridge can select
 * the outbound business caller ID (+17206401644 or +18777711040).
 */

export const ALLOW = /^\/(v\/(in|after|done|rec|crec|ctx|screen|cc|status|bridge|talk|vm|quiet|stream)|s\/in|f\/in|m\/[a-z0-9]+)$/;

export function describeForward(req, env) {
  const url = new URL(req.url);
  if (!env || !env.PHONE_HOOK || url.searchParams.get("k") !== env.PHONE_HOOK) {
    return { mode: "reject", status: 404 };
  }
  if (!ALLOW.test(url.pathname)) return { mode: "reject", status: 404 };
  const upgrade = req.headers.get("Upgrade") || "";
  const websocket = upgrade.toLowerCase() === "websocket" || url.pathname === "/v/stream";
  let path = "/tx" + url.pathname;
  let query = "";
  if (url.pathname.startsWith("/m/")) {
    path = "/tx/m";
    query = "?id=" + encodeURIComponent(url.pathname.slice(3));
  } else if (websocket && url.search) {
    query = url.search;
  } else {
    const keep = new URLSearchParams();
    if (url.searchParams.get("to")) keep.set("to", url.searchParams.get("to"));
    if (url.searchParams.get("from")) keep.set("from", url.searchParams.get("from"));
    if (url.searchParams.get("call")) keep.set("call", url.searchParams.get("call"));
    if (url.searchParams.get("line")) keep.set("line", url.searchParams.get("line"));
    const qs = keep.toString();
    if (qs) query = "?" + qs;
  }
  const headers = websocket ? new Headers(req.headers) : new Headers();
  headers.set("x-phone-hook", env.PHONE_HOOK);
  if (!websocket) headers.set("content-type", req.headers.get("content-type") || "application/octet-stream");
  return {
    mode: websocket ? "websocket" : "http",
    url: "https://sl-board.internal" + path + query,
    headers: headers
  };
}

export default {
  async fetch(req, env) {
    const plan = describeForward(req, env);
    if (plan.mode === "reject") return new Response("Not found", { status: plan.status });
    if (!env.HQ_APP || typeof env.HQ_APP.fetch !== "function") return new Response("Not found", { status: 404 });
    if (plan.mode === "websocket") {
      return env.HQ_APP.fetch(new Request(plan.url, { method: req.method, headers: plan.headers }));
    }
    const body = req.method === "GET" || req.method === "HEAD" ? undefined : await req.arrayBuffer();
    return env.HQ_APP.fetch(new Request(plan.url, { method: req.method, headers: plan.headers, body: body }));
  }
};
