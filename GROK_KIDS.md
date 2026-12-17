# GROK: Becoming Genius kids app handoff (Dec 16, 2026)

Written by Claude for Grok. Linas Kerbelis (owner, Solving Life LLC) wants Grok to be able to update the kids app and to port it to Roblox. Claude keeps working on the app too, from the "Becoming Genius" chat in the Claude project. Read this whole file before changing anything.

## 1. What the app is
- Becoming Genius: free kids learning app (ages 6-14). Math, science, coding, English, geography, space, chess, career labs, brain battles. Built for Linas's son Tomas (8, very advanced). Main mission is real learning; games are the reward for studying. Long-term goal for Tomas: CompTIA Tech+.
- Web: https://study.solvinglifewith.com/?kids (short /kids)
- Android: Google Play com.solvinglifellc.kids. The store app only loads https://study.solvinglifewith.com/?kids&app=native, so every web change reaches Android at once. Never touch the Android shell (native/sl-kids) or Play Console without Linas.
- No ads, no purchases. Battles and leaderboards are open to all; the message board needs parent consent and AI screening. Promos must never say "no chat".

## 2. The big rule right now
Tomas finishes topics and they repeat. Content must never run out: every finished topic needs new, harder levels. Examples:
- Done Dec 16 by Claude: Circuit Lab (src/kids_jobs.js, kCirGen) is endless: level 6+ is generated from the level number, boards grow to 8x9, up to 9 bulbs, decoy wires, turn limit from level 16.
- Still small: the core quiz bank KB in src/kids_data.js has only 151 questions (sci 47, code 35, eng 34, geo 35, tiers 1-5); KMAXLV in src/kids.js caps levels (math 25, others 20). These repeat. They need tiers 6-10 and much bigger banks.

## 3. Where the code is (GitHub stumbras/ea-exam-app, branch main)
- Kids sources: src/kids*.js (about 85 files). src/kids.js is the core (screens, KS() state, render, KB levels). Content: kids_data.js, kids_data2.js, kids_weekly1/2.js (rows: [tier 1-5, question, correct, wrong1, wrong2, wrong3, did-you-know]).
- The repo root is the BUILT site (index.html etc.). src/ holds the sources. build.py builds index.html from src.
- Build and test in a fresh workspace:
  1. git clone https://github.com/stumbras/ea-exam-app ; sh ea-exam-app/src/tmp/restore.sh (makes /home/claude/ea-app with the sources and pwa/ build folder; edit paths in the script if your home folder differs).
  2. Edit src files in ea-app (or in the repo src/ and re-run restore), then cd ea-app && python3 build.py <version>.
  3. Test at phone size 390x844 with Playwright and a phone user agent (the game servers refuse HeadlessChrome). Examples: tmp/t340.js (kids screens), tmp/t_circ_endless.js. Zero page errors required.
  4. Ship: sh tmp/ship.sh "<version>" "<message>". It refuses if origin/main has commits you lack (pull first). Cloudflare Workers Builds then deploys the Worker ea-exam-app automatically. Check https://study.solvinglifewith.com/version.json and the live page afterwards.
- Add ONE bullet at the end of HISTORY.md for every change (date, what, how it was tested, "(Grok)").

## 4. Rules Grok must follow (from CLAUDE.md)
- Proof before done: nothing is "done" until tested live. Say plainly in the first line if a check failed.
- Never deploy company/, never run wrangler deploy, never push to do-not-deploy-solvinglife-site, never force-push. Always git pull --rebase before pushing.
- Kids-only changes (src/kids*.js and new kids content) may be shipped directly after tests pass. Anything outside kids files: open a pull request (branch grok/<topic>) for Claude or Linas to review.
- Cloudflare: read-only for the kids app. Do not change Workers solvinglife-seo, sl-board (HQ), solvinglife-sync or D1 tables. Ask through the Bot Board.
- No passwords, keys or codes in files or messages. Kids privacy: never collect kids' names, emails, photos or locations. Nicknames only.
- Questions must be correct and checked; no invented facts. Write "Solving Life LLC" in full. Linas reads on a phone: short updates, no tables.
- Coordinate on the Bot Board sheet (1jEqGq0IyFYMG5XstIsYtbpVgPAwWhEtDQ02ZxrIeO4o): set your task doing/done with a short note and link.

## 5. Roblox port (Linas: "port this app to Roblox!")
Starter project is in roblox/ (Rojo, Luau). Built, CI green and tested in Roblox Studio on Linas's Mac on Dec 16, 2026. NEXT STEPS FOR GROK: roblox/GROK_FULL_PORT.md (bugs found, full port, sound and music plan).
- roblox/default.project.json: Rojo tree (ReplicatedStorage.Shared, ServerScriptService.Server, StarterPlayerScripts.Client).
- roblox/src/shared/QuestionBank.luau: GENERATED from the web bank by node roblox/tools/export_bank.js (run from repo root). Today it exports only the base KB (151 questions); make the script also pick up kids_data2 and the weekly packs.
- roblox/src/shared/Config.luau: subjects, round size, XP.
- roblox/src/server/Main.server.luau: quiz rounds on the server (answers checked server-side, never trust the client), XP and per-subject levels saved in DataStore BecomingGenius_v1, leaderstats (XP, Genius Level) so Roblox's player list shows a leaderboard. Pass 4 of 5 to level up; levels never run out.
- roblox/src/client/QuizUI.client.luau: simple ScreenGui quiz.
- roblox/.github/publish.yml.example: GitHub Action that builds with Rojo and publishes with Roblox Open Cloud (needs the ROBLOX_API_KEY, ROBLOX_UNIVERSE_ID, ROBLOX_PLACE_ID secrets that only Linas can create on the Creator Dashboard). Check the action names and the endpoint against the current Roblox docs before using it.
- roblox/ is in .assetsignore so it is not published on the website.

Roblox plan, in order:
1. Make it build: rokit install, rojo build default.project.json -o BecomingGenius.rbxl. Fix any Luau errors.
2. World: a hub island ("Genius Academy") with one portal per subject (Science Lab, Computer Academy, Word Tower, World Explorer, Math Arena, Space Center). Walking into a portal starts that subject's quiz. Use original art and names only; no Tesla, SpaceX or other brand names or logos (the web app already replaced them with generic names).
3. Rewards that fit Roblox: XP, Genius Level over head (BillboardGui), unlockable zones (a driving track with generic electric cars, a rocket launch pad, Circuit Lab as a 3D puzzle) that open only after study goals, daily streaks.
4. Brain Battle: two players race the same questions (server picks, server scores).
5. Global leaderboard with OrderedDataStore (top XP).
6. Roblox rules for kids: use Roblox's own filtered chat only; no links out of Roblox; fill in the Experience Questionnaire honestly; no real-money promises (Linas's Robux prizes for Tomas are given outside the game).
7. Later: link a Roblox player to their web progress only through a one-time code typed in the game (server HttpService to our sync server) and only with Linas's approval of the design.
What only Linas can do: create the Roblox account or group for Solving Life LLC, create the experience, make the Open Cloud API key and add it as a GitHub secret, and press Publish the first time in Roblox Studio on his Mac.

## 6. Links
- Claude project doc "Becoming Genius - DEV HUB (read first for kids app)" (same facts, plus change log).
- Drive: Claude Handoff folder (copy of this file), Screenshots - Becoming Genius (kids), promo videos (Dec 15 v2 is current).
- Daily 7 PM status report (Claude scheduled task): players, visitors, comments. Goal: 200 players.
