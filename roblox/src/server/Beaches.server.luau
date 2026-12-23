-- Beaches.server.luau (build 101)
-- Real sloping sand beaches you can walk down into the sea (owner: "add beach in California and Miami").
--   MIAMI BEACH (Florida east coast): pastel lifeguard tower with a Beach Safety quiz, umbrellas, towels,
--   a volleyball net, Art Deco hotels at the top, sea turtle nest facts.
--   CALIFORNIA BEACH (California south coast): surfboard rack, lifeguard tower, and a Tide Pool hunt:
--   find 5 sea creatures among the rocks.
-- The land is grass at y 0 and the sea surface is at y -30 (HubBuilder). Each beach is a sand slope
-- built from thin terrain columns, so smooth terrain draws one even slope from the grass to the water.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Collect = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Collect"))

workspace:WaitForChild("GeniusAcademy", 60)
task.wait(3) -- after WorldRegions has filled the region land

local terrain = workspace.Terrain
local smooth = Enum.Material.SmoothPlastic
local TOP, SEA = 0, -30
local folder = Instance.new("Folder")
folder.Name = "Beaches"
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

-- build 110: the beach shape lives in shared/BeachShape (flat berm, long gentle slope, shallow shelf),
-- so BeachLife.server (games, beachgoers, pier) puts things on exactly the same sand.
local BeachShape = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BeachShape"))
local SHOW = BeachShape.SHOW
type Beach = BeachShape.Beach
local function makeBeach(b: Beach): Beach
	local step = 2
	for d = -6, b.depth, step do
		local top = BeachShape.fillTop(b, d + step / 2)
		local bottom = SEA - 16
		local c = b.edge + b.out * (d + step / 2)
		local size = if math.abs(b.out.X) > 0 then Vector3.new(step, top - bottom, b.width) else Vector3.new(b.width, top - bottom, step)
		terrain:FillBlock(CFrame.new(c.X, (top + bottom) / 2, c.Z), size, Enum.Material.Sand)
	end
	-- a thin strip of wet, darker sand at the water's edge
	local w = b.edge + b.out * (b.wet - 6)
	local wsize = if math.abs(b.out.X) > 0 then Vector3.new(14, 4, b.width) else Vector3.new(b.width, 4, 14)
	pcall(function()
		terrain:FillBlock(CFrame.new(w.X, BeachShape.fillTop(b, b.wet - 6) - 2, w.Z), wsize, Enum.Material.Mud)
	end)
	return b
end
-- the ground (as you see it) d studs out to sea, s studs along the shore
local function on(b: Beach, d: number, s: number): Vector3
	return BeachShape.ground(b, d, s)
end
-- a part standing on the slope: bottom at the sand
local function stand(parent: Instance, name: string, b: Beach, d: number, s: number, size: Vector3, lift: number, color: Color3, material: Enum.Material, solid: boolean): Part
	local at = on(b, d, s)
	return part(parent, name, size, CFrame.new(at + Vector3.new(0, lift + size.Y / 2, 0)), color, material, solid)
end
-- a flat thing lying on the slope (towel), tilted to match the sand, long side down the slope
local function lie(parent: Instance, name: string, b: Beach, d: number, s: number, size: Vector3, color: Color3, material: Enum.Material): Part
	local a, z = on(b, d - size.Z / 2, s), on(b, d + size.Z / 2, s)
	local mid = (a + z) / 2 + Vector3.new(0, size.Y / 2 + 0.05, 0)
	local cf = CFrame.lookAt(mid, mid + (z - a))
	return part(parent, name, size, cf, color, material, false)
end

