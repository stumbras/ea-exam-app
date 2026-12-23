-- ArcadeHall.server.luau (build 115)
-- GENIUS ARCADE in New York (owner: "arcade place with 5 top all-time style games, like Yakuza").
-- A hall with 5 glowing cabinets. Tap a cabinet to play its game on your screen (client/Arcade).
-- When a game ends the client sends the score; the server checks it is possible for the time played,
-- gives tickets (shared/ArcadeGames.tickets, max 5 a game) and keeps today's top 5 on the wall board.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Arcade = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArcadeGames"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local openEv = Instance.new("RemoteEvent")
openEv.Name = "ArcadeOpen"
openEv.Parent = remotes
local scoreEv = Instance.new("RemoteEvent")
scoreEv.Name = "ArcadeScore"
scoreEv.Parent = remotes

local GROUND = 2
local CENTER = Vector3.new(-722, GROUND, 378) -- New York, open land south of the 400 street (simulator)
local W, D, H = 34, 24, 12
local smooth = Enum.Material.SmoothPlastic

local folder = Instance.new("Folder")
folder.Name = "GeniusArcade"
folder.Parent = workspace

local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, solid: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid ~= false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or smooth
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end
local function surfaceText(p: BasePart, face: Enum.NormalId, text: string, color: Color3, bg: Color3?, px: Vector2?): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.CanvasSize = px or Vector2.new(400, 200)
	gui.LightInfluence = 0
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = if bg then 0 else 1
	label.BackgroundColor3 = bg or Color3.new(0, 0, 0)
	label.Font = Enum.Font.Arcade
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = text
	label.Parent = gui
	return label
end

-- the hall: the front (door) faces north (+z) to the street
local O = CFrame.new(CENTER) * CFrame.Angles(0, math.rad(180), 0) -- local -z = north
local function L(x: number, y: number, z: number): CFrame
	return O * CFrame.new(x, y, z)
end
part("ArcadeFloor", Vector3.new(W, 0.4, D), L(0, 0.2, 0), Color3.fromRGB(40, 36, 60))
for k = 0, 7 do
	part("FloorStripe", Vector3.new(W, 0.05, 0.4), L(0, 0.42, -D / 2 + 2 + k * 3), Color3.fromRGB(70, 60, 110), smooth, false)
end
local wall = Color3.fromRGB(46, 40, 72)
part("BackWall", Vector3.new(W, H, 1), L(0, H / 2, D / 2), wall)
part("SideWallL", Vector3.new(1, H, D), L(-W / 2, H / 2, 0), wall)
part("SideWallR", Vector3.new(1, H, D), L(W / 2, H / 2, 0), wall)
part("FrontWallL", Vector3.new(12, H, 1), L(-11, H / 2, -D / 2), wall)
part("FrontWallR", Vector3.new(12, H, 1), L(11, H / 2, -D / 2), wall)
part("FrontTop", Vector3.new(10, 4, 1), L(0, H - 2, -D / 2), wall)
part("Roof", Vector3.new(W + 1, 1, D + 1), L(0, H + 0.5, 0), Color3.fromRGB(30, 26, 48))
local sign = part("ArcadeSign", Vector3.new(22, 4, 0.6), L(0, H + 3, -D / 2 - 0.2), Color3.fromRGB(20, 16, 34))
surfaceText(sign, Enum.NormalId.Back, "GENIUS ARCADE", Color3.fromRGB(255, 120, 200), nil, Vector2.new(660, 120))
surfaceText(sign, Enum.NormalId.Front, "GENIUS ARCADE", Color3.fromRGB(255, 120, 200), nil, Vector2.new(660, 120))
for _, x in { -11, 11 } do
	part("SignNeon", Vector3.new(0.4, 0.4, 0.4), L(x, H + 3, -D / 2 - 0.6), Color3.fromRGB(120, 220, 255), Enum.Material.Neon, false)
end
local light = Instance.new("PointLight")
light.Range = 30
light.Brightness = 1.2
light.Color = Color3.fromRGB(200, 170, 255)
light.Parent = part("CeilingLamp", Vector3.new(2, 0.4, 2), L(0, H - 0.4, 0), Color3.fromRGB(240, 230, 255), Enum.Material.Neon, false)

-- high score board on the left wall
local board = part("HighScores", Vector3.new(0.4, 7, 12), L(-W / 2 + 0.8, 6, 2), Color3.fromRGB(10, 10, 16), smooth, false)
local boardText = surfaceText(board, Enum.NormalId.Right, "", Color3.fromRGB(255, 230, 120), Color3.fromRGB(10, 10, 16), Vector2.new(480, 280))
boardText.TextXAlignment = Enum.TextXAlignment.Left
boardText.Font = Enum.Font.Code
local board2 = board:Clone()
board2.Parent = folder
board2.CFrame = L(W / 2 - 0.8, 6, 2)
local boardText2 = board2:FindFirstChildWhichIsA("SurfaceGui") :: SurfaceGui
boardText2.Face = Enum.NormalId.Left
local boardLabel2 = boardText2:FindFirstChildWhichIsA("TextLabel") :: TextLabel

