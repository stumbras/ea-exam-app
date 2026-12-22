-- LaserBattle.server.luau (build 82)
-- Laser tag against bots, like a real shooter game (owner: Tomas wants a real laser tag with bots).
-- Kid-safe: sci-fi laser blasters and robot bots. A tag just powers a bot down for a moment and
-- slows you down for a moment; nobody is hurt, no blood. Learning: your accuracy as a percentage.
-- Step on the orange pad inside the Laser Tag gate. 90 second rounds, one player at a time.
-- Aim and click (or tap) to fire. The bots fire back, but they miss a lot.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BotBrain = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BotBrain"))

-- Build 90: the battle moved to a big arena of its own in Florida (owner: the arena looked crowded).
-- The old Laser Tag arena behind the Bank keeps the quiz game and gets a pad that sends you here.
local oldArena = workspace:WaitForChild("LaserTagArena", 30)
local arena = Instance.new("Folder")
arena.Name = "LaserBattleArena"
arena.Parent = workspace
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local fireEv = Instance.new("RemoteEvent")
fireEv.Name = "LaserFire"
fireEv.Parent = remotes

local GROUND = 2
local C = Vector3.new(120, GROUND, -597) -- big arena centre, Florida east block (free grass)
local HALF_X, HALF_Z = 50, 35
local ROUND = 120
local ORANGE = Color3.fromRGB(249, 115, 22)
local RED = Color3.fromRGB(239, 68, 68)
local CYAN = Color3.fromRGB(34, 211, 238)
local DARK = Color3.fromRGB(15, 23, 42)
local GREY = Color3.fromRGB(100, 116, 139)
local smooth = Enum.Material.SmoothPlastic

local function block(parent: Instance?, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, solid: boolean): Part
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

