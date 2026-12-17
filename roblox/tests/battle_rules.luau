-- tests/battle_rules.luau
local BattleRules = require("../src/shared/BattleRules")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

check(BattleRules.score(true, 10, 10) == 20, "full time")
check(BattleRules.score(true, 0, 10) == 10, "zero time")
check(BattleRules.score(false, 5, 10) == 0, "wrong")
check(BattleRules.winner({a=10, b=25, c=15}) == "b", "winner")

print("battle_rules tests passed")
