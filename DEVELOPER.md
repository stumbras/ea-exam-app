# DEVELOPER.md: guide for Linas, the main developer of the Solving Life learning apps

Written Dec 17, 2026 by the Apps assistant for Linas Kerbelis (Solving Life LLC, GitHub @stumbras).
This file is in the repo root but is NOT published: `.assetsignore` keeps it off study.solvinglifewith.com.
Companion docs: `CLAUDE.md` (session rules), `HISTORY.md` (full project memory, sections 1-12), `docs/GROK_EXAM_APPS.md` (handoff written for Grok), `GROK_KIDS.md` (kids app).

## 1. Inventory

| App | URL | Where the code lives | How it goes live | Notes |
|---|---|---|---|---|
| Solving Life Academy (all exams) and every exam app | https://study.solvinglifewith.com/?study and the links below | github.com/stumbras/ea-exam-app: sources in `src/`, built site at the repo root | Push or merge to `main`. Cloudflare Workers Builds deploys Worker `ea-exam-app` in about 1-3 minutes | Live build shown at /version.json |
| EA Parts 1-3, Tax School, Foundation (bookkeeping) course | ?tp=me, ?course | same, `src/bank_p*`, `src/bk_*`, `src/tp_*` | same | |
| Series 65, SIE, EDPNA, CAA/ITIN, Customs Broker | ?s65, ?sie, ?edpna, ?cble | same, `src/s65_*`, `src/sie_*`, `src/edpna_*`, `src/caa_*`, `src/cble_*` | same | |
| Driver's, Motorcycle, CDL, Citizenship | ?drive, ?moto, ?cdl, ?cit; light pages drive-app.html, moto-app.html, cdl-app.html, cit-app.html | same, `src/drive_bank.js`, `src/moto_*`, `src/cdl_bank.js`, `src/cit_*` | same | Citizenship must match the USCIS 2025 civics list |
| MLO, Texas Adjuster, CompTIA A+ (Core 1, 2), Network+, Security+, Tech+ | ?mlo, ?txadj, ?ap1, ?ap2, ?netplus, ?secplus, ?techplus | same, `src/mlo_*`, `src/txadj_*`, `src/comptia_*` | same | |
| Colorado Health, Life, Property, Casualty | ?coah, ?colife, ?coprop, ?cocas | same, `src/coah_*`, `src/colife_*`, `src/coprop_*`, `src/cocas_*`, `src/copc_*` | same | Linas's own pre-licensing study |
| Colorado Notary | inside the app (part 8) | `src/notary_*` | same | Linas's own use only |
| Tax simulations, QuickBooks practice | /sim/, /qb/ | `sim/`, `qb/` at root (built from `src/sim_*`) | same | |
| Movers training course | https://study.solvinglifewith.com/movers/ | `movers/` at root, `movers-api/` (not published) | same | Moving Systems bot works on it |
| Becoming Genius (kids) | https://study.solvinglifewith.com/kids/ , ?kids, manifest-kids.webmanifest | same build, `src/kids*.js`, `kids/` | same | Always free; see GROK_KIDS.md |
| Admin hub (threads inbox, moderation) | https://study.solvinglifewith.com/admin/ , mod.html | `admin/`, mod.html | same | |
| Progress sync, sign-in, paywall | https://sync.solvinglifewith.com | Live Worker `solvinglife-sync`. Repo `sync/` is OLDER than live (see `sync/README.md`) | Changed through the Cloudflare API, not from the repo. Last deploy Dec 14, 2026 | Do NOT deploy from `sync/` |
| Google Play apps: "Enrolled Agent, Series 65 Prep" (com.solvinglifellc.study) and "Becoming Genius: Kids Learning" (com.solvinglifellc.kids) | play.google.com | `native/sl-native`, `native/sl-kids` (Capacitor, Android + iOS projects) | Both load the live site, so content updates need no store update. A new store build only if the native shell changes | Both have public Play pages (checked Dec 17) |
| Apple / iOS apps | none live | same `native/*/ios` | Xcode on the Mac | Apple Developer org enrollment not confirmed |
| Becoming Genius on Roblox | not published | `roblox/` (Rojo project) | GitHub Actions `roblox-ci.yml` builds and tests; publishing to Roblox is manual | Excluded from the site |
| SL Books bookkeeping app | https://solvinglifewith.com/bookkeeper/ (page title "Moving Systems") | A copy in repo `bookkeeper_web/public/bookkeeper/` from private repo stumbras/sl-books-moving `web/`. A local copy on the Grok box: /workspace/solving_life/bookkeeper_app_parity (no GitHub remote) | Worker `solvinglife-bookkeeper-web` on route solvinglifewith.com/bookkeeper* | Belongs to Moving Systems; confirm which copy is master |
| Company site pages about the apps | https://www.solvinglifewith.com | `llc/`, `company/`, `site_llc/` in this repo (not published by the study Worker) and the Grok box /workspace/solving_life | Guarded site_banner scripts on the Grok box only | Websites bot area |