local function umbrella(parent: Instance, b: Beach, d: number, s: number, color: Color3)
	stand(parent, "UmbrellaPole", b, d, s, Vector3.new(0.4, 8, 0.4), -1, Color3.new(1, 1, 1), smooth, true)
	local top = on(b, d, s) + Vector3.new(0, 7, 0)
	local canopy = part(parent, "Umbrella", Vector3.new(1, 9, 9), CFrame.new(top) * CFrame.Angles(0, 0, math.rad(90)), color, Enum.Material.Fabric, false)
	canopy.Shape = Enum.PartType.Cylinder
	part(parent, "UmbrellaTip", Vector3.new(0.8, 0.8, 0.8), CFrame.new(top + Vector3.new(0, 0.8, 0)), Color3.new(1, 1, 1), smooth, false)
	lie(parent, "Towel", b, d + 4, s + 1, Vector3.new(3, 0.2, 6), color:Lerp(Color3.new(1, 1, 1), 0.4), Enum.Material.Fabric)
end

local function lifeguardTower(parent: Instance, b: Beach, d: number, s: number, color: Color3, label: string): BasePart
	for _, o in { { -2, -2 }, { 2, -2 }, { -2, 2 }, { 2, 2 } } do
		stand(parent, "TowerLeg", b, d + o[1], s + o[2], Vector3.new(0.6, 8, 0.6), -1, Color3.fromRGB(226, 232, 240), Enum.Material.Wood, true)
	end
	local base = on(b, d, s)
	local hut = part(parent, "TowerHut", Vector3.new(7, 5, 7), CFrame.new(base + Vector3.new(0, 9.5, 0)), color, smooth, true)
	part(parent, "TowerRoof", Vector3.new(8, 1, 8), CFrame.new(base + Vector3.new(0, 12.5, 0)), Color3.new(1, 1, 1), smooth, true)
	part(parent, "TowerFlag", Vector3.new(0.2, 2, 3), CFrame.new(base + Vector3.new(0, 15, 1.5)), Color3.fromRGB(234, 179, 8), smooth, false)
	part(parent, "TowerFlagPole", Vector3.new(0.3, 4, 0.3), CFrame.new(base + Vector3.new(0, 14.5, 0)), Color3.new(1, 1, 1), smooth, false)
	billboard(hut, label, Color3.new(1, 1, 1), 7, 200)
	return hut
end

-- build 104: one Random per server for answer shuffles
local rng = Random.new()
local function shuffle(list: { string })
	for i = #list, 2, -1 do
		local j = rng:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
end

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent
local answerEv = remotes:WaitForChild("ActivityAnswer") :: RemoteEvent

