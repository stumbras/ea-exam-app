-- tests/radio.luau
local Radio = require("../src/shared/Radio")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

check(Radio.count() == 6, "six stations (build 120: Techno Drive)")
check(Radio.get(1).name == "Upbeat Pop", "first is upbeat")
check(Radio.wrap(6) == 6, "last stays")
check(Radio.wrap(7) == 1, "wraps forward")
check(Radio.wrap(0) == 6, "wraps back")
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

check(Radio.breakCount() >= 30, "at least thirty radio breaks")
local kinds = {}
for i = 1, Radio.breakCount() do
	local b = Radio.breakLine(i)
	kinds[string.match(b, "^(%u+):") or "?"] = true
	check(#b <= 140, "break fits the radio bar: " .. b)
end
check(kinds.AD and kinds.FACT and kinds.JOKE, "ads, facts and jokes all present")
check(Radio.line(1, 1) == Radio.get(1).lines[1], "odd turns are the DJ")
check(Radio.line(1, 2) == Radio.breakLine(1 + 7), "even turns are a break")
check(Radio.line(1, 3) == Radio.get(1).lines[2], "DJ lines keep cycling")
check(Radio.breakLine(Radio.breakCount() + 1) == Radio.breakLine(1), "breaks wrap")

print("radio tests passed")
