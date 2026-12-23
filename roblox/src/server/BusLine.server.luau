-- BusLine.server.luau (build 117)
-- TOWN BUS (owner: "more driving game features, exploring walking, driving, public transport").
-- A real bus line round Genius Town in the right-hand lane: 6 stops with shelters. At a shelter, tap
-- "Take the bus", pick your stop, wait for the bus (it says how long), ride, and get off at your stop.
-- Free, like many city buses for kids. Riders are held in the bus like on the train (OnTrain = the pet
-- waits, InRide = reminders stay quiet).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local RoadGraph = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoadGraph"))
local Teleport = require(script.Parent:WaitForChild("Teleport"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent

workspace:WaitForChild("GeniusAcademy", 60)

local GROUND = 2
local SPEED = 17
local DWELL = 6
local smooth = Enum.Material.SmoothPlastic
local folder = Instance.new("Folder")
folder.Name = "BusLine"
folder.Parent = workspace

-- the loop (street corners), driven anticlockwise so the right-hand lane and the stops are on the
-- outside of town, where the verges are clear (simulator)
local ROUTE = {
	Vector3.new(-125, 0, -116), Vector3.new(-125, 0, -58), Vector3.new(-141, 0, -58), Vector3.new(-141, 0, 60),
	Vector3.new(-85, 0, 60), Vector3.new(-85, 0, 54), Vector3.new(0, 0, 54), Vector3.new(0, 0, 59),
	Vector3.new(20, 0, 59), Vector3.new(20, 0, 70), Vector3.new(98, 0, 70), Vector3.new(98, 0, -116),
}
local STOPS = {
	{ name = "Ocean Drive", at = Vector3.new(-40, 0, -116) },
	{ name = "Volt Road", at = Vector3.new(-141, 0, -48) },
	{ name = "North Street", at = Vector3.new(-100, 0, 60) },
	{ name = "Space Street", at = Vector3.new(38, 0, 70) },
	{ name = "Sky Pilot", at = Vector3.new(98, 0, 28) },
}
local FACTS = {
	"One full bus can carry as many people as 40 cars, so buses mean less traffic and cleaner air.",
	"Bus drivers follow a timetable: a plan of when the bus reaches every stop.",
	"Many buses kneel: they tilt down at the stop so people can step on easily.",
	"Electric buses are quiet and give out no fumes from an exhaust pipe.",
}

-- distance along the loop
local legStart: { number } = {}
local TOTAL = 0
for i, a in ROUTE do
	legStart[i] = TOTAL
	local b = ROUTE[i % #ROUTE + 1]
	TOTAL += (b - a).Magnitude
end
local function pointAt(s: number): (Vector3, Vector3)
	s %= TOTAL
	for i, a in ROUTE do
		local b = ROUTE[i % #ROUTE + 1]
		local len = (b - a).Magnitude
		if s <= legStart[i] + len or i == #ROUTE then
			local dir = (b - a).Unit
			return a + dir * (s - legStart[i]), dir
		end
	end
	return ROUTE[1], Vector3.new(1, 0, 0)
end
local function sOf(p: Vector3): number
	local best, bestD = 0, math.huge
	for i, a in ROUTE do
		local b = ROUTE[i % #ROUTE + 1]
		local ab = b - a
		local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
		local q = a + ab * t
		local d = (q - p).Magnitude
		if d < bestD then
			best, bestD = legStart[i] + ab.Magnitude * t, d
		end
	end
	return best
end
local stopS: { number } = {}
for i, st in STOPS do
	stopS[i] = sOf(st.at)
end

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, solid: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanQuery = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or smooth
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- shelters on the verge beside each stop (the bus stops in the right-hand lane)
local shelters: { BasePart } = {}
for i, st in STOPS do
	local _, dir = pointAt(stopS[i])
	local right = Vector3.new(-dir.Z, 0, dir.X)
	local half = RoadGraph.onRoad(st.at.X, st.at.Z, 0) or 8
	local x, z = RoadGraph.toVerge(st.at.X + right.X * half, st.at.Z + right.Z * half, 3)
	local base = Vector3.new(x, GROUND, z)
	local look = CFrame.lookAt(base, base - right)
	local f = Instance.new("Folder")
	f.Name = "BusStop_" .. st.name
	f.Parent = folder
	part(f, "ShelterRoof", Vector3.new(6, 0.4, 3), look * CFrame.new(0, 7, 0), Color3.fromRGB(60, 120, 180), smooth, true)
	part(f, "ShelterBack", Vector3.new(6, 5, 0.3), look * CFrame.new(0, 3.5, 1.4), Color3.fromRGB(200, 220, 230), Enum.Material.Glass, true).Transparency = 0.4
	part(f, "Bench", Vector3.new(5, 0.4, 1), look * CFrame.new(0, 1.6, 0.8), Color3.fromRGB(120, 90, 60), Enum.Material.Wood, true)
	local sign = part(f, "StopSign", Vector3.new(0.3, 1.6, 1.6), look * CFrame.new(3.6, 6, -0.6), Color3.fromRGB(240, 200, 60), smooth, false)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(200, 40)
	gui.StudsOffset = Vector3.new(0, 1.8, 0)
	gui.MaxDistance = 90
	gui.Parent = sign
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Color3.fromRGB(255, 236, 160)
	l.TextStrokeTransparency = 0.2
	l.Text = "🚏 BUS: " .. st.name
	l.Parent = gui
	part(f, "SignPole", Vector3.new(0.3, 6, 0.3), look * CFrame.new(3.6, 3, -0.6), Color3.fromRGB(80, 80, 86), Enum.Material.Metal, false)
	local stand = part(f, "WaitSpot", Vector3.new(5, 0.2, 2), look * CFrame.new(0, 0.1, -0.5), Color3.fromRGB(240, 200, 60), smooth, false)
	shelters[i] = stand
end

-- the bus
local bus = Instance.new("Model")
bus.Name = "TownBus"
bus.Parent = folder
local busParts: { BasePart } = {}
local busOffs: { CFrame } = {}
local function bp(name: string, size: Vector3, off: CFrame, color: Color3, material: Enum.Material?, solid: boolean?): Part
	local p = part(bus, name, size, off, color, material, solid)
	table.insert(busParts, p)
	table.insert(busOffs, off)
	return p
end
local floor = bp("BusFloor", Vector3.new(6, 0.6, 18), CFrame.new(0, 1.6, 0), Color3.fromRGB(70, 70, 76), smooth, true)
bp("BusBody", Vector3.new(6.2, 4.6, 18.4), CFrame.new(0, 4.2, 0), Color3.fromRGB(40, 150, 110), smooth, false).Transparency = 0.0
bp("BusWindows", Vector3.new(6.3, 1.8, 15), CFrame.new(0, 5, 0.6), Color3.fromRGB(40, 50, 60), Enum.Material.Glass, false)
bp("BusRoof", Vector3.new(6.2, 0.4, 18.4), CFrame.new(0, 6.7, 0), Color3.fromRGB(236, 236, 230), smooth, false)
bp("BusStripe", Vector3.new(6.3, 0.5, 18.5), CFrame.new(0, 3, 0), Color3.fromRGB(240, 200, 60), smooth, false)
bp("Windscreen", Vector3.new(5.6, 2.4, 0.2), CFrame.new(0, 4.8, -9.25), Color3.fromRGB(50, 60, 70), Enum.Material.Glass, false)
local destSign = bp("DestSign", Vector3.new(4, 0.8, 0.2), CFrame.new(0, 6.3, -9.3), Color3.fromRGB(20, 20, 24), smooth, false)
for _, x in { -3, 3 } do
	for _, z in { -6, 6 } do
		bp("Wheel", Vector3.new(0.8, 2.2, 2.2), CFrame.new(x, 1.1, z), Color3.fromRGB(24, 24, 26), smooth, false).Shape = Enum.PartType.Cylinder
	end
end
local signGui = Instance.new("SurfaceGui")
signGui.Face = Enum.NormalId.Front
signGui.CanvasSize = Vector2.new(400, 80)
signGui.LightInfluence = 0
signGui.Parent = destSign
local signText = Instance.new("TextLabel")
signText.Size = UDim2.fromScale(1, 1)
signText.BackgroundTransparency = 1
signText.Font = Enum.Font.Code
signText.TextScaled = true
signText.TextColor3 = Color3.fromRGB(255, 190, 60)
signText.Text = "TOWN LOOP"
signText.Parent = signGui
bus.PrimaryPart = floor

local s = 0
local speed = 0
local dwellUntil = 0
local atStop: number? = nil

-- build 120 (owner: "buses just run over people, not smooth at all"): the bus turns along a smooth
-- curve (its body turns towards the new street at a steady rate and the lane offset follows the body),
-- slows down for corners, and stops for people, cars and other traffic in front of it.
type Rider = { dest: number, weld: WeldConstraint }
local riders: { [Player]: Rider } = {}
local waiting: { [Player]: { from: number, dest: number } } = {}
local face = Vector3.new(1, 0, 0)
local lastCF = CFrame.new()
local lane = 4
local function busCF(dt: number?): CFrame
	local p, dir = pointAt(s)
	if dt then
		local ang = math.acos(math.clamp(face:Dot(dir), -1, 1))
		if ang > 1e-3 then
			local k = math.min(1, math.max(0.8, speed / 6) * dt / ang)
			local blended = face:Lerp(dir, k)
			face = if blended.Magnitude > 1e-3 then blended.Unit else dir
		end
	else
		face = dir
	end
	local right = Vector3.new(-face.Z, 0, face.X)
	local half = RoadGraph.onRoad(p.X, p.Z, 0) or 8
	local want = math.max(3.6, half / 2)
	lane += (want - lane) * (if dt then math.min(1, dt * 1.5) else 1)
	local at = p + right * lane + Vector3.new(0, GROUND, 0)
	lastCF = CFrame.lookAt(at, at + face)
	return lastCF
end

-- distance along the route to the next corner
local function toCorner(): number
	local best = math.huge
	for i in ROUTE do
		local d = (legStart[i] - s) % TOTAL
		if d > 0.01 and d < best then
			best = d
		end
	end
	return best
end

-- the nearest thing in front of the bus (or right beside it), from players, city cars and town traffic
local function gapAhead(cf: CFrame): number
	local pts: { Vector3 } = {}
	for _, plr in Players:GetPlayers() do
		if not riders[plr] then
			local char = plr.Character
			local r = char and char:FindFirstChild("HumanoidRootPart")
			if r and r:IsA("BasePart") then
				-- build 125 (Mac play test): a kid waiting on the yellow spot stood 4.5 studs from the
				-- bus centre line, so the bus braked for them 3 studs short of the stop and never arrived.
				-- People at a shelter are on the kerb waiting, not in the road.
				local atShelter = false
				for _, sh in shelters do
					if (r.Position - sh.CFrame.Position).Magnitude < 9 then
						atShelter = true
						break
					end
				end
				if not atShelter then
					table.insert(pts, r.Position)
				end
			end
		end
	end
	local cityCars = workspace:FindFirstChild("CityCars")
	if cityCars then
		for _, m in cityCars:GetChildren() do
			if m:IsA("Model") then
				table.insert(pts, m:GetPivot().Position)
			end
		end
	end
	-- build 124 (Mac play test): a robot car that ended up INSIDE the bus body (same spot as the
	-- bus on Ocean Drive) blocked it forever, and the car waited for the bus: both stuck, traffic
	-- queued behind. Robot traffic and townsfolk only count when they are in front of the bus.
	local robots: { Vector3 } = {}
	local townLife = workspace:FindFirstChild("TownLife")
	if townLife then
		for _, m in townLife:GetChildren() do
			if m:IsA("Model") then
				table.insert(robots, m:GetPivot().Position)
			end
		end
	end
	local gap = math.huge
	local look, right = cf.LookVector, cf.RightVector
	for _, q in pts do
		local rel = q - cf.Position
		local along = rel:Dot(look)
		local side = math.abs(rel:Dot(right))
		if side < 4.8 and along > -9 and along < 26 then
			gap = math.min(gap, along - 9.5)
		end
	end
	for _, q in robots do
		local rel = q - cf.Position
		local along = rel:Dot(look)
		local side = math.abs(rel:Dot(right))
		if side < 4.8 and along > 8 and along < 26 then
			gap = math.min(gap, along - 9.5)
		end
	end
	return gap
end

do
	local cf = busCF()
	local cfs = table.create(#busParts)
	for i, off in busOffs do
		cfs[i] = cf * off
	end
	workspace:BulkMoveTo(busParts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end



local function rootOf(plr: Player): (Humanoid?, BasePart?)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local r = char and char:FindFirstChild("HumanoidRootPart")
	if hum and r and r:IsA("BasePart") and hum.Health > 0 then
		return hum, r
	end
	return nil, nil
end

local seat = 0
local blockedFor, hornAt = 0, 0
local function board(plr: Player, dest: number)
	local hum, r = rootOf(plr)
	if not (hum and r) or riders[plr] then
		return
	end
	seat += 1
	hum.Sit = false
	hum.PlatformStand = true
	r.AssemblyLinearVelocity = Vector3.zero
	r.CFrame = floor.CFrame * CFrame.new(((seat % 2) * 2 - 1) * 1.4, 3.2, ((seat % 4) - 1.5) * 3)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = floor
	weld.Part1 = r
	weld.Parent = floor
	riders[plr] = { dest = dest, weld = weld }
	waiting[plr] = nil
	plr:SetAttribute("OnTrain", true)
	plr:SetAttribute("InRide", true)
	plr:SetAttribute("Coach", "🚌 Welcome aboard the Town Bus! Your stop: " .. STOPS[dest].name .. ". " .. FACTS[(seat % #FACTS) + 1])
end

local function getOff(plr: Player, i: number)
	local rd = riders[plr]
	if not rd then
		return
	end
	riders[plr] = nil
	rd.weld:Destroy()
	local hum = rootOf(plr)
	if hum then
		hum.PlatformStand = false
	end
	plr:SetAttribute("OnTrain", nil)
	plr:SetAttribute("InRide", nil)
	Teleport.place(plr, shelters[i].CFrame * CFrame.new(0, 3, -2))
	plr:SetAttribute("Coach", "🚏 " .. STOPS[i].name .. "! Thanks for riding the bus.")
end

local function secondsTo(i: number): number
	local d = (stopS[i] - s) % TOTAL
	local stopsBetween = 0
	for k, ss in stopS do
		if k ~= i and ((ss - s) % TOTAL) < d then
			stopsBetween += 1
		end
	end
	return math.floor(d / SPEED + stopsBetween * DWELL + (if atStop then math.max(0, dwellUntil - os.clock()) else 0) + 0.5)
end

for i, stand in shelters do
	local p = Instance.new("ProximityPrompt")
	p.ActionText = "Take the bus"
	p.ObjectText = STOPS[i].name
	p.HoldDuration = 0
	p.MaxActivationDistance = 10
	p.RequiresLineOfSight = false
	p.Parent = stand
	p.Triggered:Connect(function(plr)
		if riders[plr] then
			return
		end
		local items = {}
		for k, st in STOPS do
			if k ~= i then
				table.insert(items, { label = "🚌 Ride to " .. st.name, action = "bus:go:" .. i .. ":" .. k })
			end
		end
		local when = if atStop == i then "The bus is here now! Pick a stop." else "The bus comes in about " .. secondsTo(i) .. " seconds. Pick your stop and wait at the yellow spot."
		openEv:FireClient(plr, { kind = "menu", title = "🚏 Bus stop: " .. STOPS[i].name, body = when, items = items })
	end)
end

press.OnServerEvent:Connect(function(plr, action)
	if type(action) ~= "string" or string.sub(action, 1, 7) ~= "bus:go:" then
		return
	end
	local a, b = string.match(action, "^bus:go:(%d+):(%d+)$")
	local from, dest = tonumber(a), tonumber(b)
	if not from or not dest or not STOPS[from] or not STOPS[dest] or from == dest or riders[plr] then
		return
	end
	waiting[plr] = { from = from, dest = dest }
	if atStop == from then
		board(plr, dest)
	else
		plr:SetAttribute("GoText", "🚏 Bus in about " .. secondsTo(from) .. " s")
		task.delay(4, function()
			if plr.Parent and plr:GetAttribute("GoText") and string.find(plr:GetAttribute("GoText"), "Bus in") then
				plr:SetAttribute("GoText", nil)
			end
		end)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	riders[plr] = nil
	waiting[plr] = nil
end)

-- drive the loop: accelerate, brake into each stop, wait, go
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	if atStop then
		if now >= dwellUntil then
			atStop = nil
		else
			return
		end
	end
	-- next stop ahead
	local nextI, nextD = 1, math.huge
	for i, ss in stopS do
		local d = (ss - s) % TOTAL
		if d > 0.05 and d < nextD then -- build 119: was 0.5, wider than the 0.3 catch below, so the slow bus slid past every stop
			nextI, nextD = i, d
		end
	end
	local brake = math.sqrt(2 * 8 * nextD)
	local corner = math.sqrt(36 + 2 * 6 * toCorner()) -- about 6 studs/s round a corner
	local want = math.min(SPEED, brake, corner)
	local gap = gapAhead(lastCF)
	if gap < 14 then
		want = math.min(want, math.max(0, (gap - 2) * 1.4))
		if gap < 3 then
			want = 0
			blockedFor += dt
			if blockedFor > 1.5 and os.clock() > hornAt then
				hornAt = os.clock() + 6
				signText.Text = "PLEASE STAND CLEAR"
			end
		end
	else
		blockedFor = 0
	end
	speed += math.clamp(want - speed, -18 * dt, 5 * dt)
	if want > 0.5 then
		speed = math.max(speed, 1)
	end
	speed = math.max(0, speed)
	s = (s + speed * dt) % TOTAL
	if nextD <= speed * dt + 0.3 then
		s = stopS[nextI]
		speed = 0
		atStop = nextI
		dwellUntil = now + DWELL
		signText.Text = "STOP: " .. string.upper(STOPS[nextI].name)
		-- off first, then on
		for plr, rd in riders do
			if rd.dest == nextI then
				getOff(plr, nextI)
			end
		end
		for plr, w in waiting do
			if w.from == nextI then
				local _, r = rootOf(plr)
				if r and (r.Position - shelters[nextI].CFrame.Position).Magnitude < 25 then
					board(plr, w.dest)
				end
			end
		end
	else
		signText.Text = "NEXT: " .. string.upper(STOPS[nextI].name)
	end
	local cf = busCF(dt)
	local cfs = table.create(#busParts)
	for i, off in busOffs do
		cfs[i] = cf * off
	end
	workspace:BulkMoveTo(busParts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end)
