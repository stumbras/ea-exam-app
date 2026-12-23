-- WorldRegions.server.luau (build 84)
-- A much bigger map (owner: islands, a ferry, bridges, mountains; one side like Florida, one like
-- California, one like Colorado). Every region is a place you can drive to on real roads, and the
-- GPS knows the roads (RoadGraph.STREETS has the same lines). No brand names.
--   SOUTH  Florida: a long sea bridge (like the Keys) to a beach town with palm trees, a lighthouse,
--          a swamp with a friendly alligator statue and an orange grove.
--   NORTH  California: a big red suspension bridge over the bay to golden hills, tall redwoods,
--          a pier with a turning big wheel and a hillside letters sign.
--   WEST   Colorado: a highway into snowy mountains, pine forest and a lake.
--   EAST   Tropical island: a ferry from the airport to the far island, with a volcano and a chest.
-- Ground height matches the main island (terrain grass to y 0, streets at y 2).

local Players = game:GetService("Players")
local RoadGraph = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RoadGraph"))

-- Wait for the main island (HubBuilder) so our terrain is filled after its water.
workspace:WaitForChild("GeniusAcademy", 60)
task.wait(1)

local Polish = require(script.Parent:WaitForChild("Polish"))

local terrain = workspace.Terrain
local folder = Instance.new("Folder")
folder.Name = "WorldRegions"
folder.Parent = workspace
-- build 110: each region road is as wide as RoadGraph says (bridges 22 like their decks), minus the
-- 5 that Polish.path adds back
local function regionWidth(a: Vector3, b: Vector3): number
	for _, s in RoadGraph.STREETS do
		local along = if s[1] == s[3] then (a.X == s[1] and b.X == s[1]) else (a.Z == s[2] and b.Z == s[2])
		if along then
			local lo, hi = if s[1] == s[3] then math.min(s[2], s[4]) else math.min(s[1], s[3]), if s[1] == s[3] then math.max(s[2], s[4]) else math.max(s[1], s[3])
			local ma, mb = if s[1] == s[3] then a.Z else a.X, if s[1] == s[3] then b.Z else b.X
			if math.min(ma, mb) >= lo - 1 and math.max(ma, mb) <= hi + 1 then
				return (s[5] or 16) - 5
			end
		end
	end
	return 11
end
local roads = Instance.new("Folder")
roads.Name = "RegionRoads"
roads.Parent = folder

local GROUND = 2
local smooth = Enum.Material.SmoothPlastic

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, solid: boolean): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

local function billboard(adornee: BasePart, text: string, color: Color3, size: Vector2, up: number, far: number)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(size.X, size.Y)
	gui.StudsOffset = Vector3.new(0, up, 0)
	gui.MaxDistance = far
	gui.Parent = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Text = text
	label.Parent = gui
end

-- A big roadside sign: two posts and a board with words on both faces.
local function bigSign(parent: Instance, at: Vector3, text: string, board: Color3, ink: Color3, facing: number)
	-- build 110: roads are wider; a 16-wide sign stands fully on the verge
	local vx, vz = RoadGraph.toVerge(at.X, at.Z, 7.5)
	at = Vector3.new(vx, at.Y, vz)
	local cf = CFrame.new(at) * CFrame.Angles(0, math.rad(facing), 0)
	for _, x in { -6, 6 } do
		part(parent, "SignPost", Vector3.new(0.6, 9, 0.6), cf * CFrame.new(x, 4.5, 0), Color3.fromRGB(71, 85, 105), Enum.Material.Metal, true)
	end
	local b = part(parent, "SignBoard", Vector3.new(16, 5, 0.6), cf * CFrame.new(0, 8.5, 0), board, smooth, true)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(640, 200)
		gui.Parent = b
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = ink
		label.Text = text
		label.Parent = gui
	end
end

-- A fact stone you can read: shows its fact to anyone who walks up (CoachToast).
type Fact = { at: Vector3, text: string }
local facts: { Fact } = {}
local function factStone(parent: Instance, at: Vector3, title: string, text: string, color: Color3)
	local stone = part(parent, "FactStone", Vector3.new(3, 4, 1.2), CFrame.new(at + Vector3.new(0, 2, 0)), color, Enum.Material.Slate, true)
	billboard(stone, "💡 " .. title, Color3.new(1, 1, 1), Vector2.new(200, 40), 4, 70)
	table.insert(facts, { at = at, text = "💡 " .. title .. ": " .. text })
end

