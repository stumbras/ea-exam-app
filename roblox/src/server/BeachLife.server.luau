-- BeachLife.server.luau (build 110)
-- Owner: "add real cool sandy beach, beach games like soccer, volleyball, make beach less steep, learn from
-- Santa Monica pier and Miami Beach", "add beachgoers npc, also in those beach games",
-- "make sure it plays and works great on both phone and computer".
--
--   MIAMI BEACH: palm trees and a wooden boardwalk in front of the pastel Art Deco hotels, a BEACH SOCCER
--   pitch and a BEACH VOLLEYBALL court on the wide flat sand, with robot players who really play.
--   CALIFORNIA BEACH: a long wooden PIER with a Ferris wheel you can ride, lamps, an aquarium hut, a
--   lookout at the end and robot fishers; palm trees along the top; a volleyball court.
--   BEACHGOERS: robots sunbathing on towels, strolling along the wet sand, wading, building sandcastles.
--
-- Both games are played by just running into the ball: no keys or buttons, so phone and computer play
-- the same. The ball is moved by the server (shared/BeachBall), so it flies the same for everyone.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BeachShape = require(Shared:WaitForChild("BeachShape"))
local BeachBall = require(Shared:WaitForChild("BeachBall"))
local PersonLook = require(script.Parent:WaitForChild("PersonLook"))
local Teleport = require(script.Parent:WaitForChild("Teleport"))

workspace:WaitForChild("GeniusAcademy", 60)
task.wait(4) -- after Beaches.server has made the sand

local smooth = Enum.Material.SmoothPlastic
local wood = Enum.Material.WoodPlanks
local MB, CB = BeachShape.MIAMI, BeachShape.CALIFORNIA
local folder = Instance.new("Folder")
folder.Name = "BeachLife"
folder.Parent = workspace
local rng = Random.new()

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

local function billboard(adornee: BasePart, text: string, color: Color3, up: number, far: number, w: number?, h: number?): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(w or 240, h or 44)
	gui.StudsOffset = Vector3.new(0, up, 0)
	gui.MaxDistance = far
	gui.Parent = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = gui
	return label
end

local function prompt(parent: BasePart, action: string, object: string, onUse: (Player) -> ()): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = 0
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

local function rootOf(plr: Player): (Humanoid?, BasePart?)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and root:IsA("BasePart") and hum.Health > 0 then
		return hum, root
	end
	return nil, nil
end

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function at(b: BeachShape.Beach, d: number, s: number): Vector3
	return BeachShape.ground(b, d, s)
end

-- ---------- people (build 112: human-like beachgoers in beachwear, owner's ask) ----------
-- Blocky Roblox-style people from server/PersonLook, posed by the server. FEET kept for old maths.
local FEET = PersonLook.HIP
type Bot = { person: PersonLook.Person, model: Model, pos: Vector3, look: Vector3, sayUntil: number, name: string, anim: string, hold: string?, holdUntil: number, lie: boolean, lastT: number }
local botCount = 0
local function makeBot(parent: Instance, accent: Color3?, pos: Vector3, team: number?): Bot
	botCount += 1
	local opts: { [string]: any } = { seed = botCount * 7 + 3 }
	if team then
		-- team jersey: blue or orange tee, dark shorts, no big hats on the court
		opts.top = accent
		opts.top_kind = "tee"
		opts.shorts = Color3.fromRGB(40, 44, 52)
		opts.hat = if botCount % 3 == 0 then "cap" else "none"
	end
	local person = PersonLook.new(parent, opts)
	person.model.Name = if team then "BeachPlayer" else "Beachgoer"
	local b: Bot = { person = person, model = person.model, pos = pos, look = Vector3.new(0, 0, -1), sayUntil = 0, name = person.name, anim = "stand", hold = nil, holdUntil = 0, lie = false, lastT = os.clock() }
	PersonLook.pose(person, CFrame.lookAt(pos + Vector3.new(0, FEET, 0), pos + Vector3.new(0, FEET, -1)), "stand", 0)
	return b
end

-- place a person at `pos` (on the ground) facing `look`; walks or runs by how far they moved
local function place(b: Bot, pos: Vector3, look: Vector3?, anim: string?)
	local moved = Vector3.new(pos.X - b.pos.X, 0, pos.Z - b.pos.Z).Magnitude
	b.pos = pos
	if look and Vector3.new(look.X, 0, look.Z).Magnitude > 0.05 then
		b.look = Vector3.new(look.X, 0, look.Z).Unit
	end
	local now = os.clock()
	local speed = moved / math.max(0.016, now - b.lastT)
	b.lastT = now
	local a = anim or (if speed > 7 then "run" elseif speed > 0.4 then "walk" else "stand")
	if b.hold and now < b.holdUntil then
		a = b.hold
	end
	b.anim = a
	local p = pos + Vector3.new(0, FEET, 0)
	PersonLook.pose(b.person, CFrame.lookAt(p, p + b.look), a, now)
end

local function act(b: Bot, anim: string, secs: number)
	b.hold = anim
	b.holdUntil = os.clock() + secs
end

local function say(b: Bot, text: string, secs: number)
	PersonLook.say(b.person, text)
	b.sayUntil = os.clock() + secs
end

local function sayTick(b: Bot, _tag: string?)
	if b.sayUntil > 0 and os.clock() > b.sayUntil then
		b.sayUntil = 0
		PersonLook.say(b.person, "")
	end
end

-- ---------- scenery: palms, boardwalk, pier ----------
local function palm(parent: Instance, base: Vector3, h: number, lean: number)
	local seg = 6
	local prev = base
	for i = 1, seg do
		local t = i / seg
		local p = base + Vector3.new(lean * t * t, h * t, 0)
		local mid = (prev + p) / 2
		local trunk = part(parent, "PalmTrunk", Vector3.new(1.1 - t * 0.35, (p - prev).Magnitude + 0.2, 1.1 - t * 0.35), CFrame.lookAt(mid, mid + (p - prev)) * CFrame.Angles(math.rad(90), 0, 0), Color3.fromRGB(132 + i * 4, 106 + i * 3, 76), Enum.Material.Wood, i <= 2)
		trunk.Name = "PalmTrunk"
		prev = p
	end
	for k = 0, 6 do
		local yaw = k / 7 * math.pi * 2
		local frond = part(parent, "PalmFrond", Vector3.new(1.6, 0.2, 7), CFrame.new(prev) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(-22), 0, 0) * CFrame.new(0, -0.6, -3.2), Color3.fromRGB(62 + (k % 3) * 8, 112 + (k % 2) * 10, 52), Enum.Material.Grass, false)
		frond.Name = "PalmFrond"
	end
	for k = 0, 2 do
		local coco = part(parent, "Coconut", Vector3.new(0.8, 0.8, 0.8), CFrame.new(prev + Vector3.new(math.cos(k * 2.1) * 0.6, -0.7, math.sin(k * 2.1) * 0.6)), Color3.fromRGB(96, 70, 40), smooth, false)
		coco.Shape = Enum.PartType.Ball
	end
end

local miami = Instance.new("Folder")
miami.Name = "Miami"
miami.Parent = folder
local cali = Instance.new("Folder")
cali.Name = "California"
cali.Parent = folder

do
	-- Miami: palms along the top of the beach and the famous boardwalk in front of the hotels
	for s = -114, 114, 19 do
		if s < -100 or s > -30 and s < 14 or s > 56 then -- not on the courts
			palm(miami, at(MB, 3, s), 15 + (s % 3) * 2, 1.5 + (s % 2))
		end
	end
	local walk = Vector3.new(206, 2, -555)
	part(miami, "Boardwalk", Vector3.new(6, 0.4, 240), CFrame.new(walk + Vector3.new(0, 0.2, 0)), Color3.fromRGB(150, 116, 82), wood, true)
	for z = -670, -440, 46 do
		local lamp = part(miami, "BoardwalkLamp", Vector3.new(0.4, 9, 0.4), CFrame.new(Vector3.new(209, 6.5, z)), Color3.fromRGB(46, 52, 60), Enum.Material.Metal, true)
		part(miami, "LampHead", Vector3.new(1.2, 0.8, 1.2), lamp.CFrame * CFrame.new(0, 4.8, 0), Color3.fromRGB(255, 236, 200), Enum.Material.Neon, false)
	end
	-- California: palms along the top (like Ocean Avenue), clear of the pier and the court
	for s = -70, 70, 17 do
		if math.abs(s + 40) > 10 then
			palm(cali, at(CB, -2, s), 17 + (s % 2) * 3, -1.5)
		end
	end
