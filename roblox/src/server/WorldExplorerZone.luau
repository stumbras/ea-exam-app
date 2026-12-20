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

	-- Big map platform
	part({
		Name = "WorldMap",
		Size = Vector3.new(60, 1, 40),
		Position = Vector3.new(0, 1, -85),
		Color = Color3.fromRGB(30, 100, 180),
		Material = Enum.Material.SmoothPlastic,
	}, zone)

	-- Continent / country markers
	local markers = {
		{ name = "Americas", pos = Vector3.new(-15, 2, -85), color = Color3.fromRGB(34, 197, 94) },
		{ name = "Europe", pos = Vector3.new(5, 2, -80), color = Color3.fromRGB(250, 204, 21) },
		{ name = "Africa", pos = Vector3.new(8, 2, -90), color = Color3.fromRGB(245, 158, 11) },
		{ name = "Asia", pos = Vector3.new(20, 2, -83), color = Color3.fromRGB(239, 68, 68) },
	}
	for _, m in markers do
		local marker = part({
			Name = m.name,
			Size = Vector3.new(6, 1, 6),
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