-- ---------- Trees ----------
local function palm(parent: Instance, at: Vector3, lean: number)
	local m = Instance.new("Model")
	m.Name = "PalmTree"
	local base = CFrame.new(at) * CFrame.Angles(0, lean, 0)
	for i = 0, 5 do
		part(m, "Trunk", Vector3.new(1.4 - i * 0.08, 2.4, 1.4 - i * 0.08), base * CFrame.new(i * 0.35, 1.2 + i * 2.3, 0), Color3.fromRGB(146, 101, 60), Enum.Material.Wood, i < 2)
	end
	local top = base * CFrame.new(2.1, 14.2, 0)
	for k = 0, 5 do
		local leaf = part(m, "Frond", Vector3.new(1.6, 0.3, 7), top * CFrame.Angles(0, math.rad(k * 60), 0) * CFrame.new(0, 0, -3) * CFrame.Angles(math.rad(-20), 0, 0), Color3.fromRGB(34, 139, 34), Enum.Material.Grass, false)
		leaf.CastShadow = false
	end
	for k = 0, 2 do
		local nut = part(m, "Coconut", Vector3.new(0.9, 0.9, 0.9), top * CFrame.Angles(0, math.rad(k * 120), 0) * CFrame.new(0, -0.6, -0.8), Color3.fromRGB(120, 72, 32), smooth, false)
		nut.Shape = Enum.PartType.Ball
	end
	m.Parent = parent
end

