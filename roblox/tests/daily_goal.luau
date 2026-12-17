-- tests/daily_goal.luau
local DailyGoal = require("../src/shared/DailyGoal")
local Badges = require("../src/shared/Badges")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

local p = DailyGoal.progress(15, 10, 30, 20)
check(p > 0.4 and p < 0.6, "mid progress")
check(DailyGoal.milestone(0.8) == "75", "75 milestone")
check(DailyGoal.rewardFor("100").coins == 60, "100 reward")

local b = Badges.check({ xp = 150, streak = 8, lv = { math = 6 }, tickets = 12 })
check(#b >= 3, "badges earned")

print("daily_goal and badges tests passed")
