local RoadGraph = require("../src/shared/RoadGraph")
-- every street has a width, at least 9
for _, s in RoadGraph.STREETS do
	assert((s[5] or 0) >= 9, "street without a width")
end
-- the Ring Road west side is 22 wide: 10 off the centre is on it, 12 is not
assert(RoadGraph.onRoad(-131, 0, 0) == 11, "ring road half width")
assert(RoadGraph.onRoad(-129, 0, 0) == nil or RoadGraph.onRoad(-129, 0, 0) ~= 11, "off the ring road")
-- a sign pushed off the road lands on the verge, pad clear of the edge
local x, z = RoadGraph.toVerge(-135, 20, 2.5)
assert(x == -127.5 and z == 20, "pushed to the east verge: " .. x)
assert(RoadGraph.onRoad(x, z, 2) == nil, "verge spot is off every road")
assert(RoadGraph.widthOf(-141, -58, -141, 60) == 22 and RoadGraph.widthOf(1, 2, 3, 4) == RoadGraph.DEFAULT_WIDTH, "widthOf")
print("road widths ok")
