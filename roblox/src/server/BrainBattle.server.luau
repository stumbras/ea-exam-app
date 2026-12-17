-- BrainBattle.server.luau
-- Robust multiplayer Brain Battle.
-- 2-8 players, same 7 questions, live scores, speed bonus, XP to winner.
-- Remotes for join, start, answer, and results.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BattleRules = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BattleRules"))
local BattleMatch = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BattleMatch"))
local QuizEngine = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("QuizEngine"))
local Bank = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("QuestionBank"))

local BrainBattle = {}

-- Bots are plain tables; real players are Player instances (reading p.IsBot on a Player errors).
local function isBot(p): boolean
	return typeof(p) ~= "Instance"
end

local lobby = {}
local active = nil
-- Main.server.luau creates the Remotes folder; wait for it so there is only one.
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local function re(name)
	local r = remotes:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = remotes
	end
	return r
end

local JoinBattle = re("JoinBattle")
local StartBattle = re("StartBattle")
local BattleAnswer = re("BattleAnswer")
local BattleUpdate = re("BattleUpdate")
local BattleEnd = re("BattleEnd")

function BrainBattle.join(plr)
	if active then return false end
	if not table.find(lobby, plr) then
		table.insert(lobby, plr)
	end
	plr:SetAttribute("InBattleLobby", true)
	local names = {}
	for _, p in lobby do
		table.insert(names, p.Name)
	end
	BattleUpdate:FireAllClients({ type = "lobby", count = #lobby, names = names })
	return true
end

function BrainBattle.leave(plr)
	local i = table.find(lobby, plr)
	if i then
		table.remove(lobby, i)
	end
	plr:SetAttribute("InBattleLobby", false)
end

function BrainBattle.start(subject)
	if #lobby < 2 or active then return nil end
	local code = BattleMatch.makeCode(math.random)
	local rows = Bank[subject] or Bank.sci or {}
	local questions = {}
	for _ = 1, 7 do
		local round = QuizEngine.pickRound(rows, subject or "sci", 0, math.random, {})
		if round[1] then
			table.insert(questions, round[1])
		end
	end
	local scores = {}
	local players = table.clone(lobby)
	for _, p in players do
		scores[p.Name] = 0
		if not isBot(p) then
			p:SetAttribute("InBattle", true)
		end
	end
	active = {
		code = code,
		players = players,
		scores = scores,
		questions = questions,
		index = 1,
		startTime = os.clock(),
	}
	lobby = {}
	BattleUpdate:FireAllClients({
		type = "start",
		code = code,
		question = questions[1],
		index = 1,
		total = #questions,
	})
	BrainBattle.botAnswer()
	return active
end

function BrainBattle.answer(plr, choice, timeLeft)
	if not active then return end
	-- Only players in this match can answer.
	if not table.find(active.players, plr) then return end
	local q = active.questions[active.index]
	if not q then return end
	local correct = (choice == q.answer)
	local add = BattleRules.score(correct, timeLeft or 10, 15)
	active.scores[plr.Name] = (active.scores[plr.Name] or 0) + add
	BattleUpdate:FireAllClients({
		type = "score",
		player = plr.Name,
		add = add,
		scores = active.scores,
		correct = correct,
	})
	-- Advance if all answered or timeout (simple: advance on any for now)
	active.index += 1
	if active.index > #active.questions then
		BrainBattle.finish()
	else
		BattleUpdate:FireAllClients({
			type = "next",
			question = active.questions[active.index],
			index = active.index,
		})
		BrainBattle.botAnswer()
	end
	return add
end

function BrainBattle.finish()
	if not active then return end
	local winner = BattleRules.winner(active.scores)
	local rewards = {}
	for _, p in active.players do
		local won = (p.Name == winner)
		local r = BattleMatch.rewards(math.floor((active.scores[p.Name] or 0) / 10), won)
		rewards[p.Name] = r
		if not isBot(p) then
			p:SetAttribute("InBattle", false)
		end
		-- XP would be applied by GameLogic
	end
	BattleEnd:FireAllClients({
		winner = winner,
		scores = active.scores,
		rewards = rewards,
		code = active.code,
	})
	active = nil
end

local BOT_NAMES = { "Nova", "Pixel", "Atlas", "Luna" }

function BrainBattle.addBots(count)
	count = math.clamp(count or 1, 1, 3)
	for i = 1, count do
		local name = BOT_NAMES[i] or ("Bot" .. i)
		-- Fake player-like entry
		local exists = false
		for _, p in lobby do
			if p.Name == name then
				exists = true
			end
		end
		if not exists then
			table.insert(lobby, { Name = name, UserId = -i, IsBot = true })
		end
	end
	BattleUpdate:FireAllClients({ type = "lobby", count = #lobby })
end

function BrainBattle.botAnswer()
	if not active then return end
	for _, p in active.players do
		if isBot(p) then
			task.delay(math.random(2, 6), function()
				if active then
					local correct = math.random() > 0.35
					local timeLeft = math.random(4, 12)
					local add = BattleRules.score(correct, timeLeft, 15)
					active.scores[p.Name] = (active.scores[p.Name] or 0) + add
					BattleUpdate:FireAllClients({
						type = "score",
						player = p.Name,
						add = add,
						scores = active.scores,
						correct = correct,
					})
				end
			end)
		end
	end
end

JoinBattle.OnServerEvent:Connect(function(plr)
	BrainBattle.join(plr)
end)

StartBattle.OnServerEvent:Connect(function(plr, subject)
	if table.find(lobby, plr) then
		BrainBattle.start(subject or "sci")
	end
end)

BattleAnswer.OnServerEvent:Connect(function(plr, choice, timeLeft)
	BrainBattle.answer(plr, choice, timeLeft)
end)

Players.PlayerRemoving:Connect(function(plr)
	BrainBattle.leave(plr)
end)

local AddBots = re("AddBots")
AddBots.OnServerEvent:Connect(function(_plr, count)
	BrainBattle.addBots(if typeof(count) == "number" then count else 1)
end)

-- SoloMultiFun (server) adds bots through this; FireServer only works from a client.
local addBotsServer = Instance.new("BindableEvent")
addBotsServer.Name = "AddBotsServer"
addBotsServer.Event:Connect(function(count)
	BrainBattle.addBots(count)
end)
addBotsServer.Parent = game:GetService("ServerStorage")

return BrainBattle
