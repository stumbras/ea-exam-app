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

	local rocket = part(zone, "StarRocket", Vector3.new(4, 14, 4), v3(field.rocket), Color3.fromRGB(248, 250, 252), Enum.Material.SmoothPlastic)
	rocket.CanCollide = false
	part(zone, "RocketPad", Vector3.new(16, 1, 16), Vector3.new(field.rocket.x, 4.5, field.rocket.z), Color3.fromRGB(239, 68, 68), Enum.Material.Neon)

	local sign = part(zone, "HangarSign", Vector3.new(10, 6, 1), Vector3.new(field.hangar.x, 10, field.hangar.z), Color3.fromRGB(30, 27, 75), Enum.Material.SmoothPlastic)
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
