# Becoming Genius (Roblox) - city world handoff, Dec 20 2026

Written by the "Solving Life LLC" all-business chat for the Roblox chat ("Kids learning app for Roblox"). Read this, then `HISTORY.md` (last 60 bullets) for detail.

## Where it stands
- Live game: place 125028195410450, universe 10789623423, owner TKstumbras. Build number is in `roblox/src/shared/Build.luau` (77 at handoff; shown as v77 bottom right in game).
- Every push to `main` that passes Roblox CI publishes to the live game (`.github/workflows/roblox-ci.yml`). A rokit 403 in CI is a GitHub rate limit: rerun the failed job.
- Owner's direction (Linas): one big drivable open city (the app's city game `src/kids_city.js` and the LEGO open-city game are the models), each game and lesson is a place you go, guided but free, nothing cramped, every mission teaches something, kid-safe (robots and drones only, no blood), no brand names, no Robux or purchases, no links off Roblox.

## What exists (server scripts in roblox/src/server)
- Streets: `ZoneBuilder.luau` routes + `Polish.path` (16 wide asphalt), `Streets.server.luau` (junctions, crossings, lights, signs; poles knock down).
- Cars: `CityCars.server.luau` (car park at -36,-36; Drive prompt; crash physics; counts driver crashes).
- Buildings you enter: `Building.luau` (enter option) + `GeniusTown.server.luau`: Hospital (-100,-92), Cyber Lab (-68,-92), Business Tower (70,-92) and Courthouse (122,-92) on Ocean Drive; Science Lab (-82,-38) on South Street. Career game pad on each floor.
- Missions: `CityMissions.server.luau`: Pizza Rush, Taxi Driver (clue), Bank Run (crashes lose money), Police Chase (Cake Bandit, needs a car), Genius Raceway (timed ring-road lap, needs a car). Rings sit at the kerb.
- `CityGems.server.luau`: 74+ gems on the streets, 10 = 1 ticket; Super Builds (fountain 20, clock tower 40, giant brain 60 gems) on North Street.
- `Disguises.server.luau`: career uniforms with abilities (doctor, cyber, scientist, boss, police, lawyer).
- `LaserTag.server.luau`: arena behind the Bank; tap the drone with the right answer.
- `Guidance.server.luau`: Today's Plan, 12 stops, gold arrow, quiet during a job.
- `Main.server.luau` saves tickets, level, gems, gems spent, plan stop.
- Client: `HowToPlay.client.luau` Help button and How To Play page (opens on join).

## Proven by playing in Studio
Pizza Rush delivery and payout; Bank Run delivery (no crash); laser tag tags and payout; gem collecting; police uniform; Today's Plan step; Super Build "not enough gems" message; taxi start; walking into the Science Lab and its game button; crash physics; How To Play page.

## NOT proven yet (test on a phone or in Studio)
Police Chase; Genius Raceway; a finished taxi ride and its hint; a completed Super Build; money lost on a crash in Bank Run; Courthouse visit; saved gems and plan after leave and rejoin; DJ voices audible; two-player Brain Battle.

## Still on Linas's list
Rocket launch site / space city; Volt Factory; computer lab; more missions from the app (Cookie Caper, Balloon Grab); ramps; town centre (school, shops); Brain Battle stadium; Reward Theater building.

## How to work (what this chat did each round)
1. `git pull --rebase`, edit, bump `Build.number`, run `for t in tests/*.luau; do lune run "$t"; done` and `lune run tools/sim/run.luau world.json` (must say 0 failed; `tools/sim/render.py` draws the map).
2. One bullet at the end of `HISTORY.md`, commit, push, wait for the CI run and read `try N: HTTP 200` and `versionNumber`.
3. Play it in Studio on the Mac (open the Becoming Genius tile, Play). Report what was seen and what was not.
4. Check every new position against the simulator map so nothing lands on a road, pad or building.
