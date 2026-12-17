-- BrainBattleZone.luau
-- Builds a simple 2-8 player battle arena on the island.
-- Lobby pad + answer platforms.

local BrainBattleZone = {}

local function part(props, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

function BrainBattleZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "BrainBattle"
	zone.Parent = parent

	-- Arena floor
	part({
		Name = "ArenaFloor",
		Size = Vector3.new(40, 1, 40),
		Position = Vector3.new(-80, 1, 0),
		Color = Color3.fromRGB(30, 27, 75),
		Material = Enum.Material.SmoothPlastic,
	}, zone)

	-- Lobby / join pad
	part({
		Name = "JoinPad",
		Size = Vector3.new(14, 1, 14),
		Position = Vector3.new(-80, 1.5, -15),
		Color = Color3.fromRGB(250, 204, 21),
		Material = Enum.Material.Neon,
	}, zone)

	-- Four answer platforms
	local offsets = {
		Vector3.new(-8, 0, 8),
		Vector3.new(8, 0, 8),
		Vector3.new(-8, 0, -8),
		Vector3.new(8, 0, -8),
	}
	for i, off in offsets do
		part({
			Name = "Answer" .. i,
			Size = Vector3.new(8, 1, 8),
			Position = Vector3.new(-80, 1.5, 0) + off,
			Color = Color3.fromRGB(59, 130, 246),
			Material = Enum.Material.Neon,
		}, zone)
	end

	return zone
end

return BrainBattleZone
