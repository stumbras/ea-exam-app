-- BattleArena.luau
-- What you see in a Brain Battle: fighters on podiums, robot rivals, shield bars,
-- brain beams and the scoreboard. Rules live in shared/BattleDuel; this file only shows them.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Zone = require(script.Parent.BrainBattleZone)

local BattleArena = {}

local fighters = {} -- name -> { seat = number, model = Model?, player = Player?, bar = Frame?, gui = BillboardGui? }

local function zoneFolder()
	local zones = workspace:FindFirstChild("ActivityZones")
	return zones and zones:FindFirstChild("BrainBattle")
end

local function shieldGui(adornee, name, color)
	local gui = Instance.new("BillboardGui")
	gui.Name = "BattleShield"
	gui.Size = UDim2.fromOffset(150, 46)
	gui.StudsOffset = Vector3.new(0, 3.6, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 90
	gui.Adornee = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0.55, 0)
	label.BackgroundTransparency = 1
	label.Text = name
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Parent = gui
	local back = Instance.new("Frame")
	back.Size = UDim2.new(1, 0, 0.3, 0)
	back.Position = UDim2.new(0, 0, 0.62, 0)
	back.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
	back.BorderSizePixel = 0
	back.Parent = gui
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.Size = UDim2.fromScale(1, 1)
	bar.BackgroundColor3 = color
	bar.BorderSizePixel = 0
	bar.Parent = back
	gui.Parent = adornee
	return gui, bar
end

local function robot(name, seat, color, parent)
	local at = Zone.SEATS[seat]
	local model = Instance.new("Model")
	model.Name = "Bot_" .. name
	local function piece(pname, size, offset, pcolor, material, shape)
		local p = Instance.new("Part")
		p.Name = pname
		p.Anchored = true
		p.CanCollide = false
		p.Size = size
		p.Position = at + offset
		p.Color = pcolor
		p.Material = material
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
	local steel = Color3.fromRGB(100, 116, 139)
	local body = piece("Body", Vector3.new(3, 3.2, 2), Vector3.new(0, 2.6, 0), color, Enum.Material.SmoothPlastic)
	piece("Chest", Vector3.new(1.6, 1, 2.3), Vector3.new(0, 2.9, 0), Color3.fromRGB(125, 211, 252), Enum.Material.Neon)
	local head = piece("Head", Vector3.new(2.4, 2.4, 2.4), Vector3.new(0, 5.4, 0), steel, Enum.Material.Metal, Enum.PartType.Ball)
	-- Eyes on both sides so the robot has a face from any camera
	for _, z in { -1.05, 1.05 } do
		piece("EyeL", Vector3.new(0.45, 0.45, 0.3), Vector3.new(-0.5, 5.6, z), Color3.fromRGB(34, 211, 238), Enum.Material.Neon)
		piece("EyeR", Vector3.new(0.45, 0.45, 0.3), Vector3.new(0.5, 5.6, z), Color3.fromRGB(34, 211, 238), Enum.Material.Neon)
	end
	piece("Antenna", Vector3.new(0.3, 1.4, 0.3), Vector3.new(0, 7.2, 0), steel, Enum.Material.Metal)
	piece("AntennaTip", Vector3.new(0.7, 0.7, 0.7), Vector3.new(0, 8.1, 0), Color3.fromRGB(250, 204, 21), Enum.Material.Neon, Enum.PartType.Ball)
	piece("LegL", Vector3.new(0.9, 1.2, 0.9), Vector3.new(-0.8, 0.6, 0), steel, Enum.Material.Metal)
	piece("LegR", Vector3.new(0.9, 1.2, 0.9), Vector3.new(0.8, 0.6, 0), steel, Enum.Material.Metal)
	piece("ArmL", Vector3.new(0.8, 2.4, 0.8), Vector3.new(-2, 2.8, 0), steel, Enum.Material.Metal)
	piece("ArmR", Vector3.new(0.8, 2.4, 0.8), Vector3.new(2, 2.8, 0), steel, Enum.Material.Metal)
	model.PrimaryPart = body
	model.Parent = parent
	return model, head
end

local function headOf(f)
	if f.model then
		return f.model:FindFirstChild("Head")
	end
	local char = f.player and f.player.Character
	return char and char:FindFirstChild("Head")
end

function BattleArena.clear()
	for _, f in fighters do
		if f.model then
			f.model:Destroy()
		end
		if f.gui then
			f.gui:Destroy()
		end
	end
	fighters = {}
	BattleArena.board(nil, nil)
end

