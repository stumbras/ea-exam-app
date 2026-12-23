-- GameLogic.server.luau
-- Smart full game logic.
-- Adaptive rewards, streak bonuses, combo multipliers, smart ticket economy.
-- Learns from player performance like the web app.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rewards = require(ReplicatedStorage.Shared.Rewards)
local TicketGate = require(ReplicatedStorage.Shared.TicketGate)
local DailyChest = require(ReplicatedStorage.Shared.DailyChest)
local SpaceExplorer = require(ReplicatedStorage.Shared.SpaceExplorer)
local MathArena = require(ReplicatedStorage.Shared.MathArena)
local WordTower = require(ReplicatedStorage.Shared.WordTower)
local DailyGoal = require(ReplicatedStorage.Shared.DailyGoal)
local Badges = require(ReplicatedStorage.Shared.Badges)

local GameLogic = {}

local profiles = {}

local function getProfile(plr)
	if not profiles[plr] then
		profiles[plr] = {
			xp = 0, coins = 0, tickets = 3, streak = 0, lv = {},
			spaceDest = 1, mathStreak = 0, wordStreak = 0,
			chestOpened = false, combo = 0, bestCombo = 0,
			todayCorrect = 0, todayMinutes = 0,
		}
	end
	return profiles[plr]
end

function GameLogic.setProfiles(p)
	profiles = p
end

-- Smart quiz reward: base + level + combo bonus
function GameLogic.onQuizCorrect(plr, subject, level)
	local p = getProfile(plr)
	p.combo = (p.combo or 0) + 1
	p.bestCombo = math.max(p.bestCombo or 0, p.combo)
	p.todayCorrect = (p.todayCorrect or 0) + 1

	local base = Rewards.quizCorrect(level or 0)
	local comboBonus = math.floor(p.combo / 3) -- every 3 combo = +1 coin
	local r = {
		xp = base.xp + math.floor(p.combo * 0.5),
		coins = base.coins + comboBonus,
	}
	p.xp += r.xp
	p.coins += r.coins
	p.lv = p.lv or {}
	p.lv[subject] = (p.lv[subject] or 0)

	plr:SetAttribute("XP", p.xp)
	plr:SetAttribute("Coins", p.coins)
	plr:SetAttribute("Combo", p.combo)
	return r
end

function GameLogic.onQuizWrong(plr)
	local p = getProfile(plr)
	p.combo = 0
	plr:SetAttribute("Combo", 0)
end

-- Smart ticket: refund 1 ticket if player scores high in a premium activity
function GameLogic.tryActivity(plr, activityKey)
	local p = getProfile(plr)
	if plr:GetAttribute("Vip") == true then
		return true, p.tickets or 0
	end
	local ok, left = TicketGate.tryEnter(p.tickets or 0, activityKey)
	if ok then
		p.tickets = left
		plr:SetAttribute("Tickets", left)
	end
	return ok, left
end

function GameLogic.rewardHighScore(plr, activityKey, scoreRatio)
	-- scoreRatio 0-1. If >= 0.8 on a ticket activity, refund the ticket
	if scoreRatio >= 0.8 and TicketGate.needsTicket(activityKey) then
		local p = getProfile(plr)
		p.tickets = (p.tickets or 0) + 1
		plr:SetAttribute("Tickets", p.tickets)
		return true
	end
	return false
end

function GameLogic.openChest(plr)
	local p = getProfile(plr)
	local result = DailyChest.open(p.streak or 0, p.chestOpened)
	if result then
		-- Streak bonus already in DailyChest; add small XP too
		p.coins += result.coins
		p.tickets += result.tickets
		p.xp += 5
		p.chestOpened = true
		plr:SetAttribute("Coins", p.coins)
		plr:SetAttribute("Tickets", p.tickets)
		plr:SetAttribute("XP", p.xp)
	end
	return result
end

