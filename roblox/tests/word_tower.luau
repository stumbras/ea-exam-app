-- tests/word_tower.luau
local WordTower = require("../src/shared/WordTower")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

check(WordTower.onAnswer(3, true) == 4, "correct adds floor")
check(WordTower.onAnswer(3, false) == 0, "wrong resets")
check(WordTower.height(7) == 7, "height")
check(WordTower.floorsToNext(3) == 2, "to next 5")

print("word_tower tests passed")
