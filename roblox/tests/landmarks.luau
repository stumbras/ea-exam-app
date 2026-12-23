local L = require("../src/shared/Landmarks")
local seen = {}
local per = {}
for _, l in L.LIST do
	assert(not seen[l.id], "duplicate id " .. l.id)
	seen[l.id] = true
	local r = L.REGIONS[l.region]
	assert(r, "unknown region " .. l.region)
	local b = r.box
	assert(l.x > b[1] and l.x < b[2] and l.z > b[3] and l.z < b[4], l.id .. " is outside " .. l.region)
	assert(#l.fact > 40 and #l.fact < 260, l.id .. " fact length " .. #l.fact)
	assert(#l.title > 3, l.id .. " title")
	per[l.region] = (per[l.region] or 0) + 1
end
for region in L.REGIONS do
	assert(per[region] == 8, region .. " has " .. tostring(per[region]) .. " landmarks, want 8")
	assert(#L.inRegion(region) == 8, "inRegion " .. region)
end
print("landmarks ok")
