-- tests/road_graph.luau: the GPS route follows the streets (build 79)
local RoadGraph = require("../src/shared/RoadGraph")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

local function onStreet(p)
	local _, _, d = RoadGraph.snap(p)
	return d < 2
end

-- Car park to the Bank: far apart, must go by road, every middle point on a street.
local car, bank = { x = -36, z = -36 }, { x = 82, z = 78.5 }
local r = RoadGraph.route(car, bank)
check(#r >= 4, "bank route has turns: " .. #r)
check(r[1] == car and r[#r] == bank, "ends")
for k = 2, #r - 1 do
	check(onStreet(r[k]), "middle point on a street " .. k)
end
-- Every leg runs straight along a street (only x or only z changes), except first and last.
for k = 3, #r - 1 do
	local a, b = r[k - 1], r[k]
	check(math.abs(a.x - b.x) < 0.01 or math.abs(a.z - b.z) < 0.01, "leg " .. k .. " is straight")
end
local len = RoadGraph.length(r)
check(len < 500, "bank route short enough: " .. len)

-- Every mission place in town can be reached from every other one, by a route that ends there.
local places = {
	{ x = -61, z = -49.5 }, { x = 56, z = 80.5 }, { x = 82, z = 78.5 }, { x = -104, z = -52 }, { x = 108, z = -50 },
	{ x = -28, z = -49.5 }, { x = -100, z = -109 }, { x = 122, z = -109 }, { x = -85, z = 92 }, { x = -141, z = 0 },
	{ x = 0, z = -116 }, { x = 104, z = 0 }, { x = -36, z = 26 },
	{ x = 0, z = -600 }, { x = -85, z = 600 }, { x = -600, z = 60 }, { x = 150, z = -540 }, { x = -535, z = 456 }, { x = -650, z = 700 },
}
for _, a in places do
	for _, b in places do
		local p = RoadGraph.route(a, b)
		check(#p >= 2 and p[#p] == b, "reaches")
		check(RoadGraph.length(p) < 2200, "not a crazy detour")
	end
end

-- Close by: just a straight line.
check(#RoadGraph.route({ x = 0, z = 0 }, { x = 10, z = 10 }) == 2, "near is direct")

-- Build 84: Florida from the plaza goes over the sea bridge (x = 0 all the way south).
local fl = RoadGraph.route({ x = 0, z = -116 }, { x = 0, z = -600 })
check(#fl == 2 or (fl[2].x == 0), "Florida route uses the bridge")
print("road_graph tests passed")
