-- BrainBattle.server.luau
-- Arena match logic for 2-8 players.
-- Uses pure BattleRules and QuizEngine for questions.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BattleRules = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BattleRules"))
local QuizEngine = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("QuizEngine"))
local Bank = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("QuestionBank"))

local BrainBattle = {}

local lobby = {}
local active = nil

function BrainBattle.join(plr: Player)
	if not table.find(lobby, plr) then
		table.insert(lobby, plr)
	end
	plr:SetAttribute("InBattleLobby", true)
end

function BrainBattle.leave(plr: Player)
	local i = table.find(lobby, plr)
	if i then
		table.remove(lobby, i)
	end
	plr:SetAttribute("InBattleLobby", false)
end

function BrainBattle.canStart(): boolean
	return #lobby >= 2 and #lobby <= 8 and active == nil
end

function BrainBattle.start(subject: string)
	if not BrainBattle.canStart() then return nil end
	local scores = {}
	for _, p in lobby do
		scores[p.Name] = 0
	end
	local rows = Bank[subject] or Bank.sci
	local questions = QuizEngine.pickRound(rows, subject, 0, math.random, {})
	active = { players = table.clone(lobby), scores = scores, questions = questions, index = 1 }
	lobby = {}
	return active
end

function BrainBattle.answer(plr: Player, correct: boolean, timeLeft: number, maxTime: number)
	if not active then return end
	local add = BattleRules.score(correct, timeLeft, maxTime)
	active.scores[plr.Name] = (active.scores[plr.Name] or 0) + add
	return add
end

function BrainBattle.finish()
	if not active then return nil end
	local winner = BattleRules.winner(active.scores)
	local result = { winner = winner, scores = active.scores }
	active = nil
	return result
end

Players.PlayerRemoving:Connect(function(plr)
	BrainBattle.leave(plr)
end)

return BrainBattle
