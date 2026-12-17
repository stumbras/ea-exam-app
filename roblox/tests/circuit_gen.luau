-- tests/circuit_gen.luau
local CircuitGen = require("../src/shared/CircuitGen")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

local g = CircuitGen.generate(1, function() return 0.5 end)
check(g.width >= 4 and g.bulbs >= 1, "basic board")
local hard = CircuitGen.generate(30, function() return 0.3 end)
check(hard.turnLimit ~= nil, "turn limit at high level")
check(hard.width <= 9, "size cap")

print("circuit_gen tests passed")
