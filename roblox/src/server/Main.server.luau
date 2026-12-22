--!strict
-- Becoming Genius (Roblox) server: profiles, quiz rounds checked on the server, endless levels, hub island, leaderboard.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bank = require(Shared:WaitForChild("QuestionBank")) :: any
local Build = require(Shared:WaitForChild("Build")) :: any
local Config = require(Shared:WaitForChild("Config")) :: any
local Quiz = require(Shared:WaitForChild("QuizEngine")) :: any
local Hub = require(script.Parent:WaitForChild("HubBuilder")) :: any

-- DataStores throw in a place that is not published (or has API access off). Then the game still runs, it just doesn't save.
local function openStore(open: () -> any): any
	local ok, s = pcall(open)
	if ok then
		return s
	end
	warn("[Becoming Genius] DataStores unavailable, progress will not be saved:", s)
	return nil
end
local store = openStore(function()
	return DataStoreService:GetDataStore("BecomingGenius_v1")
end)
local board = openStore(function()
	return DataStoreService:GetOrderedDataStore("BecomingGenius_XP_v1")
end)

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage
local function rf(name: string): RemoteFunction
	local r = Instance.new("RemoteFunction")
	r.Name = name
	r.Parent = remotes
	return r
end
local function re(name: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local StartRound, Answer, GetProfile = rf("StartRound"), rf("Answer"), rf("GetProfile")
local OpenSubject = re("OpenSubject") -- server -> client when a player steps into a portal

type Profile = {
	xp: number,
	coins: number,
	lv: { [string]: number },
	seen: { [string]: { [string]: boolean } },
	streak: number,
	lastDay: number,
	-- Island systems (AppPort, Reward Theater, careers, fights) keep these in plr.AppData / attributes;
	-- they are copied here so they are saved with the profile.
	tickets: number?,
	appLevel: number?,
	reels: { [string]: boolean }?,
	freeReelDay: number?,
	bonusDay: number?,
	loginStreak: number?,
	vipTicketDay: number?,
	skyDone: { [string]: boolean }?,
	-- Build 71: city progress (CityGems, Guidance) is saved too
	gems: number?,
	gemsSpent: number?,
	planStep: number?,
	planDay: number?,
	-- Build 87: Ticket Shop (Shop.server.luau)
	owned: { [string]: boolean }?,
	stamps: { [string]: boolean }?, -- build 88: Travel Passport (Passport.server.luau)
	equip: { [string]: any }?,
	pet: { [string]: any }?, -- build 107: Pet_ attributes (Pets.server.luau): kind, names, happiness, trick skills
}
local profiles: { [Player]: Profile } = {}
local rounds: { [Player]: any } = {}
local lastAsk: { [Player]: number } = {}

local function blank(): Profile
	return { xp = 0, coins = 0, lv = {}, seen = {}, streak = 0, lastDay = 0 }
end
local function today(): number
	return math.floor(os.time() / 86400)
end

local function retry<T>(fn: () -> T): (boolean, T?)
	for i = 1, 3 do
		local ok, res = pcall(fn)
		if ok then
			return true, res
		end
		task.wait(i)
	end
	return false, nil
end

local function genius(p: Profile, plr: Player?): number
	local t = 0
	for _, v in p.lv do
		t += v
	end
	-- build 119: exploring makes you a genius too: every 2 real places discovered = +1 Genius Level
	if plr then
		local found = 0
		for k, v in plr:GetAttributes() do
			if v == true and string.sub(k, 1, 9) == "Stamp_lm_" then
				found += 1
			end
		end
		t += found // 2
	end
	return t
end

local function refresh(plr: Player)
	local p = profiles[plr]
	local ls = plr:FindFirstChild("leaderstats")
	if not (p and ls) then
		return
	end
	local xpValue = ls:FindFirstChild("XP") :: IntValue
	xpValue.Value = p.xp
	local levelValue = ls:FindFirstChild("Genius Level") :: IntValue
	local level = genius(p, plr)
	levelValue.Value = level
	plr:SetAttribute("GeniusLevel", level)
	plr:SetAttribute("Streak", p.streak)
end

local function appValue(plr: Player, name: string): IntValue
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	local v = d:FindFirstChild(name) :: IntValue?
	if not v then
		local nv = Instance.new("IntValue")
		nv.Name = name
		nv.Parent = d
		return nv
	end
	return v
end

-- Copy island data (tickets, level, unlocked reels) from the player into the profile.
local function collectApp(plr: Player, p: Profile)
	p.tickets = appValue(plr, "Tickets").Value
	p.appLevel = appValue(plr, "Level").Value
	local reels = p.reels or {}
	for k, v in plr:GetAttributes() do
		if string.sub(k, 1, 9) == "Unlocked_" and v == true then
			reels[string.sub(k, 10)] = true
		end
	end
	p.reels = reels
	p.freeReelDay = plr:GetAttribute("FreeReelDay") or p.freeReelDay
	p.gems = plr:GetAttribute("Gems") or p.gems
	p.gemsSpent = plr:GetAttribute("GemsSpent") or p.gemsSpent
	p.planStep = plr:GetAttribute("PlanStep") or p.planStep
	p.planDay = today()
	p.bonusDay = plr:GetAttribute("BonusDay") or p.bonusDay
	p.loginStreak = plr:GetAttribute("LoginStreak") or p.loginStreak
	local vipDay = plr:GetAttribute("VipTicketDay")
	if type(vipDay) == "number" then
		p.vipTicketDay = vipDay
	end
	local sky = p.skyDone or {}
	for k, v in plr:GetAttributes() do
		if string.sub(k, 1, 8) == "SkyDone_" and v == true then
			sky[string.sub(k, 9)] = true
		end
	end
	p.skyDone = sky
	local owned = p.owned or {}
	for k, v in plr:GetAttributes() do
		if string.sub(k, 1, 6) == "Owned_" and v == true then
			owned[string.sub(k, 7)] = true
		end
	end
	p.owned = owned
	local stamps = p.stamps or {}
	for k, v in plr:GetAttributes() do
		if string.sub(k, 1, 6) == "Stamp_" and v == true then
			stamps[string.sub(k, 7)] = true
		end
	end
	p.stamps = stamps
	-- build 107: pets (every attribute starting Pet_ that is a number, string or true/false)
	local pet = {}
	for k, v in plr:GetAttributes() do
		if string.sub(k, 1, 4) == "Pet_" and (type(v) == "number" or type(v) == "string" or type(v) == "boolean") then
			pet[string.sub(k, 5)] = v
		end
	end
	p.pet = pet
	p.equip = {
		paint = plr:GetAttribute("Equip_Paint"),
		pet = plr:GetAttribute("Equip_Pet"),
		glow = plr:GetAttribute("Equip_Glow") == true,
		trail = plr:GetAttribute("Equip_Trail") == true,
	}
end

-- Put saved island data back on the player when they join.
local function restoreApp(plr: Player, p: Profile)
	appValue(plr, "Tickets").Value = p.tickets or 0
	appValue(plr, "Level").Value = math.max(p.appLevel or 1, 1)
	for id in p.reels or {} do
		plr:SetAttribute("Unlocked_" .. id, true)
	end
	if p.freeReelDay then
		plr:SetAttribute("FreeReelDay", p.freeReelDay)
	end
	plr:SetAttribute("BonusDay", p.bonusDay or 0)
	plr:SetAttribute("Gems", p.gems or 0)
	plr:SetAttribute("GemsSpent", p.gemsSpent or 0)
	-- Today's Plan starts again each day
	plr:SetAttribute("PlanStep", if p.planDay == today() then (p.planStep or 1) else 1)
	plr:SetAttribute("LoginStreak", p.loginStreak or 0)
	plr:SetAttribute("VipTicketDay", p.vipTicketDay or 0)
	for id in p.skyDone or {} do
		plr:SetAttribute("SkyDone_" .. id, true)
	end
	for id in p.owned or {} do
		plr:SetAttribute("Owned_" .. id, true)
	end
	for id in p.stamps or {} do
		plr:SetAttribute("Stamp_" .. id, true)
	end
	for k, v in p.pet or {} do
		if type(k) == "string" and (type(v) == "number" or type(v) == "string" or type(v) == "boolean") then
			plr:SetAttribute("Pet_" .. k, v)
		end
	end
	plr:SetAttribute("PetLoaded", true) -- build 107: Pets.server.luau waits for this before showing the pet
	local equip = p.equip or {}
	if type(equip.paint) == "string" then
		plr:SetAttribute("Equip_Paint", equip.paint)
	end
	if type(equip.pet) == "string" then
		plr:SetAttribute("Equip_Pet", equip.pet)
	end
	plr:SetAttribute("Equip_Glow", equip.glow == true)
	plr:SetAttribute("Equip_Trail", equip.trail == true)
end

local function save(plr: Player)
	local p = profiles[plr]
	if not p then
		return
	end
	collectApp(plr, p)
	if store then
		retry(function()
			return store:UpdateAsync("u" .. plr.UserId, function()
				return p
			end)
		end)
	end
	if board then
		retry(function()
			return board:SetAsync("u" .. plr.UserId, p.xp)
		end)
	end
end

Players.PlayerAdded:Connect(function(plr)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = plr
	local xp = Instance.new("IntValue")
	xp.Name = "XP"
	xp.Parent = ls
	local gl = Instance.new("IntValue")
	gl.Name = "Genius Level"
	gl.Parent = ls
	local ver = Instance.new("IntValue")
	ver.Name = "Version"
	ver.Value = Build.number
	ver.Parent = ls
	local ok, saved = false, nil :: any
	if store then
		ok, saved = retry(function()
			return store:GetAsync("u" .. plr.UserId)
		end)
	end
	local p: Profile = if ok and type(saved) == "table" then saved :: Profile else blank()
	p.lv = p.lv or {}
	p.seen = p.seen or {}
	p.streak = p.streak or 0
	p.lastDay = p.lastDay or 0
	profiles[plr] = p
	restoreApp(plr, p)
	refresh(plr)
	plr:SetAttribute("ProfileLoaded", true)
	plr.CharacterAdded:Connect(function(ch)
		Hub.title(ch, plr)
	end)
	if plr.Character then
		Hub.title(plr.Character, plr)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	save(plr)
	profiles[plr] = nil
	rounds[plr] = nil
	lastAsk[plr] = nil
end)
game:BindToClose(function()
	for _, plr in Players:GetPlayers() do
		save(plr)
	end
end)
task.spawn(function()
	while true do
		task.wait(60)
		for _, plr in Players:GetPlayers() do
			save(plr)
		end
	end
end)

local function public(q: any, i: number, total: number, limit: number?)
	return { q = q.q, choices = q.choices, n = i, total = total, limit = limit }
end

StartRound.OnServerInvoke = function(plr, subject)
	local p = profiles[plr]
	if not p or type(subject) ~= "string" then
		return nil
	end
	if subject ~= "math" and not Bank[subject] then
		return nil
	end
	local now = os.clock()
	if lastAsk[plr] and now - lastAsk[plr] < 0.5 then
		return nil
	end
	lastAsk[plr] = now
	local level = p.lv[subject] or 0
	p.seen[subject] = p.seen[subject] or {}
	local list = Quiz.pickRound(Bank[subject], subject, level, math.random, p.seen[subject])
	if #list == 0 then
		return nil
	end
	local limit = if subject == "math"
		then (if level >= 30 then math.max(8, 30 - (level - 30)) else nil)
		else Quiz.timeLimit(Bank[subject], level)
	rounds[plr] = { subject = subject, list = list, i = 1, right = 0, limit = limit, t0 = os.clock() }
	return { level = level + 1, first = public(list[1], 1, #list, limit), mastery = limit ~= nil }
end

Answer.OnServerInvoke = function(plr, choice)
	local r, p = rounds[plr], profiles[plr]
	if not (r and p) or type(choice) ~= "string" then
		return nil
	end
	local q = r.list[r.i]
	if not q then
		return nil
	end
	local late = r.limit and (os.clock() - r.t0) > r.limit + 1.5
	local ok = (choice == q.answer) and not late
	if ok then
		r.right += 1
		p.xp += Config.XpPerCorrect
	end
	-- Let island systems react (AppPort gives a ticket per correct answer and adapts the level).
	local answered = ServerStorage:FindFirstChild("QuizAnswered") :: BindableEvent?
	if answered then
		answered:Fire(plr, ok, r.subject)
	end
	if r.subject ~= "math" then
		p.seen[r.subject][q.q] = true
	end
	r.i += 1
	r.t0 = os.clock()
	local res: any = { ok = ok, late = late, correct = q.answer, fact = q.fact }
	local nextQ = r.list[r.i]
	if nextQ then
		res.nextQ = public(nextQ, r.i, #r.list, r.limit)
	else
		res.done, res.right, res.total = true, r.right, #r.list
		if Quiz.passed(r.right) then
			p.lv[r.subject] = (p.lv[r.subject] or 0) + 1
			p.coins += Config.CoinsPerRound
			res.levelUp = p.lv[r.subject] + 1
			local d = today()
			if p.lastDay ~= d then
				p.streak = if p.lastDay == d - 1 then p.streak + 1 else 1
				p.lastDay = d
			end
		end
		rounds[plr] = nil
		task.spawn(save, plr)
	end
	refresh(plr)
	return res
end

GetProfile.OnServerInvoke = function(plr)
	local p = profiles[plr]
	if not p then
		return nil
	end
	return { xp = p.xp, coins = p.coins, lv = p.lv, streak = p.streak, genius = genius(p) }
end

local ZoneBuilder = require(script.Parent:WaitForChild("ZoneBuilder"))
ZoneBuilder.buildAll()

Hub.build(Config, function(plr: Player, subject: string)
	OpenSubject:FireClient(plr, subject)
end)
-- Other server scripts award XP through this, so it lands in the saved profile
-- (writing leaderstats.XP directly is overwritten by refresh()).
local quizAnswered = Instance.new("BindableEvent")
quizAnswered.Name = "QuizAnswered"
quizAnswered.Parent = ServerStorage

local awardXP = Instance.new("BindableEvent")
awardXP.Name = "AwardXP"
awardXP.Event:Connect(function(plr: Player, amount: number)
	local p = profiles[plr]
	if p and typeof(amount) == "number" and amount > 0 then
		p.xp += math.floor(amount)
		refresh(plr)
	end
end)
awardXP.Parent = ServerStorage

if RunService:IsStudio() then
	print("[Becoming Genius] server ready; questions loaded for", #Config.Subjects, "subjects")
end