end

-- ---------- California pier with a Ferris wheel ----------
local PIER_S, PIER_W, PIER_END = -40, 14, 150
local DECK_Y = 3 -- top of the deck
local wheel = { parts = {} :: { BasePart }, offsets = {} :: { { kind: string, a: number, r: number, size: Vector3 } }, centre = Vector3.zero, angle = 0, cabins = {} :: { BasePart }, board = nil :: BasePart? }
do
	local function pierCF(d: number, s: number, y: number): CFrame
		local p = CB.edge + CB.out * d + CB.side * s
		return CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(p.X, y, p.Z) + CB.out)
	end
	local plank = Color3.fromRGB(146, 112, 80)
	for d = -4, PIER_END, 20 do
		local len = math.min(20, PIER_END - d)
		part(cali, "PierDeck", Vector3.new(PIER_W, 1, len), pierCF(d + len / 2, PIER_S, DECK_Y - 0.5), plank, wood, true)
	end
	-- side platform for the Ferris wheel (west side of the deck)
	part(cali, "WheelDeck", Vector3.new(16, 1, 40), pierCF(70, PIER_S - PIER_W / 2 - 8, DECK_Y - 0.5), plank, wood, true)
	-- end platform: the lookout
	part(cali, "LookoutDeck", Vector3.new(30, 1, 18), pierCF(PIER_END + 9, PIER_S, DECK_Y - 0.5), plank, wood, true)
	-- pillars (only where the deck is above the sand)
	for d = 20, PIER_END + 16, 12 do
		for _, sx in { -PIER_W / 2 + 1, PIER_W / 2 - 1 } do
			local g = BeachShape.ground(CB, d, PIER_S + sx).Y
			local bottom = math.min(g, BeachShape.SEA) - 10
			local top = DECK_Y - 1
			local p = CB.edge + CB.out * d + CB.side * (PIER_S + sx)
			part(cali, "PierPillar", Vector3.new(1.4, top - bottom, 1.4), CFrame.new(Vector3.new(p.X, (top + bottom) / 2, p.Z)), Color3.fromRGB(96, 78, 62), Enum.Material.Wood, true)
		end
	end
	-- railings and lamps
	for _, sx in { -PIER_W / 2 + 0.2, PIER_W / 2 - 0.2 } do
		for d = 0, PIER_END, 20 do
			local len = math.min(20, PIER_END - d)
			local skip = sx < 0 and d >= 50 and d < 90 -- opening to the wheel deck
			if not skip then
				part(cali, "PierRail", Vector3.new(0.3, 0.3, len), pierCF(d + len / 2, PIER_S + sx, DECK_Y + 3), Color3.fromRGB(236, 232, 224), smooth, true)
				part(cali, "PierRailLow", Vector3.new(0.3, 3, len), pierCF(d + len / 2, PIER_S + sx, DECK_Y + 1.5), Color3.fromRGB(236, 232, 224), smooth, true).Transparency = 0.85
			end
		end
		for d = 10, PIER_END, 28 do
			local lamp = part(cali, "PierLamp", Vector3.new(0.4, 10, 0.4), pierCF(d, PIER_S + sx, DECK_Y + 5), Color3.fromRGB(40, 48, 58), Enum.Material.Metal, false)
			part(cali, "PierLampHead", Vector3.new(1.2, 0.8, 1.2), lamp.CFrame * CFrame.new(0, 5.2, 0), Color3.fromRGB(255, 236, 200), Enum.Material.Neon, false)
		end
	end
	-- entrance arch with the sign
	for _, sx in { -PIER_W / 2, PIER_W / 2 } do
		part(cali, "ArchPost", Vector3.new(1, 12, 1), pierCF(-2, PIER_S + sx, DECK_Y + 6), Color3.fromRGB(226, 220, 206), smooth, true)
	end
	local arch = part(cali, "PierArch", Vector3.new(PIER_W + 2, 3, 1), pierCF(-2, PIER_S, DECK_Y + 13), Color3.fromRGB(30, 60, 90), smooth, false)
	billboard(arch, "🎡 CALIFORNIA PIER", Color3.fromRGB(255, 214, 140), 2.5, 400, 320, 56)

	-- aquarium hut (east side) with a touch-tank fact
	local hut = part(cali, "AquariumHut", Vector3.new(10, 7, 12), pierCF(112, PIER_S + PIER_W / 2 + 5, DECK_Y + 3.5), Color3.fromRGB(122, 170, 186), smooth, true)
	part(cali, "AquariumDeck", Vector3.new(12, 1, 14), pierCF(112, PIER_S + PIER_W / 2 + 5, DECK_Y - 0.5), plank, wood, true)
	part(cali, "AquariumRoof", Vector3.new(11, 0.8, 13), pierCF(112, PIER_S + PIER_W / 2 + 5, DECK_Y + 7.4), Color3.fromRGB(238, 234, 226), smooth, true)
	billboard(hut, "🐙 Pier Aquarium", Color3.fromRGB(190, 230, 240), 5, 120)
	local AQUA = {
		"🐙 An octopus has 3 hearts and blue blood, and it can change colour in less than a second!",
		"🦈 Leopard sharks swim along California beaches in summer. They are gentle and eat crabs and clams.",
		"🐠 The bright orange garibaldi is California's state ocean fish.",
		"🦭 Sea lions can sleep floating in the water with one flipper up, like a sail.",
	}
	local aqTurn: { [Player]: number } = {}
	prompt(hut, "Look inside", "Pier Aquarium", function(plr)
		local k = (aqTurn[plr] or 0) % #AQUA + 1
		aqTurn[plr] = k
		plr:SetAttribute("Coach", AQUA[k])
	end)
	Players.PlayerRemoving:Connect(function(plr)
		aqTurn[plr] = nil
	end)
	-- lookout with a telescope
	local scope = part(cali, "Telescope", Vector3.new(0.8, 0.8, 2.4), pierCF(PIER_END + 14, PIER_S, DECK_Y + 3.6), Color3.fromRGB(60, 66, 74), Enum.Material.Metal, false)
	part(cali, "TelescopeStand", Vector3.new(0.4, 3.2, 0.4), pierCF(PIER_END + 14, PIER_S, DECK_Y + 1.6), Color3.fromRGB(60, 66, 74), Enum.Material.Metal, true)
	billboard(scope, "🔭 Lookout", Color3.new(1, 1, 1), 2, 60)
	local SEE = {
		"🐬 Dolphins! Bottlenose dolphins swim near California piers almost every day, often in groups called pods.",
		"🐋 A gray whale blows a spout! Gray whales swim 10,000 miles every year between Alaska and Mexico.",
		"🦅 A brown pelican dives head-first into the water to scoop up fish in its stretchy throat pouch.",
	}
	local seeTurn: { [Player]: number } = {}
	prompt(scope, "Look", "Telescope", function(plr)
		local k = (seeTurn[plr] or 0) % #SEE + 1
		seeTurn[plr] = k
		plr:SetAttribute("Coach", SEE[k])
	end)
	Players.PlayerRemoving:Connect(function(plr)
		seeTurn[plr] = nil
	end)

	-- Ferris wheel: turns in the plane of the pier (out and up), beside the deck
	local ws = PIER_S - PIER_W / 2 - 8
	local c = CB.edge + CB.out * 70 + CB.side * ws
	local R = 18
	wheel.centre = Vector3.new(c.X, DECK_Y + R + 3, c.Z)
	local wf = Instance.new("Folder")
	wf.Name = "FerrisWheel"
	wf.Parent = cali
	for _, off in { -2.2, 2.2 } do
		local legBase = c + CB.side * off
		for _, dd in { -9, 9 } do
			local foot = Vector3.new(legBase.X, DECK_Y, legBase.Z) + CB.out * dd
			local mid = (foot + (wheel.centre + CB.side * off)) / 2
			part(wf, "WheelLeg", Vector3.new(1, (foot - (wheel.centre + CB.side * off)).Magnitude, 1), CFrame.lookAt(mid, wheel.centre + CB.side * off) * CFrame.Angles(math.rad(90), 0, 0), Color3.fromRGB(226, 226, 220), Enum.Material.Metal, true)
		end
	end
	part(wf, "WheelHub", Vector3.new(5.4, 2.4, 2.4), CFrame.new(wheel.centre) * CFrame.lookAt(Vector3.zero, CB.side) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(200, 60, 56), Enum.Material.Metal, false).Shape = Enum.PartType.Cylinder
	local N_RIM, N_CAB = 24, 10
	local function add(kind: string, a: number, r: number, size: Vector3, color: Color3, material: Enum.Material)
		local p = part(wf, "Wheel" .. kind, size, CFrame.new(wheel.centre), color, material, false)
		p.CanQuery = kind == "Cabin"
		table.insert(wheel.parts, p)
		table.insert(wheel.offsets, { kind = kind, a = a, r = r, size = size })
		return p
	end
	for i = 0, N_RIM - 1 do
		add("Rim", i / N_RIM * math.pi * 2, R, Vector3.new(0.6, 0.6, 2 * math.pi * R / N_RIM + 0.4), Color3.fromRGB(236, 236, 230), Enum.Material.Metal)
	end
	for i = 0, N_CAB - 1 do
		add("Spoke", i / N_CAB * math.pi * 2, R / 2, Vector3.new(0.3, 0.3, R), Color3.fromRGB(210, 210, 204), Enum.Material.Metal)
	end
	local CAB = { Color3.fromRGB(200, 70, 64), Color3.fromRGB(232, 170, 60), Color3.fromRGB(70, 140, 190), Color3.fromRGB(90, 160, 110), Color3.fromRGB(170, 100, 170) }
	for i = 0, N_CAB - 1 do
		local cab = add("Cabin", i / N_CAB * math.pi * 2, R + 2.2, Vector3.new(3.4, 3, 3), CAB[i % #CAB + 1], smooth)
		table.insert(wheel.cabins, cab)
		add("CabinRoof", i / N_CAB * math.pi * 2, R + 2.2, Vector3.new(3.8, 0.4, 3.4), Color3.fromRGB(240, 240, 236), smooth)
	end
	local board = part(cali, "WheelBoarding", Vector3.new(4, 1, 4), CFrame.new(Vector3.new(c.X, DECK_Y + 0.5, c.Z) + CB.side * 4.5), Color3.fromRGB(200, 60, 56), smooth, false)
	billboard(board, "🎡 Ride the Ferris wheel", Color3.fromRGB(255, 220, 160), 3, 80)
	wheel.board = board
end

local function wheelCF(o: { kind: string, a: number, r: number, size: Vector3 }, angle: number): CFrame
	local a = o.a + angle
	local radial = CB.out * math.cos(a) + Vector3.new(0, math.sin(a), 0)
	local tangent = -CB.out * math.sin(a) + Vector3.new(0, math.cos(a), 0)
	local p = wheel.centre + radial * o.r
	if o.kind == "Cabin" then
		return CFrame.new(p + Vector3.new(0, -2.2, 0) - radial * 2.2) * CFrame.lookAt(Vector3.zero, CB.out)
	elseif o.kind == "CabinRoof" then
		return CFrame.new(p + Vector3.new(0, -0.5, 0) - radial * 2.2) * CFrame.lookAt(Vector3.zero, CB.out)
	elseif o.kind == "Spoke" then
		return CFrame.lookAt(p, p + radial)
	end
	return CFrame.lookAt(p, p + tangent)
end

-- riders
type WheelRider = { cab: number, weld: WeldConstraint, until_: number }
local wheelRiders: { [Player]: WheelRider } = {}
local WHEEL_TURN = 50 -- seconds per turn
local function lowestCabin(): number
	local best, bestY = 1, math.huge
	for i, cab in wheel.cabins do
		if cab.CFrame.Position.Y < bestY then
			best, bestY = i, cab.CFrame.Position.Y
		end
	end
	return best
end
local function getOffWheel(plr: Player)
	local r = wheelRiders[plr]
	if not r then
		return
	end
	wheelRiders[plr] = nil
	r.weld:Destroy()
	local hum, root = rootOf(plr)
	if hum and root then
		hum.PlatformStand = false
		Teleport.place(plr, (wheel.board :: any).CFrame * CFrame.new(0, 3.5, 0))
	end
	plr:SetAttribute("OnTrain", nil)
	plr:SetAttribute("InRide", nil)
	plr:SetAttribute("Coach", "🎡 What a view! A Ferris wheel is a giant wheel: the cabins hang on pins and gravity keeps them upright the whole way round.")
end
prompt(wheel.board :: any, "Ride", "Ferris wheel", function(plr)
	if wheelRiders[plr] then
		return
	end
	local hum, root = rootOf(plr)
	if not (hum and root) or hum.SeatPart then
		return
	end
	local i = lowestCabin()
	local cab = wheel.cabins[i]
	hum.PlatformStand = true
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = cab.CFrame * CFrame.new(0, 0.6, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = cab
	weld.Part1 = root
	weld.Parent = cab
	wheelRiders[plr] = { cab = i, weld = weld, until_ = os.clock() + WHEEL_TURN }
	plr:SetAttribute("OnTrain", true) -- the pet waits on the pier
	plr:SetAttribute("InRide", true)
	plr:SetAttribute("Coach", "🎡 Up you go! One full turn. Look out over the Pacific and the red bridge.")
end)
Players.PlayerRemoving:Connect(function(plr)
	wheelRiders[plr] = nil
end)

-- ---------- beach games ----------
type Court = {
	beach: BeachShape.Beach,
	game: string, -- "soccer" or "volley"
	d0: number, d1: number, s0: number, s1: number, -- the court in beach coordinates
	ball: BeachBall.Ball, ballPart: BasePart,
	bots: { { bot: Bot, team: number, role: string, home: Vector3, cool: number, sitting: boolean } },
	score: { number }, label: TextLabel,
	net: BeachBall.Net?, netS: number,
	lastHit: number, -- team that touched it last
	serveAt: number, -- when to serve (volley) or restart (soccer)
	served: boolean,
	rally: number,
	thanks: { [Player]: number },
	-- build 113 (owner: "make beach games playable minigames, now they look awkward"):
	-- a court is idle (robots wait, ball still) until a kid taps PLAY; then 3-2-1-GO, a timed match
	-- with the score and clock on screen, a result, and back to idle.
	state: string, goAt: number, endsAt: number, inGame: { [Player]: boolean }, hudAt: number, marker: BasePart?, title: string, prompt: ProximityPrompt?,
}
local courts: { Court } = {}
local MATCH_TIME = { soccer = 120, volley = 150 }
local WIN_AT = { soccer = 3, volley = 5 }

-- world point at (d, s) of a court, on the sand
local function cpt(c: Court, d: number, s: number): Vector3
	return at(c.beach, d, s)
end
local function inside(c: Court, p: Vector3, pad: number): boolean
	local d, s = BeachShape.local_(c.beach, p)
	return d >= c.d0 - pad and d <= c.d1 + pad and s >= c.s0 - pad and s <= c.s1 + pad
end
local function sideOf(c: Court, p: Vector3): number -- 1 = low s half, 2 = high s half
	local _, s = BeachShape.local_(c.beach, p)
	return if s < c.netS then 1 else 2
end

local function courtLines(c: Court, parent: Instance, color: Color3)
	local function line(d0: number, s0: number, d1: number, s1: number)
		local a, b = cpt(c, d0, s0), cpt(c, d1, s1)
		local mid = (a + b) / 2 + Vector3.new(0, 0.06, 0)
		local len = (b - a).Magnitude + 0.4
		part(parent, "CourtLine", Vector3.new(0.4, 0.1, len), CFrame.lookAt(mid, mid + (b - a)), color, smooth, false).CanQuery = false
	end
	line(c.d0, c.s0, c.d1, c.s0)
	line(c.d0, c.s1, c.d1, c.s1)
	line(c.d0, c.s0, c.d0, c.s1)
	line(c.d1, c.s0, c.d1, c.s1)
	if c.game == "soccer" then
		line(c.d0, c.netS, c.d1, c.netS)
	end
end

local function newCourt(beach: BeachShape.Beach, game: string, d0: number, d1: number, s0: number, s1: number, parent: Instance): Court
	local f = Instance.new("Folder")
	f.Name = if game == "soccer" then "BeachSoccer" else "BeachVolleyball"
	f.Parent = parent
	local c: Court = {
		beach = beach, game = game, d0 = d0, d1 = d1, s0 = s0, s1 = s1,
		ball = BeachBall.new(Vector3.zero, if game == "soccer" then 90 else 34, if game == "soccer" then 0.45 else 0.3, if game == "soccer" then 1.6 else 4, if game == "soccer" then 1.1 else 1.2),
		ballPart = nil :: any, bots = {}, score = { 0, 0 }, label = nil :: any, net = nil, netS = (s0 + s1) / 2,
		lastHit = 0, serveAt = os.clock() + 3, served = false, rally = 0, thanks = {},
		state = "idle", goAt = 0, endsAt = 0, inGame = {}, hudAt = 0, marker = nil, title = if game == "soccer" then "Beach Soccer" else "Beach Volleyball",
	}
	courtLines(c, f, Color3.fromRGB(240, 238, 230))
	local ball = part(f, "GameBall", Vector3.new(c.ball.r * 2, c.ball.r * 2, c.ball.r * 2), CFrame.new(cpt(c, (d0 + d1) / 2, c.netS) + Vector3.new(0, c.ball.r, 0)), if game == "soccer" then Color3.fromRGB(238, 238, 232) else Color3.fromRGB(240, 214, 90), smooth, false)
	ball.Shape = Enum.PartType.Ball
	ball.CanQuery = false
	c.ballPart = ball
	c.ball.pos = ball.CFrame.Position
	-- scoreboard post at the side
	local post = part(f, "ScorePost", Vector3.new(0.5, 7, 0.5), CFrame.new(cpt(c, d0 - 4, c.netS) + Vector3.new(0, 3.5, 0)), Color3.fromRGB(60, 64, 70), Enum.Material.Metal, true)
	c.label = billboard(post, "", Color3.new(1, 1, 1), 5, 120, 300, 56)
	local play = Instance.new("ProximityPrompt")
	play.ActionText = "PLAY"
	play.ObjectText = if game == "soccer" then "Beach Soccer" else "Beach Volleyball"
	play.HoldDuration = 0
	play.MaxActivationDistance = 14
	play.RequiresLineOfSight = false
	play.Parent = post
	c.prompt = play
	play.Triggered:Connect(function(plr)
		if c.state == "idle" then
			c.state = "count"
			c.goAt = os.clock() + 3.2
			c.score = { 0, 0 }
			c.lastHit = 0
			c.served = false
			c.inGame[plr] = true
			for _, n in { 3, 2, 1 } do
				task.delay(3 - n, function()
					for who in c.inGame do
						who:SetAttribute("FlashText", (if game == "soccer" then "⚽ " else "🏐 ") .. n .. "...")
					end
				end)
			end
			plr:SetAttribute("Coach", if game == "soccer" then "⚽ BEACH SOCCER! You are 🔵 BLUE with a teammate. Run into the ball to kick it: face the orange goal and it flies in! First to 3 goals, 2 minutes." else "🏐 BEACH VOLLEYBALL! Stand on the yellow ring on the sand: that is where the ball will land, and you hit it over the net. First to 5, robots and all!")
		elseif c.state == "play" or c.state == "count" then
			c.inGame[plr] = true
			plr:SetAttribute("Coach", "Joined the game! " .. (if game == "soccer" then "You are on 🔵 BLUE." else "Stand on the ring where the ball lands."))
		end
	end)
	local goalW = 0
	if game == "soccer" then
		-- goals at both ends (s0 and s1), mouth 12 wide in d, 5 high
		goalW = 12
		local midD = (d0 + d1) / 2
		for _, gs in { s0, s1 } do
			for _, dd in { -goalW / 2, goalW / 2 } do
				part(f, "GoalPost", Vector3.new(0.5, 5, 0.5), CFrame.new(cpt(c, midD + dd, gs) + Vector3.new(0, 2.5, 0)), Color3.new(1, 1, 1), smooth, true)
			end
			local a, b = cpt(c, midD - goalW / 2, gs), cpt(c, midD + goalW / 2, gs)
			local mid = (a + b) / 2 + Vector3.new(0, 5, 0)
			part(f, "GoalBar", Vector3.new(0.5, 0.5, goalW), CFrame.lookAt(mid, mid + (b - a)), Color3.new(1, 1, 1), smooth, true)
			local back = cpt(c, midD, gs + (if gs == s0 then -2.5 else 2.5)) + Vector3.new(0, 2.5, 0)
			part(f, "GoalNet", Vector3.new(goalW, 5, 0.2), CFrame.lookAt(back, back + c.beach.side), Color3.fromRGB(230, 230, 226), Enum.Material.Fabric, false).Transparency = 0.6
		end
		billboard(post, "⚽ BEACH SOCCER: tap PLAY! Run into the ball to kick it. First to 3 goals.", Color3.fromRGB(255, 230, 160), 9, 90, 340, 50)
	else
		-- net across the middle of the court (along d)
		local top = cpt(c, d0, c.netS).Y + 7.5
		for _, dd in { d0 - 1.5, d1 + 1.5 } do
			part(f, "NetPole", Vector3.new(0.5, 9, 0.5), CFrame.new(cpt(c, dd, c.netS) + Vector3.new(0, 4.5, 0)), Color3.fromRGB(235, 235, 230), Enum.Material.Metal, true)
		end
		local a, b = cpt(c, d0 - 1.5, c.netS), cpt(c, d1 + 1.5, c.netS)
		local mid = (a + b) / 2 + Vector3.new(0, 6, 0)
		part(f, "Net", Vector3.new(0.2, 3, (b - a).Magnitude), CFrame.lookAt(mid, mid + (b - a)), Color3.fromRGB(30, 36, 44), Enum.Material.Fabric, false).Transparency = 0.45
		part(f, "NetTape", Vector3.new(0.25, 0.35, (b - a).Magnitude), CFrame.lookAt(mid + Vector3.new(0, 1.5, 0), mid + Vector3.new(0, 1.5, 0) + (b - a)), Color3.new(1, 1, 1), smooth, false)
		local netAt = if math.abs(beach.side.X) > 0 then cpt(c, d0, c.netS).X else cpt(c, d0, c.netS).Z
		local lo = if math.abs(beach.side.X) > 0 then math.min(a.Z, b.Z) else math.min(a.X, b.X)
		local hi = if math.abs(beach.side.X) > 0 then math.max(a.Z, b.Z) else math.max(a.X, b.X)
		c.net = { axis = if math.abs(beach.side.X) > 0 then "x" else "z", at = netAt, top = top, lo = lo, hi = hi }
		billboard(post, "🏐 BEACH VOLLEYBALL: tap PLAY! Stand on the ring where the ball lands. First to 5.", Color3.fromRGB(255, 230, 160), 9, 90, 340, 50)
		-- where the ball will land: a ring on the sand (big help for kids)
		local ring = part(f, "LandingRing", Vector3.new(0.2, 5, 5), CFrame.new(cpt(c, d0, c.netS)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(250, 236, 160), smooth, false)
		ring.Shape = Enum.PartType.Cylinder
		ring.Transparency = 1
		ring.CanQuery = false
		c.marker = ring
	end
	-- robot players: soccer 2 v 2 (keeper + striker), volleyball 2 v 2
	for team = 1, 2 do
		for k = 1, 2 do
			local role = if c.game == "soccer" then (if k == 1 then "keeper" else "striker") else (if k == 1 then "front" else "back")
			local s = if team == 1 then c.s0 + (c.netS - c.s0) * (if k == 1 then 0.15 else 0.6) else c.s1 - (c.s1 - c.netS) * (if k == 1 then 0.15 else 0.6)
			if c.game == "volley" then
				s = if team == 1 then c.netS - (if k == 1 then 3 else 9) else c.netS + (if k == 1 then 3 else 9)
			end
			local d = (c.d0 + c.d1) / 2 + (if k == 1 then -2 else 3)
			local home = cpt(c, d, s)
			local color = if team == 1 then Color3.fromRGB(70, 130, 180) else Color3.fromRGB(226, 120, 60)
			local bot = makeBot(f, color, home, team)
			table.insert(c.bots, { bot = bot, team = team, role = role, home = home, cool = 0, sitting = false })
		end
	end
	table.insert(courts, c)
	return c
end

-- Miami: soccer (s -95..-35) and volleyball (s 19..51) on the flat berm; California: volleyball on its berm
newCourt(MB, "soccer", 10, 42, -95, -35, miami)
newCourt(MB, "volley", 18, 34, 19, 51, miami)
newCourt(CB, "volley", 5, 21, 4, 36, cali)

local CHEER = { "Nice one!", "Great hit!", "Whoa!", "Good try!", "Let's go!", "So close!" }

local function showScore(c: Court, extra: string?)
	local a, b = c.score[1], c.score[2]
	local txt = (if c.game == "soccer" then "⚽ " else "🏐 ") .. "🔵 " .. a .. "  -  " .. b .. " 🟠"
	c.label.Text = if extra then txt .. "  " .. extra else txt
end

local function playersOn(c: Court): { { plr: Player, root: BasePart } }
	local out = {}
	for _, plr in Players:GetPlayers() do
		local hum, root = rootOf(plr)
		if hum and root and not hum.SeatPart and inside(c, root.Position, 3) then
			table.insert(out, { plr = plr, root = root })
		end
	end
	return out
end

local function groundY(c: Court): number
	return cpt(c, (c.d0 + c.d1) / 2, c.netS).Y
end

local function resetBall(c: Court, pos: Vector3)
	c.ball.pos = pos
	c.ball.vel = Vector3.zero
end

local function finishMatch(c: Court, winner: number, people: { { plr: Player, root: BasePart } })
	local playerTeam = if c.game == "soccer" then 1 else nil
	for _, p in people do
		local team = playerTeam or sideOf(c, p.root.Position)
		if team == winner then
			tickets(p.plr).Value += 3
			p.plr:SetAttribute("FlashText", (if c.game == "soccer" then "⚽" else "🏐") .. " YOU WIN! +3 tickets")
		else
			tickets(p.plr).Value += 1
			p.plr:SetAttribute("Coach", (if c.game == "soccer" then "⚽" else "🏐") .. " Good game! +1 ticket for playing. The robots want a rematch!")
		end
	end
	c.score = { 0, 0 }
	c.state = "done"
	c.goAt = os.clock() + 5 -- back to idle after the result
	for who in c.inGame do
		if who.Parent then
			who:SetAttribute("GoText", nil)
			who:SetAttribute("InRide", nil)
		end
	end
	table.clear(c.inGame)
end

-- idle court: robots stand at their spots watching, the ball waits in the middle
local function idleCourt(c: Court, now: number)
	local midD = (c.d0 + c.d1) / 2
	resetBall(c, cpt(c, midD, c.netS) + Vector3.new(0, c.ball.r, 0))
	for _, cb in c.bots do
		local toward = cpt(c, midD, c.netS) - cb.bot.pos
		local nextPos = BeachBall.approach(cb.bot.pos, cb.home, 6, 1 / 30)
		place(cb.bot, nextPos, toward)
		sayTick(cb.bot, nil)
	end
	if c.marker then
		c.marker.Transparency = 1
	end
	if c.state == "done" and now >= c.goAt then
		c.state = "idle"
		if c.prompt then
			c.prompt.ActionText = "PLAY"
			c.prompt.Enabled = true
		end
		showScore(c, "▶ tap PLAY")
	elseif c.state == "count" and now >= c.goAt then
		c.state = "play"
		if c.prompt then
			-- build 122 (Mac: still said JOIN after joining): no prompt during a match, you join by
			-- walking onto the court; it comes back as PLAY when the match ends
			c.prompt.Enabled = false
		end
		c.endsAt = now + MATCH_TIME[c.game]
		c.serveAt = now + 0.5
		c.served = false
		for who in c.inGame do
			who:SetAttribute("FlashText", (if c.game == "soccer" then "⚽ " else "🏐 ") .. "GO!")
		end
		showScore(c)
	end
end

-- the score and clock on screen for everyone in the game, and the end of time
local function matchClock(c: Court, now: number, people: { { plr: Player, root: BasePart } }): boolean
	for _, p in people do
		if not c.inGame[p.plr] then
			c.inGame[p.plr] = true
			p.plr:SetAttribute("FlashText", (if c.game == "soccer" then "⚽ You joined Beach Soccer on 🔵 BLUE!" else "🏐 You joined Beach Volleyball!"))
			p.plr:SetAttribute("InRide", true) -- pets wait at the edge, reminders stay quiet (Mac)
		end
	end
	for who in c.inGame do
		if not who.Parent then
			c.inGame[who] = nil
		end
	end
	if now >= c.hudAt then
		c.hudAt = now + 0.5
		local left = math.max(0, math.ceil(c.endsAt - now))
		local txt = (if c.game == "soccer" then "⚽ " else "🏐 ") .. "🔵 " .. c.score[1] .. " - " .. c.score[2] .. " 🟠   ⏱ " .. left // 60 .. ":" .. string.format("%02d", left % 60)
		for who in c.inGame do
			who:SetAttribute("GoText", txt)
		end
	end
	if now >= c.endsAt then
		local winner = if c.score[1] > c.score[2] then 1 elseif c.score[2] > c.score[1] then 2 else 0
		for _, p in people do
			if winner == 0 then
				tickets(p.plr).Value += 2
				p.plr:SetAttribute("FlashText", "⏱ TIME! A draw. +2 tickets")
			end
		end
		if winner == 0 then
			c.score = { 0, 0 }
			c.state = "done"
			c.goAt = now + 5
			for who in c.inGame do
				who:SetAttribute("GoText", nil)
				who:SetAttribute("InRide", nil)
			end
			table.clear(c.inGame)
			showScore(c, "Draw!")
		else
			finishMatch(c, winner, people)
			showScore(c, if winner == 1 then "🔵 won!" else "🟠 won!")
		end
		return true
	end
	return false
end

-- ---- soccer ----
local function stepSoccer(c: Court, dt: number, now: number)
	if c.state ~= "play" then
		idleCourt(c, now)
		return
	end
	local people = playersOn(c)
	if matchClock(c, now, people) then
		return
	end
	local g = groundY(c)
	local midD = (c.d0 + c.d1) / 2
	local goal1, goal2 = cpt(c, midD, c.s0), cpt(c, midD, c.s1) -- team 1 defends s0
	if now < c.serveAt then
		resetBall(c, cpt(c, midD, c.netS) + Vector3.new(0, c.ball.r, 0))
	else
		BeachBall.step(c.ball, dt, g)
	end
	local b = c.ball.pos
	local bd, bs = BeachShape.local_(c.beach, b)
	-- goal or out?
	if bs < c.s0 or bs > c.s1 then
		if math.abs(bd - midD) < 6 and b.Y < g + 5 then
			local scorer = if bs < c.s0 then 2 else 1
			c.score[scorer] += 1
			for _, p in people do
				p.plr:SetAttribute("FlashText", if scorer == 1 then "⚽ GOAL for 🔵!" else "⚽ GOAL for 🟠!")
			end
			for _, cb in c.bots do
				if cb.team == scorer then
					say(cb.bot, "GOAL!", 2)
				end
			end
			if c.score[scorer] >= WIN_AT.soccer then
				finishMatch(c, scorer, people)
				showScore(c, if scorer == 1 then "🔵 won!" else "🟠 won!")
			else
				showScore(c)
			end
			c.serveAt = now + 3
		else
			c.serveAt = now + 1.5 -- out: back to the middle
		end
		resetBall(c, cpt(c, midD, c.netS) + Vector3.new(0, c.ball.r, 0))
		return
	end
	if bd < c.d0 - 2 or bd > c.d1 + 2 then
		-- over the side line: throw-in from the line
		resetBall(c, cpt(c, math.clamp(bd, c.d0, c.d1), bs) + Vector3.new(0, c.ball.r, 0))
	end
	-- players kick by running into the ball (phone and computer alike)
	for _, p in people do
		local r = p.root
		if flat(r.Position, b) < 3.6 and b.Y < r.Position.Y + 2 and now > (c.thanks[p.plr] or 0) then
			c.thanks[p.plr] = now + 0.35
			local run = Vector3.new(r.AssemblyLinearVelocity.X, 0, r.AssemblyLinearVelocity.Z)
			local dir = if run.Magnitude > 2 then run.Unit else Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z).Unit
			-- a little help: if roughly facing the orange goal, aim at it
			local toGoal = Vector3.new(goal2.X - b.X, 0, goal2.Z - b.Z)
			if toGoal.Magnitude > 0.1 and dir:Dot(toGoal.Unit) > 0.6 then
				local aimD = midD + rng:NextNumber(-4, 4)
				local target = cpt(c, aimD, c.s1 + 1)
				c.ball.vel = BeachBall.kick(b, target, 38, 6)
			else
				c.ball.vel = dir * 34 + Vector3.new(0, 6, 0)
			end
			c.lastHit = 1
		end
	end
	-- robots: team 1 (blue) helps the players; when 2+ players are on, blue's striker sits out
	local blueStrikerOut = #people >= 2
	for _, cb in c.bots do
		local bot = cb.bot
		local own, attack = if cb.team == 1 then goal1 else goal2, if cb.team == 1 then goal2 else goal1
		local spot
		local sitting = cb.team == 1 and cb.role == "striker" and blueStrikerOut
		if sitting then
			spot = cpt(c, c.d0 - 5, c.netS - 6)
		else
			spot = BeachBall.soccerSpot(cb.role, b, own, attack)
			if cb.role == "keeper" then
				spot = Vector3.new(spot.X, own.Y, spot.Z)
				-- the keeper leaves the goal to clear a ball close to it
				if flat(b, own) < 12 then
					spot = b
				end
			end
		end
		-- fair play: orange is a bit slower when it is winning against kids
		local speed = if cb.role == "keeper" then 11 else 13
		if cb.team == 2 and #people > 0 and c.score[2] > c.score[1] then
			speed *= 0.8
		end
		local nextPos = BeachBall.approach(bot.pos, spot, speed, dt)
		place(bot, Vector3.new(nextPos.X, at(c.beach, BeachShape.local_(c.beach, nextPos)).Y, nextPos.Z), b - bot.pos)
		-- kick
		if not sitting and flat(bot.pos, b) < 2.8 and b.Y < bot.pos.Y + 3 and now > cb.cool and now >= c.serveAt then
			cb.cool = now + 0.7
			act(bot, "kick", 0.3)
			local distGoal = flat(b, attack)
			local target
			if distGoal < 26 or cb.role == "keeper" then
				target = cpt(c, midD + rng:NextNumber(-5, 5), if cb.team == 1 then c.s1 + 1 else c.s0 - 1)
				c.ball.vel = BeachBall.kick(b, target, if cb.role == "keeper" then 34 else 30, 5)
			else
				-- dribble forward, away from the nearest opponent
				target = attack + Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))
				c.ball.vel = BeachBall.kick(b, target, 16, 1)
			end
			c.lastHit = cb.team
		end
		sayTick(bot, if cb.team == 1 then "🔵" else "🟠")
	end
end

-- ---- volleyball ----
local function halfBox(c: Court, team: number): (Vector3, Vector3)
	if team == 1 then
		return cpt(c, c.d0 + 1, c.s0 + 1), cpt(c, c.d1 - 1, c.netS - 2)
	end
	return cpt(c, c.d0 + 1, c.netS + 2), cpt(c, c.d1 - 1, c.s1 - 1)
end

local function hitOver(c: Court, from: Vector3, team: number, defenders: { Vector3 }, power: number)
	local lo, hi = halfBox(c, 3 - team)
	local target = BeachBall.openSpot(lo, hi, defenders, rng:NextNumber())
	c.ball.vel = BeachBall.lob(from, target + Vector3.new(0, c.ball.r, 0), c.ball.g, 9 + power)
	c.lastHit = team
	c.rally += 1
end

local function stepVolley(c: Court, dt: number, now: number)
	if c.state ~= "play" then
		idleCourt(c, now)
		return
	end
	local people = playersOn(c)
	if matchClock(c, now, people) then
		return
	end
	local g = groundY(c)
	-- which side are the players on? robots step out to make room
	local onSide = { 0, 0 }
	for _, p in people do
		local t = sideOf(c, p.root.Position)
		onSide[t] += 1
	end
	if not c.served then
		-- the serve: ball floats above the serving robot (or the middle of the serving half)
		local server = if c.lastHit == 0 then 1 else c.lastHit
		local lo, hi = halfBox(c, server)
		local spot = (lo + hi) / 2
		for _, cb in c.bots do
			if cb.team == server and cb.role == "back" and not cb.sitting then
				spot = cb.bot.pos
				break
			end
		end
		resetBall(c, Vector3.new(spot.X, g + 6, spot.Z))
		if now >= c.serveAt then
			c.served = true
			local positions = {}
			for _, cb in c.bots do
				if cb.team ~= server and not cb.sitting then
					table.insert(positions, cb.bot.pos)
				end
			end
			hitOver(c, c.ball.pos, server, positions, 2)
			c.rally = 0
		end
	else
		local landed = BeachBall.step(c.ball, dt, g, c.net)
		if landed then
			local b = c.ball.pos
			local winner
			if inside(c, b, 0.5) then
				winner = 3 - sideOf(c, b)
			else
				winner = if c.lastHit == 0 then 1 else 3 - c.lastHit -- out: the other team scores
			end
			c.score[winner] += 1
			c.lastHit = winner -- winner serves
			if c.rally >= 6 then
				for _, p in people do
					p.plr:SetAttribute("FlashText", "🏐 Great rally! " .. c.rally .. " hits")
				end
			end
			for _, cb in c.bots do
				say(cb.bot, if cb.team == winner then CHEER[rng:NextInteger(1, 3)] else CHEER[rng:NextInteger(4, 6)], 2)
			end
			if c.score[winner] >= WIN_AT.volley then
				finishMatch(c, winner, people)
				showScore(c, if winner == 1 then "🔵 won!" else "🟠 won!")
			else
				showScore(c)
			end
			c.serveAt = now + 2.5
			c.served = false
			return
		end
	end
	local b = c.ball.pos
	local landing = BeachBall.landing(b, c.ball.vel, c.ball.g, g + 3) or b
	if c.marker then
		local flying = c.served and b.Y > g + 2.5
		c.marker.Transparency = if flying then 0.25 else 1
		c.marker.CFrame = CFrame.new(Vector3.new(landing.X, g + 0.12, landing.Z)) * CFrame.Angles(0, 0, math.rad(90))
	end
	local landSide = sideOf(c, landing)
	-- players: stand under the ball to bump it over
	for _, p in people do
		local r = p.root
		if flat(r.Position, b) < 5.5 and b.Y > r.Position.Y - 2.5 and b.Y < r.Position.Y + 9 and c.ball.vel.Y < 4 and now > (c.thanks[p.plr] or 0) and c.served then
			c.thanks[p.plr] = now + 0.5
			local team = sideOf(c, r.Position)
			local def = {}
			for _, cb in c.bots do
				if cb.team ~= team and not cb.sitting then
					table.insert(def, cb.bot.pos)
				end
			end
			hitOver(c, b, team, def, 3)
			p.plr:SetAttribute("FlashText", "🏐 Hit!")
		end
	end
	-- robots: the one nearest the landing spot goes for it, the partner covers the rest of the half
	for team = 1, 2 do
		local mine = {}
		for _, cb in c.bots do
			if cb.team == team then
				cb.sitting = onSide[team] >= 1 and cb.role == "front" or onSide[team] >= 2
				table.insert(mine, cb)
			end
		end
		local chaser = nil
		if landSide == team and c.served then
			local best = math.huge
			for _, cb in mine do
				if not cb.sitting then
					local dd = flat(cb.bot.pos, landing)
					if dd < best then
						chaser, best = cb, dd
					end
				end
			end
			-- if a player on this side is closer, leave it to them
			for _, p in people do
				if sideOf(c, p.root.Position) == team and flat(p.root.Position, landing) < best then
					chaser = nil
				end
			end
		end
		for _, cb in mine do
			local bot = cb.bot
			local spot
			if cb.sitting then
				spot = cpt(c, c.d0 - 4, if team == 1 then c.s0 + 3 else c.s1 - 3)
			elseif cb == chaser then
				spot = landing
			else
				spot = cb.home
			end
			local nextPos = BeachBall.approach(bot.pos, spot, if cb == chaser then 15 else 9, dt)
			place(bot, Vector3.new(nextPos.X, g, nextPos.Z), Vector3.new(b.X - nextPos.X, 0, b.Z - nextPos.Z))
			-- hit
			if cb == chaser and flat(bot.pos, b) < 3.5 and b.Y < bot.pos.Y + 8 and b.Y > bot.pos.Y + 1 and c.ball.vel.Y < 0 and now > cb.cool then
				cb.cool = now + 0.6
				act(bot, "reach", 0.45)
				-- robots are good, not perfect: about 1 in 9 shanks it out
				local def = {}
				for _, other in c.bots do
					if other.team ~= team and not other.sitting then
						table.insert(def, other.bot.pos)
					end
				end
				for _, p in people do
					if sideOf(c, p.root.Position) ~= team then
						table.insert(def, p.root.Position)
					end
				end
				-- build 114 (Mac: a rally never ended): misses get likelier as the rally goes on
				if rng:NextNumber() < math.min(0.55, 0.12 + c.rally * 0.06 + (if #people > 0 then 0.08 else 0)) then
					c.ball.vel = Vector3.new(rng:NextNumber(-12, 12), 22, rng:NextNumber(-12, 12))
					c.lastHit = team
					say(bot, "Oops!", 1.5)
				else
					hitOver(c, b, team, def, if #people > 0 then 2 else 4)
				end
			end
			sayTick(bot, if team == 1 then "🔵" else "🟠")
		end
	end
end

for _, c in courts do
	showScore(c, "▶ tap PLAY")
end

-- ---------- beachgoers ----------
type Goer = { bot: Bot, kind: string, beach: BeachShape.Beach, d: number, s: number, s0: number, s1: number, dir: number, wait: number, greeted: { [Player]: number } }
local goers: { Goer } = {}
local FACTS = {
	"Sand is made of tiny bits of rock and shells, ground down by waves over thousands of years.",
	"The ocean is salty because rivers carry salt from rocks into the sea, and the sun only takes the water back.",
	"Waves are made by wind. The longer and stronger the wind blows, the bigger the waves.",
	"Two high tides a day! The Moon's gravity pulls the ocean towards it.",
	"Wet sand is firm because water makes tiny bridges between the grains. That's why sandcastles need wet sand!",
	"Seagulls can drink salt water. A special gland above their eyes gets rid of the salt.",
	"Sunscreen every 2 hours keeps your skin safe, even on cloudy days.",
	"Crabs breathe with gills, so they keep them wet to breathe on land.",
}
local factN = 0
local function nextFact(): string
	factN = factN % #FACTS + 1
	return FACTS[factN]
end

local TOWEL = { Color3.fromRGB(232, 120, 110), Color3.fromRGB(110, 170, 210), Color3.fromRGB(245, 214, 120), Color3.fromRGB(140, 200, 160), Color3.fromRGB(220, 160, 200), Color3.fromRGB(250, 246, 236) }
local function towel(parent: Instance, p: Vector3, dir: Vector3, k: number)
	local c = TOWEL[k % #TOWEL + 1]
	part(parent, "Towel", Vector3.new(3.4, 0.15, 6.6), CFrame.lookAt(p + Vector3.new(0, 0.08, 0), p + Vector3.new(0, 0.08, 0) + dir), c, Enum.Material.Fabric, false)
	part(parent, "TowelStripe", Vector3.new(3.42, 0.16, 0.6), CFrame.lookAt(p + Vector3.new(0, 0.09, 0), p + Vector3.new(0, 0.09, 0) + dir) * CFrame.new(0, 0, -2.4), Color3.new(1, 1, 1), Enum.Material.Fabric, false)
end
local function beachChair(parent: Instance, p: Vector3, face: Vector3, k: number)
	local c = TOWEL[(k + 2) % #TOWEL + 1]
	local cf = CFrame.lookAt(p, p + face)
	part(parent, "ChairSeat", Vector3.new(2.4, 0.3, 2.4), cf * CFrame.new(0, 0.9, 0), c, Enum.Material.Fabric, false)
	part(parent, "ChairBack", Vector3.new(2.4, 2.6, 0.3), cf * CFrame.new(0, 1.9, 1.3) * CFrame.Angles(math.rad(-20), 0, 0), c, Enum.Material.Fabric, false)
	for _, x in { -1.1, 1.1 } do
		part(parent, "ChairLeg", Vector3.new(0.15, 0.9, 2.4), cf * CFrame.new(x, 0.45, 0), Color3.fromRGB(220, 220, 214), Enum.Material.Metal, false)
	end
end

local function addGoer(parent: Instance, kind: string, beach: BeachShape.Beach, d: number, s: number, s0: number, s1: number)
	local bot = makeBot(parent, nil, at(beach, d, s))
	local g: Goer = { bot = bot, kind = kind, beach = beach, d = d, s = s, s0 = s0, s1 = s1, dir = if rng:NextNumber() < 0.5 then -1 else 1, wait = rng:NextNumber(0, 6), greeted = {} }
	if kind == "sunbather" then
		-- on a towel, lying on their back, head towards the land
		local p = at(beach, d, s)
		towel(parent, p, beach.out, botCount)
		bot.lie = true
		PersonLook.lie(bot.person, p, -beach.out)
	elseif kind == "sitter" then
		-- in a beach chair looking at the sea
		local p = at(beach, d, s)
		beachChair(parent, p, beach.out, botCount)
		place(bot, p + Vector3.new(0, 0.9, 0) - beach.out * 0.2, beach.out, "sit")
	elseif kind == "builder" then
		local p = at(beach, d, s + 3)
		local sand = Color3.fromRGB(214, 190, 146)
		part(parent, "Sandcastle", Vector3.new(4, 2, 4), CFrame.new(p + Vector3.new(0, 1, 0)), sand, Enum.Material.Sand, true)
		for _, o in { Vector3.new(-1.6, 0, -1.6), Vector3.new(1.6, 0, -1.6), Vector3.new(-1.6, 0, 1.6), Vector3.new(1.6, 0, 1.6) } do
			local t = part(parent, "SandTower", Vector3.new(2.2, 1.4, 1.4), CFrame.new(p + o + Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.rad(90)), sand, Enum.Material.Sand, false)
			t.Shape = Enum.PartType.Cylinder
		end
		local keep = part(parent, "SandKeep", Vector3.new(2.8, 1.8, 1.8), CFrame.new(p + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90)), sand, Enum.Material.Sand, false)
		keep.Shape = Enum.PartType.Cylinder
		part(parent, "SandFlag", Vector3.new(0.1, 0.8, 1), CFrame.new(p + Vector3.new(0, 5, 0.5)), Color3.fromRGB(200, 70, 64), Enum.Material.Fabric, false)
		part(parent, "Bucket", Vector3.new(1, 1.2, 1), CFrame.new(p + Vector3.new(2.8, 0.6, -2)), Color3.fromRGB(70, 140, 190), smooth, false)
		place(bot, at(beach, d, s), beach.side, "kneel")
	else
		place(bot, at(beach, d, s), beach.side * g.dir)
	end
	table.insert(goers, g)
	return g
end

-- two friends throwing a flying disc to each other
type Toss = { a: Bot, b: Bot, disc: BasePart, from: Vector3, to: Vector3, t0: number, dur: number, toB: boolean }
local tosses: { Toss } = {}
local function addToss(parent: Instance, beach: BeachShape.Beach, d: number, s: number, gap: number)
	local ga = addGoer(parent, "tosser", beach, d, s, 0, 0)
	local gb = addGoer(parent, "tosser", beach, d, s + gap, 0, 0)
	place(ga.bot, at(beach, d, s), beach.side)
	place(gb.bot, at(beach, d, s + gap), -beach.side)
	local disc = part(parent, "FlyingDisc", Vector3.new(0.25, 1.6, 1.6), CFrame.new(ga.bot.pos + Vector3.new(0, 3, 0)), Color3.fromRGB(240, 120, 70), smooth, false)
	disc.Shape = Enum.PartType.Cylinder
	table.insert(tosses, { a = ga.bot, b = gb.bot, disc = disc, from = ga.bot.pos, to = gb.bot.pos, t0 = os.clock(), dur = 1.8, toB = true })
end

do
	-- Miami: a busy beach (owner: "make more ... human like, beach wear and all")
	for _, sp in { { 16, -21 }, { 34, 13 }, { 18, 91 }, { 68, 75 }, { 60, 110 }, { 80, -40 }, { 84, 20 } } do
		addGoer(miami, "sunbather", MB, sp[1], sp[2], 0, 0)
	end
	for _, sp in { { 26, -2 }, { 30, 66 }, { 64, -60 }, { 76, 100 } } do
		addGoer(miami, "sitter", MB, sp[1], sp[2], 0, 0)
	end
	addGoer(miami, "walker", MB, MB.wet - 8, -60, -110, 110)
	addGoer(miami, "walker", MB, MB.wet - 12, 40, -110, 110)
	addGoer(miami, "walker", MB, MB.wet - 9, 90, -110, 110)
	addGoer(miami, "walker", MB, MB.wet - 14, -10, -110, 110)
	addGoer(miami, "jogger", MB, MB.wet - 4, -100, -115, 115)
	addGoer(miami, "jogger", MB, MB.wet - 6, 80, -115, 115)
	addGoer(miami, "wader", MB, MB.wet + 10, -20, -60, 20)
	addGoer(miami, "wader", MB, MB.wet + 16, 60, 30, 100)
	addGoer(miami, "wader", MB, MB.wet + 8, 0, -30, 30)
	addGoer(miami, "wader", MB, MB.wet + 20, -80, -100, -50)
	addGoer(miami, "builder", MB, 70, 30, 0, 0)
	addGoer(miami, "builder", MB, MB.wet - 24, -70, 0, 0)
	addToss(miami, MB, 100, -20, 16)
	addToss(miami, MB, 150, 50, 18)
	-- California
	for _, sp in { { 40, 13 }, { 50, 29 }, { 40, 45 }, { 70, 64 } } do
		addGoer(cali, "sunbather", CB, sp[1], sp[2], 0, 0)
	end
	for _, sp in { { 32, 26 }, { 60, 50 }, { 76, 8 } } do
		addGoer(cali, "sitter", CB, sp[1], sp[2], 0, 0)
	end
	addGoer(cali, "walker", CB, CB.wet - 8, 10, -20, 70)
	addGoer(cali, "walker", CB, CB.wet - 11, 50, -20, 70)
	addGoer(cali, "walker", CB, CB.wet - 14, 30, -20, 70)
	addGoer(cali, "jogger", CB, CB.wet - 5, -20, -25, 72)
	addGoer(cali, "wader", CB, CB.wet + 12, 30, 0, 60)
	addGoer(cali, "wader", CB, CB.wet + 8, 60, 40, 72)
	addGoer(cali, "wader", CB, CB.wet + 16, 5, -10, 30)
	addGoer(cali, "builder", CB, 30, -12, 0, 0)
	addToss(cali, CB, 110, 20, 16)
	-- fishers at the pier rail
	for _, d in { 96, 132 } do
		local g = addGoer(cali, "fisher", CB, d, PIER_S + PIER_W / 2 - 1.5, 0, 0)
		local p = CB.edge + CB.out * d + CB.side * (PIER_S + PIER_W / 2 - 1.5)
		place(g.bot, Vector3.new(p.X, DECK_Y, p.Z), CB.side, "fish")
		local rodBase = Vector3.new(p.X, DECK_Y + 4, p.Z) + CB.side * 1
		local tip = rodBase + CB.side * 5 + Vector3.new(0, 2, 0)
		part(cali, "FishingRod", Vector3.new(0.15, 0.15, (tip - rodBase).Magnitude), CFrame.lookAt((rodBase + tip) / 2, tip), Color3.fromRGB(60, 50, 40), Enum.Material.Wood, false)
		local line = Vector3.new(tip.X, (tip.Y + BeachShape.SEA) / 2, tip.Z)
		part(cali, "FishingLine", Vector3.new(0.05, tip.Y - BeachShape.SEA, 0.05), CFrame.new(line), Color3.fromRGB(230, 230, 230), smooth, false)
	end
	-- people strolling the pier
	for k, d in { 20, 90 } do
		local g = addGoer(cali, "pierwalk", CB, d, PIER_S + (if k == 1 then -3 else 3), 4, PIER_END - 4)
		g.dir = if k == 1 then 1 else -1
	end
end

local FISH = { "a mackerel", "a halibut", "a perch", "a sand bass" }
local function goerPos(g: Goer): Vector3
	if g.kind == "pierwalk" then
		local p = CB.edge + CB.out * g.d + CB.side * g.s
		return Vector3.new(p.X, DECK_Y, p.Z)
	end
	return at(g.beach, g.d, g.s)
end
local function stepGoers(dt: number, now: number, roots: { [Player]: BasePart })
	for _, g in goers do
		local bot = g.bot
		-- greet a kid who comes close (once a minute each), facing them, with a beach fact
		if g.kind ~= "sunbather" and g.kind ~= "tosser" then
			for plr, r in roots do
				if flat(r.Position, bot.pos) < 9 and now - (g.greeted[plr] or -999) > 60 then
					g.greeted[plr] = now
					say(bot, "Hi " .. plr.DisplayName .. "! " .. nextFact(), 7)
					g.wait = math.max(g.wait, 4)
					if g.kind ~= "sitter" and g.kind ~= "builder" and g.kind ~= "fisher" then
						act(bot, "wave", 1.5)
						place(bot, bot.pos, r.Position - bot.pos)
					end
				end
			end
		end
		sayTick(bot, nil)
		if g.kind == "walker" or g.kind == "wader" or g.kind == "jogger" or g.kind == "pierwalk" then
			if g.wait > 0 then
				g.wait -= dt
				if bot.hold and now < bot.holdUntil then
					place(bot, bot.pos, nil)
				end
			else
				local speed = if g.kind == "jogger" then 9 elseif g.kind == "wader" then 1.6 else 4
				if g.kind == "pierwalk" then
					g.d += g.dir * speed * dt
					if g.d > g.s1 or g.d < g.s0 then
						g.dir = -g.dir
						g.d = math.clamp(g.d, g.s0, g.s1)
						g.wait = rng:NextNumber(3, 7) -- look over the rail
						place(bot, goerPos(g), CB.side * (if g.s < PIER_S then -1 else 1))
					else
						place(bot, goerPos(g), CB.out * g.dir)
					end
				else
					g.s += g.dir * speed * dt
					if g.s > g.s1 or g.s < g.s0 then
						g.dir = -g.dir
						g.s = math.clamp(g.s, g.s0, g.s1)
						g.wait = if g.kind == "jogger" then 0.5 else rng:NextNumber(2, 5) -- stop and look at the sea
						place(bot, bot.pos, g.beach.out)
					else
						-- walkers drift with the edge of the waves
						local wob = if g.kind == "walker" then math.sin(now * 0.3 + g.s * 0.05) * 3 else 0
						local p = at(g.beach, g.d + wob, g.s)
						place(bot, p, g.beach.side * g.dir)
					end
				end
				if g.kind ~= "jogger" and rng:NextNumber() < dt / 25 then
					g.wait = rng:NextNumber(3, 6)
					place(bot, bot.pos, if g.kind == "pierwalk" then CB.side else g.beach.out)
				end
			end
		elseif g.kind == "builder" then
			-- patting the sand: kneel, sometimes reach out
			place(bot, bot.pos, g.beach.side, "kneel")
		elseif g.kind == "fisher" then
			if rng:NextNumber() < dt / 40 then
				say(bot, "I caught " .. FISH[rng:NextInteger(1, #FISH)] .. "! Back you go, little fish.", 5)
			end
		end
	end
	-- flying discs
	for _, t in tosses do
		local k = (now - t.t0) / t.dur
		if k >= 1 then
			local catcher = if t.toB then t.b else t.a
			act(catcher, "reach", 0.5)
			place(catcher, catcher.pos, (if t.toB then t.a else t.b).pos - catcher.pos)
			t.toB = not t.toB
			t.from, t.to = t.to, t.from
			t.t0 = now + rng:NextNumber(0.6, 1.4)
			t.dur = rng:NextNumber(1.4, 2.2)
			k = 0
		elseif k >= 0 then
			local thrower = if t.toB then t.a else t.b
			if k < 0.2 then
				act(thrower, "reach", 0.3)
				place(thrower, thrower.pos, nil)
			end
		end
		k = math.clamp(k, 0, 1)
		local p = t.from:Lerp(t.to, k) + Vector3.new(0, 3.2 + math.sin(k * math.pi) * 3, 0)
		t.disc.CFrame = CFrame.new(p) * CFrame.Angles(0, now * 12, math.rad(90))
	end
end

-- ---------- main loop ----------
local acc, slowAcc = 0, 0
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	-- Ferris wheel every frame (smooth for riders)
	wheel.angle = (wheel.angle + dt * math.pi * 2 / WHEEL_TURN) % (math.pi * 2)
	local cfs = table.create(#wheel.parts)
	for i, o in wheel.offsets do
		cfs[i] = wheelCF(o, wheel.angle)
	end
	workspace:BulkMoveTo(wheel.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	for plr, r in wheelRiders do
		if now >= r.until_ or not plr.Parent then
			getOffWheel(plr)
		end
	end
	-- games at 30 Hz, beachgoers at 10 Hz
	acc += dt
	if acc >= 1 / 30 then
		local step = math.min(acc, 0.1)
		acc = 0
		for _, c in courts do
			if c.game == "soccer" then
				stepSoccer(c, step, now)
			else
				stepVolley(c, step, now)
			end
			c.ballPart.CFrame = CFrame.new(c.ball.pos)
		end
	end
	slowAcc += dt
	if slowAcc >= 0.1 then
		local step = slowAcc
		slowAcc = 0
		local roots = {}
		for _, plr in Players:GetPlayers() do
			local _, r = rootOf(plr)
			if r then
				roots[plr] = r
			end
		end
		stepGoers(step, now, roots)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	for _, c in courts do
		c.thanks[plr] = nil
	end
	for _, g in goers do
		g.greeted[plr] = nil
	end
end)
