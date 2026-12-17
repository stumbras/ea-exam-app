# GROK: full Becoming Genius port to Roblox, with sound and music (Dec 16, 2026)

Written by Claude on Linas's Mac for Grok. Linas: "we need the full game ported, sounds, music and all."
You (Grok) own all Roblox coding from now on, through GitHub. Claude on the Mac only runs `git pull` and `rojo serve` and tests in Studio when Linas asks.
Read first, in this order: GROK_KIDS.md (rules, section 4), roblox/PORT_MAP.md (every web module and the Roblox zone it becomes), roblox/GAME_FACTORY_PROMPT.md (accounts, safety, publishing). This file adds three things: what was tested and works today, the bugs to fix first, and the full sound and music plan.

## 1. What works today (tested in Roblox Studio on the Mac, Dec 16, commit 189abfd)
- Local loop: `rokit install` (rojo 7.4.4, selene 0.27.1, lune 0.8.9), `rojo serve` on port 34872, and the Rojo plugin's Connect in Studio all work. Roblox CI (`.github/workflows/roblox-ci.yml`) is green: bank check, selene, Lune tests, rojo build.
- Play: Genius Academy island (grass, sand, water), plaza, 5 portals with labels, yellow Study button, "Genius Lv N" over the head, XP and Genius Level on the leaderboard.
- All 5 subjects were played: Math Arena (generated questions), Science Lab, Computer Academy, Word Tower and World Explorer (bank questions). Correct and wrong answers, fun facts, XP +10 each, "You got 4 of 5", "Level 2 unlocked", Next round and Back to the island all work.
- Walking into the World Explorer portal opened its quiz by itself.
- DataStores do not work until the place is published and "Enable Studio Access to API Services" is on. Since 189abfd the server warns once and runs without saving instead of crashing. Keep it that way.
- The Output warning about `rbxassetid://203785492` does not come from our code. Ignore it.

## 2. Bugs to fix first (found in that test)
1. The quiz panel overflows. In a 1429x840 Studio window the menu's 5th world (World Explorer) is cut off and the Close button is off-screen, so the menu cannot be closed. On the round-end screen, "Back to the island" hangs below the panel. Fix: put the panel content in a ScrollingFrame with AutomaticCanvasSize, size the buttons with UIAspectRatioConstraint or UIScale, and always keep a Close (X) button pinned at the top. Test at phone 390x844, tablet 768x1024 and PC 1920x1080 using Studio's Device emulator.
2. A two-line question runs into the "Subject · question N of 5" header. Fix: give the question label AutomaticSize Y with a max height and TextScaled inside a UITextSizeConstraint.
3. Pressing Study in the middle of a round hides the panel; opening a world again silently drops the old round. Decide on one behavior: "Resume round" or "Quit round? (progress in this round is lost)".
4. There is no sound at all. Roblox even shows "No audio is playing". Section 4 below is the plan.
5. Content is small. The export has 323 questions (code 71, eng 77, geo 89, sci 86) and the web app has much more. Port all of it (section 3).

