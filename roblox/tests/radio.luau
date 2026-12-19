-- tests/radio.luau
local Radio = require("../src/shared/Radio")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

check(Radio.count() == 5, "five stations")
check(Radio.get(1).name == "Upbeat Pop", "first is upbeat")
check(Radio.wrap(5) == 5, "last stays")
check(Radio.wrap(6) == 1, "wraps forward")
check(Radio.wrap(0) == 5, "wraps back")
check(Radio.get(1).fallback ~= Radio.get(1).uri, "upbeat has a fallback")
check(Radio.line(1, 1) ~= Radio.line(1, 2), "dj lines change")
check(Radio.volume(1) == 0.15, "quiet step")
check(Radio.volume(2) == 0.3, "middle step")
check(Radio.volume(3) == 0.5, "loud step")
check(Radio.volume(4) == 0.15, "volume wraps")
local names = {}
for i = 1, Radio.count() do
	local station = Radio.get(i)
	check(names[station.name] == nil, "unique station name")
	names[station.name] = true
	check(string.sub(station.uri, 1, 13) == "rbxassetid://", "catalog track")
end

print("radio tests passed")
