-- QuizUI.client.luau (fixed overflow, header overlap, and Study mid-round)
-- Phone-first. ScrollingFrame so Close and buttons never go off-screen.
-- Study button safely exits the current round.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local StartRound = remotes:WaitForChild("StartRound") :: RemoteFunction
local Answer = remotes:WaitForChild("Answer") :: RemoteFunction
local OpenSubject = remotes:WaitForChild("OpenSubject") :: RemoteEvent
local SoundPlayer = require(script.Parent:WaitForChild("SoundPlayer"))

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BecomingGenius"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50
gui.Parent = player:WaitForChild("PlayerGui")
local Hud = require(script.Parent:WaitForChild("Hud"))

local function setPlayerList(visible: boolean)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, visible)
	end)
end


local GOLD = Color3.fromRGB(250, 204, 21)
local NAVY = Color3.fromRGB(30, 27, 75)
local WHITE = Color3.new(1, 1, 1)

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.fromOffset(120, 44)
openBtn.Position = UDim2.new(0, 12, 0, 140) -- build 41: was under the Roblox top bar buttons
openBtn.BackgroundColor3 = GOLD
openBtn.TextColor3 = NAVY
openBtn.Font = Enum.Font.FredokaOne
openBtn.TextScaled = true
openBtn.Text = "📚 Study"
openBtn.ZIndex = 1
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 14)

local frame = Instance.new("Frame")
-- Build 41: a centred card instead of nearly the whole screen, so the world stays visible.
frame.Size = UDim2.fromScale(0.6, 0.8)
frame.Position = UDim2.fromScale(0.2, 0.12)
frame.BackgroundColor3 = NAVY
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 18)
local stroke = Instance.new("UIStroke")
stroke.Color = GOLD
stroke.Thickness = 3
stroke.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -62)
scroll.Position = UDim2.fromOffset(8, 8)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 6
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = frame

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 6)
list.HorizontalAlignment = Enum.HorizontalAlignment.Center
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0.9, 0, 0, 40)
closeBtn.Position = UDim2.new(0.05, 0, 1, -48)
closeBtn.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
closeBtn.TextColor3 = NAVY
closeBtn.Font = Enum.Font.FredokaOne
closeBtn.TextScaled = true
closeBtn.Text = "Close"
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 12)

local order = 0
local timerToken = 0
local inRound = false

local function clear()
	order = 0
	timerToken += 1
	for _, c in scroll:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function label(text: string, minH: number, color: Color3?)
	order += 1
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(0.94, 0, 0, minH)
	t.BackgroundTransparency = 1
	t.TextColor3 = color or WHITE
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = false
	t.TextSize = 19
	t.TextWrapped = true
	t.Text = text
	t.LayoutOrder = order
	t.Parent = scroll
	-- Let long questions grow instead of overlapping
	t.AutomaticSize = Enum.AutomaticSize.Y
	return t
end

local function button(text: string, color: Color3?, onClick: () -> ())
	order += 1
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.94, 0, 0, 34)
	b.BackgroundColor3 = color or GOLD
	b.TextColor3 = NAVY
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	-- Build 42: cap the answer text so short words do not fill the whole button
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = 20
	cap.MinTextSize = 10
	cap.Parent = b
	b.Text = text
	b.LayoutOrder = order
	b.Parent = scroll
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	b.Activated:Connect(function()
		SoundPlayer.play("click")
		onClick()
	end)
end

local menu: () -> ()
local start: (string, string) -> ()

local function exitRound()
	inRound = false
	frame.Visible = false
	Hud.set("quiz", false)
	clear()
	setPlayerList(true)
end

local function showQ(q: any, subjectName: string, subject: string)
	clear()
	label(subjectName .. "  ·  question " .. q.n .. " of " .. q.total, 36, GOLD)
	label(q.q, 60)
	if q.limit then
		local tl = label("⏱️ " .. q.limit, 32, Color3.fromRGB(252, 165, 165))
		local token = timerToken
		task.spawn(function()
			for s = q.limit, 0, -1 do
				if token ~= timerToken then return end
				tl.Text = "⏱️ " .. s
				task.wait(1)
			end
		end)
	end
	for _, c in q.choices do
		button(c, nil, function()
			local r = Answer:InvokeServer(c)
			if not r then
				return menu()
			end
			clear()
			local msg = if r.ok then "✅ Correct!" elseif r.late then ("⏱️ Too slow! It was: " .. r.correct) else ("❌ It was: " .. r.correct)
			if r.ok then
				SoundPlayer.play("correct")
			else
				SoundPlayer.play("wrong")
			end
			label(msg, 50)
			if r.fact and r.fact ~= "" then
				label("💡 " .. r.fact, 70)
			end
			if r.done then
				label(("You got %d of %d"):format(r.right, r.total), 44, GOLD)
				if r.levelUp then
					SoundPlayer.play("levelup")
					label(("⬆️ Level %d unlocked! It gets harder."):format(r.levelUp), 44)
				else
					label("Get 4 of 5 to level up. Try again!", 36)
				end
				button("▶ Next round", nil, function()
					start(subject, subjectName)
				end)
				button("Back to the island", Color3.fromRGB(148, 163, 184), exitRound)
			else
				button("Next ▶", nil, function()
					showQ(r.nextQ, subjectName, subject)
				end)
			end
		end)
	end
end

start = function(subject: string, subjectName: string)
	inRound = true
	Hud.claim("quiz")
	frame.Visible = true
	setPlayerList(false)
	clear()
	label("Loading…", 44, GOLD)
	local r = StartRound:InvokeServer(subject)
	if not (r and r.first) then
		exitRound()
		return
	end
	clear()
	label(subjectName .. "  ·  Level " .. r.level .. (if r.mastery then "  🔥 Mastery" else ""), 44, GOLD)
	showQ(r.first, subjectName, subject)
end

menu = function()
	inRound = false
	Hud.claim("quiz")
	frame.Visible = true
	clear()
	label("🧠 Becoming Genius", 50, GOLD)
	label("Pick a world, or walk into a glowing portal", 32)
	for _, s in Config.Subjects do
		button(s.name, s.color, function()
			start(s.key, s.name)
		end)
	end
end

closeBtn.Activated:Connect(function()
	SoundPlayer.play("click")
	exitRound()
end)

Hud.listen(function(blocked)
	openBtn.Visible = not blocked
end)

openBtn.Activated:Connect(function()
	SoundPlayer.play("click")
	if inRound then
		-- Safe exit: hide panel, round ends on server timeout / next StartRound
		exitRound()
	elseif frame.Visible then
		frame.Visible = false
		Hud.set("quiz", false)
	else
		menu()
	end
end)

task.delay(1, function()
	SoundPlayer.play("click")
end)

OpenSubject.OnClientEvent:Connect(function(subject: string)
	if inRound then return end
	for _, s in Config.Subjects do
		if s.key == subject then
			start(s.key, s.name)
		end
	end
end)
