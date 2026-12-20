-- Streets.server.luau (build 53, joined grid in build 54)
-- Street furniture for the island's roads: working traffic lights, stop signs, street name
-- signs, a speed sign and lamp posts. Everything is scenery with no collisions (build 55: a car
-- got stuck on a sign pole at the kerb in the Studio drive test).

local folder = Instance.new("Folder")
folder.Name = "Streets"
folder.Parent = workspace

local GROUND = 2
local STEEL = Color3.fromRGB(71, 85, 105)
local BLACK = Color3.fromRGB(15, 23, 42)
local OFF = Color3.fromRGB(51, 65, 85)
local RED = Color3.fromRGB(239, 68, 68)
local AMBER = Color3.fromRGB(250, 204, 21)
local GREEN = Color3.fromRGB(34, 197, 94)

local function block(name, size, pos, color, material, solid)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = folder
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

-- Traffic lights: three lamps on a pole, visible from both sides
local lights = {}
local function trafficLight(x, z, phase)
	block("LightPole", Vector3.new(0.5, 9, 0.5), Vector3.new(x, GROUND + 4.5, z), STEEL, Enum.Material.Metal, false)
	block("LightBox", Vector3.new(1.3, 4, 1.3), Vector3.new(x, GROUND + 9, z), BLACK, Enum.Material.SmoothPlastic, false)
	local lamps = {}
	for i, y in { 10.25, 9, 7.75 } do
		local lamp = block("Lamp", Vector3.new(1.5, 0.95, 0.95), Vector3.new(x, GROUND + y, z), OFF, Enum.Material.Neon, false)
		lamp.Shape = Enum.PartType.Cylinder
		local cross = block("Lamp", Vector3.new(0.95, 0.95, 1.5), Vector3.new(x, GROUND + y, z), OFF, Enum.Material.Neon, false)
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

-- Stop sign: red board on a pole
local function stopSign(x, z)
	block("SignPole", Vector3.new(0.35, 6, 0.35), Vector3.new(x, GROUND + 3, z), STEEL, Enum.Material.Metal, false)
	local board = block("StopSign", Vector3.new(2.6, 2.6, 0.3), Vector3.new(x, GROUND + 6.6, z), RED, Enum.Material.SmoothPlastic, false)
	words(board, "STOP", Color3.new(1, 1, 1))
end

-- Street name: green board on a pole. turned = true makes it face east and west.
local function streetName(x, z, text, turned)
	block("SignPole", Vector3.new(0.35, 7, 0.35), Vector3.new(x, GROUND + 3.5, z), STEEL, Enum.Material.Metal, false)
	local board = block("StreetName", Vector3.new(7, 1.5, 0.3), Vector3.new(x, GROUND + 7.4, z), Color3.fromRGB(21, 128, 61), Enum.Material.SmoothPlastic, false)
	if turned then
		board.CFrame = CFrame.new(board.Position) * CFrame.Angles(0, math.rad(90), 0)
	end
	words(board, text, Color3.new(1, 1, 1))
end

local function lampPost(x, z)
	block("LampPost", Vector3.new(0.4, 10, 0.4), Vector3.new(x, GROUND + 5, z), STEEL, Enum.Material.Metal, false)
	local head = block("LampHead", Vector3.new(1.4, 0.5, 1.4), Vector3.new(x, GROUND + 10.2, z), Color3.fromRGB(254, 249, 195), Enum.Material.Neon, false)
	local glow = Instance.new("PointLight")
	glow.Color = head.Color
	glow.Range = 22
	glow.Brightness = 0.8
	glow.Parent = head
end

-- Junction patch: plain asphalt over a corner or crossing, so lane paint from two streets never
-- crosses and square corners are filled in.
local function junction(x, z, sx, sz)
	block("Junction", Vector3.new(sx or 11.4, 0.2, sz or 11.4), Vector3.new(x, GROUND + 0.14, z), Color3.fromRGB(63, 63, 70), Enum.Material.Asphalt, false)
end

