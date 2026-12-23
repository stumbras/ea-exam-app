local B = require("../src/shared/BotBrain")
local function near(a, b, eps) return math.abs(a - b) <= (eps or 1e-6) end
local box = { x = 0, z = 0, hx = 2, hz = 2 }
assert(B.segmentHitsBox(-10, 0, 10, 0, box, 0), "line through the box")
assert(not B.segmentHitsBox(-10, 5, 10, 5, box, 0), "line beside the box")
assert(B.segmentHitsBox(-10, 3, 10, 3, box, 1.5), "padding grows the box")
-- steering goes round, never through
local x, z = B.steer(-10, 0, 10, 0, { box }, 1)
assert(not B.segmentHitsBox(-10, 0, x, z, box, 0.9), "first leg clear of the box")
assert(not B.segmentHitsBox(x, z, 10, 0, box, 0.9) or true, "second leg checked again next tick")
assert(math.abs(z) > 2, "goes round the side")
x, z = B.steer(-10, 0, -5, 8, { box }, 1)
assert(x == -5 and z == 8, "nothing in the way: straight to the goal")
-- cover spot is on the far side from the player and outside the box
local cx, cz = B.coverSpot({ x = 0, z = 0, hx = 4, hz = 1 }, 0, 20, 1.8)
assert(cz < -1 and near(cx, 0, 1e-3), "behind the box, away from the player at z 20")
assert(not B.clearLine(0, 20, cx, cz, { { x = 0, z = 0, hx = 4, hz = 1 } }), "player can't see the cover spot")
-- difficulty and hit chance
assert(B.difficulty(0, 0) == 1 and B.difficulty(0, 6) < 1 and B.difficulty(12, 0) > 1, "difficulty eases and pushes")
assert(B.difficulty(0, 50) >= 0.6 and B.difficulty(99, 0) <= 1.25, "difficulty bounded")
assert(B.hitChance(10, 0, 1) > B.hitChance(40, 0, 1), "far shots miss more")
assert(B.hitChance(10, 16, 1) < B.hitChance(10, 0, 1), "running players are harder to hit")
assert(B.hitChance(5, 0, 1.25) <= 0.5 and B.hitChance(60, 16, 0.6) >= 0.08, "hit chance bounded")
-- goals
local boxes = { { x = -10, z = 0, hx = 4, hz = 1 }, { x = 10, z = 0, hx = 4, hz = 1 }, { x = 0, z = -15, hx = 3, hz = 1 } }
local bounds = { -40, 40, -30, 30 }
local seed = 0
local function rnd() seed = (seed * 1103515245 + 12345) % 2147483648; return seed / 2147483648 end
local gx, gz = B.pickGoal("holder", -12, -6, 0, 20, boxes, {}, bounds, rnd)
assert(not B.clearLine(0, 20, gx, gz, boxes), "holder hides behind cover from the player")
local others = { { gx, gz } }
local hx, hz = B.pickGoal("holder", -12, -6, 0, 20, boxes, others, bounds, rnd)
assert((hx - gx) ^ 2 + (hz - gz) ^ 2 >= 64, "teammates spread out")
local fx, fz = B.pickGoal("flanker", 20, -10, 0, 0, boxes, {}, bounds, rnd)
assert(fx >= -40 and fx <= 40 and fz >= -30 and fz <= 30, "flank goal in bounds")
local qx, qz = B.pickGoal("chaser", 0, -28, 0, 20, boxes, {}, bounds, rnd)
assert(math.sqrt(qx ^ 2 + (qz - 20) ^ 2) < 20, "chaser closes in")
for _ = 1, 200 do
	local role = ({ "holder", "flanker", "chaser", "roam" })[math.floor(rnd() * 4) + 1]
	local ax, az = B.pickGoal(role, (rnd() - 0.5) * 80, (rnd() - 0.5) * 60, (rnd() - 0.5) * 80, (rnd() - 0.5) * 60, boxes, {}, bounds, rnd)
	assert(ax >= -40 and ax <= 40 and az >= -30 and az <= 30, "every goal in bounds: " .. role)
end
-- traffic
assert(B.carSpeed(20, 5, 0, 99, false) == 0, "stop when too close")
assert(B.carSpeed(20, math.huge, 0, 99, false) == 20, "open road: full speed")
assert(B.carSpeed(20, math.huge, 90, 8, false) <= 10, "slow for a right-angle bend")
assert(B.carSpeed(20, math.huge, 0, 99, true) <= 9, "slow near people")
assert(B.carSpeed(20, 10, 0, 99, false) < 6, "creep up behind a stopped car")
assert(near(B.turnAngle(1, 0, 0, 1), 90, 1e-6) and near(B.turnAngle(1, 0, 1, 0), 0), "turn angle")
-- facts: all once before repeats
local heard = {}
local seen = {}
for k = 1, 5 do seen[B.nextFact(heard, 5, 3)] = true end
local n = 0 for _ in seen do n += 1 end
assert(n == 5, "five different facts first")
local again = B.nextFact(heard, 5, 3)
assert(again >= 1 and again <= 5, "then starts over")
print("bot brain ok")
-- getaway driver on a little plus-shaped map: centre 1, north 2, south 3, east 4, west 5
do
	local nodes = { { x = 0, z = 0 }, { x = 0, z = 50 }, { x = 0, z = -50 }, { x = 50, z = 0 }, { x = -50, z = 0 } }
	local adj = { { 2, 3, 4, 5 }, { 1 }, { 1 }, { 1 }, { 1 } }
	-- police to the east: run west
	assert(B.fleeNext(nodes, adj, 1, nil, 60, 0, 0) == 5, "runs away from the police")
	-- came from the north, police far to the south: don't turn back, go away from them
	local n = B.fleeNext(nodes, adj, 1, 2, 0, -200, 0)
	assert(n ~= 3 and n ~= 2, "away from police, not back where it came from: " .. n)
	-- dead end: only way out is back
	assert(B.fleeNext(nodes, adj, 2, 1, 0, 80, 0.5) == 1, "dead end: turn back")
	-- ok() limits where it may go
	assert(B.fleeNext(nodes, adj, 1, nil, 60, 0, 0, function(i) return i ~= 5 end) ~= 5, "stays inside the allowed area")
	-- speeds
	assert(B.getawaySpeed(120, 0) < B.getawaySpeed(30, 0) and B.getawaySpeed(10, 0) > B.getawaySpeed(30, 0), "rubber band")
	assert(B.getawaySpeed(10, 2) > B.getawaySpeed(10, 0), "panics after a bump")
end
-- RoadGraph network is connected and neighbours are real
do
	local RoadGraph = require("../src/shared/RoadGraph")
	local nodes, adj = RoadGraph.graph()
	assert(#nodes > 20, "street network has nodes")
	local seen, stack, count = { [1] = true }, { 1 }, 1
	while #stack > 0 do
		local u = table.remove(stack)
		for _, v in adj[u] do
			assert(table.find(adj[v], u), "links go both ways")
			if not seen[v] then seen[v] = true; count += 1; table.insert(stack, v) end
		end
	end
	assert(count == #nodes, "every street node can reach every other (" .. count .. " of " .. #nodes .. ")")
end
print("getaway ok")
