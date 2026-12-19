-- VoltDriveZone.luau
-- Electric car drive from the app (generic "Volt Racer", no brand names).
-- Charging pads, roads, speed from correct answers.

local VoltDriveZone = {}
local PhysicsKit = require(script.Parent.PhysicsKit)

local function part(props, parent)
	return PhysicsKit.makePart(props, parent)
end

function VoltDriveZone.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "VoltDrive"
	zone.Parent = parent

	part({
		Name = "Road",
		Size = Vector3.new(14, 1, 60),
		Position = Vector3.new(-160, 1, 0),
		Color = Color3.fromRGB(40, 40, 40),
		Material = Enum.Material.Asphalt,
		Anchored = true,
	}, zone)

	local car = PhysicsKit.makeVehicle("Volt Racer", Vector3.new(-160, 3, -20), zone)
	car.PrimaryPart.Color = Color3.fromRGB(200, 200, 210)

	-- Charging pad
	part({
		Name = "ChargePad",
		Size = Vector3.new(8, 1, 8),
		Position = Vector3.new(-160, 1.5, 20),
		Color = Color3.fromRGB(34, 197, 94),
		Material = Enum.Material.Neon,
		Anchored = true,
	}, zone)

	return zone
end

return VoltDriveZone
