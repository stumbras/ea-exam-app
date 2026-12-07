# Tutor AI: "Explain my mistake" and "Ask the tutor"

Branch `tutor-ai` (Dec 7 2026). Nothing has been deployed.

## What it does
On the answer screen of EA Parts 1-3, Series 65 and EDPNA:
- **Explain my mistake** (shown only after a wrong answer)
- **Ask the tutor** (a short question box)

The answer comes back as plain text, followed by a "Source:" line that names the publication or regulation and section. Kids, CDL and the other apps do not get the buttons.

Exam ids sent to the server:
- `ea1`, `ea2`, `ea3`: current window, tax year 2025
- `ea_next` (with the part number): next window, tax year 2026
- `s65`, `edpna`

The EA exam-year switch in the app (`EAY`, localStorage `ea-eay`) picks between `ea1`-`ea3` and `ea_next`.

The system prompt holds the tutor to the official sources:
- EA: IRS publications, the Code, Treasury regulations and Circular 230. For `ea_next` only, also Rev. Proc. 2025-32.
- Series 65: NASAA and the Uniform Securities Act.
- EDPNA: 20 CFR 404 Subpart R, POMS and HALLEX.

It also tells the model to use one tax year only, to say "check the official source" when unsure, and never to give advice about a real person's situation. The app's own explanation for the question is sent along as context.

## Where it runs
The study app worker `ea-exam-app` serves static files only and has no sign-in. So the endpoint is in the **sync worker** `solvinglife-sync` (sync.solvinglifewith.com), which already checks the sign-in token, knows paid and free access, and has the KV binding `P`.

`POST /api/tutor` takes a Bearer token and `{exam, question, choices, picked, correct, explanation, ask, part?}`.

The model call goes to the HQ worker `sl-board`, which holds the Claude key:
- Binding: service binding `HQ_AI` in `sync/wrangler.jsonc`
- Request: `POST https://sl-board.internal/tx/tutor`, header `x-tutor-hook: <TUTOR_HOOK>`, body `{exam, system, prompt, user, team}`
- Expected reply: `{text, usd}` or `{error}`

The HQ route `/tx/tutor` is being added separately, on the HQ side.

## Limits
- **Paid users** (access `full`): 30 questions a day. The count resets at midnight Mountain time. KV key `tu:<sub>:<date>`.
- **Free and preview users**: 0. They see "The tutor is part of full access…".
- **Team** (info@solvinglifewith.com, linaskerbelis@gmail.com, info@solvinglifellc.com, cristyesplanada@gmail.com): no daily limit.
- **Everyone, team included**: a global cap of $30 a month, KV key `tucost:<YYYY-MM>`. The cost comes from HQ's `usd`. If HQ sends no `usd`, the call is counted at a high estimate ($1 per million input tokens, $5 per million output tokens, full answer length).
- A failed call does not use up a daily question.
- The constants are at the top of `sync/tutor.js`.

## Files
- `sync/tutor.js` (new): limits, prompts, HQ call
- `sync/worker.js`: the route
- `sync/wrangler.jsonc`: the `HQ_AI` binding
- `src/tutor_ui.js` (new): buttons, question box and display
- `src/app.html`: two hooks
- `src/build.py`: adds `tutor_ui.js` to the build
- Tests: `sync/tutor.test.mjs` (11 tests, run with `node sync/tutor.test.mjs`) and `src/tmp/t_tutor_ui.js` (Playwright, run against the local build on port 8765)

## How to switch it on
1. On the HQ side, the `/tx/tutor` route must exist in `sl-board`.
2. Set the same secret `TUTOR_HOOK` on both `solvinglife-sync` and `sl-board`. In Cloudflare: Workers, then the worker, then Settings, then Variables and Secrets.
3. Deploy `solvinglife-sync` with the new `HQ_AI` binding, and ship the app build.

Until all three are done, the buttons answer "The tutor is not available yet."
