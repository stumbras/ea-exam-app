-- RegionMissions.server.luau (build 86)
-- Something to DO and LEARN in every region (owner: no empty spaces, every city needs a game).
--   Florida:    Seashell Hunt on the beach (10 shells, ocean facts, fraction at the end)
--               and a sea turtle nest with a fact.
--   California: Tree Ring Lab at a redwood stump (count rings = age quiz) and an Earthquake
--               Drill: the floor shakes, get under the table (Drop, Cover, Hold On).
--   Colorado:   Summit Chairlift up the tallest mountain, a summit flag, altitude facts.
-- Tickets for doing each one. Kid-safe.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

workspace:WaitForChild("GeniusAcademy", 60)
task.wait(2) -- after the region land is filled

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent
local answerEv = remotes:WaitForChild("ActivityAnswer") :: RemoteEvent

local GROUND = 2
local smooth = Enum.Material.SmoothPlastic
local folder = Instance.new("Folder")
folder.Name = "RegionMissions"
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

local function billboard(adornee: BasePart, text: string, color: Color3, up: number, far: number): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(240, 50)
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

local function prompt(parent: BasePart, action: string, object: string, onUse: (Player) -> ())
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = 0
	p.MaxActivationDistance = 12
	p.RequiresLineOfSight = false
	p.Parent = parent
	p.Triggered:Connect(onUse)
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

local function rootOf(plr: Player): (Humanoid?, BasePart?)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and root:IsA("BasePart") then
		return hum, root
	end
	return nil, nil
end

local function flat(a: Vector3, b: Vector3): number
	return (Vector3.new(a.X, 0, a.Z) - Vector3.new(b.X, 0, b.Z)).Magnitude
end

-- ======================================================================
-- FLORIDA: Seashell Hunt
-- ======================================================================
local SHELL_FACTS = {
	"A seashell is the old home of a sea animal like a snail or a clam. It grew it from calcium.",
	"Hermit crabs move into empty shells. When they grow, they find a bigger one!",
	"Hold a big shell to your ear: the 'ocean' sound is really air echoing inside the shell.",
	"Some shells spiral the same way as sunflower seeds and galaxies.",
	"The ocean covers about 71 percent of the Earth.",
	"Sand on many Florida beaches is made of tiny broken shells and quartz.",
	"Octopuses are smart enough to use coconut shells as a hiding house.",
	"The deepest part of the ocean is about 7 miles down.",
	"Sharks have been around longer than trees!",
	"A starfish can grow back a lost arm.",
}
type Shell = { part: BasePart, home: Vector3, away: number }
local shells: { Shell } = {}
for i = 0, 9 do
	local at = Vector3.new(-180 + i * 36, GROUND + 0.5, -672 - (i % 3) * 5) -- build 105: on the grass (surface y 2), were under it
	local s = part(folder, "Seashell", Vector3.new(1.6, 1.2, 1.6), CFrame.new(at), if i % 3 == 0 then Color3.fromRGB(253, 186, 116) elseif i % 3 == 1 then Color3.fromRGB(251, 207, 232) else Color3.new(1, 1, 1), Enum.Material.Marble, false)
	s.Shape = Enum.PartType.Ball
	local glow = Instance.new("PointLight")
	glow.Range = 8
	glow.Brightness = 0.6
	glow.Color = Color3.fromRGB(254, 240, 138)
	glow.Parent = s
	table.insert(shells, { part = s, home = at, away = 0 })
end
local signShell = part(folder, "ShellSign", Vector3.new(0.6, 6, 0.6), CFrame.new(-20, GROUND + 1, -655), Color3.fromRGB(161, 98, 7), Enum.Material.Wood, true)
billboard(signShell, "🐚 SEASHELL HUNT: find 10 shells on the beach!", Color3.fromRGB(251, 207, 232), 5, 140)
local shellCount: { [Player]: number } = {}

