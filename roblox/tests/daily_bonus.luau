-- tests/daily_bonus.luau
local DailyBonus = require("../src/shared/DailyBonus")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

check(DailyBonus.day(0) == 0, "epoch is day 0")
check(DailyBonus.day(86399) == 0, "end of first UTC day")
check(DailyBonus.day(86400) == 1, "next UTC day")

local s, b = DailyBonus.claim(0, 100, 0)
check(s == 1 and b == 7, "first ever bonus")
check(DailyBonus.claim(100, 100, 1) == nil, "second session same day gets nothing")
check(DailyBonus.claim(101, 100, 1) == nil, "clock going back gets nothing")
s, b = DailyBonus.claim(100, 101, 1)
check(s == 2 and b == 9, "next day continues streak")
s, b = DailyBonus.claim(98, 101, 5)
check(s == 1 and b == 7, "missed day resets streak")
s, b = DailyBonus.claim(100, 101, 20)
check(s == 21 and b == 19, "bonus caps at 7-day streak")

print("daily_bonus tests passed")
