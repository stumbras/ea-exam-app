-- BrainBattleUI.client.luau
-- Client UI for multiplayer Brain Battle.
-- Join lobby, start with bots, answer questions, see live scores and winner.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local JoinBattle = remotes:WaitForChild("JoinBattle")
local StartBattle = remotes:WaitForChild("StartBattle")
local BattleAnswer = remotes:WaitForChild("BattleAnswer")
local AddBots = remotes:WaitForChild("AddBots")
local BattleUpdate = remotes:WaitForChild("BattleUpdate")
local BattleEnd = remotes:WaitForChild("BattleEnd")
local LeaveBattle = remotes:WaitForChild("LeaveBattle")
local Hud = require(script.Parent:WaitForChild("Hud"))

local gui = Instance.new("ScreenGui")
gui.Name = "BrainBattleUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
-- Build 27: Sibling order, so text inside the panel draws on top of it (it was hidden behind it).
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
-- Build 27: a bottom sheet, so the arena and the fight stay in view above it.
frame.AnchorPoint = Vector2.new(0.5, 1)
frame.Size = UDim2.new(0.96, 0, 0.44, 0)
frame.Position = UDim2.new(0.5, 0, 1, -6)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
frame.BackgroundTransparency = 0.1
frame.Visible = false
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.Parent = frame
corner.CornerRadius = UDim.new(0, 12)

local timerFill = Instance.new("Frame")
timerFill.Name = "TimerFill"
timerFill.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
timerFill.BorderSizePixel = 0
timerFill.Size = UDim2.fromScale(1, 1)
timerFill.Parent = Instance.new("Frame")
local timerBack = timerFill.Parent :: Frame
timerBack.Name = "Timer"
timerBack.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
timerBack.BorderSizePixel = 0
timerBack.Position = UDim2.new(0.02, 0, 0.15, 0)
timerBack.Size = UDim2.new(0.96, 0, 0.035, 0)
timerBack.Parent = frame

local timerToken = 0
local function startTimer()
	timerToken += 1
	local mine = timerToken
	local t0 = os.clock()
	task.spawn(function()
		while mine == timerToken and frame.Visible do
			local left = math.max(0, 15 - (os.clock() - t0))
			timerFill.Size = UDim2.fromScale(left / 15, 1)
			if left <= 0 then
				break
			end
			task.wait(0.1)
		end
	end)
end

-- Build 28: a fixed arena camera behind your podium, so you face the rivals and see the beams.
local ARENA = Vector3.new(-80, 0, 0)
local camOn = false
local function arenaCamera(on)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	if not on then
		if camOn then
			cam.CameraType = Enum.CameraType.Custom
			camOn = false
		end
		return
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return
	end
	local flat = Vector3.new(root.Position.X - ARENA.X, 0, root.Position.Z - ARENA.Z)
	if flat.Magnitude < 4 or flat.Magnitude > 30 then
		return -- not on a podium, keep the normal camera
	end
	cam.CameraType = Enum.CameraType.Scriptable
	-- Build 29: higher and tilted down, so the whole arena sits in the top half of the screen,
	-- above the question sheet.
	cam.CFrame = CFrame.new(ARENA + flat.Unit * 29 + Vector3.new(0, 18, 0), ARENA - flat.Unit * 1 + Vector3.new(0, -5, 0))
	camOn = true
end
player.CharacterAdded:Connect(function()
	arenaCamera(false)
end)

local function hideBattle()
	frame.Visible = false
	timerToken += 1
	arenaCamera(false)
	Hud.set("battle", false)
end

local title = Instance.new("TextLabel")
title.Parent = frame
title.Position = UDim2.new(0.02, 0, 0.02, 0)
title.Size = UDim2.new(0.34, 0, 0.12, 0)
title.TextXAlignment = Enum.TextXAlignment.Left
title.BackgroundTransparency = 1
title.Text = "🧠 Brain Battle"
title.TextScaled = true
title.Font = Enum.Font.FredokaOne
title.TextColor3 = Color3.fromRGB(250, 204, 21)

local info = Instance.new("TextLabel")
info.Parent = frame
info.Size = UDim2.new(0.6, 0, 0.11, 0)
info.Position = UDim2.new(0.38, 0, 0.025, 0)
info.TextXAlignment = Enum.TextXAlignment.Right
info.BackgroundTransparency = 1
info.Text = "Walk to the arena or press Join"
info.TextScaled = true
info.Font = Enum.Font.Gotham
info.TextColor3 = Color3.new(1, 1, 1)
info.TextWrapped = true

local questionLabel = Instance.new("TextLabel")
questionLabel.Parent = frame
questionLabel.Size = UDim2.new(0.96, 0, 0.24, 0)
questionLabel.Position = UDim2.new(0.02, 0, 0.2, 0)
questionLabel.BackgroundTransparency = 1
questionLabel.Text = ""
questionLabel.TextScaled = true
questionLabel.Font = Enum.Font.GothamBold
questionLabel.TextColor3 = Color3.new(1, 1, 1)
questionLabel.TextWrapped = true

local buttons = Instance.new("Frame")
buttons.Parent = frame
buttons.Size = UDim2.new(0.96, 0, 0.5, 0)
buttons.Position = UDim2.new(0.02, 0, 0.47, 0)
buttons.BackgroundTransparency = 1
local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0.49, 0, 0.44, 0)
grid.CellPadding = UDim2.new(0.02, 0, 0.08, 0)
grid.FillDirectionMaxCells = 2
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = buttons

local function clearButtons()
	for _, c in buttons:GetChildren() do
		if c:IsA("TextButton") then
			c:Destroy()
		end
	end
