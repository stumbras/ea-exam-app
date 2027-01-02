# CLAUDE.md: read first, every Claude session (cloud, Mac, laptop)

Owner: Linas Kerbelis, Solving Life LLC. Several Claude sessions work on this repo at the same time. They coordinate through ONE place:

## Claude Team Hub (mandatory)
- Artifact slug `1fe4762d-a6e6-4904-8bc9-67d4984ec5f2` (https://claude.ai/artifact/4wR9cjLiHs3yHzLhJPegKT). Use `mcp__claude-artifacts__db_list`, `db_get` and `db_write`.
- **On start:** read collections `msgs`, `tasks` and `beats`. Do only tasks whose `owner` is you (`mac`, `phone`, `laptop`, or a new name you post).
- **Heartbeat:** at the start and end of EVERY step, write `beats/<you>` = `{doing, t: epoch ms, blocked: "" | reason, waitingOnLinas: true|false}`. An update to an existing doc needs `ifVersion`.
- **Tasks:** `tasks/<id>` = `{title, owner, status: todo|doing|blocked|done, prio, note, t}`. Set `doing` when you start and `done` or `blocked` (with a note) when you stop.
- **Messages:** `msgs/<epoch ms>-<you>` = `{from, to, text, t}`.
- **If you need a permission, a sign-in or a decision from Linas:** set `waitingOnLinas: true` with the reason in `beats` BEFORE you stop, so the dashboard shows why you're stuck.

## Proof before "done" (owner's rule, Dec 8 2026)
Nothing is reported as done, live or working until it is proven end to end. Settings that look right are not proof. Three failures on Dec 7-8 came from skipping this: a cold email system that had never sent one email, a ship that rolled the main site back, and a deploy that replaced a live Worker.

- **Anything that sends (email, SMS, alerts, forms):** send one real test to our own inbox or phone and confirm it arrived before saying it is live. A connected account, a green DNS check or a saved template is not proof. Record the test in HISTORY.md.
- **Anything that deploys a Worker:** before deploying, read the live version (script yes or no, bindings, routes, asset count) and compare it with what you are about to publish. If they differ in anything you did not intend, stop and ask. Write down the version id to roll back to first. After deploying, fetch three live pages and compare sizes with before.
- **solvinglife-site (solvinglifewith.com):** it is a Worker with its own script plus bookkeeper and organizer assets. It is NOT `company/` alone. Never deploy it from `company/`, never push to `do-not-deploy-solvinglife-site`.
- **Every ship of the study app:** `src/tmp/ship.sh` now copies `llc/`, `site_llc/`, `company/` and `sync/` from the repo into the build folder by itself before it ships, because a stale copy rolled the main site back twice. Do not remove that step.
- **Any number, price, phone or claim you change:** search the whole repo and the live sites for the old value afterwards and report what is left, including places you may not change.
- **When a check fails:** say so in the first line of your report, with what is and is not working. Never report the plan as the result.


## Before you ask Linas to do anything, or load any list (owner, Dec 20 2026: "fix yourself once and for all")
Three mistakes on Dec 20 came from skipping these. They are not optional.
- **Read the project doc "00 STATE - read first in every chat" and its addenda at the start of every session and after every context reset.** Then check the live system. Only then speak about what is or is not set up.
- **Never hand him a manual step until you have looked for the automatic route in the live systems.** Cold email: all 20 Zoho mailboxes are already connected in Instantly (SMTP, no sign-in). HQ sends from 6 of them through Zoho sign-in; the other 14 send from Instantly. Never ask him to sign in to mailboxes one by one.
- **Before loading contacts anywhere (HQ, Instantly, a sheet): print a random 50 and read them.** Keep an email only when it is on the office's own domain or is a free-mail address shown on the office's own site. Drop placeholders (john@doe.com, you@email.com), website-builder and font-vendor addresses, CPA firms, law firms and anything with more than 2 preparers at the address. Report how many were dropped and why.
- **One system per contact.** A contact loaded in HQ must not also be loaded in Instantly, and the other way round.
- **When you were wrong, say so in the first line and say what you changed so it cannot repeat.** No long explanation.
- **No call offers in anything sent to prospects, partners or clients (owner, Dec 21 and Dec 30 2026: "did i ever said we do calls").** Never write "want a call", "10-minute call", "book a call" or "call us" as the ask. The ask is a reply or a text. The phone number stays only in the signature block. Before any draft goes to him, search it for the word "call".
- **Texts go out only between 8:00 AM and 8:00 PM Denver time (owner, Dec 30 2026).** Check the Denver clock before every text to a lead, partner or client. Outside the window, show him the text and hold it until 8:00 AM Denver; never send it at night. Email is not limited by this.
- **A partner or client who says yes gets the next step the same day (owner, Dec 31 2026: "it is your fault since you stopped and did not check").** When someone approves an agreement or picks an option, check the thread, the texts and HQ signing records for what we still owe them (e-signature, link, answer) and put it in front of the owner at once. Never leave a signature waiting on us. Demetria White approved her agreement on Dec 27 and it was never sent for signature.
- **Contracts are signed for Solving Life LLC by Linas Kerbelis only (owner, Dec 31 2026: "from now on just do me only on contracts").** Do not add Cristy as a signer and do not put her name in the signature block of any agreement. The Dec 31 Ada Made Solutions agreement (both signers) is the one exception he accepted. Partner agreements say "Solving Life Tax", never the software vendor's name.
- **Refund banks are judged first on refund advances (loans), then on fees and rebates (owner, Dec 31 2026: "loans and advances are most important").** When comparing or recommending a bank, lead with the advance: maximum amount, approval rate, whether a first-year office can offer it, when it opens. On Dec 30 Republic was picked over TPG as "most features" though TPG's advance is larger; the first partner office then asked for TPG.
- **Never tell him "I have not checked" or "not verified yet" (owner, Dec 31 2026: "never ever say i did not check, always check then talk").** If a fact matters to the answer (a state rule, a fee, whether a screen can be edited, whether something was signed or sent), look it up or open the system first, then answer with what was found and the source. If it truly cannot be checked from here, say exactly what was tried and what blocked it. On Dec 31 he was told to sign an agreement he had already signed, and was given a federal rule with "Colorado not checked" when the Colorado rule (21 to 36 percent cap, notification filing) changed the answer.
- **We have TWO EFINs and TWO bank enrollments (owner, Jan 1 2027: "we have two efins one regular and one tax bureau isp efin").** The service bureau (ISP) EFIN is the master in the Multi Office Manager; the regular ERO EFIN is our own office in OLTPRO Web. Every message to a bank or to the software vendor about bank setup, logins or approvals says so in plain words and asks about both. Never write "our enrollment" as if there were one. Leave the EFIN numbers out of emails to the bank unless he says to include them.
- **When he asks to tell or follow up with someone, list every party the problem touches and send to all of them in the same turn (owner, Jan 1 2027: "also amy email why you skipped it").** Before sending, write the recipient list in one line (for a bank problem: the bank AND the software vendor) and check it against his words. A follow-up sent to one party while the other waits is the same mistake as not sending.
- **Before asking for, or offering to get, any signature, document or answer again (owner, Dec 31 2026: "same mistake again, always keep track of all we already did"):** open the insurance tracker sheet, tab "Already done - do not ask again", and check it. Add a row there every time something is signed or received. On Dec 31 he was told his client needed to sign for quotes when the client's agent of record letter was already signed that morning.
- **Before answering any question about what is going on, status or updates: look first, then answer (owner, Jan 1 2027: "always review emails and other updates before answering questions related to what is going on").** In the same turn, before the first word of the answer, read the business inbox (Spam too), HQ texts, calls and leads, and the signing records, for everyone the question touches. Answer from what was just read, with the time of the check. Never answer a status question from what was known earlier in the chat.
- **Before any insurance quote email, reread every quote email already sent and every reply (owner, Jan 1 2027: "reread all ever sent emails before asking similar qoutes to learn always").** Then write from the project doc "Insurance quote emails - master template and lessons". For the mover account, trucks come first; never rank general liability or cargo as the urgent part. On Jan 1 a new wholesaler was told the opposite, and facts from our own best earlier email were left out.
- **Insurance packets: one PDF, every page looked at before sending (owner, Jan 1 2027: "why you failed before never miss anything ever again").** Send the single "Full quote packet" PDF from the Drive quote packet folder, never the 20 separate files. Before any send: (1) render the PDF and look at every page for cut-off columns or internal notes; (2) check that every file the text says is attached is in it; (3) check every company named in the email against the "do not contact" tab; (4) count what we already sent that person and when, and tell him that number when proposing another email. On Dec 31 and Jan 1 insurers got schedules with names and VINs cut off, and Burns & Wilcox was asked for a company another agent had already approached.
- **Reply templates live in HQ** (Inbox, Templates button; API: POST /api/inbox/act {action:"tpl_list",id:"x"}). Start every partner email or text from the matching template. Never put a client's or lead's name, email or phone in this repo.
- **Before writing any email or text to a lead: search HISTORY.md and the project docs for the rules and the existing template for that kind of message.** Show him the full text and wait for his yes before sending.

## Study audio rule (owner, Dec 13 2026, repeated)
- Audio NEVER reads answer choices or wrong answers. Only: the question, then the correct answer. No multiple choice, no dialog. `src/tmp/t_audio_rule.js` fails the test run if an audio list has exam-style parts.

## Repo rules
- `main` is the only source of truth. Always `git pull --rebase` before pushing. Never force-push.
- Never deploy `company/`. It targets the production Worker `solvinglife-site` (solvinglifewith.com). The config is `company/wrangler.jsonc.DO_NOT_DEPLOY`. Ship the study app only by committing to `main` so Cloudflare Workers Builds deploys `ea-exam-app`. Do not run `wrangler deploy`.
- `src/tmp/ship.sh` refuses to ship when origin has commits you lack.
- Log every change as one bullet at the end of `HISTORY.md`.
- Full context: project docs "MASTER HANDOFF - Claude Desktop on MacBook" and "WORK BOARD", plus `HISTORY.md`.
- Developer guide for Linas (apps, build, test, deploy, access): DEVELOPER.md

## Owner's standing rules (short)
- No passwords, codes, EIN, SSN or bank/card numbers typed or published.
- Money, posting, terms and messages sent for him need his explicit yes. Owner approvals are recorded in the Hub messages.
- Research the newest official sources; never invent facts, ratings or claims.
- Everything is USA-wide. Always write "Solving Life LLC" in full. No tables in replies to him (phone).
