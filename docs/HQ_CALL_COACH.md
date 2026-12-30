# HQ call coach

Solving Life LLC. This note describes the live phone stack and the coach work on the review branch. It does not deploy anything.

## What is live today

`sl-phone` is a thin public webhook gate, one module, about 1 KB. It checks `?k=` against the secret `PHONE_HOOK`, allows only `/v/in`, `/v/talk`, `/v/quiet`, `/v/vm`, `/v/after`, `/v/done`, `/v/rec`, `/v/status`, `/v/bridge`, `/s/in`, `/f/in`, and `/m/<id>`, and forwards those requests to `https://sl-board.internal/tx/...` through the service binding `HQ_APP` with the header `x-phone-hook`.

All phone logic is in `sl-board` (60 modules). It speaks TeXML, not Call Control.

- `phone.js` handles `/tx/v/in`. It reads `ph:cfg`, checks open hours, and either sends after-hours voicemail, mode `ring` (Dial for the configured ring seconds, then `/v/after`), or mode `ai` (mp3 greeting, then a Gather speech loop to `/v/talk`). The Gather uses `transcriptionEngine="Deepgram"` and `model="deepgram/nova-3"` plus the existing keyterms. There is no Deepgram API secret on the worker. Telnyx runs Deepgram inside Gather.
- Voicemail is `<Record>` to `/v/rec`, stored in KV `phm:<id>` for 120 days, and transcribed with Workers AI Whisper.
- `/v/bridge` Dials with `callerId` set to the main line for outbound calls and transfers.
- Config is KV `ph:cfg`. The call log is `ph:calls`. Live state is `ph:live`. Per-number profiles are `ph:profiles`.
- Bindings on sl-board: `TELNYX_KEY`, `ANTHROPIC_KEY`, `GEMINI_KEY`, Workers AI `AI`, KV `HQ`, `LEADS`, `PORTAL`, D1 `LLC` and `SEODB`. There is no R2 binding and no Durable Object. Crons run every 15 minutes, every 2 minutes, and daily at 13:41 UTC.
- `ai.js` is shared. Fast tier and smart tier, Gemini fallback, caps in KV `ai:cfg` ($3 a day and $90 a month), usage in `ai:use:YYYY-MM`. Exports: `ask`, `askDoc`, `parseJson`, `usage`, `cfg`. The coach must call `ask` with `what: "coach"`. It must not call the Claude API itself and must not add a key name. The secret is `ANTHROPIC_KEY`.
- `intake.js` holds the price rules, `voiceTurn`, and `smsTurn`. The coach imports that module. It does not copy the price list. A complex case (more than one year, an LLC, or a rental) never gets a total.
- Screens are `call-ui.js`, `phone-ui.js`, and `inbox-ui.js`. Routes already include `/api/ph`, `/api/ph/save`, `/api/ph/media`, `/api/ph/webrtc-token`, and `/api/ph/live`.

The public main line is (720) 640-1644. The toll-free number +1 877 771 1040 stays in config and stays off. The KV note `ph:tf` still says pending. Do not put a cell number, a Telnyx object id, or a secret value in this repo.

## What this pull request adds

Source lives in `hq-src/main-board/`. It is not mounted on the live worker.

