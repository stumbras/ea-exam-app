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
local first = Shorts.page("venus", 1)
check(first ~= nil and first.kind == "fact" and first.step == 1, "first fact")
check(first.action == "short:venus:2", "next fact")
check(first.button == "Next fact", "next button")
local last = Shorts.page("venus", 3)
check(last.button == "Quick check" and last.action == "shortq:venus", "check after last fact")
check(Shorts.page("venus", 4).kind == "check", "past the end is the check")
check(Shorts.page("nope", 1) == nil, "unknown page")

print("shorts tests passed")
