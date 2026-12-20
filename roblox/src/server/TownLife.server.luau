-- TownLife.server.luau (build 83)
-- Traffic and townsfolk (owner: Tomas wants traffic car bots and NPCs).
-- Traffic: robot-driven cars follow the streets (RoadGraph) in the right-hand lane, slow down
-- for anything in front, and stop at nothing else. Bump into one in your car and it is a crash.
-- Townsfolk: friendly robots walk the pavements and share a fact when you walk up to them.
-- Kid-safe: nobody gets hurt; traffic just stops if you stand in the road.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RoadGraph = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoadGraph"))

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
type Walker = { model: Model, path: { Vector3 }, k: number, pos: Vector3, speed: number, maxSpeed: number, lane: number, lift: number, kind: string }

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
		path = newPath(start), k = 1, pos = start, speed = 0, maxSpeed = 18 + (i % 3) * 3, lane = 3.6, lift = 0, kind = "car",
	})
end

-- ---------- Townsfolk ----------
local FOLK_COLORS = {
	Color3.fromRGB(96, 165, 250), Color3.fromRGB(244, 114, 182), Color3.fromRGB(74, 222, 128),
	Color3.fromRGB(250, 204, 21), Color3.fromRGB(167, 139, 250), Color3.fromRGB(251, 146, 60),
}
local NAMES = { "Bolt", "Zuri", "Pip", "Nova", "Gizmo", "Luna", "Sprocket", "Echo" }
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

local function makeFolk(i: number): Model
	local m = Instance.new("Model")
	m.Name = "Townsfolk"
	local color = FOLK_COLORS[(i - 1) % #FOLK_COLORS + 1]
	local body = part(m, "Body", Vector3.new(2, 2.4, 1.2), CFrame.new(0, 2.6, 0), color, smooth, false)
	part(m, "Head", Vector3.new(1.6, 1.4, 1.4), CFrame.new(0, 4.6, 0), Color3.fromRGB(226, 232, 240), smooth, false)
	part(m, "Eyes", Vector3.new(1.2, 0.35, 0.1), CFrame.new(0, 4.7, -0.72), Color3.fromRGB(34, 211, 238), Enum.Material.Neon, false)
	part(m, "LegL", Vector3.new(0.6, 1.4, 0.6), CFrame.new(-0.5, 0.7, 0), Color3.fromRGB(51, 65, 85), smooth, false)
	part(m, "LegR", Vector3.new(0.6, 1.4, 0.6), CFrame.new(0.5, 0.7, 0), Color3.fromRGB(51, 65, 85), smooth, false)
	m.PrimaryPart = body
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(110, 28)
	gui.StudsOffset = Vector3.new(0, 3.4, 0)
	gui.MaxDistance = 60
	gui.Parent = body
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Text = NAMES[(i - 1) % #NAMES + 1]
	label.Parent = gui
	m.Parent = folder
	return m
end

local folk: { Walker } = {}
for i = 1, 8 do
	local start = randomStreetPoint()
	table.insert(folk, {
		model = makeFolk(i), path = newPath(start), k = 1, pos = start, speed = 5, maxSpeed = 5, lane = 9, lift = 0, kind = "folk",
	})
end

-- ---------- Moving ----------
local function rightOf(dir: Vector3): Vector3
	return Vector3.new(-dir.Z, 0, dir.X)
end

local function blockedAhead(w: Walker, at: Vector3, dir: Vector3, roots: { Vector3 }): boolean
	local reach = if w.kind == "car" then 13 else 3
	for _, r in roots do
		local d = Vector3.new(r.X - at.X, 0, r.Z - at.Z)
		local along = d:Dot(dir)
		if along > 0 and along < reach and math.abs(d:Dot(rightOf(dir))) < (if w.kind == "car" then 4 else 1.6) then
			return true
		end
	end
	return false
end

local said: { [Player]: number } = {}
local factIndex = 0

local function step(w: Walker, dt: number, roots: { Vector3 })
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
	local at = w.pos + rightOf(dir) * w.lane
	local stop = blockedAhead(w, at, dir, roots)
	local want = if stop then 0 else w.maxSpeed
	w.speed += (want - w.speed) * math.min(1, dt * (if stop then 6 else 1.5))
	w.pos += dir * math.min(d.Magnitude, w.speed * dt)
	at = w.pos + rightOf(dir) * w.lane
	local bob = if w.kind == "folk" and w.speed > 1 then math.abs(math.sin(os.clock() * 8)) * 0.25 else 0
	w.model:PivotTo(CFrame.lookAt(at + Vector3.new(0, bob, 0), at + dir))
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
		for _, w in cars do
			table.insert(roots, w.model:GetPivot().Position)
		end
		for _, w in cars do
			-- leave this car's own spot out of its check
			local own = w.model:GetPivot().Position
			local others = {}
			for _, r in roots do
				if (r - own).Magnitude > 0.5 then
					table.insert(others, r)
				end
			end
			step(w, dt, others)
		end
		for _, w in folk do
			step(w, dt, {})
		end
	end
end)

-- Townsfolk say hello with a fact when you walk up (once every 25 s per player).
task.spawn(function()
	while true do
		task.wait(0.5)
		local now = os.clock()
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and not plr:GetAttribute("OnJob") and (said[plr] or 0) < now then
				for _, w in folk do
					if (w.model:GetPivot().Position - root.Position).Magnitude < 7 then
						said[plr] = now + 25
						factIndex += 1
						local gui = w.model.PrimaryPart and w.model.PrimaryPart:FindFirstChildWhichIsA("BillboardGui")
						local label = gui and gui:FindFirstChildWhichIsA("TextLabel")
						local name = if label then label.Text else "Robot"
						plr:SetAttribute("Coach", "🤖 " .. name .. ": Hi! Did you know? " .. FACTS[(factIndex - 1) % #FACTS + 1])
						break
					end
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	said[plr] = nil
end)
