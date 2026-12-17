-- DailyGoal.luau
-- Port of web daily 30-minute goal and milestones (kids_goal.js / kids.js).
-- Pure. Server tracks minutes and correct answers.

local DailyGoal = {}

function DailyGoal.progress(minutes: number, correct: number, targetMin: number, targetCorrect: number): number
	local m = math.clamp(minutes / math.max(targetMin, 1), 0, 1)
	local c = math.clamp(correct / math.max(targetCorrect, 1), 0, 1)
	return (m + c) / 2
end

function DailyGoal.milestone(pct: number): string?
	if pct >= 1 then return "100" end
	if pct >= 0.75 then return "75" end
	if pct >= 0.5 then return "50" end
	if pct >= 0.25 then return "25" end
	return nil
end

function DailyGoal.rewardFor(milestone: string): {coins: number, extra: string?}
	if milestone == "25" then return { coins = 25, extra = "gold" } end
	if milestone == "50" then return { coins = 30, extra = nil } end
	if milestone == "75" then return { coins = 40, extra = "dia" } end
	if milestone == "100" then return { coins = 60, extra = "trophy" } end
	return { coins = 0 }
end

return DailyGoal
