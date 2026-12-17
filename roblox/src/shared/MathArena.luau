-- MathArena.luau
-- Pure rules for answer-powered racing.
-- Correct streak increases speed. Wrong resets streak.

local MathArena = {}

function MathArena.speed(streak: number): number
	return math.clamp(16 + streak * 4, 16, 48)
end

function MathArena.onAnswer(streak: number, correct: boolean): number
	if correct then
		return streak + 1
	end
	return 0
end

return MathArena
