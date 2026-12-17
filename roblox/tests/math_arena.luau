-- tests/math_arena.luau
local MathArena = require("../src/shared/MathArena")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

check(MathArena.speed(0) == 16, "base speed")
check(MathArena.speed(5) == 36, "streak speed")
check(MathArena.onAnswer(3, true) == 4, "correct increases")
check(MathArena.onAnswer(3, false) == 0, "wrong resets")

print("math_arena tests passed")
