-- LaserBattle.server.luau (build 82)
-- Laser tag against bots, like a real shooter game (owner: Tomas wants a real laser tag with bots).
-- Kid-safe: sci-fi laser blasters and robot bots. A tag just powers a bot down for a moment and
-- slows you down for a moment; nobody is hurt, no blood. Learning: your accuracy as a percentage.
-- Step on the orange pad inside the Laser Tag gate. 90 second rounds, one player at a time.
-- Aim and click (or tap) to fire. The bots fire back, but they miss a lot.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local arena = workspace:WaitForChild("LaserTagArena", 30)
if not arena then
	warn("LaserBattle: no arena")
	return
end
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local fireEv = Instance.new("RemoteEvent")
fireEv.Name = "LaserFire"
fireEv.Parent = remotes

local GROUND = 2
local C = Vector3.new(70, GROUND, 140) -- arena centre (same as LaserTag.server.luau)
local HALF_Z = 18
local ROUND = 90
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

-- ---------- Start pad ----------
local padLabel: TextLabel? = nil
local padPos = C + Vector3.new(-9, 0.45, -HALF_Z + 7)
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

-- ---------- Bots ----------
type Bot = { model: Model, root: Part, visor: Part, parts: { Part }, at: Vector3, goal: Vector3, out: number, nextShot: number }
local bots: { Bot } = {}
local SPAWNS = { Vector3.new(-15, 0, 13), Vector3.new(0, 0, 15), Vector3.new(15, 0, 13), Vector3.new(-6, 0, 8) }

local function randomGoal(): Vector3
	return C + Vector3.new(math.random(-18, 18), 0, math.random(0, 15))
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
		setBotLook(b, false)
		b.model.Parent = arena
	end
	plr:SetAttribute("OnJob", true)
	plr:SetAttribute("Coach", "⚡ LASER BATTLE! Aim at the red bots and click or tap to fire. Hide behind the glowing blocks. 90 seconds!")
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
			local away = root ~= nil and (math.abs(root.Position.X - C.X) > 24 or math.abs(root.Position.Z - C.Z) > 20)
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
				for _, b in bots do
					if b.out > 0 then
						b.out -= dt
						if b.out <= 0 then
							b.at = C + SPAWNS[math.random(1, #SPAWNS)] -- respawn at the back
							setBotLook(b, false)
							b.nextShot = now + 1.5
						end
					else
						local step = b.goal - b.at
						step = Vector3.new(step.X, 0, step.Z)
						if step.Magnitude < 1 then
							b.goal = randomGoal()
						else
							b.at += step.Unit * math.min(step.Magnitude, 6 * dt)
						end
					end
					local target = (root :: BasePart).Position
					local face = Vector3.new(target.X, b.at.Y, target.Z)
					if (face - b.at).Magnitude < 0.1 then
						face = b.at + Vector3.new(0, 0, -1)
					end
					b.model:PivotTo(CFrame.lookAt(b.at + Vector3.new(0, 2.2, 0), face + Vector3.new(0, 2.2, 0)))
					if b.out <= 0 and now >= b.nextShot then
						b.nextShot = now + 1.4 + math.random() * 1.4
						local from = b.at + Vector3.new(0, 3, 0)
						local aim = target + Vector3.new(0, 1, 0)
						if (aim - from).Magnitude < 50 then
							rayParams.FilterDescendantsInstances = { b.model :: Instance }
							local los = workspace:Raycast(from, aim - from, rayParams)
							local clear = los == nil or (g.plr.Character ~= nil and los.Instance:IsDescendantOf(g.plr.Character :: Instance))
							if clear then
								local lucky = math.random() < 0.35 -- bots miss a lot
								if lucky and now >= g.slowUntil then
									beam(from, aim, RED)
									g.tagged += 1
									g.slowUntil = now + 1.5
									g.plr:SetAttribute("Coach", "⚡ ZAP! A bot tagged you. Slowed for a moment. Take cover!")
								else
									beam(from, aim + Vector3.new(math.random(-3, 3), math.random(1, 3), math.random(-3, 3)), RED)
								end
							end
						end
					end
				end
			end
		else
			for _, plr in Players:GetPlayers() do
				local _, root = humanoidOf(plr)
				if root and (again[plr] or 0) < now and not arena:GetAttribute("QuizOn") and not plr:GetAttribute("OnJob") then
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
