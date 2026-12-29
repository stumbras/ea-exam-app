-- Guidance.server.luau
-- Ties the island together.
-- Freedom to explore, but clear guidance so it doesn't feel fragmented.
-- Learning path, next-goal arrow, and coach that points to zones.

local Players = game:GetService("Players")
local Guidance = {}

-- Build 70: TODAY'S PLAN. Guided but free (owner's direction): a list of places to visit, one at
-- a time, with a gold arrow over the next one. Reaching the place ticks it off and pays a ticket;
-- finishing the list pays a bonus. The coach only speaks when the step changes or as a reminder
-- every 90 seconds, and never while the player is on a city job (the old loop re-sent the same
-- "Next: Quiz" line every 8 seconds and wiped the mission instructions).
local PLAN = {
	{ name = "the Car Park", pos = Vector3.new(-36, 2, -36), tip = "Walk up to a car and tap Drive." },
	{ name = "Park Street", pos = Vector3.new(-42, 2, -80), tip = "Collect Genius Gems on the streets. Every 10 gems is 1 ticket." },
	{ name = "Pizza Palace", pos = Vector3.new(-61, 2, -49.5), tip = "Pull up on the orange ring and deliver a pizza." },
	{ name = "the Science Lab", pos = Vector3.new(-82, 2, -40), tip = "Walk in. Put on the scientist uniform and play the career game on the floor." },
	{ name = "the Police station", pos = Vector3.new(-104, 2, -52), tip = "Pull up in a car on the blue ring and catch the Cake Bandit." },
	{ name = "the Hospital", pos = Vector3.new(-100, 2, -96), tip = "Walk in on Ocean Drive and try being a doctor." },
	{ name = "the Super Builds", pos = Vector3.new(-45, 2, 64), tip = "Spend gems to build a landmark on North Street." },
	{ name = "the Taxi Stand", pos = Vector3.new(56, 2, 80.5), tip = "Take a passenger. Work out the place from the clue." },
	{ name = "the Bank", pos = Vector3.new(82, 2, 78.5), tip = "Deliver the pay without crashing." },
	{ name = "Brain Battle", pos = Vector3.new(-36, 2, 26), tip = "Stand on the gold pad and tap Battle vs bots." },
	{ name = "Sky Pilot", pos = Vector3.new(36, 2, -26), tip = "Stand on the blue pad and tap Sky Pilot." },
	{ name = "the Math Arena", pos = Vector3.new(55, 2, 0), tip = "Race by answering maths." },
}

local function tickets(plr)
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	local t = d:FindFirstChild("Tickets")
	if not t then
		t = Instance.new("IntValue")
		t.Name = "Tickets"
		t.Parent = d
	end
	return t
end

function Guidance.step(plr): number
	return plr:GetAttribute("PlanStep") or 1
end

-- Build 103: the plan reminder's own last line per player, so Coach changes by other games can be told apart
local ourLine: { [Player]: string } = {} -- the reminder's own text (signals may arrive deferred)

function Guidance.pointTo(plr, index: number, full: boolean?)
	local zone = PLAN[index]
	plr:SetAttribute("NextZone", zone.name)
	plr:SetAttribute("NextTip", zone.tip)
	-- build 126 (owner: "today's plan blocking screen"): the reminder is one short line; the tip only
	-- comes with the first call for a new place
	local line = "⭐ Plan " .. index .. "/" .. #PLAN .. ": " .. zone.name .. (if full then ". " .. zone.tip else "")
	ourLine[plr] = line
	plr:SetAttribute("Coach", line)
end

-- Arrow marker that floats over the next place
local arrow = Instance.new("Part")
arrow.Name = "GuidanceArrow"
arrow.Size = Vector3.new(2, 6, 2)
arrow.Anchored = true
arrow.CanCollide = false
arrow.Color = Color3.fromRGB(250, 204, 21)
arrow.Material = Enum.Material.Neon
arrow.Parent = workspace

