-- SkyPilotZone.luau
-- Flying game from the app: takeoff, rings, landing.
-- Ticket required.

local SkyPilotZone = {}
local PhysicsKit = require(script.Parent.PhysicsKit)

local function part(props, parent)
	return PhysicsKit.makePart(props, parent)
end

function SkyPilotZone.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "SkyPilot"
	zone.Parent = parent

	-- Runway
	part({
		Name = "Runway",
		Size = Vector3.new(20, 1, 80),
		Position = Vector3.new(160, 1, 0),
		Color = Color3.fromRGB(50, 50, 50),
		Material = Enum.Material.Asphalt,
		Anchored = true,
	}, zone)

	-- Plane (simple)
	local plane = PhysicsKit.makeVehicle("Plane", Vector3.new(160, 3, -30), zone)
	plane.PrimaryPart.Color = Color3.fromRGB(200, 50, 50)

	-- Rings
	for i = 1, 5 do
		local ring = part({
			Name = "Ring" .. i,
			Size = Vector3.new(12, 12, 2),
			Position = Vector3.new(160 + i * 15, 8 + i * 2, 10),
			Color = Color3.fromRGB(34, 197, 94),
			Material = Enum.Material.Neon,
			Anchored = true,
			Transparency = 0.5,
		}, zone)
	end

	part({
		Name = "StartPad",
		Size = Vector3.new(10, 1, 10),
		Position = Vector3.new(160, 1.5, -40),
		Color = Color3.fromRGB(250, 204, 21),
		Material = Enum.Material.Neon,
		Anchored = true,
	}, zone)

	return zone
end

return SkyPilotZone
