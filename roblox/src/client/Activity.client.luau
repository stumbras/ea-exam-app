-- Activity.client.luau
-- Career Lab and Genius Shorts screens. The server sends the questions.

local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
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
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.Size = UDim2.new(0.92, 0, 0.9, 0) -- build 91: taller; the choices scroll (Mac play test: only 1 of 4 answers showed)
frame.BackgroundColor3 = NAVY
frame.Visible = false
frame.ClipsDescendants = true
frame.Parent = gui
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(88, 28, 135)
header.BorderSizePixel = 0
header.Parent = frame
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, -70, 0, 40)
title.Position = UDim2.new(0, 10, 0, 4)
title.Parent = header
title.Font = Enum.Font.FredokaOne
title.TextScaled = true
title.TextXAlignment = Enum.TextXAlignment.Left
local titleMax = Instance.new("UITextSizeConstraint")
titleMax.MaxTextSize = 26
titleMax.Parent = title
title.TextColor3 = GOLD
title.TextWrapped = true
title.Text = ""

local body = Instance.new("TextLabel")
body.BackgroundTransparency = 1
body.Size = UDim2.new(1, -24, 0.28, 0)
body.Position = UDim2.new(0, 12, 0, 54)
body.Font = Enum.Font.Gotham
body.TextScaled = true -- shrinks to fit short screens
local bodyMax = Instance.new("UITextSizeConstraint")
bodyMax.MaxTextSize = 18
bodyMax.Parent = body
body.TextColor3 = Color3.new(1, 1, 1)
body.TextWrapped = true
body.TextYAlignment = Enum.TextYAlignment.Top
body.TextXAlignment = Enum.TextXAlignment.Left
body.Text = ""
body.Parent = frame

local list = Instance.new("ScrollingFrame") -- build 91: scrolls, so every choice and Close can be reached
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.Position = UDim2.new(0, 12, 0.28, 62)
list.Size = UDim2.new(1, -24, 0.72, -70)
list.ScrollBarThickness = 10
list.ScrollBarImageColor3 = GOLD
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.ScrollingDirection = Enum.ScrollingDirection.Y
list.Parent = frame
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = list

-- build 125: number keys pick a choice on a computer (1 = first button), shown on the buttons
local choices: { () -> () } = {}
local function clearList()
	table.clear(choices)
	for _, child in list:GetChildren() do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
end

local function addButton(text: string, callback: () -> ())
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -14, 0, 42)
	b.BackgroundColor3 = GOLD
	b.TextColor3 = NAVY
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 18
	b.TextWrapped = true
	local n = #choices + 1
	b.Text = if UserInputService.KeyboardEnabled and n <= 9 then "[" .. n .. "]  " .. text else text
	b.Parent = list
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = b
	local readyAt = os.clock() + 0.45
	local function fire()
		if os.clock() < readyAt then
			return
		end
		callback()
	end
	b.Activated:Connect(fire)
	table.insert(choices, fire)
end

local function hide()
	frame.Visible = false
	Hud.set("activity", false)
end

Hud.bind("activity", hide)

-- Close button always visible in the header
local closeX = Instance.new("TextButton")
closeX.AnchorPoint = Vector2.new(1, 0)
closeX.Position = UDim2.new(1, -8, 0, 6)
closeX.Size = UDim2.fromOffset(52, 36)
closeX.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
closeX.TextColor3 = Color3.new(1, 1, 1)
closeX.Font = Enum.Font.FredokaOne
closeX.TextSize = 22
closeX.Text = "X" -- build 119: FredokaOne has no ✕ glyph, the button showed blank
closeX.Parent = header
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 10)
closeCorner.Parent = closeX
closeX.Activated:Connect(hide)

