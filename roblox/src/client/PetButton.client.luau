-- PetButton.client.luau (build 107)
-- The 🐾 button (or the P key) opens your pet's command menu (Pets.server.luau). Left side, about
-- halfway down, clear of the thumbstick and the Punch/Kick/Wave buttons. Hidden while you drive.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local press = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ScreenPress") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "PetButton"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 6
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "Pet"
button.AnchorPoint = Vector2.new(0, 0.5)
button.Position = UDim2.new(0, 12, 0.42, 0)
button.Size = UDim2.fromOffset(58, 58)
button.BackgroundColor3 = Color3.fromRGB(180, 120, 60)
button.TextColor3 = Color3.new(1, 1, 1)
button.Font = Enum.Font.FredokaOne
button.TextScaled = true
button.Text = "🐾"
button.AutoButtonColor = true
button.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = button
local stroke = Instance.new("UIStroke")
stroke.Thickness = 3
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Color = Color3.fromRGB(253, 224, 71)
stroke.Parent = button
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 8)
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingRight = UDim.new(0, 8)
pad.Parent = button

local function open()
	press:FireServer("pet:menu")
end
button.Activated:Connect(open)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.P then
		open()
	end
end)

-- hide while driving (the pet hops out of sight then too)
local function watch(char: Model)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum and hum:IsA("Humanoid") then
		button.Visible = hum.SeatPart == nil
		hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
			button.Visible = hum.SeatPart == nil
		end)
	end
end
if player.Character then
	task.spawn(watch, player.Character)
end
player.CharacterAdded:Connect(watch)
