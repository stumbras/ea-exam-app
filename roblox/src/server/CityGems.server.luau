-- CityGems.server.luau (build 67)
-- Genius Gems: collectibles along every main street, the way open-city brick games scatter studs.
-- Drive or run through a gem to collect it. Every 10 gems is 1 ticket, and the message does the
-- division out loud so collecting teaches counting in tens. A gem comes back after 60 seconds.

local Players = game:GetService("Players")

local folder = Instance.new("Folder")
folder.Name = "CityGems"
folder.Parent = workspace

local GROUND = 2
local SPACING = 13
local COLORS = { Color3.fromRGB(34, 211, 238), Color3.fromRGB(250, 204, 21), Color3.fromRGB(244, 114, 182), Color3.fromRGB(74, 222, 128) }

-- Street centre lines { x1, z1, x2, z2 }
local STREETS = {
	{ -141, -58, -141, 60 }, { -141, 60, -85, 60 }, { -85, 54, 0, 54 }, { 20, 70, 98, 70 }, { 98, 70, 98, -116 },
	{ 98, -116, -125, -116 }, { -125, -116, -125, -58 }, { -141, -58, -42, -58 }, { 42, -58, 98, -58 },
	{ -42, -116, -42, -48 }, { 42, -116, 42, -34 }, { -85, 60, -85, 120 },
}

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
		local lane = if count % 2 == 0 then 4 else -4
		local at = a + dir * (i * SPACING) + side * lane + Vector3.new(0, GROUND + 2.4, 0)
		local p = Instance.new("Part")
		p.Name = "Gem"
		p.Anchored = true
		p.CanCollide = false
		p.Size = Vector3.new(1.5, 1.5, 1.5)
		p.CFrame = CFrame.new(at) * CFrame.Angles(math.rad(45), 0, math.rad(45))
		p.Color = COLORS[count % #COLORS + 1]
		p.Material = Enum.Material.Neon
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
				gem.part.Transparency = 0
			end
		end
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local pos = root.Position
				for _, gem in gems do
					if gem.back == 0 and math.abs(pos.X - gem.at.X) < 5 and math.abs(pos.Z - gem.at.Z) < 5 then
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
