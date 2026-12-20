-- BattleDuel.luau
-- Shield and knockout rules for Brain Battle. No Roblox APIs, so tests can run it.
-- A correct answer fires at a rival. Damage equals the points just scored.
-- When a shield reaches zero the rival is knocked out, the attacker gets a bonus,
-- and the shield recharges so nobody sits out.

local BattleDuel = {}

BattleDuel.MAX_HP = 60
BattleDuel.KO_BONUS = 5

export type State = { hp: { [string]: number }, kos: { [string]: number } }
export type Hit = { target: string, hp: number, ko: boolean, bonus: number }

function BattleDuel.new(names: { string }): State
	local state: State = { hp = {}, kos = {} }
	for _, name in names do
		state.hp[name] = BattleDuel.MAX_HP
		state.kos[name] = 0
	end
	return state
end

-- The rival to aim at: the one with the most points, then the fullest shield, then by name.
function BattleDuel.target(state: State, attacker: string, scores: { [string]: number }): string?
	local best: string? = nil
	for name, hp in state.hp do
		if name ~= attacker then
			if best == nil then
				best = name
			else
				local a, b = scores[name] or 0, scores[best] or 0
				local bestHp = state.hp[best] or 0
				if a > b or (a == b and hp > bestHp) or (a == b and hp == bestHp and name < best) then
					best = name
				end
			end
		end
	end
	return best
end

function BattleDuel.hit(state: State, attacker: string, target: string, damage: number): Hit?
	local hp = state.hp[target]
	if hp == nil or attacker == target or damage <= 0 then
		return nil
	end
	local left = math.max(0, hp - math.floor(damage))
	local ko = left == 0
	local bonus = 0
	if ko then
		bonus = BattleDuel.KO_BONUS
		state.kos[attacker] = (state.kos[attacker] or 0) + 1
		state.hp[target] = BattleDuel.MAX_HP
	else
		state.hp[target] = left
	end
	return { target = target, hp = left, ko = ko, bonus = bonus }
end

function BattleDuel.leave(state: State, name: string)
	state.hp[name] = nil
	state.kos[name] = nil
end

return BattleDuel
