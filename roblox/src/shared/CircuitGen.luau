-- CircuitGen.luau (closer port of web kCirGen)
-- Endless boards. Same growth rules as kids_jobs.js.
-- Returns a simple description; full tile rotation puzzle is the next step.

local CircuitGen = {}

local function rng(seed: number)
	local a = seed
	return function()
		a = bit32.bor(a + 0x6D2B79F5, 0)
		local t = bit32.bxor(a, bit32.rshift(a, 15))
		t = bit32.imul(t, bit32.bor(1, a))
		t = bit32.bxor(t + bit32.imul(bit32.bxor(t, bit32.rshift(t, 7)), bit32.bor(61, t)), t)
		return bit32.rshift(bit32.bxor(t, bit32.rshift(t, 14)), 0) / 4294967296
	end
end

function CircuitGen.generate(level: number)
	local R = rng(level * 7919 + 13)
	local i = math.max(0, level - 5)
	local W = math.min(8, 5 + math.floor(i / 6))
	local H = math.min(9, 4 + math.floor(i / 5))
	local bulbs = math.min(9, 2 + math.floor(i / 3))
	local turnLimit = if level >= 16 then math.max(8, 30 - level) else nil
	return {
		level = level,
		width = W,
		height = H,
		bulbs = bulbs,
		turnLimit = turnLimit,
		seed = math.floor(R() * 1e9),
	}
end

return CircuitGen
