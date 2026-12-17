-- EVCityZone.luau (updated with physics car)
local EVCityZone = {}
local PhysicsKit = require(script.Parent.PhysicsKit)
local CrashSystem = require(script.Parent.CrashSystem)

local function part(props, parent)
	return PhysicsKit.makePart(props, parent)
end

function EVCityZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "EVCity"
	zone.Parent = parent

	part({
		Name = "Road",
		Size = Vector3.new(16, 1, 100),
		Position = Vector3.new(-120, 1, 0),
		Color = Color3.fromRGB(40, 40, 40),
		Material = Enum.Material.Asphalt,
		Anchored = true,
	}, zone)

	for i = -40, 40, 10 do
		part({
			Name = "Lane",
			Size = Vector3.new(0.4, 0.1, 4),
			Position = Vector3.new(-120, 1.6, i),
			Color = Color3.fromRGB(250, 204, 21),
			Material = Enum.Material.Neon,
			Anchored = true,
			CanCollide = false, -- paint only, so driving over it is not a crash
		}, zone)
	end

	part({
		Name = "Start",
		Size = Vector3.new(12, 1, 8),
		Position = Vector3.new(-120, 1.5, -45),
		Color = Color3.fromRGB(34, 197, 94),
		Material = Enum.Material.Neon,
		Anchored = true,
	}, zone)

	-- Physics car
	local car = PhysicsKit.makeVehicle("EVCar", Vector3.new(-120, 3, -40), zone)
	CrashSystem.watch(car)

	-- Crash barriers
	part({
		Name = "BarrierL",
		Size = Vector3.new(1, 3, 100),
		Position = Vector3.new(-129, 2, 0),
		Color = Color3.fromRGB(200, 50, 50),
		Material = Enum.Material.Concrete,
		Anchored = true,
	}, zone)
	part({
		Name = "BarrierR",
		Size = Vector3.new(1, 3, 100),
		Position = Vector3.new(-111, 2, 0),
		Color = Color3.fromRGB(200, 50, 50),
		Material = Enum.Material.Concrete,
		Anchored = true,
	}, zone)

	return zone
end

return EVCityZone
