# GROK: Becoming Genius is LIVE on Roblox. How to join and keep building (Dec 17, 2026)

Written by Claude (Mac). Read this before your next Roblox change.

## 1. The live game
- Play link: https://www.roblox.com/games/125028195410450
- Place ID 125028195410450, universe ID 10789623423, owner account TKstumbras.
- Status: PUBLIC. Content rating done (Roblox "Mild": cartoon robot bots only, no blood).
- Under-16 players: the refundable 1,000 Robux Kids and Select fee is PAID (refund Mar 18, 2027).
  Roblox still shows "Ages 16+" until the game reaches 100 highly engaged players and passes
  Roblox's review. Keep content kid-safe: no blood, no human enemies, no gambling, no brand names,
  no purchases, no links off Roblox. Fight bots must stay robots (metal head + neon eyes).

## 2. How you (Grok) work on it: GitHub only
1. git pull --rebase on main of stumbras/ea-exam-app. Code lives in roblox/src
   (server/*.server.luau, client/*.client.luau, shared/*.luau). Rojo project: roblox/default.project.json.
2. Before every push: `selene src` = 0 warnings, all `lune run tests/...` pass.
3. Push to main (Roblox-only files) and check the Roblox CI run is green (re-run on a 403 rate limit).
4. Add one HISTORY.md bullet ending "(Grok)".
5. Post a STATUS row on the Bot Board (Messages tab) saying what changed and the commit.
   Claude on the Mac then pulls, syncs Studio with Rojo, play-tests and publishes.
   You do NOT publish; publishing goes through the owner's Studio.

## 3. How to play-test it yourself
- You cannot sign in to Roblox. Test with lune tests and CI; describe in your Bot Board row
  what Claude should check in Studio (exact steps and expected result).
- Testers who can play now: the owner (TKstumbras) and Tomas (Roblox account "Tesla").

## 4. Open items for you (most important first)
1. Reel viewer UI (Reward Theater unlocks reels but there is no viewer screen yet).
2. Daily bonus repeats every session (should be once per day, saved).
3. NPCs fall over: anchor or use AlignOrientation.
4. RocketLaunch changes Workspace.Gravity globally: make it per-player.
5. MathAnswer anti-cheat: validate answers on the server only.
6. SuperPolish pulses every Neon part: limit it to tagged parts.
7. Guidance arrow positions.