-- ---------- The big arena ----------
do
	local FLOOR = Color3.fromRGB(30, 27, 75)
	local WALL = Color3.fromRGB(51, 65, 85)
	block(arena, "ArenaFloor", Vector3.new(HALF_X * 2, 0.4, HALF_Z * 2), CFrame.new(C + Vector3.new(0, 0.2, 0)), FLOOR, Enum.Material.Rubber, true)
	-- walls with a gap (the gate) in the middle of the north wall
	local function wall(at: Vector3, size: Vector3)
		block(arena, "ArenaWall", size, CFrame.new(C + at + Vector3.new(0, size.Y / 2, 0)), WALL, Enum.Material.Concrete, true)
		block(arena, "WallGlow", Vector3.new(size.X + 0.1, 0.4, size.Z + 0.1), CFrame.new(C + at + Vector3.new(0, size.Y + 0.2, 0)), ORANGE, Enum.Material.Neon, false)
	end
	wall(Vector3.new(0, 0, -HALF_Z), Vector3.new(HALF_X * 2, 6, 1))
	wall(Vector3.new(-HALF_X, 0, 0), Vector3.new(1, 6, HALF_Z * 2))
	wall(Vector3.new(HALF_X, 0, 0), Vector3.new(1, 6, HALF_Z * 2))
	wall(Vector3.new(-(HALF_X + 7) / 2, 0, HALF_Z), Vector3.new(HALF_X - 7, 6, 1))
	wall(Vector3.new((HALF_X + 7) / 2, 0, HALF_Z), Vector3.new(HALF_X - 7, 6, 1))
	-- cover blocks: { x, z, width, depth, height }
	local COVER = {
		{ -30, 10, 8, 2, 4 }, { 30, 10, 8, 2, 4 }, { 0, 14, 10, 2, 3 },
		{ -18, -2, 2, 8, 5 }, { 18, -2, 2, 8, 5 }, { -38, -6, 6, 6, 4 }, { 38, -6, 6, 6, 4 },
		{ -8, -16, 6, 2, 4 }, { 8, -16, 6, 2, 4 }, { -26, -20, 2, 6, 5 }, { 26, -20, 2, 6, 5 },
	}
	for i, c in COVER do
		local glow = Color3.fromHSV((i % 5) / 5, 0.7, 1)
		block(arena, "Cover", Vector3.new(c[3], c[5], c[4]), CFrame.new(C + Vector3.new(c[1], c[5] / 2, c[2])), Color3.fromRGB(71, 85, 105), Enum.Material.Metal, true)
		block(arena, "CoverGlow", Vector3.new(c[3] + 0.1, 0.3, c[4] + 0.1), CFrame.new(C + Vector3.new(c[1], c[5] + 0.15, c[2])), glow, Enum.Material.Neon, false)
	end
	-- two raised platforms with ramps, for high ground
	for _, side in { -1, 1 } do
		local at = C + Vector3.new(side * 34, 0, 22)
		block(arena, "Platform", Vector3.new(14, 5, 10), CFrame.new(at + Vector3.new(0, 2.5, 0)), Color3.fromRGB(100, 116, 139), Enum.Material.DiamondPlate, true)
		block(arena, "PlatformRail", Vector3.new(14, 1.2, 0.4), CFrame.new(at + Vector3.new(0, 5.6, -4.8)), CYAN, Enum.Material.Neon, true)
		local ramp = Instance.new("WedgePart")
		ramp.Name = "PlatformRamp"
		ramp.Anchored = true
		ramp.Size = Vector3.new(6, 5, 10)
		-- tall end (+Z) against the platform's inner side
		ramp.CFrame = CFrame.new(at + Vector3.new(-side * 12, 2.5, 0)) * CFrame.Angles(0, math.rad(side * 90), 0)
		ramp.Color = Color3.fromRGB(100, 116, 139)
		ramp.Material = Enum.Material.DiamondPlate
		ramp.Parent = arena
	end
	-- centre tower
	block(arena, "CentreTower", Vector3.new(6, 9, 6), CFrame.new(C + Vector3.new(0, 4.5, 0)), Color3.fromRGB(30, 41, 59), Enum.Material.Metal, true)
	block(arena, "TowerGlow", Vector3.new(6.2, 0.6, 6.2), CFrame.new(C + Vector3.new(0, 9.3, 0)), Color3.fromRGB(236, 72, 153), Enum.Material.Neon, false)
	-- lights on poles so night games are easy to see
	for _, l in { { -45, -30 }, { 45, -30 }, { -45, 30 }, { 45, 30 }, { 0, -30 }, { -16, 32 }, { 16, 32 } } do
		block(arena, "LightPole", Vector3.new(0.6, 14, 0.6), CFrame.new(C + Vector3.new(l[1], 7, l[2])), WALL, Enum.Material.Metal, true)
		local lamp = block(arena, "Lamp", Vector3.new(2, 1, 2), CFrame.new(C + Vector3.new(l[1], 14.5, l[2])), Color3.fromRGB(254, 249, 195), Enum.Material.Neon, false)
		local light = Instance.new("PointLight")
		light.Range = 40
		light.Brightness = 2
		light.Parent = lamp
	end
	-- big sign over the gate
	local sign = block(arena, "ArenaSign", Vector3.new(20, 4, 0.6), CFrame.new(C + Vector3.new(0, 10, HALF_Z + 0.5)), Color3.fromRGB(15, 23, 42), smooth, true)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local g = Instance.new("SurfaceGui")
		g.Face = face
		g.CanvasSize = Vector2.new(600, 120)
		g.Parent = sign
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.TextColor3 = ORANGE
		t.Text = "⚡ LASER ARENA"
		t.Parent = g
	end
	for _, x in { -8, 8 } do
		block(arena, "GatePost", Vector3.new(1, 12, 1), CFrame.new(C + Vector3.new(x + (x > 0 and -0.5 or 0.5), 6, HALF_Z + 0.5)), WALL, Enum.Material.Metal, true)
	end
end

-- ---------- Start pad ----------
local padLabel: TextLabel? = nil
local padPos = C + Vector3.new(0, 0.45, HALF_Z - 6) -- just inside the gate
local pad = block(arena, "BattlePad", Vector3.new(6, 0.3, 6), CFrame.new(padPos), ORANGE, Enum.Material.Neon, false)
do
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(240, 60)
	gui.StudsOffset = Vector3.new(0, 4, 0)
	gui.MaxDistance = 90
	gui.Parent = pad
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = ORANGE
	label.TextStrokeTransparency = 0
	label.Text = "⚡ BATTLE vs BOTS"
	label.Parent = gui
	padLabel = label
end

