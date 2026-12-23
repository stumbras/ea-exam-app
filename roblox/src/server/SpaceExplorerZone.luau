-- SpaceExplorerZone.luau
-- More realistic launch site: pad, tower, rocket, and labeled planets.

local SpaceExplorerZone = {}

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

local function label(adornee, text, offset)
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(140, 36)
	g.StudsOffset = offset or Vector3.new(0, 4, 0)
	g.Parent = adornee
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.4
	t.Parent = g
end

function SpaceExplorerZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "SpaceExplorer"
	zone.Parent = parent

	local base = Vector3.new(120, 0, 80) -- clear of the Sky Pilot airfield

	-- Concrete pad
	part({
		Name = "Pad",
		Size = Vector3.new(28, 1, 28),
		Position = base + Vector3.new(0, 1, 0),
		Color = Color3.fromRGB(60, 60, 70),
		Material = Enum.Material.Concrete,
	}, zone)

	-- Launch tower
	part({
		Name = "Tower",
		Size = Vector3.new(3, 22, 3),
		Position = base + Vector3.new(8, 12, 0),
		Color = Color3.fromRGB(180, 180, 190),
		Material = Enum.Material.Metal,
	}, zone)

	-- Rocket
	local body = part({
		Name = "RocketBody",
		Size = Vector3.new(5, 18, 5),
		Position = base + Vector3.new(0, 10, 0),
		Color = Color3.fromRGB(230, 230, 240),
		Material = Enum.Material.SmoothPlastic,
	}, zone)
	part({
		Name = "Nose",
		Size = Vector3.new(5, 5, 5),
		Position = base + Vector3.new(0, 21, 0),
		Color = Color3.fromRGB(220, 40, 40),
		Material = Enum.Material.Neon,
	}, zone)
	label(body, "🚀 Space Explorer", Vector3.new(0, 12, 0))

	-- Planets with real-ish colors
	local planets = {
		{ name = "Moon", pos = base + Vector3.new(25, 18, 10), color = Color3.fromRGB(190, 190, 200), size = 5 },
		{ name = "Mars", pos = base + Vector3.new(35, 22, -5), color = Color3.fromRGB(170, 70, 50), size = 7 },
		{ name = "Saturn", pos = base + Vector3.new(-20, 28, 15), color = Color3.fromRGB(200, 170, 110), size = 9 },
	}
	for _, pl in planets do
		local planet = part({
			Name = pl.name,
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(pl.size, pl.size, pl.size),
			Position = pl.pos,
			Color = pl.color,
			Material = Enum.Material.Neon,
		}, zone)
		label(planet, pl.name, Vector3.new(0, pl.size / 2 + 2, 0))
	end

	return zone
end

return SpaceExplorerZone