local function pine(parent: Instance, at: Vector3, scale: number)
	local m = Instance.new("Model")
	m.Name = "PineTree"
	part(m, "Trunk", Vector3.new(1.2, 4, 1.2) * scale, CFrame.new(at + Vector3.new(0, 2 * scale, 0)), Color3.fromRGB(101, 67, 33), Enum.Material.Wood, true)
	for i = 0, 3 do
		local w = (7 - i * 1.6) * scale
		local layer = part(m, "Needles", Vector3.new(3 * scale, w, w), CFrame.new(at + Vector3.new(0, (4 + i * 2.6) * scale, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(21, 94, 58), Enum.Material.Grass, false)
		layer.Shape = Enum.PartType.Cylinder
	end
	local snow = part(m, "SnowTip", Vector3.new(1.2, 1.2, 1.2) * scale, CFrame.new(at + Vector3.new(0, 13.4 * scale, 0)), Color3.fromRGB(248, 250, 252), smooth, false)
	snow.Shape = Enum.PartType.Ball
	m.Parent = parent
end

local function redwood(parent: Instance, at: Vector3)
	local m = Instance.new("Model")
	m.Name = "Redwood"
	part(m, "Trunk", Vector3.new(3, 30, 3), CFrame.new(at + Vector3.new(0, 15, 0)), Color3.fromRGB(139, 69, 19), Enum.Material.Wood, true)
	for i = 0, 2 do
		local s = 12 - i * 3
		local crown = part(m, "Crown", Vector3.new(s, 8, s), CFrame.new(at + Vector3.new(0, 22 + i * 7, 0)), Color3.fromRGB(22, 101, 52), Enum.Material.Grass, false)
		crown.Shape = Enum.PartType.Ball
	end
	m.Parent = parent
end

-- Land: grass on top, a sand rim, like the main island (grass top at y 0).
local function land(center: Vector3, size: Vector3)
	terrain:FillBlock(CFrame.new(center.X, -22, center.Z), Vector3.new(size.X + 50, 20, size.Z + 50), Enum.Material.Sand)
	terrain:FillBlock(CFrame.new(center.X, -8, center.Z), Vector3.new(size.X, 16, size.Z), Enum.Material.Grass)
end

-- A stepped mountain: rock layers, snow on the top ones.
local function mountain(at: Vector3, radius: number, height: number, snowFrom: number)
	local layers = 10
	for i = 0, layers - 1 do
		local r = radius * (1 - i / layers)
		local h = height / layers
		local mat = if i >= snowFrom then Enum.Material.Snow elseif i == 0 then Enum.Material.Grass else Enum.Material.Rock
		terrain:FillCylinder(CFrame.new(at.X, i * h + h / 2 - 1, at.Z), h + 2, r, mat)
	end
end

-- A bridge deck over the sea from a to b (straight north-south or east-west), with railings and
-- pillars down into the water, and small ramps at the ends.
local function bridgeDeck(parent: Instance, a: Vector3, b: Vector3, color: Color3)
	local from = Vector3.new(a.X, GROUND - 0.65, a.Z)
	local to = Vector3.new(b.X, GROUND - 0.65, b.Z)
	local length = (to - from).Magnitude
	local cf = CFrame.lookAt((from + to) / 2, to)
	part(parent, "BridgeDeck", Vector3.new(22, 1, length), cf, Color3.fromRGB(148, 163, 184), Enum.Material.Concrete, true)
	-- short ramps from the ground up to the deck at both ends (the tall end of a wedge is its +Z)
	local dir = (to - from).Unit
	for _, e in { { from - dir * 5, from - dir * 10 }, { to + dir * 5, to + dir * 10 } } do
		local ramp = Instance.new("WedgePart")
		ramp.Name = "BridgeRamp"
		ramp.Anchored = true
		ramp.Size = Vector3.new(22, GROUND - 0.15, 10)
		ramp.CFrame = CFrame.lookAt(Vector3.new(e[1].X, (GROUND - 0.15) / 2, e[1].Z), Vector3.new(e[2].X, (GROUND - 0.15) / 2, e[2].Z))
		ramp.Color = Color3.fromRGB(148, 163, 184)
		ramp.Material = Enum.Material.Concrete
		ramp.Parent = parent
	end
	for _, x in { -10.6, 10.6 } do
		part(parent, "BridgeRail", Vector3.new(0.6, 2.4, length), cf * CFrame.new(x, 1.7, 0), color, Enum.Material.Metal, true)
	end
	local n = math.floor(length / 40)
	for i = 0, n do
		local z = -length / 2 + i * (length / math.max(1, n))
		for _, x in { -7, 7 } do
			part(parent, "BridgePillar", Vector3.new(3, 36, 3), cf * CFrame.new(x, -18.5, z), Color3.fromRGB(100, 116, 139), Enum.Material.Concrete, true)
		end
	end
	Polish.path(a, b, roads, regionWidth(a, b))
end

-- ======================================================================
-- SOUTH: FLORIDA
-- ======================================================================
local florida = Instance.new("Folder")
florida.Name = "Florida"
florida.Parent = folder
land(Vector3.new(0, 0, -560), Vector3.new(420, 0, 260))
Polish.path(v(0, -116), v(0, -186), roads, regionWidth(v(0, -116), v(0, -186)))
bridgeDeck(florida, v(0, -186), v(0, -432), Color3.fromRGB(56, 189, 248))
Polish.path(v(0, -432), v(0, -660), roads, regionWidth(v(0, -432), v(0, -660)))
Polish.path(v(-180, -540), v(180, -540), roads, regionWidth(v(-180, -540), v(180, -540)))
bigSign(florida, Vector3.new(16, GROUND, -446), "WELCOME TO FLORIDA ☀️", Color3.fromRGB(14, 165, 233), Color3.new(1, 1, 1), 180)
bigSign(folder, Vector3.new(16, GROUND, -150), "FLORIDA ↓  over the sea bridge", Color3.fromRGB(14, 165, 233), Color3.new(1, 1, 1), 0)

-- Palm trees along the streets and the beach
for i = 0, 11 do
	-- build 110: no palm in the middle of the cross street at z -540 (owner: "stuff in the road")
	for _, pz in { { -14, -450 - i * 18, 37 }, { 14, -459 - i * 18, 53 } } do
		if math.abs(pz[2] + 540) > 11 then
			palm(florida, Vector3.new(pz[1], GROUND - 2, pz[2]), math.rad(i * pz[3]))
		end
	end
end
for i = 0, 13 do
	palm(florida, Vector3.new(-195 + i * 30, GROUND - 2, -684), math.rad(i * 71))
end
-- Lighthouse on the south-east beach, with a turning lamp
local lightAt = Vector3.new(180, GROUND - 2, -670)
for i = 0, 7 do
	part(florida, "LighthouseRing", Vector3.new(8 - i * 0.4, 5, 8 - i * 0.4), CFrame.new(lightAt + Vector3.new(0, 2.5 + i * 5, 0)), if i % 2 == 0 then Color3.new(1, 1, 1) else Color3.fromRGB(220, 38, 38), smooth, true)
end
part(florida, "LighthouseTop", Vector3.new(6, 5, 6), CFrame.new(lightAt + Vector3.new(0, 42.5, 0)), Color3.fromRGB(30, 41, 59), Enum.Material.Glass, true).Transparency = 0.3
local beamPart = part(florida, "LighthouseBeam", Vector3.new(0.6, 0.6, 40), CFrame.new(lightAt + Vector3.new(0, 42.5, 0)), Color3.fromRGB(254, 240, 138), Enum.Material.Neon, false)
beamPart.Transparency = 0.4
billboard(beamPart, "LIGHTHOUSE", Color3.new(1, 1, 1), Vector2.new(160, 36), 8, 250)
factStone(florida, Vector3.new(165, GROUND - 2, -655), "Lighthouse", "Lighthouses flash so ships at night know where the rocks and the coast are. Each one has its own flash pattern.", Color3.fromRGB(220, 38, 38))
-- Swamp with a friendly alligator statue
-- build 98: dig a basin first, then water 2 studs below the grass, so the swamp shows as water
-- (Mac test: at grass level it looked like grass and the airboat drove on it).
terrain:FillBlock(CFrame.new(-130, 0, -620), Vector3.new(64, 8, 44), Enum.Material.Air)
terrain:FillBlock(CFrame.new(-130, -4, -620), Vector3.new(64, 4, 44), Enum.Material.Water)
do
	local g = Vector3.new(-130, GROUND - 3.6, -620) -- alligator half in the water
	part(florida, "GatorBody", Vector3.new(3, 1.4, 12), CFrame.new(g), Color3.fromRGB(63, 98, 18), Enum.Material.Slate, true)
	part(florida, "GatorHead", Vector3.new(2.4, 1, 4), CFrame.new(g + Vector3.new(0, 0.1, -7.5)), Color3.fromRGB(77, 124, 15), Enum.Material.Slate, true)
	part(florida, "GatorTail", Vector3.new(1.2, 0.8, 7), CFrame.new(g + Vector3.new(0, -0.2, 9)), Color3.fromRGB(63, 98, 18), Enum.Material.Slate, true)
	for _, x in { -0.7, 0.7 } do
		local eye = part(florida, "GatorEye", Vector3.new(0.6, 0.6, 0.6), CFrame.new(g + Vector3.new(x, 0.9, -6.6)), Color3.fromRGB(250, 204, 21), Enum.Material.Neon, false)
		eye.Shape = Enum.PartType.Ball
	end
end
factStone(florida, Vector3.new(-95, GROUND - 2, -600), "Swamp", "Florida's wetlands are home to alligators. They have lived on Earth since the time of the dinosaurs!", Color3.fromRGB(63, 98, 18))
-- Orange grove
for row = 0, 2 do
	for col = 0, 3 do
		local at = Vector3.new(90 + col * 14, GROUND - 2, -480 - row * 14)
		local tree = Polish.tree(at, florida, 0.8)
		if tree then
			for k = 0, 3 do
				local o = part(florida, "Orange", Vector3.new(0.9, 0.9, 0.9), CFrame.new(at + Vector3.new(math.cos(k * 1.6) * 2.2, 7 + (k % 2), math.sin(k * 1.6) * 2.2)), Color3.fromRGB(249, 115, 22), smooth, false)
				o.Shape = Enum.PartType.Ball
			end
		end
	end
end
factStone(florida, Vector3.new(80, GROUND - 2, -500), "Oranges", "Florida grows more oranges than almost anywhere in the USA. One orange has your whole day's vitamin C.", Color3.fromRGB(249, 115, 22))
-- Beach houses
for i, c in { Color3.fromRGB(244, 114, 182), Color3.fromRGB(96, 165, 250), Color3.fromRGB(250, 204, 21), Color3.fromRGB(74, 222, 128) } do
	local at = Vector3.new(-170 + i * 26, GROUND - 2, -515)
	part(florida, "BeachHouse", Vector3.new(14, 9, 12), CFrame.new(at + Vector3.new(0, 4.5, 0)), c, smooth, true)
	part(florida, "BeachRoof", Vector3.new(15, 1, 13), CFrame.new(at + Vector3.new(0, 9.5, 0)), Color3.new(1, 1, 1), smooth, true)
	part(florida, "BeachDoor", Vector3.new(3, 5, 0.3), CFrame.new(at + Vector3.new(0, 2.5, -6.1)), Color3.fromRGB(30, 41, 59), smooth, false)
end
factStone(florida, Vector3.new(30, GROUND - 2, -440), "Sea bridge", "Florida's Keys are islands joined by 42 bridges. The longest is about 7 miles long!", Color3.fromRGB(14, 165, 233))

-- ======================================================================
-- NORTH: CALIFORNIA
-- ======================================================================
local california = Instance.new("Folder")
california.Name = "California"
california.Parent = folder
land(Vector3.new(-85, 0, 560), Vector3.new(420, 0, 260))
Polish.path(v(-85, 120), v(-85, 166), roads, regionWidth(v(-85, 120), v(-85, 166)))
bridgeDeck(california, v(-85, 166), v(-85, 432), Color3.fromRGB(200, 40, 30))
Polish.path(v(-85, 432), v(-85, 660), roads, regionWidth(v(-85, 432), v(-85, 660)))
Polish.path(v(-260, 560), v(90, 560), roads, regionWidth(v(-260, 560), v(90, 560)))
bigSign(california, Vector3.new(-69, GROUND, 446), "WELCOME TO CALIFORNIA 🌉", Color3.fromRGB(234, 179, 8), Color3.fromRGB(30, 41, 59), 0)
bigSign(folder, Vector3.new(-69, GROUND, 108), "CALIFORNIA ↑  over the red bridge", Color3.fromRGB(200, 40, 30), Color3.new(1, 1, 1), 180)
-- Suspension bridge: two red towers, sagging main cables and hangers
do
	local RED = Color3.fromRGB(200, 40, 30)
	local towers = { 215, 385 }
	local TOP = 72
	for _, tz in towers do
		for _, x in { -13, 13 } do
			part(california, "BridgeTower", Vector3.new(4, TOP + 30, 4), CFrame.new(-85 + x, TOP / 2 - 15, tz), RED, Enum.Material.Metal, true)
		end
		for _, y in { 30, 55, TOP - 2 } do
			part(california, "TowerBeam", Vector3.new(26, 3, 3), CFrame.new(-85, y, tz), RED, Enum.Material.Metal, true)
		end
	end
	-- cable height along the bridge: towers high, middle low, ends down at the deck
	local function cableY(z: number): number
		if z < towers[1] then
			return GROUND + 4 + (TOP - GROUND - 4) * (z - 166) / (towers[1] - 166)
		elseif z > towers[2] then
			return GROUND + 4 + (TOP - GROUND - 4) * (432 - z) / (432 - towers[2])
		end
		local mid = (towers[1] + towers[2]) / 2
		local half = (towers[2] - towers[1]) / 2
		local t = (z - mid) / half
		return 18 + (TOP - 18) * t * t
	end
	for _, x in { -12, 12 } do
		local z = 166
		while z < 432 do
			local z2 = math.min(432, z + 6)
			local a = Vector3.new(-85 + x, cableY(z), z)
			local b = Vector3.new(-85 + x, cableY(z2), z2)
			part(california, "Cable", Vector3.new(0.8, 0.8, (b - a).Magnitude + 0.4), CFrame.lookAt((a + b) / 2, b), RED, Enum.Material.Metal, false)
			if math.floor(z) % 12 == 10 and cableY(z) > GROUND + 6 then
				local h = cableY(z) - GROUND
				part(california, "Hanger", Vector3.new(0.3, h, 0.3), CFrame.new(-85 + x, GROUND + h / 2, z), RED, Enum.Material.Metal, false)
			end
			z = z2
		end
	end
end
factStone(california, Vector3.new(-60, GROUND - 2, 450), "Suspension bridge", "The road hangs from steel cables. The cables pull up while gravity pulls down, so the bridge stays up.", Color3.fromRGB(200, 40, 30))
-- Golden hills and the big letters sign
local HILLS = { { -250, 54 }, { -160, 58 }, { -40, 62 }, { 60, 66 } }
for _, h in HILLS do
	terrain:FillBall(Vector3.new(h[1], -20, 690), h[2], Enum.Material.Grass)
end
local function hillTop(x: number, z: number): number
	local top = 0
	for _, h in HILLS do
		local d2 = (x - h[1]) ^ 2 + (z - 690) ^ 2
		if d2 < h[2] * h[2] then
			top = math.max(top, -20 + math.sqrt(h[2] * h[2] - d2))
		end
	end
	return top
end
do
	local word = "CALIFORNIA"
	for i = 1, #word do
		local letter = part(california, "HillLetter", Vector3.new(7, 9, 1), CFrame.new(-190 + i * 9, hillTop(-190 + i * 9, 672) + 4, 672) * CFrame.Angles(math.rad(-15), 0, 0), Color3.new(1, 1, 1), smooth, true)
		for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
			local gui = Instance.new("SurfaceGui")
			gui.Face = face
			gui.CanvasSize = Vector2.new(140, 180)
			gui.Parent = letter
			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.Font = Enum.Font.FredokaOne
			label.TextScaled = true
			label.TextColor3 = Color3.fromRGB(30, 41, 59)
			label.Text = string.sub(word, i, i)
			label.Parent = gui
		end
	end
end
-- Redwood grove
for i = 0, 9 do
	redwood(california, Vector3.new(40 + (i % 5) * 16, GROUND - 2, 600 + (i // 5) * 18))
end
factStone(california, Vector3.new(30, GROUND - 2, 580), "Redwoods", "California's redwoods are the tallest trees on Earth. The tallest is about 380 feet, taller than a 30-floor building!", Color3.fromRGB(22, 101, 52))
-- Pier with a turning big wheel, out over the sea on the west side
local wheelHub: BasePart
local wheelArms: { BasePart } = {}
local wheelCars: { BasePart } = {}
do
	local pierFrom = Vector3.new(-296, GROUND - 0.6, 520)
	local pierTo = Vector3.new(-380, GROUND - 0.6, 520)
	part(california, "Pier", Vector3.new(84, 1, 16), CFrame.new((pierFrom + pierTo) / 2), Color3.fromRGB(161, 98, 7), Enum.Material.WoodPlanks, true)
	for x = -300, -376, -12 do
		for _, z in { 513, 527 } do
			part(california, "PierPost", Vector3.new(1.5, 36, 1.5), CFrame.new(x, -16, z), Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true)
		end
	end
	Polish.path(v(-260, 560), v(-260, 520), roads, 3)
	Polish.path(v(-260, 520), v(-296, 520), roads, 3)
	local hubAt = Vector3.new(-366, 30, 520)
	for _, x in { -4, 4 } do
		part(california, "WheelLeg", Vector3.new(1.5, 30, 1.5), CFrame.new(hubAt.X, 16, hubAt.Z + x), Color3.fromRGB(226, 232, 240), Enum.Material.Metal, true)
	end
	wheelHub = part(california, "WheelHub", Vector3.new(2, 3, 3), CFrame.new(hubAt), Color3.fromRGB(226, 232, 240), Enum.Material.Metal, false)
	for k = 0, 11 do
		local arm = part(california, "WheelArm", Vector3.new(0.5, 24, 0.5), CFrame.new(hubAt), Color3.fromRGB(244, 63, 94), Enum.Material.Neon, false)
		table.insert(wheelArms, arm)
		local car = part(california, "WheelCar", Vector3.new(3, 3, 3), CFrame.new(hubAt), Color3.fromHSV(k / 12, 0.6, 1), smooth, false)
		table.insert(wheelCars, car)
	end
	billboard(wheelHub, "BIG WHEEL", Color3.fromRGB(244, 63, 94), Vector2.new(160, 36), 16, 250)
end
factStone(california, Vector3.new(-280, GROUND - 2, 530), "Pacific Ocean", "California is on the Pacific, the biggest and deepest ocean on Earth.", Color3.fromRGB(14, 165, 233))

-- ======================================================================
-- WEST: COLORADO
-- ======================================================================
local colorado = Instance.new("Folder")
colorado.Name = "Colorado"
colorado.Parent = folder
land(Vector3.new(-480, 0, 60), Vector3.new(560, 0, 420))
terrain:FillBlock(CFrame.new(-200, -8, 60), Vector3.new(70, 16, 44), Enum.Material.Grass) -- neck to the main island
Polish.path(v(-141, 60), v(-700, 60), roads, regionWidth(v(-141, 60), v(-700, 60)))
Polish.path(v(-450, -100), v(-450, 220), roads, regionWidth(v(-450, -100), v(-450, 220)))
bigSign(colorado, Vector3.new(-222, GROUND, 74), "WELCOME TO COLORADO ⛰️", Color3.fromRGB(22, 101, 52), Color3.new(1, 1, 1), 90)
mountain(Vector3.new(-350, 0, -80), 70, 90, 7)
mountain(Vector3.new(-560, 0, 180), 90, 120, 7)
mountain(Vector3.new(-640, 0, -60), 80, 110, 7)
mountain(Vector3.new(-330, 0, 200), 60, 70, 8)
terrain:FillBlock(CFrame.new(-300, -2, 110), Vector3.new(60, 4, 40), Enum.Material.Water)
factStone(colorado, Vector3.new(-262, GROUND - 2, 90), "Mountain lake", "Snow on the mountains melts in spring and fills lakes and rivers with fresh water.", Color3.fromRGB(14, 165, 233))
factStone(colorado, Vector3.new(-430, GROUND - 2, 75), "14ers", "Colorado has 58 mountains over 14,000 feet high. Up there the air is thin, so you breathe faster.", Color3.fromRGB(100, 116, 139))
factStone(colorado, Vector3.new(-470, GROUND - 2, -40), "Snow", "It is colder high up. About every 1,000 feet you climb, the air gets about 3 to 5 degrees colder.", Color3.fromRGB(226, 232, 240))
-- Pine forest, kept off the roads, mountains and lake
do
	local mountains = { { -350, -80, 75 }, { -560, 180, 95 }, { -640, -60, 85 }, { -330, 200, 65 } }
	local function clear(x: number, z: number): boolean
		if math.abs(z - 60) < 14 or math.abs(x + 450) < 14 then
			return false
		end
		if x > -330 and x < -268 and z > 86 and z < 134 then
			return false
		end
		for _, m in mountains do
			if (Vector2.new(x, z) - Vector2.new(m[1], m[2])).Magnitude < m[3] then
				return false
			end
		end
		return x < -230 and x > -750 and z > -140 and z < 260
	end
	local placed = 0
	local seed = 7
	for _ = 1, 400 do
		seed = (seed * 1103515245 + 12345) % 2147483648
		local x = -750 + (seed % 520)
		seed = (seed * 1103515245 + 12345) % 2147483648
		local z = -140 + (seed % 400)
		if clear(x, z) then
			pine(colorado, Vector3.new(x, GROUND - 2, z), 1 + (seed % 5) / 10)
			placed += 1
			if placed >= 70 then
				break
			end
		end
	end
end

-- ======================================================================
-- EAST: TROPICAL ISLAND and the FERRY
-- ======================================================================
local tropic = Instance.new("Folder")
tropic.Name = "TropicalIsland"
tropic.Parent = folder
local ISLAND = Vector3.new(535, 0, 0) -- around the far runway island of Sky Pilot
terrain:FillCylinder(CFrame.new(ISLAND.X, -18, ISLAND.Z), 44, 72, Enum.Material.Sand)
terrain:FillCylinder(CFrame.new(ISLAND.X, -14, ISLAND.Z), 36, 60, Enum.Material.Grass)
-- volcano on the south side, with glowing lava and smoke
do
	local at = Vector3.new(540, 0, -42)
	for i = 0, 5 do
		terrain:FillCylinder(CFrame.new(at.X, 4 + i * 3, at.Z), 4, 18 - i * 2.6, Enum.Material.Basalt)
	end
	local lava = part(tropic, "Lava", Vector3.new(1, 5, 5), CFrame.new(at + Vector3.new(0, 20, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(249, 115, 22), Enum.Material.Neon, false)
	lava.Shape = Enum.PartType.Cylinder
	local smoke = Instance.new("ParticleEmitter")
	smoke.Color = ColorSequence.new(Color3.fromRGB(148, 163, 184))
	smoke.Transparency = NumberSequence.new(0.3, 1)
	smoke.Size = NumberSequence.new(3, 12)
	smoke.Lifetime = NumberRange.new(3, 6)
	smoke.Speed = NumberRange.new(4, 8)
	smoke.Rate = 6
	smoke.Parent = lava
	factStone(tropic, Vector3.new(515, 4, -30), "Volcano", "Volcanoes are openings where melted rock called magma comes up from deep inside the Earth. Hawaii's islands were made by volcanoes!", Color3.fromRGB(249, 115, 22))
end
for i = 0, 9 do
	local a = i * math.pi * 2 / 10
	palm(tropic, Vector3.new(ISLAND.X + math.cos(a) * 52, 4, ISLAND.Z + math.sin(a) * 52), a)
end
-- treasure chest: tickets once every 5 minutes per player
local chestPaid: { [Player]: number } = {}
do
	local at = Vector3.new(560, 4, 38)
	local chest = part(tropic, "TreasureChest", Vector3.new(4, 2.6, 2.6), CFrame.new(at + Vector3.new(0, 1.3, 0)), Color3.fromRGB(146, 64, 14), Enum.Material.Wood, true)
	part(tropic, "ChestLid", Vector3.new(4.1, 0.8, 2.7), CFrame.new(at + Vector3.new(0, 3, 0)), Color3.fromRGB(202, 138, 4), Enum.Material.Metal, false)
	billboard(chest, "🏴‍☠️ TREASURE", Color3.fromRGB(250, 204, 21), Vector2.new(160, 36), 4, 90)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Open"
	prompt.ObjectText = "Treasure chest"
	prompt.HoldDuration = 0 -- build 91: a tap opens it (the hold confused testers)
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = chest
	prompt.Triggered:Connect(function(plr)
		local now = os.clock()
		if (chestPaid[plr] or 0) > now then
			plr:SetAttribute("Coach", "🏴‍☠️ Empty for now. The chest refills in " .. math.ceil((chestPaid[plr] - now) / 60) .. " minutes.")
			return
		end
		chestPaid[plr] = now + 300
		local d = plr:FindFirstChild("AppData")
		local t = d and d:FindFirstChild("Tickets")
		if t and t:IsA("IntValue") then
			t.Value += 3
		end
		plr:SetAttribute("Coach", "🏴‍☠️ TREASURE! +3 tickets. Pirates sailed the Caribbean about 300 years ago, but most treasure maps were made up in stories!")
	end)
end

-- Ferry: airport dock to the island dock and back, carrying whoever stands on the deck.
local FERRY_Z = -30
local DOCK_A = 262 -- ferry stop beside the airport dock
local DOCK_B = 459 -- ferry stop beside the island dock
part(tropic, "FerryDockAirport", Vector3.new(26, 1, 8), CFrame.new(243, 3.5, FERRY_Z), Color3.fromRGB(161, 98, 7), Enum.Material.WoodPlanks, true)
part(tropic, "FerryDockIsland", Vector3.new(26, 1, 8), CFrame.new(478, 3.5, FERRY_Z), Color3.fromRGB(161, 98, 7), Enum.Material.WoodPlanks, true)
local ferry = Instance.new("Model")
ferry.Name = "Ferry"
local deck = part(ferry, "Deck", Vector3.new(14, 1, 9), CFrame.new(DOCK_A, 2.5, FERRY_Z), Color3.fromRGB(226, 232, 240), Enum.Material.WoodPlanks, true)
part(ferry, "HullL", Vector3.new(16, 2.5, 1), CFrame.new(DOCK_A, 1.4, FERRY_Z - 5), Color3.fromRGB(37, 99, 235), smooth, true)
part(ferry, "HullR", Vector3.new(16, 2.5, 1), CFrame.new(DOCK_A, 1.4, FERRY_Z + 5), Color3.fromRGB(37, 99, 235), smooth, true)
part(ferry, "Cabin", Vector3.new(5, 5, 6), CFrame.new(DOCK_A + 4, 5.5, FERRY_Z), Color3.new(1, 1, 1), smooth, true)
part(ferry, "Funnel", Vector3.new(1.6, 3, 1.6), CFrame.new(DOCK_A + 4, 9.5, FERRY_Z), Color3.fromRGB(220, 38, 38), smooth, false)
for _, z in { -4.4, 4.4 } do
	part(ferry, "Rail", Vector3.new(14, 1.4, 0.3), CFrame.new(DOCK_A, 3.7, FERRY_Z + z), Color3.fromRGB(30, 41, 59), Enum.Material.Metal, true)
end
ferry.PrimaryPart = deck
billboard(deck, "⛴️ FERRY", Color3.new(1, 1, 1), Vector2.new(160, 40), 10, 200)
ferry.Parent = tropic
factStone(tropic, Vector3.new(228, 4, FERRY_Z - 8), "Ferry", "Boats float because they push aside water that weighs as much as the boat. That is buoyancy!", Color3.fromRGB(37, 99, 235))

local riders: { [Player]: WeldConstraint } = {}

local function onDeck(root: BasePart, x: number): boolean
	local p = root.Position
	return math.abs(p.X - x) < 7.5 and math.abs(p.Z - FERRY_Z) < 4.8 and p.Y > 1 and p.Y < 10
end

local function board(x: number)
	for _, plr in Players:GetPlayers() do
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and root:IsA("BasePart") and onDeck(root, x) and not riders[plr] then
			hum.PlatformStand = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = deck
			weld.Part1 = root
			weld.Parent = deck
			riders[plr] = weld
			plr:SetAttribute("Coach", "⛴️ All aboard! Hold on, the ferry is leaving.")
		end
	end
end

local function landAll(toIsland: boolean)
	for plr, weld in riders do
		weld:Destroy()
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		-- build 91: step everyone onto the dock, so nobody rides back by accident (Mac play test)
		if root and root:IsA("BasePart") then
			root.CFrame = CFrame.new(if toIsland then 484 else 238, 7, FERRY_Z)
		end
		if hum then
			hum.PlatformStand = false
		end
		plr:SetAttribute("Coach", if toIsland then "🏝️ Welcome to Tropical Island! Find the treasure chest and the volcano." else "✈️ Back at the airport.")
	end
	table.clear(riders)
end

task.spawn(function()
	local x = DOCK_A
	local goingOut = true
	while true do
		task.wait(10) -- wait at the dock
		board(x)
		local target = if goingOut then DOCK_B else DOCK_A
		local from = x
		local t = 0
		local trip = 14
		while t < trip do
			t += task.wait(0.05)
			local f = math.min(1, t / trip)
			local ease = f * f * (3 - 2 * f)
			x = from + (target - from) * ease
			ferry:PivotTo(CFrame.new(x, 2.5 + math.sin(t * 2) * 0.15, FERRY_Z))
		end
		x = target
		ferry:PivotTo(CFrame.new(x, 2.5, FERRY_Z))
		landAll(goingOut)
		goingOut = not goingOut
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	local weld = riders[plr]
	if weld then
		weld:Destroy()
		riders[plr] = nil
	end
	chestPaid[plr] = nil
end)

-- ---------- Turning things and fact stones ----------
task.spawn(function()
	local t = 0
	while true do
		local dt = task.wait(0.05)
		t += dt
		-- lighthouse beam turns
		beamPart.CFrame = CFrame.new(lightAt + Vector3.new(0, 42.5, 0)) * CFrame.Angles(0, t * 0.8, 0) * CFrame.new(0, 0, -20)
		-- big wheel turns
		local hub = wheelHub.Position
		for k, arm in wheelArms do
			local a = t * 0.25 + k * math.pi * 2 / #wheelArms
			arm.CFrame = CFrame.new(hub) * CFrame.Angles(0, 0, a)
			local car = wheelCars[k]
			car.CFrame = CFrame.new(hub + Vector3.new(-math.sin(a) * 12, math.cos(a) * 12, 0))
		end
	end
end)

local told: { [Player]: { [number]: number } } = {}
task.spawn(function()
	while true do
		task.wait(0.6)
		local now = os.clock()
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and not plr:GetAttribute("OnJob") then
				local seen = told[plr] or {}
				told[plr] = seen
				for i, f in facts do
					if (seen[i] or 0) < now and (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(f.at.X, 0, f.at.Z)).Magnitude < 9 then
						seen[i] = now + 60
						plr:SetAttribute("Coach", f.text)
						break
					end
				end
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(plr)
	told[plr] = nil
end)
