-- tests/battle_session.luau
local BattleSession = require("../src/shared/BattleSession")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

local state = BattleSession.new()
local me = { id = "u1", name = "Tomas", bot = false }
check(BattleSession.join(state, me) == "joined", "join")
check(BattleSession.join(state, me) == "already", "second join is the same lobby")
check(BattleSession.fillBots(state) == 1, "one bot fills the empty seat")
check(BattleSession.begin(state, 0, 10) == nil, "no questions does not start")
check(state.active == nil, "still idle")
local match = BattleSession.begin(state, 2, 10)
check(match ~= nil and #match.players == 2, "solo plus bot starts")
check(BattleSession.join(state, { id = "u2", name = "Friend", bot = false }) == "busy", "busy while a battle runs")

check(BattleSession.noteAnswer(state, "u1") == "scored", "waiting on the bot")
check(BattleSession.noteAnswer(state, "u1") == "ignored", "no double answer")
local botId = match.players[2].id
check(BattleSession.noteAnswer(state, botId) == "next", "both answered, next question")
check(state.active.index == 2, "question 2")
check(BattleSession.noteAnswer(state, "u1") == "scored", "q2 human")
check(BattleSession.noteAnswer(state, botId) == "done", "last question ends it")
check(state.active == nil, "cleared")

local again = BattleSession.new()
BattleSession.join(again, me)
BattleSession.fillBots(again)
BattleSession.begin(again, 3, 0)
check(BattleSession.leave(again, "u1") == "ended", "leaving ends a solo battle")
check(again.active == nil, "not stuck")
check(BattleSession.join(again, me) == "joined", "can join after it ends")

check(BattleSession.expired({ lobby = {}, active = { players = {}, index = 1, questionCount = 1, startedAt = 0, answered = {} } }, 90, 90), "timeout")

print("battle_session tests passed")

-- build 32: a full arena, one human plus three robots
local full = BattleSession.new()
BattleSession.join(full, { id = "u9", name = "Kid", bot = false })
check(BattleSession.fillBots(full, 4) == 3, "three bots fill a four-seat arena")
check(#full.lobby == 4, "four fighters")
check(BattleSession.fillBots(full, 4) == 0, "no extra bots")

