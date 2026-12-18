-- AppPort.server.luau
-- Best parts of the Becoming Genius web app, adapted for Roblox.
-- Adaptive levels, missed-question review, coach tips, and ticket rewards from learning.

local Players = game:GetService("Players")
local AppPort = {}

-- Main may create AppData first (with saved Tickets/Level), so add each missing value separately.
local DEFAULTS = { Level = 1, CorrectStreak = 0, Misses = 0, Tickets = 0 }

local function getData(plr)
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	for name, default in DEFAULTS do
		if not d:FindFirstChild(name) then
			local v = Instance.new("IntValue")
			v.Name = name
			v.Value = default
			v.Parent = d
		end
	end
	return d
end

function AppPort.onAnswer(plr, correct, _subject)
	local d = getData(plr)
	local streak = d:FindFirstChild("CorrectStreak")
	local level = d:FindFirstChild("Level")
	local misses = d:FindFirstChild("Misses")
	local tickets = d:FindFirstChild("Tickets")

	if correct then
		streak.Value += 1
		if streak.Value >= 3 then
			level.Value += 1
			streak.Value = 0
			plr:SetAttribute("Coach", "Level up! You are getting stronger.")
		end
		tickets.Value += 1
		plr:SetAttribute("LastFact", "You earned a ticket by learning.")
	else
		streak.Value = 0
		misses.Value += 1
		if level.Value > 1 then
			level.Value -= 1
		end
		plr:SetAttribute("Coach", "Missed that one. It will come back so you can fix it.")
	end

	-- Coach tip based on pace
	local timeAttr = plr:GetAttribute("LastAnswerTime")
	if timeAttr and timeAttr < 3 and not correct then
		plr:SetAttribute("Coach", "Slow down a little. Read the whole question first.")
	elseif timeAttr and timeAttr > 8 and correct then
		plr:SetAttribute("Coach", "Careful thinking pays off!")
	end
end

function AppPort.suggestNext(plr)
	local d = getData(plr)
	local misses = d:FindFirstChild("Misses")
	if misses and misses.Value >= 2 then
		return "Review your misses"
	end
	return "Try a new subject"
end

-- Simple daily mission path
function AppPort.dailyMission(plr)
	plr:SetAttribute("Mission", "Answer 5 questions today to unlock a bonus.")
end

Players.PlayerAdded:Connect(function(plr)
	getData(plr)
	AppPort.dailyMission(plr)
end)

-- Main fires this after every quiz answer, so learning earns tickets.
task.spawn(function()
	local answered = game:GetService("ServerStorage"):WaitForChild("QuizAnswered")
	answered.Event:Connect(function(plr, correct, subject)
		if plr.Parent then
			AppPort.onAnswer(plr, correct, subject)
		end
	end)
end)

return AppPort
