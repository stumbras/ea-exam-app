-- Version.client.luau
-- The published place version, always visible. Same number as the leaderboard column.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Build = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Build"))

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "GameVersion"
gui.ResetOnSpawn = false
gui.DisplayOrder = 70
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Name = "Version"
-- Build 42: small, bottom right corner, out of the way of every panel title
label.AnchorPoint = Vector2.new(1, 1)
label.Position = UDim2.new(1, -4, 1, -2)
label.Size = UDim2.fromOffset(46, 16)
label.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
label.BackgroundTransparency = 0.25
label.Font = Enum.Font.GothamBold
label.TextSize = 11
label.TextColor3 = Color3.fromRGB(250, 204, 21)
label.Text = "v" .. tostring(Build.number)
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = label

-- Build 41: turn off Roblox's own "self view" window (the avatar face box in the top left).
-- It is a Roblox feature for camera chat, not part of this game, and it covers the screen on phones.
task.spawn(function()
	local StarterGui = game:GetService("StarterGui")
	for _ = 1, 6 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.SelfView, false)
		end)
		if ok then
			break
		end
		task.wait(1)
	end
end)
