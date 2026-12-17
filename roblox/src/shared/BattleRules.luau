-- BattleRules.luau
-- Pure scoring for Brain Battle. No Roblox APIs.

local BattleRules = {}

function BattleRules.score(correct: boolean, timeLeft: number, maxTime: number): number
	if not correct then return 0 end
	local ratio = math.clamp(timeLeft / math.max(maxTime, 1), 0, 1)
	return 10 + math.floor(ratio * 10)
end

function BattleRules.winner(scores: {[string]: number}): string?
	local best, name = -1, nil
	for player, sc in scores do
		if sc > best then
			best = sc
			name = player
		end
	end
	return name
end

return BattleRules
