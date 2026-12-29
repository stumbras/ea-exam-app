-- CoachToast.client.luau
-- Shows the coach tips that server systems set as player attributes
-- (Coach, Watching, LastFact, EdgeLine, BotTaunt, SharedEvent) and a ticket counter.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundPlayer = require(script.Parent:WaitForChild("SoundPlayer"))

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "CoachToast"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- build 126 (owner: "today's plan blocking screen"): narrower on phones, tap it to close it
local toast = Instance.new("TextButton")
toast.Name = "Toast"
toast.AutoButtonColor = false
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 48) -- build 89: was hidden under the radio bar at the bottom (play test)
toast.Size = UDim2.new(0.46, 0, 0, 46)
toast.BackgroundColor3 = Color3.fromRGB(30, 27, 75)
toast.BackgroundTransparency = 0.1
toast.TextColor3 = Color3.new(1, 1, 1)
toast.Font = Enum.Font.FredokaOne
toast.TextScaled = true
toast.TextWrapped = true
toast.Visible = false
toast.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = toast
local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 12)
pad.PaddingRight = UDim.new(0, 12)
pad.PaddingTop = UDim.new(0, 6)
pad.PaddingBottom = UDim.new(0, 6)
pad.Parent = toast
local maxW = Instance.new("UISizeConstraint")
maxW.MaxSize = Vector2.new(440, 46)
maxW.Parent = toast
local maxT = Instance.new("UITextSizeConstraint")
maxT.MaxTextSize = 20
maxT.Parent = toast

local tickets = Instance.new("TextLabel")
tickets.Name = "Tickets"
tickets.AnchorPoint = Vector2.new(0, 0)
tickets.Position = UDim2.new(0, 16, 0, 64) -- top-left under the Roblox menu, clear of the quiz panel
tickets.Size = UDim2.fromOffset(130, 36)
tickets.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
tickets.TextColor3 = Color3.fromRGB(20, 20, 40)
tickets.Font = Enum.Font.FredokaOne
tickets.TextScaled = true
tickets.Text = "🎟 0"
tickets.Parent = gui
local tcorner = Instance.new("UICorner")
tcorner.CornerRadius = UDim.new(0, 10)
tcorner.Parent = tickets

-- build 119 (owner: "missing genius level counter"): Genius Level chip under the tickets
local level = Instance.new("TextLabel")
level.Name = "GeniusLevel"
level.Position = UDim2.new(0, 16, 0, 104)
level.Size = UDim2.fromOffset(130, 32)
level.BackgroundColor3 = Color3.fromRGB(124, 92, 220)
level.TextColor3 = Color3.new(1, 1, 1)
level.Font = Enum.Font.FredokaOne
level.TextScaled = true
level.Text = "🧠 Lv 0"
level.Parent = gui
local lcorner = Instance.new("UICorner")
lcorner.CornerRadius = UDim.new(0, 10)
lcorner.Parent = level

local showToken = 0
local lastText = ""
local lastAt = 0

toast.Activated:Connect(function()
	showToken += 1
	toast.Visible = false
end)

local function show(text: string)
	-- Skip repeats (systems re-set the same tip every few seconds).
	if text == lastText and os.clock() - lastAt < 20 then
		return
	end
	lastText = text
	lastAt = os.clock()
	SoundPlayer.play("click")
	showToken += 1
	local mine = showToken
	toast.Text = text
	toast.TextTransparency = 0
	toast.BackgroundTransparency = 0.1
	-- build 91: while flying, the Sky Pilot readout sits at the top, so show messages lower
	local pilot = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("SkyPilot")
	local flying = pilot ~= nil and pilot:IsA("ScreenGui") and pilot.Enabled
	toast.Position = UDim2.new(0.5, 0, 0, if flying then 150 else 48)
	toast.Visible = true
	task.delay(math.clamp(#text / 18, 3, 5), function()
		if mine ~= showToken then
			return
		end
		local info = TweenInfo.new(0.5)
		TweenService:Create(toast, info, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		task.delay(0.5, function()
			if mine == showToken then
				toast.Visible = false
			end
		end)
	end)
end

local WATCH = {
	Coach = function(v)
		return v
	end,
	Watching = function(v)
		return "🍿 Now playing: " .. v
	end,
	LastFact = function(v)
		return "💡 " .. v
	end,
	EdgeLine = function(v)
		return v
	end,
	BotTaunt = function(v)
		return "🤖 " .. v
	end,
	SharedEvent = function(v)
		return "🎉 " .. v
	end,
}

for attr, fmt in WATCH do
	player:GetAttributeChangedSignal(attr):Connect(function()
		local v = player:GetAttribute(attr)
		if type(v) == "string" and v ~= "" then
			show(fmt(v))
		end
	end)
end

-- Genius Level: learning levels plus 1 for every 2 real places discovered (Main.server)
do
	local shown: number? = nil
	local function updateLevel()
		local v = player:GetAttribute("GeniusLevel")
		if type(v) ~= "number" then
			return
		end
		level.Text = "🧠 Genius Lv " .. v
		if shown and v > shown then
			show("🧠 GENIUS LEVEL UP! You are now Level " .. v .. ". Keep learning and exploring!")
		end
		shown = v
	end
	player:GetAttributeChangedSignal("GeniusLevel"):Connect(updateLevel)
	updateLevel()
end

-- Ticket counter from AppData.Tickets (created by the server).
task.spawn(function()
	local data = player:WaitForChild("AppData")
	local t = data:WaitForChild("Tickets") :: IntValue
	local function update()
		tickets.Text = "🎟 " .. t.Value
	end
	t.Changed:Connect(update)
	update()
end)
