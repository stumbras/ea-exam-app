-- CityGems.server.luau (build 67; Super Builds in build 68)
-- Genius Gems: collectibles along every main street, the way open-city brick games scatter studs.
-- Drive or run through a gem to collect it. Every 10 gems is 1 ticket, and the message does the
-- division out loud so collecting teaches counting in tens. A gem comes back after 60 seconds.

local Players = game:GetService("Players")
local RoadGraph = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RoadGraph"))

local folder = Instance.new("Folder")
folder.Name = "CityGems"
folder.Parent = workspace

local GROUND = 2
local SPACING = 13
local COLORS = { Color3.fromRGB(34, 211, 238), Color3.fromRGB(250, 204, 21), Color3.fromRGB(244, 114, 182), Color3.fromRGB(74, 222, 128) }

-- Street centre lines { x1, z1, x2, z2 }
local STREETS = {
	{ -141, -58, -141, 60 }, { -141, 60, -85, 60 }, { -85, 54, 0, 54 }, { 20, 70, 98, 70 }, { 98, 70, 98, -116 },
	{ 136, -116, -125, -116 }, { -125, -116, -125, -58 }, { -141, -58, -42, -58 }, { 42, -58, 98, -58 },
	{ -42, -116, -42, -48 }, { 42, -116, 42, -34 }, { -85, 60, -85, 120 },
}

-- every drivable street (the gem streets plus short links), so no gem lands on a road (build 110)
local ALL_ROADS = table.clone(STREETS)
table.insert(ALL_ROADS, { 64, 0, 110, 0 })
table.insert(ALL_ROADS, { 90, 42, 98, 42 })
table.insert(ALL_ROADS, { -153, 0, -129, 0 })
table.insert(ALL_ROADS, { -160, -30, -160, 30 }) -- Volt Drive track

type Gem = { part: BasePart, at: Vector3, back: number }
local gems: { Gem } = {}