Out of scope here: stumbras/sl-books-moving (moving software, Moving Systems bot), the Solving Life Tax Partner App and tax training (Tax Systems bot), darbas (empty repo).

## 2. Get the code

```
git clone https://github.com/stumbras/ea-exam-app
cd ea-exam-app
git pull --rebase          # always, before you start and before you push
```
`main` is the only source of truth. Never force-push. The repo is about 3.7 GB of history, so a first full clone is slow; `git clone --filter=blob:none` gives a faster partial clone.
Mac setup script (Homebrew, git, gh, node, python, Android Studio, Claude Code, Playwright): `tools/mac-setup.sh`.

## 3. Edit and rebuild the study apps

The repo root is the BUILT site. Edit the sources in `src/`, then rebuild; do not hand-edit the root `index.html`.
Key sources: `src/app.html` (shell), `src/ea_adapt.js` (engine), `src/bank_*.js` and other `*_bank*.js` (questions), `src/gen*.js`, `src/cloud_sync.js` (sign-in, sync, paywall), `src/build.py`, `src/sw.src.js`, `src/kids*.js`.

The build scripts were written for Claude's Linux sessions and use fixed paths `/home/claude/ea-exam-app` (repo) and `/home/claude/ea-app` (working sources). On a Mac, either pass your own paths or make those folders (for example symlinks) first. Whether the scripts run unchanged on macOS: unknown, ask Claude.

1. Restore the working folders and check the build matches the published app:
   ```
   sh src/tmp/restore.sh /path/to/ea-exam-app /path/to/ea-app
   ```
   It must print "RESTORED: ... build is identical". If it says the build differs, stop and find out why.
2. Edit files in the working sources folder (same file names as `src/`).
3. Build:
   ```
   cd /path/to/ea-app && python3 build.py "Build YYYY-MM-DD HH:MM"
   ```
   `build.py` writes `pwa/index.html`, copies `sw.src.js` to `pwa/sw.js`, and writes `pwa/version.json`.
4. Test (see section 4), then ship (section 5).

Question rules: never reword an existing question stem unless it is wrong. The question id is a hash of the stem, so a new stem resets every user's progress on it. Editing wrong choices or explanations is safe. Audio reads only the question and then the correct answer.

## 4. Test locally

```
cd /path/to/ea-app/pwa && python3 -m http.server 8765
```
(The tests expect a symlink named `ea-exam-app` pointing at `pwa`.) Then, with Node and Playwright (NODE_PATH=$(npm root -g)):
- `node tmp/t_audio_rule.js` must print "audio rule ok".
- `node tmp/t_bias_guard.js` must exit 0 (answer-length balance).
- `sh tmp/run_all.sh` before any release that touches code.
- Open the app links you changed at phone size 390x844. Zero page errors.
- From the repo root: `sh scripts/check_vendor_name.sh` must print "ok".

## 5. Deploy

