-- MathArenaZone.luau
-- Builds a simple answer-powered racing zone on the island.
-- Track + start pad. Speed comes from MathArena.speed(streak).

local MathArenaZone = {}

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

function MathArenaZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "MathArena"
	zone.Parent = parent

	-- Straight track
	part({
		Name = "Track",
		Size = Vector3.new(20, 1, 80),
		Position = Vector3.new(80, 1, 0),
		Color = Color3.fromRGB(30, 30, 30),
		Material = Enum.Material.Asphalt,
	}, zone)

	-- Start pad
	part({
		Name = "StartPad",
		Size = Vector3.new(12, 1, 12),
		Position = Vector3.new(80, 1.5, -30),
		Color = Color3.fromRGB(239, 68, 68),
		Material = Enum.Material.Neon,
	}, zone)

	-- Finish line
	part({
		Name = "Finish",
		Size = Vector3.new(20, 0.2, 2),
		Position = Vector3.new(80, 1.2, 35),
		Color = Color3.fromRGB(250, 204, 21),
		Material = Enum.Material.Neon,
	}, zone)

	return zone
end

return MathArenaZone