-- Sea turtle nest with babies
do
	local nest = Vector3.new(120, GROUND + 0.3, -676) -- build 104: on the grass (surface y 2), was under it
	part(folder, "TurtleNest", Vector3.new(6, 0.6, 6), CFrame.new(nest), Color3.fromRGB(214, 190, 140), Enum.Material.Sand, false)
	for k = 0, 3 do
		local t = nest + Vector3.new(-3 + k * 2, 0.6, -4 - (k % 2) * 2)
		part(folder, "BabyTurtle", Vector3.new(1.2, 0.5, 1.4), CFrame.new(t), Color3.fromRGB(22, 101, 52), smooth, false)
		part(folder, "TurtleHead", Vector3.new(0.5, 0.4, 0.5), CFrame.new(t + Vector3.new(0, 0.1, -0.9)), Color3.fromRGB(101, 163, 13), smooth, false)
	end
	local stone = part(folder, "FactStone", Vector3.new(3, 4, 1.2), CFrame.new(nest + Vector3.new(6, 1.6, 0)), Color3.fromRGB(22, 101, 52), Enum.Material.Slate, true)
	billboard(stone, "🐢 Sea turtle nest", Color3.new(1, 1, 1), 4, 70)
	prompt(stone, "Read", "Sea turtles", function(plr)
		plr:SetAttribute("Coach", "🐢 Sea turtles lay about 100 eggs in the sand. The babies hatch at night and crawl toward the brightest light, the moon on the sea. That's why beaches turn lights off in turtle season!")
	end)
end

