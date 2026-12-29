-- Landmarks.server.luau (build 113)
-- Builds the 32 real-place landmarks from shared/Landmarks and runs discovery: walk up to one (no
-- button, so phones and computers are the same) and you discover it: the fact, +1 ticket and a stamp
-- (Stamp_lm_<id>, saved by Main.server.luau). Find all 8 in a state for the Expert bonus (+5).
-- A sign over each one shows its name from far away; a "Read again" prompt repeats the fact.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Landmarks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Landmarks"))

workspace:WaitForChild("GeniusAcademy", 60)

local GROUND = 2
local smooth = Enum.Material.SmoothPlastic
local folder = Instance.new("Folder")
folder.Name = "Landmarks"
folder.Parent = workspace

local function C(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- one part in the landmark's own frame (origin on the ground, facing -Z)
type Maker = (string, Vector3, CFrame, Color3, Enum.Material?, Enum.PartType?, boolean?) -> Part
local function maker(model: Model, origin: CFrame): Maker
	return function(name, size, cf, color, material, shape, solid)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = solid ~= false
		p.Size = size
		p.CFrame = origin * cf
		p.Color = color
		p.Material = material or smooth
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
end
local CYL = Enum.PartType.Cylinder
local BALL = Enum.PartType.Ball
local UP = CFrame.Angles(0, 0, math.rad(90)) -- turns a cylinder upright
local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end

local BUILD: { [string]: (Maker) -> number } = {} -- returns the height for the sign
BUILD.rocket = function(m)
	m("LaunchPad", Vector3.new(16, 1, 16), at(0, 0.5, 0), C(120, 120, 118), Enum.Material.Concrete)
	m("Tower", Vector3.new(3, 30, 3), at(6, 16, 0), C(176, 70, 52), Enum.Material.Metal)
	for y = 6, 26, 5 do
		m("TowerArm", Vector3.new(4, 0.5, 1), at(3.5, y, 0), C(176, 70, 52), Enum.Material.Metal)
	end
	m("RocketBody", Vector3.new(24, 3.6, 3.6), at(0, 13, 0) * UP, C(240, 240, 236), smooth, CYL)
	m("RocketBand", Vector3.new(1, 3.7, 3.7), at(0, 20, 0) * UP, C(40, 40, 44), smooth, CYL)
	m("RocketNose", Vector3.new(3.6, 3.6, 3.6), at(0, 25.5, 0), C(240, 240, 236), smooth, BALL)
	for _, a in { 0, 90, 180, 270 } do
		m("RocketFin", Vector3.new(0.4, 4, 2.4), CFrame.Angles(0, math.rad(a), 0) * at(0, 3, 2.6), C(40, 40, 44))
	end
	m("FlameTrench", Vector3.new(6, 0.2, 6), at(0, 1.05, 0), C(60, 58, 56), Enum.Material.Slate, nil, false)
	return 30
end
BUILD.buoy = function(m)
	m("BuoyBase", Vector3.new(1, 7, 7), at(0, 0.5, 0) * UP, C(200, 196, 186), Enum.Material.Concrete, CYL)
	local bands = { C(200, 40, 36), C(30, 30, 30), C(240, 200, 60), C(200, 40, 36), C(30, 30, 30) }
	for i, col in bands do
		m("BuoyBand", Vector3.new(2, 6 - i * 0.6, 6 - i * 0.6), at(0, i * 2, 0) * UP, col, smooth, CYL)
	end
	m("BuoyTop", Vector3.new(2, 2, 2), at(0, 11.5, 0), C(240, 200, 60), smooth, BALL)
	return 13
end
BUILD.manatee = function(m)
	m("PoolRim", Vector3.new(16, 1, 12), at(0, 0.5, 0), C(200, 190, 170), Enum.Material.Concrete)
	local water = m("Water", Vector3.new(14, 0.4, 10), at(0, 1.1, 0), C(60, 140, 160), Enum.Material.Glass, nil, false)
	water.Transparency = 0.25
	for i, x in { -3.5, 3.5 } do
		m("Manatee", Vector3.new(5.5, 2, 2.4), at(x, 1.4, i == 1 and -1.5 or 1.5) * CFrame.Angles(0, math.rad(i * 30), 0), C(122, 124, 128), smooth, BALL, false)
		m("MantateeTail", Vector3.new(0.4, 1.6, 2.4), at(x + (i == 1 and 2.8 or -2.8), 1.4, i == 1 and -1.5 or 1.5) * CFrame.Angles(0, math.rad(90 + i * 30), 0), C(110, 112, 116), smooth, nil, false)
	end
	for k = -2, 2 do
		m("SeaGrass", Vector3.new(0.2, 1.6, 0.6), at(k * 2.4, 1.8, 4), C(70, 130, 70), Enum.Material.Grass, nil, false)
	end
	return 5
end
BUILD.flamingo = function(m)
	m("Pond", Vector3.new(0.4, 12, 12), at(0, 0.2, 0) * UP, C(90, 150, 160), Enum.Material.Glass, CYL, false).Transparency = 0.3
	for i, p in { { -2.5, -1 }, { 1.5, 1.5 }, { 3, -2.5 } } do
		local x, z = p[1], p[2]
		local pink = C(240, 140, 150)
		m("FlamingoLeg", Vector3.new(0.2, 3.4, 0.2), at(x, 1.9, z), C(220, 120, 120), smooth, nil, false)
		m("FlamingoBody", Vector3.new(2.2, 1.4, 1.2), at(x, 4, z) * CFrame.Angles(0, math.rad(i * 70), 0), pink, smooth, BALL, false)
		m("FlamingoNeck", Vector3.new(0.3, 2.2, 0.3), at(x + 0.6, 5.4, z), pink, smooth, nil, false)
		m("FlamingoHead", Vector3.new(0.7, 0.6, 0.6), at(x + 0.6, 6.6, z), pink, smooth, BALL, false)
		m("FlamingoBeak", Vector3.new(0.6, 0.25, 0.25), at(x + 1.1, 6.5, z), C(40, 40, 40), smooth, nil, false)
	end
	return 8
end
BUILD.reef = function(m)
	m("TankBase", Vector3.new(14, 1.5, 6), at(0, 0.75, 0), C(70, 80, 90), smooth)
	local glass = m("TankGlass", Vector3.new(14, 6, 6), at(0, 4.5, 0), C(80, 170, 200), Enum.Material.Glass, nil, true)
	glass.Transparency = 0.6
	local coral = { C(236, 120, 100), C(240, 180, 90), C(170, 110, 180), C(240, 220, 200), C(90, 170, 140) }
	for k = 1, 9 do
		local x = -6 + k * 1.3
		m("Coral", Vector3.new(0.8, 1 + (k % 3), 0.8), at(x, 2 + (k % 3) / 2, (k % 2) * 1.6 - 0.8), coral[k % #coral + 1], smooth, BALL, false)
	end
	for k = 1, 4 do
		m("Fish", Vector3.new(0.9, 0.5, 0.3), at(-5 + k * 2.2, 4 + (k % 2), 0.5), if k % 2 == 0 then C(250, 170, 60) else C(80, 150, 230), smooth, nil, false)
	end
	return 9
end
BUILD.hurricane = function(m)
	m("Hut", Vector3.new(8, 6, 6), at(0, 3, 0), C(230, 226, 214), Enum.Material.Concrete)
	m("Shutters", Vector3.new(6, 3, 0.3), at(0, 3.5, -3.1), C(110, 120, 130), Enum.Material.DiamondPlate)
	m("MastWind", Vector3.new(0.3, 10, 0.3), at(3.5, 11, 0), C(90, 90, 96), Enum.Material.Metal)
	m("WindSock", Vector3.new(0.8, 0.8, 3), at(3.5, 15.5, -1.5), C(240, 120, 50), Enum.Material.Fabric, nil, false)
	-- a spiral storm map on the roof
	for k = 0, 11 do
		local a = k * 0.7
		local r = 0.6 + k * 0.25
		m("StormArm", Vector3.new(1, 0.15, 1), at(-1 + math.cos(a) * r, 6.1, math.sin(a) * r), C(240, 240, 240), smooth, nil, false)
	end
	return 9
end
BUILD.fort = function(m)
	local stone = C(214, 200, 168)
	m("FortWall", Vector3.new(16, 6, 2), at(0, 3, 0), stone, Enum.Material.Cobblestone)
	for x = -7, 7, 2 do
		m("Battlement", Vector3.new(1, 1.2, 2), at(x, 6.6, 0), stone, Enum.Material.Cobblestone)
	end
	m("Turret", Vector3.new(8, 4, 4), at(8, 4, 0) * UP, stone, Enum.Material.Cobblestone, CYL)
	m("Cannon", Vector3.new(0.9, 0.9, 3.4), at(-2, 7.6, -1), C(40, 40, 42), Enum.Material.Metal, CYL, false).CFrame *= CFrame.Angles(0, math.rad(90), 0)
	m("Flag", Vector3.new(0.1, 1.6, 2.4), at(8, 10, 1.2), C(220, 190, 60), Enum.Material.Fabric, nil, false)
	m("FlagPole", Vector3.new(0.2, 4, 0.2), at(8, 8, 0), C(90, 80, 70), Enum.Material.Wood, nil, false)
	return 11
end
BUILD.pie = function(m)
	m("Stand", Vector3.new(7, 3, 3), at(0, 1.5, 0), C(240, 236, 220), Enum.Material.WoodPlanks)
	m("Awning", Vector3.new(8, 0.3, 4), at(0, 6, -0.5), C(150, 200, 90), Enum.Material.Fabric)
	for _, x in { -3.6, 3.6 } do
		m("AwningPole", Vector3.new(0.3, 3, 0.3), at(x, 4.5, -2), C(240, 240, 240), smooth, nil, false)
	end
	m("Pie", Vector3.new(0.5, 3, 3), at(0, 3.3, 0) * UP, C(236, 230, 170), smooth, CYL, false)
	m("PieCrust", Vector3.new(0.4, 3.3, 3.3), at(0, 3.15, 0) * UP, C(196, 150, 90), smooth, CYL, false)
	for x = -1, 1 do
		m("Lime", Vector3.new(0.7, 0.7, 0.7), at(x * 2.6, 3.4, 0.8), C(150, 200, 70), smooth, BALL, false)
	end
	return 8
end
BUILD.cablecar = function(m)
	for _, x in { -1.6, 1.6 } do
		m("Rail", Vector3.new(0.3, 0.2, 24), at(x, 0.1, 0), C(120, 120, 124), Enum.Material.Metal, nil, false)
	end
	m("CableSlot", Vector3.new(0.2, 0.05, 24), at(0, 0.12, 0), C(30, 30, 30), smooth, nil, false)
	m("CarBody", Vector3.new(5, 4, 12), at(0, 3, 0), C(176, 40, 40), Enum.Material.Wood)
	m("CarTrim", Vector3.new(5.1, 0.6, 12.1), at(0, 3.6, 0), C(240, 214, 140), Enum.Material.Wood)
	m("CarRoof", Vector3.new(5.6, 0.5, 13), at(0, 6.4, 0), C(230, 226, 214), smooth)
	for _, x in { -2.55, 2.55 } do
		local w = m("Windows", Vector3.new(0.1, 1.4, 9), at(x, 4.6, 0), C(40, 50, 60), Enum.Material.Glass, nil, false)
		w.Transparency = 0.3
		for z = -4, 4, 2.5 do
			m("Pole", Vector3.new(0.15, 1.6, 0.15), at(x * 1.04, 5.4, z), C(200, 170, 80), Enum.Material.Metal, nil, false)
		end
	end
	return 9
end
BUILD.bell = function(m)
	m("Post", Vector3.new(0.4, 9, 0.4), at(0, 4.5, 0), C(120, 110, 90), Enum.Material.Metal)
	m("Crook", Vector3.new(0.4, 0.4, 3), at(0, 9, -1.3), C(120, 110, 90), Enum.Material.Metal, nil, false)
	m("Bell", Vector3.new(1.6, 1.8, 1.6), at(0, 7.6, -2.6), C(150, 110, 50), Enum.Material.Metal, BALL, false)
	m("BellLip", Vector3.new(0.3, 2, 2), at(0, 6.8, -2.6) * UP, C(150, 110, 50), Enum.Material.Metal, CYL, false)
	return 11
end
BUILD.joshua = function(m)
	local bark = C(120, 100, 76)
	m("Trunk", Vector3.new(1.2, 7, 1.2), at(0, 3.5, 0), bark, Enum.Material.Wood)
	for i, a in { 0, 120, 240 } do
		local arm = CFrame.Angles(0, math.rad(a), 0) * at(0, 6.5, 0) * CFrame.Angles(math.rad(40), 0, 0) * at(0, 2, 0)
		m("Branch", Vector3.new(0.8, 4, 0.8), arm, bark, Enum.Material.Wood, nil, false)
		m("Spikes", Vector3.new(1.8, 1.6, 1.8), arm * at(0, 2.4, 0), C(110, 140, 80), Enum.Material.Grass, BALL, false)
		if i == 1 then
			m("Spikes", Vector3.new(1.8, 1.6, 1.8), at(0, 7.6, 0), C(110, 140, 80), Enum.Material.Grass, BALL, false)
		end
	end
	for k = 1, 5 do
		m("DesertRock", Vector3.new(1.2, 0.6, 1), at(math.cos(k) * 4, 0.3, math.sin(k) * 4), C(190, 160, 120), Enum.Material.Sandstone, nil, false)
	end
	return 11
end
BUILD.dome = function(m)
	local granite = C(176, 174, 168)
	m("DomeRock", Vector3.new(14, 14, 10), at(0, 4, 2), granite, Enum.Material.Granite, BALL)
	m("DomeFace", Vector3.new(14, 11, 1), at(0, 5.5, -3), C(160, 158, 152), Enum.Material.Granite)
	m("Ground", Vector3.new(16, 0.6, 14), at(0, 0.3, 1), C(120, 130, 90), Enum.Material.Grass, nil, false)
	return 13
end
BUILD.thermo = function(m)
	m("ThermoBoard", Vector3.new(3, 14, 0.6), at(0, 7, 0), C(236, 230, 214), smooth)
	m("ThermoTube", Vector3.new(0.6, 10, 0.3), at(0, 7.5, -0.4), C(250, 250, 250), Enum.Material.Glass, nil, false)
	m("ThermoRed", Vector3.new(0.4, 9, 0.35), at(0, 7, -0.45), C(210, 50, 40), smooth, nil, false)
	m("ThermoBulb", Vector3.new(1.2, 1.2, 1.2), at(0, 2.2, -0.4), C(210, 50, 40), smooth, BALL, false)
	for k = 1, 4 do
		m("DesertRock", Vector3.new(1.4, 0.7, 1.2), at(math.cos(k * 1.7) * 3.5, 0.35, math.sin(k * 1.7) * 3.5), C(196, 150, 100), Enum.Material.Sandstone, nil, false)
	end
	return 15
end
BUILD.bear = function(m)
	local fur = C(116, 82, 54)
	m("Plinth", Vector3.new(8, 1.2, 4), at(0, 0.6, 0), C(200, 196, 186), Enum.Material.Concrete)
	m("BearBody", Vector3.new(6, 3.2, 3), at(0, 3.6, 0), fur, smooth, BALL)
	m("BearHump", Vector3.new(2.4, 1.6, 2.4), at(1, 5, 0), fur, smooth, BALL, false)
	m("BearHead", Vector3.new(2, 1.8, 1.8), at(-3.2, 4.4, 0), fur, smooth, BALL, false)
	m("BearSnout", Vector3.new(0.9, 0.7, 0.8), at(-4.2, 4.1, 0), C(140, 106, 76), smooth, nil, false)
	for _, x in { -2, 2 } do
		for _, z in { -0.9, 0.9 } do
			m("BearLeg", Vector3.new(1, 2, 1), at(x, 2, z), fur, smooth, nil, false)
		end
	end
	return 8
end
BUILD.otter = function(m)
	m("Rock", Vector3.new(8, 2.4, 6), at(0, 1.2, 0), C(110, 108, 104), Enum.Material.Slate)
	local pool = m("TidePool", Vector3.new(0.3, 7, 7), at(0, 2.5, -5) * UP, C(70, 140, 160), Enum.Material.Glass, CYL, false)
	pool.Transparency = 0.3
	for i, x in { -1.5, 1.5 } do
		m("OtterBody", Vector3.new(2.6, 0.9, 1.2), at(x, 2.9, -5 + i * 0.6), C(100, 78, 58), smooth, BALL, false)
		m("OtterFace", Vector3.new(0.8, 0.7, 0.7), at(x - 1.3, 3.1, -5 + i * 0.6), C(196, 180, 160), smooth, BALL, false)
	end
	m("Shell", Vector3.new(0.6, 0.3, 0.6), at(0, 3.3, -5.6), C(240, 220, 200), smooth, BALL, false)
	return 6
end
BUILD.camera = function(m)
	for _, a in { 0, 120, 240 } do
		m("TripodLeg", Vector3.new(0.3, 5, 0.3), CFrame.Angles(0, math.rad(a), 0) * at(0, 2.4, 1) * CFrame.Angles(math.rad(-15), 0, 0), C(40, 40, 44), Enum.Material.Metal, nil, false)
	end
	m("CameraBody", Vector3.new(2.2, 2.2, 3.4), at(0, 5.6, 0), C(36, 36, 40), Enum.Material.Metal)
	m("Lens", Vector3.new(1.2, 1.4, 1.4), at(0, 5.6, -2.3), C(20, 20, 24), Enum.Material.Glass, CYL, false).CFrame *= CFrame.Angles(0, math.rad(90), 0)
	for _, z in { -0.6, 0.9 } do
		m("FilmReel", Vector3.new(0.4, 2.2, 2.2), at(0, 7.6, z), C(60, 60, 66), Enum.Material.Metal, CYL, false)
	end
	m("Clapper", Vector3.new(2.6, 1.6, 0.2), at(3, 1.4, 0), C(30, 30, 30), smooth, nil, false)
	m("ClapperStripes", Vector3.new(2.6, 0.4, 0.22), at(3, 2.4, 0), C(240, 240, 240), smooth, nil, false)
	return 10
end
BUILD.capitol = function(m)
	local stone = C(214, 206, 190)
	m("Steps", Vector3.new(12, 1, 4), at(0, 0.5, -5), stone, Enum.Material.Granite)
	m("Steps2", Vector3.new(12, 1, 3), at(0, 1.5, -4), stone, Enum.Material.Granite)
	m("MileStep", Vector3.new(12, 0.1, 0.6), at(0, 2.05, -5.3), C(170, 130, 60), Enum.Material.Metal, nil, false)
	m("Hall", Vector3.new(14, 7, 8), at(0, 5, 1), stone, Enum.Material.Granite)
	for x = -5, 5, 2.5 do
		m("Column", Vector3.new(7, 0.9, 0.9), at(x, 5.5, -3.3) * UP, C(240, 236, 226), smooth, CYL)
	end
	m("Drum", Vector3.new(3, 5, 5), at(0, 10, 1) * UP, stone, Enum.Material.Granite, CYL)
	m("GoldDome", Vector3.new(5.4, 4, 5.4), at(0, 12, 1), C(212, 175, 55), Enum.Material.Foil, BALL)
	return 16
end
BUILD.cliff = function(m)
	local rock = C(196, 150, 104)
	m("Cliff", Vector3.new(18, 12, 6), at(0, 6, 3), rock, Enum.Material.Sandstone)
	m("Overhang", Vector3.new(18, 2, 5), at(0, 11, -1), rock, Enum.Material.Sandstone)
	for k = -2, 2 do
		local h = 3 + (k % 2) * 2
		m("Room", Vector3.new(3, h, 3), at(k * 3.4, h / 2 + 1, -1), C(214, 180, 140), Enum.Material.Brick)
		m("Window", Vector3.new(0.8, 1.1, 0.1), at(k * 3.4, h - 0.2, -2.55), C(40, 30, 24), smooth, nil, false)
	end
	m("Ladder", Vector3.new(1, 6, 0.2), at(-8, 3, -2.8) * CFrame.Angles(math.rad(-10), 0, 0), C(120, 90, 60), Enum.Material.Wood, nil, false)
	return 14
end
BUILD.dunes = function(m)
	local sand = C(214, 190, 146)
	m("Dune", Vector3.new(16, 7, 12), at(0, 1.5, 0), sand, Enum.Material.Sand, BALL)
	m("Dune2", Vector3.new(10, 5, 8), at(6, 1, 5), sand, Enum.Material.Sand, BALL)
	m("Peak", Vector3.new(6, 6, 6), at(-6, 2, 8), C(240, 244, 248), Enum.Material.Snow, BALL, false)
	m("Sled", Vector3.new(1.4, 0.2, 3), at(4, 4.6, -2) * CFrame.Angles(math.rad(-20), 0, 0), C(200, 70, 60), smooth, nil, false)
	return 8
end
BUILD.sheep = function(m)
	local wool = C(150, 124, 98)
	m("Rock", Vector3.new(7, 2, 4), at(0, 1, 0), C(130, 126, 120), Enum.Material.Slate)
	m("SheepBody", Vector3.new(4, 2, 2), at(0, 4, 0), wool, smooth, BALL)
	m("Rump", Vector3.new(1.4, 1.4, 1.6), at(1.8, 4, 0), C(236, 230, 214), smooth, BALL, false)
	m("SheepHead", Vector3.new(1.4, 1.2, 1), at(-2.4, 5.2, 0), wool, smooth, nil, false)
	for _, z in { -0.8, 0.8 } do
		m("Horn", Vector3.new(0.6, 1.6, 1.6), at(-2.3, 5.6, z) * CFrame.Angles(0, math.rad(90), 0), C(196, 180, 150), smooth, CYL, false)
		for _, x in { -1.2, 1.2 } do
			m("SheepLeg", Vector3.new(0.4, 2, 0.4), at(x, 2.5, z * 0.8), wool, smooth, nil, false)
		end
	end
	return 8
end
BUILD.flowers = function(m)
	for k = 1, 16 do
		local x, z = math.cos(k * 2.4) * (1 + k * 0.3), math.sin(k * 2.4) * (1 + k * 0.3)
		m("Stem", Vector3.new(0.15, 1.6, 0.15), at(x, 0.8, z), C(80, 130, 70), smooth, nil, false)
		m("Petals", Vector3.new(0.9, 0.5, 0.9), at(x, 1.7, z), if k % 2 == 0 then C(170, 150, 210) else C(150, 160, 220), smooth, BALL, false)
		m("Centre", Vector3.new(0.45, 0.45, 0.45), at(x, 1.85, z), C(250, 248, 240), smooth, BALL, false)
	end
	return 5
end
BUILD.redrocks = function(m)
	local red = C(170, 82, 56)
	m("RockLeft", Vector3.new(4, 14, 10), at(-9, 6, 0) * CFrame.Angles(0, 0, math.rad(-12)), red, Enum.Material.Sandstone)
	m("RockRight", Vector3.new(4, 16, 10), at(9, 7, 0) * CFrame.Angles(0, 0, math.rad(12)), red, Enum.Material.Sandstone)
	m("Stage", Vector3.new(10, 1, 4), at(0, 0.5, 3), C(90, 80, 74), Enum.Material.WoodPlanks)
	for k = 1, 3 do
		m("Seats", Vector3.new(12, 0.6, 1.4), at(0, 0.3 + k * 0.5, -1 - k * 1.6), C(150, 140, 130), Enum.Material.Concrete)
	end
	return 16
end
BUILD.summit = function(m)
	m("Cairn", Vector3.new(4, 3, 4), at(0, 1.5, 0), C(130, 126, 120), Enum.Material.Slate, BALL)
	m("Marker", Vector3.new(3, 2, 0.4), at(0, 4, 0), C(120, 90, 60), Enum.Material.Wood)
	m("MarkerPost", Vector3.new(0.4, 3, 0.4), at(0, 2.5, 0.3), C(120, 90, 60), Enum.Material.Wood, nil, false)
	m("Snow", Vector3.new(3, 1, 3), at(1.5, 0.4, 1.5), C(240, 244, 248), Enum.Material.Snow, BALL, false)
	return 7
end
BUILD.river = function(m)
	local water = m("River", Vector3.new(4, 0.3, 22), at(0, 0.2, 0), C(70, 130, 150), Enum.Material.Glass, nil, false)
	water.Transparency = 0.2
	for _, x in { -2.6, 2.6 } do
		for z = -10, 10, 4 do
			m("Bank", Vector3.new(1.2, 0.7, 1.4), at(x, 0.35, z + (x > 0 and 1 or 0)), C(130, 120, 110), Enum.Material.Slate, nil, false)
		end
	end
	m("Kayak", Vector3.new(1.2, 0.6, 5), at(0, 0.7, 2), C(230, 120, 50), smooth, nil, false)
	m("Paddle", Vector3.new(4, 0.15, 0.3), at(0, 1.2, 2), C(60, 60, 64), smooth, nil, false)
	return 6
end
BUILD.taxi = function(m)
	local yellow = C(240, 196, 40)
	m("TaxiBody", Vector3.new(5, 1.6, 10), at(0, 1.5, 0), yellow, smooth)
	m("TaxiCabin", Vector3.new(4.6, 1.5, 5), at(0, 3, 0.4), C(40, 44, 50), Enum.Material.Glass)
	m("TaxiRoof", Vector3.new(4.7, 0.3, 4.8), at(0, 3.8, 0.4), yellow, smooth)
	m("RoofSign", Vector3.new(2, 0.8, 0.6), at(0, 4.4, 0.4), C(250, 250, 240), smooth)
	m("Checker", Vector3.new(5.05, 0.4, 6), at(0, 1.7, 0), C(30, 30, 30), smooth, nil, false)
	for _, x in { -2.5, 2.5 } do
		for _, z in { -3.2, 3.2 } do
			m("Wheel", Vector3.new(0.8, 2, 2), at(x, 1, z), C(24, 24, 26), smooth, CYL)
		end
	end
	return 7
end
BUILD.subway = function(m)
	m("Stairwell", Vector3.new(6, 0.4, 10), at(0, 0.2, 0), C(70, 70, 74), Enum.Material.Concrete, nil, false)
	for k = 0, 5 do
		m("Stair", Vector3.new(5, 0.3, 1.4), at(0, 0.1 - k * 0.2, 4 - k * 1.5), C(150, 150, 150), Enum.Material.Concrete, nil, false)
	end
	for _, x in { -3.2, 3.2 } do
		m("Railing", Vector3.new(0.3, 3, 10), at(x, 1.5, 0), C(40, 80, 60), Enum.Material.Metal)
		m("LampPost", Vector3.new(0.3, 5, 0.3), at(x, 2.5, -5), C(40, 80, 60), Enum.Material.Metal, nil, false)
		m("GreenGlobe", Vector3.new(1.2, 1.2, 1.2), at(x, 5.4, -5), C(90, 180, 110), Enum.Material.Glass, BALL, false)
	end
	return 8
end
BUILD.cart = function(m)
	m("CartBody", Vector3.new(6, 3, 3), at(0, 2.5, 0), C(200, 200, 206), Enum.Material.Metal)
	m("Umbrella", Vector3.new(0.6, 7, 7), at(0, 7.5, 0) * UP, C(220, 80, 60), Enum.Material.Fabric, CYL, false)
	m("UmbrellaPole", Vector3.new(0.25, 3.6, 0.25), at(0, 5.6, 0), C(200, 200, 200), Enum.Material.Metal, nil, false)
	for _, x in { -2.2, 2.2 } do
		m("CartWheel", Vector3.new(0.4, 1.6, 1.6), at(x, 0.8, 1.5), C(30, 30, 30), smooth, CYL, false)
	end
	for k = -1, 1 do
		m("Pretzel", Vector3.new(0.4, 1.2, 1.2), at(k * 1.4, 4.4, -0.8), C(176, 110, 50), smooth, CYL, false).CFrame *= CFrame.Angles(0, math.rad(90), 0)
	end
	return 9
end
BUILD.suitcases = function(m)
	local cols = { C(120, 80, 50), C(90, 60, 40), C(140, 110, 80), C(70, 80, 90) }
	for k = 1, 6 do
		local w = 3 - (k % 3) * 0.4
		m("Suitcase", Vector3.new(w, 1.4, 2), at(((k - 1) % 3 - 1) * 3.2, 0.7 + math.floor((k - 1) / 3) * 1.5, 0), cols[k % #cols + 1], Enum.Material.Fabric)
	end
	m("Trunk", Vector3.new(4, 2.2, 2.4), at(6, 1.1, 0), C(60, 70, 60), Enum.Material.Wood)
	m("RegistryDesk", Vector3.new(4, 3, 2), at(-7, 1.5, 0), C(120, 90, 60), Enum.Material.Wood)
	return 6
end
BUILD.bridge = function(m)
	local stone = C(190, 170, 140)
	for _, z in { -7, 7 } do
		m("Tower", Vector3.new(3, 12, 2), at(0, 6, z), stone, Enum.Material.Cobblestone)
		m("Arch", Vector3.new(3, 2, 2.2), at(0, 9, z), C(60, 50, 44), smooth, nil, false)
	end
	m("Deck", Vector3.new(4, 0.6, 22), at(0, 3, 0), C(90, 80, 74), Enum.Material.WoodPlanks)
	for _, x in { -1.6, 1.6 } do
		for k = -10, 10, 2 do
			local h = 3 + math.abs(k) * 0.6
			m("Cable", Vector3.new(0.1, h, 0.1), at(x, 3 + h / 2, k), C(70, 70, 74), Enum.Material.Metal, nil, false)
		end
	end
	return 14
end
BUILD.ball = function(m)
	m("Pole", Vector3.new(0.6, 16, 0.6), at(0, 8, 0), C(140, 140, 146), Enum.Material.Metal)
	m("Ball", Vector3.new(3, 3, 3), at(0, 12, 0), C(220, 220, 236), Enum.Material.Glass, BALL, false).Reflectance = 0.4
	m("Building", Vector3.new(6, 6, 6), at(0, 3, 3.4), C(90, 90, 100), Enum.Material.Concrete)
	m("Year", Vector3.new(4, 1.4, 0.3), at(0, 6.8, 0.2), C(250, 220, 120), smooth, nil, false)
	return 17
end
BUILD.apple = function(m)
	m("Plinth", Vector3.new(6, 1, 6), at(0, 0.5, 0), C(200, 196, 186), Enum.Material.Concrete)
	m("Apple", Vector3.new(5.5, 5, 5.5), at(0, 3.6, 0), C(190, 40, 40), smooth, BALL)
	m("Stalk", Vector3.new(0.3, 1.2, 0.3), at(0, 6.6, 0), C(90, 60, 40), Enum.Material.Wood, nil, false)
	m("Leaf", Vector3.new(1.4, 0.15, 0.7), at(0.6, 6.7, 0), C(80, 140, 60), smooth, nil, false)
	return 9
end
BUILD.falls = function(m)
	local rock = C(120, 118, 112)
	m("Cliff", Vector3.new(16, 8, 3), at(0, 4, 2), rock, Enum.Material.Slate)
	local fall = m("Waterfall", Vector3.new(10, 8, 0.4), at(0, 4, 0.3), C(200, 230, 240), Enum.Material.Glass, nil, false)
	fall.Transparency = 0.25
	local pool = m("Pool", Vector3.new(14, 0.4, 6), at(0, 0.2, -3), C(70, 140, 160), Enum.Material.Glass, nil, false)
	pool.Transparency = 0.2
	local mist = Instance.new("ParticleEmitter")
	mist.Color = ColorSequence.new(Color3.new(1, 1, 1))
	mist.Transparency = NumberSequence.new(0.6, 1)
	mist.Size = NumberSequence.new(1, 3)
	mist.Lifetime = NumberRange.new(1, 2)
	mist.Rate = 8
	mist.Speed = NumberRange.new(1, 2)
	mist.Parent = pool
	return 10
end


-- ======== build 116: world cities ========
BUILD.jeepney = function(m)
	m("JeepBody", Vector3.new(5, 3, 13), at(0, 2.6, 0), C(200, 210, 220), Enum.Material.Metal)
	m("JeepStripeR", Vector3.new(5.05, 0.6, 13.05), at(0, 2.4, 0), C(210, 60, 60))
	m("JeepStripeY", Vector3.new(5.05, 0.4, 13.05), at(0, 3.2, 0), C(240, 200, 70))
	m("JeepRoof", Vector3.new(5.4, 0.4, 13.4), at(0, 4.3, 0), C(60, 120, 200))
	m("JeepHood", Vector3.new(4.6, 1.6, 3), at(0, 1.8, -7.8), C(200, 210, 220), Enum.Material.Metal)
	m("Horse", Vector3.new(0.4, 1, 1.6), at(0, 3, -9.2), C(230, 220, 180), Enum.Material.Metal, nil, false)
	for _, x in { -2.5, 2.5 } do
		for _, z in { -7.5, 4.5 } do
			m("Wheel", Vector3.new(0.8, 2, 2), at(x, 1, z), C(24, 24, 26), smooth, CYL)
		end
	end
	return 7
end
BUILD.intramuros = function(m)
	local stone = C(150, 130, 100)
	m("Wall", Vector3.new(16, 7, 3), at(0, 3.5, 0), stone, Enum.Material.Cobblestone)
	m("GateArch", Vector3.new(4, 4.5, 3.2), at(0, 2.25, 0), C(40, 34, 28), smooth, nil, false)
	for _, x in { -8, 8 } do
		m("Bastion", Vector3.new(4, 9, 4), at(x, 4.5, 0), stone, Enum.Material.Cobblestone)
	end
	for x = -7, 7, 2 do
		m("Crenel", Vector3.new(1, 1, 3), at(x, 7.5, 0), stone, Enum.Material.Cobblestone)
	end
	m("Moss", Vector3.new(16.1, 1, 3.1), at(0, 0.5, 0), C(80, 110, 60), Enum.Material.Grass, nil, false)
	return 11
end
BUILD.obelisk = function(m)
	m("Plaza", Vector3.new(12, 0.4, 12), at(0, 0.2, 0), C(220, 214, 200), Enum.Material.Granite)
	m("Base", Vector3.new(5, 3, 5), at(0, 1.9, 0), C(200, 196, 186), Enum.Material.Granite)
	m("Obelisk", Vector3.new(2, 14, 2), at(0, 10, 0), C(210, 206, 196), Enum.Material.Granite)
	m("Tip", Vector3.new(1.4, 1.4, 1.4), at(0, 17.5, 0), C(210, 206, 196), Enum.Material.Granite, BALL)
	m("Statue", Vector3.new(1.4, 3, 1), at(0, 5, -2.2), C(80, 76, 60), Enum.Material.Metal, nil, false)
	m("StatueHead", Vector3.new(0.8, 0.8, 0.8), at(0, 6.9, -2.2), C(80, 76, 60), Enum.Material.Metal, BALL, false)
	for _, x in { -5, 5 } do
		m("Guard", Vector3.new(0.8, 2.6, 0.8), at(x, 1.7, -5), C(240, 240, 240), smooth, nil, false)
	end
	return 19
end
BUILD.nipahut = function(m)
	for _, x in { -3, 3 } do
		for _, z in { -2.5, 2.5 } do
			m("Stilt", Vector3.new(0.5, 4, 0.5), at(x, 2, z), C(150, 120, 70), Enum.Material.Wood)
		end
	end
	m("Floor", Vector3.new(7, 0.5, 6), at(0, 4, 0), C(190, 160, 100), Enum.Material.WoodPlanks)
	m("Walls", Vector3.new(6.4, 3.4, 5.4), at(0, 5.9, 0), C(200, 175, 120), Enum.Material.Fabric)
	m("Door", Vector3.new(1.4, 2.4, 0.1), at(0, 5.4, -2.75), C(80, 60, 40), Enum.Material.Wood, nil, false)
	m("RoofL", Vector3.new(4.6, 0.5, 7.4), at(-2, 9, 0) * CFrame.Angles(0, 0, math.rad(35)), C(150, 130, 80), Enum.Material.Grass)
	m("RoofR", Vector3.new(4.6, 0.5, 7.4), at(2, 9, 0) * CFrame.Angles(0, 0, math.rad(-35)), C(150, 130, 80), Enum.Material.Grass)
	m("Ladder", Vector3.new(1.2, 4.6, 0.2), at(0, 2, -3.6) * CFrame.Angles(math.rad(-15), 0, 0), C(150, 120, 70), Enum.Material.Wood, nil, false)
	return 12
end
BUILD.carabao = function(m)
	local hide = C(80, 80, 86)
	m("Paddy", Vector3.new(12, 0.3, 9), at(0, 0.15, 0), C(110, 150, 120), Enum.Material.Glass, nil, false).Transparency = 0.2
	for k = 1, 10 do
		m("RiceShoot", Vector3.new(0.2, 1, 0.2), at(-5 + k, 0.7, 3.5), C(120, 180, 80), Enum.Material.Grass, nil, false)
	end
	m("Body", Vector3.new(5, 2.6, 2.6), at(0, 3, 0), hide, smooth, BALL)
	m("Head", Vector3.new(1.4, 1.4, 1.6), at(-3, 3.2, 0), hide, smooth, nil, false)
	for _, z in { -1, 1 } do
		m("Horn", Vector3.new(0.4, 0.4, 2.2), at(-3, 4, z * 1.2) * CFrame.Angles(0, 0, math.rad(z * 20)), C(60, 56, 52), smooth, nil, false)
		for _, x in { -1.6, 1.6 } do
			m("Leg", Vector3.new(0.6, 2, 0.6), at(x, 1.2, z * 0.8), hide, smooth, nil, false)
		end
	end
	return 7
end
BUILD.jasmine = function(m)
	for k = 1, 9 do
		local x, z = math.cos(k * 2.1) * (1.5 + k * 0.35), math.sin(k * 2.1) * (1.5 + k * 0.35)
		m("Bush", Vector3.new(1.6, 1.4, 1.6), at(x, 0.7, z), C(70, 120, 60), Enum.Material.Grass, BALL, false)
		for j = 0, 2 do
			m("Flower", Vector3.new(0.4, 0.4, 0.4), at(x + math.cos(j * 2) * 0.6, 1.4, z + math.sin(j * 2) * 0.6), C(250, 250, 244), smooth, BALL, false)
		end
	end
	m("Garland", Vector3.new(0.3, 3, 3), at(0, 3, -5) * UP, C(250, 250, 244), smooth, CYL, false).Transparency = 0.1
	m("GarlandPost", Vector3.new(0.3, 3, 0.3), at(0, 1.5, -5), C(120, 90, 60), Enum.Material.Wood)
	return 6
end
BUILD.eagle = function(m)
	m("Branch", Vector3.new(10, 0.8, 0.8), at(0, 6, 0), C(110, 80, 50), Enum.Material.Wood)
	m("Trunk", Vector3.new(1.2, 6, 1.2), at(-4, 3, 0), C(110, 80, 50), Enum.Material.Wood)
	m("EagleBody", Vector3.new(1.8, 2.6, 1.6), at(1, 7.6, 0), C(110, 76, 46), smooth, BALL, false)
	m("EagleChest", Vector3.new(1.4, 1.8, 0.8), at(1, 7.4, -0.5), C(236, 230, 214), smooth, BALL, false)
	m("EagleHead", Vector3.new(1.3, 1.3, 1.3), at(1, 9.2, 0), C(200, 170, 110), smooth, BALL, false)
	m("Crest", Vector3.new(1.6, 0.7, 1), at(1, 9.9, 0.3), C(180, 150, 90), smooth, nil, false)
	m("Beak", Vector3.new(0.5, 0.6, 0.8), at(1, 9.1, -0.8), C(80, 90, 110), smooth, nil, false)
	for _, x in { -1, 1 } do
		m("Wing", Vector3.new(0.4, 2.4, 3.4), at(1 + x * 1.4, 8, 0.4) * CFrame.Angles(0, 0, math.rad(x * 25)), C(100, 70, 44), smooth, nil, false)
	end
	return 11
end
BUILD.terraces = function(m)
	for k = 0, 4 do
		local w = 14 - k * 2.4
		m("Step", Vector3.new(w, 1.2, 8 - k * 1.2), at(0, 0.6 + k * 1.2, k * 0.6), C(110, 90, 60), Enum.Material.Ground)
		m("Rice", Vector3.new(w - 0.4, 0.2, 7.6 - k * 1.2), at(0, 1.25 + k * 1.2, k * 0.6), C(120 + k * 6, 180, 80), Enum.Material.Grass, nil, false)
	end
	return 8
end
BUILD.clocktower = function(m)
	local stone = C(214, 196, 150)
	m("Tower", Vector3.new(5, 26, 5), at(0, 13, 0), stone, Enum.Material.Limestone)
	for _, face in { -1, 1 } do
		m("ClockFace", Vector3.new(0.6, 3.6, 3.6), at(0, 22, face * 2.6) * CFrame.Angles(0, math.rad(90), 0), C(240, 236, 220), smooth, CYL, false)
		m("Hand", Vector3.new(0.15, 1.6, 0.1), at(0, 22.6, face * 2.95), C(30, 30, 30), smooth, nil, false)
	end
	for _, face in { -1, 1 } do
		m("ClockFaceS", Vector3.new(0.6, 3.6, 3.6), at(face * 2.6, 22, 0), C(240, 236, 220), smooth, CYL, false)
	end
	m("Belfry", Vector3.new(5.4, 3, 5.4), at(0, 26.5, 0), C(200, 180, 130), Enum.Material.Limestone)
	m("Spire", Vector3.new(3, 6, 3), at(0, 31, 0), C(70, 90, 80), Enum.Material.Metal)
	m("SpireTip", Vector3.new(0.6, 3, 0.6), at(0, 35.5, 0), C(200, 170, 80), Enum.Material.Metal, nil, false)
	return 38
end
BUILD.doubledecker = function(m)
	local red = C(200, 40, 40)
	m("BusLower", Vector3.new(5, 4, 14), at(0, 2.8, 0), red)
	m("BusUpper", Vector3.new(5, 3.4, 13.4), at(0, 6.5, 0.2), red)
	for _, y in { 3.4, 6.8 } do
		m("Windows", Vector3.new(5.06, 1.4, 12), at(0, y, 0.2), C(40, 50, 60), Enum.Material.Glass, nil, false)
	end
	m("Roof", Vector3.new(4.8, 0.3, 13.2), at(0, 8.3, 0.2), C(230, 230, 230))
	for _, x in { -2.5, 2.5 } do
		for _, z in { -5, 5 } do
			m("Wheel", Vector3.new(0.8, 2, 2), at(x, 1, z), C(24, 24, 26), smooth, CYL)
		end
	end
	return 10
end
BUILD.phonebox = function(m)
	local red = C(200, 30, 36)
	m("Box", Vector3.new(3, 8, 3), at(0, 4, 0), red)
	m("Glass", Vector3.new(3.06, 5, 2.4), at(0, 4.2, 0), C(200, 220, 230), Enum.Material.Glass, nil, false).Transparency = 0.4
	m("Crown", Vector3.new(3.3, 0.8, 3.3), at(0, 8.4, 0), red)
	m("Dome", Vector3.new(3, 1, 3), at(0, 9, 0), red, smooth, BALL, false)
	m("Sign", Vector3.new(2.6, 0.5, 3.1), at(0, 7.4, 0), C(240, 240, 240), smooth, nil, false)
	return 11
end
BUILD.towerbridge = function(m)
	local stone = C(200, 190, 170)
	m("River", Vector3.new(16, 0.2, 6), at(0, 0.1, 0), C(60, 100, 120), Enum.Material.Glass, nil, false).Transparency = 0.2
	for _, x in { -5, 5 } do
		m("Tower", Vector3.new(3, 12, 3), at(x, 6, 0), stone, Enum.Material.Limestone)
		m("TowerTop", Vector3.new(3.4, 2, 3.4), at(x, 13, 0), C(80, 100, 120), Enum.Material.Slate)
	end
	m("Walkway", Vector3.new(10, 1, 2), at(0, 11, 0), C(80, 120, 160), Enum.Material.Metal)
	m("BasculeL", Vector3.new(4, 0.5, 2.4), at(-2.2, 3.6, 0) * CFrame.Angles(0, 0, math.rad(25)), C(80, 120, 160), Enum.Material.Metal)
	m("BasculeR", Vector3.new(4, 0.5, 2.4), at(2.2, 3.6, 0) * CFrame.Angles(0, 0, math.rad(-25)), C(80, 120, 160), Enum.Material.Metal)
	for _, x in { -7.5, 7.5 } do
		m("Approach", Vector3.new(3, 0.5, 2.4), at(x, 2.8, 0), C(80, 120, 160), Enum.Material.Metal)
	end
	return 15
end
BUILD.bigwheel = function(m)
	m("Base", Vector3.new(6, 1, 6), at(0, 0.5, 0), C(200, 200, 206), Enum.Material.Concrete)
	for _, a in { -25, 25 } do
		m("Leg", Vector3.new(0.6, 11, 0.6), at(0, 5.5, 0) * CFrame.Angles(0, 0, math.rad(a)), C(230, 230, 236), Enum.Material.Metal)
	end
	local R = 7
	for k = 0, 23 do
		local a = k / 24 * math.pi * 2
		m("Rim", Vector3.new(0.4, 0.4, 2), at(math.cos(a) * R, 11 + math.sin(a) * R, 0) * CFrame.Angles(0, 0, a) * CFrame.Angles(0, math.rad(90), 0), C(236, 236, 240), Enum.Material.Metal, nil, false)
		if k % 3 == 0 then
			m("Capsule", Vector3.new(1.4, 0.9, 0.9), at(math.cos(a) * (R + 0.6), 11 + math.sin(a) * (R + 0.6), 0), C(200, 220, 236), Enum.Material.Glass, BALL, false)
			m("Spoke", Vector3.new(0.12, 0.12, R), at(math.cos(a) * R / 2, 11 + math.sin(a) * R / 2, 0) * CFrame.Angles(0, 0, a) * CFrame.Angles(0, math.rad(90), 0), C(200, 200, 206), Enum.Material.Metal, nil, false)
		end
	end
	return 20
end
BUILD.guard = function(m)
	m("SentryBox", Vector3.new(3, 8, 3), at(3, 4, 1), C(60, 50, 40), Enum.Material.WoodPlanks)
	m("SentryRoof", Vector3.new(3.4, 1.2, 3.4), at(3, 8.6, 1), C(60, 50, 40), Enum.Material.WoodPlanks)
	m("Legs", Vector3.new(1.6, 2.6, 0.8), at(-1, 1.3, 0), C(30, 30, 36))
	m("Tunic", Vector3.new(1.8, 2.4, 1), at(-1, 3.8, 0), C(190, 30, 36))
	m("Belt", Vector3.new(1.85, 0.3, 1.05), at(-1, 3, 0), C(240, 240, 240), smooth, nil, false)
	m("Face", Vector3.new(1, 1, 1), at(-1, 5.5, 0), C(232, 196, 160), smooth, nil, false)
	m("Bearskin", Vector3.new(1.3, 2.4, 1.3), at(-1, 6.9, 0), C(20, 20, 22), Enum.Material.Fabric, BALL, false)
	m("Rifle", Vector3.new(0.2, 3, 0.2), at(-0.2, 4.4, -0.4), C(70, 60, 50), Enum.Material.Wood, nil, false)
	return 9
end
BUILD.blackcab = function(m)
	local black = C(24, 24, 28)
	m("CabBody", Vector3.new(5, 2, 10), at(0, 1.8, 0), black)
	m("CabTop", Vector3.new(4.6, 2, 5.6), at(0, 3.7, 0.4), black)
	m("Windows", Vector3.new(4.66, 1.2, 5), at(0, 3.8, 0.4), C(60, 70, 80), Enum.Material.Glass, nil, false)
	m("TaxiLight", Vector3.new(1.6, 0.6, 0.6), at(0, 5, -1.8), C(250, 200, 80), Enum.Material.Neon, nil, false)
	for _, x in { -2.5, 2.5 } do
		for _, z in { -3.2, 3.2 } do
			m("Wheel", Vector3.new(0.8, 2, 2), at(x, 1, z), C(30, 30, 30), smooth, CYL)
		end
	end
	return 7
end
BUILD.tube = function(m)
	m("Stairwell", Vector3.new(6, 0.4, 9), at(0, 0.2, 0), C(70, 70, 74), Enum.Material.Concrete, nil, false)
	for k = 0, 5 do
		m("Stair", Vector3.new(5, 0.3, 1.3), at(0, 0.1 - k * 0.2, 3.5 - k * 1.4), C(150, 150, 150), Enum.Material.Concrete, nil, false)
	end
	for _, x in { -3.2, 3.2 } do
		m("Railing", Vector3.new(0.3, 3, 9), at(x, 1.5, 0), C(30, 50, 110), Enum.Material.Metal)
	end
	m("SignPost", Vector3.new(0.4, 6, 0.4), at(-4.5, 3, -4), C(60, 60, 64), Enum.Material.Metal)
	m("SignBoard", Vector3.new(0.3, 1.4, 4), at(-4.5, 6.5, -4), C(30, 50, 110), smooth, nil, false)
	return 8
end
BUILD.tablemtn = function(m)
	m("Mountain", Vector3.new(16, 9, 9), at(0, 4.5, 3), C(120, 116, 108), Enum.Material.Slate)
	m("Slope", Vector3.new(20, 4, 12), at(0, 2, 3), C(110, 120, 90), Enum.Material.Grass)
	m("FlatTop", Vector3.new(16, 0.4, 9), at(0, 9.2, 3), C(140, 136, 126), Enum.Material.Slate)
	local cloud = m("Tablecloth", Vector3.new(15, 1.4, 8), at(0, 10, 3.5), C(250, 250, 252), smooth, nil, false)
	cloud.Transparency = 0.25
	m("CloudSpill", Vector3.new(15, 3, 1.2), at(0, 8.4, -1.2), C(250, 250, 252), smooth, nil, false).Transparency = 0.35
	return 12
end
BUILD.bokaap = function(m)
	local cols = { C(236, 90, 120), C(90, 190, 220), C(250, 210, 80), C(150, 210, 110), C(200, 130, 220) }
	for k = 1, 5 do
		local x = -8.4 + (k - 1) * 4.2
		m("House", Vector3.new(4, 6, 6), at(x, 3, 0), cols[k], Enum.Material.Concrete)
		m("Door", Vector3.new(1.2, 2.4, 0.1), at(x, 1.2, -3.05), C(70, 50, 40), Enum.Material.Wood, nil, false)
		m("Window", Vector3.new(1.4, 1.4, 0.1), at(x, 4.2, -3.05), C(240, 240, 240), smooth, nil, false)
		m("Parapet", Vector3.new(4, 0.6, 6), at(x, 6.3, 0), cols[k]:Lerp(Color3.new(1, 1, 1), 0.3), Enum.Material.Concrete)
	end
	m("Cobbles", Vector3.new(21, 0.2, 3), at(0, 0.1, -4.6), C(140, 130, 120), Enum.Material.Cobblestone, nil, false)
	return 9
end
BUILD.penguins = function(m)
	m("Beach", Vector3.new(14, 0.3, 9), at(0, 0.15, 0), C(230, 214, 180), Enum.Material.Sand, nil, false)
	for k = 1, 3 do
		m("Boulder", Vector3.new(3 + k, 2.2 + k * 0.4, 3), at(-6 + k * 4, 1, 3), C(150, 140, 130), Enum.Material.Granite, BALL)
	end
	for k = 1, 5 do
		local x, z = -5 + k * 2, -2 + (k % 2) * 1.4
		m("PenguinBody", Vector3.new(1, 1.8, 0.9), at(x, 1.2, z), C(30, 30, 34), smooth, BALL, false)
		m("PenguinBelly", Vector3.new(0.7, 1.3, 0.3), at(x, 1.1, z - 0.4), C(245, 245, 245), smooth, BALL, false)
		m("PenguinHead", Vector3.new(0.7, 0.7, 0.7), at(x, 2.3, z), C(30, 30, 34), smooth, BALL, false)
		m("PenguinBeak", Vector3.new(0.2, 0.15, 0.4), at(x, 2.25, z - 0.45), C(40, 40, 40), smooth, nil, false)
	end
	return 6
end
BUILD.capesign = function(m)
	m("Rocks", Vector3.new(10, 3, 6), at(0, 1.2, 2), C(120, 110, 100), Enum.Material.Slate, BALL)
	for _, x in { -2.5, 2.5 } do
		m("Post", Vector3.new(0.5, 4, 0.5), at(x, 2, -2), C(120, 90, 60), Enum.Material.Wood)
	end
	m("Board", Vector3.new(6, 2.4, 0.3), at(0, 4.4, -2), C(130, 100, 60), Enum.Material.Wood)
	m("Lighthouse", Vector3.new(1.6, 6, 1.6), at(3.5, 5.5, 3), C(240, 240, 236), smooth, CYL, false).CFrame *= CFrame.Angles(0, 0, math.rad(90))
	m("Lamp", Vector3.new(1.2, 1.2, 1.2), at(3.5, 9, 3), C(250, 220, 120), Enum.Material.Glass, BALL, false)
	return 11
end
BUILD.protea = function(m)
	for k = 1, 5 do
		local x, z = math.cos(k * 1.26) * 3, math.sin(k * 1.26) * 3
		m("Stem", Vector3.new(0.3, 2.4, 0.3), at(x, 1.2, z), C(90, 110, 70), smooth, nil, false)
		m("Bloom", Vector3.new(1.6, 1.4, 1.6), at(x, 2.8, z), C(230, 140, 150), smooth, BALL, false)
		m("Centre", Vector3.new(0.9, 0.9, 0.9), at(x, 3.1, z), C(240, 220, 200), smooth, BALL, false)
		m("Leaf", Vector3.new(0.4, 1.2, 0.8), at(x + 0.5, 1.6, z), C(100, 130, 80), smooth, nil, false)
	end
	m("BigProtea", Vector3.new(3, 2.6, 3), at(0, 3.4, 0), C(220, 120, 140), smooth, BALL, false)
	m("BigStem", Vector3.new(0.5, 2.6, 0.5), at(0, 1.3, 0), C(90, 110, 70), smooth)
	return 6
end
BUILD.springbok = function(m)
	local tan = C(196, 140, 80)
	m("Body", Vector3.new(3.4, 1.4, 1.2), at(0, 3.4, 0) * CFrame.Angles(0, 0, math.rad(12)), tan, smooth, BALL, false)
	m("Belly", Vector3.new(3, 0.6, 1.1), at(0, 2.9, 0) * CFrame.Angles(0, 0, math.rad(12)), C(240, 236, 226), smooth, nil, false)
	m("Stripe", Vector3.new(3, 0.3, 1.25), at(0, 3.2, 0) * CFrame.Angles(0, 0, math.rad(12)), C(110, 70, 40), smooth, nil, false)
	m("Neck", Vector3.new(0.5, 1.4, 0.5), at(-1.7, 4.4, 0), tan, smooth, nil, false)
	m("Head", Vector3.new(0.9, 0.7, 0.6), at(-2, 5.1, 0), C(240, 236, 226), smooth, nil, false)
	for _, z in { -0.2, 0.2 } do
		m("Horn", Vector3.new(0.15, 1.2, 0.15), at(-1.9, 5.9, z), C(40, 36, 30), smooth, nil, false)
	end
	for _, x in { -1.2, 1.2 } do
		m("Leg", Vector3.new(0.25, 2.6, 0.25), at(x, 1.6, 0) * CFrame.Angles(0, 0, math.rad(if x < 0 then -25 else 25)), tan, smooth, nil, false)
	end
	m("Grass", Vector3.new(8, 0.4, 5), at(0, 0.2, 0), C(170, 160, 90), Enum.Material.Grass, nil, false)
	return 8
end
BUILD.noongun = function(m)
	m("Platform", Vector3.new(8, 1, 6), at(0, 0.5, 0), C(180, 170, 150), Enum.Material.Concrete)
	m("Barrel", Vector3.new(5, 1, 1), at(0, 2.6, -0.5) * CFrame.Angles(0, math.rad(90), math.rad(10)), C(40, 40, 42), Enum.Material.Metal, CYL)
	for _, x in { -1, 1 } do
		m("Wheel", Vector3.new(0.4, 2.2, 2.2), at(x, 1.9, 0.6), C(90, 70, 50), Enum.Material.Wood, CYL)
	end
	m("Clock", Vector3.new(0.3, 2, 2), at(3.5, 3, 2) * CFrame.Angles(0, math.rad(90), 0), C(240, 236, 220), smooth, CYL, false)
	return 6
end
BUILD.ferryboat = function(m)
	m("Water", Vector3.new(16, 0.2, 8), at(0, 0.1, 0), C(60, 110, 130), Enum.Material.Glass, nil, false).Transparency = 0.2
	m("Hull", Vector3.new(4, 2, 12), at(0, 1.2, 0), C(240, 240, 240))
	m("HullStripe", Vector3.new(4.05, 0.4, 12.05), at(0, 0.6, 0), C(40, 90, 150), smooth, nil, false)
	m("Cabin", Vector3.new(3.4, 2.4, 6), at(0, 3.4, 1), C(230, 230, 230))
	m("Windows", Vector3.new(3.45, 0.8, 5), at(0, 3.6, 1), C(50, 60, 70), Enum.Material.Glass, nil, false)
	m("Plaque", Vector3.new(4, 2.4, 0.3), at(6, 1.6, -3), C(90, 80, 70), Enum.Material.Metal)
	return 7
end

-- build 126: OCEAN EXPLORER sea creatures (decoration only, nothing to trip over)
BUILD.dolphin = function(m)
	local grey = C(120, 134, 150)
	m("Body", Vector3.new(7, 2.2, 2.2), at(0, 2.6, 0) * CFrame.Angles(0, 0, math.rad(18)), grey, smooth, CYL, false)
	m("Belly", Vector3.new(5, 1.4, 1.9), at(0.3, 2.2, 0) * CFrame.Angles(0, 0, math.rad(18)), C(214, 220, 226), smooth, CYL, false)
	m("Beak", Vector3.new(1.6, 0.6, 0.6), at(-4, 1.6, 0) * CFrame.Angles(0, 0, math.rad(18)), grey, smooth, CYL, false)
	m("Fin", Vector3.new(1.4, 1.4, 0.3), at(0.4, 4, 0) * CFrame.Angles(0, 0, math.rad(-30)), grey, smooth, nil, false)
	m("Tail", Vector3.new(0.4, 0.4, 3), at(3.6, 3.8, 0), grey, smooth, nil, false)
	m("Splash", Vector3.new(9, 0.2, 5), at(0, 0.2, 0), C(170, 210, 225), Enum.Material.Glass, nil, false).Transparency = 0.35
	return 6
end
BUILD.seaturtle = function(m)
	m("Shell", Vector3.new(3.4, 1.6, 2.6), at(0, 1, 0), C(96, 110, 60), Enum.Material.Slate, BALL, false)
	m("Head", Vector3.new(0.9, 0.8, 0.8), at(-2.1, 0.8, 0), C(140, 150, 100), smooth, BALL, false)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			m("Flipper", Vector3.new(1.2, 0.2, 0.6), at(x * 1.1, 0.4, z * 1.5), C(140, 150, 100), smooth, nil, false)
		end
	end
	m("Nest", Vector3.new(1.6, 0.4, 1.6), at(3, 0.2, 0), C(214, 190, 140), Enum.Material.Sand, CYL, false)
	for i = 1, 4 do
		m("Egg", Vector3.new(0.5, 0.5, 0.5), at(2.8 + (i % 2) * 0.5, 0.5, -0.4 + i * 0.25), C(245, 240, 228), smooth, BALL, false)
	end
	m("Rope", Vector3.new(7, 0.2, 5), at(0.6, 0.1, 0), C(230, 150, 60), smooth, nil, false).Transparency = 0.6
	return 4
end
BUILD.jelly = function(m)
	local bell = m("Bell", Vector3.new(3, 1.6, 3), at(0, 3.4, 0), C(206, 196, 240), Enum.Material.Glass, BALL, false)
	bell.Transparency = 0.35
	for k = 0, 5 do
		local a = math.rad(k * 60)
		m("Tentacle", Vector3.new(0.15, 2.4, 0.15), at(math.cos(a) * 0.9, 1.6, math.sin(a) * 0.9), C(230, 210, 245), smooth, nil, false)
	end
	m("Warning", Vector3.new(2, 2.4, 0.2), at(3, 1.4, 0), C(240, 200, 60), smooth, nil, false)
	return 5
end
BUILD.pelican = function(m)
	local brown = C(122, 98, 74)
	m("Post", Vector3.new(0.8, 3, 0.8), at(0, 1.5, 0), C(110, 84, 56), Enum.Material.Wood, nil, false)
	m("Body", Vector3.new(2.4, 1.4, 1.4), at(0, 3.7, 0), brown, smooth, BALL, false)
	m("Neck", Vector3.new(0.4, 1.4, 0.4), at(-0.9, 4.7, 0), C(236, 230, 214), smooth, nil, false)
	m("Head", Vector3.new(0.7, 0.6, 0.6), at(-1, 5.5, 0), C(236, 230, 214), smooth, BALL, false)
	m("Beak", Vector3.new(1.8, 0.25, 0.35), at(-2, 5.3, 0), C(220, 170, 90), smooth, nil, false)
	m("Pouch", Vector3.new(1.2, 0.4, 0.3), at(-1.9, 5, 0), C(200, 120, 80), smooth, nil, false)
	return 6
end
BUILD.whale = function(m)
	local dark = C(70, 78, 90)
	m("Back", Vector3.new(6, 1.2, 3), at(0, 0.5, 0), dark, smooth, BALL, false)
	m("Stalk", Vector3.new(0.8, 4, 1), at(2.6, 2.6, 0) * CFrame.Angles(0, 0, math.rad(-20)), dark, smooth, nil, false)
	for _, z in { -1, 1 } do
		m("Fluke", Vector3.new(0.4, 1.2, 3), at(3.4, 4.8, z * 1.3) * CFrame.Angles(math.rad(z * 15), 0, 0), dark, smooth, nil, false)
	end
	m("Spray", Vector3.new(0.6, 2, 0.6), at(-2, 2, 0), C(200, 225, 240), Enum.Material.Glass, nil, false).Transparency = 0.4
	return 7
end
BUILD.octopus = function(m)
	local red = C(186, 84, 74)
	m("Head", Vector3.new(2.4, 2.8, 2.4), at(0, 2.6, 0), red, smooth, BALL, false)
	for k = 0, 7 do
		local a = math.rad(k * 45)
		m("Arm", Vector3.new(0.4, 0.3, 2.6), CFrame.Angles(0, a, 0) * at(0, 0.6, 1.8) * CFrame.Angles(math.rad(-20), 0, 0), red, smooth, nil, false)
	end
	for _, z in { -0.5, 0.5 } do
		m("Eye", Vector3.new(0.4, 0.4, 0.4), at(-1.1, 2.8, z), C(240, 236, 220), smooth, BALL, false)
	end
	m("Rock", Vector3.new(4, 1, 3), at(2.6, 0.5, 0), C(110, 106, 100), Enum.Material.Slate, nil, false)
	return 5
end
BUILD.seastar = function(m)
	local orange = C(226, 120, 64)
	for k = 0, 4 do
		m("Arm", Vector3.new(0.5, 0.3, 1.8), CFrame.Angles(0, math.rad(k * 72), 0) * at(0, 0.3, 0.9), orange, Enum.Material.Sand, nil, false)
	end
	m("Middle", Vector3.new(0.9, 0.35, 0.9), at(0, 0.32, 0), orange, Enum.Material.Sand, CYL, false)
	m("Pool", Vector3.new(6, 0.15, 4), at(0, 0.08, 0), C(120, 180, 200), Enum.Material.Glass, nil, false).Transparency = 0.4
	return 3
end
BUILD.crab = function(m)
	m("Shell", Vector3.new(1.6, 1.8, 1.6), at(0, 1.2, 0), C(214, 190, 150), Enum.Material.Sand, BALL, false)
	m("Body", Vector3.new(1.4, 0.6, 1.2), at(-0.6, 0.4, 0), C(200, 80, 56), smooth, nil, false)
	for _, z in { -0.6, 0.6 } do
		m("Claw", Vector3.new(0.5, 0.4, 0.4), at(-1.4, 0.5, z), C(200, 80, 56), smooth, BALL, false)
		m("Eye", Vector3.new(0.12, 0.5, 0.12), at(-1, 1, z * 0.4), C(40, 30, 30), smooth, nil, false)
	end
	return 3
end

-- discovery
local function tickets(plr: Player): IntValue
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	local t = d:FindFirstChild("Tickets")
	if not t then
		t = Instance.new("IntValue")
		t.Name = "Tickets"
		t.Parent = d
	end
	return t :: IntValue
end

type Spot = { l: Landmarks.Landmark, pos: Vector3 }
local spots: { Spot } = {}
for _, l in Landmarks.LIST do
	local builder = BUILD[l.kind]
	local model = Instance.new("Model")
	model.Name = "Landmark_" .. l.id
	local origin = CFrame.new(l.x, l.y or GROUND, l.z) * CFrame.Angles(0, math.rad(l.face or 0), 0)
	local height = 8
	if builder then
		local ok, h = pcall(builder, maker(model, origin))
		if ok and type(h) == "number" then
			height = h
		end
	end
	-- sign: name from far away, with a pin
	local anchor = Instance.new("Part")
	anchor.Name = "SignAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.CFrame = origin * CFrame.new(0, height + 1.5, 0)
	anchor.Parent = model
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(240, 40)
	gui.MaxDistance = 140
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 236, 180)
	label.TextStrokeTransparency = 0.2
	label.Text = "📍 " .. l.title
	label.Parent = gui
	local p = Instance.new("ProximityPrompt")
	p.ActionText = "Read again"
	p.ObjectText = l.title
	p.HoldDuration = 0
	p.MaxActivationDistance = 12
	p.RequiresLineOfSight = false
	p.Parent = anchor
	p.Triggered:Connect(function(plr)
		plr:SetAttribute("Coach", "📍 " .. l.title .. ": " .. l.fact)
	end)
	model.Parent = folder
	table.insert(spots, { l = l, pos = Vector3.new(l.x, GROUND, l.z) })
end

local function countRegion(plr: Player, region: string): (number, number)
	local n, total = 0, 0
	for _, l in Landmarks.inRegion(region) do
		total += 1
		if plr:GetAttribute("Stamp_lm_" .. l.id) then
			n += 1
		end
	end
	return n, total
end

local function discover(plr: Player, l: Landmarks.Landmark)
	plr:SetAttribute("Stamp_lm_" .. l.id, true)
	tickets(plr).Value += 1
	-- build 119: discoveries count towards your Genius Level (Main.server refreshes it on AwardXP)
	local award = game:GetService("ServerStorage"):FindFirstChild("AwardXP")
	if award and award:IsA("BindableEvent") then
		award:Fire(plr, 5)
	end
	local n, total = countRegion(plr, l.region)
	local name = Landmarks.REGIONS[l.region].name
	plr:SetAttribute("Coach", "📍 DISCOVERED: " .. l.title .. "! " .. l.fact .. " (+1 ticket, " .. n .. " of " .. total .. " in " .. name .. ")")
	-- build 117: the gold GPS line leads on to the nearest place you haven't found in this area
	local here = Vector3.new(l.x :: number, GROUND, l.z :: number)
	local nextL, nextD = nil, math.huge
	for _, o in Landmarks.inRegion(l.region) do
		if not plr:GetAttribute("Stamp_lm_" .. o.id) then
			local d = (Vector3.new(o.x :: number, GROUND, o.z :: number) - here).Magnitude
			if d < nextD then
				nextL, nextD = o, d
			end
		end
	end
	if nextL then
		plr:SetAttribute("PlanTo", Vector3.new(nextL.x :: number, GROUND, nextL.z :: number))
		plr:SetAttribute("PlanText", "📍 Next: " .. nextL.title)
	else
		plr:SetAttribute("PlanTo", nil)
		plr:SetAttribute("PlanText", nil)
	end
	if n >= total then
		tickets(plr).Value += 5
		plr:SetAttribute("FlashText", "🏅 " .. name .. " EXPERT! All " .. total .. " places found. +5 tickets")
	else
		plr:SetAttribute("FlashText", "📍 " .. l.title .. "  " .. n .. "/" .. total .. " in " .. name)
	end
end

task.spawn(function()
	while true do
		task.wait(0.5)
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local pos = root.Position
				for _, s in spots do
					if math.abs(pos.X - s.pos.X) < 13 and math.abs(pos.Z - s.pos.Z) < 13 and not plr:GetAttribute("Stamp_lm_" .. s.l.id) then
						discover(plr, s.l)
					end
				end
			end
		end
	end
end)
