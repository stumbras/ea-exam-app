-- WordTower.luau
-- Port of Word Tower idea: each correct answer adds a floor.
-- Height = correct streak. Wrong resets.

local WordTower = {}

function WordTower.height(streak: number): number
	return math.clamp(streak, 0, 20)
end

function WordTower.onAnswer(streak: number, correct: boolean): number
	if correct then
		return streak + 1
	end
	return 0
end

function WordTower.floorsToNext(streak: number): number
	return math.max(0, 5 - (streak % 5))
end

return WordTower
