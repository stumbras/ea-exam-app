-- SuperPolish.server.luau
-- Portal glow, daily chest pad, and live leaderboard refresh.
-- Makes the island feel alive and rewarding.

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local SuperPolish = {}

-- Build 18: glow only real portals and pads (by name), and only once each.
-- Before, every Neon part on the island got a new endless tween every 30 seconds,
-- which stacked up and slowed long-running servers.
local pulsing: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function findPortals()
	local list = {}
	for _, d in Workspace:GetDescendants() do
		if d:IsA("BasePart") and not pulsing[d] and (d.Name:find("Portal") or d.Name:find("Pad")) then
			table.insert(list, d)
		end
	end
	return list
end

function SuperPolish.pulsePortals()
	task.spawn(function()
		while true do
			for _, p in findPortals() do
				if p and p.Parent then
					pulsing[p] = true
					local t = TweenService:Create(p, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
						Transparency = 0.35
					})
					t:Play()
				end
			end
			task.wait(30)
		end
	end)
end

function SuperPolish.dailyChestPad(parent)
	local pad = Instance.new("Part")
	pad.Name = "DailyChestPad"
	pad.Size = Vector3.new(8, 1, 8)
	pad.Position = Vector3.new(16, 1.5, 36)
	pad.Anchored = true
	pad.Color = Color3.fromRGB(250, 180, 40)
	pad.Material = Enum.Material.Neon
	pad.Parent = parent or Workspace

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(140, 40)
	gui.StudsOffset = Vector3.new(0, 3, 0)
	gui.Parent = pad
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "🎁 Daily Chest"
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = gui

	-- InvokeServer only works from a client, so use GameLogic's server-side BindableFunction.
	local lastTouch = {}
	pad.Touched:Connect(function(hit)
		local plr = game.Players:GetPlayerFromCharacter(hit.Parent)
		if not plr then return end
		if lastTouch[plr] and os.clock() - lastTouch[plr] < 3 then return end
		lastTouch[plr] = os.clock()
		local open = game:GetService("ServerStorage"):WaitForChild("OpenChestServer", 10)
		if open then
			local result = open:Invoke(plr)
			plr:SetAttribute("LastChest", if result then os.clock() else nil)
		end
	end)
	return pad
end

function SuperPolish.refreshLeaderboard()
	task.spawn(function()
		while true do
			task.wait(20)
			local board = Workspace:FindFirstChild("Leaderboard", true)
			-- SaveSystem and LeaderboardBoard are not in the repo yet; skip until they exist.
			if board and script.Parent:FindFirstChild("SaveSystem") and script.Parent:FindFirstChild("LeaderboardBoard") then
				local Save = require(script.Parent.SaveSystem)
				local top = Save.top(8)
				local LeaderboardBoard = require(script.Parent.LeaderboardBoard)
				LeaderboardBoard.update(board, top)
			end
		end
	end)
end

SuperPolish.pulsePortals()
SuperPolish.dailyChestPad()
SuperPolish.refreshLeaderboard()

return SuperPolish
