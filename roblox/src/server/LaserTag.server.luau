-- LaserTag.server.luau (build 74; easier to see and tap in build 75)
-- A real laser tag arena (owner's list), north of Space Street behind the Bank. Kid-safe: you tag
-- floating target drones, never people. Learning built in: the board shows a sum and each of the
-- four drones carries a number. Tag the drone with the RIGHT answer. 60 second rounds.
-- Tap or click a drone to fire. Step on the green pad at the gate to start a round.

local Players = game:GetService("Players")

local arena = Instance.new("Folder")
arena.Name = "LaserTagArena"
arena.Parent = workspace

local GROUND = 2
local C = Vector3.new(70, GROUND, 140) -- arena centre
local HALF_X, HALF_Z = 22, 18
local smooth = Enum.Material.SmoothPlastic
local DARK = Color3.fromRGB(15, 23, 42)
local CYAN = Color3.fromRGB(34, 211, 238)
local PINK = Color3.fromRGB(244, 114, 182)
local GREEN = Color3.fromRGB(74, 222, 128)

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
	p.Parent = arena
	return p
end

local function sign(part, textValue, color, face)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.CanvasSize = Vector2.new(900, 220)
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = textValue
	label.Parent = gui
	return label
end

-- Floor, glowing walls with a gate on the south side, cover blocks
block("ArenaFloor", Vector3.new(HALF_X * 2, 0.4, HALF_Z * 2), C + Vector3.new(0, 0.1, 0), DARK, smooth, true)
block("WallNorth", Vector3.new(HALF_X * 2, 5, 0.8), C + Vector3.new(0, 2.5, HALF_Z), DARK, smooth, true)
block("WallWest", Vector3.new(0.8, 5, HALF_Z * 2), C + Vector3.new(-HALF_X, 2.5, 0), DARK, smooth, true)
block("WallEast", Vector3.new(0.8, 5, HALF_Z * 2), C + Vector3.new(HALF_X, 2.5, 0), DARK, smooth, true)
block("WallSouthL", Vector3.new(HALF_X - 5, 5, 0.8), C + Vector3.new(-(HALF_X + 5) / 2, 2.5, -HALF_Z), DARK, smooth, true)
block("WallSouthR", Vector3.new(HALF_X - 5, 5, 0.8), C + Vector3.new((HALF_X + 5) / 2, 2.5, -HALF_Z), DARK, smooth, true)
for _, edge in {
	{ Vector3.new(HALF_X * 2, 0.4, 0.9), Vector3.new(0, 5.2, HALF_Z) }, { Vector3.new(0.9, 0.4, HALF_Z * 2), Vector3.new(-HALF_X, 5.2, 0) },
	{ Vector3.new(0.9, 0.4, HALF_Z * 2), Vector3.new(HALF_X, 5.2, 0) },
} do
	block("WallGlow", edge[1], C + edge[2], CYAN, Enum.Material.Neon, false)
end
for i, spot in { { -12, -6 }, { 10, -8 }, { -4, 4 }, { 13, 6 }, { -14, 10 }, { 3, 12 } } do
	block("Cover", Vector3.new(5, 3.4, 1.6), C + Vector3.new(spot[1], 1.9, spot[2]), if i % 2 == 0 then PINK else CYAN, Enum.Material.Neon, true).Transparency = 0.25
end
local arch = block("Gate", Vector3.new(11, 1.6, 0.8), C + Vector3.new(0, 9, -HALF_Z), PINK, smooth, false) -- build 75: not neon, it blinded the camera at the gate
sign(arch, "LASER TAG", Color3.new(1, 1, 1), Enum.NormalId.Front)
for _, x in { -5.4, 5.4 } do
	block("GatePost", Vector3.new(0.8, 9, 0.8), C + Vector3.new(x, 4.5, -HALF_Z), PINK, smooth, false)
end

-- Question board on the north wall and the start pad inside the gate
local board = block("QuestionBoard", Vector3.new(22, 6, 0.6), C + Vector3.new(0, 9, HALF_Z), DARK, smooth, false)
local boardText = sign(board, "Step on the green pad to play", GREEN, Enum.NormalId.Front)
-- The sum again, floating high over the arena and always on top (build 75)
local skyText
do
	local holder = block("SumHolder", Vector3.new(1, 1, 1), C + Vector3.new(0, 17, 4), DARK, smooth, false)
	holder.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(420, 90)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 160
	gui.Parent = holder
	skyText = Instance.new("TextLabel")
	skyText.Size = UDim2.fromScale(1, 1)
	skyText.BackgroundTransparency = 0.25
	skyText.BackgroundColor3 = DARK
	skyText.Font = Enum.Font.FredokaOne
	skyText.TextScaled = true
	skyText.TextColor3 = GREEN
	skyText.Text = "LASER TAG"
	skyText.Parent = gui
end
local startPad = block("LaserStartPad", Vector3.new(6, 0.3, 6), C + Vector3.new(0, 0.45, -HALF_Z + 9), GREEN, Enum.Material.Neon, false)
do
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(220, 50)
	gui.StudsOffset = Vector3.new(0, 4, 0)
	gui.MaxDistance = 120
	gui.Parent = startPad
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = GREEN
	label.TextStrokeTransparency = 0
	label.Text = "LASER TAG: start here"
	label.Parent = gui
end

-- Four target drones
type Drone = { part: BasePart, label: TextLabel, value: number, home: Vector3 }
local drones: { Drone } = {}
for i, spot in { { -14, 2 }, { -5, 11 }, { 6, 4 }, { 15, 12 } } do
	local home = C + Vector3.new(spot[1], 7, spot[2])
	local p = block("Drone", Vector3.new(5.5, 5.5, 5.5), home, -- build 75: bigger and slower, 3.4 was too hard to tap
		 if i % 2 == 0 then PINK else CYAN, Enum.Material.Neon, false)
	p.Shape = Enum.PartType.Ball
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(5, 3.4) -- sized in studs so a tap on the number lands on the drone
	gui.AlwaysOnTop = true
	gui.MaxDistance = 140
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = "?"
	label.Parent = gui
	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 110
	click.Parent = p
	local drone: Drone = { part = p, label = label, value = 0, home = home }
	table.insert(drones, drone)
end

local function tickets(plr)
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
	return t
end

-- Round state: one shared round, every player in it has their own score
local roundEnds = 0
local answer = 0
local scores: { [Player]: number } = {}
local misses: { [Player]: number } = {}
local again: { [Player]: number } = {} -- build 76: a pause before the same player can start another round

local function ask()
	local a, b = math.random(2, 12), math.random(2, 12)
	local kind = math.random(1, 3)
	local text
	if kind == 1 then
		answer = a * b
		text = a .. " x " .. b
	elseif kind == 2 then
		answer = a + b * 3
		text = a .. " + " .. (b * 3)
	else
		answer = a * b
		text = answer + a .. " - " .. a
	end
	boardText.Text = text .. " = ?   Tag the right drone!"
	skyText.Text = text .. " = ?"
	for plr in scores do
		plr:SetAttribute("Coach", text .. " = ?  Tap the drone with the answer.") -- the sum on screen too: the board can hide behind a name tag
	end
	local right = math.random(1, #drones)
	local used = { [answer] = true }
	for i, drone in drones do
		if i == right then
			drone.value = answer
		else
			local wrong
			repeat
				wrong = math.max(1, answer + math.random(-9, 9))
			until not used[wrong]
			used[wrong] = true
			drone.value = wrong
		end
		drone.label.Text = tostring(drone.value)
	end
end

local function beam(from: Vector3, to: Vector3, color: Color3)
	local length = (to - from).Magnitude
	local p = block("LaserBeam", Vector3.new(0.3, 0.3, length), (from + to) / 2, color, Enum.Material.Neon, false)
	p.CFrame = CFrame.lookAt((from + to) / 2, to)
	task.delay(0.25, function()
		p:Destroy()
	end)
end

for _, drone in drones do
	local click = drone.part:FindFirstChildOfClass("ClickDetector")
	if click then
		click.MouseClick:Connect(function(plr)
			if os.clock() >= roundEnds or scores[plr] == nil then
				plr:SetAttribute("Coach", "Step on the green pad inside the gate to start a laser tag round.")
				return
			end
			local char = plr.Character
			local head = char and char:FindFirstChild("Head")
			local hit = drone.value == answer
			if head and head:IsA("BasePart") then
				beam(head.Position, drone.part.Position, if hit then GREEN else Color3.fromRGB(239, 68, 68))
			end
			if hit then
				scores[plr] += 1
				ask()
			else
				misses[plr] = (misses[plr] or 0) + 1
				plr:SetAttribute("Coach", "Not that one. Work it out, then tag the right number.")
			end
		end)
	end
end

local function finishRound()
	boardText.Text = "Step on the green pad to play"
	skyText.Text = "LASER TAG"
	for _, drone in drones do
		drone.label.Text = "?"
	end
	for plr, hits in scores do
		if plr.Parent then
			local missed = misses[plr] or 0
			local won = if hits >= 10 then 7 elseif hits >= 6 then 5 elseif hits >= 3 then 3 elseif hits >= 1 then 1 else 0
			tickets(plr).Value += won
			local shots = hits + missed
			local accuracy = if shots > 0 then math.floor(hits / shots * 100) else 0
			plr:SetAttribute("Coach", "LASER TAG over: " .. hits .. " right out of " .. shots .. " shots. " .. hits .. " / " .. shots .. " = " .. accuracy .. " percent accuracy. +" .. won .. " tickets.")
			plr:SetAttribute("OnJob", false)
			again[plr] = os.clock() + 10 -- time to read the result; standing on the pad restarted at once
		end
	end
	scores = {}
	misses = {}
end

Players.PlayerRemoving:Connect(function(plr)
	scores[plr] = nil
	misses[plr] = nil
	again[plr] = nil
end)

task.spawn(function()
	local t = 0
	local running = false
	while true do
		task.wait(0.2)
		t += 0.2
		local now = os.clock()
		-- drones bob up and down so they are moving targets
		for i, drone in drones do
			drone.part.Position = drone.home + Vector3.new(math.sin(t * 0.5 + i) * 1.5, math.sin(t * 0.9 + i * 2) * 0.8, 0)
		end
		if running and now >= roundEnds then
			running = false
			arena:SetAttribute("QuizOn", false) -- build 82: LaserBattle waits for the quiz round
			finishRound()
		end
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and scores[plr] == nil and (again[plr] or 0) < now and not arena:GetAttribute("Battle") then
				local d = root.Position - startPad.Position
				if math.abs(d.X) < 3.5 and math.abs(d.Z) < 3.5 then
					if not running then
						running = true
						arena:SetAttribute("QuizOn", true)
						roundEnds = now + 60
						ask()
					end
					scores[plr] = 0
					plr:SetAttribute("OnJob", true)
					plr:SetAttribute("Coach", "LASER TAG! " .. skyText.Text .. "  Tap the drone with the right answer. " .. math.ceil(roundEnds - now) .. " seconds.")
				end
			end
		end
	end
end)
