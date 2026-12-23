-- tests/vip.luau
local Vip = require("../src/shared/Vip")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

check(Vip.has(42, { 7, 42 }) == true, "listed id is vip")
check(Vip.has(5, { 7, 42 }) == false, "other players are not vip")
check(Vip.has(42, {}) == false, "empty list")
check(Vip.dailyTickets(10, 10) == 0, "already gifted today")
check(Vip.dailyTickets(9, 10) == 50, "new day gifts 50")
check(#Vip.names == 2, "two named accounts")

print("vip tests passed")