-- Old arena behind the Bank: an orange pad with a prompt that takes you to the big arena.
if oldArena then
	local OLD = Vector3.new(70, GROUND, 140)
	local go = block(oldArena, "BigArenaPad", Vector3.new(6, 0.3, 6), CFrame.new(OLD + Vector3.new(-9, 0.45, -11)), ORANGE, Enum.Material.Neon, false)
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(240, 56)
	g.StudsOffset = Vector3.new(0, 4, 0)
	g.MaxDistance = 60
	g.Parent = go
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = ORANGE
	t.TextStrokeTransparency = 0
	t.Text = "⚡ BATTLE vs BOTS: big arena →"
	t.Parent = g
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Go to the Laser Arena"
	prompt.ObjectText = "Battle vs bots"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = go
	prompt.Triggered:Connect(function(plr)
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and not plr:GetAttribute("OnJob") then
			root.CFrame = CFrame.new(C + Vector3.new(0, 4, HALF_Z + 8))
			plr:SetAttribute("Coach", "⚡ Welcome to the big Laser Arena in Florida! Walk through the gate onto the orange pad to start.")
		end
	end)
end

-- ---------- Bots ----------
-- build 106: smarter bots (BotBrain): roles, cover, steering round blocks, reaction time, a visor
-- "wind-up" flash before each shot, and difficulty that eases off when you are losing.
type Bot = {
	model: Model, root: Part, visor: Part, parts: { Part }, at: Vector3, goal: Vector3, out: number, nextShot: number,
	role: string, seen: number, windup: number, rethink: number, peek: boolean,
}
local ROLES = { "holder", "flanker", "chaser", "holder", "flanker", "roam" }
local YELLOW = Color3.fromRGB(250, 204, 21)
local bots: { Bot } = {}
-- bots start in the south half, away from the gate
local SPAWNS = {
	Vector3.new(-30, 0, -28), Vector3.new(-12, 0, -30), Vector3.new(12, 0, -30),
	Vector3.new(30, 0, -28), Vector3.new(-44, 0, -16), Vector3.new(44, 0, -16),
}

local function randomGoal(): Vector3
	return C + Vector3.new(math.random(-44, 44), 0, math.random(-30, 6))
end

local function makeBot(i: number): Bot
	local model = Instance.new("Model")
	model.Name = "LaserBot"
	local at = C + SPAWNS[i]
	local root = block(model, "Body", Vector3.new(2.6, 3, 1.6), CFrame.new(at + Vector3.new(0, 2.2, 0)), RED, Enum.Material.Neon, true)
	local light = Instance.new("PointLight") -- build 89: bots could not be seen at dusk (play test)
	light.Color = RED
	light.Range = 12
	light.Brightness = 2
	light.Parent = root
	local head = block(model, "Head", Vector3.new(2, 1.6, 1.6), CFrame.new(at + Vector3.new(0, 4.6, 0)), Color3.fromRGB(226, 232, 240), smooth, true)
	local visor = block(model, "Visor", Vector3.new(1.6, 0.5, 0.2), CFrame.new(at + Vector3.new(0, 4.7, -0.85)), CYAN, Enum.Material.Neon, false)
	local antenna = block(model, "Antenna", Vector3.new(0.2, 1.2, 0.2), CFrame.new(at + Vector3.new(0, 6, 0)), DARK, smooth, false)
	local tip = block(model, "Tip", Vector3.new(0.5, 0.5, 0.5), CFrame.new(at + Vector3.new(0, 6.7, 0)), RED, Enum.Material.Neon, false)
	tip.Shape = Enum.PartType.Ball
	local legL = block(model, "LegL", Vector3.new(0.8, 1.4, 0.8), CFrame.new(at + Vector3.new(-0.7, 0.7, 0)), DARK, smooth, true)
	local legR = block(model, "LegR", Vector3.new(0.8, 1.4, 0.8), CFrame.new(at + Vector3.new(0.7, 0.7, 0)), DARK, smooth, true)
	local blaster = block(model, "Blaster", Vector3.new(0.5, 0.5, 2), CFrame.new(at + Vector3.new(1.6, 2.6, -0.8)), DARK, smooth, false)
	model.PrimaryPart = root
	local gui = Instance.new("BillboardGui")
	gui.Name = "Tag"
	gui.Size = UDim2.fromOffset(120, 34)
	gui.StudsOffset = Vector3.new(0, 4.5, 0)
	gui.AlwaysOnTop = true
	gui.Parent = root
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = RED
	label.TextStrokeTransparency = 0
	label.Text = "BOT " .. i
	label.Parent = gui
	return {
		model = model, root = root, visor = visor, at = at, goal = randomGoal(), out = 0, nextShot = 0,
		role = ROLES[(i - 1) % #ROLES + 1], seen = 0, windup = 0, rethink = 0, peek = false,
		parts = { root, head, visor, antenna, tip, legL, legR, blaster },
	}
end
for i = 1, #SPAWNS do
	table.insert(bots, makeBot(i))
end

local function botOf(part: Instance): Bot?
	for _, b in bots do
		if part:IsDescendantOf(b.model) then
			return b
		end
	end
	return nil
end

local function beam(from: Vector3, to: Vector3, color: Color3)
	local length = (to - from).Magnitude
	if length < 0.5 then
		return
	end
	local p = block(arena, "LaserBeam", Vector3.new(0.25, 0.25, length), CFrame.lookAt((from + to) / 2, to), color, Enum.Material.Neon, false)
	p.CanQuery = false
	p.CanTouch = false
	task.delay(0.15, function()
		p:Destroy()
	end)
end

local function setBotLook(b: Bot, tagged: boolean)
	b.root.Color = if tagged then GREY else RED
	b.root.Material = if tagged then smooth else Enum.Material.Neon
	b.visor.Color = if tagged then DARK else CYAN
	local gui = b.root:FindFirstChild("Tag")
	local label = gui and gui:FindFirstChildWhichIsA("TextLabel")
	if label then
		label.Text = if tagged then "TAGGED!" else "BOT"
	end
end

-- ---------- The round ----------
type Game = { plr: Player, tool: Tool, ends: number, hits: number, shots: number, tagged: number, lastFire: number, slowUntil: number }
local game_: Game? = nil
local again: { [Player]: number } = {}
local mustLeavePad: { [Player]: boolean } = {} -- build 89: a game restarted at once (play test)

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

local function makeBlaster(): Tool
	local tool = Instance.new("Tool")
	tool.Name = "Laser Blaster"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ToolTip = "Click or tap to fire"
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.6, 0.8, 2.4)
	handle.Color = CYAN
	handle.Material = Enum.Material.Neon
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool
	return tool
