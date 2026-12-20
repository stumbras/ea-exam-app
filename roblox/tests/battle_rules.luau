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

-- build 33: places and ticket rewards
local order = BattleRules.places({ Ann = 30, Nova = 45, Pixel = 30, Atlas = 5 })
check(order[1] == "Nova" and order[2] == "Ann" and order[3] == "Pixel" and order[4] == "Atlas", "places, ties by name")
check(BattleRules.reward(1) == 5 and BattleRules.reward(2) == 3 and BattleRules.reward(3) == 1 and BattleRules.reward(4) == 1, "rewards")
