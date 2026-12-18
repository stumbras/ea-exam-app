-- tests/radio.luau
local Radio = require("../src/shared/Radio")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

check(Radio.count() == 3, "three stations")
check(Radio.wrap(1) == 1, "first stays")
check(Radio.wrap(3) == 3, "last stays")
check(Radio.wrap(4) == 1, "next wraps to first")
check(Radio.wrap(0) == 3, "prev wraps to last")

local sunny = Radio.get(1)
check(sunny.name == "Sunny" and sunny.dj == "DJ Nova", "sunny is Nova")
check(string.sub(sunny.uri, 1, 13) == "rbxassetid://", "catalog id")
check(Radio.get(4).name == "Sunny", "get wraps")
check(Radio.line(1, 1) ~= Radio.line(1, 2), "jokes change")
check(Radio.line(2, 6) == Radio.line(2, 1), "jokes wrap")
check(string.find(Radio.line(1, 1), "http", 1, true) == nil, "no outside link in a joke")

print("radio tests passed")
