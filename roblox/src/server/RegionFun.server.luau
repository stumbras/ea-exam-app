-- RegionFun.server.luau (build 93)
-- Two more "something to do and learn" spots for empty parts of the big map (owner: no empty spaces).
--   California: GOLD RUSH CREEK. Pan for 8 gold nuggets in a creek beside a miner's cabin.
--               Gold Rush history facts, and a weight sum at the end.
--   Colorado:   DINO DIG. Dig up 6 fossil bones in a sand pit. Each bone you find appears on a
--               Stegosaurus skeleton (Colorado's state fossil). Fossil facts.
-- Tickets for each find and a bonus for finishing. Kid-safe: digging and panning only.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Collect = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Collect"))

workspace:WaitForChild("GeniusAcademy", 60)
task.wait(2) -- after the region land is filled

-- build 102: Mac's raycast shows the real grass surface on the region land is y 2 (terrain filled to 0 shows
-- its surface about 2 studs higher). Everything below was laid out as if the grass were at GROUND - 2, so
-- GROUND here is 4: that puts the boards, sparkles, mounds and paths on top of the grass instead of under it.
local GROUND = 4
local smooth = Enum.Material.SmoothPlastic
-- build 104: one Random per server for answer shuffles (Mac saw the chess answer on button 1 six times in a row)
local rng = Random.new()
local function shuffle(list: { string })
	for i = #list, 2, -1 do
		local j = rng:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
end
local folder = Instance.new("Folder")
folder.Name = "RegionFun"
folder.Parent = workspace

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

local function billboard(adornee: BasePart, text: string, color: Color3, up: number, far: number): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(260, 50)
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
	return label
end

local function prompt(parent: BasePart, action: string, object: string, hold: number, onUse: (Player) -> ()): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = hold
	p.MaxActivationDistance = 10
	p.RequiresLineOfSight = false
	p.Parent = parent
	p.Triggered:Connect(onUse)
	return p
end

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

local function sparkle(p: BasePart, color: Color3)
	local glow = Instance.new("PointLight")
	glow.Range = 9
	glow.Brightness = 0.8
	glow.Color = color
	glow.Parent = p
	local fx = Instance.new("ParticleEmitter")
	fx.Rate = 4
	fx.Lifetime = NumberRange.new(0.6, 1.1)
	fx.Speed = NumberRange.new(1, 2)
	fx.Size = NumberSequence.new(0.35)
	fx.Color = ColorSequence.new(color)
	fx.LightEmission = 1
	fx.Parent = p
end

