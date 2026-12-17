-- SpaceExplorer.luau
-- Realistic port of the web rocket system + real science.
-- Destinations and gravity match real values (learning first).
-- Ticket required to launch (same as web).

local SpaceExplorer = {}

-- Real approximate surface gravity (Earth = 1)
local DESTINATIONS = {
	{ key = "earth", name = "Earth", gravity = 1.0, need = 0, fact = "Home. Gravity 9.8 m/s²." },
	{ key = "moon", name = "Moon", gravity = 0.16, need = 3, fact = "Gravity is about 1/6 of Earth. You can jump much higher." },
	{ key = "mars", name = "Mars", gravity = 0.38, need = 5, fact = "The Red Planet. Gravity is about 38% of Earth." },
	{ key = "saturn", name = "Saturn", gravity = 1.06, need = 7, fact = "Famous for its rings. Gravity near the cloud tops is close to Earth." },
	{ key = "alpha", name = "Alpha Centauri", gravity = 1.0, need = 10, fact = "The nearest star system. About 4.3 light-years away." },
}

function SpaceExplorer.destinations()
	return DESTINATIONS
end

function SpaceExplorer.current(index: number)
	return DESTINATIONS[math.clamp(index, 1, #DESTINATIONS)]
end

function SpaceExplorer.onCorrect(index: number, streak: number): (number, boolean, string)
	local dest = SpaceExplorer.current(index)
	local nextStreak = streak + 1
	if nextStreak >= dest.need and index < #DESTINATIONS then
		local nextDest = DESTINATIONS[index + 1]
		return index + 1, true, nextDest.fact
	end
	return index, false, dest.fact
end

function SpaceExplorer.gravity(key: string): number
	for _, d in DESTINATIONS do
		if d.key == key then return d.gravity end
	end
	return 1
end

function SpaceExplorer.needsTicket(): boolean
	return true
end

return SpaceExplorer