function GameLogic.mathAnswer(plr, correct)
	local p = getProfile(plr)
	p.mathStreak = MathArena.onAnswer(p.mathStreak or 0, correct)
	if correct then
		GameLogic.onQuizCorrect(plr, "math", p.lv.math or 0)
	else
		GameLogic.onQuizWrong(plr)
	end
	plr:SetAttribute("MathStreak", p.mathStreak)
	plr:SetAttribute("MathSpeed", MathArena.speed(p.mathStreak))
	return p.mathStreak
end

function GameLogic.wordAnswer(plr, correct)
	local p = getProfile(plr)
	p.wordStreak = WordTower.onAnswer(p.wordStreak or 0, correct)
	if correct then
		GameLogic.onQuizCorrect(plr, "eng", p.lv.eng or 0)
	else
		GameLogic.onQuizWrong(plr)
	end
	plr:SetAttribute("WordStreak", p.wordStreak)
	plr:SetAttribute("WordHeight", WordTower.height(p.wordStreak))
	return p.wordStreak
end

function GameLogic.spaceAdvance(plr, streak)
	local p = getProfile(plr)
	local idx, advanced, fact = SpaceExplorer.onCorrect(p.spaceDest or 1, streak)
	if advanced then
		p.spaceDest = idx
		local dest = SpaceExplorer.current(idx)
		plr:SetAttribute("SpaceDest", dest.key)
		-- Bonus for reaching a new planet
		p.xp += 25
		p.coins += 10
		plr:SetAttribute("XP", p.xp)
		plr:SetAttribute("Coins", p.coins)
	end
	return advanced, fact
end

-- Suggest next activity based on weakest subject (smart path)
function GameLogic.suggestNext(plr)
	local p = getProfile(plr)
	local weakest, low = "math", 999
	for sub, lv in pairs(p.lv or {}) do
		if lv < low then
			low = lv
			weakest = sub
		end
	end
	return weakest
end

function GameLogic.checkBadges(plr)
	local p = getProfile(plr)
	return Badges.check(p)
end

function GameLogic.dailyProgress(plr)
	local p = getProfile(plr)
	return DailyGoal.progress(p.todayMinutes or 0, p.todayCorrect or 0, 30, 20)
end

Players.PlayerRemoving:Connect(function(plr)
	profiles[plr] = nil
end)

-- Remotes: Main.server.luau creates the Remotes folder; wait for it so there is only one.
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local function rf(name)
	local r = remotes:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteFunction")
		r.Name = name
		r.Parent = remotes
	end
	return r
end

rf("TryActivity").OnServerInvoke = function(plr, key)
	return GameLogic.tryActivity(plr, key)
end
rf("OpenChest").OnServerInvoke = function(plr)
	return GameLogic.openChest(plr)
end
-- Lets other server scripts (the Daily Chest pad) open a chest for a player.
local chestBindable = Instance.new("BindableFunction")
chestBindable.Name = "OpenChestServer"
chestBindable.OnInvoke = function(plr)
	return GameLogic.openChest(plr)
end
chestBindable.Parent = game:GetService("ServerStorage")
local suggestBindable = Instance.new("BindableFunction")
suggestBindable.Name = "SuggestNextServer"
suggestBindable.OnInvoke = function(plr)
	return GameLogic.suggestNext(plr)
end
suggestBindable.Parent = game:GetService("ServerStorage")
-- Anti-cheat (build 18): the client must never tell the server an answer was right.
-- No screen in the game calls this remote; real math answers go through the server-checked
-- quiz (Main Answer, Activities answer tokens). It stays only so old clients do not error,
-- and it gives nothing: no XP, no tickets, no streak.
rf("MathAnswer").OnServerInvoke = function(plr, _claimed)
	local p = getProfile(plr)
	return p.mathStreak or 0
end
rf("SuggestNext").OnServerInvoke = function(plr)
	return GameLogic.suggestNext(plr)
end
rf("DailyProgress").OnServerInvoke = function(plr)
	return GameLogic.dailyProgress(plr)
end

return GameLogic
