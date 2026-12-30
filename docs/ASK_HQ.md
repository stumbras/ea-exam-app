# Solving Life LLC — Ask HQ Side Assistant (Phases 1b–5)

Status: **LIVE** on Cloudflare Worker `sl-board` as of **December 23, 2026, 11:24 AM MT** (ahead of the 12:00–4:30 PM MT deploy freeze).

> This document intentionally omits live secrets, personal emails, cell numbers, and raw Worker source (`hq.js`, `inv.js`, `oauth.js`, `ask-ui.js`), because `stumbras/ea-exam-app` is a public repository.

## Live Versions & Rollback Chain

- **Current LIVE (v217 — Phases 3b, 4, 5):** `a1e6ba1a-5ab9-47ac-af80-5b18fd0ff867` (100% traffic)
- **Rollback (v216 — Phases 2, 3):** `19b5398d-d814-4169-9140-166615e7d497`
- **Prior (v215 — Phase 1b):** `0c9dd9e6-5e7d-44da-aead-68de3ca1c2b2`
- **Prior (v214 — Dec 23 hot-patch):** `2ae4acc2-4f1d-45d9-9296-7faebe7000d4`
- **Prior (v213):** `e34bb253-3d39-49e2-93f9-58eb3ec31968`

Verified post-deploy counts on v217:
- **64 modules** (4 modified in Phase 3b/4/5: `hq.js`, `inv.js`, `ask-ui.js`, `oauth.js`; 60 untouched)
- **24 bindings** (8 non-secret + 16 `secret_text` preserved via `keep_bindings: ["secret_text"]`)
- **1 Durable Object:** `CallCoachDO`
- **3 crons:** `*/15 * * * *`, `*/2 * * * *`, `41 13 * * *`

Post-deploy live SHA-256 read-backs (v217):
- `hq.js`: `840df7a391b19f13733123dbe0ae537545170560925d9c4fb6ce5420e3bc9819`
- `inv.js`: `0468b5153c2c3d3947d63fd3d180b03847a99bd245b990836139cab6352ebedd`
- `ask-ui.js`: `6537632a33c8d392ed735d2ab452decce94367c500d95c8a6f8f8382ee53d5d2`
- `oauth.js`: `29c250195accb43e02b528fce83d596e5798f132592c7078d9596e8f7c2a1b2f`
- `call-coach-worker.js` (untouched): `9f0f104dfabf9530580af43c3312942ff2a19642bfd15db589e3c2079e0175d4`
- `dismiss.js` (untouched): `56d3eecc4b9503f39d6032eccf141d463cd4f6f96c16c4fdd252f61456380927`

## Wired Endpoints & Features

- `GET/POST/DELETE /api/ask/chat` — per-user KV chat persistence (`ask:chat:<userKey>` for Business, `ask:chat:<userKey>:personal` for Personal; last 50 turns, targeted PII filter).
- `POST /api/ask` — receives active screen / open-item context (`threadId`, `leadId`, `clientId`, `invoiceId`, `taskId`, `summary`) and returns answer + up to 3 one-tap follow-up chips.
- `POST /api/ask/do` — **36 wired action types**:
  - Original 11 + Phase 2/3 (23 new = 34): tasks (`task_done`, etc.), leads (`lead_update`), clients (`client_add`, `client_update`), e-sign & IRC 7216 disclaimers (`sign_send`), full client packages (`package_send`), QBO invoices & payment links (`invoice_send`, `invoice_status`), email/SMS/WhatsApp/call/fax (`whatsapp_send`, `call_start`, `fax_send` with inline PDF, Drive PDF, or built-in cover note PDF generator, `phone_history`), inbox (`inbox_search`, `inbox_read`, `inbox_reply`), Google Calendar (`cal_add`, `cal_list`), Google Drive (`drive_search`, `drive_upload`), cold email (`cold_status`, `mailbox_toggle`, `campaign_toggle`), social draft queue (`social_draft`).
  - Phase 3b: `web_search` — read-only search with clickable sources via existing `GEMINI_KEY` (`google_search` grounding) and automatic fallback to `ANTHROPIC_KEY` (`web_search_20250305`).
  - Phase 5: `handoff_claude` — packages screen/open-item context and last 10 scrubbed turns (strips private turns in Personal mode), appends to the Bot Board `Messages` tab when Sheets write scope is available, and always renders an inline copyable brief card.
- `/oauth/google/start?acct=personal` — per-user Personal Google OAuth (`oauth:google:u:<userKey>` / `oauth:gtok:u:<userKey>`). Legacy `:p` personal Google token is strictly locked to the owner account (`userKey === "linas"`).

## Safety & Access Rules

- **1-tap Approve:** Kept for consequential external sends/payments/posts/deletes.
- **Partner rule:** Non-owner `needsOwner` actions queue cleanly instead of dead-ending, with low-priority owner notification.
- **Targeted PII guard:** Blocks SSNs, Luhn-valid payment cards, passwords/keys, and OTPs without false-blocking invoices, forms, or disclaimers.
- **Strict Personal isolation:** Cross-user tests confirmed a non-owner user in Personal mode cannot read the owner's `:p` Gmail, Calendar, or `ask:chat:<owner>:personal`.

## Automated Tests Run Before Deploy

- `node --check`: 64/64 modules passed.
- Unit & regression suites (Phase 2/3 all 23 new actions + Phase 3b/4/5 `web_search` Gemini/Anthropic paths, cross-user Personal isolation, owner `:p` backward-compat, Business mode, `handoff_claude` success/403-fallback/Personal-stripping): 100% pass.
- Headless Chrome at **1440 px**, **1000 px**, and **390 px**: 0 console errors, 0 page errors, 0 horizontal overflow.

## Signed-In Verification Checklist (for Claude / Linas)

Because Cloudflare Access blocks unauthenticated HTTP checks from outside the browser session, please verify after sign-in:
1. `/api/ph`, `/api/inbox`, `/api/ask`, `/api/ask/do`, `/api/ask/chat` return expected JSON.
2. Send 1 test email to `info@solvinglifellc.com` via Ask HQ (confirm Approve card + delivery).
3. Run `"Search the web for 2026 IRS standard mileage rate"` in Ask HQ and confirm clickable source links render.
4. Toggle **Business → Personal** and confirm isolated personal Gmail/Calendar load (and non-owner users see their own connect prompt or own account only).
5. Tap **Hand off to Claude** in Business mode to check whether the business Google OAuth token has Sheets write scope (if 403, confirm the inline **Copy brief** card renders cleanly).
