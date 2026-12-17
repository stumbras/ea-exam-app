-- CircuitGen.luau
-- Pure endless Circuit Lab generator ported from web kCirGen idea.
-- Returns a simple board description. No Roblox APIs.

local CircuitGen = {}

function CircuitGen.generate(level: number, rng: () -> number)
	local size = math.clamp(4 + math.floor(level / 5), 4, 9)
	local bulbs = math.clamp(1 + math.floor(level / 8), 1, 9)
	local turns = if level >= 16 then math.max(8, 30 - level) else nil
	return {
		level = level,
		width = size,
		height = size,
		bulbs = bulbs,
		turnLimit = turns,
		seed = math.floor(rng() * 1e9),
	}
end

return CircuitGen
