-- Retention.server.luau
-- Lessons from top Roblox games applied:
-- 1. Fun in first 30 seconds
-- 2. Early reward
-- 3. Clear next goal
-- 4. Daily reason to return

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DailyBonus = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DailyBonus"))

local Retention = {}

-- Main sets GeniusLevel once the profile is loaded; then AwardXP can add to it.
local function award(plr, amount)
	for _ = 1, 20 do
		if plr:GetAttribute("GeniusLevel") ~= nil then break end
		task.wait(0.5)
	end
	local ev = ServerStorage:FindFirstChild("AwardXP")
	if ev and plr.Parent then
		ev:Fire(plr, amount)
	end
end

local function giveWelcome(plr)
	task.delay(2, function()
		if not plr.Parent then return end
		award(plr, 5)
		-- Soft toast via attribute the client can read
		plr:SetAttribute("WelcomeBonus", 5)
	end)
end

-- BonusDay and LoginStreak come from the saved profile (Main restores them, then sets ProfileLoaded),
-- so the bonus must wait for the profile or it would be given again every session.
local function dailyLogin(plr)
	for _ = 1, 60 do
		if plr:GetAttribute("ProfileLoaded") or not plr.Parent then break end
		task.wait(0.5)
	end
	if not (plr.Parent and plr:GetAttribute("ProfileLoaded")) then return end
	local today = DailyBonus.day(os.time())
	local streak, bonus = DailyBonus.claim(plr:GetAttribute("BonusDay") or 0, today, plr:GetAttribute("LoginStreak") or 0)
	if not streak then return end
	plr:SetAttribute("BonusDay", today)
	plr:SetAttribute("LoginStreak", streak)
	award(plr, bonus)
	plr:SetAttribute("DailyBonus", bonus)
end

local function onJoin(plr)
	giveWelcome(plr)
	task.spawn(dailyLogin, plr)
end
Players.PlayerAdded:Connect(onJoin)
-- In Studio the player can join before this script runs.
for _, plr in Players:GetPlayers() do
	task.spawn(onJoin, plr)
end

-- Clear goal marker near spawn
local marker = Instance.new("Part")
marker.Name = "FirstGoal"
marker.Size = Vector3.new(6, 1, 6)
marker.Position = Vector3.new(0, 1.5, 12)
marker.Anchored = true
marker.Color = Color3.fromRGB(34, 197, 94)
marker.Material = Enum.Material.Neon
marker.Parent = workspace

local gui = Instance.new("BillboardGui")
gui.Size = UDim2.fromOffset(180, 50)
gui.StudsOffset = Vector3.new(0, 3, 0)
gui.Parent = marker
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = "👉 Step here to start"
label.TextScaled = true
label.Font = Enum.Font.FredokaOne
label.TextColor3 = Color3.new(1, 1, 1)
label.Parent = gui

marker.Touched:Connect(function(hit)
	local plr = Players:GetPlayerFromCharacter(hit.Parent)
	if plr then
		plr:SetAttribute("FirstGoalDone", true)
		marker.Transparency = 0.6
	end
end)

return Retention
