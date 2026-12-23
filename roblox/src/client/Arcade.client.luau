-- Arcade.client.luau (build 115)
-- The arcade screen: plays a game from shared/ArcadeGames when a cabinet in the Genius Arcade is
-- tapped (server sends ArcadeOpen). Keyboard: arrows/WASD + Space or Enter. Phone: the on-screen pad
-- and the A button. Your character stands still while you play. Ends with your score, tickets and a
-- real arcade-history fact; "Play again" or "Exit".

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Arcade = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArcadeGames"))
local Hud = require(script.Parent:WaitForChild("Hud"))

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local openEv = remotes:WaitForChild("ArcadeOpen") :: RemoteEvent
local scoreEv = remotes:WaitForChild("ArcadeScore") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "Arcade"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local shade = Instance.new("Frame")
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundColor3 = Color3.fromRGB(10, 8, 20)
shade.BackgroundTransparency = 0.05
shade.Parent = gui

local function label(parent: Instance, text: string, size: UDim2, pos: UDim2, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = pos
	l.Font = Enum.Font.Arcade
	l.TextScaled = true
	l.TextColor3 = color
	l.Text = text
	l.Parent = parent
	return l
end
local title = label(shade, "", UDim2.fromScale(0.6, 0.06), UDim2.fromScale(0.2, 0.015), Color3.fromRGB(255, 220, 120))
local status = label(shade, "", UDim2.fromScale(0.9, 0.04), UDim2.fromScale(0.05, 0.075), Color3.new(1, 1, 1))

-- the game screen keeps the game's shape and fits the space
local holder = Instance.new("Frame")
holder.BackgroundTransparency = 1
holder.Size = UDim2.fromScale(0.96, 0.6)
holder.Position = UDim2.fromScale(0.02, 0.12)
holder.Parent = shade
local screen = Instance.new("Frame")
screen.Name = "Screen"
screen.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
screen.BorderSizePixel = 0
screen.AnchorPoint = Vector2.new(0.5, 0)
screen.Position = UDim2.fromScale(0.5, 0)
screen.Size = UDim2.fromScale(1, 1)
screen.ClipsDescendants = true
screen.Parent = holder
local aspect = Instance.new("UIAspectRatioConstraint")
aspect.Parent = screen
local stroke = Instance.new("UIStroke")
stroke.Thickness = 3
stroke.Parent = screen

-- message box (start / game over)
local msg = Instance.new("TextLabel")
msg.Size = UDim2.fromScale(0.8, 0.5)
msg.Position = UDim2.fromScale(0.1, 0.25)
msg.BackgroundColor3 = Color3.fromRGB(20, 16, 40)
msg.BackgroundTransparency = 0.1
msg.TextColor3 = Color3.new(1, 1, 1)
msg.Font = Enum.Font.FredokaOne
msg.TextScaled = true
msg.TextWrapped = true
msg.ZIndex = 5
msg.Parent = screen
local msgCorner = Instance.new("UICorner")
msgCorner.CornerRadius = UDim.new(0, 12)
msgCorner.Parent = msg
local msgPad = Instance.new("UIPadding")
msgPad.PaddingLeft = UDim.new(0, 10)
msgPad.PaddingRight = UDim.new(0, 10)
msgPad.Parent = msg

-- controls: pad on the left, A and Exit on the right (big enough for thumbs)
local held = { left = false, right = false, up = false, down = false, a = false }
local pressed = { left = false, right = false, up = false, down = false, a = false }
local function press(key: string, down: boolean)
	if down and not held[key] then
		pressed[key] = true
	end
	held[key] = down
end
local function button(text: string, pos: UDim2, key: string?, onClick: (() -> ())?): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromScale(0.13, 0.09)
	b.Position = pos
	b.BackgroundColor3 = Color3.fromRGB(60, 50, 100)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.Text = text
	b.AutoButtonColor = true
	b.Parent = shade
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.3, 0)
	c.Parent = b
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.Parent = b
	if key then
		b.InputBegan:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				press(key, true)
			end
		end)
		b.InputEnded:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				press(key, false)
			end
		end)
	end
	if onClick then
		b.Activated:Connect(onClick)
	end
	return b
end
button("▲", UDim2.fromScale(0.14, 0.74), "up")
button("◀", UDim2.fromScale(0.03, 0.83), "left")
button("▶", UDim2.fromScale(0.25, 0.83), "right")
button("▼", UDim2.fromScale(0.14, 0.9), "down")
local aBtn = button("A", UDim2.fromScale(0.78, 0.8), "a")
aBtn.BackgroundColor3 = Color3.fromRGB(220, 70, 90)
aBtn.Size = UDim2.fromScale(0.17, 0.12)

local current: any = nil
local state: any = nil
local mode = "off" -- off | ready | play | over
local sent = false
local pool: { Frame } = {}

local function controls(on: boolean)
	pcall(function()
		local pm = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule") :: any)
		local c = pm:GetControls()
		if on then
			c:Enable()
		else
			c:Disable()
		end
	end)
end

local function close()
	if mode ~= "off" and mode ~= "over" and state and current and not sent then
		sent = true
		scoreEv:FireServer(current.id, state.score)
	end
	mode = "off"
	gui.Enabled = false
	controls(true)
	Hud.set("Arcade", false)
