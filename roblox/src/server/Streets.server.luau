-- Streets.server.luau (build 53; joined grid in build 54; wider streets and knock-down poles in 58)
-- Street furniture for the island's roads: working traffic lights, stop signs, street name
-- signs, a speed sign, lamp posts, junction patches and zebra crossings. Poles do not block a
-- car: a car that hits one at speed knocks it flat, and it stands back up a few seconds later.

local folder = Instance.new("Folder")
folder.Name = "Streets"
folder.Parent = workspace

local RoadGraph = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RoadGraph"))
local GROUND = 2
-- build 110: streets got wider (RoadGraph widths), so every pole is pushed out to the verge,
-- 2.5 studs clear of the edge of whichever road it stood beside
local function verge(x: number, z: number): (number, number)
	return RoadGraph.toVerge(x, z, 2.5)
end
local STEEL = Color3.fromRGB(71, 85, 105)
local BLACK = Color3.fromRGB(15, 23, 42)
local OFF = Color3.fromRGB(51, 65, 85)
local RED = Color3.fromRGB(239, 68, 68)
local AMBER = Color3.fromRGB(250, 204, 21)
local GREEN = Color3.fromRGB(34, 197, 94)
local WHITE = Color3.fromRGB(250, 250, 250)
local ASPHALT = Color3.fromRGB(63, 63, 70)