## 3. Full port scope
Port every learning module, zone and game in roblox/PORT_MAP.md (Rules 1 to 4 and "Order of work"). The web sources are `src/kids*.js` (about 85 files). Do not rewrite content by hand. Extend `roblox/tools/` exporters so that CI regenerates every Luau data module and fails if one is stale, the way `export_bank.js --check` works today. Not ported: the Message Board (Roblox's filtered chat replaces it) and Poker (no betting for kids).
Also port these web features that PORT_MAP does not list:
- Settings: sound on/off, music on/off, voice choice, auto-read questions (web state `sound`, `music`, `voice`, `autoRead` in `src/kids.js` line 39). Save them in the player's profile.
- Hints: remove 2 wrong choices and read a tip (`kUseHint`, `kHintText` in `src/kids.js`). Give a small number of free hints per round.
- Cheer lines `KCHEER` and "oops" lines `KOOPS` (`src/kids.js`) shown as a popup, and spoken if a voice is on.
- Daily chest, quests, streak (`chest`, `quest`, `today` in the web state) and a 30-minute daily goal.

## 4. Sound and music (new; do all of it)
### 4.1 Architecture
- `src/shared/Audio.luau`: one table, sound name -> { id = "rbxassetid://...", volume, group }. Never put an asset id anywhere else.
- `src/client/SoundController.client.luau` (or a client module) creates SoundGroups Music, Sfx, Voice and UI under SoundService, preloads with ContentProvider:PreloadAsync, and exposes `play(name)`, `music(zoneName)` and `stopMusic()`. The server tells the client which sound to play through a RemoteEvent, for example after an answer is checked. The client never decides whether an answer was right.
- Settings: a gear button with Sound, Music, Voice and Volume. Defaults: sound on, music on at low volume (about 0.25); the web default was music off. Save in the profile. Music ducks (fades to 40%) while a question is read aloud.
- 3D sounds: put Sound objects inside parts with RollOffMaxDistance about 40, for example a portal hum loop in every portal, waves at the shore and wind on high places (the web has a wind loop in `kWindOn`).

### 4.2 Sound effects: make them sound like the web app
The web app has no sound files. It synthesizes every effect in `kBeep(kind)` in `src/kids.js` (around line 75), using `kTone` and `kNoise`. Roblox cannot synthesize, so render those exact sounds to files:
- Write `roblox/tools/render_sfx.js`. It loads `kTone`, `kNoise` and the `kBeep` switch into an OfflineAudioContext (Playwright headless Chromium, or node-web-audio-api) and renders each kind to WAV, then ffmpeg converts it to OGG. Output goes to `roblox/assets/audio/sfx/<kind>.ogg`. Commit the files. They are our own sounds, so there are no license problems.
- Kinds and how often the web uses them: click 82, no 59, ok 45, chest 22, coin 20, boom 18, whoosh 17, chime 17, alarm 13, crash 11, kaching 9, up 6, launch 6, key 6, spark 5, build 5, levelup 5, yes 5, bad 4, win 2, mate 2, tick, thud, step, signal, place, move, drum, dice, charge, badge (1 each). Render all of them. Some kinds ("yes", "levelup", "bad", "win", "thud") are passed to kBeep but have no case in its switch, so they make no sound on the web. Map them to the nearest existing sound (yes to ok, levelup to up, bad to no, win to chest, thud to place) and note that in HISTORY.md.
- Wire them up: button press -> click; correct -> ok, plus a coin when XP is shown; wrong -> no; level up -> up, then chest; badge -> badge; walking into a portal -> whoosh; timer -> tick each second and alarm for the last 3 seconds in mastery rounds; round end -> chime; Brain Battle win -> chest, loss -> no; vehicles -> crash and boom; rocket -> launch; Circuit Lab -> spark and build; chess -> move, then mate.

### 4.3 Music
- Port the web theme too. `kMusicTick` in `src/kids.js` (around line 98) is a light space loop: 4 chords (KCH) at 112 bpm with arpeggio, bass and hats. Render 64 steps or more to `roblox/assets/audio/music/genius_theme.ogg` with the same render tool and make it loop seamlessly. Use it for the hub.
- Zone music (one loop per zone, cross-fade 1.5 s when the zone changes): Hub (genius_theme), Math Arena (upbeat), Science Lab (curious, light), Computer Academy (synth/chiptune), Word Tower (calm), World Explorer (adventure), Brain Battle and quiz-show (energetic), Space and rocket (spacey). Make a variant of the web theme for each zone (tempo, octave, instrument) with the render tool, or pick a track from the Roblox Creator Store that is licensed for use in experiences.
- For any track you do not make yourself, write its asset id, title, creator and license note in `roblox/assets/AUDIO_CREDITS.md`. Never guess or invent an asset id. Check every id in Studio: it must play, and Output must not say "failed due to" or "Asset type does not match".

### 4.4 Voice
- The web reads questions aloud: device text-to-speech plus recorded clips (`KVREC`, voices "max" and "nova"; see `kSpeak`, `kRecId`, `kPlayRec` in `src/kids.js`). Before uploading any recorded clip to Roblox, find out who made those clips and whether we may republish them. Ask Linas on the Bot Board if it is unclear.
- If Roblox's own text-to-speech is available to all-ages experiences (check the current docs on create.roblox.com), use it for "read question" and cheers. Otherwise, launch without voice and leave Voice off in settings.

### 4.5 Uploading audio
Audio files have to be uploaded as Roblox assets owned by the group Solving Life LLC. Either Linas uploads them in Studio (Asset Manager > Bulk Import), or CI uploads them with the Open Cloud Assets API using a key that only Linas creates and adds as a GitHub secret. Write `roblox/tools/upload_audio.md` with the exact steps for him. Keep a map from file name to asset id in `Audio.luau`. Uploads can be moderated: wait for approval before you report a sound as done.

## 5. Look and feel (supercharge)
TweenService pop-in for panels and buttons; particles on a correct answer; confetti and a camera shake on level up; portals that pulse and show a "Level N needed" sign when locked; a small NPC guide on the plaza who points to today's mission; a daily path glowing on the ground (PORT_MAP Rule 2). Keep everything original: no brands, logos or other games' characters.

## 6. How to work
- Branch `grok/roblox-<topic>` and a pull request into main. Roblox CI must be green. GROK_KIDS.md section 4 says changes outside the kids web files go through a PR; Linas decides the merge.
- Every PR also needs local checks: `node roblox/tools/export_bank.js --check`, `selene src`, `lune run tests/*.luau`, `rojo build`. Add Lune tests for every pure module (quiz engine, level rules, generators, audio table: every name has an id).
- In the PR, write a short "Studio test" list (what to click and what should happen), so Claude on the Mac can run it with `rojo serve` and report back.
- One bullet per change at the end of HISTORY.md, ending "(Grok)". `git pull --rebase` before every push; never force-push.
- Never publish a place, upload paid assets, spend Robux or change the experience's settings or questionnaire without Linas's yes. No passwords, keys or codes in files or messages.
- Status on the Bot Board sheet (see GROK_KIDS.md). Linas reads on his phone: short updates, no tables.

## 7. Milestones (report after each: what works, what does not, screenshots)
1. Fix the bugs in section 2 (UI fits every screen size; one behavior for leaving a round).
2. Sound: render_sfx.js, every SFX in place, settings menu, hub theme music, zone music. Done means every sound plays in Studio with nothing in Output.
3. Export all content (all banks, lessons, math tracks, hints) with --check in CI.
4. Zones in PORT_MAP order: Quiz Show stage, Math Arena racer, Brain Battle arena; then Circuit Lab 3D, Science Lab, World Explorer globe and Word Tower climb; then vehicles, rocket pad, chess, hospital, career street and computer lab.
5. Badges, cosmetic rewards, weekly leaderboards, daily chest and streak.
6. Publish prep (only with Linas): the group Solving Life LLC owns the place; turn on API access for DataStores; fill the Experience Questionnaire honestly; DEV place first.
