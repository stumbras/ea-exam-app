-- NewYork.server.luau (build 85)
-- A New York style city in the north-west, between Colorado and California (owner: add New York,
-- skyscrapers; every city needs something to play and learn). No brand names.
--   * A grid of avenues and streets with skyscrapers on every block.
--   * Sky Tower: a glass elevator on the outside. Each right answer to a maths question lifts you
--     up the next floors; at the top is the observation deck. Tickets for right answers.
--   * Big Square: glowing boards that show facts about cities, numbers and maps.
--   * City Park with trees, a pond and a fact stone.
--   * SUBWAY: a station in every region (main town, New York, Florida, California, Colorado).
--     Pick a stop and ride; you learn how far you went.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

workspace:WaitForChild("GeniusAcademy", 60)
task.wait(1.5) -- after HubBuilder's water and WorldRegions' land
local Polish = require(script.Parent:WaitForChild("Polish"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent
local answerEv = remotes:WaitForChild("ActivityAnswer") :: RemoteEvent

local terrain = workspace.Terrain
local GROUND = 2
local smooth = Enum.Material.SmoothPlastic
local folder = Instance.new("Folder")
folder.Name = "NewYork"
folder.Parent = workspace
local roads = Instance.new("Folder")
roads.Name = "NYRoads"
roads.Parent = folder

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

local function billboard(adornee: BasePart, text: string, color: Color3, up: number, far: number): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(220, 48)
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

local function faceText(p: BasePart, face: Enum.NormalId, text: string, ink: Color3): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.CanvasSize = Vector2.new(600, 400)
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextWrapped = true
	label.TextColor3 = ink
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

local function rootOf(plr: Player): (Humanoid?, BasePart?)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and root:IsA("BasePart") then
		return hum, root
	end
	return nil, nil
end

-- ---------- Land and the street grid ----------
terrain:FillBlock(CFrame.new(-580, -22, 535), Vector3.new(410, 20, 520), Enum.Material.Sand)
terrain:FillBlock(CFrame.new(-580, -8, 535), Vector3.new(360, 16, 470), Enum.Material.Grass)
-- Avenues run north-south, streets east-west (like Manhattan)
local STREETS = { 400, 560, 700 }
Polish.path(v(-450, 220), v(-450, 740), roads, 11) -- continues Colorado's valley road
Polish.path(v(-620, 330), v(-620, 740), roads, 11)
for _, z in STREETS do
	Polish.path(v(-700, z), v(-400, z), roads, 11)
end
-- to California: a short bridge over the channel, then the coast road
Polish.path(v(-400, 560), v(-260, 560), roads, 11)
do
	local deck = part(folder, "ChannelBridge", Vector3.new(84, 1, 22), CFrame.new(-342, GROUND - 0.65, 560), Color3.fromRGB(148, 163, 184), Enum.Material.Concrete, true)
	for _, z in { -10.6, 10.6 } do
		part(folder, "BridgeRail", Vector3.new(84, 2.4, 0.6), deck.CFrame * CFrame.new(0, 1.7, z), Color3.fromRGB(59, 130, 246), Enum.Material.Metal, true)
	end
	for x = -380, -304, 19 do
		part(folder, "BridgePillar", Vector3.new(3, 36, 3), CFrame.new(x, -18.5, 560), Color3.fromRGB(100, 116, 139), Enum.Material.Concrete, true)
	end
end

-- Welcome sign
do
	local at = Vector3.new(-436, GROUND, 312)
	for _, x in { -6, 6 } do
		part(folder, "SignPost", Vector3.new(0.6, 9, 0.6), CFrame.new(at + Vector3.new(x, 4.5, 0)), Color3.fromRGB(71, 85, 105), Enum.Material.Metal, true)
	end
	local b = part(folder, "SignBoard", Vector3.new(16, 5, 0.6), CFrame.new(at + Vector3.new(0, 8.5, 0)), Color3.fromRGB(30, 41, 59), smooth, true)
	faceText(b, Enum.NormalId.Front, "WELCOME TO NEW YORK 🗽", Color3.fromRGB(250, 204, 21))
	faceText(b, Enum.NormalId.Back, "WELCOME TO NEW YORK 🗽", Color3.fromRGB(250, 204, 21))
end

-- ---------- Blocks: skyscrapers, the park and the Sky Tower block ----------
local XS = { -700, -620, -450, -400 }
local ZS = { 330, 400, 560, 700, 760 }
local PARK = { x0 = -620, x1 = -450, z0 = 560, z1 = 700 }
local TOWER_BLOCK = { x0 = -620, x1 = -450, z0 = 400, z1 = 560 }
local SQUARE = Vector3.new(-450, GROUND, 560) -- Big Square at the crossing of the main avenue and street

local seed = 11
local function rand(n: number): number
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed % n
end

local GLASS = {
	Color3.fromRGB(148, 163, 184), Color3.fromRGB(100, 116, 139), Color3.fromRGB(125, 211, 252),
	Color3.fromRGB(203, 213, 225), Color3.fromRGB(71, 85, 105), Color3.fromRGB(165, 180, 252),
}

local function skyscraper(x: number, z: number, w: number, d: number, h: number)
	local color = GLASS[rand(#GLASS) + 1]
	local m = Instance.new("Model")
	m.Name = "Skyscraper"
	part(m, "Tower", Vector3.new(w, h, d), CFrame.new(x, h / 2, z), color, Enum.Material.Glass, true).Reflectance = 0.15
	-- window bands: glowing at night thanks to Neon, light lines by day
	for y = 6, h - 4, 8 do
		local band = part(m, "Windows", Vector3.new(w + 0.2, 1.2, d + 0.2), CFrame.new(x, y, z), Color3.fromRGB(254, 249, 195), Enum.Material.Neon, false)
		band.Transparency = 0.55
	end
	part(m, "Roof", Vector3.new(w - 2, 2, d - 2), CFrame.new(x, h + 1, z), Color3.fromRGB(51, 65, 85), Enum.Material.Concrete, true)
	if rand(3) == 0 then
		part(m, "Antenna", Vector3.new(0.6, 14, 0.6), CFrame.new(x, h + 9, z), Color3.fromRGB(226, 232, 240), Enum.Material.Metal, false)
		local tip = part(m, "AntennaLight", Vector3.new(1, 1, 1), CFrame.new(x, h + 16.5, z), Color3.fromRGB(239, 68, 68), Enum.Material.Neon, false)
		tip.Shape = Enum.PartType.Ball
	end
	m.Parent = folder
end

for i = 1, #XS - 1 do
	for j = 1, #ZS - 1 do
		local x0, x1, z0, z1 = XS[i], XS[i + 1], ZS[j], ZS[j + 1]
		local isPark = x0 == PARK.x0 and z0 == PARK.z0
		local isTower = x0 == TOWER_BLOCK.x0 and z0 == TOWER_BLOCK.z0
		if not isPark then
			-- lots 24 wide, 10 studs clear of every road centre line (roads are 16 wide)
			local ax0, ax1, az0, az1 = x0 + 12, x1 - 12, z0 + 12, z1 - 12
			local x = ax0
			while x + 20 <= ax1 do
				local z = az0
				while z + 20 <= az1 do
					local w = 18 + rand(5)
					local h = 40 + rand(110)
					-- the Sky Tower block keeps an open plaza round the tower (centre of the block)
					local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
					if not isTower or math.max(math.abs(x + 11 - cx), math.abs(z + 11 - cz)) > 40 then
						skyscraper(x + 11, z + 11, w, w, h)
					end
					z += 28
				end
				x += 28
			end
		end
	end
end

-- City Park
do
	local cx, cz = (PARK.x0 + PARK.x1) / 2, (PARK.z0 + PARK.z1) / 2
	terrain:FillBlock(CFrame.new(cx, -1, cz + 20), Vector3.new(40, 2, 28), Enum.Material.Water)
	for k = 0, 13 do
		local tx = PARK.x0 + 18 + (k % 7) * 22
		local tz = PARK.z0 + 18 + (k // 7) * 100
		Polish.tree(Vector3.new(tx, 0, tz), folder, 1)
	end
	local stone = part(folder, "FactStone", Vector3.new(3, 4, 1.2), CFrame.new(cx - 30, 2, cz - 10), Color3.fromRGB(22, 101, 52), Enum.Material.Slate, true)
	billboard(stone, "💡 City Park", Color3.new(1, 1, 1), 4, 70)
	local sign = part(folder, "ParkSign", Vector3.new(14, 3, 0.6), CFrame.new(cx, 4, PARK.z0 + 10), Color3.fromRGB(22, 101, 52), smooth, true)
	faceText(sign, Enum.NormalId.Front, "CITY PARK", Color3.new(1, 1, 1))
	faceText(sign, Enum.NormalId.Back, "CITY PARK", Color3.new(1, 1, 1))
end

-- Big Square: glowing fact boards on poles round the crossing
local SQUARE_FACTS = {
	"About 8 million people live in New York City. That is more than in 38 of the 50 states!",
	"New York's streets are a grid. Avenues run north-south and streets run east-west.",
	"A skyscraper sways a little in the wind. That is on purpose: it bends instead of breaking.",
	"The first skyscrapers were built about 140 years ago, once steel frames and elevators were invented.",
	"Elevators are faster than stairs: a fast one climbs about 30 feet every second.",
	"New York was once called New Amsterdam, when Dutch settlers lived there about 400 years ago.",
	"A city block in Manhattan is about 264 feet long. 20 blocks is about 1 mile.",
	"The busiest subway system in the USA carries over 3 million riders on a normal day.",
}
local boardLabels: { TextLabel } = {}
for k, off in { Vector3.new(14, 0, 14), Vector3.new(-14, 0, 14), Vector3.new(14, 0, -14), Vector3.new(-14, 0, -14) } do
	local at = SQUARE + off
	part(folder, "BoardPole", Vector3.new(0.8, 14, 0.8), CFrame.new(at + Vector3.new(0, 5, 0)), Color3.fromRGB(51, 65, 85), Enum.Material.Metal, true)
	local board = part(folder, "FactBoard", Vector3.new(12, 7, 0.6), CFrame.lookAt(at + Vector3.new(0, 14, 0), SQUARE + Vector3.new(0, 14, 0)), Color3.fromHSV(k / 5, 0.7, 0.35), Enum.Material.Neon, false)
	table.insert(boardLabels, faceText(board, Enum.NormalId.Front, SQUARE_FACTS[k], Color3.new(1, 1, 1)))
	table.insert(boardLabels, faceText(board, Enum.NormalId.Back, SQUARE_FACTS[k + 4], Color3.new(1, 1, 1)))
end
task.spawn(function()
	local turn = 0
	while true do
		task.wait(8)
		turn += 1
		for i, label in boardLabels do
			label.Text = SQUARE_FACTS[(i + turn) % #SQUARE_FACTS + 1]
		end
	end
end)

-- ---------- Sky Tower with the quiz elevator ----------
local TOWER = Vector3.new((TOWER_BLOCK.x0 + TOWER_BLOCK.x1) / 2, 0, (TOWER_BLOCK.z0 + TOWER_BLOCK.z1) / 2)
local TOWER_H = 170
local FLOORS = 50
local STOPS = 5 -- five questions to reach the top
local LIFT_SIDE = TOWER + Vector3.new(0, 0, -16) -- elevator runs on the south face (the avenue side)
do
	part(folder, "SkyTower", Vector3.new(30, TOWER_H, 30), CFrame.new(TOWER + Vector3.new(0, TOWER_H / 2, 0)), Color3.fromRGB(30, 58, 138), Enum.Material.Glass, true).Reflectance = 0.2
	for y = 6, TOWER_H - 4, 7 do
		part(folder, "Windows", Vector3.new(30.2, 1, 30.2), CFrame.new(TOWER + Vector3.new(0, y, 0)), Color3.fromRGB(125, 211, 252), Enum.Material.Neon, false).Transparency = 0.5
	end
	local deck = part(folder, "ObservationDeck", Vector3.new(36, 1, 36), CFrame.new(TOWER + Vector3.new(0, TOWER_H + 0.5, 0)), Color3.fromRGB(226, 232, 240), Enum.Material.Concrete, true)
	for _, e in { { Vector3.new(36, 3, 0.4), Vector3.new(0, 2.5, 18) }, { Vector3.new(36, 3, 0.4), Vector3.new(0, 2.5, -18) }, { Vector3.new(0.4, 3, 36), Vector3.new(18, 2.5, 0) }, { Vector3.new(0.4, 3, 36), Vector3.new(-18, 2.5, 0) } } do
		part(folder, "DeckRail", e[1], deck.CFrame * CFrame.new(e[2]), Color3.fromRGB(148, 163, 184), Enum.Material.Glass, true).Transparency = 0.4
	end
	part(folder, "Spire", Vector3.new(2, 40, 2), CFrame.new(TOWER + Vector3.new(0, TOWER_H + 21, 6)), Color3.fromRGB(226, 232, 240), Enum.Material.Metal, true)
	local top = part(folder, "SpireLight", Vector3.new(2, 2, 2), CFrame.new(TOWER + Vector3.new(0, TOWER_H + 42, 6)), Color3.fromRGB(239, 68, 68), Enum.Material.Neon, false)
	top.Shape = Enum.PartType.Ball
	billboard(top, "SKY TOWER", Color3.fromRGB(250, 204, 21), 4, 800)
	-- elevator shaft rails
	for _, x in { -3.4, 3.4 } do
		part(folder, "LiftRail", Vector3.new(0.5, TOWER_H, 0.5), CFrame.new(LIFT_SIDE + Vector3.new(x, TOWER_H / 2, -0.4)), Color3.fromRGB(148, 163, 184), Enum.Material.Metal, true)
	end
end

local lift = part(folder, "GlassElevator", Vector3.new(6, 0.6, 6), CFrame.new(LIFT_SIDE + Vector3.new(0, GROUND - 0.3, -3.4)), Color3.fromRGB(226, 232, 240), Enum.Material.Metal, true)
for _, e in { { Vector3.new(6, 6, 0.3), Vector3.new(0, 3.3, -3) }, { Vector3.new(0.3, 6, 6), Vector3.new(3, 3.3, 0) }, { Vector3.new(0.3, 6, 6), Vector3.new(-3, 3.3, 0) }, { Vector3.new(6, 0.3, 6), Vector3.new(0, 6.4, 0) } } do
	local glass = part(folder, "ElevatorGlass", e[1], lift.CFrame * CFrame.new(e[2]), Color3.fromRGB(186, 230, 253), Enum.Material.Glass, false)
	glass.Transparency = 0.6
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = lift
	weld.Part1 = glass
	weld.Parent = lift
end
billboard(lift, "🛗 QUIZ ELEVATOR: answer to go up!", Color3.fromRGB(250, 204, 21), 8, 120)
local liftHome = lift.CFrame

type Ride = { plr: Player, weld: WeldConstraint, stop: number, right: number, answer: string, token: string, moving: boolean }
local ride: Ride? = nil
local asked = 0

local function question(stop: number): (string, string, { string })
	asked += 1
	local floor = stop * (FLOORS // STOPS)
	local kind = (asked + stop) % 4
	if kind == 0 then
		local each = 10 + (asked % 3) * 2
		local q = "Each floor is " .. each .. " feet tall. How high up is floor " .. floor .. "?"
		local a = floor * each
		return q, a .. " feet", { a .. " feet", (a + each) .. " feet", (a - each) .. " feet", (floor + each) .. " feet" }
	elseif kind == 1 then
		local q = "The tower has " .. FLOORS .. " floors. The next stop is floor " .. floor .. ". How many floors from there to the top?"
		local a = FLOORS - floor
		return q, tostring(a), { tostring(a), tostring(a + 10), tostring(floor), tostring(FLOORS + floor) }
	elseif kind == 2 then
		local speed = 20
		local dist = floor * 12
		local a = dist // speed
		local q = "The elevator climbs " .. speed .. " feet every second. How many seconds to climb " .. (a * speed) .. " feet?"
		return q, a .. " seconds", { a .. " seconds", (a * 2) .. " seconds", (a + 5) .. " seconds", (a * speed) .. " seconds" }
	end
	local people = 4 + stop
	local cars = 3
	local q = "The elevator fits " .. people .. " people. How many fit in " .. cars .. " elevators?"
	local a = people * cars
	return q, tostring(a), { tostring(a), tostring(a + people), tostring(people + cars), tostring(a - 1) }
end

local shuffleRng = Random.new() -- build 104: answer shuffles use their own Random
local function shuffled(list: { string }): { string }
	local out = table.clone(list)
	for i = #out, 2, -1 do
		-- build 98: not rand() (build 104: its own Random). rand() is the fixed-seed LCG for the building layout, and its
		-- low bits repeat (seed % n), so the right answer landed on the same button every time (Mac test).
		local j = shuffleRng:NextInteger(1, i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

local function ask(r: Ride)
	local q, a, choices = question(r.stop + 1)
	r.answer = a
	r.token = "nyq:" .. tostring(asked)
	openEv:FireClient(r.plr, {
		kind = "ask",
		title = "🛗 Going up to floor " .. ((r.stop + 1) * (FLOORS // STOPS)) .. " of " .. FLOORS,
		body = q,
		token = r.token,
		-- build 91: a way out, last in the list (Mac play test: a kid could be stuck in the lift)
		choices = (function()
			local c = shuffled(choices)
			table.insert(c, "🚪 Leave the elevator")
			return c
		end)(),
	})
end

local function endRide(r: Ride, toTop: boolean)
	-- build 91: move the player first, then reset the lift (Mac play test: the player snapped back
	-- to the street with the lift because the reset ran while they were still attached)
	r.weld:Destroy()
	local hum, root = rootOf(r.plr)
	task.wait(0.1)
	if root then
		root.Anchored = true
		root.CFrame = if toTop then CFrame.new(TOWER + Vector3.new(0, TOWER_H + 4, 6)) else CFrame.new(LIFT_SIDE + Vector3.new(0, 4, -10))
		task.wait(0.4)
		root.Anchored = false
	end
	if hum then
		hum.PlatformStand = false
	end
	lift.CFrame = liftHome
	r.plr:SetAttribute("OnJob", false)
	r.plr:SetAttribute("GoText", nil)
	ride = nil
end

local function startRide(plr: Player)
	local hum, root = rootOf(plr)
	if not (hum and root) or plr:GetAttribute("OnJob") then
		return
	end
	if hum.Sit then
		hum.Sit = false
		task.wait(0.2)
	end
	lift.CFrame = liftHome
	hum.PlatformStand = true
	root.CFrame = lift.CFrame * CFrame.new(0, 3.2, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = lift
	weld.Part1 = root
	weld.Parent = lift
	local r: Ride = { plr = plr, weld = weld, stop = 0, right = 0, answer = "", token = "", moving = false }
	ride = r
	plr:SetAttribute("OnJob", true)
	plr:SetAttribute("GoText", "🛗 Answer right to ride up the Sky Tower!")
	ask(r)
end

local function liftTo(stop: number)
	local from = lift.CFrame
	local to = liftHome + Vector3.new(0, (TOWER_H - 2) * stop / STOPS, 0)
	for i = 1, 20 do
		lift.CFrame = from:Lerp(to, i / 20)
		task.wait(0.05)
	end
end

answerEv.OnServerEvent:Connect(function(plr, token, choice)
	local r = ride
	if type(token) ~= "string" or string.sub(token, 1, 4) ~= "nyq:" or not r or r.plr ~= plr or token ~= r.token or r.moving then
		return
	end
	r.moving = true
	if choice == "🚪 Leave the elevator" then
		endRide(r, false)
		plr:SetAttribute("Coach", "🛗 You left the elevator. Come back any time!")
		return
	end
	if choice == r.answer then
		r.right += 1
		plr:SetAttribute("Coach", "✅ Right! " .. r.answer .. ". +1 ticket at the top. Going up!")
	else
		plr:SetAttribute("Coach", "Not quite: it was " .. r.answer .. ". Going up anyway, try the next one!")
	end
	r.stop += 1 -- build 91: wrong answers still go up, so nobody gets stuck
	liftTo(r.stop)
	r.moving = false
	if ride ~= r then
		return
	end
	if r.stop >= STOPS then
		tickets(plr).Value += r.right
		endRide(r, true)
		plr:SetAttribute("Coach", "🏙️ OBSERVATION DECK! You can see the whole map. +" .. r.right .. " tickets. Tap the elevator sign on the deck to go back down.")
	else
		task.wait(0.6)
		if ride == r then
			ask(r)
		end
	end
end)

do
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Ride the quiz elevator"
	prompt.ObjectText = "Sky Tower"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = lift
	prompt.Triggered:Connect(function(plr)
		if ride then
			plr:SetAttribute("Coach", "The elevator is busy. Wait for it to come back down!")
			return
		end
		task.spawn(startRide, plr)
	end)
	-- way down from the deck
	local down = part(folder, "DeckElevatorSign", Vector3.new(4, 4, 0.6), CFrame.new(TOWER + Vector3.new(0, TOWER_H + 3, -12)), Color3.fromRGB(250, 204, 21), smooth, true)
	faceText(down, Enum.NormalId.Front, "🛗 DOWN", Color3.fromRGB(30, 41, 59))
	faceText(down, Enum.NormalId.Back, "🛗 DOWN", Color3.fromRGB(30, 41, 59))
	local downPrompt = Instance.new("ProximityPrompt")
	downPrompt.ActionText = "Go down to the street"
	downPrompt.ObjectText = "Elevator"
	downPrompt.HoldDuration = 0
	downPrompt.MaxActivationDistance = 12
	downPrompt.RequiresLineOfSight = false
	downPrompt.Parent = down
	downPrompt.Triggered:Connect(function(plr)
		local _, root = rootOf(plr)
		if root then
			root.CFrame = CFrame.new(LIFT_SIDE + Vector3.new(0, 4, -10))
		end
	end)
end

Players.PlayerRemoving:Connect(function(plr)
	local r = ride
	if r and r.plr == plr then
		r.weld:Destroy()
		lift.CFrame = liftHome
		ride = nil
	end
end)

-- ---------- SUBWAY: fast travel between regions ----------
type Station = { id: string, name: string, at: Vector3 }
local STATIONS: { Station } = {
	{ id = "town", name = "Genius Town (plaza)", at = Vector3.new(-20, GROUND, -22) },
	{ id = "nyc", name = "New York", at = Vector3.new(-463, GROUND, 362) },
	{ id = "florida", name = "Florida", at = Vector3.new(22, GROUND, -470) },
	{ id = "california", name = "California", at = Vector3.new(-63, GROUND, 470) },
	{ id = "colorado", name = "Colorado", at = Vector3.new(-250, GROUND, 44) },
}
local lastRide: { [Player]: number } = {}

local function stationAt(id: string): Station?
	for _, s in STATIONS do
		if s.id == id then
			return s
		end
	end
	return nil
end

for _, s in STATIONS do
	local m = Instance.new("Model")
	m.Name = "SubwayStation"
	local base = part(m, "StationFloor", Vector3.new(10, 0.4, 8), CFrame.new(s.at + Vector3.new(0, 0.2, 0)), Color3.fromRGB(71, 85, 105), Enum.Material.Pavement, false)
	part(m, "StationRoof", Vector3.new(10, 0.5, 8), CFrame.new(s.at + Vector3.new(0, 8, 0)), Color3.fromRGB(22, 101, 52), smooth, true)
	for _, x in { -4.6, 4.6 } do
		for _, z in { -3.6, 3.6 } do
			part(m, "StationPost", Vector3.new(0.5, 8, 0.5), CFrame.new(s.at + Vector3.new(x, 4, z)), Color3.fromRGB(22, 101, 52), Enum.Material.Metal, true)
		end
	end
	local globe = part(m, "StationGlobe", Vector3.new(1.4, 1.4, 1.4), CFrame.new(s.at + Vector3.new(0, 9.4, 0)), Color3.fromRGB(74, 222, 128), Enum.Material.Neon, false)
	globe.Shape = Enum.PartType.Ball
	billboard(base, "🚇 SUBWAY: " .. s.name, Color3.fromRGB(74, 222, 128), 11, 160)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Ride the subway"
	prompt.ObjectText = s.name .. " station"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = base
	prompt.Triggered:Connect(function(plr)
		if plr:GetAttribute("OnJob") then
			plr:SetAttribute("Coach", "Finish your job first, then take the subway.")
			return
		end
		local items = {}
		for _, d in STATIONS do
			if d.id ~= s.id then
				local studs = math.floor((Vector3.new(d.at.X, 0, d.at.Z) - Vector3.new(s.at.X, 0, s.at.Z)).Magnitude)
				table.insert(items, { label = "🚇 " .. d.name .. "  (" .. studs .. " studs)", action = "go:sub:" .. s.id .. ":" .. d.id })
			end
		end
		openEv:FireClient(plr, {
			kind = "menu",
			title = "🚇 Subway from " .. s.name,
			body = "Pick your stop. Trains run under the sea and the mountains!",
			items = items,
		})
	end)
	m.Parent = folder
end

press.OnServerEvent:Connect(function(plr, action)
	if type(action) ~= "string" or string.sub(action, 1, 7) ~= "go:sub:" then
		return
	end
	local fromId, toId = string.match(action, "^go:sub:([%w]+):([%w]+)$")
	local from = fromId and stationAt(fromId)
	local to = toId and stationAt(toId)
	local hum, root = rootOf(plr)
	if not (from and to and hum and root) or plr:GetAttribute("OnJob") then
		return
	end
	local now = os.clock()
	if (lastRide[plr] or 0) > now then
		return
	end
	lastRide[plr] = now + 3
	-- must be standing at the station you ride from
	if (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(from.at.X, 0, from.at.Z)).Magnitude > 16 then
		return
	end
	if hum.Sit then
		hum.Sit = false
		task.wait(0.2)
	end
	local studs = math.floor((Vector3.new(to.at.X, 0, to.at.Z) - Vector3.new(from.at.X, 0, from.at.Z)).Magnitude)
	local secs = math.max(1, math.floor(studs / 46 + 0.5))
	plr:SetAttribute("Coach", "🚇 Doors closing... next stop " .. to.name .. "!")
	task.wait(1.5)
	local _, root2 = rootOf(plr)
	if root2 then
		root2.CFrame = CFrame.new(to.at + Vector3.new(0, 4, -7))
	end
	plr:SetAttribute("Coach", "🚇 " .. to.name .. "! You rode " .. studs .. " studs. A car at full speed (46 studs a second) needs about " .. studs .. " / 46 = " .. secs .. " seconds.")
end)

Players.PlayerRemoving:Connect(function(plr)
	lastRide[plr] = nil
end)
