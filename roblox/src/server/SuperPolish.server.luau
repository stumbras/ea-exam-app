-- SuperPolish.server.luau
-- Portal glow, daily chest pad, and live leaderboard refresh.
-- Makes the island feel alive and rewarding.

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local SuperPolish = {}

local function findPortals()
	local list = {}
	for _, d in Workspace:GetDescendants() do
		if d:IsA("BasePart") and (d.Name:find("Portal") or d.Name:find("Pad") or d.Material == Enum.Material.Neon) then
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
	pad.Position = Vector3.new(0, 1.5, 20)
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

	pad.Touched:Connect(function(hit)
		local plr = game.Players:GetPlayerFromCharacter(hit.Parent)
		if plr then
			local remotes = game.ReplicatedStorage:FindFirstChild("Remotes")
			local open = remotes and remotes:FindFirstChild("OpenChest")
			if open then
				open:InvokeServer()
			end
		end
	end)
	return pad
end

function SuperPolish.refreshLeaderboard()
	task.spawn(function()
		while true do
			task.wait(20)
			local board = Workspace:FindFirstChild("Leaderboard", true)
			if board then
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
