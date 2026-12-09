# sync/ : WARNING, this folder is OLDER than the live sync worker (Dec 9 2026)

The live Worker `solvinglife-sync` (sync.solvinglifewith.com) has routes that `sync/worker.js` here does not have
(`/api/tutor`, `/api/study`, and more). It was last changed through the Cloudflare API, not from this folder.

- Do NOT deploy the sync worker from this folder.
- A copy of the live code from Dec 9 2026 is in the HQ KV namespace (sl-hq) under the keys
  `backup:sync:2026-12-09:worker.js` and `backup:sync:2026-12-09:tutor.js`.
- Live version on Dec 9 2026: 026fcf28-3aa4-4991-a290-4684ee539934. Bindings: KV `P`, services `HQ_AI` (sl-board) and `SEO`
  (solvinglife-seo), secrets `ADMIN` and `SECRET`; cron `*/10 * * * *`; custom domain sync.solvinglifewith.com.
- To fix this folder: copy the two KV values over `worker.js` and `tutor.js`, add the service bindings to `wrangler.jsonc`,
  run `tutor.test.mjs`, then remove this warning.