-- Zebra crossing. northSouth = true when the street it crosses runs north to south.
local function crosswalk(x, z, northSouth)
	for i = -3, 3 do
		local size = if northSouth then Vector3.new(0.9, 0.06, 4) else Vector3.new(4, 0.06, 0.9)
		local at = if northSouth then Vector3.new(x + i * 1.5, GROUND + 0.18, z) else Vector3.new(x, GROUND + 0.18, z + i * 1.5)
		block("Crossing", size, at, Color3.fromRGB(250, 250, 250), Enum.Material.SmoothPlastic, false)
	end
end

-- Build 54: corners and crossings of the joined grid
junction(-105.5, -58, 9.4, 11.4)
junction(-105.5, 0, 9.4, 11.4)
junction(-105.5, 54, 9.4, 11.4)
junction(-85, 54, 12.4, 11.4)
junction(-26, 54, 9.4, 11.4)
junction(0, 54)
junction(16, 70)
junction(100, 70)
junction(100, 42)
junction(100, 0)
junction(100, -58)
junction(40, -58)
junction(-40, -58)
junction(-40, -116)
junction(40, -116)

crosswalk(-105.5, 9, true)
crosswalk(-105.5, -9, true)
crosswalk(100, 9, true)
crosswalk(100, -9, true)
crosswalk(0, 45, true)
crosswalk(-49, -58, false)
crosswalk(49, -58, false)
crosswalk(-40, -67, true)
crosswalk(40, -67, true)

-- Where the streets leave the plaza and where they cross
trafficLight(38, 8, 0)
trafficLight(-38, -8, 0)
trafficLight(8, 39, 1)
trafficLight(-34, 44, 1)
trafficLight(108, 8, 0)
trafficLight(-99.5, -10, 1)
trafficLight(-108, -65, 0)
trafficLight(107, -65, 1)
trafficLight(93, 77, 0)
trafficLight(-108, 61, 1)
trafficLight(-47, -65, 1)
trafficLight(47, -65, 0)
trafficLight(23, 63, 1)

stopSign(66, 8)
stopSign(-58, 8)
stopSign(24, 90)
stopSign(-150, 8)
stopSign(-47, -51)
stopSign(33, -38)
stopSign(-93, 34)

streetName(41, -9, "MATH STREET", false)
streetName(-48, 8, "BATTLE AVENUE", false)
streetName(-8, 44, "LAB LANE", true)
streetName(24, 80, "CAREER ROAD", true)
streetName(92.5, -8, "PILOT WAY", false)
streetName(-140, -8, "VOLT ROAD", false)
streetName(-98, -30, "RING ROAD", true)
streetName(107, -30, "RING ROAD", true)
streetName(-70, -66, "SOUTH STREET", false)
streetName(70, -66, "SOUTH STREET", false)
streetName(0, -124, "OCEAN DRIVE", false)
streetName(-50, 63, "NORTH STREET", false)
streetName(60, 78, "SPACE STREET", false)
streetName(-76, 104, "CITY STREET", true)
streetName(-48, -90, "PARK STREET", true)
streetName(48, -90, "PILOT STREET", true)

do
	block("SignPole", Vector3.new(0.35, 6, 0.35), Vector3.new(-45, GROUND + 3, -8), STEEL, Enum.Material.Metal, false)
	local limit = block("SpeedSign", Vector3.new(2.4, 3, 0.3), Vector3.new(-45, GROUND + 6.8, -8), Color3.fromRGB(248, 250, 252), Enum.Material.SmoothPlastic, false)
	words(limit, "SPEED\nLIMIT\n25", BLACK)
end

for _, spot in {
	{ -140, 8 }, { 24, 84 }, { -36, 64 }, { -66, 64 },
	{ -98, -40 }, { -98, 26 }, { 107, -40 }, { 107, 30 }, { -70, -51 }, { 70, -51 },
	{ -20, -124 }, { 20, -124 }, { -47, -90 }, { 47, -90 }, { 50, 78 }, { 80, 78 }, { -77, 72 },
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
