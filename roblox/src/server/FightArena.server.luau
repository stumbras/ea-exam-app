-- FightArena.server.luau
-- Super fun fighting game.
-- Punch bots, dodge, and win rounds for XP and tickets.
-- Ties into the learning loop.

local Players = game:GetService("Players")
local FightArena = {}

local function getStats(plr)
	local ls = plr:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = plr
		local xp = Instance.new("IntValue", ls)
		xp.Name = "XP"
		local tickets = Instance.new("IntValue", ls)
		tickets.Name = "Tickets"
	end
	return ls
end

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
	head.Color = Color3.fromRGB(255, 200, 180)
	head.Parent = bot
	local weld = Instance.new("WeldConstraint", head)
	weld.Part0 = torso
	weld.Part1 = head
	bot.PrimaryPart = torso
	bot.Parent = workspace
	return bot
end

function FightArena.onHit(plr, bot)
	local ls = getStats(plr)
	ls.XP.Value += 10
	ls.Tickets.Value += 1
	plr:SetAttribute("Coach", "Nice hit! +10 XP and a ticket.")
	if bot and bot.Parent then
		bot:Destroy()
		FightArena.spawnBot(Vector3.new(math.random(-15, 15), 3, 100 + math.random(-10, 10)))
	end
end

function FightArena.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "FightArena"
	zone.Parent = parent

	local floor = Instance.new("Part")
	floor.Name = "ArenaFloor"
	floor.Size = Vector3.new(40, 1, 40)
	floor.Position = Vector3.new(0, 1, 100)
	floor.Anchored = true
	floor.Color = Color3.fromRGB(40, 40, 50)
	floor.Material = Enum.Material.DiamondPlate
	floor.Parent = zone

	local sign = Instance.new("Part")
	sign.Name = "ArenaSign"
	sign.Size = Vector3.new(12, 4, 1)
	sign.Position = Vector3.new(0, 4, 80)
	sign.Anchored = true
	sign.Color = Color3.fromRGB(30, 30, 40)
	sign.Parent = zone

	local sg = Instance.new("SurfaceGui", sign)
	local label = Instance.new("TextLabel", sg)
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "🥊 Fight Arena\nPunch the red bots!"
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.fromRGB(255, 80, 80)

	-- Spawn a few bots
	for i = 1, 3 do
		FightArena.spawnBot(Vector3.new(-10 + i * 8, 3, 100))
	end

	-- Hit detection via a simple touch on arena
	floor.Touched:Connect(function(hit)
		local plr = Players:GetPlayerFromCharacter(hit.Parent)
		if plr then
			local char = plr.Character
			if char then
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hrp then
					for _, bot in workspace:GetChildren() do
						if bot.Name == "FightBot" and bot.PrimaryPart then
							local dist = (bot.PrimaryPart.Position - hrp.Position).Magnitude
							if dist < 5 then
								FightArena.onHit(plr, bot)
								break
							end
						end
					end
				end
			end
		end
	end)

	return zone
end

FightArena.build(workspace)

return FightArena
