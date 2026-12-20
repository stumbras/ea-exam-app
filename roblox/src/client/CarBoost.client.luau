-- CarBoost.client.luau (build 79)
-- Rocket Boost button while you drive a city car (or Shift / B on a keyboard). The server
-- (CityCars.server.luau) fires the thrusters: a burst of speed and a hop into the air.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Hud = require(script.Parent:WaitForChild("Hud"))

local player = Players.LocalPlayer
local boostEv = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CarBoost") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "CarBoost"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 6
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "Boost"
button.AnchorPoint = Vector2.new(1, 1)
button.Position = UDim2.new(1, -112, 1, -166) -- above the Punch/Kick/Wave column
button.Size = UDim2.fromOffset(112, 60)
button.BackgroundColor3 = Color3.fromRGB(249, 115, 22)
button.TextColor3 = Color3.new(1, 1, 1)
button.Font = Enum.Font.FredokaOne
button.TextScaled = true
button.Text = "🚀 BOOST"
button.Visible = false
button.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = button
local stroke = Instance.new("UIStroke")
stroke.Thickness = 3
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Color = Color3.fromRGB(253, 224, 71)
stroke.Parent = button

local blocked = false
Hud.listen(function(b)
	blocked = b
end)

local function driving(): boolean
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	return seat ~= nil and seat:IsA("VehicleSeat") and seat.Name == "DriverSeat" and seat:IsDescendantOf(workspace:FindFirstChild("CityCars") or workspace)
end

local function boost()
	if driving() then
		boostEv:FireServer()
	end
end

button.Activated:Connect(boost)
UserInputService.InputBegan:Connect(function(input, typing)
	if typing then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.B then
		boost()
	end
end)

RunService.Heartbeat:Connect(function()
	local on = driving() and not blocked
	button.Visible = on
	if on then
		local n = player:GetAttribute("BoostCharges") or 3
		button.Text = "🚀 BOOST " .. string.rep("●", n) .. string.rep("○", 3 - n)
		button.BackgroundTransparency = if n > 0 then 0 else 0.5
	end
end)
