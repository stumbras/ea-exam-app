-- Activities.server.luau
-- Career Lab and Genius Shorts. Standing on a pad is handled by the client button.
-- This script checks answers and never trusts the client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CareerLab = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CareerLab"))
local Shorts = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Shorts"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")

local function remote(name)
	local r = remotes:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = remotes
	end
	return r
end

local press = remote("ScreenPress")
local openEv = remote("ActivityOpen")
local answerEv = remote("ActivityAnswer")

local function ticket(plr, key)
	if plr:GetAttribute(key) then
		return false
	end
	plr:SetAttribute(key, true)
	local data = plr:FindFirstChild("AppData")
	if not data then
		data = Instance.new("Folder")
		data.Name = "AppData"
		data.Parent = plr
	end
	local t = data:FindFirstChild("Tickets")
	if not t then
		t = Instance.new("IntValue")
		t.Name = "Tickets"
		t.Value = 0
		t.Parent = data
	end
	t.Value += 1
	return true
end

local function sendCareer(plr)
	local items = {}
	for _, job in CareerLab.all() do
		table.insert(items, { label = job.title, action = "career:" .. job.id })
	end
	openEv:FireClient(plr, {
		kind = "menu",
		title = "Career Lab",
		body = "Pick a job. One question. A right answer earns a ticket.",
		items = items,
	})
end

local function sendJob(plr, id)
	local job = CareerLab.get(id)
	if not job then
		return
	end
	openEv:FireClient(plr, {
		kind = "ask",
		title = job.title,
		body = job.prompt,
		choices = job.choices,
		token = "career:" .. job.id,
	})
end

local shownAt = {}

local function tooSoon(plr): boolean
	local at = shownAt[plr]
	return at ~= nil and os.clock() - at < 0.45
end

local function markShown(plr)
	shownAt[plr] = os.clock()
end

local function sendShortList(plr)
	local items = {}
	for _, short in Shorts.all() do
		table.insert(items, { label = short.emoji .. " " .. short.title, action = "short:" .. short.id })
	end
	markShown(plr)
	openEv:FireClient(plr, {
		kind = "menu",
		title = "Genius Shorts",
		body = "Watch each fact. The check comes after the last one.",
		items = items,
	})
end

local sendCheck

local function sendShort(plr, id, step)
	local page = Shorts.page(id, step or 1)
	if not page then
		return
	end
	if page.kind == "check" then
		sendCheck(plr, id)
		return
	end
	markShown(plr)
	openEv:FireClient(plr, {
		kind = "read",
		title = page.title,
		body = page.body,
		button = page.button,
		action = page.action,
	})
end

sendCheck = function(plr, id)
	local short = Shorts.get(id)
	if not short then
		return
	end
	markShown(plr)
	openEv:FireClient(plr, {
		kind = "ask",
		title = short.title,
		body = short.question,
		choices = short.choices,
		token = "short:" .. short.id,
	})
end

local function tag(part, label, action)
	part:SetAttribute("ScreenButton", label)
	part:SetAttribute("ScreenAction", action)
end

local function pad(parent, name, pos, color, label, action)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(8, 1, 8)
	p.Position = pos
	p.Anchored = true
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Parent = parent
	tag(p, label, action)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(160, 48)
	gui.StudsOffset = Vector3.new(0, 6, 0)
	gui.MaxDistance = 80
	gui.Parent = p
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Text = label
	text.Parent = gui
	return p
end

local plaza = Instance.new("Folder")
plaza.Name = "PlazaPads"
plaza.Parent = workspace
pad(plaza, "BattlePad", Vector3.new(-36, 2.2, 26), Color3.fromRGB(250, 204, 21), "Battle vs bots", "battle")
pad(plaza, "CareerPad", Vector3.new(36, 2.2, 26), Color3.fromRGB(59, 130, 246), "Career Lab", "career")
pad(plaza, "ShortsPad", Vector3.new(-16, 2.2, 38), Color3.fromRGB(168, 85, 247), "Genius Shorts", "shorts")

press.OnServerEvent:Connect(function(plr, action)
	if type(action) ~= "string" or not plr.Parent then
		return
	end
	if tooSoon(plr) and action ~= "career" and action ~= "shorts" and action ~= "battle" then
		return
	end
	if action == "career" then
		sendCareer(plr)
		markShown(plr)
	elseif string.sub(action, 1, 7) == "career:" then
		sendJob(plr, string.sub(action, 8))
		markShown(plr)
	elseif action == "shorts" then
		sendShortList(plr)
	elseif string.sub(action, 1, 7) == "shortq:" then
		local id = string.sub(action, 8)
		local page = Shorts.page(id, 99)
		if page and page.kind == "check" then
			sendCheck(plr, id)
		end
	elseif string.sub(action, 1, 6) == "short:" then
		local rest = string.sub(action, 7)
		local id, stepText = string.match(rest, "^([^:]+):(%d+)$")
		if id and stepText then
			sendShort(plr, id, tonumber(stepText))
		else
			sendShort(plr, rest, 1)
		end
	end
end)

answerEv.OnServerEvent:Connect(function(plr, token, choice)
	if type(token) ~= "string" or type(choice) ~= "string" or not plr.Parent then
		return
	end
	if string.sub(token, 1, 7) == "career:" then
		local id = string.sub(token, 8)
		local job = CareerLab.get(id)
		local ok = CareerLab.grade(id, choice)
		if not job or ok == nil then
			return
		end
		if ok then
			local first = ticket(plr, "CareerOk_" .. id)
			local extra = if first then "+1 ticket." else "You already earned that ticket."
			plr:SetAttribute("Coach", job.title .. " — nice. " .. extra)
		else
			plr:SetAttribute("Coach", "Not quite. The careful answer was: " .. job.answer)
		end
	elseif string.sub(token, 1, 6) == "short:" then
		local id = string.sub(token, 7)
		local short = Shorts.get(id)
		local ok = Shorts.grade(id, choice)
		if not short or ok == nil then
			return
		end
		if ok then
			local first = ticket(plr, "ShortOk_" .. id)
			local extra = if first then "+1 ticket." else "Already mastered."
			plr:SetAttribute("Coach", short.title .. " — you got it. " .. extra)
		else
			plr:SetAttribute("Coach", "Almost. It was: " .. short.answer)
		end
	end
end)

task.spawn(function()
	local zones = workspace:WaitForChild("ActivityZones", 40)
	local battle = zones and zones:FindFirstChild("BrainBattle")
	local join = battle and battle:FindFirstChild("JoinPad")
	if join and join:IsA("BasePart") then
		tag(join, "Battle vs bots", "battle")
	end
	local sims = workspace:WaitForChild("CareerSims", 20)
	if sims then
		local map = { hospital = "doctor", cyber = "cyber", circuit = "engineer", business = "business" }
		for _, part in sims:GetChildren() do
			if part:IsA("BasePart") and string.sub(part.Name, 1, 4) == "Sim_" then
				local id = map[string.sub(part.Name, 5)]
				local job = id and CareerLab.get(id)
				if job then
					tag(part, job.title, "career:" .. id)
				end
			end
		end
	end
	local paths = workspace:WaitForChild("CareerPaths", 20)
	if paths then
		for _, part in paths:GetChildren() do
			if part:IsA("BasePart") and string.sub(part.Name, 1, 7) == "Career_" then
				local id = string.sub(part.Name, 8)
				local job = CareerLab.get(id)
				if job then
					tag(part, job.title, "career:" .. id)
				end
			end
		end
	end
end)