-- ======================================================================
-- MIAMI BEACH: east coast of Florida (Florida grass ends at x 210)
-- ======================================================================
local miami = Instance.new("Folder")
miami.Name = "MiamiBeach"
miami.Parent = folder
local MB = makeBeach(BeachShape.MIAMI)
do
	-- Art Deco hotels on the grass above the beach (pastel colours)
	local PASTEL = { Color3.fromRGB(251, 207, 232), Color3.fromRGB(167, 243, 208), Color3.fromRGB(253, 230, 138), Color3.fromRGB(186, 230, 253) }
	for i = 0, 3 do
		local z = -625 + i * 42
		local h = 18 + (i % 2) * 8
		local c = PASTEL[i + 1]
		part(miami, "DecoHotel", Vector3.new(14, h, 26), CFrame.new(Vector3.new(196, TOP + SHOW + h / 2, z)), c, smooth, true)
		part(miami, "DecoStripe", Vector3.new(14.4, 1.2, 26.4), CFrame.new(Vector3.new(196, TOP + SHOW + h - 3, z)), Color3.new(1, 1, 1), smooth, false)
		part(miami, "DecoTower", Vector3.new(4, 6, 4), CFrame.new(Vector3.new(196, TOP + SHOW + h + 3, z)), c:Lerp(Color3.new(1, 1, 1), 0.3), smooth, true)
		part(miami, "DecoNeon", Vector3.new(0.4, 1.4, 12), CFrame.new(Vector3.new(203.3, TOP + SHOW + h - 6, z)), Color3.fromRGB(236, 72, 153), Enum.Material.Neon, false)
	end
	local sign = part(miami, "MiamiSign", Vector3.new(1, 1, 1), CFrame.new(Vector3.new(214, TOP + 6, -555)), Color3.new(1, 1, 1), smooth, false)
	sign.Transparency = 1
	billboard(sign, "🌴 MIAMI BEACH 🌴", Color3.fromRGB(244, 114, 182), 4, 400)
	sign:FindFirstChildOfClass("BillboardGui").Size = UDim2.fromOffset(320, 64)

	-- build 110: umbrellas in two groups, around the soccer (s -95..-35) and volleyball (s 19..51) courts
	local UMBRELLA = { Color3.fromRGB(244, 114, 182), Color3.fromRGB(56, 189, 248), Color3.fromRGB(250, 204, 21), Color3.fromRGB(52, 211, 153), Color3.fromRGB(251, 146, 60), Color3.fromRGB(167, 139, 250) }
	local spots = { { 12, -26 }, { 26, -20 }, { 14, -6 }, { 30, 8 }, { 12, 62 }, { 26, 72 }, { 14, 86 }, { 30, 98 }, { 60, -10 }, { 64, 70 } }
	for i, sp in spots do
		umbrella(miami, MB, sp[1], sp[2], UMBRELLA[(i - 1) % #UMBRELLA + 1])
	end
	-- sea turtle nest with a fact
	local nest = stand(miami, "TurtleNest", MB, 34, 112, Vector3.new(5, 0.6, 5), -0.3, Color3.fromRGB(194, 154, 96), Enum.Material.Sand, false)
	for k = 0, 4 do
		local egg = part(miami, "TurtleEgg", Vector3.new(0.8, 0.8, 0.8), nest.CFrame * CFrame.new(-1.4 + k * 0.7, 0.5, (k % 2) * 0.6 - 0.3), Color3.fromRGB(250, 250, 249), smooth, false)
		egg.Shape = Enum.PartType.Ball
	end
	billboard(nest, "🐢 Sea turtle nest", Color3.fromRGB(190, 242, 100), 3, 60)
	prompt(nest, "Read", "Sea turtles", 0, function(plr)
		plr:SetAttribute("Coach", "🐢 Sea turtles crawl onto Florida beaches at night to lay about 100 eggs. The babies hatch about 2 months later and head for the brightest light, the moon on the sea. That's why beach lights stay off in nesting season!")
	end)

	-- Lifeguard tower with the Beach Safety quiz
	local hut = lifeguardTower(miami, MB, 40, 0, Color3.fromRGB(244, 114, 182), "🛟 LIFEGUARD: Beach Safety quiz")
	-- build 110: Miami Beach is famous for its colourful lifeguard towers, one every few blocks
	lifeguardTower(miami, MB, 120, -70, Color3.fromRGB(122, 196, 190), "🛟 LIFEGUARD")
	lifeguardTower(miami, MB, 120, 80, Color3.fromRGB(236, 190, 90), "🛟 LIFEGUARD")
	local QUIZ = {
		{ q = "A rip current is pulling you away from the beach. What should you do?", a = "Swim sideways, along the beach", wrong = { "Swim straight back to shore", "Dive under the water", "Stand still and wait" }, fact = "Swim along the beach until you are out of the current, then swim in. Or float and wave for a lifeguard." },
		{ q = "What does a RED flag on a lifeguard tower mean?", a = "Danger: big waves or strong currents", wrong = { "Free ice cream today", "Best day for swimming", "The beach is for surfers only" }, fact = "Red means high danger. Double red flags mean the water is closed. Yellow means be careful, green means calm." },
		{ q = "How often should you put on more sunscreen at the beach?", a = "About every 2 hours", wrong = { "Once a week", "Only in the morning", "Never, if it's cloudy" }, fact = "Every 2 hours, and again after swimming. The sun's UV rays even get through clouds!" },
		{ q = "Where is the safest place to swim on a beach?", a = "Near a lifeguard", wrong = { "Far away from people", "Next to the pier posts", "Behind the big waves" }, fact = "Swim where a lifeguard can see you, and always with a buddy." },
	}
	local turn: { [Player]: number } = {}
	local asked: { [Player]: number } = {}
	prompt(hut, "Take the quiz", "Beach Safety", 0, function(plr)
		local k = ((turn[plr] or 0) % #QUIZ) + 1
		turn[plr] = k
		asked[plr] = k
		local item = QUIZ[k]
		local choices = { item.a, item.wrong[1], item.wrong[2], item.wrong[3] }
		shuffle(choices)
		openEv:FireClient(plr, { kind = "ask", title = "🛟 Beach Safety " .. k .. " of " .. #QUIZ, body = item.q, token = "beachq:" .. k, choices = choices })
	end)
	answerEv.OnServerEvent:Connect(function(plr, token, choice)
		if type(token) ~= "string" or string.sub(token, 1, 7) ~= "beachq:" then
			return
		end
		local k = asked[plr]
		if not k then
			return
		end
		asked[plr] = nil
		local item = QUIZ[k]
		if choice == item.a then
			tickets(plr).Value += 1
			plr:SetAttribute("Coach", "🛟 Right! +1 ticket. " .. item.fact)
		else
			plr:SetAttribute("Coach", "🛟 Safer answer: " .. item.a .. ". " .. item.fact)
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		turn[plr] = nil
		asked[plr] = nil
	end)
end

-- ======================================================================
-- CALIFORNIA BEACH: south coast of California (grass ends at z 430), west of the red bridge
-- ======================================================================
local cali = Instance.new("Folder")
cali.Name = "CaliforniaBeach"
cali.Parent = folder
local CB = makeBeach(BeachShape.CALIFORNIA)
do
	local sign = part(cali, "CaliSign", Vector3.new(1, 1, 1), CFrame.new(Vector3.new(-180, TOP + 8, 456)), Color3.new(1, 1, 1), smooth, false)
	sign.Transparency = 1
	billboard(sign, "🏄 CALIFORNIA BEACH 🏄", Color3.fromRGB(56, 189, 248), 4, 400)
	sign:FindFirstChildOfClass("BillboardGui").Size = UDim2.fromOffset(340, 64)
	-- surfboard rack
	local SURF = { Color3.fromRGB(251, 146, 60), Color3.fromRGB(56, 189, 248), Color3.fromRGB(250, 204, 21), Color3.fromRGB(244, 114, 182), Color3.fromRGB(74, 222, 128) }
	for i, c in SURF do
		local at = on(CB, 12, 44 + i * 4)
		part(cali, "Surfboard", Vector3.new(0.4, 8, 2), CFrame.new(at + Vector3.new(0, 3.5, 0)) * CFrame.Angles(math.rad(-10), 0, 0), c, smooth, true)
	end
	stand(cali, "SurfRack", CB, 13, 56, Vector3.new(24, 0.6, 1), 2.5, Color3.fromRGB(161, 98, 7), Enum.Material.Wood, false)
	for i = 0, 5 do
		umbrella(cali, CB, 36 + (i % 2) * 10, -24 + i * 16, Color3.fromHSV((0.55 + i * 0.11) % 1, 0.5, 1))
	end
	lifeguardTower(cali, CB, 60, -14, Color3.fromRGB(56, 189, 248), "🛟 LIFEGUARD")
	local fact = part(cali, "CaliFact", Vector3.new(6, 3.5, 0.4), CFrame.new(on(CB, 6, 68) + Vector3.new(0, 2, 0)), Color3.fromRGB(161, 98, 7), Enum.Material.Wood, false)
	billboard(fact, "🌊 Ocean facts", Color3.new(1, 1, 1), 3, 60)
	prompt(fact, "Read", "Pacific Ocean", 0, function(plr)
		plr:SetAttribute("Coach", "🌊 This is the Pacific, the biggest and deepest ocean on Earth. All the land on Earth would fit inside it! Waves are made by the wind blowing over the water.")
	end)

	-- Tide pools: 5 creatures among rocks low on the beach
	local CREATURES = {
		{ name = "Sea star", color = Color3.fromRGB(249, 115, 22), fact = "A sea star is not a fish! It has no bones and can grow back a lost arm." },
		{ name = "Crab", color = Color3.fromRGB(220, 38, 38), fact = "Crabs walk sideways and wear their skeleton on the outside, like armor." },
		{ name = "Sea anemone", color = Color3.fromRGB(74, 222, 128), fact = "A sea anemone looks like a flower, but it is an animal that catches food with sticky tentacles." },
		{ name = "Sea urchin", color = Color3.fromRGB(126, 34, 206), fact = "A sea urchin is a spiky ball that slowly walks on tiny tube feet." },
		{ name = "Hermit crab", color = Color3.fromRGB(234, 179, 8), fact = "A hermit crab lives in an empty sea shell and moves to a bigger shell as it grows." },
	}
	local pools = Collect.new(#CREATURES)
	local poolSign = stand(cali, "TidePoolSign", CB, 44, 40, Vector3.new(0.6, 6, 0.6), -1, Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true)
	billboard(poolSign, "🦀 TIDE POOLS: find 5 sea creatures", Color3.fromRGB(253, 224, 71), 4, 150)
	for i, cr in CREATURES do
		local d, s = 50 + (i % 2) * 8, 22 + i * 9
		for r = 0, 2 do
			stand(cali, "PoolRock", CB, d + (r - 1) * 2.4, s + (r % 2) * 2, Vector3.new(2.6, 1.6, 2.2), -0.8, Color3.fromRGB(120, 113, 108), Enum.Material.Slate, true)
		end
		local critter = stand(cali, "Critter", CB, d - 2.4, s - 2, Vector3.new(1.4, 0.6, 1.4), 0, cr.color, smooth, false)
		critter.Shape = Enum.PartType.Ball
		prompt(critter, "Look closer", "Tide pool", 0.6, function(plr)
			local r = pools:take(plr, i)
			if not r.new then
				plr:SetAttribute("Coach", "🦀 You already found the " .. string.lower(cr.name) .. ". " .. r.count .. " of " .. r.total .. " found.")
				return
			end
			tickets(plr).Value += 1
			if r.done then
				tickets(plr).Value += 2
				pools:reset(plr)
				plr:SetAttribute("Coach", "🏆 ALL 5 TIDE POOL CREATURES! +1 and +2 bonus tickets. Tide pools fill up when the tide goes out twice a day. The Moon's pull makes the tides!")
			else
				plr:SetAttribute("Coach", "🦀 " .. cr.name .. "! (" .. r.count .. " of " .. r.total .. ", +1 ticket) " .. cr.fact)
			end
		end)
	end
	Players.PlayerRemoving:Connect(function(plr)
		pools:reset(plr)
	end)
end

-- ======================================================================
-- LIFEGUARD RESCUE (build 104): a safety net for the whole sea. If a player has been swimming for a long
-- time (lost, or stuck at a shore they can't climb), first a hint, then the lifeguard brings them to the
-- nearest beach or the spawn.
-- ======================================================================
local SAFE: { Vector3 } = {
	on(MB, 2, 0) + Vector3.new(0, 3, 0),
	on(CB, 2, 0) + Vector3.new(0, 3, 0),
}
local spawnPad = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
if spawnPad and spawnPad:IsA("BasePart") then
	table.insert(SAFE, spawnPad.Position + Vector3.new(0, 4, 0))
end
local swimFor: { [Player]: number } = {}
task.spawn(function()
	while true do
		task.wait(1)
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if hum and root and root:IsA("BasePart") and hum:GetState() == Enum.HumanoidStateType.Swimming then
				local t = (swimFor[plr] or 0) + 1
				swimFor[plr] = t
				if t == 15 then
					plr:SetAttribute("Coach", "🛟 Swim to the sand and walk out! If you can't, wait 10 seconds and the lifeguard will bring you to the beach.")
				elseif t >= 25 then
					swimFor[plr] = nil
					local best, bestD = SAFE[1], math.huge
					for _, p in SAFE do
						local dd = (p - root.Position).Magnitude
						if dd < bestD then
							best, bestD = p, dd
						end
					end
					root.AssemblyLinearVelocity = Vector3.zero
					root.CFrame = CFrame.new(best)
					plr:SetAttribute("Coach", "🛟 The lifeguard pulled you out! Remember: always swim near a lifeguard, and with a buddy.")
				end
			else
				swimFor[plr] = nil
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(plr)
	swimFor[plr] = nil
end)
