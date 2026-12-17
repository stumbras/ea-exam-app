-- Streak.luau
-- Daily streak helper. Pure date logic.

local Streak = {}

function Streak.update(lastDay: number, today: number, current: number): (number, boolean)
	if lastDay == today then
		return current, false
	end
	if lastDay == today - 1 then
		return current + 1, true
	end
	return 1, true
end

return Streak
