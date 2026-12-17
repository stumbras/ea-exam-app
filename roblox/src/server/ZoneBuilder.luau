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

	return folder
end

return ZoneBuilder
