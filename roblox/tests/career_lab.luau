-- tests/career_lab.luau
local CareerLab = require("../src/shared/CareerLab")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

check(#CareerLab.all() == 6, "six jobs")
check(CareerLab.grade("doctor", "Let them rest and tell a grown-up") == true, "right")
check(CareerLab.grade("doctor", "Ignore it") == false, "wrong")
check(CareerLab.grade("nope", "x") == nil, "unknown job")
check(string.find(CareerLab.get("cyber").prompt, "http", 1, true) == nil, "no link")

print("career_lab tests passed")