end

local function humanoidOf(plr: Player): (Humanoid?, BasePart?)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and root:IsA("BasePart") then
		return hum, root
	end
	return nil, nil
end

local function startGame(plr: Player)
	local hum = humanoidOf(plr)
	if not hum then
		return
	end
	local tool = makeBlaster()
	tool.Parent = plr:FindFirstChildOfClass("Backpack") or plr
	pcall(function()
		hum:EquipTool(tool)
	end)
	local now = os.clock()
	game_ = { plr = plr, tool = tool, ends = now + ROUND, hits = 0, shots = 0, tagged = 0, lastFire = 0, slowUntil = 0 }
	arena:SetAttribute("Battle", true)
	mustLeavePad[plr] = true
	if padLabel then
		padLabel.Visible = false
	end
	for i, b in bots do
		b.at = C + SPAWNS[i]
		b.out = 0
		b.nextShot = now + 3 + i
		b.seen, b.windup, b.rethink, b.peek = 0, 0, 0, false
		setBotLook(b, false)
		b.model.Parent = arena
	end
	plr:SetAttribute("OnJob", true)
	plr:SetAttribute("InLaser", true) -- build 110: the pet waits outside (Mac test)
	plr:SetAttribute("Coach", "⚡ LASER BATTLE! Aim at the red bots and click or tap to fire. Hide behind the blocks, climb the platforms. 2 minutes!")
end