- Live = `main`. A push to `main`, or a merge of a pull request into `main`, makes Cloudflare Workers Builds deploy `ea-exam-app`. No build command; it runs `npx wrangler deploy` from the repo root.
- Claude's ship script does this for you:
  ```
  sh tmp/ship.sh "<version>" "<message>"
  ```
  It refuses if origin/main has newer commits. It copies `llc/`, `site_llc/`, `company/`, `sync/`, `social/` and `hq-src/` from the repo into the build first (do not remove that step; a stale copy rolled the main site back twice). It commits as Linas and pushes `main` and the `site` branch.
  Recommended for Linas: ship to a branch and open a pull request for anything beyond question content, then merge.
- Prove it: fetch https://study.solvinglifewith.com/version.json (must show your build) and open 3 live app links.
- Add one bullet at the end of `HISTORY.md`.

Do NOT:
- run `wrangler deploy` by hand for the study app;
- deploy anything from `company/` (its config is `company/wrangler.jsonc.DO_NOT_DEPLOY`) or push to `do-not-deploy-solvinglife-site`;
- deploy the sync Worker from the repo `sync/` folder;
- re-enable Workers Builds for `solvinglife-site`;
- force-push.

## 6. Cache, version and name checks

- `version.json` gets a new build id on every build. Never use a fixed "dev" id, or installed apps will not notice updates.
- The service worker cache name is `const CACHE="ea-app-v4"` in `src/sw.src.js` (copied to `sw.js`). It has not changed in recent builds because pages are refreshed by version check. If users keep seeing an old version after an update, bump it (v4 to v5) in `src/sw.src.js` and rebuild.
- `sh scripts/check_vendor_name.sh` must pass: it blocks the tax software vendor's name and the retired plural product name. The software name is "Solving Life Tax".

## 7. Sync worker

Worker `solvinglife-sync` at sync.solvinglifewith.com, KV `solvinglife-sync-progress`, cron every 10 minutes. It was last deployed through the Cloudflare API (Dec 14, 2026). The repo `sync/` folder is older than live and has a warning in `sync/README.md`. Before any change, download the live script from Cloudflare, and keep its bindings and secrets. Ask before changing it.

## 8. Store apps

