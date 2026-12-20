-- Activity.client.luau
-- Career Lab and Genius Shorts screens. The server sends the questions.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent
local answerEv = remotes:WaitForChild("ActivityAnswer") :: RemoteEvent
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local Hud = require(script.Parent:WaitForChild("Hud"))

local NAVY = Color3.fromRGB(30, 27, 75)
local GOLD = Color3.fromRGB(250, 204, 21)

local gui = Instance.new("ScreenGui")
gui.Name = "Activity"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.44)
frame.Size = UDim2.new(0.92, 0, 0.62, 0)
frame.BackgroundColor3 = NAVY
frame.Visible = false
frame.ClipsDescendants = true
frame.Parent = gui
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 64)
header.BackgroundColor3 = Color3.fromRGB(88, 28, 135)
header.BorderSizePixel = 0
header.Parent = frame
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, -20, 0, 48)
title.Position = UDim2.new(0, 10, 0, 8)
title.Parent = header
title.Font = Enum.Font.FredokaOne
title.TextSize = 26
title.TextColor3 = GOLD
title.TextWrapped = true
title.Text = ""

local body = Instance.new("TextLabel")
body.BackgroundTransparency = 1
body.Size = UDim2.new(1, -24, 0, 100)
body.Position = UDim2.new(0, 12, 0, 72)
body.Font = Enum.Font.Gotham
body.TextSize = 18
body.TextColor3 = Color3.new(1, 1, 1)
body.TextWrapped = true
body.TextYAlignment = Enum.TextYAlignment.Top
body.TextXAlignment = Enum.TextXAlignment.Left
body.Text = ""
body.Parent = frame

local list = Instance.new("Frame")
list.BackgroundTransparency = 1
list.Position = UDim2.new(0, 12, 0, 188)
list.Size = UDim2.new(1, -24, 1, -212)
list.Parent = frame
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = list

local function clearList()
	for _, child in list:GetChildren() do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
end

local function addButton(text: string, callback: () -> ())
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 44)
	b.BackgroundColor3 = GOLD
	b.TextColor3 = NAVY
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 18
	b.TextWrapped = true
	b.Text = text
	b.Parent = list
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = b
	local readyAt = os.clock() + 0.45
	b.Activated:Connect(function()
		if os.clock() < readyAt then
			return
		end
		callback()
	end)
end

local function hide()
	frame.Visible = false
	Hud.set("activity", false)
end

Hud.bind("activity", hide)

openEv.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then
		return
	end
	clearList()
	title.Text = tostring(data.title or "Genius Shorts")
	body.Text = tostring(data.body or "")
	if data.kind == "read" then
		body.TextSize = 28
		body.TextYAlignment = Enum.TextYAlignment.Center
	else
		body.TextSize = 18
		body.TextYAlignment = Enum.TextYAlignment.Top
	end
	Hud.claim("activity")
	frame.Visible = true
	if data.kind == "menu" and type(data.items) == "table" then
		for _, item in data.items do
			if type(item) == "table" and type(item.action) == "string" then
				local action = item.action
				addButton(tostring(item.label or "Open"), function()
					press:FireServer(action)
					if string.sub(action, 1, 3) == "go:" then
						hide() -- build 85: travel choices (subway) close the panel
					end
				end)
			end
		end
	elseif data.kind == "ask" and type(data.choices) == "table" then
		local token = data.token
		for _, choice in data.choices do
			if type(choice) == "string" then
				addButton(choice, function()
					answerEv:FireServer(token, choice)
					hide()
				end)
			end
		end
	elseif data.kind == "read" and type(data.action) == "string" then
		local action = data.action
		addButton(tostring(data.button or "Next"), function()
			press:FireServer(action)
			if string.sub(action, 1, 6) == "skygo:" then
				hide()
			end
		end)
	end
	addButton("Close", hide)
end)