local function endGame()
	local g = game_
	if not g then
		return
	end
	game_ = nil
	arena:SetAttribute("Battle", false)
	if padLabel then
		padLabel.Visible = true
	end
	for _, b in bots do
		b.model.Parent = nil
	end
	if g.tool then
		g.tool:Destroy()
	end
	local plr = g.plr
	local hum = humanoidOf(plr)
	if hum then
		hum.WalkSpeed = 16
	end
	again[plr] = os.clock() + 12
	if plr.Parent then
		local pct = if g.shots > 0 then math.floor(g.hits / g.shots * 100) else 0
		local won = math.min(6, g.hits // 2)
		tickets(plr).Value += won
		plr:SetAttribute("OnJob", false)
		plr:SetAttribute("InLaser", nil)
		plr:SetAttribute("GoText", nil)
		plr:SetAttribute("FlashText", "⚡ BATTLE OVER: " .. g.hits .. " bots tagged, " .. pct .. "% of shots hit. +" .. won .. " tickets")
		plr:SetAttribute("Coach", "⚡ BATTLE OVER! You tagged " .. g.hits .. " bots, they tagged you " .. g.tagged .. " times. You hit " .. g.hits .. " of " .. g.shots .. " shots: " .. g.hits .. " / " .. g.shots .. " = " .. pct .. " percent. +" .. won .. " tickets.")
	end
end

for _, b in bots do
	b.model.Parent = nil -- bots only come out for a battle
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

fireEv.OnServerEvent:Connect(function(plr, target)
	local g = game_
	if not g or g.plr ~= plr or typeof(target) ~= "Vector3" then
		return
	end
	local now = os.clock()
	if now - g.lastFire < 0.25 then
		return
	end
	g.lastFire = now
	local hum, root = humanoidOf(plr)
	if not (hum and root) then
		return
	end
	local char = plr.Character
	local head = char and char:FindFirstChild("Head")
	local from = if head and head:IsA("BasePart") then head.Position else root.Position + Vector3.new(0, 1.5, 0)
	local dir = target - from
	if dir.Magnitude < 0.1 then
		return
	end
	dir = dir.Unit * 150
	rayParams.FilterDescendantsInstances = { char :: Instance }
	local hit = workspace:Raycast(from, dir, rayParams)
	local to = if hit then hit.Position else from + dir
	local handle = g.tool and g.tool:FindFirstChild("Handle")
	beam(if handle and handle:IsA("BasePart") then handle.Position else from, to, CYAN)
	g.shots += 1
	local bot = hit and botOf(hit.Instance)
	if not bot then
		-- build 89: aiming at a bot's name label or its edge still counts (play test: 0 of 8 hit).
		-- A bot counts when the shot passes within 3.5 studs of it and nothing solid is in between.
		local best = math.huge
		local unit = dir.Unit
		for _, b in bots do
			if b.out <= 0 then
				local centre = b.at + Vector3.new(0, 3, 0)
				local along = (centre - from):Dot(unit)
				local miss = ((from + unit * along) - centre).Magnitude
				local blocked = hit ~= nil and (hit.Position - from).Magnitude < along - 3
				if along > 0 and along < 150 and miss < 3.5 and not blocked and miss < best then
					best = miss
					bot = b
				end
			end
		end
	end
	if bot and bot.out <= 0 then
		g.hits += 1
		bot.out = 3
		setBotLook(bot, true)
	end
end)

-- Obstacles the bots know about (2D boxes, relative to the arena centre)
local BOXES: { BotBrain.Box } = {}
for _, d in arena:GetChildren() do
	if d:IsA("BasePart") and (d.Name == "Cover" or d.Name == "CentreTower" or d.Name == "Platform") then
		table.insert(BOXES, { x = d.CFrame.Position.X - C.X, z = d.CFrame.Position.Z - C.Z, hx = d.Size.X / 2, hz = d.Size.Z / 2 })
	end
end
local BOUNDS = { -(HALF_X - 4), HALF_X - 4, -(HALF_Z - 4), HALF_Z - 12 }
local rng = Random.new()
local function rnd(): number
	return rng:NextNumber()
end

-- Bots move, aim and fire back; the pad starts a game.
task.spawn(function()
	local last = os.clock()
	while true do
		task.wait(0.1)
		local now = os.clock()
		local dt = now - last
		last = now
		local g = game_
		if g then
			local hum, root = humanoidOf(g.plr)
			local away = root ~= nil and (math.abs(root.Position.X - C.X) > HALF_X + 3 or math.abs(root.Position.Z - C.Z) > HALF_Z + 3)
			if not g.plr.Parent or not hum or now >= g.ends or away then
				endGame()
			else
				-- the hotbar is hidden, so keep the blaster in hand
				local char = g.plr.Character
				if char and g.tool.Parent ~= char then
					pcall(function()
						(hum :: Humanoid):EquipTool(g.tool)
					end)
				end
				hum.WalkSpeed = if now < g.slowUntil then 6 else 16
				g.plr:SetAttribute("GoText", "⚡ Tag the red bots!  Tagged: " .. g.hits .. "  ·  " .. math.ceil(g.ends - now) .. " s")
				local target = (root :: BasePart).Position
				local px, pz = target.X - C.X, target.Z - C.Z
				local playerSpeed = Vector3.new((root :: BasePart).AssemblyLinearVelocity.X, 0, (root :: BasePart).AssemblyLinearVelocity.Z).Magnitude
				local diff = BotBrain.difficulty(g.hits, g.tagged)
				local taken: { { number } } = {}
				for _, b in bots do
					if b.out > 0 then
						b.out -= dt
						b.seen, b.windup = 0, 0
						if b.out <= 0 then
							b.at = C + SPAWNS[rng:NextInteger(1, #SPAWNS)] -- respawn at the back
							setBotLook(b, false)
							b.nextShot = now + 1.5
							b.rethink = 0
						end
					else
						local bx, bz = b.at.X - C.X, b.at.Z - C.Z
						local gx, gz = b.goal.X - C.X, b.goal.Z - C.Z
						local arrived = (gx - bx) ^ 2 + (gz - bz) ^ 2 < 1
						if now >= b.rethink or (arrived and b.role ~= "holder") then
							gx, gz = BotBrain.pickGoal(b.role, bx, bz, px, pz, BOXES, taken, BOUNDS, rnd)
							if b.role == "holder" then
								-- holders peek out from the side of their cover every other time they think
								b.peek = not b.peek
								if b.peek then
									local dx, dz = px - gx, pz - gz
									local len = math.max(0.001, math.sqrt(dx * dx + dz * dz))
									gx, gz = gx - dz / len * 3.5, gz + dx / len * 3.5
								end
							end
							b.goal = C + Vector3.new(gx, 0, gz)
							b.rethink = now + 2.2 + rnd() * 1.8
						end
						table.insert(taken, { gx, gz })
						if b.windup == 0 then -- stand still while winding up a shot
							local nx, nz = BotBrain.steer(bx, bz, gx, gz, BOXES, 1.6)
							local dx, dz = nx - bx, nz - bz
							local len = math.sqrt(dx * dx + dz * dz)
							local speed = (if b.role == "holder" then 6 else 7.5) * (0.8 + 0.2 * diff)
							if len > 0.05 then
								local stepLen = math.min(len, speed * dt)
								b.at += Vector3.new(dx / len * stepLen, 0, dz / len * stepLen)
							end
						end
					end
					local face = Vector3.new(target.X, b.at.Y, target.Z)
					if (face - b.at).Magnitude < 0.1 then
						face = b.at + Vector3.new(0, 0, -1)
					end
					b.model:PivotTo(CFrame.lookAt(b.at + Vector3.new(0, 2.2, 0), face + Vector3.new(0, 2.2, 0)))
					if b.out <= 0 then
						local from = b.at + Vector3.new(0, 3, 0)
						local aim = target + Vector3.new(0, 1, 0)
						local dist = (aim - from).Magnitude
						local clear = false
						if dist < 55 then
							rayParams.FilterDescendantsInstances = { b.model :: Instance }
							local los = workspace:Raycast(from, aim - from, rayParams)
							clear = los == nil or (g.plr.Character ~= nil and los.Instance:IsDescendantOf(g.plr.Character :: Instance))
						end
						-- reaction time: a bot has to see you for half a second before it can start a shot
						b.seen = if clear then b.seen + dt else 0
						if b.windup == 0 and clear and b.seen >= 0.5 and now >= b.nextShot then
							b.windup = now + 0.45 -- the visor flashes yellow: a warning you can dodge
							b.visor.Color = YELLOW
						elseif b.windup > 0 and now >= b.windup then
							b.windup = 0
							b.visor.Color = CYAN
							b.nextShot = now + (1.5 + rnd() * 1.3) / diff
							if clear then
								local chance = BotBrain.hitChance(dist, playerSpeed, diff)
								if rnd() < chance and now >= g.slowUntil then
									beam(from, aim, RED)
									g.tagged += 1
									g.slowUntil = now + 1.5
									g.plr:SetAttribute("Coach", "⚡ ZAP! A bot tagged you. Tip: when a visor flashes YELLOW, that bot is about to fire: move!")
								else
									beam(from, aim + Vector3.new(rng:NextInteger(-3, 3), rng:NextInteger(1, 3), rng:NextInteger(-3, 3)), RED)
								end
							end
						end
					end
				end
			end
		else
			for _, plr in Players:GetPlayers() do
				local _, root = humanoidOf(plr)
				if root and (again[plr] or 0) < now and not plr:GetAttribute("OnJob") then
					local d = root.Position - padPos
					local onPad = math.abs(d.X) < 3.5 and math.abs(d.Z) < 3.5
					if not onPad then
						mustLeavePad[plr] = nil
					elseif not mustLeavePad[plr] then
						startGame(plr)
						break
					end
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	again[plr] = nil
	mustLeavePad[plr] = nil
	if game_ and game_.plr == plr then
		endGame()
	end
end)
