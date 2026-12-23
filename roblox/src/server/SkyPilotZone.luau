-- SkyPilotZone.luau
-- Airport island, rings, and the far island. Planes are spawned per flight.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Flight = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Flight"))

local SkyPilotZone = {}

local function v3(p): Vector3
	return Vector3.new(p.x, p.y, p.z)
end

local function part(parent: Instance, name: string, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = pos
	p.Anchored = true
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

function SkyPilotZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "SkyPilot"
	zone.Parent = parent

	local field = Flight.field
	part(zone, "Island", Vector3.new(120, 4, 80), Vector3.new(170, 2, 0), Color3.fromRGB(34, 197, 94), Enum.Material.Grass)
	part(zone, "Runway", Vector3.new(110, 1, 18), Vector3.new(185, 4.2, 0), Color3.fromRGB(71, 85, 105), Enum.Material.Asphalt)
	part(zone, "Water", Vector3.new(240, 2, 140), Vector3.new(360, 0.5, 0), Color3.fromRGB(56, 189, 248), Enum.Material.SmoothPlastic).CanCollide = false
	part(zone, "FarIsland", Vector3.new(70, 4, 50), Vector3.new(535, 2, 0), Color3.fromRGB(22, 163, 74), Enum.Material.Grass)
	part(zone, "FarRunway", Vector3.new(60, 1, 16), Vector3.new(535, 4.2, 0), Color3.fromRGB(71, 85, 105), Enum.Material.Asphalt)

	for i, ring in field.rings do
		local p = part(zone, "Ring" .. tostring(i), Vector3.new(16, 16, 2), v3(ring), Color3.fromRGB(250, 204, 21), Enum.Material.Neon)
		p.CanCollide = false
		p.Transparency = 0.35
	end

	-- Build 44: a real little airport instead of bare blocks.
	local white = Color3.fromRGB(248, 250, 252)
	local steel = Color3.fromRGB(100, 116, 139)
	local red = Color3.fromRGB(220, 38, 38)
	local navy = Color3.fromRGB(30, 27, 75)
	local smooth = Enum.Material.SmoothPlastic
	local function prop(name, size, pos, color, material)
		local p = part(zone, name, size, pos, color, material)
		p.CanCollide = false
		return p
	end

	-- Runway paint and lights
	for x = 136, 234, 10 do
		prop("CenterDash", Vector3.new(5, 0.1, 0.6), Vector3.new(x, 4.76, 0), white, smooth)
		for _, z in { -9.6, 9.6 } do
			local lamp = prop("RunwayLight", Vector3.new(0.7, 0.7, 0.7), Vector3.new(x, 4.9, z), Color3.fromRGB(125, 211, 252), Enum.Material.Neon)
			lamp.Shape = Enum.PartType.Ball
		end
	end
	for _, x in { 133, 237 } do
		for z = -7, 7, 2.8 do
			prop("Threshold", Vector3.new(5, 0.1, 1.2), Vector3.new(x, 4.76, z), white, smooth)
		end
	end
	prop("Apron", Vector3.new(34, 0.2, 14), Vector3.new(150, 4.12, -17), Color3.fromRGB(148, 163, 184), Enum.Material.Concrete)

	-- Hangar, open towards the runway, with a plane parked inside
	local hx, hz = field.hangar.x, field.hangar.z
	part(zone, "HangarBack", Vector3.new(24, 12, 1), Vector3.new(hx, 10, hz - 8), steel, Enum.Material.Metal)
	part(zone, "HangarSideL", Vector3.new(1, 12, 16), Vector3.new(hx - 11.5, 10, hz), steel, Enum.Material.Metal)
	part(zone, "HangarSideR", Vector3.new(1, 12, 16), Vector3.new(hx + 11.5, 10, hz), steel, Enum.Material.Metal)
	prop("HangarRoof", Vector3.new(26, 1, 18), Vector3.new(hx, 16.5, hz), red, Enum.Material.Metal)
	prop("ParkedBody", Vector3.new(3, 2, 10), Vector3.new(hx, 6.3, hz), Color3.fromRGB(56, 189, 248), smooth)
	prop("ParkedWing", Vector3.new(14, 0.4, 3), Vector3.new(hx, 6.6, hz + 0.5), white, smooth)
	prop("ParkedTail", Vector3.new(0.4, 2.4, 1.8), Vector3.new(hx, 8, hz - 4.2), white, smooth)
	prop("ParkedStabilizer", Vector3.new(5, 0.3, 1.6), Vector3.new(hx, 7, hz - 4.2), white, smooth)
	prop("ParkedNose", Vector3.new(2.6, 2.6, 2.6), Vector3.new(hx, 6.3, hz + 5), Color3.fromRGB(250, 204, 21), smooth).Shape = Enum.PartType.Ball

	-- Control tower with a glass cab and a red beacon
	local tx, tz = 124, 26
	part(zone, "TowerShaft", Vector3.new(5, 22, 5), Vector3.new(tx, 15, tz), white, Enum.Material.Concrete)
	local cab = prop("TowerCab", Vector3.new(9, 4.5, 9), Vector3.new(tx, 28.2, tz), Color3.fromRGB(125, 211, 252), Enum.Material.Glass)
	cab.Transparency = 0.35
	prop("TowerDeck", Vector3.new(10, 0.6, 10), Vector3.new(tx, 25.7, tz), steel, Enum.Material.Metal)
	prop("TowerRoof", Vector3.new(10, 0.6, 10), Vector3.new(tx, 30.7, tz), steel, Enum.Material.Metal)
	local beacon = prop("TowerBeacon", Vector3.new(1.4, 1.4, 1.4), Vector3.new(tx, 31.8, tz), red, Enum.Material.Neon)
	beacon.Shape = Enum.PartType.Ball
	local beaconLight = Instance.new("PointLight")
	beaconLight.Color = red
	beaconLight.Range = 20
	beaconLight.Parent = beacon

	-- Windsock
	prop("WindsockPole", Vector3.new(0.4, 9, 0.4), Vector3.new(140, 8.6, 17), white, Enum.Material.Metal)
	prop("Windsock", Vector3.new(4, 1.2, 1.2), Vector3.new(142.2, 12.6, 17), Color3.fromRGB(249, 115, 22), Enum.Material.Fabric)

	-- Rocket: a body that still lifts off for the rocket mission, with a nose, fins and a
	-- launch tower. The nose and fins are welded to the body so they fly with it.
	local rocket = part(zone, "StarRocket", Vector3.new(4, 14, 4), v3(field.rocket), white, smooth)
	rocket.CanCollide = false
	local function onRocket(name, size, offset, color, material, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material
		p.CanCollide = false
		p.Massless = true
		p.Anchored = false
		if shape then
			p.Shape = shape
		end
		p.CFrame = rocket.CFrame * offset
		p.Parent = zone
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = rocket
		weld.Part1 = p
		weld.Parent = rocket
		return p
	end
	onRocket("RocketNose", Vector3.new(4, 4, 4), CFrame.new(0, 7.6, 0), red, smooth, Enum.PartType.Ball)
	onRocket("RocketBand", Vector3.new(4.1, 1.2, 4.1), CFrame.new(0, 2.5, 0), navy, smooth)
	onRocket("RocketWindow", Vector3.new(1.6, 1.6, 0.3), CFrame.new(0, 4.6, -2), Color3.fromRGB(125, 211, 252), Enum.Material.Neon)
	for _, off in { Vector3.new(2.8, -5.6, 0), Vector3.new(-2.8, -5.6, 0), Vector3.new(0, -5.6, 2.8), Vector3.new(0, -5.6, -2.8) } do
		onRocket("RocketFin", if off.X ~= 0 then Vector3.new(2, 3.2, 0.5) else Vector3.new(0.5, 3.2, 2), CFrame.new(off), red, smooth)
	end
	part(zone, "RocketPad", Vector3.new(16, 1, 16), Vector3.new(field.rocket.x, 4.5, field.rocket.z), Color3.fromRGB(71, 85, 105), Enum.Material.Concrete)
	prop("LaunchTower", Vector3.new(2, 18, 2), Vector3.new(field.rocket.x - 5.5, 14, field.rocket.z), steel, Enum.Material.Metal)
	prop("LaunchArm", Vector3.new(3.5, 0.6, 1), Vector3.new(field.rocket.x - 3.4, 18, field.rocket.z), steel, Enum.Material.Metal)

	local sign = part(zone, "HangarSign", Vector3.new(24, 3, 0.6), Vector3.new(hx, 14.6, hz + 8.2), navy, smooth)
	sign.CanCollide = false
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Back
	face.CanvasSize = Vector2.new(800, 100)
	face.Parent = sign
	local faceText = Instance.new("TextLabel")
	faceText.Size = UDim2.fromScale(1, 1)
	faceText.BackgroundTransparency = 1
	faceText.Font = Enum.Font.FredokaOne
	faceText.TextScaled = true
	faceText.TextColor3 = Color3.fromRGB(250, 204, 21)
	faceText.Text = "SKY PILOT AIRPORT"
	faceText.Parent = face
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(180, 50)
	gui.StudsOffset = Vector3.new(0, 5, 0)
	gui.MaxDistance = 120
	gui.Parent = sign
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextColor3 = Color3.fromRGB(250, 204, 21)
	text.Text = "Sky Pilot"
	text.Parent = gui

	return zone
end

return SkyPilotZone
