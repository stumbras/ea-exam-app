# HQ Main board (version 1.0, Dec 8 2026)

Opening page of Solving Life HQ (Worker `sl-board`). Served at `/` and `/main`; the full HQ app moved to `/hq` (old links like `/#leads` forward to `/hq#leads`).

- `page.html` + `client.js` are the source. In the Worker they live in the module `main-board.js` as `PAGE` and `JS`, imported by `hq.js` as `MNB9`.
- Data: `GET /api/hub`, `/api/inbox/notif`, `/api/ph` (existing HQ APIs, same sign-in, same role rules; a tile is hidden when the user's role does not include its tab).
- Six tiles: Needs you, Messages, Phone/text/fax, Clients and leads, Today, Money (Study for roles without Money). Quick row: Call, Text, Email, Fax, New client. "Arrange" moves tiles; the order is saved per browser.
- Deployed by patching the live Worker through the Cloudflare API (HQ source is not in a repo). Rollback: deploy version 8721de1d-73e2-497f-b27e-0dfc55dfbd55. First version with the board: 00deae76-905c-4b32-a5e2-3f9367048034.
- Changes made to existing modules: `hq.js` (one import, the `/`, `/main`, `/main.js` routes, a "Main board" link in the full app), `mobile.js` (app start page is now `/main`).
