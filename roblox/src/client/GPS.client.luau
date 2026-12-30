-- GPS.client.luau (build 79)
-- GTA-style help so a player always knows where to go (owner, Dec 20: Tomas got confused):
--   1. One objective line at the top of the screen.
--   2. A glowing GPS line on the road to the target (RoadGraph follows the streets).
--   3. A round minimap top right that turns with the camera, with mission icons.
--   4. A Phone button: pick any mission or place and the GPS takes you there.
-- Target order: the city job you are on (GoTo/GoText from CityMissions), then your Phone pick,
-- then today's plan (PlanTo/PlanText from Guidance). Everything here is local to this player.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RoadGraph = require(Shared:WaitForChild("RoadGraph"))
local MapPoints = require(Shared:WaitForChild("MapPoints"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local press = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ScreenPress") :: RemoteEvent

local player = Players.LocalPlayer
-- Build 89: the Roblox player list covered the objective line, and the hotbar covered the radio
-- (play test). The game has no other tools, so the Laser Blaster is equipped by the server.
pcall(function()
	local StarterGui = game:GetService("StarterGui")
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)
local GROUND = 2
local GOLD = Color3.fromRGB(250, 204, 21)
local INK = Color3.fromRGB(15, 23, 42)

local gui = Instance.new("ScreenGui")
gui.Name = "GPS"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(obj: Instance, r: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = r
	c.Parent = obj
end

-- ---------- 1. Objective line ----------
local goal = Instance.new("TextButton") -- build 126: tap the plan bar to hide the plan
goal.Name = "Objective"
goal.AutoButtonColor = false
goal.AnchorPoint = Vector2.new(0.5, 0)
goal.Position = UDim2.new(0.5, 0, 0, 6)
goal.Size = UDim2.new(0.5, 0, 0, 36)
goal.BackgroundColor3 = INK
goal.BackgroundTransparency = 0.15
goal.TextColor3 = Color3.new(1, 1, 1)
goal.Font = Enum.Font.FredokaOne
goal.TextScaled = true
goal.Visible = false
goal.Parent = gui
corner(goal, UDim.new(0, 10))
local goalPad = Instance.new("UIPadding")
goalPad.PaddingLeft = UDim.new(0, 10)
goalPad.PaddingRight = UDim.new(0, 10)
goalPad.PaddingTop = UDim.new(0, 4)
goalPad.PaddingBottom = UDim.new(0, 4)
goalPad.Parent = goal
local goalLimit = Instance.new("UITextSizeConstraint")
goalLimit.MaxTextSize = 22
goalLimit.Parent = goal
local goalStroke = Instance.new("UIStroke")
goalStroke.Thickness = 2
goalStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
goalStroke.Color = GOLD
goalStroke.Parent = goal

-- ---------- 3. Minimap ----------
local MAP = 130 -- pixels across
local S = 0.8 -- pixels per stud
-- Build 91: north-up map in a clipping Frame. The turning CanvasGroup did not clip on real screens
-- (Mac play test: roads and icons spilled over the middle of the screen). Nothing inside is rotated,
-- so ClipsDescendants works; your arrow in the middle turns to show where the camera faces.
local map = Instance.new("Frame")
map.ClipsDescendants = true
map.Name = "Minimap"
map.AnchorPoint = Vector2.new(1, 0)
map.Position = UDim2.new(1, -12, 0, 100)
map.Size = UDim2.fromOffset(MAP, MAP)
map.BackgroundColor3 = Color3.fromRGB(74, 160, 80)
map.Parent = gui
corner(map, UDim.new(0, 14))
local ring = Instance.new("UIStroke")
ring.Thickness = 3
ring.Color = INK
ring.Parent = map

local pivot = Instance.new("Frame") -- sits on the player, turns with the camera
pivot.Name = "Pivot"
pivot.AnchorPoint = Vector2.new(0.5, 0.5)
pivot.Position = UDim2.fromScale(0.5, 0.5)
pivot.Size = UDim2.fromOffset(0, 0)
pivot.BackgroundTransparency = 1
pivot.Parent = map

local world = Instance.new("Frame") -- world origin; moved so the player is at the pivot
world.Name = "World"
world.Size = UDim2.fromOffset(0, 0)
world.BackgroundTransparency = 1
world.Parent = pivot

local function mapPos(x: number, z: number): UDim2
	return UDim2.fromOffset(x * S, -z * S) -- north (+z) is up
end

-- A straight bar from a to b on the map. Streets run north-south or east-west, so they need no
-- rotation (rotated frames are not clipped); a slanted leg is drawn as a row of dots.
local function bar(parent: Instance, ax: number, az: number, bx: number, bz: number, width: number, color: Color3): Frame
	local dx, dz = bx - ax, bz - az
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	if math.abs(dx) < 0.5 or math.abs(dz) < 0.5 then
		f.Position = mapPos((ax + bx) / 2, (az + bz) / 2)
		f.Size = UDim2.fromOffset(math.abs(dx) * S + width, math.abs(dz) * S + width)
	else
		f.Size = UDim2.fromOffset(0, 0)
		f.BackgroundTransparency = 1
		local len = math.sqrt(dx * dx + dz * dz)
		local n = math.max(1, math.floor(len / 5))
		for i = 0, n do
			local d = Instance.new("Frame")
			d.AnchorPoint = Vector2.new(0.5, 0.5)
			d.Position = mapPos(ax + dx * i / n, az + dz * i / n)
			d.Size = UDim2.fromOffset(width, width)
			d.BackgroundColor3 = color
			d.BorderSizePixel = 0
			d.Parent = parent
		end
	end
	f.Parent = parent
	return f
end

for _, s in RoadGraph.STREETS do
	bar(world, s[1], s[2], s[3], s[4], 16 * S, Color3.fromRGB(64, 64, 72))
end

local routeLayer = Instance.new("Frame")
routeLayer.Name = "Route"
routeLayer.Size = UDim2.fromOffset(0, 0)
routeLayer.BackgroundTransparency = 1
routeLayer.Parent = world

for _, p in MapPoints.list do
	local icon = Instance.new("TextLabel")
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = mapPos(p.x, p.z)
	icon.Size = UDim2.fromOffset(if p.mission then 20 else 16, if p.mission then 20 else 16)
	icon.BackgroundColor3 = p.color or Color3.new(1, 1, 1)
	icon.BackgroundTransparency = if p.mission then 0 else 0.3
	icon.Text = p.icon
	icon.TextScaled = true
	icon.ZIndex = 3
	icon.Parent = world
	corner(icon, UDim.new(0.5, 0))
end

local targetDot = Instance.new("Frame")
targetDot.AnchorPoint = Vector2.new(0.5, 0.5)
targetDot.Size = UDim2.fromOffset(12, 12)
targetDot.BackgroundColor3 = GOLD
targetDot.ZIndex = 4
targetDot.Visible = false
targetDot.Parent = world
corner(targetDot, UDim.new(0.5, 0))
local dotRing = Instance.new("UIStroke")
dotRing.Thickness = 2
dotRing.Parent = targetDot

-- Build 80: the Cake Bandit's car moves, so its icon follows it.
local banditIcon = Instance.new("TextLabel")
banditIcon.AnchorPoint = Vector2.new(0.5, 0.5)
banditIcon.Size = UDim2.fromOffset(20, 20)
banditIcon.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
banditIcon.Text = "🦹"
banditIcon.TextScaled = true
banditIcon.ZIndex = 4
banditIcon.Visible = false
banditIcon.Parent = world
corner(banditIcon, UDim.new(0.5, 0))

local me = Instance.new("TextLabel") -- you: always in the middle, pointing up
me.AnchorPoint = Vector2.new(0.5, 0.5)
me.Position = UDim2.fromScale(0.5, 0.5)
me.Size = UDim2.fromOffset(18, 18)
me.BackgroundTransparency = 1
me.Text = "▲"
me.TextColor3 = Color3.new(1, 1, 1)
me.TextStrokeTransparency = 0
me.TextScaled = true
me.ZIndex = 5
me.Parent = map

-- ---------- 4. Phone ----------
local phoneBtn = Instance.new("TextButton")
phoneBtn.Name = "PhoneButton"
phoneBtn.AnchorPoint = Vector2.new(1, 0)
phoneBtn.Position = UDim2.new(1, -12 - MAP - 8, 0, 100) -- build 91: left of the map, off the Wave button
phoneBtn.Size = UDim2.fromOffset(120, 36)
phoneBtn.BackgroundColor3 = GOLD
phoneBtn.TextColor3 = INK
phoneBtn.Font = Enum.Font.FredokaOne
phoneBtn.TextSize = 20
phoneBtn.Text = "📱 Missions"
phoneBtn.Parent = gui
corner(phoneBtn, UDim.new(0, 10))

-- Build 81: game clock for the day and night cycle (DayNight.server.luau).
local clockLabel = Instance.new("TextLabel")
clockLabel.Name = "Clock"
clockLabel.AnchorPoint = Vector2.new(1, 0)
clockLabel.Position = UDim2.new(1, -12 - MAP - 8, 0, 142)
clockLabel.Size = UDim2.fromOffset(120, 24)
clockLabel.BackgroundColor3 = INK
clockLabel.BackgroundTransparency = 0.2
clockLabel.TextColor3 = Color3.new(1, 1, 1)
clockLabel.Font = Enum.Font.FredokaOne
clockLabel.TextScaled = true
clockLabel.Parent = gui
corner(clockLabel, UDim.new(0, 8))
local Lighting = game:GetService("Lighting")

local phone = Instance.new("Frame")
phone.Name = "Phone"
phone.AnchorPoint = Vector2.new(0.5, 0.5)
phone.Position = UDim2.fromScale(0.5, 0.5)
phone.Size = UDim2.new(0.5, 0, 0.84, 0)
phone.BackgroundColor3 = INK
phone.Visible = false
phone.ZIndex = 10
phone.Parent = gui
corner(phone, UDim.new(0, 18))
local phoneLimit = Instance.new("UISizeConstraint")
phoneLimit.MinSize = Vector2.new(300, 0)
phoneLimit.MaxSize = Vector2.new(460, 2000)
phoneLimit.Parent = phone

local phoneTitle = Instance.new("TextLabel")
phoneTitle.Position = UDim2.fromOffset(12, 8)
phoneTitle.Size = UDim2.new(1, -70, 0, 36)
phoneTitle.BackgroundTransparency = 1
phoneTitle.TextColor3 = Color3.new(1, 1, 1)
phoneTitle.Font = Enum.Font.FredokaOne
phoneTitle.TextScaled = true
phoneTitle.TextXAlignment = Enum.TextXAlignment.Left
phoneTitle.Text = "📱 Pick a place. GPS shows the way."
phoneTitle.ZIndex = 11
phoneTitle.Parent = phone

local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -8, 0, 8)
closeBtn.Size = UDim2.fromOffset(44, 36)
closeBtn.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.FredokaOne
closeBtn.TextSize = 22
closeBtn.Text = "X"
closeBtn.ZIndex = 11
closeBtn.Parent = phone
corner(closeBtn, UDim.new(0, 10))

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.fromOffset(8, 52)
scroll.Size = UDim2.new(1, -16, 1, -60)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 8
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.ZIndex = 11
scroll.Parent = phone
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

type Pick = { at: Vector3, name: string, color: Color3 }
local pick: Pick? = nil

local function closePhone()
	phone.Visible = false
	Hud.set("phone", false)
end
Hud.bind("phone", closePhone)

local function row(order: number, text: string, color: Color3, onTap: () -> ())
	local b = Instance.new("TextButton")
	b.LayoutOrder = order
	-- Build 103: one text size for every row (TextScaled made long rows tiny next to short ones);
	-- long rows wrap onto a second line and the row grows to fit (46 is the smallest height).
	b.Size = UDim2.new(1, -10, 0, 46)
	b.AutomaticSize = Enum.AutomaticSize.Y
	b.BackgroundColor3 = color
	b.TextColor3 = INK
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = false
	b.TextSize = 19
	b.TextWrapped = true
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Text = text
	b.ZIndex = 12
	b.Parent = scroll
	corner(b, UDim.new(0, 10))
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = b
	b.Activated:Connect(onTap)
end

local order = 0
for pass = 1, 2 do -- missions first, then places
	for _, p in MapPoints.list do
		if p.mission == (pass == 1) then
			order += 1
			local color = p.color or Color3.fromRGB(226, 232, 240)
			row(order, p.icon .. " " .. p.name .. "  ·  " .. p.tip, color, function()
				pick = { at = Vector3.new(p.x, GROUND, p.z), name = p.name, color = color }
				player:SetAttribute("GpsOff", nil)
				press:FireServer("plan:on")
				closePhone()
			end)
		end
	end
end
-- Build 103: Passport and Invite first (Invite was second from the bottom of ~30 rows)
row(-2, "🛂 My Passport: stamps from every region", Color3.fromRGB(250, 204, 21), function()
	closePhone()
	press:FireServer("passport")
end)
row(-1, "👫 Invite a friend to play with you", Color3.fromRGB(134, 239, 172), function()
	closePhone()
	-- Roblox's own invite window: it follows each family's parental controls.
	local okCan, can = pcall(function()
		return SocialService:CanSendGameInviteAsync(player)
	end)
	if okCan and can then
		pcall(function()
			SocialService:PromptGameInvite(player)
		end)
	else
		player:SetAttribute("FlashText", "Invites are not available on this account")
	end
end)
row(order + 2, "🧭 No route, just explore", Color3.fromRGB(148, 163, 184), function()
	pick = nil
	player:SetAttribute("GpsOff", true)
	closePhone()
end)

phoneBtn.Activated:Connect(function()
	if phone.Visible then
		closePhone()
	else
		Hud.claim("phone")
		phone.Visible = true
	end
end)
closeBtn.Activated:Connect(closePhone)

local panelOpen = false
Hud.listen(function(blocked)
	panelOpen = blocked and not phone.Visible
end)

-- ---------- 2. GPS line on the road ----------
local lineFolder = Instance.new("Folder")
lineFolder.Name = "GPSLine"
lineFolder.Parent = workspace

local pillar = Instance.new("Part") -- tall light over the target, seen from far away
pillar.Name = "GPSPillar"
pillar.Shape = Enum.PartType.Cylinder
pillar.Size = Vector3.new(60, 4, 4)
pillar.Anchored = true
pillar.CanCollide = false
pillar.CanQuery = false
pillar.CanTouch = false
pillar.CastShadow = false
pillar.Material = Enum.Material.Glass -- build 110: softer than Neon (owner: glowing white columns)
pillar.Transparency = 0.6

local function clearLine()
	lineFolder:ClearAllChildren()
	routeLayer:ClearAllChildren()
end

-- A flat arrow (two bars in a V) lying on the road, pointing the way to go.
local function chevron(at: Vector3, dir: Vector3)
	for _, side in { -1, 1 } do
		local bar = Instance.new("Part")
		bar.Anchored = true
		bar.CanCollide = false
		bar.CanQuery = false
		bar.CanTouch = false
		bar.CastShadow = false
		bar.Material = Enum.Material.Neon
		bar.Color = Color3.new(1, 1, 1) -- build 91: white arrows stand out on the coloured line
		bar.Size = Vector3.new(0.8, 0.2, 3.4)
		bar.CFrame = CFrame.lookAt(at, at + dir) * CFrame.Angles(0, math.rad(35 * side), 0) * CFrame.new(0, 0, 1.2)
		bar.Parent = lineFolder
	end
end

local function drawLine(path, color: Color3)
	clearLine()
	-- build 89: arrows on the first stretch of the route show which way to go (play test)
	local arrowLeft = 160
	local step = 10
	local carry = 6
	for k = 2, #path do
		local a, b = path[k - 1], path[k]
		local from = Vector3.new(a.x, GROUND + 0.75, a.z)
		local to = Vector3.new(b.x, GROUND + 0.75, b.z)
		local len = (to - from).Magnitude
		if len > 0.5 and arrowLeft > 0 then
			local dir = (to - from).Unit
			local d = carry
			while d < len and arrowLeft > 0 do
				chevron(from + dir * d, dir)
				d += step
				arrowLeft -= step
			end
			carry = d - len
		end
	end
	for k = 2, #path do
		local a, b = path[k - 1], path[k]
		local from = Vector3.new(a.x, GROUND + 0.45, a.z)
		local to = Vector3.new(b.x, GROUND + 0.45, b.z)
		local len = (to - from).Magnitude
		if len > 0.5 then
			local seg = Instance.new("Part")
			seg.Anchored = true
			seg.CanCollide = false
			seg.CanQuery = false
			seg.CanTouch = false
			seg.CastShadow = false
			seg.Material = Enum.Material.Neon
			seg.Color = color
			seg.Transparency = 0.45
			seg.Size = Vector3.new(1.4, 0.12, len + 1.4)
			seg.CFrame = CFrame.lookAt((from + to) / 2, to)
			seg.Parent = lineFolder
		end
		bar(routeLayer, a.x, a.z, b.x, b.z, 4, color).ZIndex = 2
	end
end

-- What to go to right now.
local function target(): (Vector3?, string?, Color3)
	-- build 124: minigames and rides (Shoot Hoops, beach games) put their score in GoText with
	-- InRide instead of OnJob; the plan line used to cover it (Mac play test)
	if player:GetAttribute("OnJob") or player:GetAttribute("InRide") then
		local text = player:GetAttribute("GoText")
		if text then
			return player:GetAttribute("GoTo"), text, player:GetAttribute("GoColor") or GOLD
		end
	end
	if pick then
		return pick.at, "📍 Go to " .. pick.name, pick.color
	end
	local planTo = player:GetAttribute("PlanTo")
	if planTo and not player:GetAttribute("GpsOff") then
		local planText = tostring(player:GetAttribute("PlanText"))
		if string.sub(planText, 1, #"📍") == "📍" then
			return planTo, planText, GOLD -- build 124: a city's "📍 Next: ..." (WorldCities) reads as is
		end
		return planTo, "⭐ Today's plan: go to " .. planText, GOLD
	end
	return nil, nil, GOLD
end

-- build 126 (owner: "today's plan blocking screen"): tap the gold plan bar to turn the plan off;
-- picking any place on the phone turns it back on
local planShown = false
goal.Activated:Connect(function()
	if planShown then
		press:FireServer("plan:off")
		player:SetAttribute("FlashText", "Plan hidden. Open the 📱 phone and pick a place to bring the GPS back.")
	end
end)

player:GetAttributeChangedSignal("OnJob"):Connect(function()
	if player:GetAttribute("OnJob") then
		pick = nil -- build 91: the objective stayed on the old pick after a chase (Mac play test)
	end
end)

local flashText = ""
local flashUntil = 0
player:GetAttributeChangedSignal("FlashText"):Connect(function()
	local t = player:GetAttribute("FlashText")
	if type(t) == "string" and t ~= "" then
		flashText = t
		flashUntil = os.clock() + 6
	end
end)

local lastTarget: Vector3? = nil
local lastFrom: Vector3? = nil
local lastDraw = 0
local arrived = 0

RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local pilot = player.PlayerGui:FindFirstChild("SkyPilot")
	local hide = panelOpen or (pilot ~= nil and pilot:IsA("ScreenGui") and pilot.Enabled)
	map.Visible = not hide
	phoneBtn.Visible = not hide
	clockLabel.Visible = not hide
	local clock = Lighting.ClockTime
	local h = math.floor(clock)
	local m = math.floor((clock - h) * 60 / 5) * 5
	local h12 = if h % 12 == 0 then 12 else h % 12
	clockLabel.Text = (if clock >= 19 or clock < 6 then "🌙 " else "☀️ ") .. h12 .. ":" .. string.format("%02d", m) .. (if h < 12 then " AM" else " PM")
	if not (root and root:IsA("BasePart") and cam) then
		return
	end
	local pos = root.Position

	-- Minimap: you in the middle, camera forward is up.
	local look = cam.CFrame.LookVector
	me.Rotation = math.deg(math.atan2(look.X, look.Z))
	world.Position = UDim2.fromOffset(-pos.X * S, pos.Z * S)
	local missions = workspace:FindFirstChild("CityMissions")
	local bandit = missions and (missions:FindFirstChild("CakeBandit") or missions:FindFirstChild("CakeBanditRoaming"))
	if bandit and bandit:IsA("Model") then
		local b = bandit:GetPivot().Position
		banditIcon.Position = mapPos(b.X, b.Z)
		banditIcon.Visible = true
	else
		banditIcon.Visible = false
	end

	local at, text, color = target()
	planShown = at ~= nil and at == player:GetAttribute("PlanTo") and pick == nil
	local now = os.clock()
	local flashing = now < flashUntil
	if flashing then
		text = flashText -- build 89: show how a job ended (chase lost, battle score) for a few seconds
	end
	if pick and (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(pick.at.X, 0, pick.at.Z)).Magnitude < 12 then
		pick = nil
		arrived = now + 3
	end
	if now < arrived and not player:GetAttribute("OnJob") then
		text = "✅ You made it! Step on the ring to start."
	end
	goal.Visible = text ~= nil and not hide
	if text then
		local far = if at and not flashing then math.floor((Vector3.new(pos.X, 0, pos.Z) - Vector3.new(at.X, 0, at.Z)).Magnitude) else nil
		goal.Text = text .. (if far and far > 15 then "  ·  " .. far .. " m" else "")
		goalStroke.Color = color
	end

	if at then
		local moved = lastFrom == nil or (pos - lastFrom).Magnitude > 10
		local changed = lastTarget == nil or (at - lastTarget).Magnitude > 3
		if changed or (moved and now - lastDraw > 0.8) or now - lastDraw > 3 then
			lastTarget, lastFrom, lastDraw = at, pos, now
			drawLine(RoadGraph.route({ x = pos.X, z = pos.Z }, { x = at.X, z = at.Z }), color)
			pillar.Color = color
			pillar.CFrame = CFrame.new(at.X, GROUND + 30, at.Z) * CFrame.Angles(0, 0, math.rad(90))
			pillar.Parent = workspace
		end
		targetDot.Visible = true
		targetDot.Position = mapPos(at.X, at.Z)
		targetDot.BackgroundColor3 = color
	elseif lastTarget then
		lastTarget, lastFrom = nil, nil
		clearLine()
		pillar.Parent = nil
		targetDot.Visible = false
	end
end)