-- seats: the match's players in order; humans: seat id -> Player
function BattleArena.stage(seats, humans)
	BattleArena.clear()
	local folder = zoneFolder()
	if not folder then
		return
	end
	for i, seat in seats do
		local spot = ((i - 1) % #Zone.SEATS) + 1
		local color = Zone.SEAT_COLORS[spot]
		local f = { seat = spot }
		local plr = humans[seat.id]
		if seat.bot or not plr then
			local model, head = robot(seat.name, spot, color, folder)
			f.model = model
			f.gui, f.bar = shieldGui(head, seat.name, color)
		else
			f.player = plr
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				root.CFrame = CFrame.new(Zone.SEATS[spot] + Vector3.new(0, 3, 0), Zone.CENTER + Vector3.new(0, Zone.SEATS[spot].Y + 3, 0))
			end
			local head = char and char:FindFirstChild("Head")
			if head then
				f.gui, f.bar = shieldGui(head, seat.name, color)
			end
		end
		fighters[seat.name] = f
	end
end

function BattleArena.shield(name, hp, maxHp)
	local f = fighters[name]
	if f and f.bar then
		local ratio = math.clamp(hp / math.max(maxHp, 1), 0, 1)
		TweenService:Create(f.bar, TweenInfo.new(0.25), { Size = UDim2.fromScale(ratio, 1) }):Play()
	end
end

local function flash(position, color, size)
	local burst = Instance.new("Part")
	burst.Name = "BattleFlash"
	burst.Shape = Enum.PartType.Ball
	burst.Anchored = true
	burst.CanCollide = false
	burst.Material = Enum.Material.Neon
	burst.Color = color
	burst.Size = Vector3.new(1, 1, 1)
	burst.Position = position
	burst.Parent = workspace
	TweenService:Create(burst, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(size, size, size),
		Transparency = 1,
	}):Play()
	Debris:AddItem(burst, 0.6)
end

-- A brain beam from the attacker to the target. A knockout gets a bigger flash and a robot wobble.
function BattleArena.strike(attacker, target, ko)
	local a, t = fighters[attacker], fighters[target]
	if not a or not t then
		return
	end
	local from, to = headOf(a), headOf(t)
	if not (from and to and from:IsA("BasePart") and to:IsA("BasePart")) then
		return
	end
	local color = Zone.SEAT_COLORS[a.seat]
	local p0, p1 = from.Position, to.Position
	local length = (p1 - p0).Magnitude
	if length < 0.5 then
		return
	end
	local beam = Instance.new("Part")
	beam.Name = "BrainBeam"
	beam.Anchored = true
	beam.CanCollide = false
	beam.Material = Enum.Material.Neon
	beam.Color = color
	beam.Size = Vector3.new(0.7, 0.7, length)
	beam.CFrame = CFrame.new((p0 + p1) / 2, p1)
	beam.Parent = workspace
	TweenService:Create(beam, TweenInfo.new(0.4), { Transparency = 1, Size = Vector3.new(0.15, 0.15, length) }):Play()
	Debris:AddItem(beam, 0.5)
	flash(p1, color, if ko then 14 else 6)
	if ko and t.model and t.model.PrimaryPart then
		local body = t.model.PrimaryPart
		local home = body.CFrame
		TweenService:Create(body, TweenInfo.new(0.25, Enum.EasingStyle.Back), { CFrame = home * CFrame.Angles(0, 0, math.rad(35)) }):Play()
		task.delay(0.9, function()
			if body.Parent then
				TweenService:Create(body, TweenInfo.new(0.3), { CFrame = home }):Play()
			end
		end)
	end
end

-- scores: name -> points, duel: BattleDuel state (or nil when idle)
function BattleArena.board(scores, duel, footer)
	local folder = zoneFolder()
	local board = folder and folder:FindFirstChild("Scoreboard")
	local screen = board and board:FindFirstChild("Screen")
	local lines = screen and screen:FindFirstChild("Lines")
	if not (lines and lines:IsA("TextLabel")) then
		return
	end
	if not scores then
		lines.Text = "Stand on the gold pad to fight.\nRight answers fire brain beams!"
		return
	end
	local rows = {}
	for name, points in scores do
		table.insert(rows, { name = name, points = points })
	end
	table.sort(rows, function(x, y)
		if x.points == y.points then
			return x.name < y.name
		end
		return x.points > y.points
	end)
	local out = {}
	for i, row in rows do
		local kos = duel and duel.kos[row.name] or 0
		local line = tostring(i) .. ". " .. row.name .. "   " .. tostring(row.points)
		if kos > 0 then
			line ..= "   KO x" .. tostring(kos)
		end
		table.insert(out, line)
	end
	if footer then
		table.insert(out, footer)
	end
	lines.Text = table.concat(out, "\n")
end

return BattleArena
