-- Guidance.server.luau
-- Ties the island together.
-- Freedom to explore, but clear guidance so it doesn't feel fragmented.
-- Learning path, next-goal arrow, and coach that points to zones.

local Players = game:GetService("Players")
local Guidance = {}

local ZONES = {
	{ name = "Quiz", pos = Vector3.new(0, 2, 0), tip = "Start here. Answer questions to earn tickets and XP." },
	{ name = "Math Arena", pos = Vector3.new(-60, 2, 0), tip = "Race cars by answering math." },
	{ name = "Brain Battle", pos = Vector3.new(0, 2, 40), tip = "Fight bots or friends. Same questions, fastest wins." },
	{ name = "Sky Pilot", pos = Vector3.new(160, 2, 0), tip = "Fly through rings. Learn lift and thrust." },
	{ name = "Tesla Drive", pos = Vector3.new(-160, 2, 0), tip = "Drive the EV and charge it." },
	{ name = "City", pos = Vector3.new(0, 2, 90), tip = "Explore the city freely." },
	{ name = "Reward Theater", pos = Vector3.new(0, 2, -30), tip = "Spend tickets on fun reels." },
	{ name = "Space Explorer", pos = Vector3.new(120, 2, 40), tip = "Launch a rocket and feel different gravity." },
	{ name = "Career Paths", pos = Vector3.new(0, 2, 60), tip = "Try every job: doctor, cyber, lawyer, business, engineer, computer." },
}

function Guidance.nextZone(plr)
	local d = plr:FindFirstChild("AppData")
	local level = d and d:FindFirstChild("Level") and d.Level.Value or 1
	if level < 3 then
		return ZONES[1]
	elseif level < 6 then
		return ZONES[2]
	else
		return ZONES[3]
	end
end

function Guidance.pointTo(plr, zone)
	plr:SetAttribute("NextZone", zone.name)
	plr:SetAttribute("NextTip", zone.tip)
	plr:SetAttribute("Coach", "Next: " .. zone.name .. ". " .. zone.tip)
end

function Guidance.updateAll()
	for _, plr in Players:GetPlayers() do
		local zone = Guidance.nextZone(plr)
		Guidance.pointTo(plr, zone)
	end
end

-- Arrow marker that moves to the suggested zone
local arrow = Instance.new("Part")
arrow.Name = "GuidanceArrow"
arrow.Size = Vector3.new(2, 6, 2)
arrow.Anchored = true
arrow.Color = Color3.fromRGB(250, 204, 21)
arrow.Material = Enum.Material.Neon
arrow.Parent = workspace

task.spawn(function()
	while true do
		task.wait(8)
		Guidance.updateAll()
		local plrs = Players:GetPlayers()
		if #plrs > 0 then
			local zone = Guidance.nextZone(plrs[1])
			arrow.Position = zone.pos + Vector3.new(0, 14, 0) -- float above heads, not on the spawn
		end
	end
end)

-- Freedom note on the board
local board = Instance.new("Part")
board.Name = "GuidanceBoard"
board.Size = Vector3.new(10, 6, 1)
board.Position = Vector3.new(14, 4, 6) -- off to the side so it does not block the spawn
board.Anchored = true
board.Color = Color3.fromRGB(25, 25, 50)
board.Parent = workspace

local sg = Instance.new("SurfaceGui")
sg.Parent = board
local label = Instance.new("TextLabel")
label.Parent = sg
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = "Explore freely.\nFollow the gold arrow\nwhen you want a goal."
label.TextScaled = true
label.Font = Enum.Font.FredokaOne
label.TextColor3 = Color3.new(1, 1, 1)

return Guidance
