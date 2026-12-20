-- WorldExplorerZone.luau
-- Builds a simple walk-on world map zone.
-- Large flat map platform + a few country markers.

local WorldExplorerZone = {}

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

function WorldExplorerZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "WorldExplorer"
	zone.Parent = parent

	-- Build 47: an approximate real world map. Longitude runs along x, latitude along z,
	-- north is away from the plaza, so it reads the right way up as you walk in.
	local OCEAN_TOP = 2.6
	part({
		Name = "WorldMap",
		Size = Vector3.new(62, 1, 42),
		Position = Vector3.new(0, OCEAN_TOP - 0.5, -85),
		Color = Color3.fromRGB(30, 100, 180),
		Material = Enum.Material.SmoothPlastic,
	}, zone)
	local function at(lon: number, lat: number): (number, number)
		return lon / 6, -85 - (lat - 2.5) * 0.276
	end
	local GREEN = Color3.fromRGB(34, 197, 94)
	local LIME = Color3.fromRGB(132, 204, 22)
	local YELLOW = Color3.fromRGB(250, 204, 21)
	local ORANGE = Color3.fromRGB(245, 158, 11)
	local RED = Color3.fromRGB(239, 68, 68)
	local PURPLE = Color3.fromRGB(168, 85, 247)
	local ICE = Color3.fromRGB(241, 245, 249)
	-- { west, east, south, north, colour } in degrees
	local land = {
		{ -165, -140, 55, 70, GREEN }, { -140, -60, 50, 70, GREEN }, { -125, -70, 30, 50, GREEN },
		{ -115, -87, 16, 30, GREEN }, { -92, -78, 8, 16, GREEN }, { -55, -25, 60, 80, ICE },
		{ -80, -50, -5, 11, LIME }, { -78, -36, -20, -5, LIME }, { -72, -50, -35, -20, LIME }, { -74, -64, -54, -35, LIME },
		{ -10, 40, 36, 55, YELLOW }, { 5, 30, 55, 70, YELLOW }, { -9, 1, 50, 58, YELLOW },
		{ -17, 35, 15, 35, ORANGE }, { -15, 50, 0, 15, ORANGE }, { 10, 42, -20, 0, ORANGE }, { 15, 34, -34, -20, ORANGE }, { 44, 50, -25, -13, ORANGE },
		{ 40, 140, 50, 75, RED }, { 140, 178, 60, 70, RED }, { 36, 60, 14, 40, RED }, { 60, 122, 22, 50, RED },
		{ 68, 88, 8, 22, RED }, { 96, 110, 10, 22, RED }, { 130, 142, 32, 42, RED }, { 96, 140, -8, 3, RED },
		{ 114, 153, -38, -12, PURPLE }, { 166, 178, -46, -35, PURPLE },
		{ -170, 170, -70, -63, ICE },
	}
	for i, r in land do
		local x1, z1 = at(r[1], r[3])
		local x2, z2 = at(r[2], r[4])
		local plate = part({
			Name = "Land" .. tostring(i),
			Size = Vector3.new(math.abs(x2 - x1), 0.3, math.abs(z2 - z1)),
			Position = Vector3.new((x1 + x2) / 2, OCEAN_TOP + 0.15, (z1 + z2) / 2),
			Color = r[5],
			Material = Enum.Material.Grass,
		}, zone)
		plate.CanCollide = false
	end

	-- Continent pads, standing on the right part of the map
	local function spot(lon: number, lat: number): Vector3
		local x, z = at(lon, lat)
		return Vector3.new(x, OCEAN_TOP + 0.6, z)
	end
	local markers = {
		{ name = "Americas", pos = spot(-98, 40), color = Color3.fromRGB(21, 128, 61) },
		{ name = "Europe", pos = spot(15, 48), color = Color3.fromRGB(202, 138, 4) },
		{ name = "Africa", pos = spot(20, 5), color = Color3.fromRGB(194, 65, 12) },
		{ name = "Asia", pos = spot(95, 42), color = Color3.fromRGB(185, 28, 28) },
	}
	for _, m in markers do
		local marker = part({
			Name = m.name,
			Size = Vector3.new(3.5, 0.6, 3.5),
			Position = m.pos,
			Color = m.color,
			Material = Enum.Material.Neon,
		}, zone)
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(120, 40)
		gui.StudsOffset = Vector3.new(0, 3, 0)
		gui.Parent = marker
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = m.name
		label.TextScaled = true
		label.Font = Enum.Font.FredokaOne
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Parent = gui
	end

	return zone
end

return WorldExplorerZone
