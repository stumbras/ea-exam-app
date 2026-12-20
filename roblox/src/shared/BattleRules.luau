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

-- Names from first to last place. Ties go by name, so the order never flickers.
function BattleRules.places(scores: {[string]: number}): {string}
	local names = {}
	for name in scores do
		table.insert(names, name)
	end
	table.sort(names, function(a, b)
		if scores[a] == scores[b] then
			return a < b
		end
		return scores[a] > scores[b]
	end)
	return names
end

-- Tickets for finishing a battle: 5 for first, 3 for second, 1 for anyone else who played.
function BattleRules.reward(place: number): number
	if place == 1 then
		return 5
	elseif place == 2 then
		return 3
	end
	return 1
end

return BattleRules
