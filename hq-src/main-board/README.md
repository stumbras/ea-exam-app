# HQ Main board (version 2.0, Dec 17 2026)

Opening page of Solving Life HQ, Worker `sl-board`. Served at `/` and `/main`. The full HQ app stays at `/hq`. Old links such as `/#leads` still forward to `/hq#leads`.

Solving Life LLC. This folder is the source. It is not the live worker. Merging it does not change `sl-board`. Do not run `wrangler deploy` from this repo for HQ. That command ships the study app.

## Files

- `page.html` and `client.js` are the page. In the worker they live in the module `main-board.js` as `PAGE` and `JS`, imported by `hq.js`.
- `call-coach-worker.js` is the reference module for the Live Call Coach routes. It is not deployed from here.
- `t_main_board.mjs` is the local Playwright proof. `hq-src` is listed in `.assetsignore`, so none of these files are published to study.solvinglifewith.com.

## What the page does

Data still comes from the existing HQ reads, with the same sign-in and the same role rules: `GET /api/hub`, `GET /api/inbox/notif`, and `GET /api/ph`, all with `credentials: "same-origin"`. A tile stays hidden when the signed-in role does not include its tab. The People tile is hidden when the role has neither Clients nor Leads.

The board has search (`/` to focus, Escape to clear), status pills, a Needs attention filter, a Today switch between Calendar and Tasks, a Refresh button, and a Retry button on the error banner. Arrange mode only moves tiles the role can see. Reset order and Escape leave Arrange. Drag works next to the arrow buttons. On a phone, long lists use Show all and Show less. The theme follows the device and can be switched and remembered on this browser.

Quick actions are Call, Text, Email, Fax, New client, Simulator, and Live Call Coach. The grid is one row on a desktop and three across on a phone, and it changes when a role hides actions. Simulator opens in a new tab.

## Live Call Coach

The top bar and the quick row open Live Call Coach. It covers the Regular Line and the Toll-Free Line.

- Regular Line uses `S.ph.cfg.prettyNumber` when the phone API sends it, otherwise (720) 640-1644.
- Toll-Free Line uses `S.ph.cfg.tollFreeNumber` when the phone API sends it, otherwise the label Toll-Free Line.
- Each line shows Idle, Listening, or Live Call.
- Topics are Tax, Bookkeeping, Insurance, Moving, and General. Caller name and notes are kept per line. Recent callers and clients are suggested from the hub and phone payloads.
- The mic uses the browser speech API (Start, Pause, Stop), with Caller and Me, interim text, and a typed line for a phone that has no speech recognition or a noisy room.
- Auto-Coach asks after a new caller line, and it will not fire more than once every few seconds. Coach Now, the quick prompts, and End-of-Call Summary are always available. Say this next has a Copy button. Key facts include a verify-before-quoting line.
- `GET /api/call-coach/live?line=regular` or `line=tollfree` is polled while the coach is open. A `text/event-stream` response is read as a stream. If that route is not on the worker yet, the mic, the typed lines, and export keep working.
- `POST /api/call-coach` sends the rolling transcript, the line, the topic, and the caller context. If the worker answers 404 or 501, the page explains that the route is not on `sl-board` yet. Transcription and export still work.

No Claude key, Telnyx key, or other secret is in this folder. The key already lives on `sl-board`.

## What works as soon as the page and the coach route are on sl-board

Once `page.html` and `client.js` are the live `PAGE` and `JS`, and `POST /api/call-coach` is handled by `sl-board`, this works on a computer or a phone without any carrier change:

- The mic and the typed transcript
- Live coaching cards from Claude
- End-of-call summary, copy, and export
- The rest of the main board

The browser is the microphone. Speakerphone is enough for a first call: start the mic, let it hear the room, and read Say this next.

## One-time setup for automatic transcripts on both lines

Automatic streaming needs the phone worker, not a change to this page.

1. On `sl-board`, set `REGULAR_LINE_E164` to the regular Telnyx number and `TOLLFREE_LINE_E164` to the toll-free number, in E.164 form. Set `CALL_COACH_MODEL` only if you want a model other than `claude-sonnet-4-5`. `ANTHROPIC_API_KEY` is already the Claude key on this worker. An optional KV binding named `COACH_KV` keeps the rolling lines across isolates for 6 hours. Without it, lines stay in the isolate memory.
2. In `sl-phone`, when a call is answered on either number, start Telnyx transcription (`transcription_start` on that call). Confirm the current Telnyx field names before you ship that change. The Telnyx key stays on `sl-phone`.
3. Forward `call.transcription`, `call.initiated`, `call.answered`, and `call.hangup` through the existing `HQ_APP` binding to `https://sl-board.internal/tx/call-transcript`. `forwardCallEventToHQ` in `call-coach-worker.js` is that forwarder. The public host does not accept `/tx/call-transcript`.
4. `handleCallCoach` returns a Response for the three routes and `null` for everything else, so `hq.js` can do this before its other routes:

```js
import { handleCallCoach } from "./call-coach-worker.js";
const coach = await handleCallCoach(request, env);
if (coach) return coach;
```

After that, both lines show up in Live Call Coach without the mic.

## How to put this on sl-board

Do this by hand, against the HQ worker, after you have read the live script. Do not deploy it by pushing this repo, and do not run `wrangler deploy` here.

1. Read the live `sl-board` version id and write it down. That id is the rollback for this change.
2. Replace `PAGE` and `JS` in `main-board.js` with `page.html` and `client.js`.
3. Add `call-coach-worker.js` as a module and call `handleCallCoach` from the worker fetch handler.
4. Set the variables in the step above. Do not put their values in git.
5. Compare bindings, routes, and cron schedules with the version you wrote down. If anything you did not mean to change is different, stop.
6. Publish the worker with the same bindings. Fetch `/` and confirm the footer says Main board 2.0. Open Live Call Coach and confirm a typed line returns a card, or the setup note if the route was not included.

The first main board on `sl-board` was version `00deae76-905c-4b32-a5e2-3f9367048034`. The rollback used for that ship was `8721de1d-73e2-497f-b27e-0dfc55dfbd55`. Those ids are the original board, not the current live worker. Always roll back to the version you read in step 1.

Changes that were already made on the worker for version 1.0, and that this source still depends on: `hq.js` serves `/`, `/main`, and `/main.js`, and sends `/#...` to `/hq#...`. `mobile.js` starts at `/main`.

## Local proof

From the repo root, with Playwright installed:

```
NODE_PATH=$(npm root -g) node hq-src/main-board/t_main_board.mjs
```

The script checks the reference worker, then opens the page at 1280x800 and 390x844 against mocked hub, inbox, and phone payloads. It covers a full board, empty states, a failed day load and Retry, a restricted role, search, focus, Today, Arrange, the race between two loads, both phone lines, coaching cards, the carrier stream, and the 404 setup note.

`sh scripts/check_vendor_name.sh` must print ok.
