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
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 2)
label.Size = UDim2.fromOffset(88, 22)
label.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
label.BackgroundTransparency = 0.25
label.Font = Enum.Font.GothamBold
label.TextSize = 14
label.TextColor3 = Color3.fromRGB(250, 204, 21)
label.Text = "v" .. tostring(Build.number)
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = label