-- ======================================================================
-- CALIFORNIA: Tree Ring Lab and Earthquake Drill
-- ======================================================================
local RINGS = 12
local stumpAt = Vector3.new(10, GROUND - 2, 600)
do
	for r = RINGS, 1, -1 do
		local ring = part(folder, "TreeRing", Vector3.new(2.4, r * 1.1 + 1, r * 1.1 + 1), CFrame.new(stumpAt + Vector3.new(0, 1.2 + (RINGS - r) * 0.002, 0)) * CFrame.Angles(0, 0, math.rad(90)), if r % 2 == 0 then Color3.fromRGB(180, 120, 60) else Color3.fromRGB(222, 184, 135), Enum.Material.Wood, true)
		ring.Shape = Enum.PartType.Cylinder
	end
	part(folder, "Bark", Vector3.new(2.2, RINGS * 1.1 + 2.4, RINGS * 1.1 + 2.4), CFrame.new(stumpAt + Vector3.new(0, 1.1, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(101, 67, 33), Enum.Material.Wood, true).Shape = Enum.PartType.Cylinder
end
local stumpTop = part(folder, "StumpSign", Vector3.new(0.6, 6, 0.6), CFrame.new(stumpAt + Vector3.new(-10, 3, 0)), Color3.fromRGB(101, 67, 33), Enum.Material.Wood, true)
billboard(stumpTop, "🌲 TREE RING LAB: count the rings!", Color3.fromRGB(222, 184, 135), 5, 120)
local ringQ = 0
local ringAnswer: { [Player]: string } = {}
prompt(stumpTop, "Count the rings", "Tree Ring Lab", function(plr)
	ringQ += 1
	local kind = ringQ % 3
	local q, a, choices
	if kind == 0 then
		q = "A tree grows one ring every year. Count the light and dark rings on this stump (there are " .. RINGS .. "). How old was the tree?"
		a = RINGS .. " years"
		choices = { a, (RINGS * 2) .. " years", (RINGS - 2) .. " years", "100 years" }
	elseif kind == 1 then
		q = "This stump has " .. RINGS .. " rings. The tree was cut in 2026. In what year did it start growing?"
		a = tostring(2026 - RINGS)
		choices = { a, tostring(2026 + RINGS), tostring(2026 - RINGS * 2), "2026" }
	else
		q = "A wide ring means a wet year with lots of growth. A thin ring means a dry year. What does a very thin ring tell us?"
		a = "That year was dry"
		choices = { a, "That year was wet", "The tree was cut", "It snowed a lot" }
	end
	ringAnswer[plr] = a
	-- shuffle so the right answer is not always first
	for i = #choices, 2, -1 do
		local j = ((ringQ * 7 + i * 3) % i) + 1
		choices[i], choices[j] = choices[j], choices[i]
	end
	openEv:FireClient(plr, { kind = "ask", title = "🌲 Tree Ring Lab", body = q, token = "ringq:" .. ringQ, choices = choices })
end)
answerEv.OnServerEvent:Connect(function(plr, token, choice)
	if type(token) ~= "string" or string.sub(token, 1, 6) ~= "ringq:" then
		return
	end
	local a = ringAnswer[plr]
	if not a then
		return
	end
	ringAnswer[plr] = nil
	if choice == a then
		tickets(plr).Value += 1
		plr:SetAttribute("Coach", "🌲 Right: " .. a .. "! +1 ticket. Scientists who read tree rings are called dendrochronologists.")
	else
		plr:SetAttribute("Coach", "🌲 Not quite. The answer was: " .. a .. ". Tap the stump for another one!")
	end
end)

-- Earthquake Drill: a small quake lab with a table to hide under
local QUAKE = Vector3.new(60, GROUND, 525) -- build 105: was GROUND - 2, which put the lab floor under the grass (surface y 2)
local quakeFloor = part(folder, "QuakeFloor", Vector3.new(24, 0.6, 18), CFrame.new(QUAKE + Vector3.new(0, 0.3, 0)), Color3.fromRGB(226, 232, 240), smooth, true)
local shakers: { { part: BasePart, home: CFrame } } = {}
local function shaker(p: BasePart)
	table.insert(shakers, { part = p, home = p.CFrame })
end
shaker(part(folder, "QuakeTableTop", Vector3.new(8, 0.6, 5), CFrame.new(QUAKE + Vector3.new(-4, 3.6, 0)), Color3.fromRGB(161, 98, 7), Enum.Material.Wood, true))
for _, x in { -7.4, -0.6 } do
	for _, z in { -2, 2 } do
		shaker(part(folder, "QuakeTableLeg", Vector3.new(0.5, 3, 0.5), CFrame.new(QUAKE + Vector3.new(x, 1.9, z)), Color3.fromRGB(120, 72, 32), Enum.Material.Wood, true))
	end
end
shaker(part(folder, "QuakeShelf", Vector3.new(6, 8, 1.4), CFrame.new(QUAKE + Vector3.new(7, 4.6, 7)), Color3.fromRGB(148, 163, 184), smooth, true))
for k = 0, 2 do
	shaker(part(folder, "QuakeBox", Vector3.new(1.4, 1.4, 1.4), CFrame.new(QUAKE + Vector3.new(5.5 + k * 1.5, 9.3, 7)), Color3.fromHSV(k / 3, 0.6, 0.9), smooth, false))
end
local quakeSign = part(folder, "QuakeSign", Vector3.new(0.6, 6, 0.6), CFrame.new(QUAKE + Vector3.new(-14, 3, -6)), Color3.fromRGB(220, 38, 38), Enum.Material.Metal, true)
billboard(quakeSign, "🌎 EARTHQUAKE DRILL", Color3.fromRGB(239, 68, 68), 5, 120)
local quaking = false
local function underTable(root: BasePart): boolean
	local p = root.Position - QUAKE
	return p.X > -8.5 and p.X < 0.5 and math.abs(p.Z) < 3 and p.Y < 6
end
prompt(quakeSign, "Start the drill", "Earthquake Drill", function(starter)
	if quaking then
		return
	end
	quaking = true
	starter:SetAttribute("Coach", "🌎 EARTHQUAKE DRILL! In 3 seconds the ground shakes. DROP, COVER and HOLD ON: get under the table!")
	task.wait(3)
	local t = 0
	while t < 6 do
		t += task.wait(0.05)
		local a = 0.35
		for _, s in shakers do
			s.part.CFrame = s.home * CFrame.new((math.random() - 0.5) * a, 0, (math.random() - 0.5) * a)
		end
		quakeFloor.CFrame = CFrame.new(QUAKE + Vector3.new((math.random() - 0.5) * a, 0.3, (math.random() - 0.5) * a))
	end
	for _, s in shakers do
		s.part.CFrame = s.home
	end
	quakeFloor.CFrame = CFrame.new(QUAKE + Vector3.new(0, 0.3, 0))
	for _, plr in Players:GetPlayers() do
		local _, root = rootOf(plr)
		if root and flat(root.Position, QUAKE) < 30 then
			if underTable(root) then
				tickets(plr).Value += 2
				plr:SetAttribute("Coach", "🌎 SAFE! You took cover under the table. +2 tickets. California has many small earthquakes because two huge plates of the Earth's crust slide past each other there.")
			else
				plr:SetAttribute("Coach", "🌎 Drill over. Next time get UNDER the table and hold on to a leg. Stay away from shelves that can fall!")
			end
		end
	end
	task.wait(4)
	quaking = false
end)

-- ======================================================================
-- COLORADO: Summit Chairlift on the tallest mountain
-- ======================================================================
local PEAK = Vector3.new(-560, 121, 180) -- top of the 120-stud mountain in WorldRegions
local BASE = Vector3.new(-464, GROUND, 180)
part(folder, "SummitPad", Vector3.new(12, 1, 12), CFrame.new(PEAK), Color3.fromRGB(226, 232, 240), Enum.Material.Concrete, true)
do
	part(folder, "FlagPole", Vector3.new(0.5, 12, 0.5), CFrame.new(PEAK + Vector3.new(3, 6.5, 3)), Color3.fromRGB(226, 232, 240), Enum.Material.Metal, true)
	local flag = part(folder, "SummitFlag", Vector3.new(0.2, 3, 5), CFrame.new(PEAK + Vector3.new(3, 11, 5.6)), Color3.fromRGB(37, 99, 235), Enum.Material.Fabric, false)
	billboard(flag, "⛰️ SUMMIT", Color3.new(1, 1, 1), 4, 400)
	-- lift towers along the cable line

end
-- Height of the stepped mountain (WorldRegions: 10 layers of 12 studs, radius 90) at a point.
local function mountainTop(x: number, z: number): number
	local d = (Vector2.new(x, z) - Vector2.new(-560, 180)).Magnitude
	if d >= 90 then
		return GROUND
	end
	local i = math.floor((1 - d / 90) * 10 - 1e-6)
	return (i + 1) * 12
end
-- The chair rides a straight line but always stays above the slope.
local function chairAt(f: number): Vector3
	local p = (BASE + Vector3.new(0, 3, 4)):Lerp(PEAK + Vector3.new(0, 3, 4), f)
	return Vector3.new(p.X, math.max(p.Y, mountainTop(p.X, p.Z) + 5), p.Z)
end
-- cable and towers follow the chair's path
do
	local prev: Vector3? = nil
	for k = 0, 16 do
		local p = chairAt(k / 16) + Vector3.new(0, 5, 0)
		if prev then
			part(folder, "LiftCable", Vector3.new(0.3, 0.3, (p - prev).Magnitude), CFrame.lookAt((p + prev) / 2, p), Color3.fromRGB(30, 41, 59), Enum.Material.Metal, false)
		end
		if k % 4 == 0 then
			local ground = mountainTop(p.X, p.Z) - 2
			part(folder, "LiftTower", Vector3.new(1.2, p.Y - ground, 1.2), CFrame.new(p.X, (p.Y + ground) / 2, p.Z + 1.5), Color3.fromRGB(71, 85, 105), Enum.Material.Metal, true)
		end
		prev = p
	end
end
local station = part(folder, "ChairliftStation", Vector3.new(10, 0.6, 8), CFrame.new(BASE + Vector3.new(0, 0.3, 0)), Color3.fromRGB(161, 98, 7), Enum.Material.WoodPlanks, true)
billboard(station, "🚡 SUMMIT CHAIRLIFT", Color3.fromRGB(250, 204, 21), 8, 200)
local chair = part(folder, "Chair", Vector3.new(4, 0.6, 3), CFrame.new(BASE + Vector3.new(0, 3, 4)), Color3.fromRGB(239, 68, 68), smooth, true)
local riding = false
local summitPaid: { [Player]: number } = {}

local function rideLift(plr: Player, up: boolean)
	local hum, root = rootOf(plr)
	if riding or not (hum and root) or plr:GetAttribute("OnJob") then
		return
	end
	riding = true
	if hum.Sit then
		hum.Sit = false
		task.wait(0.2)
	end
	chair.CFrame = CFrame.new(chairAt(if up then 0 else 1))
	hum.PlatformStand = true
	root.CFrame = chair.CFrame * CFrame.new(0, 2.4, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = chair
	weld.Part1 = root
	weld.Parent = chair
	plr:SetAttribute("OnJob", true)
	plr:SetAttribute("Coach", if up then "🚡 Up we go! Watch the trees get smaller and the snow get closer." else "🚡 Heading back down to the valley.")
	local t = 0
	local trip = 14
	while t < trip and plr.Parent do
		t += task.wait(0.05)
		local f = math.min(1, t / trip)
		chair.CFrame = CFrame.new(chairAt(if up then f else 1 - f))
	end
	-- build 91: unhook, move the player, and only then send the chair home (Mac play test:
	-- the player snapped back to the base station with the chair)
	weld:Destroy()
	task.wait(0.1)
	if root.Parent then
		root.Anchored = true
		root.CFrame = CFrame.new((if up then PEAK else BASE) + Vector3.new(0, 4, -3))
		task.wait(0.4)
		root.Anchored = false
	end
	if hum.Parent then
		hum.PlatformStand = false
	end
	chair.CFrame = CFrame.new(BASE + Vector3.new(0, 3, 4))
	plr:SetAttribute("OnJob", false)
	if up then
		local now = os.clock()
		local fresh = (summitPaid[plr] or 0) < now
		if fresh then
			summitPaid[plr] = now + 300
			tickets(plr).Value += 2
		end
		plr:SetAttribute("Coach", "⛰️ SUMMIT! You are 120 studs up." .. (if fresh then " +2 tickets." else "") .. " On a real 14,000-foot peak the air has about 40 percent less oxygen than at the beach, so climbers breathe hard. Tap the chair sign to ride down.")
	end
	riding = false
end

prompt(station, "Ride up", "Summit Chairlift", function(plr)
	task.spawn(rideLift, plr, true)
end)
do
	local downSign = part(folder, "ChairDownSign", Vector3.new(0.6, 5, 0.6), CFrame.new(PEAK + Vector3.new(-4, 3, -3)), Color3.fromRGB(250, 204, 21), Enum.Material.Metal, true)
	billboard(downSign, "🚡 Ride down", Color3.fromRGB(250, 204, 21), 4, 80)
	prompt(downSign, "Ride down", "Summit Chairlift", function(plr)
		task.spawn(rideLift, plr, false)
	end)
end

-- ---------- Shell pickup loop ----------
task.spawn(function()
	while true do
		task.wait(0.25)
		local now = os.clock()
		for _, s in shells do
			if s.away > 0 and now >= s.away then
				s.away = 0
				s.part.Transparency = 0
				s.part.CFrame = CFrame.new(s.home)
			elseif s.away == 0 then
				s.part.CFrame = CFrame.new(s.home + Vector3.new(0, math.sin(now * 2) * 0.2, 0)) * CFrame.Angles(0, now, 0)
			end
		end
		for _, plr in Players:GetPlayers() do
			local _, root = rootOf(plr)
			if root then
				for _, s in shells do
					if s.away == 0 and flat(root.Position, s.home) < 5 and math.abs(root.Position.Y - s.home.Y) < 8 then
						s.away = now + 30
						s.part.Transparency = 1
						local n = (shellCount[plr] or 0) + 1
						shellCount[plr] = n
						if n >= 10 then
							shellCount[plr] = 0
							tickets(plr).Value += 3
							plr:SetAttribute("Coach", "🐚 ALL 10 SHELLS! +3 tickets. 3 of the 10 shells were pink: that is 3/10, or 30 percent.")
						else
							plr:SetAttribute("Coach", "🐚 Shell " .. n .. " of 10! " .. SHELL_FACTS[(n - 1) % #SHELL_FACTS + 1])
						end
					end
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	shellCount[plr] = nil
	ringAnswer[plr] = nil
	summitPaid[plr] = nil
end)
