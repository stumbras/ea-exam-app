-- Pets.server.luau (build 107)
-- A real pet DOG or CAT you adopt for free at the Pet Park, name, and train (owner: "add pet dog and
-- cat, smart and trainable, able to play fetch, do tasks, respond to commands, very polished").
--   Smart: walks at your heel (further back when you run, never in your way), waits while you stand
--   still (dogs sit and look up at you, cats wash or nap), hops out of sight while you drive and is
--   right there when you get out, catches up after a subway or teleport.
--   Commands (the 🐾 button): Come, Stay, Sit, Spin, Jump, Roll over / Shake paw (dog),
--   High five (cat), Fetch, Find treasure, Agility course, Treat, Pet.
--   Training like real animal training: ask for a trick; if your pet does it, give a treat within
--   3 seconds and it learns much faster (positive reinforcement). A mastered trick always works.
--   Dogs learn fast; cats learn slower and do things their own way.
-- Saved by Main.server.luau (every Pet_ attribute): Pet_Kind, Pet_Name_dog / Pet_Name_cat,
-- Pet_Happy_<kind>, Pet_S_<kind>_<trick> (0..100).
-- Kid-safe: names are picked from a list (no typing), nothing to buy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PetBrain = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PetBrain"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent

local GROUND = 2 -- the grass surface on the main island
local PARK = Vector3.new(128, GROUND, -58) -- Pet Park: free grass east of the Ring Road, south of the hangar
local smooth = Enum.Material.SmoothPlastic
local rng = Random.new()

local folder = Instance.new("Folder")
folder.Name = "PetPark"
folder.Parent = workspace
local petsFolder = Instance.new("Folder")
petsFolder.Name = "Pets"
petsFolder.Parent = workspace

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

local function billboard(adornee: BasePart, text: string, color: Color3, up: number, far: number, w: number, h: number): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(w, h)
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

-- ======================================================================
-- PET PARK
-- ======================================================================
local AGILITY: { { x: number, z: number, act: string } } = {} -- course waypoints (world x, z) and what to do there
local shelterDesk: BasePart
do
	local W, D = 34, 28
	local wood = Color3.fromRGB(161, 98, 7)
	-- fence with a gate on the west side (towards the Ring Road)
	for i = 0, 17 do
		local x = -W / 2 + i * 2
		for _, z in { -D / 2, D / 2 } do
			part(folder, "FencePost", Vector3.new(0.4, 2.6, 0.4), CFrame.new(PARK + Vector3.new(x, 1.3, z)), wood, Enum.Material.Wood, true)
		end
	end
	for i = 0, 14 do
		local z = -D / 2 + i * 2
		if math.abs(z) > 3 then
			for _, x in { -W / 2, W / 2 } do
				part(folder, "FencePost", Vector3.new(0.4, 2.6, 0.4), CFrame.new(PARK + Vector3.new(x, 1.3, z)), wood, Enum.Material.Wood, true)
			end
		end
	end
	for _, z in { -D / 2, D / 2 } do
		part(folder, "FenceRail", Vector3.new(W, 0.3, 0.3), CFrame.new(PARK + Vector3.new(0, 2, z)), Color3.new(1, 1, 1), Enum.Material.Wood, true)
	end
	part(folder, "FenceRail", Vector3.new(0.3, 0.3, D), CFrame.new(PARK + Vector3.new(W / 2, 2, 0)), Color3.new(1, 1, 1), Enum.Material.Wood, true)
	for _, z in { -(D / 2 + 3) / 2, (D / 2 + 3) / 2 } do
		part(folder, "FenceRail", Vector3.new(0.3, 0.3, D / 2 - 3), CFrame.new(PARK + Vector3.new(-W / 2, 2, z)), Color3.new(1, 1, 1), Enum.Material.Wood, true)
	end
	-- gate arch with the park sign
	for _, z in { -3.2, 3.2 } do
		part(folder, "GatePost", Vector3.new(0.8, 7, 0.8), CFrame.new(PARK + Vector3.new(-W / 2, 3.5, z)), Color3.fromRGB(34, 197, 94), smooth, true)
	end
	local arch = part(folder, "GateArch", Vector3.new(0.8, 1.2, 7.2), CFrame.new(PARK + Vector3.new(-W / 2, 7.4, 0)), Color3.fromRGB(34, 197, 94), smooth, true)
	billboard(arch, "🐾 PET PARK: adopt a dog or a cat!", Color3.fromRGB(250, 204, 21), 3, 200, 300, 56)

	-- the shelter: a little house with an adoption desk
	local S = PARK + Vector3.new(-9, 0, -8)
	part(folder, "ShelterFloor", Vector3.new(11, 0.4, 8), CFrame.new(S + Vector3.new(0, 0.2, 0)), Color3.fromRGB(226, 232, 240), smooth, false)
	part(folder, "ShelterBack", Vector3.new(11, 7, 0.5), CFrame.new(S + Vector3.new(0, 3.5, -3.8)), Color3.fromRGB(56, 189, 248), smooth, true)
	for _, x in { -5.3, 5.3 } do
		part(folder, "ShelterSide", Vector3.new(0.5, 7, 8), CFrame.new(S + Vector3.new(x, 3.5, 0)), Color3.fromRGB(56, 189, 248), smooth, true)
	end
	for i = 0, 5 do
		part(folder, "ShelterAwning", Vector3.new(2, 0.4, 9), CFrame.new(S + Vector3.new(-5 + i * 2, 7.2, 0.4)), if i % 2 == 0 then Color3.fromRGB(244, 114, 182) else Color3.new(1, 1, 1), smooth, false)
	end
	shelterDesk = part(folder, "AdoptDesk", Vector3.new(6, 2.6, 1.4), CFrame.new(S + Vector3.new(0, 1.3, 2.4)), Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true)
	billboard(shelterDesk, "🐶🐱 ADOPT A PET (free)", Color3.new(1, 1, 1), 5.5, 120, 260, 50)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Adopt a pet"
	prompt.ObjectText = "Pet Shelter"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = shelterDesk
	-- water bowl and a dog house
	local bowl = part(folder, "WaterBowl", Vector3.new(0.6, 2, 2), CFrame.new(S + Vector3.new(4, 0.3, 5.5)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(37, 99, 235), smooth, false)
	bowl.Shape = Enum.PartType.Cylinder
	local DH = PARK + Vector3.new(12, 0, -9)
	part(folder, "DogHouse", Vector3.new(5, 4, 5), CFrame.new(DH + Vector3.new(0, 2, 0)), Color3.fromRGB(220, 38, 38), Enum.Material.WoodPlanks, true)
	part(folder, "DogHouseRoof", Vector3.new(6, 0.6, 6), CFrame.new(DH + Vector3.new(0, 4.3, 0)), Color3.fromRGB(30, 41, 59), smooth, true)
	part(folder, "DogHouseDoor", Vector3.new(2, 2.4, 0.2), CFrame.new(DH + Vector3.new(0, 1.2, -2.55)), Color3.fromRGB(15, 23, 42), smooth, false)

	-- agility course along the south side: start, 3 hurdles, weave poles, tunnel, finish
	local Z = PARK.Z + 7
	local x0 = PARK.X - 13
	local function flag(x: number, color: Color3, text: string)
		local pole = part(folder, "CourseFlag", Vector3.new(0.3, 4, 0.3), CFrame.new(Vector3.new(x, GROUND + 2, Z - 2.5)), Color3.new(1, 1, 1), smooth, false)
		part(folder, "CourseFlagCloth", Vector3.new(0.1, 1, 1.6), CFrame.new(Vector3.new(x, GROUND + 3.5, Z - 1.7)), color, Enum.Material.Fabric, false)
		billboard(pole, text, color, 3, 60, 120, 30)
	end
	flag(x0, Color3.fromRGB(34, 197, 94), "START")
	table.insert(AGILITY, { x = x0, z = Z, act = "run" })
	for k = 1, 3 do
		local x = x0 + 3 + k * 3
		for _, dz in { -1.4, 1.4 } do
			part(folder, "HurdlePost", Vector3.new(0.25, 1.6, 0.25), CFrame.new(Vector3.new(x, GROUND + 0.8, Z + dz)), Color3.new(1, 1, 1), smooth, false)
		end
		part(folder, "HurdleBar", Vector3.new(0.2, 0.2, 2.8), CFrame.new(Vector3.new(x, GROUND + 1.3, Z)), Color3.fromRGB(249, 115, 22), smooth, false)
		table.insert(AGILITY, { x = x - 1.2, z = Z, act = "run" })
		table.insert(AGILITY, { x = x + 1.2, z = Z, act = "jump" })
	end
	for k = 0, 4 do
		local x = x0 + 15 + k * 1.6
		part(folder, "WeavePole", Vector3.new(0.25, 2.4, 0.25), CFrame.new(Vector3.new(x, GROUND + 1.2, Z)), if k % 2 == 0 then Color3.fromRGB(250, 204, 21) else Color3.fromRGB(37, 99, 235), smooth, false)
		table.insert(AGILITY, { x = x + 0.8, z = Z + (if k % 2 == 0 then 1 else -1), act = "run" })
	end
	local tunnel = part(folder, "Tunnel", Vector3.new(5, 2.2, 2.2), CFrame.new(Vector3.new(x0 + 26, GROUND + 1.1, Z)) * CFrame.Angles(0, 0, 0), Color3.fromRGB(168, 85, 247), Enum.Material.Fabric, false)
	tunnel.Shape = Enum.PartType.Cylinder
	tunnel.Transparency = 0.35
	table.insert(AGILITY, { x = x0 + 23, z = Z, act = "run" })
	table.insert(AGILITY, { x = x0 + 29, z = Z, act = "crawl" })
	flag(x0 + 31, Color3.fromRGB(239, 68, 68), "FINISH")
	table.insert(AGILITY, { x = x0 + 31, z = Z, act = "run" })
end

-- ======================================================================
-- PET MODELS: anchored parts placed every frame from a pose (so legs walk, tails wag, pets sit...)
-- ======================================================================
type RigPart = { part: BasePart, base: CFrame, role: string, hip: Vector3?, len: number? }
type Rig = { model: Model, parts: { RigPart }, label: TextLabel, head: BasePart }

local function rigPart(rig: Rig, role: string, size: Vector3, base: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local p = part(rig.model, role, size, base, color, material, false)
	p.CanQuery = false
	p.CanTouch = false
	if shape then
		p.Shape = shape
	end
	local rp: RigPart = { part = p, base = base, role = role }
	if string.sub(role, 1, 3) == "Leg" then
		rp.hip = base.Position + Vector3.new(0, size.Y / 2, 0)
		rp.len = size.Y
	end
	table.insert(rig.parts, rp)
	return p
end

local function makeRig(kind: string, name: string, ownerName: string): Rig
	local model = Instance.new("Model")
	model.Name = "Pet_" .. kind
	local rig: Rig = { model = model, parts = {}, label = nil :: any, head = nil :: any }
	if kind == "dog" then
		-- build 110: real breed looks for Hero (labradoodle) and Kobey (German Shepherd); natural fur colours
		local breed = PetBrain.breed(kind, name)
		local fur = Color3.fromRGB(160, 112, 66) -- friendly brown mix
		local light = Color3.fromRGB(214, 186, 148)
		local dark = Color3.fromRGB(92, 62, 38)
		local coat = smooth
		if breed == "labradoodle" then
			fur = Color3.fromRGB(214, 170, 118) -- apricot cream, curly
			light = Color3.fromRGB(232, 205, 164)
			dark = Color3.fromRGB(196, 150, 100)
			-- build 114: Fabric rendered dark and knitted (Mac test): smooth, curly look from the fluff balls
		elseif breed == "shepherd" then
			fur = Color3.fromRGB(176, 120, 62) -- tan
			light = Color3.fromRGB(196, 146, 88)
			dark = Color3.fromRGB(34, 28, 24) -- black saddle and mask
		end
		local body = if breed == "labradoodle" then Vector3.new(2.05, 1.55, 3.1) else Vector3.new(1.9, 1.4, 3.2)
		rigPart(rig, "Body", body, CFrame.new(0, 1.85, 0), fur, coat)
		rig.head = rigPart(rig, "Head", Vector3.new(1.5, 1.4, 1.5), CFrame.new(0, 2.85, -1.85), fur, coat)
		rigPart(rig, "Snout", Vector3.new(0.9, 0.6, if breed == "shepherd" then 1.05 else 0.8), CFrame.new(0, 2.55, if breed == "shepherd" then -3 else -2.9), if breed == "shepherd" then dark else light, coat)
		rigPart(rig, "Nose", Vector3.new(0.4, 0.3, 0.2), CFrame.new(0, 2.8, if breed == "shepherd" then -3.55 else -3.32), Color3.fromRGB(24, 20, 18), smooth)
		for _, x in { -0.4, 0.4 } do
			rigPart(rig, "Eye", Vector3.new(0.22, 0.26, 0.1), CFrame.new(x, 3.15, -2.6), Color3.fromRGB(40, 28, 20), smooth)
			if breed == "shepherd" then
				-- tall pointed ears that stand up
				rigPart(rig, "Ear", Vector3.new(0.22, 1.05, 0.6), CFrame.new(x * 1.4, 3.95, -1.7) * CFrame.Angles(0, 0, math.rad(x > 0 and -10 or 10)), dark, smooth)
			else
				rigPart(rig, "Ear", Vector3.new(0.3, 1, 0.75), CFrame.new(x * 2.05, 2.85, -1.75) * CFrame.Angles(0, 0, math.rad(x > 0 and -12 or 12)), dark, coat)
			end
		end
		if breed == "labradoodle" then
			-- fluffy top knot and curly beard
			rigPart(rig, "Fluff", Vector3.new(1.1, 0.6, 1), CFrame.new(0, 3.7, -1.85), light, coat, Enum.PartType.Ball)
			rigPart(rig, "Beard", Vector3.new(0.8, 0.5, 0.6), CFrame.new(0, 2.2, -2.75), light, coat, Enum.PartType.Ball)
		elseif breed == "shepherd" then
			rigPart(rig, "Saddle", Vector3.new(1.95, 0.5, 2.2), CFrame.new(0, 2.4, 0.2), dark, smooth)
		end
		rigPart(rig, "Collar", Vector3.new(1.6, 0.32, 0.5), CFrame.new(0, 2.35, -1.25), if breed == "shepherd" then Color3.fromRGB(44, 82, 130) else Color3.fromRGB(170, 50, 46), smooth)
		rigPart(rig, "Tag", Vector3.new(0.3, 0.3, 0.1), CFrame.new(0, 2.05, -1.52), Color3.fromRGB(212, 175, 55), Enum.Material.Metal)
		for _, x in { -0.6, 0.6 } do
			rigPart(rig, "LegF", Vector3.new(0.5, 1.3, 0.5), CFrame.new(x, 0.65, -1.1), fur, coat)
			rigPart(rig, "LegB", Vector3.new(0.5, 1.3, 0.5), CFrame.new(x, 0.65, 1.1), fur, coat)
		end
		local bushy = PetBrain.breed(kind, name) == "shepherd"
		rigPart(rig, "Tail", if bushy then Vector3.new(0.45, 0.45, 1.7) else Vector3.new(0.3, 0.3, 1.3), CFrame.new(0, 2.5, 1.95) * CFrame.Angles(math.rad(if bushy then 20 else 35), 0, 0), if bushy then Color3.fromRGB(70, 52, 36) else Color3.fromRGB(150, 104, 62), smooth)
	else
		local fur = Color3.fromRGB(206, 138, 72) -- ginger tabby, natural
		local light = Color3.fromRGB(236, 214, 186)
		rigPart(rig, "Body", Vector3.new(1.5, 1.2, 2.5), CFrame.new(0, 1.55, 0), fur, smooth)
		rig.head = rigPart(rig, "Head", Vector3.new(1.35, 1.2, 1.25), CFrame.new(0, 2.45, -1.55), fur, smooth)
		rigPart(rig, "Muzzle", Vector3.new(0.7, 0.4, 0.3), CFrame.new(0, 2.25, -2.22), light, smooth)
		rigPart(rig, "Nose", Vector3.new(0.22, 0.16, 0.1), CFrame.new(0, 2.45, -2.4), Color3.fromRGB(196, 130, 130), smooth)
		for _, x in { -0.32, 0.32 } do
			rigPart(rig, "Eye", Vector3.new(0.24, 0.24, 0.1), CFrame.new(x, 2.65, -2.18), Color3.fromRGB(110, 150, 70), smooth)
			rigPart(rig, "Ear", Vector3.new(0.12, 0.55, 0.42), CFrame.new(x * 1.45, 3.2, -1.5) * CFrame.Angles(0, 0, math.rad(x > 0 and -15 or 15)), fur, smooth)
			rigPart(rig, "Whisker", Vector3.new(0.7, 0.04, 0.04), CFrame.new(x * 2.2, 2.3, -2.25), Color3.new(1, 1, 1), smooth)
		end
		for i = 0, 2 do
			rigPart(rig, "Stripe", Vector3.new(1.52, 0.18, 0.25), CFrame.new(0, 2.15, -0.6 + i * 0.6), Color3.fromRGB(168, 100, 48), smooth)
		end
		for _, x in { -0.45, 0.45 } do
			rigPart(rig, "LegF", Vector3.new(0.4, 1.1, 0.4), CFrame.new(x, 0.55, -0.9), fur, smooth)
			rigPart(rig, "LegB", Vector3.new(0.4, 1.1, 0.4), CFrame.new(x, 0.55, 0.9), fur, smooth)
		end
		rigPart(rig, "Tail", Vector3.new(0.25, 0.25, 1.9), CFrame.new(0, 2.25, 1.95) * CFrame.Angles(math.rad(55), 0, 0), fur, smooth)
	end
	rig.label = billboard(rig.head, name .. " (" .. ownerName .. "'s " .. (if kind == "dog" then PetBrain.BREED_TEXT[PetBrain.breed(kind, name)] else kind) .. ")", Color3.new(1, 1, 1), 1.8, 45, 170, 24)
	model.PrimaryPart = rig.parts[1].part
	model.Parent = petsFolder
	return rig
end

-- Pose: where each part goes this frame, relative to the pet's spot on the ground.
-- anim: stand / walk / sit / lie / nap / groom / sniff / dig / spin / jump / roll / shake / highfive / tilt / crawl
local function pose(rig: Rig, kind: string, anim: string, p: number, t: number, moving: number, happy: number): { CFrame }
	local out = {}
	local whole = CFrame.new()
	local hipY = if kind == "dog" then 1.3 else 1.1
	local rearZ = if kind == "dog" then 1.1 else 0.9
	local sitting = anim == "sit" or anim == "shake" or anim == "highfive" or anim == "groom" or anim == "tilt"
	if sitting then
		-- tip the front of the body up around the back hips
		whole = CFrame.new(0, hipY - 0.5, rearZ) * CFrame.Angles(math.rad(28), 0, 0) * CFrame.new(0, -(hipY - 0.5), -rearZ)
	elseif anim == "lie" or anim == "nap" or anim == "crawl" then
		whole = CFrame.new(0, -0.8, 0)
	elseif anim == "spin" then
		whole = CFrame.Angles(0, p * math.pi * 2, 0)
	elseif anim == "jump" then
		whole = CFrame.new(0, math.sin(p * math.pi) * 2.6, 0)
	elseif anim == "roll" then
		local cy = hipY + 0.4
		whole = CFrame.new(0, cy, 0) * CFrame.Angles(0, 0, p * math.pi * 2) * CFrame.new(0, -cy, 0)
	elseif anim == "dig" or anim == "sniff" then
		whole = CFrame.new(0, 0, -rearZ) * CFrame.Angles(math.rad(-12), 0, 0) * CFrame.new(0, 0, rearZ)
	end
	local bob = if moving > 0.5 then math.abs(math.sin(t * 12)) * 0.12 else 0
	whole = CFrame.new(0, bob, 0) * whole
	local swing = if moving > 0.5 then math.sin(t * (6 + moving * 0.4)) * math.rad(32) else 0
	for i, rp in rig.parts do
		local cf = rp.base
		if rp.hip and rp.len then
			local front = rp.role == "LegF"
			local side = if rp.base.Position.X > 0 then 1 else -1
			local a = 0
			if moving > 0.5 and anim ~= "nap" then
				a = swing * (if front then 1 else -1) * side
			end
			if anim == "jump" or anim == "crawl" then
				a = math.rad(if front then -55 else 55)
			elseif sitting and not front then
				a = math.rad(-80) -- back legs folded under
			elseif anim == "lie" or anim == "nap" then
				a = math.rad(if front then -80 else 80)
			elseif anim == "dig" and front then
				a = math.sin(t * 22) * math.rad(45) * side
			elseif anim == "shake" and front and side > 0 then
				a = math.rad(-85) -- right front paw held out
			elseif anim == "highfive" and front and side > 0 then
				a = math.rad(-160) -- paw up high
			end
			local hip = whole * CFrame.new(rp.hip)
			if sitting and front then
				-- front legs stay straight down to the ground from the raised shoulders
				local h = hip.Position
				local len = math.max(0.3, h.Y)
				if a ~= 0 then
					cf = CFrame.new(h) * CFrame.Angles(a, 0, 0) * CFrame.new(0, -rp.len / 2, 0)
				else
					cf = CFrame.new(h + Vector3.new(0, -len / 2, 0))
					out[i] = cf
					continue
				end
			else
				cf = hip * CFrame.Angles(a, 0, 0) * CFrame.new(0, -rp.len / 2, 0)
			end
		elseif rp.role == "Tail" then
			local speed = if kind == "dog" then 8 + happy / 8 else 2.5
			local amp = if kind == "dog" then math.rad(15 + happy / 4) else math.rad(18)
			local root = rp.base * CFrame.new(0, 0, -rp.part.Size.Z / 2)
			cf = whole * root * CFrame.Angles(0, math.sin(t * speed) * amp, 0) * CFrame.new(0, 0, rp.part.Size.Z / 2)
		elseif rp.role == "Head" or rp.role == "Snout" or rp.role == "Nose" or rp.role == "Eye" or rp.role == "Ear" or rp.role == "Muzzle" or rp.role == "Whisker" or rp.role == "Fluff" or rp.role == "Beard" then
			local neck = rig.head.Size.Z / 2
			local headBase = (rig.parts[2] :: RigPart).base
			local yaw, pitch = 0, 0
			if anim == "tilt" then
				cf = whole * headBase * CFrame.Angles(0, 0, math.rad(22)) * headBase:Inverse() * rp.base
				out[i] = cf
				continue
			elseif anim == "groom" then
				yaw = math.rad(55) + math.sin(t * 6) * math.rad(10)
			elseif anim == "nap" then
				pitch = math.rad(-25)
			elseif anim == "sniff" then
				pitch = math.rad(-30) + math.sin(t * 14) * math.rad(5)
			end
			local pivot = headBase * CFrame.new(0, 0, neck)
			cf = whole * pivot * CFrame.Angles(pitch, yaw, 0) * pivot:Inverse() * rp.base
		else
			cf = whole * cf
		end
		out[i] = cf
	end
	return out
end

-- ======================================================================
-- PET STATE
-- ======================================================================
type Ball = { part: BasePart, from: Vector3, to: Vector3, t: number }
type PetState = {
	plr: Player, kind: string, name: string, rig: Rig, pos: Vector3, yaw: number, mode: string,
	anim: string, animStart: number, animLen: number, still: number, idleRoll: number,
	stayAt: Vector3?, lastTrick: { id: string, at: number, did: boolean, paid: boolean }?,
	ball: Ball?, fetchPhase: string, goal: Vector3?, taskEnd: number, course: number, courseStart: number,
	lastTreat: number, hidden: boolean, nextHappyTick: number,
}
local pets: { [Player]: PetState } = {}

local function attrNum(plr: Player, key: string, default: number): number
	local v = plr:GetAttribute(key)
	return if type(v) == "number" then v else default
end
local function skillKey(kind: string, id: string): string
	return "Pet_S_" .. kind .. "_" .. id
end
local function happyKey(kind: string): string
	return "Pet_Happy_" .. kind
end

local function say(s: PetState, text: string)
	s.plr:SetAttribute("Coach", text)
end

local function hearts(s: PetState, text: string)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(80, 40)
	gui.StudsOffset = Vector3.new(0, 3, 0)
	gui.MaxDistance = 60
	gui.Parent = s.rig.head
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.TextScaled = true
	l.Font = Enum.Font.FredokaOne
	l.Text = text
	l.Parent = gui
	task.delay(1.6, function()
		gui:Destroy()
	end)
end

local function play(s: PetState, anim: string, len: number)
	s.anim = anim
	s.animStart = os.clock()
	s.animLen = len
end

local function cheer(s: PetState, what: string)
	local k = happyKey(s.kind)
	s.plr:SetAttribute(k, PetBrain.cheer(attrNum(s.plr, k, 70), what))
end

local function removePet(plr: Player)
	local s = pets[plr]
	if s then
		if s.ball then
			s.ball.part:Destroy()
		end
		s.rig.model:Destroy()
		pets[plr] = nil
	end
end

local function rootOf(plr: Player): BasePart?
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function spawnPet(plr: Player)
	removePet(plr)
	local kind = plr:GetAttribute("Pet_Kind")
	if kind ~= "dog" and kind ~= "cat" then
		return
	end
	local name = plr:GetAttribute("Pet_Name_" .. kind)
	if type(name) ~= "string" then
		return
	end
	local root = rootOf(plr)
	local at = if root then root.Position + root.CFrame.LookVector * -4 else PARK
	pets[plr] = {
		plr = plr, kind = kind, name = name, rig = makeRig(kind, name, plr.DisplayName), pos = Vector3.new(at.X, GROUND, at.Z), yaw = 0,
		mode = "follow", anim = "stand", animStart = 0, animLen = 0, still = 0, idleRoll = rng:NextNumber(),
		fetchPhase = "", taskEnd = 0, course = 0, courseStart = 0, lastTreat = 0, hidden = false, nextHappyTick = os.clock() + 60,
	}
end

-- ======================================================================
-- MENUS
-- ======================================================================
local function openAdopt(plr: Player)
	local items = {}
	for _, kind in { "dog", "cat" } do
		local nm = plr:GetAttribute("Pet_Name_" .. kind)
		if type(nm) == "string" then
			if plr:GetAttribute("Pet_Kind") ~= kind then
				table.insert(items, { label = (if kind == "dog" then "🐶 " else "🐱 ") .. "Walk with " .. nm .. " (your " .. kind .. ")", action = "pet:switch:" .. kind })
			end
		else
			table.insert(items, { label = if kind == "dog" then "🐶 Adopt a DOG: loyal, learns fast, loves fetch" else "🐱 Adopt a CAT: clever, independent, learns at its own pace", action = "pet:adopt:" .. kind })
		end
	end
	if #items == 0 then
		table.insert(items, { label = "🐾 Your pets are happy with you! Use the 🐾 button to play.", action = "pet:menu" })
	end
	openEv:FireClient(plr, { kind = "menu", title = "🐾 Pet Shelter", body = "Adopting is free. A pet needs love: treats, petting and play keep it happy, and happy pets learn faster.", items = items })
end

local function openNames(plr: Player, kind: string)
	local items = {}
	for _, nm in PetBrain.NAMES[kind] do
		table.insert(items, { label = "⭐ " .. nm, action = "pet:name:" .. kind .. ":" .. nm })
	end
	openEv:FireClient(plr, { kind = "menu", title = if kind == "dog" then "🐶 Name your dog" else "🐱 Name your cat", body = "Pick a name:", items = items })
end

local function openMenu(plr: Player)
	local s = pets[plr]
	if not s then
		openEv:FireClient(plr, { kind = "menu", title = "🐾 Pets", body = "You don't have a pet yet. Go to the Pet Park (🐾 on your map, east of the Ring Road) to adopt a dog or a cat for free!", items = {
			{ label = "📍 Show me the way to the Pet Park", action = "pet:route" },
		} })
		return
	end
	local happy = attrNum(plr, happyKey(s.kind), 70)
	local items = {
		{ label = "🦴 Give a treat (right after a trick = learns faster!)", action = "pet:treat" },
		{ label = "🫶 Pet " .. s.name, action = "pet:pet" },
		{ label = if s.mode == "stay" then "👋 Come! (follow me)" else "✋ Stay here", action = if s.mode == "stay" then "pet:come" else "pet:stay" },
		{ label = "🎾 Play fetch", action = "pet:fetch" },
		{ label = "🔎 Find treasure (nose job!)", action = "pet:find" },
		{ label = "🏃 Run the agility course (Pet Park)", action = "pet:agility" },
	}
	for _, tr in PetBrain.TRICKS do
		if PetBrain.knows(s.kind, tr.id) and tr.id ~= "fetch" and tr.id ~= "agility" then
			local sk = math.floor(attrNum(plr, skillKey(s.kind, tr.id), 0))
			table.insert(items, { label = "🎓 " .. tr.label .. "  ·  " .. (if sk >= 100 then "⭐ MASTERED" else sk .. "% learned"), action = "pet:trick:" .. tr.id })
		end
	end
	table.insert(items, { label = "🏠 Send " .. s.name .. " home for now", action = "pet:home" })
	openEv:FireClient(plr, {
		kind = "menu",
		title = (if s.kind == "dog" then "🐶 " else "🐱 ") .. s.name .. " is " .. PetBrain.mood(happy),
		body = "Ask for a trick, then give a treat right away when " .. s.name .. " does it!",
		items = items,
	})
end

-- ======================================================================
-- COMMANDS
-- ======================================================================
local function busy(s: PetState): boolean
	return s.mode == "fetch" or s.mode == "task" or s.mode == "agility"
end

local function doTrick(s: PetState, id: string)
	local tr = PetBrain.trick(id)
	if not tr or not PetBrain.knows(s.kind, id) then
		return
	end
	if busy(s) then
		say(s, "🐾 " .. s.name .. " is busy right now. Try again in a moment!")
		return
	end
	local key = skillKey(s.kind, id)
	local skill = attrNum(s.plr, key, 0)
	local happy = attrNum(s.plr, happyKey(s.kind), 70)
	local did = rng:NextNumber() < PetBrain.obeyChance(s.kind, skill, happy)
	local newSkill = PetBrain.practice(s.kind, skill, did, false)
	s.plr:SetAttribute(key, newSkill)
	s.lastTrick = { id = id, at = os.clock(), did = did, paid = false }
	if did then
		play(s, id, if id == "spin" then 1 elseif id == "roll" then 1.3 elseif id == "jump" then 0.8 else 2.2)
		if skill >= 100 then
			say(s, "🐾 " .. s.name .. " did " .. tr.label .. " perfectly!")
		else
			say(s, "🐾 " .. s.name .. " did " .. tr.label .. "! Quick, give a treat NOW so " .. (if s.kind == "dog" then "he" else "she") .. " learns it. (" .. math.floor(newSkill) .. "% learned)")
		end
	else
		play(s, if s.kind == "cat" and rng:NextNumber() < 0.5 then "groom" else "tilt", 1.8)
		if s.kind == "cat" then
			say(s, "🐱 " .. s.name .. " looks at you... and washes a paw instead. Cats do things their own way! Keep practicing. (" .. math.floor(newSkill) .. "% learned)")
		else
			say(s, "🐶 " .. s.name .. " tilts his head. Not yet! Every try helps him learn. (" .. math.floor(newSkill) .. "% learned)")
		end
	end
	if skill < 100 and newSkill >= 100 then
		tickets(s.plr).Value += 3
		task.delay(1.2, function()
			say(s, "🏆 " .. s.name .. " MASTERED " .. tr.label .. "! +3 tickets. Now it works every time you ask.")
		end)
	end
	s.mode = if s.mode == "stay" then "stay" else "follow"
end

local function giveTreat(s: PetState)
	local now = os.clock()
	if now - s.lastTreat < 1.2 then
		return
	end
	s.lastTreat = now
	cheer(s, "treat")
	hearts(s, "🦴😋")
	local lt = s.lastTrick
	if lt and lt.did and not lt.paid and now - lt.at <= 3.5 then
		lt.paid = true
		local key = skillKey(s.kind, lt.id)
		local before = attrNum(s.plr, key, 0)
		local after = math.min(100, before + (PetBrain.practice(s.kind, 0, true, true) - PetBrain.practice(s.kind, 0, true, false)))
		s.plr:SetAttribute(key, after)
		local tr = PetBrain.trick(lt.id)
		say(s, "🦴 Perfect timing! A treat right after the trick is how animals learn best (scientists call it positive reinforcement). " .. s.name .. " now knows " .. (if tr then tr.label else "it") .. " " .. math.floor(after) .. "%.")
		if before < 100 and after >= 100 then
			tickets(s.plr).Value += 3
			task.delay(1.5, function()
				say(s, "🏆 " .. s.name .. " MASTERED " .. (if tr then tr.label else "a trick") .. "! +3 tickets.")
			end)
		end
	elseif lt and lt.did and not lt.paid then
		say(s, "🦴 Yum! Tip: give the treat within 3 seconds of the trick, so " .. s.name .. " knows what it was for.")
	else
		say(s, "🦴 " .. s.name .. " loves the treat! Happy pets learn faster.")
	end
end

local function groundAt(x: number, z: number, nearY: number, filter: RaycastParams): number
	local hit = workspace:Raycast(Vector3.new(x, nearY + 8, z), Vector3.new(0, -30, 0), filter)
	return if hit then hit.Position.Y else nearY
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function throwBall(s: PetState, root: BasePart)
	if s.ball then
		s.ball.part:Destroy()
	end
	local look = root.CFrame.LookVector
	local from = root.Position + Vector3.new(0, 1, 0)
	local tx, tz = from.X + look.X * 24, from.Z + look.Z * 24
	local to = Vector3.new(tx, groundAt(tx, tz, root.Position.Y - 3, rayParams) + 0.6, tz)
	local b = part(petsFolder, "PetBall", Vector3.new(1, 1, 1), CFrame.new(from), Color3.fromRGB(190, 242, 100), Enum.Material.SmoothPlastic, false)
	b.Shape = Enum.PartType.Ball
	b.CanQuery = false
	s.ball = { part = b, from = from, to = to, t = 0 }
	s.mode = "fetch"
	s.fetchPhase = "throw"
	say(s, "🎾 You threw the ball! Go get it, " .. s.name .. "!")
end

press.OnServerEvent:Connect(function(plr, action)
	if type(action) ~= "string" or string.sub(action, 1, 4) ~= "pet:" then
		return
	end
	local cmd = string.sub(action, 5)
	local s = pets[plr]
	if cmd == "menu" then
		openMenu(plr)
		return
	elseif cmd == "route" then
		plr:SetAttribute("PlanTo", PARK)
		plr:SetAttribute("PlanText", "the Pet Park")
		plr:SetAttribute("Coach", "🐾 Follow the gold line to the Pet Park!")
		return
	elseif string.sub(cmd, 1, 6) == "adopt:" then
		local kind = string.sub(cmd, 7)
		if kind == "dog" or kind == "cat" then
			openNames(plr, kind)
		end
		return
	elseif string.sub(cmd, 1, 5) == "name:" then
		local kind, nm = string.match(cmd, "^name:(%a+):(%a+)$")
		if (kind == "dog" or kind == "cat") and table.find(PetBrain.NAMES[kind], nm) and plr:GetAttribute("Pet_Name_" .. kind) == nil then
			plr:SetAttribute("Pet_Name_" .. kind, nm)
			plr:SetAttribute("Pet_Kind", kind)
			plr:SetAttribute(happyKey(kind), 75)
			spawnPet(plr)
			plr:SetAttribute("Coach", "🐾 Welcome home, " .. nm .. "! Tap the 🐾 button to play. Start with Sit: ask, and when " .. nm .. " sits, give a treat right away!")
			task.defer(openMenu, plr)
		end
		return
	elseif string.sub(cmd, 1, 7) == "switch:" then
		local kind = string.sub(cmd, 8)
		if (kind == "dog" or kind == "cat") and type(plr:GetAttribute("Pet_Name_" .. kind)) == "string" then
			plr:SetAttribute("Pet_Kind", kind)
			spawnPet(plr)
			task.defer(openMenu, plr)
		end
		return
	elseif cmd == "out" then
		if not s then
			spawnPet(plr)
		end
		return
	end
	if not s then
		openMenu(plr)
		return
	end
	local root = rootOf(plr)
	if cmd == "treat" then
		giveTreat(s)
	elseif cmd == "pet" then
		cheer(s, "pet")
		hearts(s, "❤️")
		play(s, if s.kind == "cat" then "groom" else "sit", 1.6)
		say(s, if s.kind == "cat" then "🐱 " .. s.name .. " purrs! Cats purr when they feel safe and happy." else "🐶 " .. s.name .. " wags his tail like crazy! A wagging tail high up means a happy dog.")
	elseif cmd == "stay" then
		s.mode = "stay"
		s.stayAt = s.pos
		play(s, "sit", 1)
		say(s, "✋ " .. s.name .. " sits and waits for you.")
	elseif cmd == "come" then
		s.mode = "follow"
		say(s, "👋 Here, " .. s.name .. "! Good " .. (if s.kind == "dog" then "boy" else "girl") .. "!")
	elseif string.sub(cmd, 1, 6) == "trick:" then
		doTrick(s, string.sub(cmd, 7))
	elseif cmd == "fetch" and root then
		if busy(s) then
			say(s, "🐾 " .. s.name .. " is busy right now.")
		else
			throwBall(s, root)
		end
	elseif cmd == "find" and root then
		local last = attrNum(plr, "Pet_FindAt", 0)
		if busy(s) then
			say(s, "🐾 " .. s.name .. " is busy right now.")
		elseif os.time() - last < 90 then
			say(s, "🔎 " .. s.name .. " is still sniffing around. Try again in " .. (90 - (os.time() - last)) .. " seconds.")
		else
			plr:SetAttribute("Pet_FindAt", os.time())
			local a = rng:NextNumber() * math.pi * 2
			local r = 10 + rng:NextNumber() * 12
			local gx, gz = root.Position.X + math.cos(a) * r, root.Position.Z + math.sin(a) * r
			s.goal = Vector3.new(gx, groundAt(gx, gz, root.Position.Y - 3, rayParams), gz)
			s.mode = "task"
			s.fetchPhase = "sniff"
			s.taskEnd = os.clock() + 15
			say(s, "🔎 " .. s.name .. " puts " .. (if s.kind == "dog" then "his" else "her") .. " nose down and follows a smell...")
		end
	elseif cmd == "agility" and root then
		if busy(s) then
			say(s, "🐾 " .. s.name .. " is busy right now.")
		elseif (root.Position - PARK).Magnitude > 45 then
			plr:SetAttribute("PlanTo", PARK)
			plr:SetAttribute("PlanText", "the Pet Park")
			say(s, "🏃 The agility course is at the Pet Park. Follow the gold line there, then try again!")
		else
			s.mode = "agility"
			s.course = 1
			s.courseStart = 0
			say(s, "🏃 Ready, set... GO, " .. s.name .. "!")
		end
	elseif cmd == "home" then
		removePet(plr)
		say(s, "🏠 " .. s.name .. " went home for a nap. Tap 🐾 to bring " .. (if s.kind == "dog" then "him" else "her") .. " back.")
		return
	end
	-- keep the menu fresh (skill %, mood, Stay/Come)
	if string.sub(cmd, 1, 6) == "trick:" or cmd == "treat" or cmd == "stay" or cmd == "come" or cmd == "pet" then
		task.defer(openMenu, plr)
	end
end)

shelterDesk:FindFirstChildOfClass("ProximityPrompt").Triggered:Connect(function(plr)
	openAdopt(plr)
end)

-- ======================================================================
-- THE PET LOOP: think, move, animate
-- ======================================================================
local function finishFind(s: PetState)
	tickets(s.plr).Value += 1
	cheer(s, "task")
	hearts(s, "✨🎟")
	local skill = attrNum(s.plr, skillKey(s.kind, "find"), 0)
	s.plr:SetAttribute(skillKey(s.kind, "find"), math.min(100, skill + 10))
	say(s, if s.kind == "dog"
		then "🔎 " .. s.name .. " dug up a TICKET! +1. A dog's nose is at least 10,000 times better than ours."
		else "🔎 " .. s.name .. " found a TICKET in the grass! +1. Cats have a great sense of smell too, about 14 times better than people.")
	s.mode = "follow"
end

task.spawn(function()
	local last = os.clock()
	while true do
		task.wait(0.05)
		local now = os.clock()
		local dt = math.min(0.2, now - last)
		last = now
		-- the ground check skips pets and people
		local skip: { Instance } = { petsFolder }
		for _, plr in Players:GetPlayers() do
			if plr.Character then
				table.insert(skip, plr.Character)
			end
		end
		rayParams.FilterDescendantsInstances = skip
		local moves: { BasePart } = {}
		local cfs: { CFrame } = {}
		for plr, s in pets do
			local root = rootOf(plr)
			if not root then
				continue
			end
			local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			local driving = (hum ~= nil and hum.SeatPart ~= nil) or plr:GetAttribute("OnTrain") == true or plr:GetAttribute("InLaser") == true or plr:GetAttribute("InRide") == true -- build 108: also hides on the train; 110: waits outside the Laser Arena
			-- hop out of sight while you drive, back at your heel when you get out
			if driving ~= s.hidden then
				s.hidden = driving
				s.rig.model.Parent = if driving then nil else petsFolder
				if not driving then
					local back = root.Position - root.CFrame.LookVector * 4
					s.pos = Vector3.new(back.X, root.Position.Y - 3, back.Z)
					s.mode = "follow"
				end
			end
			if s.hidden then
				continue
			end
			-- happiness drifts down slowly
			if now >= s.nextHappyTick then
				s.nextHappyTick = now + 60
				local k = happyKey(s.kind)
				plr:SetAttribute(k, PetBrain.drift(attrNum(plr, k, 70), 1))
			end
			local vel = root.AssemblyLinearVelocity
			local ownerSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
			local look = root.CFrame.LookVector
			local sp = PetBrain.SPECIES[s.kind]
			local maxSpeed = sp.speed
			local goal: Vector3? = nil
			local faceOwner = false
			-- ---------- what am I doing? ----------
			if s.mode == "follow" then
				local hx, hz = PetBrain.heelSpot(root.Position.X, root.Position.Z, look.X, look.Z, ownerSpeed, s.kind)
				goal = Vector3.new(hx, 0, hz)
				s.still = if ownerSpeed < 1 then s.still + dt else 0
				faceOwner = ownerSpeed < 1
			elseif s.mode == "stay" then
				goal = s.stayAt
				faceOwner = true
				if s.stayAt and (s.stayAt - root.Position).Magnitude > 150 then
					s.mode = "follow" -- you went far away: your pet comes looking for you
				end
			elseif s.mode == "fetch" and s.ball then
				local b = s.ball
				if s.fetchPhase == "throw" then
					b.t += dt / 0.8
					local p = math.min(1, b.t)
					local pos = b.from:Lerp(b.to, p) + Vector3.new(0, math.sin(p * math.pi) * 7, 0)
					b.part.CFrame = CFrame.new(pos)
					goal = Vector3.new(b.to.X, 0, b.to.Z)
					maxSpeed *= 1.25
					if p >= 1 then
						local fetchSkill = attrNum(plr, skillKey(s.kind, "fetch"), 0)
						local will = rng:NextNumber() < PetBrain.obeyChance(s.kind, fetchSkill, attrNum(plr, happyKey(s.kind), 70)) + (if s.kind == "dog" then 0.25 else 0)
						s.fetchPhase = if will then "chase" else "ignore"
						plr:SetAttribute(skillKey(s.kind, "fetch"), PetBrain.practice(s.kind, fetchSkill, will, false))
					end
				elseif s.fetchPhase == "chase" or s.fetchPhase == "ignore" then
					goal = Vector3.new(b.to.X, 0, b.to.Z)
					maxSpeed *= 1.25
					if (Vector3.new(s.pos.X, 0, s.pos.Z) - goal).Magnitude < 1.8 then
						if s.fetchPhase == "chase" then
							s.fetchPhase = "carry"
						else
							s.fetchPhase = "sitby"
							s.taskEnd = now + 3
							play(s, "sit", 3)
							say(s, "🐱 " .. s.name .. " sits next to the ball and looks at you as if to say: YOU get it. Some cats do learn to fetch: keep practicing!")
						end
					end
				elseif s.fetchPhase == "carry" then
					local mouth = s.rig.head.CFrame * CFrame.new(0, -0.4, -1.2)
					b.part.CFrame = mouth
					local hx, hz = root.Position.X + look.X * 2.5, root.Position.Z + look.Z * 2.5
					goal = Vector3.new(hx, 0, hz)
					if (Vector3.new(s.pos.X, 0, s.pos.Z) - goal).Magnitude < 2.2 then
						s.fetchPhase = ""
						b.part.CFrame = CFrame.new(s.pos + Vector3.new(0, 0.5, 0) + look * -1)
						local ballPart = b.part
						task.delay(2.5, function()
							ballPart:Destroy()
						end)
						s.ball = nil
						s.mode = "follow"
						cheer(s, "play")
						hearts(s, "🎾❤️")
						play(s, "sit", 1.5)
						s.lastTrick = { id = "fetch", at = now, did = true, paid = false }
						say(s, "🎾 " .. s.name .. " brought the ball back! Give a treat to make fetch even better.")
					end
				elseif s.fetchPhase == "sitby" then
					goal = Vector3.new(b.to.X, 0, b.to.Z)
					if now >= s.taskEnd then
						b.part:Destroy()
						s.ball = nil
						s.mode = "follow"
					end
				end
			elseif s.mode == "task" and s.goal then
				goal = Vector3.new(s.goal.X, 0, s.goal.Z)
				if s.fetchPhase == "sniff" then
					maxSpeed *= 0.55
					if (Vector3.new(s.pos.X, 0, s.pos.Z) - goal).Magnitude < 1.2 then
						s.fetchPhase = "dig"
						s.taskEnd = now + 2
						play(s, if s.kind == "dog" then "dig" else "sniff", 2)
					end
				elseif s.fetchPhase == "dig" and now >= s.taskEnd then
					finishFind(s)
				end
				if now > s.taskEnd + 20 then
					s.mode = "follow" -- give up if something blocks the way
				end
			elseif s.mode == "agility" then
				local wp = AGILITY[s.course]
				if not wp then
					local skill = attrNum(plr, skillKey(s.kind, "agility"), 0)
					local secs = PetBrain.agilityTime(s.kind, skill)
					plr:SetAttribute(skillKey(s.kind, "agility"), PetBrain.practice(s.kind, skill, true, true))
					local best = attrNum(plr, "Pet_Best_" .. s.kind, 999)
					local isBest = secs < best
					if isBest then
						plr:SetAttribute("Pet_Best_" .. s.kind, secs)
					end
					local lastPay = attrNum(plr, "Pet_AgilityPaid", 0)
					local paid = os.time() - lastPay >= 120
					if paid then
						plr:SetAttribute("Pet_AgilityPaid", os.time())
						tickets(plr).Value += 1
					end
					cheer(s, "play")
					hearts(s, "🏁")
					say(s, "🏁 " .. s.name .. " finished in " .. secs .. " seconds!" .. (if isBest then " A NEW BEST TIME!" else "") .. (if paid then " +1 ticket." else "") .. " Practice makes the course faster.")
					s.mode = "follow"
				else
					goal = Vector3.new(wp.x, 0, wp.z)
					maxSpeed *= 1.15
					if s.course == 1 and s.courseStart == 0 then
						s.courseStart = now
					end
					if (Vector3.new(s.pos.X, 0, s.pos.Z) - goal).Magnitude < 0.8 then
						if wp.act == "jump" then
							play(s, "jump", 0.6)
						elseif wp.act == "crawl" then
							play(s, "crawl", 0.9)
						end
						s.course += 1
					end
				end
			end
			-- ---------- move ----------
			local moving = 0
			if goal then
				local x, z, speed = PetBrain.approach(s.pos.X, s.pos.Z, goal.X, goal.Z, maxSpeed, dt)
				local busyAnim = now < s.animStart + s.animLen and (s.anim == "spin" or s.anim == "roll" or s.anim == "sit" or s.anim == "shake" or s.anim == "highfive" or s.anim == "tilt" or s.anim == "groom" or s.anim == "dig")
				if busyAnim and s.mode ~= "agility" then
					x, z, speed = s.pos.X, s.pos.Z, 0
				end
				local dx, dz = x - s.pos.X, z - s.pos.Z
				if speed > 0.5 and (dx * dx + dz * dz) > 1e-6 then
					s.yaw = math.atan2(-dx, -dz)
				end
				local y = groundAt(x, z, if math.abs(s.pos.Y - root.Position.Y) < 10 then s.pos.Y else root.Position.Y - 3, rayParams)
				s.pos = Vector3.new(x, y, z)
				moving = speed
			end
			-- too far away (subway, teleport, a fast car): catch up
			if s.mode ~= "stay" and (s.pos - root.Position).Magnitude > 70 then
				local back = root.Position - look * 4
				s.pos = Vector3.new(back.X, root.Position.Y - 3, back.Z)
				if s.mode ~= "follow" then
					if s.ball then
						s.ball.part:Destroy()
						s.ball = nil
					end
					s.mode = "follow"
				end
			end
			if faceOwner and moving < 0.5 then
				local d = root.Position - s.pos
				if Vector3.new(d.X, 0, d.Z).Magnitude > 0.5 then
					s.yaw = math.atan2(-d.X, -d.Z)
				end
			end
			-- ---------- animate ----------
			local anim = "stand"
			local p = 0
			if now < s.animStart + s.animLen then
				anim = s.anim
				p = (now - s.animStart) / s.animLen
			elseif moving > 0.5 then
				anim = "walk"
			elseif s.mode == "stay" then
				anim = "sit"
			elseif s.mode == "follow" then
				if s.still < 0.1 then
					s.idleRoll = rng:NextNumber()
				end
				anim = PetBrain.idle(s.kind, s.still, s.idleRoll)
			end
			local happy = attrNum(plr, happyKey(s.kind), 70)
			local frame = CFrame.new(s.pos) * CFrame.Angles(0, s.yaw, 0)
			local poses = pose(s.rig, s.kind, anim, p, now, moving, happy)
			for i, rp in s.rig.parts do
				table.insert(moves, rp.part)
				table.insert(cfs, frame * poses[i])
			end
		end
		if #moves > 0 then
			workspace:BulkMoveTo(moves, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
end)

-- ======================================================================
-- JOIN / LEAVE
-- ======================================================================
local function onCharacter(plr: Player)
	-- wait for the saved pet (Main.server.luau sets PetLoaded), at most 10 s
	local t0 = os.clock()
	while not plr:GetAttribute("PetLoaded") and os.clock() - t0 < 10 do
		task.wait(0.5)
	end
	task.wait(1)
	if plr.Parent and plr:GetAttribute("Pet_Kind") then
		spawnPet(plr)
	end
end
Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function()
		onCharacter(plr)
	end)
end)
for _, plr in Players:GetPlayers() do
	if plr.Character then
		task.spawn(onCharacter, plr)
	end
end
Players.PlayerRemoving:Connect(function(plr)
	removePet(plr)
end)
