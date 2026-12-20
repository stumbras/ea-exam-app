-- BattleSession.luau
-- Lobby and match rules for Brain Battle. No Roblox APIs, so tests can run it.

local BattleSession = {}

export type Seat = { id: string, name: string, bot: boolean }
export type Match = {
	players: { Seat },
	index: number,
	questionCount: number,
	startedAt: number,
	answered: { [string]: boolean },
}
export type State = { lobby: { Seat }, active: Match? }

local BOTS: { Seat } = {
	{ id = "bot:Nova", name = "Nova", bot = true },
	{ id = "bot:Pixel", name = "Pixel", bot = true },
	{ id = "bot:Atlas", name = "Atlas", bot = true },
}

function BattleSession.new(): State
	return { lobby = {}, active = nil }
end

local function find(list: { Seat }, id: string): number?
	for i, seat in list do
		if seat.id == id then
			return i
		end
	end
	return nil
end

function BattleSession.join(state: State, seat: Seat): string
	if state.active then
		if find(state.active.players, seat.id) then
			return "playing"
		end
		return "busy"
	end
	if find(state.lobby, seat.id) then
		return "already"
	end
	table.insert(state.lobby, seat)
	return "joined"
end

-- seats: how many fighters the match should have (default 2, at most 1 + the bot list).
function BattleSession.fillBots(state: State, seats: number?): number
	if state.active then
		return 0
	end
	local humans = 0
	for _, seat in state.lobby do
		if not seat.bot then
			humans += 1
		end
	end
	if humans < 1 then
		return 0
	end
	local added = 0
	local i = 1
	local want = math.max(2, seats or 2)
	while #state.lobby < want and i <= #BOTS do
		local bot = BOTS[i]
		if not find(state.lobby, bot.id) then
			table.insert(state.lobby, { id = bot.id, name = bot.name, bot = true })
			added += 1
		end
		i += 1
	end
	return added
end

function BattleSession.begin(state: State, questionCount: number, now: number): Match?
	if state.active or #state.lobby < 2 or questionCount < 1 then
		return nil
	end
	local match: Match = {
		players = state.lobby,
		index = 1,
		questionCount = questionCount,
		startedAt = now,
		answered = {},
	}
	state.lobby = {}
	state.active = match
	return match
end

function BattleSession.noteAnswer(state: State, id: string): string
	local match = state.active
	if not match or not find(match.players, id) or match.answered[id] then
		return "ignored"
	end
	match.answered[id] = true
	for _, seat in match.players do
		if not match.answered[seat.id] then
			return "scored"
		end
	end
	if match.index >= match.questionCount then
		state.active = nil
		return "done"
	end
	match.index += 1
	match.answered = {}
	return "next"
end

function BattleSession.leave(state: State, id: string): string
	local at = find(state.lobby, id)
	if at then
		table.remove(state.lobby, at)
		return "lobby"
	end
	local match = state.active
	if not match or not find(match.players, id) then
		return "absent"
	end
	local spot = find(match.players, id)
	if spot then
		table.remove(match.players, spot)
	end
	match.answered[id] = nil
	local humans = 0
	for _, seat in match.players do
		if not seat.bot then
			humans += 1
		end
	end
	if humans == 0 then
		state.active = nil
		return "ended"
	end
	return "continued"
end

function BattleSession.expired(state: State, now: number, limit: number): boolean
	local match = state.active
	return match ~= nil and now - match.startedAt >= limit
end

function BattleSession.close(state: State): Match?
	local match = state.active
	state.active = nil
	return match
end

return BattleSession