- Capacitor projects: `native/sl-native` (com.solvinglifellc.study, loads https://study.solvinglifewith.com/?app=native) and `native/sl-kids` (com.solvinglifellc.kids, loads ?kids&app=native).
- Content updates go live inside the store apps automatically, because they load the live site.
- A new store build is needed only when the native shell changes (icon, name, permissions, Capacitor version): `npm install`, `npx cap sync`, then Android Studio (`android/`) for the Play upload, or Xcode (`ios/`) on the Mac for Apple.
- The Android upload key is kept in Linas's private Drive, not in git.
- The store build of the kids app turns off the message board, live battles and the online leaderboard (child-privacy rules).

## 9. Roblox

`roblox/` is a Rojo project for Becoming Genius on Roblox. `rokit.toml` pins rojo 7.4.4, selene 0.27.1 and lune 0.8.9. GitHub Actions `roblox-ci.yml` checks the question bank (`node roblox/tools/export_bank.js --check`), runs selene, runs the lune tests in `roblox/tests/` (including quiz_engine), and builds the place file. Locally: `cd roblox && rokit install && selene src && lune run tests/quiz_engine.luau && rojo build default.project.json -o BecomingGenius.rbxl`. Plan: `roblox/GAME_FACTORY_PROMPT.md`.

## 10. Company site and bookkeeper caveat

- `llc/`, `company/` and `site_llc/` in this repo are company-site sources. The study Worker does not publish them. The company site (Worker `solvinglife-site`, www.solvinglifewith.com) is built and deployed only from the Grok box with the guarded site_banner scripts; every deploy must ship `_redirects` and `_headers` (see make_site_deploy.py and README_DEPLOY.md there). That path is not in GitHub, so it is a handoff gap.
- The SL Books bookkeeping app at solvinglifewith.com/bookkeeper/ is served by Worker `solvinglife-bookkeeper-web`. Its master copy needs confirming (see blockers).

## 11. Accounts and access (names only, never put keys or passwords in files or chat)

- GitHub: account @stumbras, repo stumbras/ea-exam-app (public), private repo stumbras/sl-books-moving.
- Cloudflare: account "Linaskerbelis@gmail.com's Account". Workers ea-exam-app, solvinglife-sync, solvinglife-site, solvinglife-bookkeeper-web, solvinglife-seo, sl-board. KV solvinglife-sync-progress.
- Google Play Console: organization account of Solving Life LLC.
- Apple Developer Program: organization enrollment (submitted Dec 1, 2026).
- Google Cloud: the OAuth client used for Google sign-in in the apps.
- Wix: selling bundles (selling paused; everything free through Dec 31, 2026).
- Claude: claude.ai project "Solving Life LLC" (MASTER HANDOFF, WORK BOARD) and the Claude Team Hub artifact named in CLAUDE.md.

## 12. Access status (checked Dec 17, 2026, read-only)

| Service | What the assistants can do | What only Linas can do | Unknown |
|---|---|---|---|
| GitHub | The GitHub connector has admin on stumbras/ea-exam-app (read, PRs, merges). The Grok box has no gh login and no git push credentials | Push from his own Mac or Claude sessions; change repo visibility; manage collaborators | Whether his Mac has gh or git push signed in |
| Cloudflare | The Cloudflare connector is signed in as linaskerbelis@gmail.com and can read Workers, deployments and KV. Wrangler on the Grok box is not logged in | Dashboard settings, API tokens, store and billing | Which Cloudflare API tokens exist and where; whether his Mac has wrangler logged in |
| Workers Builds | Not readable through the connector (API returned 404) | Check build history in the Cloudflare dashboard | Build settings for ea-exam-app and solvinglife-bookkeeper-web |
| Google Play Console | Can read public Play pages and Gmail notices only | Uploads, listings, review replies | Reviewer sign-in setup; who holds the upload key besides Drive |
| Apple Developer | Can read Gmail notices only | Enrollment, $99 fee, Xcode signing | Current enrollment status |
| Google Cloud OAuth | No access checked | Client settings and authorized domains | Which project holds the sign-in client |
| Wix | Wix connector exists (not checked for this guide) | Store settings | Current bundle state |

Questions to ask Claude (his Claude Code setup):
1. Where do you build the Android and iOS store apps, and where is the Android upload keystore kept (folder name only)?
2. Is gh or git on the Mac signed in to push to stumbras/ea-exam-app? Is wrangler logged in on the Mac?
3. Which Cloudflare API tokens exist (names and permissions only), and who uses them to deploy solvinglife-sync and solvinglife-site?
4. Do restore.sh, build.py and ship.sh run on macOS as they are, or do their /home/claude paths need changing?
5. Which copy is the master of the bookkeeping app: sl-books-moving web/, bookkeeper_web/, or the Grok box folder?
6. Where are the company-site build and guarded deploy scripts besides the Grok box?
7. What is the status of the Apple Developer enrollment and of the Google Play reviewer sign-in?
8. Is the temporary home address (ADDR-TEMP) still meant to stay on solvinglifewith.com?

## 13. Standing copy rules

- No EA, CAA or representation claims before licensing.
- No guarantees, no pass-rate promises.
- Never "official IRS" or "IRS-approved".
- Never name the tax software vendor; the software is "Solving Life Tax".
- Write "Solving Life LLC" in full. Images as JPG. No ZIP files.
- The repo is PUBLIC: never commit secrets, keys, passwords, codes or personal numbers.
- Money, posting, terms and messages sent for Linas need his explicit yes.

## 14. Open items for Linas

- The repo is public. Decide whether to make it private (check that Workers Builds still works afterwards).
- Box-only code: the company-site build and guarded deploy scripts, and the local bookkeeping copy, live only on the Grok box.
- Apple Developer organization enrollment: not confirmed.
- Google Play reviewer sign-in was an open problem.
- Temporary home address: the ADDR-TEMP markers are gone, but the street address still appears in the solvinglifewith.com home page structured data.
- Old open pull requests #1, #4 and #10 need a decision.
- Paywall returns by itself on Jan 1, 2027. Check it in the first days of January.