- `texml.js`: `callPathTexml` covers the AI-to-Linas transfer, `/v/bridge`, and `ring` mode. If `ph:cfg` has `coach: false` and `recordCalls: false`, each path's TeXML is byte for byte the plain `<Dial>`. When the flags are on, that Dial is preceded by `<Start><Stream track="both_tracks">` and gains `record="record-from-answer-dual"` with `recordingStatusCallback` on `/v/crec`. `/v/rec` is never used for a call recording. A `<Say>` uses `voiceEn` from `ph:cfg` only when the notice should play. Voicemail `<Record>` is left alone.
- `call-coach-do.js`: `CallCoachDO` accepts the Telnyx media WebSocket, handles `start`, `media`, and `stop`, and opens Deepgram nova-3 only when `DEEPGRAM_KEY` is set. Without that key the call continues. Final caller lines call `ai.js` `ask` with `what: "coach"` and `smart: false`, and the lines are pushed to HQ browser sockets.
- `sl-phone-index.js`: adds `/v/crec` and `/v/stream` to the allowlist. A WebSocket request is forwarded as the original Request so `Upgrade` is kept.
- `deploy-metadata.json`: the Durable Object binding `CALL_COACH` and migration `new_sqlite_classes: ["CallCoachDO"]`. `hq.js` must export the class or the upload is rejected.
- `/api/ph/caller?phone=` fills the caller card from D1 `LLC`, KV `ph:calls`, `ph:texts`, and leads when a call starts.
- `/tx/v/crec` stores the call recording in R2 `CALL_RECORDINGS` when that binding exists, otherwise KV `phcr:<id>` for 120 days. It writes the transcript and the smart-tier summary to D1 `LLC`. It refuses a voicemail callback.
- `call-coach-worker.js`: reference routes and helpers. Suggestions and summaries go through `ai.js` `ask` (`what: "coach"`, `smart: false` while the caller is talking, `smart: true` after the call). English only. The model id stays inside `ai.js`.
- The stream URL is on `sl-phone`, path `/v/stream`, added to the allowlist. Telnyx cannot open a WebSocket to sl-board, because that worker is behind Cloudflare Access. The gate already holds `PHONE_HOOK` and `HQ_APP`, and a service binding can forward the WebSocket upgrade to `https://sl-board.internal/tx/v/stream`. A second public route on sl-board would either fail the handshake or skip Access. That is why the path is on the gate.
- `Call` audio is held by a Durable Object class `CallCoachDO` on sl-board. It keeps the Telnyx media socket and, when a Deepgram streaming key exists, the Deepgram nova-3 English socket (same model string the Gather already uses: `deepgram/nova-3`). No Deepgram secret exists today. The new secret name, only if this stream is turned on, is `DEEPGRAM_KEY`. Until that secret exists, leave `coach` false and keep the Gather. The browser mic on the Main board is a fallback. It cannot hear a call on the same phone. Use speaker on a second device.
- Recording notice is `ph:cfg.notice`: `auto` (default), `on`, or `off`. Auto plays the short line only when the caller's area code is in an all-party-consent state (California, Florida, and Washington among them). Colorado numbers, including 720, do not get the line. `on` is the zero-risk choice.
- Transcripts and summaries are a D1 table on binding `LLC`. The migration is `hq-src/main-board/migrations/0001_call_coach.sql`. It is not applied. Recordings stay in the existing KV `phm:` pattern for 120 days until R2 exists. If binding `CALL_RECORDINGS` is present, audio goes there instead. The bucket needs a 1-year lifecycle delete. R2 is not on this account yet. It needs Workers Paid and R2 enabled. The engagement letter needs one line that calls may be recorded.
- The Main board coach panel is the piece we can test in this repo. On sl-board it mounts as a Coach panel on the live call screen in `call-ui.js` and on the call list, not as a second app.

Flags default off. With them off, routes, TeXML, voicemail, texts, fax, WebRTC, crons, bindings, and the module count stay as they are.

## Go-live checklist

1. Read the live sl-board version id and write it down. That id is the rollback.
2. Count modules (60), bindings (no R2, no Durable Object), and the three crons. If a count is already different, stop.
3. Patch sl-board with the upload metadata in `hq-src/main-board/deploy-metadata.json` (binding `CALL_COACH`, migration tag `v1-call-coach`, `new_sqlite_classes: ["CallCoachDO"]`) and `export { CallCoachDO } from "./call-coach-do.js"` in `hq.js`. Add the TeXML hooks in `phone.js` for the transfer, `/v/bridge`, and `ring` paths. Run the D1 migration on `LLC`. On sl-phone, use `sl-phone-index.js`: allow `/v/crec` and `/v/stream`, and forward WebSocket upgrades without rebuilding the headers. Add `DEEPGRAM_KEY` only when the stream will be turned on. Do not run `wrangler deploy` from this study repo.
4. Leave `coach` and `recordCalls` false. Place one call to (720) 640-1644 and confirm the greeting and voicemail or ring path is unchanged.
5. Turn the flags on for a test. Call (720) 640-1644 again. Prove a suggestion on screen, a recording, a summary, and the lead update. Then delete that test call.
6. Log the test in HISTORY.md, including the rollback version id.

## Rollback

Redeploy the sl-board version id from step 1, and the sl-phone version from before the allowlist change. KV `ph:cfg` flags go back to false. The D1 table can stay. It is not read while the flags are off.

## Open items

- R2 is not enabled. Recordings use KV for 120 days until `CALL_RECORDINGS` exists, then a 1-year lifecycle.
- `DEEPGRAM_KEY` does not exist. Gather Deepgram keeps working without it.
- `ph:tf` still says pending. Toll-free +1 877 771 1040 stays off.
- The engagement letter does not yet say calls may be recorded.

