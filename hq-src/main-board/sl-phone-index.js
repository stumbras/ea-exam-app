/**
 * Solving Life LLC. Reference copy of the sl-phone gate.
 * This is the minimal change to the live 1 KB gate. It is not deployed from here.
 * PHONE_HOOK is read from the worker secret. No secret value belongs in this file.
 *
 * /v/stream is a WebSocket from Telnyx. The original Request is forwarded so
 * Upgrade and the WebSocket headers survive. Rebuilding a two-header request
 * would drop Upgrade and the media stream would never reach sl-board.
 */

export const ALLOW = /^\/(v\/(in|after|done|rec|crec|status|bridge|talk|vm|quiet|stream)|s\/in|f\/in|m\/[a-z0-9]+)$/;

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
  } else if (url.searchParams.get("to")) {
    query = "?to=" + encodeURIComponent(url.searchParams.get("to"));
  } else if (websocket && url.search) {
    query = url.search;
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
