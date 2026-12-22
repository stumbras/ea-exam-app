-- WorldCities.luau (build 116)
-- Owner: "add one Asian city - Manila!", "add London and pick one African city, as realistic as
-- possible". Three city islands out at sea, reached by plane from the World Airport desk in Genius
-- Town (and back). Each city: a main avenue with cross streets, buildings in its own style, people,
-- and 8 landmarks to discover (shared/Landmarks, region = city id).
-- Every city uses the same plan in its own coordinates: avenue along x at z 0, cross streets at
-- x -60, 0, 60; landmark plots at (+-84 / +-30, +-26), building plots behind them at z +-58.

local WorldCities = {}

export type City = { id: string, name: string, flag: string, center: { number }, size: { number }, fact: string, fly: number }

WorldCities.LIST = {
	{ id = "manila", name = "Manila", flag = "🇵🇭", center = { 650, 380 }, size = { 230, 180 }, fly = 14,
		fact = "Manila is the capital of the Philippines, a country of more than 7,000 islands in Asia. Filipinos speak Filipino and English. Mabuhay means welcome!" },
	{ id = "london", name = "London", flag = "🇬🇧", center = { 860, 0 }, size = { 230, 180 }, fly = 9,
		fact = "London is the capital of the United Kingdom, in Europe. The River Thames runs through it, and people have lived there for about 2,000 years, since the Romans." },
	{ id = "capetown", name = "Cape Town", flag = "🇿🇦", center = { 720, -600 }, size = { 230, 180 }, fly = 16,
		fact = "Cape Town is in South Africa, at the very south of Africa, between mountains and the ocean. South Africa has 12 official languages!" },
} :: { City }

-- landmark plots (city coordinates): 8 slots, front row by the avenue
WorldCities.PLOTS = {
	{ -84, 26 }, { -30, 26 }, { 30, 26 }, { 84, 26 },
	{ -84, -26 }, { -30, -26 }, { 30, -26 }, { 84, -26 },
}

function WorldCities.byId(id: string): City?
	for _, c in WorldCities.LIST do
		if c.id == id then
			return c
		end
	end
	return nil
end

-- world x, z of a plot in a city
function WorldCities.plot(id: string, k: number): (number, number)
	local c = WorldCities.byId(id) :: City
	local p = WorldCities.PLOTS[k]
	return c.center[1] + p[1], c.center[2] + p[2]
end

-- the arrival spot (west end of the avenue) and the airport gate next to it
function WorldCities.arrival(id: string): (number, number)
	local c = WorldCities.byId(id) :: City
	return c.center[1] - 104, c.center[2]
end

return WorldCities