end
Hud.bind("Arcade", close)
button("X", UDim2.fromScale(0.86, 0.015), nil, close).Size = UDim2.fromScale(0.1, 0.06)

local function showReady()
	mode = "ready"
	msg.Visible = true
	msg.Text = current.title .. "\n\n" .. current.how .. "\n\n🎟 1 ticket for every " .. current.per .. " points (up to 5)\n\nPress A or Space to start!"
end

local function start()
	state = current.game.new(math.floor(os.clock() * 1000) % 100000 + 1)
	sent = false
	mode = "play"
	msg.Visible = false
end

openEv.OnClientEvent:Connect(function(id)
	local g = Arcade.byId(id)
	if not g then
		return
	end
	current = g
	Hud.claim("Arcade")
	gui.Enabled = true
	controls(false)
	title.Text = g.title
	title.TextColor3 = g.color
	stroke.Color = g.color
	aspect.AspectRatio = g.game.W / g.game.H
	state = g.game.new(1)
	showReady()
end)

-- keyboard
local KEYS = {
	[Enum.KeyCode.Left] = "left", [Enum.KeyCode.A] = "left",
	[Enum.KeyCode.Right] = "right", [Enum.KeyCode.D] = "right",
	[Enum.KeyCode.Up] = "up", [Enum.KeyCode.W] = "up",
	[Enum.KeyCode.Down] = "down", [Enum.KeyCode.S] = "down",
	[Enum.KeyCode.Space] = "a", [Enum.KeyCode.Return] = "a", [Enum.KeyCode.ButtonA] = "a",
	[Enum.KeyCode.DPadLeft] = "left", [Enum.KeyCode.DPadRight] = "right", [Enum.KeyCode.DPadUp] = "up", [Enum.KeyCode.DPadDown] = "down",
}
UserInputService.InputBegan:Connect(function(io)
	if mode == "off" then
		return
	end
	local k = KEYS[io.KeyCode]
	if k then
		press(k, true)
	elseif io.KeyCode == Enum.KeyCode.Escape or io.KeyCode == Enum.KeyCode.X or io.KeyCode == Enum.KeyCode.Backspace then
		close() -- build 119: Esc also opens the Roblox menu, so X and Backspace exit too
	end
end)
UserInputService.InputEnded:Connect(function(io)
	local k = KEYS[io.KeyCode]
	if k then
		press(k, false)
	end
end)

local function draw()
	local rects = current.game.draw(state)
	local W, H = current.game.W, current.game.H
	for i, r in rects do
		local f = pool[i]
		if not f then
			f = Instance.new("Frame")
			f.BorderSizePixel = 0
			local c = Instance.new("UICorner")
			c.Name = "Round"
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = f
			f.Parent = screen
			pool[i] = f
		end
		f.Visible = true
		f.Position = UDim2.fromScale(r.x / W, r.y / H)
		f.Size = UDim2.fromScale(r.w / W, r.h / H)
		f.BackgroundColor3 = r.c
		local c = f:FindFirstChild("Round") :: UICorner
		c.CornerRadius = UDim.new(if r.round then 0.5 else 0, 0)
	end
	for i = #rects + 1, #pool do
		pool[i].Visible = false
	end
end

local acc = 0
RunService.RenderStepped:Connect(function(dt)
	if mode == "off" or not current then
		return
	end
	if mode == "ready" or mode == "over" then
		if pressed.a then
			start()
		end
	elseif mode == "play" then
		acc += math.min(dt, 0.1)
		while acc >= 1 / 60 do
			acc -= 1 / 60
			local input = {
				left = held.left, right = held.right, up = held.up, down = held.down, a = held.a,
				leftP = pressed.left, rightP = pressed.right, upP = pressed.up, downP = pressed.down, aP = pressed.a,
			}
			current.game.step(state, input, 1 / 60)
			for k in pressed do
				pressed[k] = false
			end
			if state.over then
				break
			end
		end
		if state.over and not sent then
			sent = true
			mode = "over"
			scoreEv:FireServer(current.id, state.score)
			local t = Arcade.tickets(current.id, state.score)
			msg.Visible = true
			local toNext = if t < 5 then current.per - (state.score % current.per) else 0
			msg.Text = "GAME OVER\n\nScore " .. state.score .. (if t > 0 then "  (+" .. t .. " tickets)" else "") .. (if toNext > 0 then "\nJust " .. toNext .. " more points for the next ticket!" else "") .. "\n\n" .. current.fact .. "\n\nA = play again   X = exit"
		end
	end
	if mode ~= "play" then
		for k in pressed do
			pressed[k] = false
		end
	end
	local extra = if state.lines then "  LINES " .. state.lines else ""
	-- build 125: show tickets earned so far while playing, so a kid knows what the score is worth
	local earned = if current then Arcade.tickets(current.id, state.score or 0) else 0
	status.Text = "SCORE " .. (state.score or 0) .. "  🎟" .. earned .. "   LIVES " .. (state.lives or "-") .. "   LEVEL " .. (state.level or 1) .. extra
	draw()
end)
