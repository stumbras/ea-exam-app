-- Moves.client.luau (build 48)
-- Punch, Kick and Wave buttons (and F, G, H keys). Jump is Roblox's own button.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Hud = require(script.Parent:WaitForChild("Hud"))

local player = Players.LocalPlayer
local moveEv = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Move") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "MovesGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")

local GOLD = Color3.fromRGB(250, 204, 21)
local NAVY = Color3.fromRGB(20, 20, 40)

-- A column just left of Roblox's jump button, bottom right.
local function moveButton(text: string, move: string, fromBottom: number)
	local b = Instance.new("TextButton")
	b.Name = move
	b.AnchorPoint = Vector2.new(1, 1)
	b.Position = UDim2.new(1, -112, 1, -fromBottom)
	b.Size = UDim2.fromOffset(58, 40)
	b.BackgroundColor3 = GOLD
	b.BackgroundTransparency = 0.1
	b.TextColor3 = NAVY
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 15
	b.Text = text
	b.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = b
	b.Activated:Connect(function()
		moveEv:FireServer(move)
	end)
	return b
end

local buttons = {
	moveButton("Punch", "punch", 24),
	moveButton("Kick", "kick", 70),
	moveButton("Wave", "wave", 116),
}

Hud.listen(function(blocked)
	for _, b in buttons do
		b.Visible = not blocked
	end
end)

UserInputService.InputBegan:Connect(function(input, typing)
	if typing then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		moveEv:FireServer("punch")
	elseif input.KeyCode == Enum.KeyCode.G then
		moveEv:FireServer("kick")
	elseif input.KeyCode == Enum.KeyCode.H then
		moveEv:FireServer("wave")
	end
end)

-- Build 52: while you are sitting (driving a car, riding along) the "Drive" prompts hide, and the
-- move buttons hide too so they do not sit on the steering thumb.
local ProximityPromptService = game:GetService("ProximityPromptService")
local function watchSeat(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	ProximityPromptService.Enabled = true
	humanoid.Seated:Connect(function(seated)
		ProximityPromptService.Enabled = not seated
		for _, b in buttons do
			b.Visible = not seated
		end
	end)
end
if player.Character then
	task.spawn(watchSeat, player.Character)
end
player.CharacterAdded:Connect(watchSeat)

