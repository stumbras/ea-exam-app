-- FightArena.server.luau
-- Super fun fighting game.
-- Punch bots, dodge, and win rounds for XP and tickets.
-- Ties into the learning loop.

local Players = game:GetService("Players")
local FightArena = {}

local ServerStorage = game:GetService("ServerStorage")

-- Tickets live in AppData (same as AppPort/RewardTheater); XP goes through Main's AwardXP.
local function getTickets(plr)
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

local lastHit = {}

function FightArena.spawnBot(pos)
	local bot = Instance.new("Model")
	bot.Name = "FightBot"
	local torso = Instance.new("Part")
	torso.Name = "Torso"
	torso.Size = Vector3.new(2, 3, 1)
	torso.Position = pos
	torso.Color = Color3.fromRGB(220, 50, 50)
	torso.Anchored = false
	torso.Parent = bot
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.5, 1.5, 1.5)
	head.Position = pos + Vector3.new(0, 2.2, 0)
	head.Color = Color3.fromRGB(170, 175, 185) -- metal robot head
	head.Material = Enum.Material.Metal
	head.Parent = bot
	-- Glowing eye strip so the bots read clearly as robots, not people.
	local eyes = Instance.new("Part")
	eyes.Name = "Eyes"
	eyes.Size = Vector3.new(1.2, 0.3, 0.1)
	eyes.CFrame = head.CFrame * CFrame.new(0, 0.15, -0.8)
	eyes.Color = Color3.fromRGB(80, 220, 255)
	eyes.Material = Enum.Material.Neon
	eyes.CanCollide = false
	eyes.Massless = true
	eyes.Parent = bot
	local eyeWeld = Instance.new("WeldConstraint")
	eyeWeld.Part0 = head
	eyeWeld.Part1 = eyes
	eyeWeld.Parent = eyes
	local weld = Instance.new("WeldConstraint")
	weld.Parent = head
	weld.Part0 = torso
	weld.Part1 = head
	bot.PrimaryPart = torso
	bot.Parent = workspace
	-- Bump into a bot to "punch" it (the old floor-touch check almost never fired).
	torso.Touched:Connect(function(hit)
		local plr = Players:GetPlayerFromCharacter(hit.Parent)
		if plr then
			FightArena.onHit(plr, bot)
		end
	end)
	return bot
end

function FightArena.onHit(plr, bot)
	if lastHit[plr] and os.clock() - lastHit[plr] < 1.5 then return end
	lastHit[plr] = os.clock()
	local award = ServerStorage:FindFirstChild("AwardXP")
	if award then
		award:Fire(plr, 10)
	end
	getTickets(plr).Value += 1
	plr:SetAttribute("Coach", "Nice hit! +10 XP and a ticket.")
	if bot and bot.Parent then
		bot:Destroy()
		FightArena.spawnBot(Vector3.new(math.random(-15, 15), 3, 150 + math.random(-10, 10)))
	end
end

function FightArena.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "FightArena"
	zone.Parent = parent

	local floor = Instance.new("Part")
	floor.Name = "ArenaFloor"
	floor.Size = Vector3.new(40, 1, 40)
	floor.Position = Vector3.new(0, 1, 150)
	floor.Anchored = true
	floor.Color = Color3.fromRGB(40, 40, 50)
	floor.Material = Enum.Material.DiamondPlate
	floor.Parent = zone

	local sign = Instance.new("Part")
	sign.Name = "ArenaSign"
	sign.Size = Vector3.new(12, 4, 1)
	sign.Position = Vector3.new(0, 4, 128)
	sign.Anchored = true
	sign.Color = Color3.fromRGB(30, 30, 40)
	sign.Parent = zone

	local sg = Instance.new("SurfaceGui")
	sg.Parent = sign
	local label = Instance.new("TextLabel")
	label.Parent = sg
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "🥊 Fight Arena\nPunch the red bots!"
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.fromRGB(255, 80, 80)

	-- Spawn a few bots
	for i = 1, 3 do
		FightArena.spawnBot(Vector3.new(-10 + i * 8, 3, 150))
	end

	return zone
end

FightArena.build(workspace)

return FightArena
