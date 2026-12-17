--!strict
-- Quiz screen: opens when the player walks into a portal (or taps the Study button). Phone-first, big buttons.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local StartRound = remotes:WaitForChild("StartRound") :: RemoteFunction
local Answer = remotes:WaitForChild("Answer") :: RemoteFunction
local OpenSubject = remotes:WaitForChild("OpenSubject") :: RemoteEvent
local player = Players.LocalPlayer

local NAVY, GOLD, WHITE = Color3.fromRGB(30, 27, 75), Color3.fromRGB(250, 204, 21), Color3.new(1, 1, 1)
local gui = Instance.new("ScreenGui")
gui.Name = "BecomingGenius"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.fromOffset(150, 54)
openBtn.Position = UDim2.new(0, 12, 1, -70)
openBtn.BackgroundColor3 = GOLD
openBtn.TextColor3 = NAVY
openBtn.Font = Enum.Font.FredokaOne
openBtn.TextScaled = true
openBtn.Text = "📚 Study"
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 14)

local frame = Instance.new("Frame")
frame.Size = UDim2.fromScale(0.9, 0.82)
frame.Position = UDim2.fromScale(0.05, 0.09)
frame.BackgroundColor3 = NAVY
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 18)
local stroke = Instance.new("UIStroke")
stroke.Color = GOLD
stroke.Thickness = 3
stroke.Parent = frame
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 10)
list.HorizontalAlignment = Enum.HorizontalAlignment.Center
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = frame
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 14)
pad.PaddingBottom = UDim.new(0, 14)
pad.Parent = frame

local order = 0
local timerToken = 0
local function clear()
	order = 0
	timerToken += 1
	for _, c in frame:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end
local function label(text: string, h: number, color: Color3?): TextLabel
	order += 1
	local t = Instance.new("TextLabel")
	t.LayoutOrder = order
	t.Size = UDim2.new(0.92, 0, 0, h)
	t.BackgroundTransparency = 1
	t.TextColor3 = color or WHITE
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextWrapped = true
	t.Text = text
	t.Parent = frame
	return t
end
local function button(text: string, color: Color3?, onClick: () -> ())
	order += 1
	local b = Instance.new("TextButton")
	b.LayoutOrder = order
	b.Size = UDim2.new(0.92, 0, 0, 54)
	b.BackgroundColor3 = color or GOLD
	b.TextColor3 = NAVY
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.Text = text
	b.AutoButtonColor = true
	b.Parent = frame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	b.Activated:Connect(onClick)
end

local menu: () -> ()
local start: (string, string) -> ()

local function showQ(q: any, subjectName: string, subject: string)
	clear()
	label(subjectName .. "  ·  question " .. q.n .. " of " .. q.total, 30, GOLD)
	label(q.q, 110)
	local tl: TextLabel? = nil
	if q.limit then
		tl = label("⏱️ " .. q.limit, 30, Color3.fromRGB(252, 165, 165))
		local token = timerToken
		task.spawn(function()
			for s = q.limit, 0, -1 do
				if token ~= timerToken then
					return
				end
				if tl then
					tl.Text = "⏱️ " .. s
				end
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
			label(
				if r.ok
					then "✅ Correct!"
					elseif r.late then ("⏱️ Too slow! It was: " .. r.correct)
					else ("❌ It was: " .. r.correct),
				60
			)
			if r.fact and r.fact ~= "" then
				label("💡 " .. r.fact, 90)
			end
			if r.done then
				label(("You got %d of %d"):format(r.right, r.total), 50, GOLD)
				if r.levelUp then
					label(("⬆️ Level %d unlocked! It gets harder."):format(r.levelUp), 50)
				else
					label("Get 4 of 5 to level up. Try again!", 40)
				end
				button("▶ Next round", nil, function()
					start(subject, subjectName)
				end)
				button("Back to the island", Color3.fromRGB(148, 163, 184), function()
					frame.Visible = false
				end)
			else
				button("Next ▶", nil, function()
					showQ(r.nextQ, subjectName, subject)
				end)
			end
		end)
	end
end

start = function(subject: string, subjectName: string)
	local r = StartRound:InvokeServer(subject)
	if not (r and r.first) then
		return
	end
	frame.Visible = true
	clear()
	label(subjectName .. "  ·  Level " .. r.level .. (if r.mastery then "  🔥 Mastery" else ""), 50, GOLD)
	task.wait(0.8)
	showQ(r.first, subjectName, subject)
end

menu = function()
	frame.Visible = true
	clear()
	label("🧠 Becoming Genius", 60, GOLD)
	label("Pick a world, or walk into a glowing portal", 30)
	for _, s in Config.Subjects do
		button(s.name, s.color, function()
			start(s.key, s.name)
		end)
	end
	button("Close", Color3.fromRGB(148, 163, 184), function()
		frame.Visible = false
	end)
end

openBtn.Activated:Connect(function()
	if frame.Visible then
		frame.Visible = false
	else
		menu()
	end
end)
OpenSubject.OnClientEvent:Connect(function(subject: string)
	if frame.Visible then
		return
	end
	for _, s in Config.Subjects do
		if s.key == subject then
			start(s.key, s.name)
		end
	end
end)
