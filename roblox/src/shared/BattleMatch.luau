-- BattleMatch.luau
-- Closer port of web Brain Battle (kids_battle.js).
-- 7 questions, 4-letter code, most correct wins, tie to faster.
-- Rewards: +5 XP per correct, +10 coins for playing, +15 extra for win.

local BattleMatch = {}

local LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZ"

function BattleMatch.makeCode(rng: () -> number): string
	local code = ""
	for _ = 1, 4 do
		local i = math.floor(rng() * #LETTERS) + 1
		code ..= LETTERS:sub(i, i)
	end
	return code
end

function BattleMatch.newMatch(questions, code: string)
	return {
		code = code,
		questions = questions,
		total = 7,
		players = {},
		started = false,
	}
end

function BattleMatch.addPlayer(match, name: string)
	if #match.players >= 2 then return false end
	table.insert(match.players, { name = name, correct = 0, timeMs = 0, index = 0 })
	return true
end

function BattleMatch.record(match, name: string, correct: boolean, timeMs: number)
	for _, p in match.players do
		if p.name == name then
			if correct then
				p.correct += 1
			end
			p.timeMs += timeMs
			p.index += 1
			return true
		end
	end
	return false
end

function BattleMatch.winner(match): string?
	if #match.players < 2 then return nil end
	local a, b = match.players[1], match.players[2]
	if a.correct ~= b.correct then
		return if a.correct > b.correct then a.name else b.name
	end
	return if a.timeMs <= b.timeMs then a.name else b.name
end

function BattleMatch.rewards(correct: number, won: boolean)
	local xp = correct * 5
	local coins = 10
	if won then
		xp += 15
		coins += 15
	end
	return { xp = xp, coins = coins }
end

return BattleMatch