## 2026-12-17 Update — Steps 1–6, Low-Latency SSE Streaming & $20/day Coach Cap (Review Only, Not Deployed)

- **AI connection & models:** Uses Solving Life LLC HQ's existing connected Claude API through `ai.js` and `env.ANTHROPIC_KEY` (no separate AI provider or key):
  - Live suggestions: fast tier (`claude-haiku-5-5`) via `ai.js` `askStream()` with ephemeral prompt caching, token-by-token SSE streaming (`/api/call-coach/stream`), capped at ~150 tokens (1 `Say:` line + at most 2 tips).
  - After-call summaries: smart tier (`claude-sonnet-5-5`) via `ai.js` `ask()`.
  - Spending guard: separate daily runaway guard in `ph:cfg.coachDayCap` (default **$20/day**, adjustable 1–200), tracked in KV under `coach:use:YYYY-MM`, so live calls use Linas's $100/month Claude API credits first without being blocked by the shared `ai:cfg` $3/day cap. Gemini fallback triggers only if Anthropic fails or the $20/day coach cap is reached.
- **Built-in Telnyx Deepgram nova-3 transcription (no `DEEPGRAM_KEY`):**
  - TeXML calls use `<Start><Transcription transcriptionEngine="Deepgram" model="deepgram/nova-3" language="en" interimResults="true" transcriptionCallback="https://sl-phone.linaskerbelis.workers.dev/v/ctx"/>`.
  - Browser (WebRTC) calls use `/v/cc` (`call.answered` -> `transcription_start` + `record_start` via `TELNYX_KEY`, only when switches are on).
  - `CallCoachDO` and `/v/stream` remain bound and untouched as unused (Step 7).
- **Zero-throttle streaming & stale-draft cancellation:** Interim results appear immediately in the live transcript and start drafting; newer interim or final caller lines immediately abort stale drafts (`AbortController` + monotonic generation ID) so old suggestions never overwrite newer ones. `firstWordMs` measures time from the caller's final transcript timestamp to the first suggestion word on screen (target < 1.5s; must be measured on a real live call after deploy).
- **Call-from picker (Step 2):** Strict 2-number allowlist: Regular `+17206401644` (default) or Toll-Free `+18777711040`, wired across browser WebRTC (`callerNumber`), `/api/ph/save` `action:"call"`, `sl-phone` `?from=` forwarding, and `/tx/v/bridge`.
- **Prescreened answer mode `"screen"` (Step 3):** Off unless selected in Phone settings. Gathers caller name & reason, pushes `"<Name>: <reason> — tap to answer"`, rings HQ via `K()`, and falls back to existing AI intake on `/v/after` with the screened speech as the caller's first line.
- **Dual-format `/v/crec` (Step 5):** Accepts both TeXML form and Call Control JSON `call.recording.saved`, downloads the mp3 immediately, transcribes with Workers AI Whisper (base64 audio), saves audio in KV `phm:call:<id>` for 120 days, stores the Telnyx `recordingId` (never the expiring URL), and writes the D1 `call_coach` row with a smart-tier summary. Voicemail `/v/rec` is untouched.
- **HQ Intro Course:** Added 4-lesson beginner unit `TP_UNITHQ` (`uhq1`–`uhq4`) to `src/tp_path.js` and wired it into Cristy's guided Tax Preparer Path (`src/tp_journey.js`, step `shq`).
- **Live go-live checklist (requires Linas's explicit written OK):**
  1. Step 0 (Telnyx Mission Control): verify toll-free `+18777711040` is active on an outbound voice profile, and note the WebRTC credential connection webhook URL.
  2. Patch `sl-phone` (`/workspace/hq-fixes-live-staging/sl-phone/index.js`) and `sl-board` (`/workspace/hq-fixes-live-staging/sl-board/` — adding `ai-stream.js`, patching `ai.js`, `texml.js`, `call-coach-worker.js`, `phone.js`, `call-ui.js`, `hq.js`) with `coach=false`, `recordCalls=false`, `mode="ai"`, recording fresh rollback version IDs first.
  3. Test with switches off, then enable `coach: true`, `recordCalls: true`, `coachDayCap: 20` in `ph:cfg`, and point the Telnyx WebRTC credential connection webhook URL to `https://sl-phone.linaskerbelis.workers.dev/v/cc?k=<PHONE_HOOK>`.
