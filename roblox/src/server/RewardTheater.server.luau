-- RewardTheater.server.luau
-- Smarter Reward Theater.
-- Uses the real reel list from the app.
-- Tickets from learning, free daily after mission, tracks unlocked reels.
-- Video URLs noted for later asset upload.

local Players = game:GetService("Players")
local RewardTheater = {}

local REELS = {
	{ id = "r_botdance", emoji = "🕺", title = "Bolt learns to dance" },
	{ id = "r_vacuum", emoji = "🌪️", title = "Mochi vs the vacuum" },
	{ id = "r_rap", emoji = "🎤", title = "Zuri's fact rap" },
	{ id = "r_countdown", emoji = "🚀", title = "The worst countdown ever" },
	{ id = "r_bloopers", emoji = "🎬", title = "Bloopers!" },
	{ id = "r_dancebattle", emoji = "💃", title = "Dance battle: cat vs robot" },
	{ id = "r_jokes", emoji = "😂", title = "Bolt tells jokes" },
	{ id = "r_cooking", emoji = "🥣", title = "Mochi's cooking show" },
	{ id = "r_cookiecourt", emoji = "🍪", title = "Who ate the cookie?" },
	{ id = "r_party", emoji = "🎉", title = "Genius victory party" },
}

local COST = 2

local function getOrCreate(plr, name, default)
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	local v = d:FindFirstChild(name)
	if not v then
		v = Instance.new("IntValue")
		v.Name = name
		v.Value = default or 0
		v.Parent = d
	end
	return v
end

local function isUnlocked(plr, id)
	return plr:GetAttribute("Unlocked_" .. id) == true
end

local function unlock(plr, id)
	plr:SetAttribute("Unlocked_" .. id, true)
end

-- The first new reel each day is free.
local function hasFreeToday(plr)
	local today = math.floor(os.time() / 86400)
	return plr:GetAttribute("FreeReelDay") ~= today
end

function RewardTheater.tryOpen(plr, reel)
	if isUnlocked(plr, reel.id) then
		plr:SetAttribute("Watching", reel.title)
		plr:SetAttribute("Coach", "Enjoy " .. reel.title .. " again!")
		return true
	end

	local tickets = getOrCreate(plr, "Tickets", 0)
	local free = hasFreeToday(plr)

	if free then
		unlock(plr, reel.id)
		plr:SetAttribute("FreeReelDay", math.floor(os.time() / 86400))
		plr:SetAttribute("Watching", reel.title)
		plr:SetAttribute("Coach", "Free reel of the day!")
		return true
	end

	if tickets.Value >= COST then
		tickets.Value -= COST
		unlock(plr, reel.id)
		plr:SetAttribute("Watching", reel.title)
		plr:SetAttribute("Coach", "Unlocked for " .. COST .. " tickets. Enjoy!")
		return true
	end

	plr:SetAttribute("Coach", "Need " .. COST .. " tickets. Answer quiz questions to earn them!")
	return false
end

function RewardTheater.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "RewardTheater"
	zone.Parent = parent

	local board = Instance.new("Part")
	board.Name = "TheaterBoard"
	board.Size = Vector3.new(16, 10, 1)
	board.Position = Vector3.new(0, 6, -30)
	board.Anchored = true
	board.Color = Color3.fromRGB(15, 15, 35)
	board.Parent = zone

	local sg = Instance.new("SurfaceGui")
	sg.Parent = board
	sg.Face = Enum.NormalId.Front
	local title = Instance.new("TextLabel")
	title.Parent = sg
	title.Size = UDim2.new(1, 0, 0.15, 0)
	title.BackgroundTransparency = 1
	title.Text = "🍿 Reward Theater"
	title.TextScaled = true
	title.Font = Enum.Font.FredokaOne
	title.TextColor3 = Color3.fromRGB(250, 204, 21)

	local info = Instance.new("TextLabel")
	info.Parent = sg
	info.Size = UDim2.new(1, 0, 0.12, 0)
	info.Position = UDim2.new(0, 0, 0.16, 0)
	info.BackgroundTransparency = 1
	info.Text = "2 tickets or free after daily mission"
	info.TextScaled = true
	info.Font = Enum.Font.Gotham
	info.TextColor3 = Color3.new(1, 1, 1)

	for i, reel in REELS do
		local col = (i - 1) % 5
		local row = math.floor((i - 1) / 5)
		local pad = Instance.new("Part")
		pad.Name = "Reel_" .. reel.id
		pad.Size = Vector3.new(5, 1, 5)
		pad.Position = Vector3.new(-18 + col * 9, 1.5, -44 - row * 9) -- build 47: 9 apart, labels no longer pile up
		pad.Anchored = true
		pad.Color = Color3.fromRGB(120, 60, 180)
		pad.Material = Enum.Material.Neon
		pad.Parent = zone

		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(110, 50)
		gui.StudsOffset = Vector3.new(0, 2.5, 0)
		gui.Parent = pad
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = reel.emoji .. "\n" .. reel.title
		label.TextScaled = true
		label.Font = Enum.Font.FredokaOne
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Parent = gui

		pad.Touched:Connect(function(hit)
			local plr = Players:GetPlayerFromCharacter(hit.Parent)
			if plr then
				RewardTheater.tryOpen(plr, reel)
			end
		end)
	end

	return zone
end

RewardTheater.build(workspace)

return RewardTheater
