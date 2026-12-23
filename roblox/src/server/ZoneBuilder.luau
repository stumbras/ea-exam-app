-- ZoneBuilder.luau
-- Builds all activity zones so they appear and look good in Studio.
-- Called once from the server.

local ZoneBuilder = {}
local RoadGraph = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RoadGraph"))

function ZoneBuilder.buildAll()
	local folder = Instance.new("Folder")
	folder.Name = "ActivityZones"
	folder.Parent = workspace

	local function try(name, fn)
		local ok, err = pcall(fn)
		if not ok then
			warn("[ZoneBuilder] " .. name .. " failed: " .. tostring(err))
		end
	end

	try("MathArena", function()
		require(script.Parent.MathArenaZone).build(folder)
	end)
	try("BrainBattle", function()
		require(script.Parent.BrainBattleZone).build(folder)
	end)
	try("CircuitLab", function()
		require(script.Parent.CircuitLabZone).build(folder)
	end)
	try("WorldExplorer", function()
		require(script.Parent.WorldExplorerZone).build(folder)
	end)
	try("SpaceExplorer", function()
		require(script.Parent.SpaceExplorerZone).build(folder)
	end)
	try("SkyPilot", function()
		require(script.Parent.SkyPilotZone).build(folder)
	end)
	try("VoltDrive", function()
		require(script.Parent.VoltDriveZone).build(folder)
	end)
	try("City", function()
		require(script.Parent.CityZone).build(folder)
	end)

	try("EVCity", function()
		require(script.Parent.EVCityZone).build(folder)
	end)
	try("WordTower", function()
		require(script.Parent.WordTowerZone).build(folder, 6)
	end)


	-- Polish: signs and learning path
	local Polish = require(script.Parent.Polish)
	try("Atmosphere", function()
		Polish.atmosphere()
	end)
	-- build 125: real-world surfaces once the other scripts have built roads, cities and towns
	for _, wait in { 12, 45 } do
		task.delay(wait, function()
			try("Realism", function()
				print("[Realism] surfaces updated:", Polish.realism())
			end)
		end)
	end
	Polish.learningPath(folder)
	Polish.sign("Math Arena →", Vector3.new(42, 5, 12.5), folder, Color3.fromRGB(239, 68, 68))
	Polish.sign("Brain Battle ←", Vector3.new(-57, 5, -11), folder, Color3.fromRGB(59, 130, 246))
	Polish.sign("Circuit Lab ↑", Vector3.new(11, 5, 45), folder, Color3.fromRGB(34, 197, 94))
	Polish.sign("Space Explorer →", Vector3.new(60, 5, 40), folder)

	-- Paths so every zone can be reached by following stone, not by guessing (build 21).
	local paths = Instance.new("Folder")
	paths.Name = "Paths"
	paths.Parent = folder
	local function v(x, z)
		return Vector3.new(x, 0, z)
	end
	local routes = {
		{ v(35, 0), v(46, 0) }, -- plaza to the Math portal
		{ v(64, 0), v(70, 0) }, -- Math portal to the Math Arena track
		{ v(90, 0), v(110, 0) }, -- Math Arena to the Sky Pilot airfield
		{ v(-35, 0), v(-60, 0) }, -- plaza to Brain Battle
		{ v(-100, 0), v(-111, 0) }, -- Brain Battle to the EV road
		{ v(-129, 0), v(-153, 0) }, -- EV road to Volt Drive
		{ v(0, 36), v(0, 62) }, -- Shorts pad to Circuit Lab
		{ v(20, 59), v(20, 88) }, -- past Circuit Lab to Career Paths
		{ v(0, 100), v(0, 109), 3 }, -- Career Paths to Career Sims
		{ v(0, 115), v(0, 130), 3 }, -- Career Sims to the Fight Arena
		{ v(44, 98), v(55, 99), 3 }, -- Career Paths to Word Tower
		{ v(-26, 38), v(-26, 54), 4 }, -- plaza up to North Street (build 55: was a diagonal that ran along North Street)
		{ v(90, 42), v(98, 42) }, -- Math Arena finish to the Ring Road (build 55: was a diagonal across it)
		{ v(6.25, -34), v(6.25, -65), 3 }, -- between the reel pads and the geography portal to World Explorer
		{ v(70, 78), v(70, 122), 2 }, -- footpath from Space Street (between the Taxi Stand and the Bank) to the Laser Tag gate (build 74)
		-- Build 54: the streets join into one grid. A ring road runs round the town, with cross
		-- streets to the plaza, the car park, the City and Space Explorer. Corners and crossings
		-- get a junction patch in Streets.server.luau. Every stretch was checked on the simulator
		-- map to miss every zone, pad and building.
		-- Build 58: ring and through streets are 16 wide (two easy lanes). The west side moved out
		-- past the EV road, where there is room (it was squeezed to 9 beside the arena).
		{ v(-141, -58), v(-141, 60), 11 }, -- Ring Road, west side
		{ v(-141, 60), v(-85, 60), 11 }, -- North Street, west half: ring to City Street
		{ v(-91, 54), v(0, 54), 9 }, -- North Street: City Street to Lab Lane
		{ v(-85, 40), v(-85, 120), 7 }, -- City Street, laid over the old sunken city road
		{ v(0, 59), v(28, 59), 4 }, -- Lab Lane round the corner into Career Road
		{ v(20, 70), v(98, 70), 11 }, -- Space Street: Career Road to the ring
		{ v(98, -116), v(98, 70), 11 }, -- Ring Road, east side
		{ v(-141, -58), v(-42, -58), 11 }, -- South Street, west half
		{ v(42, -58), v(98, -58), 11 }, -- South Street, east half
		{ v(-42, -116), v(-42, -48), 11 }, -- Park Street: car park down to Ocean Drive
		{ v(42, -116), v(42, -34), 11 }, -- Pilot Street: Sky Pilot pad down to Ocean Drive
		{ v(-125, -116), v(136, -116), 11 }, -- Ocean Drive: the long south street, Genius Town buildings along it (build 60)
		{ v(-125, -116), v(-125, -58), 11 }, -- Harbor Street: Ocean Drive up to South Street
	}
	for _, r in routes do
		-- build 110: a street listed in RoadGraph takes its (wider) width from there
		local width = r[3]
		local full = RoadGraph.widthOf(r[1].X, r[1].Z, r[2].X, r[2].Z)
		if (width == nil or width >= 5) and full > (width or 11) + 5 then
			width = full - 5
		end
		Polish.path(r[1], r[2], paths, width)
	end

	-- Trees on the open grass (build 22). Fixed positions from a simple formula, so every server
	-- looks the same, and never inside a zone, a path or the plaza.
	local trees = Instance.new("Folder")
	trees.Name = "Trees"
	trees.Parent = folder
	-- Keep-out boxes { minX, maxX, minZ, maxZ }: every zone footprint plus a walking margin.
	local keepOut = {
		{ -45, 45, -45, 45 }, { 40, 70, -15, 15 }, { 2, 32, 37, 67 }, { -60, -29, 17, 47 }, { -60, -29, -47, -17 }, { 2, 32, -67, -37 },
		{ 64, 96, -46, 46 }, { -106, -54, -26, 26 }, { -36, 36, -111, -59 }, { -26, 26, -62, -24 }, { -18, 18, 56, 84 },
		{ -50, 50, 84, 120 }, { -34, 34, 118, 176 }, { 49, 71, 89, 111 }, { -120, -48, 34, 126 }, { -135, -105, -56, 56 },
		{ -173, -147, -36, 36 }, { 100, 140, 60, 100 }, { 104, 236, -46, 62 }, { -160, -100, -6, 6 }, { -85, -16, 34, 66 }, { 84, 114, 34, 74 }, { 8, 24, 56, 98 },
		-- build 60: Ocean Drive ends, Harbor Street and the Genius Town buildings
		{ -137, 110, -128, -104 }, { -137, -113, -128, -46 }, { -116, -50, -106, -78 }, { 54, 86, -106, -78 }, { -97, -67, -50, -26 }, { 8, 32, 56, 92 },
		{ -68, -54, -50, -36 }, -- Pizza Palace stall (build 62)
		{ 52, 68, 78, 94 }, -- Taxi Stand (build 64)
		{ 44, 96, 110, 164 }, -- Laser Tag arena (build 74)
		{ 106, 140, -128, -78 }, -- Courthouse and the east end of Ocean Drive (build 73)
		{ -72, -18, 60, 82 }, -- Super Build sites (build 68)
		{ 72, 92, 78, 94 }, { -110, -98, -50, -34 }, -- Bank and Police station (build 65)
		-- build 84: roads out to Florida (south), California (north) and Colorado (west)
		{ -10, 10, -200, -100 }, { -95, -75, 110, 200 }, { -240, -130, 48, 72 },
		-- build 58 streets
		{ -153, -129, -70, 72 }, { -153, -75, 48, 72 }, { -95, 8, 44, 64 }, { 8, 110, 58, 82 }, { 86, 110, -70, 82 },
		{ -153, -30, -70, -46 }, { 30, 110, -70, -46 }, { -54, -30, -128, -40 }, { 30, 54, -128, -26 }, { -54, 54, -128, -104 },
	}
	local function blocked(x, z)
		for _, b in keepOut do
			if x > b[1] and x < b[2] and z > b[3] and z < b[4] then
				return true
			end
		end
		return false
	end
	for i = 1, 140 do
		local a = i * 2.39996
		local r = 60 + ((i * 37) % 118)
		local x, z = math.cos(a) * r, math.sin(a) * r
		-- build 110: a tree's leaves reach about 5 studs out; keep them off every (wider) road
		if not blocked(x, z) and not RoadGraph.onRoad(x, z, 6) then
			Polish.tree(Vector3.new(x, 0, z), trees, 0.8 + ((i * 13) % 7) / 10)
		end
	end

	return folder
end

return ZoneBuilder
