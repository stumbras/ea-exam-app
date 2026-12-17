-- SoloMultiFun.server.luau
-- Makes single-player and multiplayer both feel good.
-- Solo: auto-bots, clear practice goals, personal bests.
-- Multi: shared events, team bonus, visible other players.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SoloMultiFun = {}

local function isSolo()
	return #Players:GetPlayers() == 1
end

function SoloMultiFun.setupSolo(plr)
	-- Auto-add bots for solo so battles feel alive
	task.delay(5, function()
		if isSolo() and plr.Parent then
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local addBots = remotes and remotes:FindFirstChild("AddBots")
			if addBots then
				addBots:FireServer(2)
			end
			plr:SetAttribute("SoloMode", true)
			plr:SetAttribute("SoloTip", "Practice vs bots. Beat your best!")
		end
	end)
end

function SoloMultiFun.teamBonus()
	-- When 2+ real players are on the island, give a small shared XP pulse
	task.spawn(function()
		while true do
			task.wait(30)
			local real = {}
			for _, p in Players:GetPlayers() do
				if p and not p:GetAttribute("IsBot") then
					table.insert(real, p)
				end
			end
			if #real >= 2 then
				for _, p in real do
					local ls = p:FindFirstChild("leaderstats")
					if ls and ls:FindFirstChild("XP") then
						ls.XP.Value += 2
					end
					p:SetAttribute("TeamPulse", true)
				end
			end
		end
	end)
end

function SoloMultiFun.personalBest(plr, score)
	local best = plr:GetAttribute("BestBattle") or 0
	if score > best then
		plr:SetAttribute("BestBattle", score)
		plr:SetAttribute("NewBest", true)
	end
end

Players.PlayerAdded:Connect(function(plr)
	SoloMultiFun.setupSolo(plr)
end)

SoloMultiFun.teamBonus()

-- Simple shared event every few minutes
task.spawn(function()
	while true do
		task.wait(90)
		for _, p in Players:GetPlayers() do
			p:SetAttribute("SharedEvent", "Double XP for 20 seconds!")
		end
		task.wait(20)
		for _, p in Players:GetPlayers() do
			p:SetAttribute("SharedEvent", nil)
		end
	end
end)

return SoloMultiFun