local function block(parent, name, size, pos, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function words(part, text, color)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(300, 100)
		gui.Parent = part
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.TextColor3 = color
		label.Text = text
		label.Parent = gui
	end
end

-- One piece of street furniture: a pole plus whatever hangs on it. A car at speed knocks it over.
local function furniture(name, pole)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = folder
	pole.Parent = model
	local down = false
	pole.Touched:Connect(function(hit)
		if down then
			return
		end
		local car = hit:FindFirstAncestor("CityCar")
		local chassis = car and car:FindFirstChild("Chassis")
		if not chassis or not chassis:IsA("BasePart") then
			return
		end
		local v = chassis.AssemblyLinearVelocity
		if v.Magnitude < 10 then
			return
		end
		down = true
		local home = {}
		local welds = {}
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				home[part] = part.CFrame
				if part ~= pole then
					local weld = Instance.new("WeldConstraint")
					weld.Part0 = pole
					weld.Part1 = part
					weld.Parent = pole
					table.insert(welds, weld)
				end
			end
		end
		pcall(function()
			pole.CollisionGroup = "Helpers" -- the group cars pass through (CityCars.server.luau)
		end)
		pole.CanCollide = true
		for part in home do
			part.Anchored = false
		end
		pole.AssemblyLinearVelocity = v * 0.7 + Vector3.new(0, 16, 0)
		pole.AssemblyAngularVelocity = Vector3.new(v.Z, 0, -v.X) * 0.12
		task.delay(7, function()
			for _, weld in welds do
				weld:Destroy()
			end
			pole.CanCollide = false
			for part, cf in home do
				part.Anchored = true
				part.CFrame = cf
			end
			down = false
		end)
	end)
	return model
end

-- Traffic lights: three lamps on a pole, visible from both sides
local lights = {}
local function trafficLight(x, z, phase)
	x, z = verge(x, z)
	local pole = block(nil, "LightPole", Vector3.new(0.5, 9, 0.5), Vector3.new(x, GROUND + 4.5, z), STEEL, Enum.Material.Metal)
	local model = furniture("TrafficLight", pole)
	block(model, "LightBox", Vector3.new(1.3, 4, 1.3), Vector3.new(x, GROUND + 9, z), BLACK, Enum.Material.SmoothPlastic)
	local lamps = {}
	for i, y in { 10.25, 9, 7.75 } do
		local lamp = block(model, "Lamp", Vector3.new(1.5, 0.95, 0.95), Vector3.new(x, GROUND + y, z), OFF, Enum.Material.Neon)
		lamp.Shape = Enum.PartType.Cylinder
		local cross = block(model, "Lamp", Vector3.new(0.95, 0.95, 1.5), Vector3.new(x, GROUND + y, z), OFF, Enum.Material.Neon)
		lamps[i] = { lamp, cross }
	end
	table.insert(lights, { lamps = lamps, phase = phase })
end

local function show(light, which)
	local colors = { RED, AMBER, GREEN }
	for i, pair in light.lamps do
		for _, lamp in pair do
			lamp.Color = if i == which then colors[i] else OFF
		end
	end
end

local function stopSign(x, z)
	x, z = verge(x, z)
	local pole = block(nil, "SignPole", Vector3.new(0.35, 6, 0.35), Vector3.new(x, GROUND + 3, z), STEEL, Enum.Material.Metal)
	local model = furniture("StopSignPost", pole)
	local board = block(model, "StopSign", Vector3.new(2.6, 2.6, 0.3), Vector3.new(x, GROUND + 6.6, z), RED, Enum.Material.SmoothPlastic)
	words(board, "STOP", Color3.new(1, 1, 1))
end

-- Street name: green board on a pole. turned = true makes it face east and west.
local function streetName(x, z, text, turned)
	x, z = verge(x, z)
	local pole = block(nil, "SignPole", Vector3.new(0.35, 7, 0.35), Vector3.new(x, GROUND + 3.5, z), STEEL, Enum.Material.Metal)
	local model = furniture("StreetNamePost", pole)
	local board = block(model, "StreetName", Vector3.new(7, 1.5, 0.3), Vector3.new(x, GROUND + 7.4, z), Color3.fromRGB(21, 128, 61), Enum.Material.SmoothPlastic)
	if turned then
		board.CFrame = CFrame.new(board.Position) * CFrame.Angles(0, math.rad(90), 0)
	end
	words(board, text, Color3.new(1, 1, 1))
end

local function lampPost(x, z)
	x, z = verge(x, z)
	local pole = block(nil, "LampPost", Vector3.new(0.4, 10, 0.4), Vector3.new(x, GROUND + 5, z), STEEL, Enum.Material.Metal)
	local model = furniture("StreetLamp", pole)
	local head = block(model, "LampHead", Vector3.new(1.4, 0.5, 1.4), Vector3.new(x, GROUND + 10.2, z), Color3.fromRGB(254, 249, 195), Enum.Material.Neon)
	local glow = Instance.new("PointLight")
	glow.Color = head.Color
	glow.Range = 22
	glow.Brightness = 0.8
	glow.Parent = head
end

-- Junction patch: plain asphalt over a corner or crossing, so lane paint from two streets never
-- crosses and square corners are filled in.
local function junction(x, z, sx, sz)
	-- build 110: as wide as the widest street through this corner in each direction
	for _, st in RoadGraph.STREETS do
		local w = (st[5] or 16) + 0.4
		if st[1] == st[3] and math.abs(st[1] - x) < 1 and z >= math.min(st[2], st[4]) - 1 and z <= math.max(st[2], st[4]) + 1 then
			sx = math.max(sx or 16.4, w)
		elseif st[2] == st[4] and math.abs(st[2] - z) < 1 and x >= math.min(st[1], st[3]) - 1 and x <= math.max(st[1], st[3]) + 1 then
			sz = math.max(sz or 16.4, w)
		end
	end
	block(folder, "Junction", Vector3.new(sx or 16.4, 0.2, sz or 16.4), Vector3.new(x, GROUND + 0.14, z), ASPHALT, Enum.Material.Asphalt)
end

-- Zebra crossing. northSouth = true when the street it crosses runs north to south. n stripes each side.
local function crosswalk(x, z, northSouth, n)
	for i = -n, n do
		local size = if northSouth then Vector3.new(0.9, 0.06, 4) else Vector3.new(4, 0.06, 0.9)
		local at = if northSouth then Vector3.new(x + i * 1.5, GROUND + 0.18, z) else Vector3.new(x, GROUND + 0.18, z + i * 1.5)
		block(folder, "Crossing", size, at, WHITE, Enum.Material.SmoothPlastic)
	end
end

junction(-141, -58)
junction(-141, 0)
junction(-141, 60)
junction(-85, 57, 12.4, 22.4)
junction(-26, 54, 9.4, 14.4)
junction(0, 54, 16.4, 14.4)
junction(20, 70)
junction(98, 70)
junction(98, 42)
junction(98, 0)
junction(98, -58)
junction(42, -58)
junction(-42, -58)
junction(-42, -116)
junction(42, -116)
junction(-125, -116)
junction(98, -116)
junction(-125, -58)

crosswalk(-141, 11, true, 4)
crosswalk(-141, -11, true, 4)
crosswalk(98, 11, true, 4)
crosswalk(98, -11, true, 4)
crosswalk(0, 43, true, 4)
crosswalk(-54, -58, false, 4)
crosswalk(54, -58, false, 4)
crosswalk(-42, -70, true, 4)
crosswalk(42, -70, true, 4)

trafficLight(38, 10.5, 0)
trafficLight(-38, -10.5, 0)
trafficLight(10.5, 39, 1)
trafficLight(-34, 44, 1)
trafficLight(108.5, 10.5, 0)
trafficLight(-151.5, 10.5, 1)
trafficLight(-152, -68, 0)
trafficLight(108.5, -68, 1)
trafficLight(87, 80.5, 0)
trafficLight(-152, 70.5, 1)
trafficLight(-52.5, -68, 1)
trafficLight(52.5, -68, 0)
trafficLight(30.5, 59.5, 1)

stopSign(66, 10.5)
stopSign(-58, 10.5)
stopSign(30.5, 88)
stopSign(-52, -47)
stopSign(31, -38)

streetName(41, -10.5, "MATH STREET", false)
streetName(-48, 10.5, "BATTLE AVENUE", false)
streetName(-10.5, 45, "LAB LANE", true)
streetName(30.5, 83, "CAREER ROAD", true)
streetName(108.5, -10.5, "PILOT WAY", false)
streetName(-127.5, -10.5, "VOLT ROAD", false) -- build 110: east side, the west verge is the Volt Drive track
streetName(-151.5, -30, "RING ROAD", true)
streetName(108.5, -30, "RING ROAD", true)
streetName(-80, -68.5, "SOUTH STREET", false)
streetName(72, -68.5, "SOUTH STREET", false)
streetName(-14, -126.5, "OCEAN DRIVE", false) -- build 84: moved off the road south to Florida
streetName(-50, 63.5, "NORTH STREET", false)
streetName(-115, 70.5, "NORTH STREET", false)
streetName(60, 80.5, "SPACE STREET", false)
streetName(-76, 104, "CITY STREET", true)
streetName(-52.5, -80, "PARK STREET", true)
streetName(-135.5, -90, "HARBOR STREET", true)
streetName(-80, -126.5, "OCEAN DRIVE", false)
streetName(70, -126.5, "OCEAN DRIVE", false)
streetName(122, -126.5, "OCEAN DRIVE", false)
streetName(52.5, -75, "PILOT STREET", true)

do
	local pole = block(nil, "SignPole", Vector3.new(0.35, 6, 0.35), Vector3.new(-62, GROUND + 3, -18), STEEL, Enum.Material.Metal) -- build 89: off the car park exit
	local model = furniture("SpeedSignPost", pole)
	local limit = block(model, "SpeedSign", Vector3.new(2.4, 3, 0.3), Vector3.new(-62, GROUND + 6.8, -18), Color3.fromRGB(248, 250, 252), Enum.Material.SmoothPlastic)
	words(limit, "SPEED\nLIMIT\n25", BLACK)
end

for _, spot in {
	{ -36.5, 64 }, { -53.5, 64 }, { -151.5, -40 }, { -151.5, 30 }, { 108.5, -34 }, { 108.5, 30 },
	{ -100, -47.5 }, { 72, -47.5 }, { -20, -126.5 }, { 20, -126.5 }, { -110, -126.5 }, { -60, -126.5 }, { 60, -126.5 }, { 108.5, -76 },
	{ 50, 80.5 }, { -77, 76 }, { -110, 71 },
} do
	lampPost(spot[1], spot[2])
end

-- The lights really change: green 6 s, amber 2 s, red 6 s. Two groups take turns.
for _, light in lights do
	show(light, if light.phase == 0 then 3 else 1)
end
task.spawn(function()
	while true do
		for step = 0, 3 do
			for _, light in lights do
				local turn = (step + light.phase * 2) % 4
				-- 0 green, 1 amber, 2 red, 3 red
				show(light, if turn == 0 then 3 elseif turn == 1 then 2 else 1)
			end
			task.wait(if step % 2 == 0 then 6 else 2)
		end
	end
end)
