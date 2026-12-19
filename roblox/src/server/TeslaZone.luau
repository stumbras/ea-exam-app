-- TeslaZone.luau
-- Tesla-style EV drive from the app.
-- Charging pads, roads, speed from correct answers.

local TeslaZone = {}
local PhysicsKit = require(script.Parent.PhysicsKit)

local function part(props, parent)
	return PhysicsKit.makePart(props, parent)
end

function TeslaZone.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "TeslaDrive"
	zone.Parent = parent

	part({
		Name = "Road",
		Size = Vector3.new(14, 1, 60),
		Position = Vector3.new(-160, 1, 0),
		Color = Color3.fromRGB(40, 40, 40),
		Material = Enum.Material.Asphalt,
		Anchored = true,
	}, zone)

	local car = PhysicsKit.makeVehicle("Tesla", Vector3.new(-160, 3, -20), zone)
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

return TeslaZone
