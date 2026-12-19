-- ScreenButton.client.luau
-- Standing on a pad shows one big button at the bottom of the screen.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local Hud = require(script.Parent:WaitForChild("Hud"))

local gui = Instance.new("ScreenGui")
gui.Name = "ScreenButton"
gui.ResetOnSpawn = false
gui.DisplayOrder = 12
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "Action"
button.AnchorPoint = Vector2.new(0.5, 1)
button.Position = UDim2.new(0.5, 0, 1, -104)
button.Size = UDim2.new(0.84, 0, 0, 52)
button.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
button.TextColor3 = Color3.fromRGB(30, 27, 75)
button.Font = Enum.Font.FredokaOne
button.TextSize = 26
button.Text = ""
button.Visible = false
button.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = button

local action = ""
local lastFire = 0
local panelOn = false
local offSince: number? = nil

Hud.listen(function(blocked)
	panelOn = blocked
end)

local function padUnder(): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -8, 0), params)
	local part = hit and hit.Instance
	if part and part:IsA("BasePart") and part:GetAttribute("ScreenButton") then
		return part
	end
	return nil
end

button.Activated:Connect(function()
	if action == "" or os.clock() - lastFire < 0.4 then
		return
	end
	lastFire = os.clock()
	press:FireServer(action)
end)

RunService.Heartbeat:Connect(function()
	local pad = padUnder()
	if not pad then
		button.Visible = false
		action = ""
		if not offSince then
			offSince = os.clock()
		elseif os.clock() - offSince > 2 then
			Hud.close("activity")
			offSince = math.huge
		end
		return
	end
	offSince = nil
	if panelOn then
		button.Visible = false
		return
	end
	local label = pad:GetAttribute("ScreenButton")
	local id = pad:GetAttribute("ScreenAction")
	if type(label) ~= "string" or type(id) ~= "string" or id == "" then
		button.Visible = false
		action = ""
		return
	end
	action = id
	button.Text = label
	button.Visible = true
end)
