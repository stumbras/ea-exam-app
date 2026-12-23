-- TownLife.server.luau (build 83)
-- Traffic and townsfolk (owner: Tomas wants traffic car bots and NPCs).
-- Traffic: robot-driven cars follow the streets (RoadGraph) in the right-hand lane, slow down
-- for anything in front, and stop at nothing else. Bump into one in your car and it is a crash.
-- Townsfolk: friendly robots walk the pavements and share a fact when you walk up to them.
-- Kid-safe: nobody gets hurt; traffic just stops if you stand in the road.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RoadGraph = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoadGraph"))
local BotBrain = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BotBrain"))
local PersonLook = require(script.Parent:WaitForChild("PersonLook"))

local GROUND = 2
local folder = Instance.new("Folder")
folder.Name = "TownLife"
folder.Parent = workspace

local smooth = Enum.Material.SmoothPlastic

local function part(parent: Instance, name: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material, solid: boolean): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid
	p.Size = size
	p.CFrame = offset
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- A walker follows a path of points; `lane` shifts it to the right of its direction of travel.
-- build 106: smarter town (BotBrain): cars keep a safe gap that grows with speed, slow into bends and
-- near people, light their brake lights, and find another way if traffic is stuck. Townsfolk stop
-- and turn to face you, greet you by name, remember you, and never tell you the same fact twice
-- until you have heard them all.
type Walker = {
	model: Model, path: { Vector3 }, k: number, pos: Vector3, speed: number, maxSpeed: number, lane: number, lift: number, kind: string,
	stuck: number, faceAt: Vector3?, tail: BasePart?, specialty: number, person: any?, waveUntil: number?, face: Vector3?,
}

