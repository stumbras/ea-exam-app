local P = require("../src/shared/PetBrain")
assert(P.knows("dog", "roll") and not P.knows("cat", "roll"), "only dogs roll over")
assert(P.knows("cat", "highfive") and not P.knows("dog", "highfive"), "cats high five")
assert(P.knows("dog", "fetch") and P.knows("cat", "fetch"), "both fetch")
assert(not P.knows("dog", "fly"), "unknown trick")
-- obeying
assert(P.obeyChance("dog", 100, 0) == 1 and P.obeyChance("cat", 100, 0) == 1, "mastered always works")
assert(P.obeyChance("dog", 0, 80) > P.obeyChance("cat", 0, 80), "dogs listen more at first")
assert(P.obeyChance("dog", 60, 80) > P.obeyChance("dog", 10, 80), "practice helps")
assert(P.obeyChance("dog", 50, 90) > P.obeyChance("dog", 50, 10), "happy pets listen more")
for _, kind in { "dog", "cat" } do
	for s = 0, 99, 9 do
		for h = 0, 100, 25 do
			local c = P.obeyChance(kind, s, h)
			assert(c >= 0.05 and c <= 0.97, "chance in range")
		end
	end
end
-- learning
assert(P.practice("dog", 0, true, true) > P.practice("dog", 0, true, false), "a quick treat teaches more")
assert(P.practice("dog", 0, false, false) > 0, "trying teaches a little")
assert(P.practice("cat", 0, true, true) < P.practice("dog", 0, true, true), "cats learn slower")
assert(P.practice("dog", 99, true, true) == 100, "skill tops out at 100")
-- how many good practices to master a trick (should feel reachable in one play session)
local n, s = 0, 0
while s < 100 do s = P.practice("dog", s, true, true); n += 1 end
assert(n >= 5 and n <= 8, "dog masters a trick in 5-8 rewarded tries, got " .. n)
n, s = 0, 0
while s < 100 do s = P.practice("cat", s, true, true); n += 1 end
assert(n >= 8 and n <= 12, "cat masters a trick in 8-12 rewarded tries, got " .. n)
-- happiness
assert(P.cheer(50, "treat") > 50 and P.cheer(95, "treat") == 100, "treats cheer, capped")
assert(P.drift(80, 10) == 65 and P.drift(40, 100) == 30 and P.drift(20, 5) == 20, "drifts down to 30")
assert(P.mood(90) == "super happy" and P.mood(20) == "lonely", "mood words")
-- following
local hx, hz = P.heelSpot(0, 0, 0, -1, 0, "dog")
assert(hz > 0, "heel is behind you")
local hx2, hz2 = P.heelSpot(0, 0, 0, -1, 16, "dog")
assert(hz2 > hz and hx2 == hx, "further back when running")
local x, z, sp = P.approach(0, 0, 10, 0, 20, 0.1)
assert(x > 0 and x <= 2 and z == 0 and sp > 0, "approach moves toward the goal")
x = P.approach(9.9, 0, 10, 0, 20, 1)
assert(x == 10, "no overshoot")
-- idle and agility
assert(P.idle("dog", 0, 0.1) == "stand" and P.idle("dog", 5, 0.1) == "sit" and P.idle("cat", 30, 0.1) == "nap", "idle")
assert(P.agilityTime("dog", 100) < P.agilityTime("dog", 0), "practice makes the course faster")
for kind, names in P.NAMES do
	assert(#names >= 6, "names for " .. kind)
end
print("pet brain ok")
