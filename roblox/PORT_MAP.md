# PORT MAP: full Becoming Genius web app -> Roblox, supercharged (Dec 16, 2026)

Linas: "we have fully functional Becoming Genius, we just need to adapt it and make it work for Roblox, supercharge it, use all Roblox capabilities."
So this is a PORT, not a new game: reuse every bank, lesson, level rule and game idea from src/kids*.js. Rebuild the screens as a 3D multiplayer world. Read GROK_KIDS.md and GAME_FACTORY_PROMPT.md first.

## Rule 1: content is shared, never rewritten
- Export ALL content from the web sources to Luau modules with roblox/tools/ scripts, in CI: quiz banks (kids_data, kids_data2, weekly packs, kids_deep, kids_teen, kids_hist), math tracks and step lessons (kids_mathsteps, kids_math_more, kids_amc8), Genius Lessons and diagrams (kids_lessmore, kids_ldiag), Tech+ and computer topics (kids_techplus, kids_comp, kids_tech), career labs (kids_jobs, kids_body, kids_body2), map shapes (kids_maps).
- Same level rules as the web: tiers, adaptive levels, spaced review (kids_rotate), daily path from weakest skills (kids_path), endless harder levels (never repeat; see Circuit Lab kCirGen).

## Rule 2: one world, zones = the web hubs
Hub island "Genius Academy" (spawn). Each web area becomes a walkable zone or its own place (TeleportService), unlocked by study level like the web unlock rules:
- Quiz Show (kids.js) -> game-show stage with buzzers; 4-8 players answer together on big screens; host NPC.
- Daily Genius / Mission Path / Warm-up (kids_path, kids_warm, kids_goal) -> glowing daily path on the ground; 30-minute daily goal and streak shown on a BillboardGui and a wristband UI.
- Math tracks, AMC 8 (kids_mathsteps, kids_math_more, kids_amc8) -> "Math Arena": answer to power a racing kart or a hoverboard (speed = correct streak).
- Science / Geography / History / English -> Science Lab building, World Explorer globe room (walk on a giant world map built from kids_maps shapes; stand on the country), History museum halls, Word Tower climb (each correct answer adds a floor).
- Circuit Lab (kids_jobs) -> 3D workbench puzzle: rotate wire pieces on a table, bulbs really light (PointLight), same generator (kCirGen ported to Luau, endless levels).
- Genius Hospital / Body Lab (kids_body, kids_body2) -> walk-in hospital: rooms open with level; tap organs on a big 3D body model.
- Career Labs (kids_jobs: courtroom, cyber, business) -> buildings in a career street; same mini-jobs, played with others.
- Computer Academy, Desktop Lab, Hacker Terminal, Tech+ (kids_gui, kids_tech, kids_techplus, kids.js) -> computer lab with in-world screens (SurfaceGui) running the same terminal and desktop tasks.
- EV Drive / Brick Bay city (kids_drive*, kids_city*, kids_drift, kids_crash) -> real Roblox vehicles (VehicleSeat / constraints) in a brick city; generic electric cars only (no Tesla names or logos); drifting, traffic lights, crash debris with physics.
- Sky Pilot, Navigation, Air/Space/Cyber force (kids_fly*, kids_nav, kids_mil, kids_ac) -> flyable plane with the four forces, rings, landing scoring, ATC voice lines.
- Space Mission, Booster Landing, Orbit Lab (kids_mission, kids_land, kids_orbit) -> rocket pad: build, launch, land the booster; low-gravity Moon/Mars zones (Workspace.Gravity per place).
- Robot Chess + coach, Brain Game Battles (kids_chess2/3, kids_duel*) -> giant walk-on chess board and game tables; play the robot or another player.
- Brain Battle (kids_battle, kids_online, kids_btstats) -> battle arena: 2-8 players race the same questions; matchmaking via the in-world lobby; battle record and badges.
- Music Lab (kids_music) -> music room with playable instruments (Sound objects).
- Genius Shorts and Reward Theater (kids_shorts, kids_rewards) -> cinema building; only our own videos uploaded as Roblox video assets after moderation (check Roblox video upload rules).
- Mahjong (kids_mahjong) -> game table, 4 players. Poker stays OUT (no betting for kids).
- Message Board (kids_board) -> NOT ported. Roblox's own filtered chat replaces it.

## Rule 3: use what only Roblox has (supercharge)
- Real multiplayer: friends play and learn together in the same server; co-op quiz bosses (the whole server answers to beat a giant robot).
- Avatars and rewards: earnable cosmetic items in-game (hats, trails, car paint) for learning milestones, free, never sold for learning.
- Badges (BadgeService) for milestones that show on the player's profile; leaderboards (OrderedDataStore) per subject and weekly.
- Physics: vehicles, planes, rockets, crash debris, gravity changes per zone.
- Private servers for classrooms and families (Plus subscribers get them free).
- Cross-device: phone, tablet, PC, console; touch-first controls.
- Experience events and Roblox Ads Manager later for growth (Linas's yes first).
- Text-to-speech and AI features: only if Roblox offers them for all-ages games; check current docs and policies first.
- Localization (LocalizationService): English first, then Lithuanian and Spanish.

## Rule 4: kids safety and Roblox policy
All-ages game: Roblox filtered chat only, TextService for any typed text, no outside links, no personal data, no betting, no brands, cartoon-only danger. Fill the Experience Questionnaire honestly. Publish under group Solving Life LLC with the 1,000 Robux refundable fee (Linas's yes).

## Order of work
1. Content export for ALL banks and lessons + Luau quiz/level engine ported from kids.js rules (unit-tested offline). 
2. Hub island + Quiz Show stage + Math Arena + Brain Battle arena (multiplayer learning first).
3. Circuit Lab 3D, Science Lab, World Explorer globe, Word Tower.
4. Vehicles: EV city, then Sky Pilot, then rocket pad.
5. Chess and brain games, hospital, career street, computer lab.
6. Badges, cosmetics rewards, weekly leaderboards, private servers for classes.
Each step: build, lint, test, publish to DEV, Tomas plays it, then report to Linas.
