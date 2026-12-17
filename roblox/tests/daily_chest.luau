-- tests/daily_chest.luau
local DailyChest = require("../src/shared/DailyChest")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

local c = DailyChest.open(3, false)
check(c and c.coins == 25 and c.tickets == 1, "chest reward")
check(DailyChest.open(3, true) == nil, "already opened")

print("daily_chest tests passed")
