-- WordTowerZone.luau
-- Climbable floors. Height grows with correct answers.

local WordTowerZone = {}

local function part(props, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

function WordTowerZone.build(parent: Instance, floors: number?)
	local zone = Instance.new("Folder")
	zone.Name = "WordTower"
	zone.Parent = parent

	local n = floors or 5
	for i = 1, n do
		part({
			Name = "Floor" .. i,
			Size = Vector3.new(10, 1, 10),
			Position = Vector3.new(60, i * 4, 100),
			Color = Color3.fromRGB(236, 72, 153),
			Material = Enum.Material.Neon,
		}, zone)
	end

	return zone
end

return WordTowerZone
