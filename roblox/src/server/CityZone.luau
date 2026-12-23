-- CityZone.luau
-- GTA-style open city from the app.
-- Buildings, roads, parks. Free to explore.

local CityZone = {}
local PhysicsKit = require(script.Parent.PhysicsKit)

local function part(props, parent)
	return PhysicsKit.makePart(props, parent)
end

function CityZone.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "City"
	zone.Parent = parent

	-- Main road
	part({
		Name = "MainRoad",
		Size = Vector3.new(12, 1, 80),
		Position = Vector3.new(-85, 1, 80),
		Color = Color3.fromRGB(45, 45, 45),
		Material = Enum.Material.Asphalt,
		Anchored = true,
	}, zone)

	-- Buildings
	local colors = { Color3.fromRGB(80, 80, 120), Color3.fromRGB(120, 80, 80), Color3.fromRGB(80, 120, 100) }
	for i = 1, 4 do
		part({
			Name = "Building" .. i,
			Size = Vector3.new(10, 12 + i * 2, 10),
			Position = Vector3.new(-85 + (if i <= 2 then -1 else 1) * (12 + ((i - 1) % 2) * 12), 6 + i, 90), -- two each side of the road
			Color = colors[(i % 3) + 1],
			Material = Enum.Material.Concrete,
			Anchored = true,
		}, zone)
	end

	-- Park
	part({
		Name = "Park",
		Size = Vector3.new(20, 1, 20),
		Position = Vector3.new(-55, 1, 112),
		Color = Color3.fromRGB(60, 140, 60),
		Material = Enum.Material.Grass,
		Anchored = true,
	}, zone)

	return zone
end

return CityZone