local spoke: { [Player]: number } = {}
local told: { [Player]: number } = {} -- the plan step whose full tip was shown
-- build 126: tapping the plan bar (GPS.client) turns the plan off for this visit
local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
press.OnServerEvent:Connect(function(plr, what)
	if what == "plan:off" then
		plr:SetAttribute("PlanOff", true)
		plr:SetAttribute("PlanTo", nil)
		plr:SetAttribute("PlanText", nil)
	elseif what == "plan:on" then
		plr:SetAttribute("PlanOff", nil)
		spoke[plr] = 0
	end
end)
-- Build 103: when another game just spoke (a quiz answer, a planet fact), the plan reminder waits
-- QUIET seconds so it never wipes that fresh message (Mac play test: Jupiter's fact and a beach
-- quiz answer were replaced by "Today's plan 1 of 12").
local QUIET = 12
local lastCoach: { [Player]: number } = {}
local function watchCoach(plr: Player)
	plr:GetAttributeChangedSignal("Coach"):Connect(function()
		if plr:GetAttribute("Coach") ~= ourLine[plr] then
			lastCoach[plr] = os.clock()
		end
	end)
end
Players.PlayerAdded:Connect(watchCoach)
for _, plr in Players:GetPlayers() do
	watchCoach(plr)
end
Players.PlayerRemoving:Connect(function(plr)
	spoke[plr] = nil
	told[plr] = nil
	lastCoach[plr] = nil
	ourLine[plr] = nil
end)

task.spawn(function()
	while true do
		task.wait(1)
		local now = os.clock()
		local first = true
		for _, plr in Players:GetPlayers() do
			local index = Guidance.step(plr)
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if index <= #PLAN and root and root:IsA("BasePart") then
				local zone = PLAN[index]
				local away = Vector3.new(root.Position.X - zone.pos.X, 0, root.Position.Z - zone.pos.Z).Magnitude
				-- build 124 (Mac play test): in Manila, London or Cape Town (city islands east of x 450) the
				-- plan kept pointing to the Car Park 800 m across the sea, and during Shoot Hoops / beach
				-- games / rides the reminder covered the score. WorldCities sets PlanTo to the next city place.
				local abroad = root.Position.X > 450
				local busy = abroad or plr:GetAttribute("InRide") or plr:GetAttribute("OnTrain") or plr:GetAttribute("PlanOff")
				if away < 12 then
					index += 1
					plr:SetAttribute("PlanStep", index)
					tickets(plr).Value += 1
					spoke[plr] = now + 20 -- let the place's own message show first
					if index > #PLAN then
						tickets(plr).Value += 5
						plr:SetAttribute("Coach", "TODAY'S PLAN DONE! All " .. #PLAN .. " places visited. +5 bonus tickets. Explore freely.")
					end
				elseif not plr:GetAttribute("OnJob") and not busy and (spoke[plr] or 0) <= now then
					local quietFor = now - (lastCoach[plr] or -math.huge)
					if quietFor < QUIET then
						spoke[plr] = now + (QUIET - quietFor)
					else
						spoke[plr] = now + 240 -- build 126: was 90 s, too often
						Guidance.pointTo(plr, index, told[plr] ~= index)
						told[plr] = index
					end
				end
				-- Build 79: the plan's next place for the GPS line (GPS.client.luau). Missions use GoTo.
				-- abroad: leave the city's own PlanTo / PlanText alone
				if plr:GetAttribute("PlanOff") then
					if plr:GetAttribute("PlanText") then
						plr:SetAttribute("PlanTo", nil)
						plr:SetAttribute("PlanText", nil)
					end
				elseif not abroad and index <= #PLAN then
					local zone = PLAN[index]
					if plr:GetAttribute("PlanText") ~= zone.name then
						plr:SetAttribute("PlanTo", zone.pos)
						plr:SetAttribute("PlanText", zone.name)
					end
				elseif not abroad then
					plr:SetAttribute("PlanTo", nil)
					plr:SetAttribute("PlanText", nil)
				end
				if first then
					first = false
					arrow.Position = PLAN[math.min(index, #PLAN)].pos + Vector3.new(0, 16, 0)
				end
			end
		end
	end
end)

-- Freedom note on the board
local board = Instance.new("Part")
board.Name = "GuidanceBoard"
board.Size = Vector3.new(10, 6, 1)
board.Position = Vector3.new(26, 4, 6) -- off to the side so it does not block the spawn
board.Anchored = true
board.Color = Color3.fromRGB(25, 25, 50)
board.Parent = workspace

local sg = Instance.new("SurfaceGui")
sg.Parent = board
local label = Instance.new("TextLabel")
label.Parent = sg
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = "TODAY'S PLAN\nFollow the gold arrow.\nOr explore freely."
label.TextScaled = true
label.Font = Enum.Font.FredokaOne
label.TextColor3 = Color3.new(1, 1, 1)

return Guidance
