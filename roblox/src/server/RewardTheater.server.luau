-- RewardTheater.server.luau
-- Reward Theater from the app.
-- Unlock short fun reels with tickets earned from learning, or free after daily mission.
-- Reels are simple 3D scenes for now (can later point to video assets).

local Players = game:GetService("Players")
local RewardTheater = {}

local REELS = {
	{ id = "r_botdance", emoji = "🕺", title = "Bolt learns to dance", cost = 2 },
	{ id = "r_vacuum", emoji = "🌪️", title = "Mochi vs the vacuum", cost = 2 },
	{ id = "r_rap", emoji = "🎤", title = "Zuri's fact rap", cost = 2 },
	{ id = "r_countdown", emoji = "🚀", title = "The worst countdown ever", cost = 2 },
	{ id = "r_party", emoji = "🎉", title = "Genius victory party", cost = 2 },
}

local function getTickets(plr)
	local d = plr:FindFirstChild("AppData")
	if d then
		local t = d:FindFirstChild("Tickets")
		if t then return t end
	end
	return nil
end

function RewardTheater.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "RewardTheater"
	zone.Parent = parent

	local board = Instance.new("Part")
	board.Name = "TheaterBoard"
	board.Size = Vector3.new(12, 8, 1)
	board.Position = Vector3.new(0, 5, -30)
	board.Anchored = true
	board.Color = Color3.fromRGB(20, 20, 40)
	board.Parent = zone

	local sg = Instance.new("SurfaceGui", board)
	local title = Instance.new("TextLabel", sg)
	title.Size = UDim2.new(1, 0, 0.2, 0)
	title.BackgroundTransparency = 1
	title.Text = "🍿 Reward Theater"
	title.TextScaled = true
	title.Font = Enum.Font.FredokaOne
	title.TextColor3 = Color3.fromRGB(250, 204, 21)

	local info = Instance.new("TextLabel", sg)
	info.Name = "Info"
	info.Size = UDim2.new(1, 0, 0.15, 0)
	info.Position = UDim2.new(0, 0, 0.2, 0)
	info.BackgroundTransparency = 1
	info.Text = "Unlock reels with 2 tickets from learning"
	info.TextScaled = true
	info.Font = Enum.Font.Gotham
	info.TextColor3 = Color3.new(1, 1, 1)

	for i, reel in REELS do
		local pad = Instance.new("Part")
		pad.Name = "Reel_" .. reel.id
		pad.Size = Vector3.new(6, 1, 6)
		pad.Position = Vector3.new(-12 + (i - 1) * 6, 1.5, -40)
		pad.Anchored = true
		pad.Color = Color3.fromRGB(100, 50, 150)
		pad.Material = Enum.Material.Neon
		pad.Parent = zone

		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(100, 40)
		gui.StudsOffset = Vector3.new(0, 2.5, 0)
		gui.Parent = pad
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = reel.emoji .. " " .. reel.title
		label.TextScaled = true
		label.Font = Enum.Font.FredokaOne
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Parent = gui

		pad.Touched:Connect(function(hit)
			local plr = Players:GetPlayerFromCharacter(hit.Parent)
			if not plr then return end
			local tickets = getTickets(plr)
			if tickets and tickets.Value >= reel.cost then
				tickets.Value -= reel.cost
				plr:SetAttribute("Watching", reel.title)
				plr:SetAttribute("Coach", "Enjoy the reel! You earned it by learning.")
			else
				plr:SetAttribute("Coach", "Need " .. reel.cost .. " tickets. Learn to earn more!")
			end
		end)
	end

	return zone
end

-- Build on load
RewardTheater.build(workspace)

return RewardTheater
