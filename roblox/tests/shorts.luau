-- tests/shorts.luau
local Shorts = require("../src/shared/Shorts")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

check(#Shorts.all() == 6, "six shorts")
local venus = Shorts.get("venus")
check(venus ~= nil and #venus.facts == 3, "three facts")
check(Shorts.grade("venus", "A day") == true, "venus answer")
check(Shorts.grade("venus", "A year") == false, "wrong")
check(Shorts.grade("missing", "A day") == nil, "unknown")

print("shorts tests passed")