end

local function makeBtn(text, callback)
	local b = Instance.new("TextButton")
	b.Parent = buttons
	b.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
	b.Text = text
	b.TextScaled = true
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextWrapped = true
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 10)
	round.Parent = b
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.PaddingTop = UDim.new(0.12, 0)
	pad.PaddingBottom = UDim.new(0.12, 0)
	pad.Parent = b
	b.Activated:Connect(callback)
	return b
end

local leaveBtn = Instance.new("TextButton")
leaveBtn.Parent = frame
leaveBtn.AnchorPoint = Vector2.new(1, 1)
leaveBtn.Position = UDim2.new(1, 0, 0, -6)
leaveBtn.ZIndex = 5
leaveBtn.Size = UDim2.fromOffset(72, 32)
leaveBtn.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
leaveBtn.Text = "Leave"
leaveBtn.TextSize = 16
leaveBtn.Font = Enum.Font.FredokaOne
leaveBtn.TextColor3 = Color3.fromRGB(20, 20, 40)
leaveBtn.Activated:Connect(function()
	LeaveBattle:FireServer()
	hideBattle()
end)

local openBtn = Instance.new("TextButton")
openBtn.Parent = gui
-- Build 48: smaller and up in the top right. It used to sit on top of the jump button.
openBtn.Size = UDim2.fromOffset(104, 38)
openBtn.Position = UDim2.new(1, -116, 0, 58)
openBtn.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
openBtn.Text = "Battle"
openBtn.TextScaled = true
openBtn.Font = Enum.Font.FredokaOne
openBtn.TextColor3 = Color3.fromRGB(20, 20, 40)
local hudBlocked = false
local function syncBattleButton()
	openBtn.Visible = not frame.Visible and not hudBlocked
end

local showLobby

Hud.listen(function(blocked)
	hudBlocked = blocked
	syncBattleButton()
end)

openBtn.Activated:Connect(function()
	if frame.Visible then
		hideBattle()
	else
		Hud.claim("battle")
		frame.Visible = true
		clearButtons()
		info.Text = "Finding rivals..."
		questionLabel.Text = "Get ready! Right answers fire brain beams."
		StartBattle:FireServer("sci")
	end
	syncBattleButton()
end)

showLobby = function()
	clearButtons()
	info.Text = "Join the lobby, add bots, then start"
	questionLabel.Text = ""
	makeBtn("Join Lobby", function()
		JoinBattle:FireServer()
	end)
	makeBtn("Add 2 Bots", function()
		AddBots:FireServer(2)
	end)
	makeBtn("Start Battle", function()
		StartBattle:FireServer("sci")
	end)
end

local startTime = 0

local function showQuestion(q, index, total)
	startTime = os.clock()
	clearButtons()
	questionLabel.TextColor3 = Color3.new(1, 1, 1)
	info.Text = string.format("Question %d of %d", index or 1, total or 7)
	questionLabel.Text = q and (q.q or q.question or "...") or "..."
	if q and q.choices then
		for _, opt in q.choices do
			makeBtn(tostring(opt), function()
				local timeLeft = math.max(0, 15 - (os.clock() - startTime))
				BattleAnswer:FireServer(opt, timeLeft)
				clearButtons()
			end)
		end
	end
end

BattleUpdate.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then
		return
	end
	if data.type == "busy" then
		frame.Visible = true
		clearButtons()
		info.Text = tostring(data.text or "Battle in progress. You're next!")
		questionLabel.Text = ""
		return
	end
	if data.type == "start" or data.type == "next" then
		Hud.claim("battle")
		frame.Visible = true
		startTimer()
		showQuestion(data.question, data.index, data.total)
		if not camOn then
			task.delay(0.4, function()
				if frame.Visible then
					arenaCamera(true)
				end
			end)
		end
		return
	end
	if data.type == "lobby" then
		info.Text = "Lobby: " .. tostring(data.count or 0) .. " players"
	elseif data.type == "score" then
		if data.player == player.Name then
			local mine = if data.correct then "Correct! +" .. tostring(data.add or 0) else "Not quite. No points."
			questionLabel.Text = if type(data.note) == "string" then mine .. "  " .. data.note else mine
			questionLabel.TextColor3 = if data.correct then Color3.fromRGB(134, 239, 172) else Color3.fromRGB(252, 165, 165)
		elseif type(data.note) == "string" then
			info.Text = data.note
		else
			info.Text = (data.player or "") .. (if data.correct then " correct!" else " wrong") .. " +" .. tostring(data.add or 0)
		end
	end
end)

BattleEnd.OnClientEvent:Connect(function(data)
	Hud.claim("battle")
	frame.Visible = true
	timerToken += 1
	clearButtons()
	info.Text = "Winner: " .. tostring(data.winner or "?")
	questionLabel.TextColor3 = Color3.new(1, 1, 1)
	local head = if data.winner == player.Name then "You win the battle!" else "Battle over!"
	if type(data.place) == "number" and data.winner ~= player.Name then
		head = "You finished in place " .. tostring(data.place) .. "."
	end
	if type(data.tickets) == "number" and data.tickets > 0 then
		head ..= "  +" .. tostring(data.tickets) .. " tickets"
	end
	questionLabel.Text = head
	makeBtn("Play again", function()
		clearButtons()
		info.Text = "Finding rivals..."
		questionLabel.Text = "Get ready!"
		StartBattle:FireServer("sci")
	end)
	makeBtn("Close", function()
		hideBattle()
		showLobby()
	end)
end)

showLobby()

