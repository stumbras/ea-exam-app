-- CircuitLabZone.luau
-- Builds a 3D Circuit Lab workbench zone.
-- Table + bulb stands. Real wire puzzle comes next.

local CircuitLabZone = {}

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

function CircuitLabZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "CircuitLab"
	zone.Parent = parent

	-- Workbench
	part({
		Name = "Workbench",
		Size = Vector3.new(24, 1, 16),
		Position = Vector3.new(0, 3, 70),
		Color = Color3.fromRGB(120, 80, 40),
		Material = Enum.Material.Wood,
	}, zone)

	-- Legs
	for _, off in {Vector3.new(-10, -2, -6), Vector3.new(10, -2, -6), Vector3.new(-10, -2, 6), Vector3.new(10, -2, 6)} do
		part({
			Size = Vector3.new(1, 4, 1),
			Position = Vector3.new(0, 3, 70) + off,
			Color = Color3.fromRGB(80, 50, 20),
			Material = Enum.Material.Wood,
		}, zone)
	end

	-- Bulb stands (placeholders)
	for i = 1, 3 do
		local bulb = part({
			Name = "Bulb" .. i,
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(2, 2, 2),
			Position = Vector3.new(-8 + i * 4, 5, 70),
			Color = Color3.fromRGB(250, 204, 21),
			Material = Enum.Material.Neon,
		}, zone)
		local light = Instance.new("PointLight")
		light.Brightness = 0
		light.Range = 8
		light.Parent = bulb
	end

	return zone
end

return CircuitLabZone
