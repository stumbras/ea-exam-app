-- PhysicsKit.luau
-- Helpers for realistic physics parts: vehicles, debris, crash.

local PhysicsKit = {}

function PhysicsKit.makePart(props, parent)
	local p = Instance.new("Part")
	p.Anchored = props.Anchored ~= false
	p.CanCollide = props.CanCollide ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		if k ~= "Anchored" and k ~= "CanCollide" then
			(p :: any)[k] = v
		end
	end
	p.Parent = parent
	return p
end

function PhysicsKit.makeVehicle(name, position, parent)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent

	local body = PhysicsKit.makePart({
		Name = "Body",
		Size = Vector3.new(6, 2, 10),
		Position = position,
		Color = Color3.fromRGB(30, 100, 200),
		Material = Enum.Material.SmoothPlastic,
		Anchored = false,
	}, model)

	local seat = Instance.new("VehicleSeat")
	seat.Size = Vector3.new(2, 1, 2)
	seat.Position = position + Vector3.new(0, 1.5, 0)
	seat.MaxSpeed = 40
	seat.Torque = 20
	seat.Parent = model

	-- Weld seat to body
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = body
	weld.Part1 = seat
	weld.Parent = body

	model.PrimaryPart = body
	return model
end

function PhysicsKit.debris(position, count, parent)
	for _ = 1, count do
		local d = PhysicsKit.makePart({
			Name = "Debris",
			Size = Vector3.new(1, 1, 1),
			Position = position + Vector3.new(math.random(-3, 3), 2, math.random(-3, 3)),
			Color = Color3.fromRGB(80, 80, 80),
			Material = Enum.Material.Metal,
			Anchored = false,
		}, parent)
		d.AssemblyLinearVelocity = Vector3.new(math.random(-20, 20), math.random(10, 30), math.random(-20, 20))
		-- Clean up so crash debris does not pile up forever.
		game:GetService("Debris"):AddItem(d, 5)
	end
end

return PhysicsKit
