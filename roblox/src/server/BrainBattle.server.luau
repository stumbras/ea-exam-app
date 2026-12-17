-- BrainBattle.server.luau
-- Simple multiplayer arena stub. Uses pure BattleRules.
-- Full arena zone and matchmaking come in the next pass.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local BattleRules = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BattleRules"))
local QuizEngine = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("QuizEngine"))

local BrainBattle = {}

local matches = {} -- [matchId] = {players, scores, questions}

function BrainBattle.startMatch(players: {Player}, subject: string)
	local scores = {}
	for _, p in players do
		scores[p.Name] = 0
	end
	-- Placeholder: real questions from QuizEngine.pickRound later
	print("[BrainBattle] match started for", #players, "players on", subject)
	return scores
end

function BrainBattle.recordAnswer(matchScores, playerName: string, correct: boolean, timeLeft: number, maxTime: number)
	local add = BattleRules.score(correct, timeLeft, maxTime)
	matchScores[playerName] = (matchScores[playerName] or 0) + add
	return add
end

function BrainBattle.finish(matchScores)
	return BattleRules.winner(matchScores)
end

return BrainBattle