-- build 99: the question area is only as tall as its text, so the answers start right under
-- it (Mac play test: about 90 px of empty space above the answers on every short question).
local reading = false
local FULL = UDim2.new(0.92, 0, 0.9, 0)
local function layoutBody()
	-- build 125: menus are only as tall as their buttons (Mac play test: the airport and bus menus
	-- had half a screen of empty navy under 4 buttons); long lists still scroll inside 90%.
	local h = math.floor(gui.AbsoluteSize.Y * 0.9)
	if reading or h <= 0 then
		if frame.Size ~= FULL then
			frame.Size = FULL
		end
		body.Size = UDim2.new(1, -24, if reading then 0.6 else 0.28, 0)
		list.Position = UDim2.new(0, 12, if reading then 0.6 else 0.28, 62)
		list.Size = UDim2.new(1, -24, if reading then 0.4 else 0.72, -70)
		return
	end
	local width = math.max(frame.AbsoluteSize.X - 24, 50)
	local need = TextService:GetTextSize(body.Text, bodyMax.MaxTextSize, body.Font, Vector2.new(width, 10000)).Y
	local bodyH = math.clamp(need + 4, 22, math.floor(h * 0.28))
	body.Size = UDim2.new(1, -24, 0, bodyH)
	local top = 54 + bodyH + 8
	list.Position = UDim2.new(0, 12, 0, top)
	list.Size = UDim2.new(1, -24, 1, -(top + 8))
	local want = math.min(h, top + layout.AbsoluteContentSize.Y + 18)
	if math.abs(frame.AbsoluteSize.Y - want) > 1 then
		frame.Size = UDim2.new(0.92, 0, 0, want)
	end
end
frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutBody)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(layoutBody)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutBody)

local KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine }
UserInputService.InputBegan:Connect(function(io, processed)
	if processed or not frame.Visible then
		return
	end
	local n = table.find(KEYS, io.KeyCode)
	if n and choices[n] then
		choices[n]()
	end
end)

-- build 125: after picking a bus or train stop the panel closes, so the top line counts down to
-- the ride ("about 35 seconds" in the menu used to be the only hint, and it never changed).
local waitToken = 0
local function countdown(kind: string, seconds: number)
	waitToken += 1
	local mine = waitToken
	task.spawn(function()
		for left = seconds, 1, -1 do
			if mine ~= waitToken or player:GetAttribute("OnTrain") then
				return
			end
			player:SetAttribute("FlashText", kind .. " in about " .. left .. " s · wait at the yellow spot")
			task.wait(1)
		end
	end)
end

-- build 119 (Mac play test): picking a train stop, bus stop or flight, or sending the pet on
-- fetch / find treasure / agility, left the menu open over the ride or the pet's run.
local CLOSE_PREFIXES = { "go:", "train:go", "bus:go", "fly:", "pet:fetch", "pet:find", "pet:agility", "pet:route" }
local function closesPanel(action: string): boolean
	for _, pre in CLOSE_PREFIXES do
		if string.sub(action, 1, #pre) == pre then
			return true
		end
	end
	return false
end

openEv.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then
		return
	end
	-- build 99: the same panel sent again while open (Ticket Shop after a buy) keeps its scroll
	-- place (Mac play test: the shop list jumped back to the top after every buy)
	local newTitle = tostring(data.title or "Genius Shorts")
	local keepScroll = frame.Visible and title.Text == newTitle and data.kind == "menu"
	local oldCanvas = list.CanvasPosition
	clearList()
	title.Text = newTitle
	body.Text = tostring(data.body or "")
	reading = data.kind == "read"
	bodyMax.MaxTextSize = if reading then 26 else 18
	body.TextYAlignment = if reading then Enum.TextYAlignment.Center else Enum.TextYAlignment.Top
	layoutBody()
	list.CanvasPosition = Vector2.zero
	if keepScroll then
		task.defer(function()
			list.CanvasPosition = oldCanvas
		end)
	end
	Hud.claim("activity")
	frame.Visible = true
	if data.kind == "menu" and type(data.items) == "table" then
		for _, item in data.items do
			if type(item) == "table" and type(item.action) == "string" then
				local action = item.action
				local label = tostring(item.label or "Open")
				local waitText = body.Text
				addButton(label, function()
					press:FireServer(action)
					if closesPanel(action) then
						hide() -- build 85/119: travel and pet-outing choices close the panel
						-- build 125: say what was picked, since the panel is gone
						local secs = tonumber(string.match(waitText, "about (%d+) sec"))
						if secs and string.sub(action, 1, 6) == "bus:go" then
							countdown("🚌 Bus", secs)
						elseif secs and string.sub(action, 1, 8) == "train:go" then
							countdown("🚆 Train", secs)
						else
							player:SetAttribute("FlashText", "✅ " .. label)
						end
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