type Entry = { name: string, score: number }
local best: { [string]: { Entry } } = {}
local function refreshBoard()
	local lines = { "TODAY'S TOP SCORES" }
	for _, g in Arcade.GAMES do
		local list = best[g.id] or {}
		local top = if list[1] then list[1].name .. " " .. list[1].score else "---"
		table.insert(lines, string.format("%-14s %s", g.title, top))
	end
	boardText.Text = table.concat(lines, "\n")
	boardLabel2.Text = boardText.Text
end
refreshBoard()

-- cabinets along the back wall
local openedAt: { [Player]: { [string]: number } } = {}
local lastPaid: { [Player]: { [string]: number } } = {}
for i, g in Arcade.GAMES do
	local x = -W / 2 + 3.5 + (i - 1) * ((W - 7) / 4)
	local body = part("Cabinet_" .. g.id, Vector3.new(4, 7, 3), L(x, 3.5, D / 2 - 2.5), Color3.fromRGB(24, 22, 36))
	part("CabinetSide", Vector3.new(0.3, 7.2, 3.1), L(x - 2.05, 3.6, D / 2 - 2.5), g.color, smooth, false)
	part("CabinetSide", Vector3.new(0.3, 7.2, 3.1), L(x + 2.05, 3.6, D / 2 - 2.5), g.color, smooth, false)
	local screen = part("Screen", Vector3.new(3.2, 2.6, 0.2), L(x, 5, D / 2 - 4.05), Color3.fromRGB(8, 8, 14), smooth, false)
	surfaceText(screen, Enum.NormalId.Back, g.title, g.color, Color3.fromRGB(8, 8, 14), Vector2.new(300, 220))
	surfaceText(screen, Enum.NormalId.Front, g.title, g.color, Color3.fromRGB(8, 8, 14), Vector2.new(300, 220))
	local panel = part("ControlPanel", Vector3.new(3.6, 0.5, 1.6), L(x, 3.2, D / 2 - 4.4) * CFrame.Angles(math.rad(-15), 0, 0), Color3.fromRGB(40, 38, 56), smooth, false)
	part("Joystick", Vector3.new(0.25, 0.8, 0.25), panel.CFrame * CFrame.new(-0.8, 0.5, 0), Color3.fromRGB(30, 30, 30), smooth, false)
	part("Button", Vector3.new(0.45, 0.2, 0.45), panel.CFrame * CFrame.new(0.6, 0.3, 0), Color3.fromRGB(230, 70, 70), smooth, false)
	part("Marquee", Vector3.new(4, 0.9, 0.3), L(x, 6.9, D / 2 - 4.05), g.color, Enum.Material.Neon, false).Transparency = 0.2
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Play"
	prompt.ObjectText = g.title
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = body
	prompt.Triggered:Connect(function(plr)
		local t = openedAt[plr] or {}
		openedAt[plr] = t
		t[g.id] = os.clock()
		openEv:FireClient(plr, g.id)
	end)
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

scoreEv.OnServerEvent:Connect(function(plr, id, score)
	if type(id) ~= "string" or type(score) ~= "number" or score ~= score or score < 0 then
		return
	end
	local g = Arcade.byId(id)
	local started = openedAt[plr] and openedAt[plr][id]
	if not g or not started then
		return
	end
	local played = os.clock() - started
	-- possible for the time played? (the fastest game scores well under 150 a second)
	score = math.floor(math.min(score, played * 150 + 500))
	openedAt[plr][id] = os.clock() -- "play again" starts a new game from now
	local paid = lastPaid[plr] or {}
	lastPaid[plr] = paid
	local won = Arcade.tickets(id, score)
	if played < 8 then
		won = 0
	end
	if won > 0 and os.clock() - (paid[id] or -999) >= 20 then
		paid[id] = os.clock()
		tickets(plr).Value += won
	else
		won = 0
	end
	local list = best[id] or {}
	best[id] = list
	table.insert(list, { name = plr.DisplayName, score = score })
	table.sort(list, function(a, b)
		return a.score > b.score
	end)
	while #list > 5 do
		table.remove(list)
	end
	refreshBoard()
	plr:SetAttribute("Coach", "🕹️ " .. g.title .. ": " .. score .. " points" .. (if won > 0 then ", +" .. won .. " tickets!" else "!") .. " " .. g.fact)
end)

Players.PlayerRemoving:Connect(function(plr)
	openedAt[plr] = nil
	lastPaid[plr] = nil
end)
