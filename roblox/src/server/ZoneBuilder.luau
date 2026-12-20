-- ZoneBuilder.luau
-- Builds all activity zones so they appear and look good in Studio.
-- Called once from the server.

local ZoneBuilder = {}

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


	-- Simple lighting polish
	local lighting = game:GetService("Lighting")
	lighting.ClockTime = 14
	lighting.Brightness = 2
	lighting.Ambient = Color3.fromRGB(80, 80, 100)
	lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 140)

	
	-- Polish: signs and learning path
	local Polish = require(script.Parent.Polish)
	Polish.learningPath(folder)
	Polish.sign("Math Arena →", Vector3.new(40, 5, 0), folder, Color3.fromRGB(239, 68, 68))
	Polish.sign("Brain Battle ←", Vector3.new(-40, 5, 0), folder, Color3.fromRGB(59, 130, 246))
	Polish.sign("Circuit Lab ↑", Vector3.new(0, 5, 40), folder, Color3.fromRGB(34, 197, 94))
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
		{ v(16, 62), v(16, 92) }, -- past Circuit Lab to Career Paths
		{ v(0, 100), v(0, 109) }, -- Career Paths to Career Sims
		{ v(0, 115), v(0, 130) }, -- Career Sims to the Fight Arena
		{ v(44, 98), v(55, 99) }, -- Career Paths to Word Tower
		{ v(-22, 40), v(-79, 60) }, -- plaza to the City road
		{ v(90, 40), v(108, 68) }, -- Math Arena finish to Space Explorer
		{ v(6.25, -34), v(6.25, -65), 3 }, -- between the reel pads and the geography portal to World Explorer
	}
	for _, r in routes do
		Polish.path(r[1], r[2], paths, r[3])
	end

	return folder
end

return ZoneBuilder
