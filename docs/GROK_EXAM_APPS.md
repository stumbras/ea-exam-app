# GROK HANDOFF: all Solving Life LLC exam study apps (Dec 17, 2026)

Written by Claude for Grok, so Grok can continue development and ship content updates on its own.
Owner: Linas Kerbelis, Solving Life LLC. The kids app (Becoming Genius) has its own handoff: GROK_KIDS.md in the repo root.
This file is in docs/, which .assetsignore keeps off the public site. Keep it that way: never move it to the repo root without adding it to .assetsignore.

## 1. What the apps are

One web app (a PWA) at https://study.solvinglifewith.com serves every exam app. Each "app" is the same build opened with a different link, its own manifest, name and icon. All apps share one question bank file per exam part.

Everything is free until Dec 31, 2026. The paywall comes back by itself on Jan 1, 2027 (cloud_sync.js acDraw checks 1798786800000; product_pages.py has _PROMO_END). Planned price: $49 a year for all apps. Linas and Cristy always have full access.

App links (add to https://study.solvinglifewith.com/):
- ?study Solving Life Academy (all exams in one)
- ?tp=me Tax School, ?course Foundation Course
- ?s65 Series 65, ?sie SIE
- ?edpna EDPNA (SSA disability representative)
- ?cble Customs Broker
- ?cdl CDL, ?drive Driver's Test (all states), ?moto Motorcycle
- ?cit US Citizenship
- ?mlo Mortgage Loan Originator (SAFE)
- ?txadj Texas all-lines adjuster
- ?coah CO Health, ?colife CO Life, ?coprop CO Property, ?cocas CO Casualty
- ?ap1 A+ Core 1, ?ap2 A+ Core 2, ?netplus Network+, ?secplus Security+, ?techplus Tech+
- ?kids Becoming Genius (see GROK_KIDS.md)
- Also /sim/ (tax simulations), /qb/ (QuickBooks practice), cdl-app.html, cit-app.html, drive-app.html, moto-app.html (redirect pages).

Parts (the number is the "part" field of every question). Counts are the live bank on Dec 17, 2026: questions / flashcards.
- 1 EA Individuals 1846 / 758
- 2 EA Businesses 993 / 282
- 3 EA Representation 1377 / 281
- 4 Bookkeeping, QuickBooks, Taxes course 181 / 251
- 5 Series 65 800 / 418
- 6 EDPNA 366 / 242
- 7 CAA and ITIN (W-7) 81 / 74
- 8 Colorado Notary 88 / 67 (Linas's own use only; do not improve)
- 9 Customs Broker 581 / 73
- 10 SIE 356 / 78
- 11 US Citizenship 124 / 128
- 12 Driver's Test 2120 / 2120
- 13 Motorcycle 130 / 98
- 14 CDL 382 / 382
- 15 MLO 252 / 88
- 16 Texas Adjuster 216 / 77
- 17 A+ Core 1 211 / 29
- 18 A+ Core 2 262 / 29
- 19 Network+ 222 / 36
- 20 Security+ 301 / 36
- 21 Tech+ 307 / 28
- 22 CO Health 1145 / 84
- 23 CO Property 1231 / 45
- 24 CO Casualty 1332 / 50
- 25 CO Life 908 / 60
Total about 21,600 items.

## 2. Access Grok needs (Linas grants these; never put any key in a file or chat)

- GitHub: write access to stumbras/ea-exam-app (the repo is PUBLIC, so never commit anything private). Pushing to main is the deploy.
- Cloudflare: not needed to ship. Cloudflare Workers Builds deploys automatically on every push to main. If Grok wants to look at logs, ask Linas for a READ-ONLY API token. Never run wrangler deploy.
- Google Play Console and Apple Developer belong to Linas. Grok does not need them for content updates (see section 7).
- Android signing key: stays in Linas's private Drive folder. Never copy or commit the .jks.
- Coordination: Bot Board sheet 1jEqGq0IyFYMG5XstIsYtbpVgPAwWhEtDQ02ZxrIeO4o (Grok bots) and the Claude Team Hub artifact (Claude sessions). Write a line on the Bot Board before and after each job.

## 3. Where the code is and how to build

Repo: https://github.com/stumbras/ea-exam-app, branch main = the only source of truth.
- The repo root is the BUILT site (index.html, sw.js, manifests, version.json). src/ holds the sources.
- Key source files in src/: app.html (shell), ea_adapt.js (engine), bank_*.js and the other *_bank*.js files (questions), gen*.js (number generators), forms.js, cloud_sync.js (sign-in, sync, paywall), product_pages.py, build.py (lists every bank file in order), pack_audio.py, mk_forms.py, kids*.js.
- HISTORY.md (repo root, not public) is the full project memory: sections 1-12 explain the layout, the formats, the tests and every version. Read sections 1-9 before the first change.

Steps in a fresh Linux workspace:
1. git clone https://github.com/stumbras/ea-exam-app ; then sh ea-exam-app/src/tmp/restore.sh
   It makes /home/claude/ea-app (sources) with pwa/ (build output) and checks the build is byte-identical to the live site. Edit the paths in the script if your home folder differs. If it does not say RESTORED ... identical, stop and find out why.
2. Edit files in /home/claude/ea-app (same names as src/).
3. Build: cd /home/claude/ea-app && python3 build.py "Build <date>"
4. Test (Node + Playwright, NODE_PATH=$(npm root -g)). Serve pwa/ with python3 -m http.server 8765 and a symlink named ea-exam-app pointing at pwa, then:
   - node tmp/t_audio_rule.js must print "audio rule ok".
   - node tmp/t_bias_guard.js must exit 0 (answer-length balance per part).
   - sh tmp/run_all.sh before any release that touches code, not only content.
   - Open the app links you changed at phone size 390x844 with a phone user agent. Zero page errors.
5. Ship: sh tmp/ship.sh "<version>" "<message>"
   It refuses if origin/main has commits you do not have (git pull --rebase first). It copies llc/, site_llc/, company/, sync/, social/ and hq-src from the repo into the build first (do NOT remove that step; a stale copy once rolled the main site back), commits as Linas, pushes main and the site branch. Cloudflare then deploys the Worker ea-exam-app in about 1-2 minutes.
6. Prove it: fetch https://study.solvinglifewith.com/version.json (must show your new build) and open 3 live app links. Compare with before.
7. Add ONE bullet at the end of HISTORY.md: date, what changed, how it was tested, "(Grok)".

## 4. Question format (most updates are here)

Q(part, domain, level, stem, correct, [wrong1, wrong2, wrong3], why)
- Also QX (EXCEPT-style questions), GEX generators, and flashcards with t:"f".
- The question id is "p" + part + "q" + a djb2 hash of the stem:
  h=5381; for each char c: h=((h<<5)+h+c)|0; id=(h>>>0).toString(36)
- NEVER reword an existing stem unless it is wrong. A new stem means a new id, and every user loses their progress on that question. Rewriting wrong choices or the explanation is safe.
- Users' progress lives in localStorage "ea-drill-v1" and in the sync Worker. Do not change that format.
- Wrong choices must be the same kind and about the same length as the right answer. The right answer must not be the longest choice by habit (t_bias_guard.js checks this).
- Every explanation says WHY the answer is right, in full sentences (target 60+ characters).
- Every figure must come from the newest official source (IRS, FINRA/NASAA, CBP, SSA, CompTIA objectives, Colorado DORA, Texas TDI, state DMV manuals). Never invent numbers. The EA bank uses tax year 2025 law for the exam window that starts March 2026 (HISTORY.md section 10 has the figures).
- Study audio rule: audio reads ONLY the question and then the correct answer. Never the choices, never wrong answers. t_audio_rule.js fails the run otherwise.

## 5. Rules Grok must follow (from CLAUDE.md, the owner's rules)

- Proof before done: nothing is reported done, live or working until tested live. If a check fails, say so in the first line.
- Never deploy company/ (it is the production Worker solvinglife-site for solvinglifewith.com). Never run wrangler deploy. Never push to do-not-deploy-solvinglife-site. Never force-push.
- Never deploy the sync Worker from the repo sync/ folder: that folder is OLDER than the live Worker solvinglife-sync. Leave it alone.
- Do not change Workers solvinglife-seo, sl-board (HQ), solvinglife-sync, solvinglife-site or any D1/KV data. Ask on the Bot Board.
- What Grok may ship directly after tests pass: new or corrected questions, wrong choices, explanations and flashcards in the bank files. Everything else (engine, layout, sign-in, paywall, prices, build scripts) goes in a pull request on a branch grok/<topic> for Claude or Linas to review.
- Any changed number, price or claim: search the whole repo and the live sites for the old value afterwards and report what is left.
- No passwords, keys, codes, EIN, SSN or bank numbers anywhere. No "official", "guaranteed", "IRS-approved" or pass-rate claims. Never name the tax software vendor publicly.
- Images as JPG, not PNG. No ZIP files.
- Money, posting, terms and messages sent for Linas need his explicit yes.
- Write "Solving Life LLC" in full. Linas reads on a phone: short updates, no tables.

## 6. Systems map (read-only for Grok)

- Worker ea-exam-app: the study apps (study.solvinglifewith.com). Static assets from the repo root; wrangler.jsonc there. Deployed by Workers Builds on push to main.
- Worker solvinglife-sync (sync.solvinglifewith.com): sign-in, progress sync, access/paywall. KV solvinglife-sync-progress.
- Worker sl-board: the Solving Life HQ dashboard. Worker solvinglife-seo: daily SEO report and a health check that also reads study.solvinglifewith.com/version.json (it emails an alert if it fails).
- Worker solvinglife-site: solvinglifewith.com (company pages). solvinglifellc-site: solvinglifellc.com. Both are off limits.
- Native apps (Capacitor): native/sl-native (com.solvinglifellc.study) and native/sl-kids (com.solvinglifellc.kids). Both load the live site, so content updates go live in the apps with no store update. A new store build is only needed if the native shell changes, and Linas does that.

## 7. Stores

- Google Play: both apps have public store pages (checked Dec 17, 2026): https://play.google.com/store/apps/details?id=com.solvinglifellc.study and ...?id=com.solvinglifellc.kids. Developer account belongs to Solving Life LLC; Linas manages it.
- Apple: organization enrollment was waiting on Linas at the last check. iOS builds are done in Xcode on his Mac.

## 8. Open work, in order (good first jobs for Grok)

1. Short explanations (under 60 characters) to rewrite into full "why" sentences. Count per part on Dec 17: Driver's 578, CO Life 390, CO Casualty 386, CO Property 325, CO Health 184, Tech+ 86, EA Individuals 83, Series 65 69, EA Representation 64, EA Businesses 61, EDPNA 60, Network+ 58, SIE 54, Bookkeeping 46, A+ Core 1 45. Explanation-only edits do not change ids, so they are safe.
2. Thin banks: CAA/ITIN (81), Motorcycle (130), Citizenship (124 questions; must match the USCIS 2025 civics test list), Bookkeeping (181), A+ Core 1 (211), Network+ (222), Texas Adjuster (216). Map each to the current official outline and fill the thin domains.
3. Flashcards: the CompTIA apps (28-36 each) and the CO insurance apps (45-84 each) need more flashcards (t:"f").
4. Series 65 and EDPNA: forms and glossary queue (see HISTORY.md section 9).
5. Paywall check in the first days of January 2027: confirm the paywall shows for new users and that Linas and Cristy still have full access. Report only; do not change sync.
6. iPhone Safari test of every app link at 390x844 (layout, audio, offline).
7. Old pull requests: #10 (answer choices, Dec 5) is most likely superseded by the Dec 13 question bank audit already on main. Compare, then ask Linas to close it. #4 and #1 also need a decision from Linas.

## 9. Links

- Live: https://study.solvinglifewith.com and /version.json
- Repo: https://github.com/stumbras/ea-exam-app (read HISTORY.md, CLAUDE.md, GROK_KIDS.md, docs/question_style_guide.md)
- Project docs (claude.ai Project "Solving Life LLC"): "MASTER HANDOFF - Claude Desktop on MacBook", "EA App - History and handoff", "Competitor research - all exam apps (Dec 2026)", "Next exam apps - research".
- Drive folder "Claude Handoff" holds the other handoffs and a copy of this file.
