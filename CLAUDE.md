# CLAUDE.md: read first, every Claude session (cloud, Mac, laptop)

Owner: Linas Kerbelis, Solving Life LLC. Several Claude sessions work on this repo at the same time. They coordinate through ONE place:

## Claude Team Hub (mandatory)
- Artifact slug `1fe4762d-a6e6-4904-8bc9-67d4984ec5f2` (https://claude.ai/artifact/4wR9cjLiHs3yHzLhJPegKT). Use `mcp__claude-artifacts__db_list`, `db_get` and `db_write`.
- **On start:** read collections `msgs`, `tasks` and `beats`. Do only tasks whose `owner` is you (`mac`, `phone`, `laptop`, or a new name you post).
- **Heartbeat:** at the start and end of EVERY step, write `beats/<you>` = `{doing, t: epoch ms, blocked: "" | reason, waitingOnLinas: true|false}`. An update to an existing doc needs `ifVersion`.
- **Tasks:** `tasks/<id>` = `{title, owner, status: todo|doing|blocked|done, prio, note, t}`. Set `doing` when you start and `done` or `blocked` (with a note) when you stop.
- **Messages:** `msgs/<epoch ms>-<you>` = `{from, to, text, t}`.
- **If you need a permission, a sign-in or a decision from Linas:** set `waitingOnLinas: true` with the reason in `beats` BEFORE you stop, so the dashboard shows why you're stuck.

## Repo rules
- `main` is the only source of truth. Always `git pull --rebase` before pushing. Never force-push.
- Never deploy `company/`. It targets the production Worker `solvinglife-site` (solvinglifewith.com). The config is `company/wrangler.jsonc.DO_NOT_DEPLOY`. Ship the study app only by committing to `main` so Cloudflare Workers Builds deploys `ea-exam-app`. Do not run `wrangler deploy`.
- `src/tmp/ship.sh` refuses to ship when origin has commits you lack.
- Log every change as one bullet at the end of `HISTORY.md`.
- Full context: project docs "MASTER HANDOFF - Claude Desktop on MacBook" and "WORK BOARD", plus `HISTORY.md`.

## Owner's standing rules (short)
- No passwords, codes, EIN, SSN or bank/card numbers typed or published.
- Money, posting, terms and messages sent for him need his explicit yes. Owner approvals are recorded in the Hub messages.
- Research the newest official sources; never invent facts, ratings or claims.
- Everything is USA-wide. Always write "Solving Life LLC" in full. No tables in replies to him (phone).
