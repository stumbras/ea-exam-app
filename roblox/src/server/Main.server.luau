-- Becoming Genius (Roblox) server: quiz rounds, XP, levels per subject, saved progress, leaderboard stats.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bank = require(Shared:WaitForChild("QuestionBank"))
local Config = require(Shared:WaitForChild("Config"))

local store = DataStoreService:GetDataStore("BecomingGenius_v1")
local remotes = Instance.new("Folder"); remotes.Name = "Remotes"; remotes.Parent = ReplicatedStorage
local StartRound = Instance.new("RemoteFunction"); StartRound.Name = "StartRound"; StartRound.Parent = remotes
local Answer = Instance.new("RemoteFunction"); Answer.Name = "Answer"; Answer.Parent = remotes

local data = {}   -- [player] = {xp, coins, lv = {sci=0,...}}
local rounds = {} -- [player] = {subject, list, i, right}

local function topTier(subject)
	local t = 1
	for _, r in ipairs(Bank[subject] or {}) do if r[1] > t then t = r[1] end end
	return t
end

local function pick(subject, level)
	local rows = Bank[subject]
	if not rows then return {} end
	local tier = math.min(topTier(subject), 1 + math.floor(level / Config.LevelsPerTier))
	local pool = {}
	for _, r in ipairs(rows) do if r[1] == tier or (r[1] == tier - 1 and #pool < 3) then table.insert(pool, r) end end
	local out = {}
	for _ = 1, Config.QuestionsPerRound do
		if #pool == 0 then break end
		table.insert(out, table.remove(pool, math.random(#pool)))
	end
	return out
end

local function public(row)
	local choices = { row[3], row[4], row[5], row[6] }
	for i = #choices, 2, -1 do local j = math.random(i); choices[i], choices[j] = choices[j], choices[i] end
	return { q = row[2], choices = choices }
end

local function stats(p)
	local ls = Instance.new("Folder"); ls.Name = "leaderstats"; ls.Parent = p
	local xp = Instance.new("IntValue"); xp.Name = "XP"; xp.Parent = ls
	local lv = Instance.new("IntValue"); lv.Name = "Genius Level"; lv.Parent = ls
	return ls
end

local function refresh(p)
	local d, ls = data[p], p:FindFirstChild("leaderstats")
	if not (d and ls) then return end
	ls.XP.Value = d.xp
	local total = 0
	for _, v in pairs(d.lv) do total += v end
	ls["Genius Level"].Value = total
end

Players.PlayerAdded:Connect(function(p)
	stats(p)
	local ok, saved = pcall(function() return store:GetAsync("u" .. p.UserId) end)
	data[p] = (ok and saved) or { xp = 0, coins = 0, lv = {} }
	refresh(p)
end)

local function save(p)
	local d = data[p]
	if d then pcall(function() store:SetAsync("u" .. p.UserId, d) end) end
end
Players.PlayerRemoving:Connect(function(p) save(p); data[p] = nil; rounds[p] = nil end)
game:BindToClose(function() for _, p in ipairs(Players:GetPlayers()) do save(p) end end)

StartRound.OnServerInvoke = function(p, subject)
	local d = data[p]
	if not d or not Bank[subject] then return nil end
	local level = d.lv[subject] or 0
	local list = pick(subject, level)
	rounds[p] = { subject = subject, list = list, i = 1, right = 0 }
	return { level = level + 1, total = #list, first = list[1] and public(list[1]) }
end

Answer.OnServerInvoke = function(p, choice)
	local r, d = rounds[p], data[p]
	if not (r and d) then return nil end
	local row = r.list[r.i]
	if not row then return nil end
	local ok = choice == row[3]
	if ok then r.right += 1; d.xp += Config.XpPerCorrect end
	r.i += 1
	local res = { ok = ok, correct = row[3], fact = row[7], nextQ = r.list[r.i] and public(r.list[r.i]) }
	if not res.nextQ then
		res.done = true
		res.right = r.right
		if r.right >= math.ceil(#r.list * 0.8) then
			d.lv[r.subject] = (d.lv[r.subject] or 0) + 1   -- levels never run out: past the top tier rounds stay at the hardest mix
			d.coins += Config.CoinsPerRound
			res.levelUp = d.lv[r.subject] + 1
		end
		rounds[p] = nil
		save(p)
	end
	refresh(p)
	return res
end
