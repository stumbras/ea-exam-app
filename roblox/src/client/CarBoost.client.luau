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

-- build 110: speedometer above the boost button (owner: "real nice driving game features").
-- The server sends CarSpeed in studs per second; 1 stud is about a foot, so mph = studs/s x 0.68.
local speedo = Instance.new("TextLabel")
speedo.Name = "Speedometer"
speedo.AnchorPoint = Vector2.new(1, 1)
speedo.Position = UDim2.new(1, -112, 1, -232)
speedo.Size = UDim2.fromOffset(112, 44)
speedo.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
speedo.BackgroundTransparency = 0.2
speedo.TextColor3 = Color3.new(1, 1, 1)
speedo.Font = Enum.Font.FredokaOne
speedo.TextScaled = true
speedo.Text = "0 mph"
speedo.Visible = false
speedo.Parent = gui
local speedoCorner = Instance.new("UICorner")
speedoCorner.CornerRadius = UDim.new(0, 12)
speedoCorner.Parent = speedo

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
	speedo.Visible = on
	if on then
		local mph = math.floor((player:GetAttribute("CarSpeed") or 0) * 0.68 + 0.5)
		speedo.Text = mph .. " mph"
		speedo.TextColor3 = if mph >= 50 then Color3.fromRGB(255, 190, 90) else Color3.new(1, 1, 1)
		local n = player:GetAttribute("BoostCharges") or 3
		button.Text = "🚀 BOOST " .. string.rep("●", n) .. string.rep("○", 3 - n)
		button.BackgroundTransparency = if n > 0 then 0 else 0.5
	end
end)
