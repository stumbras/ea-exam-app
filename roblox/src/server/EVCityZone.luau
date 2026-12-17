-- EVCityZone.luau
-- Simple EV city road for driving practice.
-- Ticket required via TicketGate.

local EVCityZone = {}

local function part(props, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

function EVCityZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "EVCity"
	zone.Parent = parent

	-- Main road
	part({
		Name = "Road",
		Size = Vector3.new(16, 1, 100),
		Position = Vector3.new(-120, 1, 0),
		Color = Color3.fromRGB(40, 40, 40),
		Material = Enum.Material.Asphalt,
	}, zone)

	-- Lane lines
	for i = -40, 40, 10 do
		part({
			Name = "Lane",
			Size = Vector3.new(0.4, 0.1, 4),
			Position = Vector3.new(-120, 1.6, i),
			Color = Color3.fromRGB(250, 204, 21),
			Material = Enum.Material.Neon,
		}, zone)
	end

	-- Start
	part({
		Name = "Start",
		Size = Vector3.new(12, 1, 8),
		Position = Vector3.new(-120, 1.5, -45),
		Color = Color3.fromRGB(34, 197, 94),
		Material = Enum.Material.Neon,
	}, zone)

	return zone
end

return EVCityZone
