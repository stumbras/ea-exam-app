-- tests/battle_match.luau
local BattleMatch = require("../src/shared/BattleMatch")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

local code = BattleMatch.makeCode(function() return 0.1 end)
check(#code == 4, "4 letter code")

local m = BattleMatch.newMatch({}, code)
check(BattleMatch.addPlayer(m, "A"), "add A")
check(BattleMatch.addPlayer(m, "B"), "add B")
check(not BattleMatch.addPlayer(m, "C"), "full")

BattleMatch.record(m, "A", true, 1000)
BattleMatch.record(m, "B", true, 2000)
check(BattleMatch.winner(m) == "A", "tie to faster")

local r = BattleMatch.rewards(5, true)
check(r.xp == 40 and r.coins == 25, "rewards")

print("battle_match tests passed")
