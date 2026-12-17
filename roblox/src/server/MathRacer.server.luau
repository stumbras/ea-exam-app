-- MathRacer.server.luau
-- Server logic for Math Arena kart speed.
-- Client can later read the streak attribute to move the kart.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MathArena = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MathArena"))

local streaks = {}

local function setSpeed(plr: Player)
	local s = streaks[plr] or 0
	plr:SetAttribute("MathSpeed", MathArena.speed(s))
	plr:SetAttribute("MathStreak", s)
end

Players.PlayerAdded:Connect(function(plr)
	streaks[plr] = 0
	setSpeed(plr)
end)

Players.PlayerRemoving:Connect(function(plr)
	streaks[plr] = nil
end)

-- Exposed for quiz correct/wrong later
local MathRacer = {}

function MathRacer.onAnswer(plr: Player, correct: boolean)
	local s = streaks[plr] or 0
	streaks[plr] = MathArena.onAnswer(s, correct)
	setSpeed(plr)
end

return MathRacer
