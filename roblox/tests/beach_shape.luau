local S = require("../src/shared/BeachShape")
for name, b in { miami = S.MIAMI, cali = S.CALIFORNIA } do
	local deg = S.steepest(b)
	assert(deg < 13, name .. " too steep: " .. deg)
	assert(S.fillTop(b, 0) == S.TOP and S.fillTop(b, b.berm) == S.TOP, name .. " berm flat")
	assert(math.abs(S.fillTop(b, b.wet) - S.SEA) < 0.01, name .. " meets the sea")
	local last = math.huge
	for d = 0, b.depth do
		local h = S.fillTop(b, d)
		assert(h <= last + 1e-6, name .. " never goes up")
		last = h
	end
	local p = S.ground(b, 10, 20)
	local d, s = S.local_(b, p)
	assert(math.abs(d - 10) < 1e-6 and math.abs(s - 20) < 1e-6, name .. " local coords")
	print(name, string.format("steepest %.1f deg", deg))
end
print("beach shape ok")
