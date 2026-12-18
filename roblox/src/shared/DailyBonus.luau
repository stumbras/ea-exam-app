-- DailyBonus.luau
-- Login bonus: at most once per calendar day (UTC). Pure logic.

local DailyBonus = {}

-- UTC day number for an os.time() value.
function DailyBonus.day(t: number): number
	return math.floor(t / 86400)
end

-- Returns nil when today's bonus was already given; otherwise the new login streak and the bonus.
function DailyBonus.claim(lastDay: number, today: number, streak: number): (number?, number?)
	if lastDay >= today then
		return nil, nil
	end
	local s = if lastDay == today - 1 then streak + 1 else 1
	return s, 5 + math.min(s, 7) * 2
end

return DailyBonus