local count = 0
for _, s in STREETS do
	local a, b = Vector3.new(s[1], 0, s[2]), Vector3.new(s[3], 0, s[4])
	local length = (b - a).Magnitude
	local dir = (b - a).Unit
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local n = math.floor(length / SPACING)
	for i = 1, n - 1 do
		count += 1
		-- build 110 (owner: "stuff in the road, move it to the side, on the grass"): gems sit on the verge
		-- beside the road (the road is 16 wide), alternating sides, so cars have a clear road
		local half = RoadGraph.widthOf(s[1], s[2], s[3], s[4]) / 2 -- build 110: roads have their own widths now
		local lane = if count % 2 == 0 then half + 2.5 else -(half + 2.5)
		local at = a + dir * (i * SPACING) + side * lane + Vector3.new(0, GROUND + 2.4, 0)
		-- not on a crossing street either
		local onRoad = RoadGraph.onRoad(at.X, at.Z, 1.5) ~= nil
		for _, o in ALL_ROADS do
			local oa, ob = Vector3.new(o[1], 0, o[2]), Vector3.new(o[3], 0, o[4])
			local flatAt = Vector3.new(at.X, 0, at.Z)
			local t = math.clamp((flatAt - oa):Dot(ob - oa) / math.max(1, (ob - oa):Dot(ob - oa)), 0, 1)
			if (flatAt - (oa + (ob - oa) * t)).Magnitude < 9.5 then
				onRoad = true
			end
		end
		if onRoad then
			count -= 1
			continue
		end
		local p = Instance.new("Part")
		p.Name = "Gem"
		p.Anchored = true
		p.CanCollide = false
		p.Size = Vector3.new(1.5, 1.5, 1.5)
		p.CFrame = CFrame.new(at) * CFrame.Angles(math.rad(45), 0, math.rad(45))
		p.Color = COLORS[count % #COLORS + 1]
		p.Material = Enum.Material.Glass -- build 110: softer than Neon (owner: too bright)
		p.Transparency = 0.1
		p.Parent = folder
		table.insert(gems, { part = p, at = at, back = 0 })
	end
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

local function ping(at: Vector3)
	pcall(function()
		local holder = Instance.new("Attachment")
		holder.WorldPosition = at
		holder.Parent = workspace.Terrain
		local burst = Instance.new("ParticleEmitter")
		burst.Color = ColorSequence.new(Color3.fromRGB(253, 224, 71))
		burst.LightEmission = 1
		burst.Size = NumberSequence.new(0.5, 0)
		burst.Lifetime = NumberRange.new(0.3, 0.6)
		burst.Speed = NumberRange.new(8, 16)
		burst.SpreadAngle = Vector2.new(180, 180)
		burst.Rate = 0
		burst.Parent = holder
		burst:Emit(12)
		task.delay(1, function()
			holder:Destroy()
		end)
	end)
end

task.spawn(function()
	while true do
		task.wait(0.12)
		local now = os.clock()
		for _, gem in gems do
			if gem.back > 0 and now >= gem.back then
				gem.back = 0
				gem.part.Transparency = 0.1
			end
		end
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local pos = root.Position
				local reach = if plr:GetAttribute("Disguise") == "scientist" then 10 else 7 -- scientist uniform: gem magnet (build 110: 7, gems are beside the road now)
				for _, gem in gems do
					if gem.back == 0 and math.abs(pos.X - gem.at.X) < reach and math.abs(pos.Z - gem.at.Z) < reach then
						gem.back = now + 60
						gem.part.Transparency = 1
						ping(gem.at)
						local total = (plr:GetAttribute("Gems") or 0) + 1
						plr:SetAttribute("Gems", total)
						if total % 10 == 0 then
							tickets(plr).Value += 1
							plr:SetAttribute("Coach", total .. " gems! " .. total .. " / 10 = " .. math.floor(total / 10) .. " tickets earned from gems so far. +1 ticket.")
						elseif total == 1 then
							plr:SetAttribute("Coach", "A Genius Gem! They are on every main street. Every 10 gems is 1 ticket.")
						end
					end
				end
			end
		end
	end
end)

-- ---------- Super Builds (build 68) ----------
-- Spend gems to build a landmark, brick by brick, the way open-city brick games do. Three sites
-- stand in a row on the north side of North Street. Stand on a site's pad with enough gems and
-- it builds itself for everyone on the server. The message does the subtraction.
local SITE_Z = 72
local function piece(parent, size, pos, color, material, shape)
	local p = Instance.new("Part")
	p.Name = "Brick"
	p.Anchored = true
	p.CanCollide = false -- solid only once built
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Transparency = 1
	p.Parent = parent
	return p
end

local WHITE = Color3.fromRGB(248, 250, 252)
local STONE = Color3.fromRGB(148, 163, 184)
local WATER = Color3.fromRGB(56, 189, 248)
local GOLD = Color3.fromRGB(250, 204, 21)
local PINK = Color3.fromRGB(244, 114, 182)

local SITES = {
	{
		name = "GENIUS FOUNTAIN", cost = 20, x = -62,
		make = function(model, at)
			piece(model, Vector3.new(1.2, 12, 12), at + Vector3.new(0, 0.6, 0), STONE, nil, Enum.PartType.Cylinder).CFrame = CFrame.new(at + Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, 0, math.rad(90))
			piece(model, Vector3.new(0.4, 10.6, 10.6), at + Vector3.new(0, 1.3, 0), WATER, Enum.Material.Neon, Enum.PartType.Cylinder).CFrame = CFrame.new(at + Vector3.new(0, 1.3, 0)) * CFrame.Angles(0, 0, math.rad(90))
			piece(model, Vector3.new(1.6, 6, 1.6), at + Vector3.new(0, 4, 0), STONE)
			piece(model, Vector3.new(0.8, 5, 5), at + Vector3.new(0, 7.2, 0), STONE, nil, Enum.PartType.Cylinder).CFrame = CFrame.new(at + Vector3.new(0, 7.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			for i = 0, 5 do
				local a = i * math.pi / 3
				piece(model, Vector3.new(1, 1, 1), at + Vector3.new(math.cos(a) * 2.6, 6, math.sin(a) * 2.6), WATER, Enum.Material.Neon, Enum.PartType.Ball)
			end
			piece(model, Vector3.new(1.6, 1.6, 1.6), at + Vector3.new(0, 8.6, 0), GOLD, Enum.Material.Neon, Enum.PartType.Ball)
		end,
	},
	{
		name = "CLOCK TOWER", cost = 40, x = -45,
		make = function(model, at)
			for level = 0, 4 do
				piece(model, Vector3.new(6 - level * 0.4, 4, 6 - level * 0.4), at + Vector3.new(0, 2 + level * 4, 0), if level % 2 == 0 then Color3.fromRGB(180, 83, 9) else Color3.fromRGB(217, 119, 6), Enum.Material.Brick)
			end
			for _, z in { -2.3, 2.3 } do
				piece(model, Vector3.new(3.6, 3.6, 0.3), at + Vector3.new(0, 17.6, z), WHITE)
				piece(model, Vector3.new(0.3, 1.5, 0.35), at + Vector3.new(0, 18.2, z * 1.02), Color3.fromRGB(15, 23, 42))
				piece(model, Vector3.new(1.1, 0.3, 0.35), at + Vector3.new(0.5, 17.6, z * 1.02), Color3.fromRGB(15, 23, 42))
			end
			piece(model, Vector3.new(5.6, 0.6, 5.6), at + Vector3.new(0, 20.3, 0), STONE)
			piece(model, Vector3.new(2, 3, 2), at + Vector3.new(0, 22, 0), GOLD, Enum.Material.Neon)
		end,
	},
	{
		name = "GIANT BRAIN", cost = 60, x = -28,
		make = function(model, at)
			piece(model, Vector3.new(5, 2, 5), at + Vector3.new(0, 1, 0), STONE)
			piece(model, Vector3.new(3, 1.6, 3), at + Vector3.new(0, 2.8, 0), STONE)
			for _, off in { { -1.9, 0, 0 }, { 1.9, 0, 0 }, { -1.6, 1.4, 1 }, { 1.6, 1.4, 1 }, { -1.6, 1.4, -1 }, { 1.6, 1.4, -1 }, { -1.7, -0.2, 1.8 }, { 1.7, -0.2, 1.8 }, { -1.7, -0.2, -1.8 }, { 1.7, -0.2, -1.8 } } do
				piece(model, Vector3.new(3.4, 3.4, 3.4), at + Vector3.new(off[1], 6.6 + off[2], off[3]), PINK, nil, Enum.PartType.Ball)
			end
			piece(model, Vector3.new(0.3, 5, 6.4), at + Vector3.new(0, 7, 0), Color3.fromRGB(190, 24, 93))
			piece(model, Vector3.new(1.2, 1.2, 1.2), at + Vector3.new(0, 10.4, 0), GOLD, Enum.Material.Neon, Enum.PartType.Ball)
		end,
	},
}

for _, site in SITES do
	local at = Vector3.new(site.x, GROUND - 0.6, SITE_Z)
	local model = Instance.new("Model")
	model.Name = site.name
	model.Parent = folder
	site.make(model, at)
	local pad = Instance.new("Part")
	pad.Name = "SuperBuildPad"
	pad.Anchored = true
	pad.CanCollide = false
	pad.Size = Vector3.new(6, 0.3, 6)
	pad.Position = Vector3.new(site.x, GROUND + 0.2, SITE_Z - 8)
	pad.Color = GOLD
	pad.Material = Enum.Material.Neon
	pad.Parent = folder
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(240, 60)
	gui.StudsOffset = Vector3.new(0, 5, 0)
	gui.MaxDistance = 140
	gui.Parent = pad
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = GOLD
	label.TextStrokeTransparency = 0
	label.Text = "SUPER BUILD: " .. site.name .. "  " .. site.cost .. " gems"
	label.Parent = gui
	site.pad = pad
	site.label = label
	site.model = model
	site.built = false
	site.told = {}
end

local function spendable(plr: Player): number
	return (plr:GetAttribute("Gems") or 0) - (plr:GetAttribute("GemsSpent") or 0)
end

local function build(site, plr: Player)
	site.built = true
	local had = spendable(plr)
	plr:SetAttribute("GemsSpent", (plr:GetAttribute("GemsSpent") or 0) + site.cost)
	tickets(plr).Value += 3
	plr:SetAttribute("Coach", "SUPER BUILD! " .. had .. " gems - " .. site.cost .. " = " .. (had - site.cost) .. " left. +3 tickets. Watch it build!")
	site.pad.Transparency = 1
	site.label.Text = site.name .. "  built by " .. plr.DisplayName
	task.spawn(function()
		local bricks = site.model:GetChildren()
		for _, brick in bricks do
			if brick:IsA("BasePart") then
				brick.Transparency = 0
				brick.CanCollide = true
				ping(brick.Position)
				task.wait(4 / #bricks)
			end
		end
	end)
end

task.spawn(function()
	while true do
		task.wait(0.4)
		local now = os.clock()
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				for _, site in SITES do
					if not site.built and math.abs(root.Position.X - site.pad.Position.X) < 4 and math.abs(root.Position.Z - site.pad.Position.Z) < 4 then
						local have = spendable(plr)
						if have >= site.cost then
							build(site, plr)
						elseif (site.told[plr] or 0) < now then
							site.told[plr] = now + 8
							plr:SetAttribute("Coach", site.name .. " costs " .. site.cost .. " gems. You have " .. have .. ". " .. site.cost .. " - " .. have .. " = " .. (site.cost - have) .. " more to collect on the streets.")
						end
					end
				end
			end
		end
	end
end)