-- ======================================================================
-- CALIFORNIA: Gold Rush Creek (empty grass south-west of the Tree Ring Lab)
-- ======================================================================
local GOLD_FACTS = {
	"In January 1848 James Marshall found gold at Sutter's Mill in California. Word spread fast!",
	"People who rushed to California in 1849 were called forty-niners.",
	"About 300,000 people came to California during the Gold Rush.",
	"California became the 31st state in 1850, just two years after gold was found.",
	"Panning works because gold is about 19 times heavier than water. It sinks, the sand washes away.",
	"Gold never rusts. Gold coins from old shipwrecks still shine.",
	"Gold is so soft that a thin piece can be bent with your fingers.",
	"California's nickname is the Golden State.",
}
local CREEK = Vector3.new(-190, GROUND, 490)
local goldRound = Collect.new(#GOLD_FACTS)
do
	-- the creek: a shallow blue strip with rocks on both banks
	part(folder, "Creek", Vector3.new(150, 0.3, 9), CFrame.new(CREEK + Vector3.new(0, -1.75, 0)), Color3.fromRGB(56, 189, 248), Enum.Material.Glass, false).Transparency = 0.25
	for i = 0, 13 do
		local x = -72 + i * 11
		for _, side in { -1, 1 } do
			local r = part(folder, "CreekRock", Vector3.new(2.4 + (i % 3) * 0.6, 1.2, 2), CFrame.new(CREEK + Vector3.new(x + side * 2, -1.4, side * 5.6)) * CFrame.Angles(0, math.rad(i * 37), 0), Color3.fromRGB(120, 113, 108), Enum.Material.Slate, true)
			r.Shape = Enum.PartType.Block
		end
	end
	-- miner's cabin
	local cab = CREEK + Vector3.new(-52, 0, 26)
	part(folder, "CabinWalls", Vector3.new(16, 9, 12), CFrame.new(cab + Vector3.new(0, 2.5, 0)), Color3.fromRGB(146, 64, 14), Enum.Material.WoodPlanks, true)
	part(folder, "CabinRoofA", Vector3.new(18, 1, 8), CFrame.new(cab + Vector3.new(0, 8.4, -3.3)) * CFrame.Angles(math.rad(-30), 0, 0), Color3.fromRGB(87, 83, 78), Enum.Material.Slate, true)
	part(folder, "CabinRoofB", Vector3.new(18, 1, 8), CFrame.new(cab + Vector3.new(0, 8.4, 3.3)) * CFrame.Angles(math.rad(30), 0, 0), Color3.fromRGB(87, 83, 78), Enum.Material.Slate, true)
	part(folder, "CabinDoor", Vector3.new(3.4, 5.6, 0.3), CFrame.new(cab + Vector3.new(2, 0.8, -6.1)), Color3.fromRGB(69, 26, 3), Enum.Material.Wood, false)
	-- a wooden sluice box leaning into the creek
	part(folder, "Sluice", Vector3.new(3, 1, 14), CFrame.new(CREEK + Vector3.new(30, -0.4, -10)) * CFrame.Angles(math.rad(-8), 0, 0), Color3.fromRGB(180, 120, 60), Enum.Material.Wood, true)
	local sign = part(folder, "GoldSign", Vector3.new(0.6, 7, 0.6), CFrame.new(CREEK + Vector3.new(-40, 1.5, -10)), Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true)
	billboard(sign, "⛏️ GOLD RUSH CREEK: pan for 8 nuggets!", Color3.fromRGB(253, 224, 71), 5, 160)
	local board = part(folder, "GoldBoard", Vector3.new(6, 3.5, 0.4), CFrame.new(CREEK + Vector3.new(-40, 2.6, -10.4)), Color3.fromRGB(161, 98, 7), Enum.Material.Wood, false)
	prompt(board, "Read", "How to pan", 0, function(plr)
		plr:SetAttribute("Coach", "⛏️ Walk along the creek and hold E (or tap) at each sparkle to pan. Swirl the water, the light sand washes out and heavy gold stays in the pan!")
	end)
	for i, fact in GOLD_FACTS do
		local x = -64 + (i - 1) * 18
		local spot = part(folder, "GoldSpot", Vector3.new(2.2, 0.4, 2.2), CFrame.new(CREEK + Vector3.new(x, -1.5, ((i % 2) * 2 - 1) * 1.6)), Color3.fromRGB(250, 204, 21), Enum.Material.Neon, false)
		spot.Shape = Enum.PartType.Cylinder
		spot.CFrame = spot.CFrame * CFrame.Angles(0, 0, math.rad(90))
		sparkle(spot, Color3.fromRGB(253, 224, 71))
		prompt(spot, "Pan for gold", "Gold sparkle", 1.2, function(plr)
			local r = goldRound:take(plr, i)
			if not r.new then
				plr:SetAttribute("Coach", "⛏️ You already panned here. Find the other sparkles: " .. r.count .. " of " .. r.total .. " nuggets.")
				return
			end
			tickets(plr).Value += 1
			if r.done then
				tickets(plr).Value += 3
				plr:SetAttribute("Coach", "🏆 ALL " .. r.total .. " NUGGETS! +1 and +3 bonus tickets. Each nugget weighed 2 ounces: " .. r.total .. " × 2 = " .. (r.total * 2) .. " ounces, which is exactly 1 pound of gold!")
				goldRound:reset(plr)
			else
				plr:SetAttribute("Coach", "⛏️ Nugget " .. r.count .. " of " .. r.total .. "! +1 ticket. " .. fact)
			end
		end)
	end
end

-- ======================================================================
-- COLORADO: Dino Dig (flat grass south of the Colorado road, between two mountains)
-- ======================================================================
local DINO_FACTS = {
	"Stegosaurus is Colorado's state fossil. School kids asked for it, and it became official in 1982.",
	"Stegosaurus lived about 150 million years ago, long before the first people.",
	"The big plates on its back may have helped it stay warm or cool, or show off to other dinosaurs.",
	"The 4 spikes on the tail have a funny nickname: the thagomizer!",
	"Its brain was tiny, only about the size of a lime, even though its body was as long as a bus.",
	"A fossil forms when bones are buried and minerals slowly turn them into stone. Scientists who dig them up are paleontologists.",
}
local DIG = Vector3.new(-490, GROUND, -105)
local skeleton: { { BasePart } } = {}
for k = 1, #DINO_FACTS do
	skeleton[k] = {}
end
local BONE = Color3.fromRGB(245, 238, 220)
local function bone(group: number, name: string, size: Vector3, cf: CFrame)
	local b = part(folder, name, size, cf, BONE, Enum.Material.Limestone, false)
	b.Transparency = 0.85 -- a ghost outline until that bone is dug up
	table.insert(skeleton[group], b)
end
local dinoFound: { [number]: boolean } = {}
local function showBone(group: number, on: boolean)
	dinoFound[group] = on or nil
	for _, b in skeleton[group] do
		b.Transparency = if on then 0 else 0.85
	end
end
do
	-- the pit with a rope fence
	part(folder, "DigPit", Vector3.new(30, 0.4, 22), CFrame.new(DIG + Vector3.new(0, -1.7, 0)), Color3.fromRGB(214, 178, 120), Enum.Material.Sand, false)
	for _, c in { { -15, -11 }, { 15, -11 }, { -15, 11 }, { 15, 11 } } do
		part(folder, "DigPost", Vector3.new(0.6, 4, 0.6), CFrame.new(DIG + Vector3.new(c[1], 0, c[2])), Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true)
	end
	for _, r in { { 0, -11, 30, 0 }, { 0, 11, 30, 0 }, { -15, 0, 0, 22 }, { 15, 0, 0, 22 } } do
		part(folder, "DigRope", Vector3.new(math.max(r[3], 0.2), 0.2, math.max(r[4], 0.2)), CFrame.new(DIG + Vector3.new(r[1], 1.4, r[2])), Color3.fromRGB(250, 204, 21), smooth, false)
	end
	-- tool tent
	part(folder, "DigTent", Vector3.new(10, 0.4, 8), CFrame.new(DIG + Vector3.new(-24, 5, 14)), Color3.fromRGB(34, 197, 94), smooth, true)
	for _, c in { { -28.5, 10.5 }, { -19.5, 10.5 }, { -28.5, 17.5 }, { -19.5, 17.5 } } do
		part(folder, "TentPole", Vector3.new(0.4, 6.6, 0.4), CFrame.new(DIG + Vector3.new(c[1], 1.6, c[2])), Color3.fromRGB(148, 163, 184), Enum.Material.Metal, true)
	end
	local sign = part(folder, "DinoSign", Vector3.new(0.6, 7, 0.6), CFrame.new(DIG + Vector3.new(-17, 1.5, -13)), Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true)
	billboard(sign, "🦕 DINO DIG: dig up 6 fossil bones!", Color3.fromRGB(190, 242, 100), 5, 160)

	-- Stegosaurus skeleton on a stone base beside the pit (6 groups, one per bone you dig)
	local S = DIG + Vector3.new(0, 0, 26)
	part(folder, "DinoBase", Vector3.new(34, 1, 10), CFrame.new(S + Vector3.new(0, -1.5, 0)), Color3.fromRGB(120, 113, 108), Enum.Material.Slate, true)
	-- 1 skull
	bone(1, "DinoSkull", Vector3.new(3.4, 1.6, 1.6), CFrame.new(S + Vector3.new(-14, 4.2, 0)))
	bone(1, "DinoJaw", Vector3.new(2.6, 0.5, 1.2), CFrame.new(S + Vector3.new(-14.4, 3.2, 0)))
	-- 2 neck and backbone
	bone(2, "DinoNeck", Vector3.new(4, 0.9, 0.9), CFrame.new(S + Vector3.new(-10.6, 5.2, 0)) * CFrame.Angles(0, 0, math.rad(-20)))
	bone(2, "DinoSpine", Vector3.new(14, 1.1, 1.1), CFrame.new(S + Vector3.new(-1.5, 7.3, 0)) * CFrame.Angles(0, 0, math.rad(4)))
	for r = 0, 5 do
		bone(2, "DinoRib", Vector3.new(0.4, 4, 5), CFrame.new(S + Vector3.new(-6.5 + r * 2.1, 5.2, 0)))
	end
	-- 3 back plates
	for p = 0, 6 do
		local h = 2.2 + math.sin(p / 6 * math.pi) * 2.4
		bone(3, "DinoPlate", Vector3.new(2.2, h, 0.4), CFrame.new(S + Vector3.new(-7.5 + p * 2.3, 7.8 + h / 2, if p % 2 == 0 then 0.4 else -0.4)) * CFrame.Angles(0, 0, math.rad(45)))
	end
	-- 4 tail and thagomizer
	bone(4, "DinoTail", Vector3.new(10, 0.9, 0.9), CFrame.new(S + Vector3.new(10.3, 5.6, 0)) * CFrame.Angles(0, 0, math.rad(-22)))
	for t = 0, 3 do
		bone(4, "DinoSpike", Vector3.new(0.4, 3, 0.4), CFrame.new(S + Vector3.new(13.3 + (t % 2) * 1.6, 4.9, if t < 2 then 1.4 else -1.4)) * CFrame.Angles(math.rad(if t < 2 then 40 else -40), 0, math.rad(-30)))
	end
	-- 5 front legs, 6 back legs
	for _, z in { -1.8, 1.8 } do
		bone(5, "DinoFrontLeg", Vector3.new(1, 5.6, 1), CFrame.new(S + Vector3.new(-5.5, 1.8, z)))
		bone(6, "DinoBackLeg", Vector3.new(1.4, 7.4, 1.4), CFrame.new(S + Vector3.new(4.5, 2.7, z)))
	end
	local plaque = part(folder, "DinoPlaque", Vector3.new(8, 3, 0.4), CFrame.new(S + Vector3.new(0, -0.2, -5.4)), Color3.fromRGB(161, 98, 7), Enum.Material.Wood, false)
	billboard(plaque, "STEGOSAURUS: Colorado's state fossil", Color3.new(1, 1, 1), 2.5, 70)

	-- buried bones: sand mounds in the pit
	local dinoRound = Collect.new(#DINO_FACTS)
	local names = { "skull", "backbone", "back plates", "tail spikes", "front legs", "back legs" }
	for k, fact in DINO_FACTS do
		local x = -10 + ((k - 1) % 3) * 10
		local z = if k <= 3 then -5 else 5
		local mound = part(folder, "DigMound", Vector3.new(4, 1.4, 4), CFrame.new(DIG + Vector3.new(x, -1.2, z)), Color3.fromRGB(194, 154, 96), Enum.Material.Sand, false)
		mound.Shape = Enum.PartType.Ball
		part(folder, "BoneTip", Vector3.new(1.6, 0.4, 0.4), CFrame.new(DIG + Vector3.new(x + 0.6, -0.4, z)) * CFrame.Angles(0, math.rad(k * 30), math.rad(15)), BONE, Enum.Material.Limestone, false)
		prompt(mound, "Dig", "Fossil", 1.5, function(plr)
			local r = dinoRound:take(plr, k)
			if not r.new then
				plr:SetAttribute("Coach", "🦕 You already dug here. " .. r.count .. " of " .. r.total .. " bones found: try the other mounds!")
				return
			end
			showBone(k, true)
			tickets(plr).Value += 1
			if r.done then
				tickets(plr).Value += 3
				plr:SetAttribute("Coach", "🏆 SKELETON COMPLETE! +1 and +3 bonus tickets. You are a real paleontologist! Look: the whole Stegosaurus stands next to the pit.")
				dinoRound:reset(plr)
			else
				plr:SetAttribute("Coach", "🦴 You found the " .. names[k] .. "! (" .. r.count .. " of " .. r.total .. ", +1 ticket). " .. fact)
			end
		end)
	end
end

-- The skeleton goes back to ghost bones after a while, so the next explorer can rebuild it.
task.spawn(function()
	while true do
		task.wait(240)
		local anyone = false
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and (root.Position - DIG).Magnitude < 60 then
				anyone = true
			end
		end
		if not anyone then
			for k in dinoFound do
				showBone(k, false)
			end
		end
	end
end)

-- ======================================================================
-- FLORIDA: Airboat swamp tour (build 93). A short ride around the swamp past the alligator,
-- with Everglades facts on the way. Riders are held on the boat like the ferry, so nobody falls in.
-- ======================================================================
local SWAMP = Vector3.new(-130, 0, -620) -- swamp water surface: filled to y -2, shows at about y 0 (grass shows at y 2)
local RX, RZ = 24, 15 -- oval route, wide of the alligator statue in the middle
local boat = Instance.new("Model")
boat.Name = "Airboat"
local hull = part(boat, "Hull", Vector3.new(6, 1.2, 10), CFrame.new(), Color3.fromRGB(14, 116, 144), smooth, true)
part(boat, "Bench", Vector3.new(5, 1, 2), CFrame.new(0, 1.1, 1), Color3.fromRGB(250, 250, 250), smooth, true)
part(boat, "FanCage", Vector3.new(1, 6, 6), CFrame.new(0, 3.6, 4.6) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(148, 163, 184), Enum.Material.Metal, false).Transparency = 0.6
local fan = part(boat, "Fan", Vector3.new(0.4, 5, 0.8), CFrame.new(0, 3.6, 4.5), Color3.fromRGB(30, 41, 59), Enum.Material.Metal, false)
part(boat, "Flag", Vector3.new(0.2, 1.6, 2.4), CFrame.new(0, 7.6, 5), Color3.fromRGB(249, 115, 22), smooth, false)
boat.PrimaryPart = hull
billboard(hull, "🐊 AIRBOAT", Color3.fromRGB(190, 242, 100), 6, 140)
local function boatAt(a: number): CFrame
	local p = SWAMP + Vector3.new(math.cos(a) * RX, 0.4, math.sin(a) * RZ)
	local ahead = SWAMP + Vector3.new(math.cos(a + 0.05) * RX, 0.4, math.sin(a + 0.05) * RZ)
	return CFrame.lookAt(p, ahead)
end
-- the boat parts were placed around the origin: move the model to its dock spot
boat:PivotTo(boatAt(math.pi))
boat.Parent = folder

local DOCK = SWAMP + Vector3.new(-RX - 12, 0, 0)
part(folder, "AirboatDock", Vector3.new(12, 1, 6), CFrame.new(DOCK + Vector3.new(2, 1.8, 0)), Color3.fromRGB(161, 98, 7), Enum.Material.WoodPlanks, true) -- top a little above the grass
local dockPost = part(folder, "AirboatPost", Vector3.new(0.8, 5, 0.8), CFrame.new(DOCK + Vector3.new(-3, 3.5, -2.6)), Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true)
billboard(dockPost, "🐊 SWAMP AIRBOAT TOUR", Color3.fromRGB(190, 242, 100), 4, 140)

local SWAMP_FACTS = {
	"🐊 Airboats push themselves with a giant fan, like an airplane propeller, so they glide over shallow water and grass.",
	"🐊 South Florida is the only place on Earth where alligators and crocodiles live side by side.",
	"🐊 The Everglades is really a very wide, very slow river of grass flowing to the sea.",
	"🐊 Manatees, the gentle 'sea cows' of Florida, eat plants. Their closest living relatives are elephants!",
}
local riding = false
local boatRiders: { [Player]: WeldConstraint } = {}
local function dropOff()
	for plr, weld in boatRiders do
		weld:Destroy()
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			root.CFrame = CFrame.new(DOCK + Vector3.new(-2, 5, 0))
		end
		if hum then
			hum.PlatformStand = false
		end
		plr:SetAttribute("Coach", "🐊 Thanks for riding! Swamps clean water like a giant sponge, so they are great for people too.")
	end
	table.clear(boatRiders)
end
prompt(dockPost, "Ride the airboat", "Swamp tour", 0, function(starter)
	if riding then
		starter:SetAttribute("Coach", "🐊 The airboat is out on a tour. It is back in a few seconds!")
		return
	end
	riding = true
	for _, plr in Players:GetPlayers() do
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and root:IsA("BasePart") and (plr == starter or (root.Position - DOCK).Magnitude < 9) then
			hum.Sit = false
			hum.PlatformStand = true
			root.CFrame = hull.CFrame * CFrame.new(0, 3.2, 1)
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hull
			weld.Part1 = root
			weld.Parent = hull
			boatRiders[plr] = weld
			plr:SetAttribute("Coach", "🐊 Hold on! The fan is starting...")
		end
	end
	local a = math.pi
	local t = 0
	local nextFact = 1
	while t < 32 do
		local dt = task.wait(0.05)
		t += dt
		a += dt * (2 * math.pi / 32)
		boat:PivotTo(boatAt(a) * CFrame.new(0, math.sin(t * 3) * 0.12, 0))
		fan.CFrame = hull.CFrame * CFrame.new(0, 3.6, 4.5) * CFrame.Angles(0, 0, t * 25)
		if nextFact <= #SWAMP_FACTS and t > nextFact * 7 then
			for plr in boatRiders do
				plr:SetAttribute("Coach", SWAMP_FACTS[nextFact])
			end
			nextFact += 1
		end
	end
	boat:PivotTo(boatAt(math.pi))
	for plr in boatRiders do
		tickets(plr).Value += 1
	end
	dropOff()
	riding = false
end)
Players.PlayerRemoving:Connect(function(plr)
	local weld = boatRiders[plr]
	if weld then
		weld:Destroy()
		boatRiders[plr] = nil
	end
	goldRound:reset(plr)
end)

-- ======================================================================
-- NEW YORK: Statue of Liberty on the empty south-west corner (build 96), with a 3-question quiz.
-- ======================================================================
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent
local answerEv = remotes:WaitForChild("ActivityAnswer") :: RemoteEvent
local LIB = Vector3.new(-745, GROUND, 330)
do
	local COPPER = Color3.fromRGB(118, 183, 155)
	local STONE = Color3.fromRGB(214, 211, 209)
	local m = folder
	-- stepped pedestal
	part(m, "LibertyBase1", Vector3.new(26, 4, 26), CFrame.new(LIB + Vector3.new(0, 0, 0)), STONE, Enum.Material.Concrete, true)
	part(m, "LibertyBase2", Vector3.new(16, 10, 16), CFrame.new(LIB + Vector3.new(0, 7, 0)), STONE, Enum.Material.Concrete, true)
	part(m, "LibertyBase3", Vector3.new(12, 3, 12), CFrame.new(LIB + Vector3.new(0, 13.5, 0)), Color3.fromRGB(168, 162, 158), Enum.Material.Concrete, true)
	-- robe: stacked, getting narrower
	for i = 0, 5 do
		local w = 7.5 - i * 0.7
		part(m, "LibertyRobe", Vector3.new(w, 3, w * 0.8), CFrame.new(LIB + Vector3.new(0, 16.5 + i * 3, 0)), COPPER, Enum.Material.Metal, true)
	end
	part(m, "LibertyNeck", Vector3.new(1.6, 1.4, 1.6), CFrame.new(LIB + Vector3.new(0, 33.7, 0)), COPPER, Enum.Material.Metal, true)
	part(m, "LibertyHead", Vector3.new(3, 3.4, 3), CFrame.new(LIB + Vector3.new(0, 36, 0)), COPPER, Enum.Material.Metal, true)
	-- crown with 7 rays
	for r = 0, 6 do
		local a = math.rad(-90 + r * 30)
		part(m, "LibertyRay", Vector3.new(0.4, 2.6, 0.4), CFrame.new(LIB + Vector3.new(math.cos(a) * 1.6, 38.4, -math.sin(a) * 0.4 - 1.2)) * CFrame.Angles(math.rad(-25), 0, -a + math.rad(90)), COPPER, Enum.Material.Metal, false)
	end
	-- raised right arm with the torch, tablet in the left arm
	part(m, "LibertyArm", Vector3.new(1.4, 9, 1.4), CFrame.new(LIB + Vector3.new(3.2, 36.5, 0)) * CFrame.Angles(0, 0, math.rad(-12)), COPPER, Enum.Material.Metal, true)
	part(m, "LibertyTorch", Vector3.new(1.8, 2, 1.8), CFrame.new(LIB + Vector3.new(4.2, 41.6, 0)), Color3.fromRGB(202, 138, 4), Enum.Material.Metal, true)
	local flame = part(m, "LibertyFlame", Vector3.new(1.8, 2.6, 1.8), CFrame.new(LIB + Vector3.new(4.2, 43.8, 0)), Color3.fromRGB(253, 186, 116), Enum.Material.Neon, false)
	flame.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Range = 30
	light.Brightness = 2
	light.Color = Color3.fromRGB(253, 186, 116)
	light.Parent = flame
	part(m, "LibertyTablet", Vector3.new(0.8, 4.4, 3), CFrame.new(LIB + Vector3.new(-3.6, 26.5, -1)) * CFrame.Angles(0, 0, math.rad(10)), COPPER, Enum.Material.Metal, true)
	billboard(flame, "🗽 STATUE OF LIBERTY", Color3.fromRGB(167, 243, 208), 5, 300)

	local plaque = part(m, "LibertyPlaque", Vector3.new(7, 4, 0.5), CFrame.new(LIB + Vector3.new(0, 4.5, -13.3)), Color3.fromRGB(161, 98, 7), Enum.Material.Wood, true)
	billboard(plaque, "🗽 Ask Lady Liberty: 3 questions", Color3.new(1, 1, 1), 3, 90)
	local QUIZ = {
		{ q = "The Statue of Liberty is made of copper, which is brown like a penny. Why is she green now?", a = "Copper turns green in air and rain", wrong = { "She was painted green", "Moss grows on her", "Green lights shine on her" }, fact = "Over about 30 years the copper skin made a green coat called a patina. It protects the metal underneath!" },
		{ q = "Her tablet says JULY IV MDCCLXXVI in Roman numerals. What date is that?", a = "July 4, 1776", wrong = { "July 4, 1886", "July 6, 1776", "June 4, 1676" }, fact = "M = 1000, D = 500, CC = 200, L = 50, XX = 20, VI = 6. Add them: 1776, the year the USA declared independence." },
		{ q = "Which country gave the Statue of Liberty to the United States in 1886?", a = "France", wrong = { "England", "Spain", "Italy" }, fact = "It was a gift of friendship. It came across the ocean in 350 pieces packed in 214 crates!" },
	}
	local libTurn: { [Player]: number } = {}
	local libAnswer: { [Player]: number } = {}
	prompt(plaque, "Answer a question", "Lady Liberty", 0, function(plr)
		local k = ((libTurn[plr] or 0) % #QUIZ) + 1
		libTurn[plr] = k
		libAnswer[plr] = k
		local item = QUIZ[k]
		local choices = { item.a, item.wrong[1], item.wrong[2], item.wrong[3] }
		shuffle(choices)
		openEv:FireClient(plr, { kind = "ask", title = "🗽 Lady Liberty asks", body = item.q, token = "libq:" .. k, choices = choices })
	end)
	answerEv.OnServerEvent:Connect(function(plr, token, choice)
		if type(token) ~= "string" or string.sub(token, 1, 5) ~= "libq:" then
			return
		end
		local k = libAnswer[plr]
		if not k then
			return
		end
		libAnswer[plr] = nil
		local item = QUIZ[k]
		if choice == item.a then
			tickets(plr).Value += 1
			plr:SetAttribute("Coach", "🗽 Correct! +1 ticket. " .. item.fact)
		else
			plr:SetAttribute("Coach", "🗽 Not this time: " .. item.a .. ". " .. item.fact)
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		libTurn[plr] = nil
		libAnswer[plr] = nil
	end)
end

-- ======================================================================
-- NEW YORK: Chess Park in City Park (build 97). A giant board shows a "checkmate in one move"
-- puzzle; solve it for tickets and the board sets up the next one. (Tomas loves chess.)
-- ======================================================================
do
	local B = Vector3.new(-595, GROUND, 612) -- board centre; White plays up the board (+z)
	local SQ = 3
	local LIGHT, DARK = Color3.fromRGB(238, 238, 210), Color3.fromRGB(118, 150, 86)
	for f = 1, 8 do
		for r = 1, 8 do
			part(folder, "ChessSquare", Vector3.new(SQ, 0.4, SQ), CFrame.new(B + Vector3.new((4.5 - f) * SQ, -1.8, (r - 4.5) * SQ)), if (f + r) % 2 == 0 then DARK else LIGHT, smooth, false)
		end
	end
	part(folder, "ChessFrame", Vector3.new(SQ * 8 + 2, 0.3, SQ * 8 + 2), CFrame.new(B + Vector3.new(0, -1.95, 0)), Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true)
	local FILES = "abcdefgh"
	local function sq(name: string): Vector3
		local f = string.find(FILES, string.sub(name, 1, 1), 1, true) or 1
		local r = tonumber(string.sub(name, 2, 2)) or 1
		-- file a is on the WEST (+x): a player at the sign faces north (+z), and in Roblox +x is then on the left
		return B + Vector3.new((4.5 - f) * SQ, -1.6, (r - 4.5) * SQ)
	end
	-- file letters and rank numbers round the edge (numbers on the left side as you look up the board)
	for i = 1, 8 do
		local a = part(folder, "ChessLabel", Vector3.new(0.5, 0.5, 0.5), CFrame.new(B + Vector3.new((4.5 - i) * SQ, -1.4, -4.5 * SQ - 1.4)), Color3.new(1, 1, 1), smooth, false)
		a.Transparency = 1
		billboard(a, string.sub(FILES, i, i), Color3.new(1, 1, 1), 0.6, 40).Size = UDim2.fromScale(1, 1)
		local n = part(folder, "ChessLabel", Vector3.new(0.5, 0.5, 0.5), CFrame.new(B + Vector3.new(4.5 * SQ + 1.4, -1.4, (i - 4.5) * SQ)), Color3.new(1, 1, 1), smooth, false)
		n.Transparency = 1
		billboard(n, tostring(i), Color3.new(1, 1, 1), 0.6, 40).Size = UDim2.fromScale(1, 1)
	end

	type Piece = { kind: string, white: boolean, at: string }
	type Puzzle = { title: string, story: string?, pieces: { Piece }, answer: string, wrong: { string }, why: string, from: { [string]: string }? }
	local PUZZLES: { Puzzle } = {
		{
			title = "White to move: checkmate in 1 (back rank)",
			pieces = {
				{ kind = "K", white = true, at = "g1" }, { kind = "R", white = true, at = "a1" },
				{ kind = "K", white = false, at = "g8" }, { kind = "P", white = false, at = "f7" },
				{ kind = "P", white = false, at = "g7" }, { kind = "P", white = false, at = "h7" },
			},
			answer = "Rook to a8",
			wrong = { "Rook to a7", "King to f2", "Rook to b1" },
			why = "The rook checks along the 8th row and Black's own pawns block the king's escape. That's a BACK RANK MATE!",
		},
		{
			title = "White to move: checkmate in 1 (queen and king)",
			pieces = {
				{ kind = "K", white = true, at = "g6" }, { kind = "Q", white = true, at = "a7" },
				{ kind = "K", white = false, at = "h8" },
			},
			answer = "Queen to h7",
			wrong = { "Queen to f7", "Queen to a1", "Queen to d4" },
			why = "The queen on h7 checks the king and covers g8, and your king protects her. Careful: Queen to f7 would be STALEMATE (Black has no move but is not in check), and that is only a draw!",
		},
		{
			title = "White to move: checkmate in 1 (knight trick)",
			pieces = {
				{ kind = "K", white = true, at = "b1" }, { kind = "N", white = true, at = "g5" },
				{ kind = "K", white = false, at = "h8" }, { kind = "R", white = false, at = "g8" },
				{ kind = "P", white = false, at = "g7" }, { kind = "P", white = false, at = "h7" },
			},
			answer = "Knight to f7",
			wrong = { "Knight takes h7", "Knight to e6", "King to c2" },
			why = "The knight jumps to f7 and checks. The king is boxed in by its own rook and pawns: a SMOTHERED MATE!",
		},
		{
			title = "White to move: checkmate in 1 (two rooks ladder)",
			pieces = {
				{ kind = "K", white = true, at = "a1" }, { kind = "R", white = true, at = "a7" }, { kind = "R", white = true, at = "b6" },
				{ kind = "K", white = false, at = "h8" },
			},
			answer = "Rook to b8",
			wrong = { "Rook to b1", "Rook to h7", "King to b2" },
			from = { ["Rook to b8"] = "b6", ["Rook to b1"] = "b6", ["Rook to h7"] = "a7" },
			why = "One rook guards the 7th row, the other checks on the 8th row. The king has no square left: the LADDER MATE!",
		},
		{
			title = "White to move: checkmate in 1 (queen with king help)",
			pieces = {
				{ kind = "K", white = true, at = "e6" }, { kind = "Q", white = true, at = "a1" },
				{ kind = "K", white = false, at = "e8" },
			},
			answer = "Queen to a8",
			wrong = { "Queen to a4", "Queen to e5", "King to d6" },
			why = "The queen checks along the 8th row and your king guards d7, e7 and f7. Queen to a4 is check too, but the king escapes to d8 or f8!",
		},
		{
			title = "White to move: checkmate in 1 (the famous 4-move mate)",
			story = "The game went: 1. e4 e5  2. Bishop c4, Knight c6  3. Queen h5, Knight f6?? Black forgot to guard f7! The whole position is on the big board.",
			pieces = { { kind = "R", white = false, at = "h8" }, { kind = "B", white = false, at = "f8" }, { kind = "K", white = false, at = "e8" }, { kind = "Q", white = false, at = "d8" }, { kind = "B", white = false, at = "c8" }, { kind = "R", white = false, at = "a8" }, { kind = "P", white = false, at = "h7" }, { kind = "P", white = false, at = "g7" }, { kind = "P", white = false, at = "f7" }, { kind = "P", white = false, at = "d7" }, { kind = "P", white = false, at = "c7" }, { kind = "P", white = false, at = "b7" }, { kind = "P", white = false, at = "a7" }, { kind = "N", white = false, at = "f6" }, { kind = "N", white = false, at = "c6" }, { kind = "Q", white = true, at = "h5" }, { kind = "P", white = false, at = "e5" }, { kind = "P", white = true, at = "e4" }, { kind = "B", white = true, at = "c4" }, { kind = "P", white = true, at = "h2" }, { kind = "P", white = true, at = "g2" }, { kind = "P", white = true, at = "f2" }, { kind = "P", white = true, at = "d2" }, { kind = "P", white = true, at = "c2" }, { kind = "P", white = true, at = "b2" }, { kind = "P", white = true, at = "a2" }, { kind = "R", white = true, at = "h1" }, { kind = "N", white = true, at = "g1" }, { kind = "K", white = true, at = "e1" }, { kind = "B", white = true, at = "c1" }, { kind = "N", white = true, at = "b1" }, { kind = "R", white = true, at = "a1" } },
			answer = "Queen takes f7",
			wrong = { "Queen takes e5", "Bishop takes f7", "Queen to g4" },
			why = "Queen takes f7 is SCHOLAR'S MATE. The bishop on c4 protects the queen, so the king can't take her. Guard f7 in your own games!",
		},
	}
	local pieceFolder = Instance.new("Folder")
	pieceFolder.Name = "ChessPieces"
	pieceFolder.Parent = folder
	local HEIGHT = { P = 1.6, N = 2.2, B = 2.6, R = 2.2, Q = 3, K = 3.3 }
	local pieceAt: { [string]: Model } = {}
	local function drawPiece(pc: Piece)
		-- build 110: each piece is its own model so it can slide when a move is played
		local holder = Instance.new("Model")
		holder.Name = "Piece_" .. pc.at
		holder.Parent = pieceFolder
		pieceAt[pc.at] = holder
		local at = sq(pc.at)
		local col = if pc.white then Color3.fromRGB(250, 250, 249) else Color3.fromRGB(41, 37, 36)
		local h = HEIGHT[pc.kind] or 2
		local base = part(holder, "ChessBase", Vector3.new(0.6, 2, 2), CFrame.new(at + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), col, smooth, true)
		base.Shape = Enum.PartType.Cylinder
		local body = part(holder, "ChessBody", Vector3.new(h, 1.2, 1.2), CFrame.new(at + Vector3.new(0, 0.8 + h / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)), col, smooth, true)
		body.Shape = Enum.PartType.Cylinder
		local top = at + Vector3.new(0, 0.8 + h, 0)
		if pc.kind == "P" or pc.kind == "Q" then
			local ball = part(holder, "ChessHead", Vector3.new(1.2, 1.2, 1.2), CFrame.new(top + Vector3.new(0, 0.4, 0)), col, smooth, true)
			ball.Shape = Enum.PartType.Ball
		elseif pc.kind == "B" then
			local mitre = part(holder, "ChessHead", Vector3.new(1, 1.4, 1), CFrame.new(top + Vector3.new(0, 0.5, 0)), col, smooth, true)
			mitre.Shape = Enum.PartType.Ball
			part(holder, "ChessNotch", Vector3.new(0.15, 0.9, 1.05), CFrame.new(top + Vector3.new(0, 0.7, 0)) * CFrame.Angles(0, 0, math.rad(35)), if pc.white then Color3.fromRGB(120, 113, 108) else Color3.fromRGB(214, 211, 209), smooth, false)
		elseif pc.kind == "R" then
			part(holder, "ChessHead", Vector3.new(1.6, 0.8, 1.6), CFrame.new(top + Vector3.new(0, 0.3, 0)), col, smooth, true)
		elseif pc.kind == "N" then
			part(holder, "ChessHead", Vector3.new(0.9, 1.4, 1.8), CFrame.new(top + Vector3.new(0, 0.5, if pc.white then 0.4 else -0.4)) * CFrame.Angles(math.rad(if pc.white then 20 else -20), 0, 0), col, smooth, true)
		elseif pc.kind == "K" then
			part(holder, "ChessCross", Vector3.new(0.4, 1.4, 0.4), CFrame.new(top + Vector3.new(0, 0.6, 0)), Color3.fromRGB(250, 204, 21), Enum.Material.Neon, false)
			part(holder, "ChessCross", Vector3.new(1.1, 0.4, 0.4), CFrame.new(top + Vector3.new(0, 0.8, 0)), Color3.fromRGB(250, 204, 21), Enum.Material.Neon, false)
		end
		if pc.kind == "P" then
			return -- build 102: pawns are easy to spot, and a row of "pawn" labels ran together
		end
		local names = { P = "pawn", N = "knight", B = "bishop", R = "rook", Q = "queen", K = "king" }
		local tag = part(holder, "ChessTag", Vector3.new(0.4, 0.4, 0.4), CFrame.new(top + Vector3.new(0, 2, 0)), col, smooth, false)
		tag.Transparency = 1
		billboard(tag, (names[pc.kind] or "?"), if pc.white then Color3.new(1, 1, 1) else Color3.fromRGB(250, 204, 21), 0.6, 45).Size = UDim2.fromOffset(90, 26)
	end
	-- build 110 (owner: "make chess easier to play, more visual, not just d5 to h6"): the 4 possible
	-- moves are drawn ON the big board as coloured paths with numbers. Walk onto the board and tap a glowing
	-- square to play that move (phone and computer), or pick it in the panel. The piece really slides there.
	local KIND_OF = { Pawn = "P", Knight = "N", Bishop = "B", Rook = "R", Queen = "Q", King = "K" }
	local MARK = {
		{ color = Color3.fromRGB(86, 170, 96), emoji = "🟩" },
		{ color = Color3.fromRGB(70, 140, 200), emoji = "🟦" },
		{ color = Color3.fromRGB(226, 150, 60), emoji = "🟧" },
		{ color = Color3.fromRGB(160, 110, 190), emoji = "🟪" },
	}
	type Move = { text: string, from: string, to: string, n: number }
	local function parseMove(p: Puzzle, text: string): Move
		local to = string.sub(text, -2)
		local from = p.from and p.from[text]
		if not from then
			local kind = KIND_OF[string.match(text, "^(%a+)") or ""] or "P"
			for _, pc in p.pieces do
				if pc.white and pc.kind == kind then
					from = pc.at
					break
				end
			end
		end
		return { text = text, from = from or to, to = to, n = 0 }
	end
	local markFolder = Instance.new("Folder")
	markFolder.Name = "ChessMoves"
	markFolder.Parent = folder
	local cur = 1
	local busy = false
	local moves: { Move } = {}
	local tryMove: (Player, string) -> ()

	local function drawMoves()
		markFolder:ClearAllChildren()
		local seenTo: { [string]: number } = {}
		for i, mv in moves do
			local m = MARK[i]
			local a, z = sq(mv.from), sq(mv.to)
			local stack = seenTo[mv.to] or 0
			seenTo[mv.to] = stack + 1
			-- the path from the piece to the square
			local lift = Vector3.new(0, 0.25 + i * 0.03, 0)
			local len = (z - a).Magnitude
			if len > 0.1 then
				local mid = (a + z) / 2 + lift
				local path = part(markFolder, "MovePath", Vector3.new(0.45, 0.08, len), CFrame.lookAt(mid, mid + (z - a)), m.color, Enum.Material.Neon, false)
				path.Transparency = 0.35
				path.CanQuery = false
			end
			-- the target square, glowing, with its number
			local size = SQ - 0.4 - stack * 0.8
			local target = part(markFolder, "MoveSquare", Vector3.new(size, 0.12, size), CFrame.new(z + lift + Vector3.new(0, stack * 0.05, 0)), m.color, Enum.Material.Neon, false)
			target.Transparency = 0.25
			local label = billboard(target, m.emoji .. " " .. i, Color3.new(1, 1, 1), 2.4 + stack * 1.6, 70)
			label.Size = UDim2.fromScale(1, 1)
			local gui = label.Parent :: BillboardGui
			gui.Size = UDim2.fromOffset(70, 34)
			local pr = Instance.new("ProximityPrompt")
			pr.ActionText = "Play " .. i .. ": " .. mv.text
			pr.ObjectText = "Chess move"
			pr.HoldDuration = 0
			pr.MaxActivationDistance = 7
			pr.RequiresLineOfSight = false
			pr.UIOffset = Vector2.new(0, stack * 60)
			pr.Parent = target
			pr.Triggered:Connect(function(plr)
				tryMove(plr, mv.text)
			end)
		end
	end

	local function setUp(k: number)
		pieceFolder:ClearAllChildren()
		table.clear(pieceAt)
		for _, pc in PUZZLES[k].pieces do
			drawPiece(pc)
		end
		local p = PUZZLES[k]
		local list = { p.answer, p.wrong[1], p.wrong[2], p.wrong[3] }
		shuffle(list)
		moves = {}
		for i, text in list do
			local mv = parseMove(p, text)
			mv.n = i
			table.insert(moves, mv)
		end
		drawMoves()
	end
	setUp(cur)

	-- slide a piece model from one square to another in a little hop (server-side, 0.6 s)
	local function slide(model: Model, from: Vector3, to: Vector3, secs: number)
		local start = model:GetPivot()
		local t0 = os.clock()
		while true do
			local k = math.min(1, (os.clock() - t0) / secs)
			local e = k * k * (3 - 2 * k)
			local hop = math.sin(k * math.pi) * 1.5
			model:PivotTo(start + (to - from) * e + Vector3.new(0, hop, 0))
			if k >= 1 then
				break
			end
			task.wait()
		end
	end

	local sign = part(folder, "ChessSign", Vector3.new(6, 3.5, 0.5), CFrame.new(B + Vector3.new(0, 0.6, -4.5 * SQ - 4)), Color3.fromRGB(30, 41, 59), smooth, true)
	billboard(sign, "♟️ CHESS PARK: checkmate in 1! Tap a glowing square on the board", Color3.fromRGB(253, 224, 71), 3.5, 150)
	local chessAnswer: { [Player]: number } = {}

	tryMove = function(plr: Player, text: string)
		if busy then
			plr:SetAttribute("Coach", "♟️ Wait a moment, the pieces are moving!")
			return
		end
		local p = PUZZLES[cur]
		local mv
		for _, m in moves do
			if m.text == text then
				mv = m
			end
		end
		if not mv then
			return
		end
		local piece = pieceAt[mv.from]
		busy = true
		local victim = pieceAt[mv.to]
		local correct = text == p.answer
		task.spawn(function()
			if piece then
				slide(piece, sq(mv.from), sq(mv.to), 0.6)
			end
			if correct then
				if victim then
					victim:Destroy()
				end
				tickets(plr).Value += 2
				plr:SetAttribute("FlashText", "♟️ CHECKMATE! +2 tickets")
				plr:SetAttribute("Coach", "♟️ CHECKMATE with " .. text .. "! +2 tickets. " .. p.why)
				markFolder:ClearAllChildren()
				task.wait(3.5)
				cur = cur % #PUZZLES + 1
				setUp(cur)
			else
				plr:SetAttribute("Coach", "♟️ " .. text .. " is not checkmate. Look for a move that gives CHECK and leaves the king no safe square. Try another colour!")
				task.wait(1.4)
				if piece and piece.Parent then
					slide(piece, sq(mv.to), sq(mv.from), 0.5)
				end
			end
			busy = false
		end)
	end

	prompt(sign, "Solve the puzzle", "Chess Park", 0, function(plr)
		if busy then
			plr:SetAttribute("Coach", "♟️ Setting up the next puzzle on the board... try again in a moment!")
			return
		end
		local p = PUZZLES[cur]
		chessAnswer[plr] = cur
		local choices = {}
		for i, mv in moves do
			table.insert(choices, MARK[i].emoji .. " " .. i .. ": " .. mv.text)
		end
		local body = (p.story or "") .. " Each colour on the big board shows one move. Which move is CHECKMATE? (You can also walk onto the board and tap a glowing square.)"
		openEv:FireClient(plr, { kind = "ask", title = "♟️ Puzzle " .. cur .. " of " .. #PUZZLES .. ": " .. p.title, body = body, token = "chessq:" .. cur, choices = choices })
	end)
	answerEv.OnServerEvent:Connect(function(plr, token, choice)
		if type(token) ~= "string" or string.sub(token, 1, 7) ~= "chessq:" or type(choice) ~= "string" then
			return
		end
		local k = chessAnswer[plr]
		if not k then
			return
		end
		chessAnswer[plr] = nil
		if k ~= cur then
			plr:SetAttribute("Coach", "♟️ That puzzle was already solved, and a new one is on the board now. Tap the sign!")
			return
		end
		for i, mv in moves do
			if choice == MARK[i].emoji .. " " .. i .. ": " .. mv.text then
				tryMove(plr, mv.text)
				return
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		chessAnswer[plr] = nil
	end)
end

-- ======================================================================
-- FLORIDA: Space Coast Planet Walk (build 100). The Sun and 8 planets in a row on the empty north-west
-- of Florida (real rockets launch from Florida's Space Coast). Visit them in order from the Sun.
-- Sizes are roughly right next to each other; the distances are squeezed so it fits on the map.
-- ======================================================================
do
	local ROW_Z = -470
	local SUN = Vector3.new(-195, GROUND, ROW_Z)
	local PLANETS = {
		{ name = "Mercury", d = 1.6, color = Color3.fromRGB(168, 162, 158), fact = "Mercury is closest to the Sun. Its year is only 88 Earth days long!" },
		{ name = "Venus", d = 2.6, color = Color3.fromRGB(253, 230, 138), fact = "Venus is the hottest planet: its thick clouds trap the heat. It also spins backwards!" },
		{ name = "Earth", d = 2.8, color = Color3.fromRGB(59, 130, 246), fact = "Earth is the only planet we know with life. Water covers about 71% of it." },
		{ name = "Mars", d = 2, color = Color3.fromRGB(220, 38, 38), fact = "Mars is red because its dust has rusty iron in it. It has Olympus Mons, the biggest volcano we know." },
		{ name = "Jupiter", d = 7, color = Color3.fromRGB(217, 160, 102), fact = "Jupiter is the biggest planet. Its Great Red Spot is a storm wider than Earth!" },
		{ name = "Saturn", d = 6, color = Color3.fromRGB(234, 211, 156), fact = "Saturn's rings are made of ice and rock. Saturn is so light it would float in a giant bathtub!" },
		{ name = "Uranus", d = 4, color = Color3.fromRGB(125, 211, 252), fact = "Uranus spins tipped over on its side, like a rolling ball." },
		{ name = "Neptune", d = 4, color = Color3.fromRGB(37, 99, 235), fact = "Neptune is the windiest planet, with winds over 1,000 miles per hour. Its year lasts 165 Earth years!" },
	}
	part(folder, "PlanetPath", Vector3.new(170, 0.3, 6), CFrame.new(Vector3.new(-115, GROUND - 1.85, ROW_Z - 6)), Color3.fromRGB(30, 41, 59), smooth, false)
	local sunBall = part(folder, "Sun", Vector3.new(10, 10, 10), CFrame.new(SUN + Vector3.new(0, 7, 0)), Color3.fromRGB(253, 186, 116), Enum.Material.Neon, true)
	sunBall.Shape = Enum.PartType.Ball
	local sunLight = Instance.new("PointLight")
	sunLight.Range = 40
	sunLight.Brightness = 2
	sunLight.Color = Color3.fromRGB(253, 224, 71)
	sunLight.Parent = sunBall
	part(folder, "SunStand", Vector3.new(3, 3, 3), CFrame.new(SUN + Vector3.new(0, 0, 0)), Color3.fromRGB(71, 85, 105), Enum.Material.Metal, true)
	local sunSign = part(folder, "PlanetSign", Vector3.new(0.6, 7, 0.6), CFrame.new(SUN + Vector3.new(4, 1.5, -10)), Color3.fromRGB(71, 85, 105), Enum.Material.Metal, true)
	billboard(sunSign, "🪐 PLANET WALK: visit the planets in order from the Sun!", Color3.fromRGB(253, 224, 71), 5, 170)
	prompt(sunSign, "Read", "Planet Walk", 0, function(plr)
		plr:SetAttribute("Coach", "🪐 Start at the planet closest to the Sun and walk out. A trick to remember the order: My Very Excellent Mother Just Served Us Noodles (Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, Neptune).")
	end)
	local nextPlanet: { [Player]: number } = {}
	for i, pl in PLANETS do
		local at = SUN + Vector3.new(20 + (i - 1) * 18, 0, 0)
		local top = 3.4
		part(folder, "PlanetStand", Vector3.new(1.2, top + 1, 1.2), CFrame.new(at + Vector3.new(0, (top + 1) / 2 - 1.8, 0)), Color3.fromRGB(71, 85, 105), Enum.Material.Metal, true)
		local ball = part(folder, "Planet" .. pl.name, Vector3.new(pl.d, pl.d, pl.d), CFrame.new(at + Vector3.new(0, top - 1.8 + pl.d / 2, 0)), pl.color, smooth, true)
		ball.Shape = Enum.PartType.Ball
		if pl.name == "Saturn" then
			local ring = part(folder, "SaturnRing", Vector3.new(0.3, pl.d * 1.9, pl.d * 1.9), ball.CFrame * CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(math.rad(20), 0, 0), Color3.fromRGB(214, 190, 140), smooth, false)
			ring.Shape = Enum.PartType.Cylinder
			ring.Transparency = 0.25
		end
		billboard(ball, pl.name, Color3.new(1, 1, 1), pl.d / 2 + 1.5, 80)
		prompt(ball, "Visit " .. pl.name, "Planet " .. i, 0, function(plr)
			local want = nextPlanet[plr] or 1
			if i < want then
				plr:SetAttribute("Coach", "🪐 You already visited " .. pl.name .. ". Next stop: " .. PLANETS[want].name .. "!")
				return
			elseif i > want then
				plr:SetAttribute("Coach", "🪐 Oops, not yet! Planet number " .. want .. " from the Sun is next. Hint: My Very Excellent Mother Just Served Us Noodles.")
				return
			end
			tickets(plr).Value += 1
			if i == #PLANETS then
				nextPlanet[plr] = nil
				tickets(plr).Value += 3
				plr:SetAttribute("Coach", "🚀 ALL 8 PLANETS IN ORDER! +1 and +3 bonus tickets. " .. pl.fact .. " Real rockets to space launch from Florida's Space Coast!")
			else
				nextPlanet[plr] = i + 1
				plr:SetAttribute("Coach", "🪐 Planet " .. i .. ": " .. pl.name .. "! +1 ticket. " .. pl.fact .. " Next: " .. PLANETS[i + 1].name .. ".")
			end
		end)
	end
	Players.PlayerRemoving:Connect(function(plr)
		nextPlanet[plr] = nil
	end)
end
