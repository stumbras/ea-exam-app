-- Train.server.luau (build 108)
-- GENIUS EXPRESS: a real train between the cities (owner: "add train between cities").
-- An elevated railway loops round the whole map at height 44 (above every roof, tree and sign
-- except New York's skyscrapers, which it goes round): Florida -> Genius Town -> California ->
-- New York -> Colorado -> back to Florida over the sea. Five stations. The train runs all the time,
-- slows into each station, waits 8 seconds and goes on.
-- Ride it: walk up to a station booth, pick where you want to go. If the train is in, you hop on;
-- if not, you wait at the booth and board when it arrives. Riders are held in their seats (like the
-- ferry), and get off by themselves at their stop. Learning: speed = distance / time on arrival.
-- tools/sim/check_rail.py checks the whole line for anything in the way.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teleport = require(script.Parent:WaitForChild("Teleport"))
local RoadGraph = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoadGraph"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent

workspace:WaitForChild("GeniusAcademy", 60)
task.wait(4) -- after the islands and regions are built, so the pillars can find the ground

local GROUND = 2
local RAIL = 44 -- top of the track deck
local SPEED = 48 -- studs per second at full speed
local ACCEL = 9
local DWELL = 8
local smooth = Enum.Material.SmoothPlastic

-- The loop, corner to corner (x, z). Kept in step with tools/sim/check_rail.py.
local ROUTE = {
	{ 104, -470 }, { 104, 470 }, { -400, 470 }, { -400, -200 }, { -150, -200 }, { -150, -470 },
}
-- Stations: name, a point on the line, and the booth on the ground beside it (x, z)
local STATIONS = {
	{ name = "Florida", at = { 40, -470 }, booth = { 40, -480 }, fact = "Florida is called the Sunshine State." },
	{ name = "Genius Town", at = { 104, 48 }, booth = { 114, 46 }, fact = "Genius Town is where every mission starts!" },
	{ name = "California", at = { -10, 470 }, booth = { -10, 480 }, fact = "California has the tallest trees on Earth, the redwoods." },
	{ name = "New York", at = { -400, 370 }, booth = { -410, 366 }, fact = "New York City has more than 8 million people." },
	{ name = "Colorado", at = { -400, 20 }, booth = { -390, 16 }, fact = "Colorado has more than 50 mountains taller than 14,000 feet." },
}

local folder = Instance.new("Folder")
folder.Name = "Railway"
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

local function billboard(adornee: BasePart, text: string, color: Color3, up: number, far: number, w: number, h: number): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(w, h)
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

-- ---------- the line as one long path ----------
local pts: { Vector3 } = {}
for _, p in ROUTE do
	table.insert(pts, Vector3.new(p[1], RAIL, p[2]))
end
table.insert(pts, pts[1]) -- closed loop
local cum = { 0 }
for i = 2, #pts do
	cum[i] = cum[i - 1] + (pts[i] - pts[i - 1]).Magnitude
end
local TOTAL = cum[#cum]

local function pointAt(s: number): Vector3
	s %= TOTAL
	for i = 2, #pts do
		if s <= cum[i] then
			local t = (s - cum[i - 1]) / (cum[i] - cum[i - 1])
			return pts[i - 1]:Lerp(pts[i], t)
		end
	end
	return pts[1]
end

-- distance along the line of the point nearest to (x, z)
local function sOf(x: number, z: number): number
	local best, bestD = 0, math.huge
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		local ab = b - a
		local t = math.clamp(((Vector3.new(x, RAIL, z) - a):Dot(ab)) / ab:Dot(ab), 0, 1)
		local q = a + ab * t
		local d = (q - Vector3.new(x, RAIL, z)).Magnitude
		if d < bestD then
			best, bestD = cum[i - 1] + ab.Magnitude * t, d
		end
	end
	return best
end

local stopS: { number } = {}
for i, st in STATIONS do
	stopS[i] = sOf(st.at[1], st.at[2])
end

-- ---------- track, pillars and stations ----------
local DECK = Color3.fromRGB(71, 85, 105)
local STEEL = Color3.fromRGB(203, 213, 225)
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.FilterDescendantsInstances = { folder }
local function groundBelow(x: number, z: number): number
	local hit = workspace:Raycast(Vector3.new(x, RAIL - 2, z), Vector3.new(0, -RAIL - 40, 0), rayParams)
	return if hit then hit.Position.Y else -32
end

for i = 2, #pts do
	local a, b = pts[i - 1], pts[i]
	local len = (b - a).Magnitude
	local mid = (a + b) / 2
	local look = CFrame.lookAt(mid, b)
	part(folder, "TrackDeck", Vector3.new(6, 1, len + 6), look * CFrame.new(0, -0.5, 0), DECK, Enum.Material.Concrete, true)
	for _, x in { -1.6, 1.6 } do
		part(folder, "Rail", Vector3.new(0.35, 0.35, len + 6), look * CFrame.new(x, 0.18, 0), STEEL, Enum.Material.Metal, false)
	end
	for _, x in { -2.9, 2.9 } do
		part(folder, "TrackEdge", Vector3.new(0.3, 0.8, len + 6), look * CFrame.new(x, 0.4, 0), Color3.fromRGB(250, 204, 21), smooth, false)
	end
	-- pillars every 40 studs, down to the ground or the sea floor
	local n = math.floor(len / 40)
	for k = 0, n do
		local p = a:Lerp(b, k / math.max(1, n))
		-- build 110: never a pillar standing in a road (owner: stuff in the road). If the track is over a
		-- road, the pillar stands on the verge beside it and a steel arm holds the track.
		local vx, vz = RoadGraph.toVerge(p.X, p.Z, 2)
		if vx ~= p.X or vz ~= p.Z then
			local arm = Vector3.new(vx, RAIL - 1.6, vz)
			local top = Vector3.new(p.X, RAIL - 1.6, p.Z)
			local mid = (arm + top) / 2
			part(folder, "PillarArm", Vector3.new(1.6, 1.6, (top - arm).Magnitude + 1.6), CFrame.lookAt(mid, mid + (top - arm)), Color3.fromRGB(148, 163, 184), Enum.Material.Concrete, true)
			p = Vector3.new(vx, p.Y, vz)
		end
		local g = groundBelow(p.X, p.Z)
		local h = RAIL - 1 - g
		if h > 2 then
			part(folder, "Pillar", Vector3.new(2.4, h, 2.4), CFrame.new(p.X, g + h / 2, p.Z), Color3.fromRGB(148, 163, 184), Enum.Material.Concrete, true)
		end
	end
end

local booths: { [number]: BasePart } = {}
for i, st in STATIONS do
	local at = Vector3.new(st.at[1], RAIL, st.at[2])
	local b = Vector3.new(st.booth[1], GROUND, st.booth[2])
	local side = Vector3.new(b.X - at.X, 0, b.Z - at.Z).Unit
	-- platform beside the track, with a roof and a sign
	local plat = at + side * 6
	local along = (pointAt(stopS[i] + 1) - pointAt(stopS[i] - 1)).Unit
	local face = CFrame.lookAt(plat, plat + along)
	part(folder, "Platform", Vector3.new(6, 1, 30), face * CFrame.new(0, -0.5, 0), Color3.fromRGB(226, 232, 240), Enum.Material.Concrete, true)
	part(folder, "PlatformEdge", Vector3.new(0.4, 0.1, 30), face * CFrame.new(-side:Dot(face.RightVector) * 2.8, 0.05, 0), Color3.fromRGB(250, 204, 21), Enum.Material.Neon, false)
	part(folder, "PlatformRoof", Vector3.new(7, 0.6, 26), face * CFrame.new(0, 7, 0), Color3.fromRGB(37, 99, 235), smooth, false)
	for _, z in { -11, 11 } do
		part(folder, "RoofPost", Vector3.new(0.5, 7, 0.5), face * CFrame.new(0, 3.5, z), STEEL, Enum.Material.Metal, false)
	end
	local sign = part(folder, "StationSign", Vector3.new(0.4, 2, 10), face * CFrame.new(0, 9, 0), Color3.fromRGB(30, 41, 59), smooth, false)
	billboard(sign, "🚆 " .. st.name .. " Station", Color3.fromRGB(250, 204, 21), 2, 400, 280, 56)
	-- glass lift tube from the ground to the platform (it looks like a lift; the booth does the boarding)
	local tube = part(folder, "LiftTube", Vector3.new(4, RAIL - GROUND, 4), CFrame.new(Vector3.new(plat.X, (RAIL + GROUND) / 2, plat.Z) + side * 4), Color3.fromRGB(125, 211, 252), Enum.Material.Glass, false)
	tube.Transparency = 0.6
	-- ticket booth on the ground
	local booth = part(folder, "TrainBooth", Vector3.new(5, 4, 3), CFrame.lookAt(b + Vector3.new(0, 2, 0), b + Vector3.new(0, 2, 0) - side), Color3.fromRGB(37, 99, 235), smooth, true)
	part(folder, "BoothRoof", Vector3.new(6, 0.5, 4), booth.CFrame * CFrame.new(0, 2.3, 0), Color3.fromRGB(250, 204, 21), smooth, true)
	billboard(booth, "🚆 TRAIN: " .. st.name, Color3.new(1, 1, 1), 4.5, 160, 220, 44)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Take the train"
	prompt.ObjectText = st.name .. " Station"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = booth
	booths[i] = booth
end

-- ---------- the train ----------
type Car = { parts: { { part: BasePart, off: CFrame } }, floor: BasePart, behind: number }
local cars: { Car } = {}
local function makeCar(engine: boolean, behind: number): Car
	local c: Car = { parts = {}, floor = nil :: any, behind = behind }
	local function add(name: string, size: Vector3, off: CFrame, color: Color3, material: Enum.Material): Part
		local p = part(folder, name, size, off, color, material, false)
		p.CanQuery = false
		p.CanTouch = false
		table.insert(c.parts, { part = p, off = off })
		return p
	end
	local body = if engine then Color3.fromRGB(220, 38, 38) else Color3.fromRGB(37, 99, 235)
	c.floor = add("CarFloor", Vector3.new(5.6, 0.6, 15), CFrame.new(0, 1.2, 0), Color3.fromRGB(51, 65, 85), smooth)
	add("CarSideL", Vector3.new(0.4, 4.2, 15), CFrame.new(-2.8, 3.4, 0), body, smooth)
	add("CarSideR", Vector3.new(0.4, 4.2, 15), CFrame.new(2.8, 3.4, 0), body, smooth)
	add("CarRoof", Vector3.new(6, 0.6, 15.4), CFrame.new(0, 5.8, 0), Color3.new(1, 1, 1), smooth)
	add("WindowL", Vector3.new(0.45, 1.6, 12), CFrame.new(-2.8, 4.1, 0), Color3.fromRGB(186, 230, 253), Enum.Material.Glass).Transparency = 0.3
	add("WindowR", Vector3.new(0.45, 1.6, 12), CFrame.new(2.8, 4.1, 0), Color3.fromRGB(186, 230, 253), Enum.Material.Glass).Transparency = 0.3
	add("CarStripe", Vector3.new(6.1, 0.4, 15.1), CFrame.new(0, 2.2, 0), Color3.fromRGB(250, 204, 21), Enum.Material.Neon)
	for _, z in { -5, 5 } do
		add("Wheels", Vector3.new(5, 0.8, 2.4), CFrame.new(0, 0.6, z), Color3.fromRGB(30, 41, 59), Enum.Material.Metal)
	end
	if engine then
		add("Nose", Vector3.new(5.6, 3.6, 3), CFrame.new(0, 2.9, -8.8), body, smooth)
		add("Windshield", Vector3.new(4.6, 1.6, 0.3), CFrame.new(0, 4.2, -7.35), Color3.fromRGB(186, 230, 253), Enum.Material.Glass).Transparency = 0.2
		local lamp = add("HeadLamp", Vector3.new(1.4, 0.8, 0.3), CFrame.new(0, 2.4, -10.35), Color3.fromRGB(254, 249, 195), Enum.Material.Neon)
		local light = Instance.new("SpotLight")
		light.Range = 50
		light.Angle = 50
		light.Brightness = 3
		light.Face = Enum.NormalId.Front
		light.Parent = lamp
	end
	table.insert(cars, c)
	return c
end
makeCar(true, 0)
makeCar(false, 16.5)
makeCar(false, 33)
local engineSign = billboard(cars[1].parts[4].part, "🚆 GENIUS EXPRESS", Color3.fromRGB(250, 204, 21), 3, 250, 260, 44)

-- ---------- moving ----------
local s = stopS[1] -- start in Florida
local v = 0
local dwellUntil = os.clock() + DWELL
local atStation: number? = 1
local nextStop = 2

local function placeTrain()
	local moves: { BasePart } = {}
	local cfs: { CFrame } = {}
	for _, c in cars do
		local cs = s - c.behind
		local a, b = pointAt(cs - 4), pointAt(cs + 4)
		local here = pointAt(cs)
		local frame = CFrame.lookAt(here, here + (b - a))
		for _, pp in c.parts do
			table.insert(moves, pp.part)
			table.insert(cfs, frame * pp.off)
		end
	end
	workspace:BulkMoveTo(moves, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

local function ahead(from: number, to: number): number
	return (to - from) % TOTAL
end

-- ---------- riders ----------
type Rider = { dest: number, from: number, weld: WeldConstraint?, boardedAt: number, boardedS: number }
local riders: { [Player]: Rider } = {}
local waiting: { [Player]: { from: number, dest: number } } = {}

local function rootOf(plr: Player): (Humanoid?, BasePart?)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and root:IsA("BasePart") then
		return hum, root
	end
	return nil, nil
end

local seatCount = 0
local function board(plr: Player, from: number, dest: number)
	local hum, root = rootOf(plr)
	if not (hum and root) or riders[plr] then
		return
	end
	seatCount += 1
	local car = cars[2 + seatCount % 2]
	hum.Sit = false
	hum.PlatformStand = true
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = car.floor.CFrame * CFrame.new(((seatCount % 3) - 1) * 1.6, 3.2, ((seatCount % 4) - 1.5) * 3)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = car.floor
	weld.Part1 = root
	weld.Parent = car.floor
	riders[plr] = { dest = dest, from = from, weld = weld, boardedAt = os.clock(), boardedS = s }
	waiting[plr] = nil
	plr:SetAttribute("OnTrain", true)
	plr:SetAttribute("Coach", "🚆 All aboard the Genius Express! Next stop: " .. STATIONS[nextStop].name .. ". You get off at " .. STATIONS[dest].name .. ".")
end

local function getOff(plr: Player, station: number)
	local r = riders[plr]
	if not r then
		return
	end
	riders[plr] = nil
	if r.weld then
		r.weld:Destroy()
	end
	plr:SetAttribute("OnTrain", nil)
	local hum, root = rootOf(plr)
	if hum and root then
		local b = booths[station]
		hum.PlatformStand = false
		Teleport.place(plr, b.CFrame * CFrame.new(0, 3, -5)) -- build 110: sticks (Mac: was left on the track)
	end
	local secs = math.max(1, math.floor(os.clock() - r.boardedAt + 0.5))
	local dist = math.floor(ahead(r.boardedS, s) + 0.5)
	if dist < 1 then
		dist = math.floor(TOTAL + 0.5) -- rode the whole loop
	end
	local speed = math.floor(dist / secs + 0.5)
	plr:SetAttribute("Coach", "🚆 Welcome to " .. STATIONS[station].name .. "! " .. STATIONS[station].fact .. " Your trip: " .. dist .. " studs in " .. secs .. " seconds. Speed = distance ÷ time = " .. dist .. " ÷ " .. secs .. " ≈ " .. speed .. " studs per second.")
end

local function openBooth(plr: Player, i: number)
	local items = {}
	for k, st in STATIONS do
		if k ~= i then
			table.insert(items, { label = "🚆 Ride to " .. st.name, action = "train:go:" .. i .. ":" .. k })
		end
	end
	table.insert(items, { label = "🔁 Ride the whole loop and come back here", action = "train:go:" .. i .. ":" .. i })
	local when
	if atStation == i then
		when = "The train is here now! Pick a stop and hop on."
	else
		local d = ahead(s, stopS[i])
		local secs = math.floor(d / SPEED + (if atStation then DWELL else 0) + 0.5)
		when = "The train arrives in about " .. secs .. " seconds. Pick a stop and wait here."
	end
	openEv:FireClient(plr, { kind = "menu", title = "🚆 " .. STATIONS[i].name .. " Station", body = when, items = items })
end

for i, booth in booths do
	local prompt = booth:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Triggered:Connect(function(plr)
			if riders[plr] then
				return
			end
			openBooth(plr, i)
		end)
	end
end

press.OnServerEvent:Connect(function(plr, action)
	if type(action) ~= "string" or string.sub(action, 1, 9) ~= "train:go:" then
		return
	end
	local from, dest = string.match(action, "^train:go:(%d+):(%d+)$")
	local fi, di = tonumber(from), tonumber(dest)
	if not fi or not di or not STATIONS[fi] or not STATIONS[di] or riders[plr] then
		return
	end
	local _, root = rootOf(plr)
	if not root or (root.Position - booths[fi].Position).Magnitude > 30 then
		return
	end
	if atStation == fi then
		board(plr, fi, di)
	else
		waiting[plr] = { from = fi, dest = di }
		plr:SetAttribute("Coach", "🚆 Wait at the booth: the train to " .. STATIONS[di].name .. " is on its way!")
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	local r = riders[plr]
	if r and r.weld then
		r.weld:Destroy()
	end
	riders[plr] = nil
	waiting[plr] = nil
end)

-- ---------- the loop ----------
placeTrain()
task.spawn(function()
	local last = os.clock()
	while true do
		task.wait(0.05)
		local now = os.clock()
		local dt = math.min(0.2, now - last)
		last = now
		if atStation then
			if now >= dwellUntil then
				atStation = nil
			end
		else
			local d = ahead(s, stopS[nextStop])
			-- brake so we stop right at the platform: v <= sqrt(2 a d)
			local want = math.min(SPEED, math.sqrt(2 * ACCEL * math.max(d, 0)) + 0.5)
			if want > v then
				v = math.min(want, v + ACCEL * dt)
			else
				v = want
			end
			local stepLen = math.min(d, v * dt)
			s = (s + stepLen) % TOTAL
			if d - stepLen < 0.05 then
				-- arrived
				local here = nextStop
				s = stopS[here]
				v = 0
				atStation = here
				dwellUntil = now + DWELL
				nextStop = here % #STATIONS + 1
				for plr, r in riders do
					if r.dest == here and (r.dest ~= r.from or now - r.boardedAt > 20) then
						getOff(plr, here)
					else
						plr:SetAttribute("Coach", "🚆 " .. STATIONS[here].name .. " Station! Next stop: " .. STATIONS[nextStop].name .. ".")
					end
				end
				for plr, w in waiting do
					local _, root = rootOf(plr)
					if w.from == here and root and (root.Position - booths[here].Position).Magnitude < 30 then
						board(plr, w.from, w.dest)
					elseif not root or (root.Position - booths[w.from].Position).Magnitude > 60 then
						waiting[plr] = nil -- walked away
					end
				end
			end
		end
		engineSign.Text = if atStation then "🚆 " .. STATIONS[atStation].name .. " Station" else "🚆 Next: " .. STATIONS[nextStop].name
		placeTrain()
		-- riders who got out of their seat somehow (reset, teleport) are off the train
		for plr, r in riders do
			local hum = rootOf(plr)
			if not hum or not (r.weld and r.weld.Parent) then
				riders[plr] = nil
				plr:SetAttribute("OnTrain", nil)
			end
		end
	end
end)