local function randomStreetPoint(): Vector3
	local s = RoadGraph.STREETS[math.random(1, #RoadGraph.STREETS)]
	local t = math.random()
	return Vector3.new(s[1] + (s[3] - s[1]) * t, GROUND, s[2] + (s[4] - s[2]) * t)
end

local function newPath(from: Vector3): { Vector3 }
	local to = randomStreetPoint()
	for _ = 1, 8 do
		if (to - from).Magnitude > 120 then
			break
		end
		to = randomStreetPoint()
	end
	local route = RoadGraph.route({ x = from.X, z = from.Z }, { x = to.X, z = to.Z })
	local path = {}
	for _, p in route do
		table.insert(path, Vector3.new(p.x, GROUND, p.z))
	end
	return path
end

-- ---------- Traffic cars ----------
local CAR_COLORS = {
	Color3.fromRGB(14, 165, 233), Color3.fromRGB(234, 179, 8), Color3.fromRGB(168, 85, 247),
	Color3.fromRGB(34, 197, 94), Color3.fromRGB(249, 115, 22), Color3.fromRGB(236, 72, 153),
}

local function makeTrafficCar(color: Color3): Model
	local m = Instance.new("Model")
	m.Name = "TrafficCar"
	local o = CFrame.new()
	local body = part(m, "Body", Vector3.new(5.6, 1.4, 11), o * CFrame.new(0, 1.3, 0), color, smooth, true)
	part(m, "Cabin", Vector3.new(5, 1.5, 5.4), o * CFrame.new(0, 2.7, 0.6), Color3.fromRGB(15, 23, 42), Enum.Material.Glass, true).Transparency = 0.35
	part(m, "Roof", Vector3.new(5.1, 0.25, 4.2), o * CFrame.new(0, 3.55, 0.8), color, smooth, false)
	part(m, "Lights", Vector3.new(5, 0.3, 0.2), o * CFrame.new(0, 1.5, -5.55), Color3.fromRGB(254, 249, 195), Enum.Material.Neon, false)
	part(m, "Tail", Vector3.new(5, 0.3, 0.2), o * CFrame.new(0, 1.5, 5.55), Color3.fromRGB(239, 68, 68), Enum.Material.Neon, false)
	for _, x in { -2.8, 2.8 } do
		for _, z in { -3.5, 3.5 } do
			local w = part(m, "Wheel", Vector3.new(0.8, 2, 2), o * CFrame.new(x, 1, z), Color3.fromRGB(15, 23, 42), smooth, false)
			w.Shape = Enum.PartType.Cylinder
		end
	end
	local robot = part(m, "RobotDriver", Vector3.new(1.2, 1.2, 1.2), o * CFrame.new(-1.2, 2.8, 0.4), Color3.fromRGB(203, 213, 225), smooth, false)
	part(m, "DriverEyes", Vector3.new(1, 0.3, 0.1), o * CFrame.new(-1.2, 2.9, -0.22), Color3.fromRGB(34, 211, 238), Enum.Material.Neon, false)
	robot.Shape = Enum.PartType.Ball
	m.PrimaryPart = body
	m.Parent = folder
	return m
end

local cars: { Walker } = {}
for i = 1, 8 do
	local start = randomStreetPoint()
	table.insert(cars, {
		model = makeTrafficCar(CAR_COLORS[(i - 1) % #CAR_COLORS + 1]),
		path = newPath(start), k = 1, pos = start, speed = 0, maxSpeed = 18 + (i % 3) * 3, lane = 3.6, lift = 0, kind = "car", stuck = 0, specialty = 0,
	})
end

for _, w in cars do
	local tail = w.model:FindFirstChild("Tail")
	if tail and tail:IsA("BasePart") then
		w.tail = tail
	end
end

-- ---------- Townsfolk ----------
local FACTS = {
	"A cheetah can run about 70 miles an hour, as fast as a car on the highway!",
	"Octopuses have three hearts and blue blood.",
	"Honey never goes bad. Honey found in old Egyptian tombs could still be eaten.",
	"Light from the Sun takes about 8 minutes to reach Earth.",
	"Your heart beats about 100,000 times every day.",
	"A group of crows is called a murder. A group of owls is a parliament!",
	"Bananas are berries, but strawberries are not.",
	"The Pacific is the biggest ocean. It is bigger than all the land on Earth put together.",
	"Saturn is so light it would float in a giant bathtub of water.",
	"Sound travels about 1,100 feet every second in air.",
	"Always look left, right and left again before you cross the road!",
	"9 x 9 = 81. A trick: the digits of 9 x anything up to 10 add up to 9 (8 + 1 = 9).",
}

-- build 112 (owner: "make more npc but human like ... and people on the streets"): townsfolk are
-- human-looking people in everyday summer clothes (server/PersonLook), not robots.
local function makeFolk(i: number): any
	local person = PersonLook.new(folder, { seed = i * 5 + 2 })
	person.model.Name = "Townsfolk"
	return person
end

local folk: { Walker } = {}
for i = 1, 18 do
	local start = randomStreetPoint()
	local person = makeFolk(i)
	table.insert(folk, {
		model = person.model, person = person, path = newPath(start), k = 1, pos = start, speed = 5, maxSpeed = 4 + (i % 4) * 0.6, lane = 9, lift = 0, kind = "folk", stuck = 0, specialty = i,
	})
end

-- ---------- Moving ----------
local function rightOf(dir: Vector3): Vector3
	return Vector3.new(-dir.Z, 0, dir.X)
end

-- distance to the nearest thing in this walker's lane ahead (math.huge if none), and whether a
-- person is close to the road ahead (cars slow down for them)
local function lookAhead(w: Walker, at: Vector3, dir: Vector3, roots: { Vector3 }, people: { Vector3 }): (number, boolean)
	local reach = if w.kind == "car" then 40 else 4
	local half = if w.kind == "car" then 4 else 1.6
	local gap = math.huge
	for _, r in roots do
		local d = Vector3.new(r.X - at.X, 0, r.Z - at.Z)
		local along = d:Dot(dir)
		if along > 0 and along < reach and math.abs(d:Dot(rightOf(dir))) < half and along < gap then
			gap = along
		end
	end
	local caution = false
	if w.kind == "car" then
		for _, r in people do
			local d = Vector3.new(r.X - at.X, 0, r.Z - at.Z)
			local along = d:Dot(dir)
			if along > 0 and along < 24 and math.abs(d:Dot(rightOf(dir))) < 9 then
				caution = true
			end
		end
	end
	return gap, caution
end

local said: { [Player]: number } = {}
local met: { [Player]: { [number]: boolean } } = {} -- which robots this player has met
local heardFacts: { [Player]: { [number]: boolean } } = {}

local function step(w: Walker, dt: number, roots: { Vector3 }, people: { Vector3 }, trafficOnly: { Vector3 })
	local target = w.path[w.k + 1]
	if not target then
		w.path = newPath(w.pos)
		w.k = 1
		return
	end
	local d = target - w.pos
	d = Vector3.new(d.X, 0, d.Z)
	if d.Magnitude < 0.5 then
		w.k += 1
		return
	end
	local dir = d.Unit
	-- build 110: roads have their own widths; cars keep to the middle of the right-hand lane, people
	-- walk on the verge just off the road. Eases over so nothing jumps at a corner.
	local half = RoadGraph.onRoad(w.pos.X, w.pos.Z, 0) or 8
	local wantLane = if w.kind == "folk" then half + 2 else math.max(3.6, half / 2)
	w.lane += (wantLane - w.lane) * math.min(1, dt * 2)
	local at = w.pos + rightOf(dir) * w.lane
	local gap, caution = lookAhead(w, at, dir, roots, people)
	local want
	if w.kind == "car" then
		-- the bend after this point
		local after = w.path[w.k + 2]
		local turn = 0
		if after then
			local n = after - target
			turn = BotBrain.turnAngle(dir.X, dir.Z, n.X, n.Z)
		end
		want = BotBrain.carSpeed(w.maxSpeed, gap, turn, d.Magnitude, caution)
		-- stuck behind other traffic (not a person) for a while: find another way
		if want < 0.5 then
			w.stuck += dt
			local byTraffic = select(1, lookAhead(w, at, dir, trafficOnly, {})) < 8
			if w.stuck > 5 and byTraffic then
				w.stuck = 0
				w.path = newPath(w.pos)
				w.k = 1
			end
		else
			w.stuck = 0
		end
		if w.tail then -- brake lights
			local braking = want < w.speed - 0.5
			w.tail.Color = if braking then Color3.fromRGB(255, 40, 40) else Color3.fromRGB(150, 30, 30)
		end
	else
		-- townsfolk: stop while chatting to someone
		want = if gap < 3 or w.faceAt then 0 else w.maxSpeed
	end
	local stop = want < 0.5
	w.speed += (want - w.speed) * math.min(1, dt * (if stop then 6 else 1.5))
	w.pos += dir * math.min(d.Magnitude, w.speed * dt)
	-- build 120 (owner: "cars taking turns glitchy"): the body turns smoothly towards the new street
	-- (a turning circle) instead of snapping 90 degrees, and the lane offset follows the body, so a
	-- car sweeps round the corner instead of jumping sideways
	local face = w.face or dir
	local turnRate = if w.kind == "car" then math.max(1.6, w.speed / 5) else 6
	local ang = math.acos(math.clamp(face:Dot(dir), -1, 1))
	if ang > 1e-3 then
		local k = math.min(1, turnRate * dt / ang)
		local blended = face:Lerp(dir, k)
		face = if blended.Magnitude > 1e-3 then blended.Unit else dir
	end
	w.face = face
	at = w.pos + rightOf(face) * w.lane
	local bob = if w.kind == "folk" and w.speed > 1 then math.abs(math.sin(os.clock() * 8)) * 0.25 else 0
	local look = at + face
	if w.faceAt then
		local f = Vector3.new(w.faceAt.X, at.Y, w.faceAt.Z)
		if (f - at).Magnitude > 0.5 then
			look = f
		end
	end
	if w.person then
		local hip = Vector3.new(at.X, 2 + PersonLook.HIP, at.Z)
		local anim = if w.waveUntil and os.clock() < w.waveUntil then "wave" elseif w.speed > 0.6 then "walk" else "stand"
		PersonLook.pose(w.person, CFrame.lookAt(hip, Vector3.new(look.X, hip.Y, look.Z)), anim, os.clock() + w.specialty)
	else
		w.model:PivotTo(CFrame.lookAt(at + Vector3.new(0, bob, 0), look))
	end
end

task.spawn(function()
	local last = os.clock()
	while true do
		task.wait(0.05)
		local now = os.clock()
		local dt = now - last
		last = now
		-- Everything a car must not drive into: players, player cars, other traffic.
		local roots: { Vector3 } = {}
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				table.insert(roots, root.Position)
			end
		end
		local cityCars = workspace:FindFirstChild("CityCars")
		if cityCars then
			for _, m in cityCars:GetChildren() do
				if m:IsA("Model") then
					table.insert(roots, m:GetPivot().Position)
				end
			end
		end
		local bus = workspace:FindFirstChild("BusLine")
		local busModel = bus and bus:FindFirstChild("TownBus")
		if busModel and busModel:IsA("Model") then
			-- build 120: robot cars keep their distance from the town bus (front and back of it)
			local cf = busModel:GetPivot()
			table.insert(roots, cf.Position + cf.LookVector * 6)
			table.insert(roots, cf.Position - cf.LookVector * 6)
		end
		local people = table.clone(roots)
		local traffic: { Vector3 } = {}
		for _, w in cars do
			local p = w.model:GetPivot().Position
			table.insert(roots, p)
			table.insert(traffic, p)
		end
		for _, w in cars do
			-- leave this car's own spot out of its check
			local own = w.model:GetPivot().Position
			local others, otherTraffic = {}, {}
			for _, r in roots do
				if (r - own).Magnitude > 0.5 then
					table.insert(others, r)
				end
			end
			for _, r in traffic do
				if (r - own).Magnitude > 0.5 then
					table.insert(otherTraffic, r)
				end
			end
			step(w, dt, others, people, otherTraffic)
		end
		for _, w in folk do
			step(w, dt, people, {}, {})
		end
	end
end)

-- Townsfolk turn to face anyone close, and say hello with a fact when you walk up (one fact every
-- 25 s per player). They greet you by name, remember you, and each robot has its own favourite facts.
local function robotName(w: Walker): string
	return if w.person then w.person.name else "Robot"
end
task.spawn(function()
	while true do
		task.wait(0.3)
		local now = os.clock()
		local roots: { [Player]: Vector3 } = {}
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				roots[plr] = root.Position
			end
		end
		for _, w in folk do
			local me = w.model:GetPivot().Position
			local closest, closestD = nil, 10
			for plr, r in roots do
				local dd = (r - me).Magnitude
				if dd < closestD then
					closest, closestD = plr, dd
				end
			end
			w.faceAt = if closest then roots[closest] else nil
			if closest and closestD < 7 and not closest:GetAttribute("OnJob") and (said[closest] or 0) < now then
				said[closest] = now + 25
				local name = robotName(w)
				local metList = met[closest] or {}
				met[closest] = metList
				local hello = if metList[w.specialty] then "Welcome back, " .. closest.DisplayName .. "!" else "Hi " .. closest.DisplayName .. ", I'm " .. name .. "!"
				metList[w.specialty] = true
				local heard = heardFacts[closest] or {}
				heardFacts[closest] = heard
				-- each robot starts from its own part of the list, so they feel different
				local k = BotBrain.nextFact(heard, #FACTS, (w.specialty - 1) * 3 + 1)
				closest:SetAttribute("Coach", "👋 " .. name .. ": " .. hello .. " Did you know? " .. FACTS[k])
				if w.person then
					w.waveUntil = now + 1.5
					PersonLook.say(w.person, "Hi " .. closest.DisplayName .. "!")
					task.delay(4, function()
						PersonLook.say(w.person, "")
					end)
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	said[plr] = nil
	met[plr] = nil
	heardFacts[plr] = nil
end)
