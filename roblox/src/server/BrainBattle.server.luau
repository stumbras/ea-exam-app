-- BrainBattle.server.luau
-- Brain Battle vs friends or bots. One player can start. A stuck match always ends.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BattleRules = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BattleRules"))
local BattleSession = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BattleSession"))
local QuizEngine = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("QuizEngine"))
local Bank = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("QuestionBank"))
local BattleDuel = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BattleDuel"))
local Arena = require(script.Parent.BattleArena)

local BrainBattle = {}

local session = BattleSession.new()
local humans = {}
local scores = {}
local questions = {}
local askedAt = 0
local duel = BattleDuel.new({})
local BOT_STYLE = {
	Nova = { right = 0.8, fast = { 8, 13 } },
	Pixel = { right = 0.62, fast = { 5, 11 } },
	Atlas = { right = 0.45, fast = { 2, 8 } },
}
local streaks = {} -- name -> right answers in a row; three in a row fires a mega beam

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

local function pid(plr)
	return "u" .. tostring(plr.UserId)
end

local function humansOf(match)
	local list = {}
	if not match then
		return list
	end
	for _, seat in match.players do
		local plr = humans[seat.id]
		if plr and plr.Parent then
			table.insert(list, plr)
		end
	end
	return list
end

local function tell(match, payload)
	for _, plr in humansOf(match) do
		BattleUpdate:FireClient(plr, payload)
	end
end

local function publicQuestion(q)
	if not q then
		return nil
	end
	return { q = q.q, choices = q.choices }
end

local function pickQuestions(subject)
	local key = subject or "sci"
	local rows = Bank[key] or Bank.sci or {}
	return QuizEngine.pickRound(rows, key, 0, math.random, {})
end

-- A correct answer fires a brain beam at a rival. Returns the text for the battle screen.
local function attack(name, add)
	if add <= 0 then
		streaks[name] = 0
		return nil
	end
	streaks[name] = (streaks[name] or 0) + 1
	local mega = streaks[name] >= 3
	if mega then
		streaks[name] = 0
	end
	local target = BattleDuel.target(duel, name, scores)
	local hit = target and BattleDuel.hit(duel, name, target, if mega then add * 2 else add)
	if not (target and hit) then
		return nil
	end
	if hit.bonus > 0 then
		scores[name] = (scores[name] or 0) + hit.bonus
	end
	Arena.strike(name, target, hit.ko or mega)
	Arena.shield(target, if hit.ko then BattleDuel.MAX_HP else hit.hp, BattleDuel.MAX_HP)
	Arena.board(scores, duel)
	if hit.ko then
		return name .. " knocked out " .. target .. "! +" .. tostring(hit.bonus) .. " bonus"
	end
	if mega then
		return "MEGA BEAM! " .. name .. " blasted " .. target .. "!"
	end
	return name .. " zapped " .. target .. "!"
end

local function finish(match)
	local winner = BattleRules.winner(scores)
	Arena.board(scores, duel, "Winner: " .. tostring(winner or "nobody"))
	task.delay(8, function()
		if not session.active then
			Arena.clear()
		end
	end)
	-- Build 33: tickets for every human who finished: 5 for first, 3 for second, 1 otherwise.
	local order = BattleRules.places(scores)
	local placeOf = {}
	for i, name in order do
		placeOf[name] = i
	end
	for _, plr in humansOf(match) do
		plr:SetAttribute("InBattle", false)
		plr:SetAttribute("InBattleLobby", false)
		local place = placeOf[plr.Name] or #order
		local won = BattleRules.reward(place)
		local data = plr:FindFirstChild("AppData")
		local bank = data and data:FindFirstChild("Tickets")
		if bank and bank:IsA("IntValue") then
			bank.Value += won
		else
			won = 0
		end
		if place == 1 then
			plr:SetAttribute("BattleWins", (plr:GetAttribute("BattleWins") or 0) + 1)
		end
		BattleEnd:FireClient(plr, { winner = winner, scores = scores, place = place, tickets = won })
	end
	scores = {}
	questions = {}
end

local scheduleBots

local function showQuestion()
	local match = session.active
	if not match then
		return
	end
	askedAt = os.clock()
	tell(match, {
		type = if match.index == 1 then "start" else "next",
		question = publicQuestion(questions[match.index]),
		index = match.index,
		total = match.questionCount,
	})
	scheduleBots(match.index)
end

-- Build 29: a short beat between questions, so the beam, the shield drop and
-- the "Correct!" line are seen before the next question replaces them.
local BEAT = 1.6
local function onStep(step, match)
	if step == "next" then
		askedAt = os.clock() + BEAT
		task.delay(BEAT, function()
			if session.active == match then
				showQuestion()
			end
		end)
	elseif step == "done" then
		task.delay(BEAT, function()
			finish(match)
		end)
	end
end

function scheduleBots(questionIndex)
	local match = session.active
	if not match then
		return
	end
	for _, seat in match.players do
		if seat.bot then
			local botId = seat.id
			local botName = seat.name
			task.delay(1.5 + math.random(), function()
				local live = session.active
				if not live or live.index ~= questionIndex then
					return
				end
				local step = BattleSession.noteAnswer(session, botId)
				if step == "ignored" then
					return
				end
				-- Build 36: each robot has its own style. Nova is sharp and quick,
				-- Pixel is average, Atlas brags but is slow and misses more.
				local style = BOT_STYLE[botName] or BOT_STYLE.Pixel
				local correct = math.random() < style.right
				local timeLeft = math.random(style.fast[1], style.fast[2])
				local add = BattleRules.score(correct, timeLeft, 15)
				scores[botName] = (scores[botName] or 0) + add
				local note = attack(botName, add)
				tell(live, {
					type = "score",
					player = botName,
					add = add,
					scores = scores,
					correct = correct,
					note = note,
				})
				onStep(step, live)
			end)
		end
	end
end

-- Build 35: friends can join. With other players on the island the first tap opens a
-- short lobby; anyone who taps Battle in that window fights in the same match. Alone, it starts at once.
local GATHER = 6
local gathering = false

local function lobbyHumans()
	local list = {}
	for _, seat in session.lobby do
		local plr = humans[seat.id]
		if plr and plr.Parent then
			table.insert(list, plr)
		end
	end
	return list
end

local function launch(subject)
	gathering = false
	if session.active or #lobbyHumans() < 1 then
		return
	end
	local waiting = lobbyHumans()
	local picked = pickQuestions(subject)
	if #picked < 1 then
		for _, plr in waiting do
			BattleUpdate:FireClient(plr, { type = "busy", text = "No questions yet. Try the Science Lab first." })
		end
		return
	end
	BattleSession.fillBots(session, 4)
	local match = BattleSession.begin(session, #picked, os.clock())
	if not match then
		for _, plr in waiting do
			BattleUpdate:FireClient(plr, { type = "busy", text = "Could not start. Tap Battle again." })
		end
		return
	end
	questions = picked
	scores = {}
	local names = {}
	for _, s in match.players do
		table.insert(names, s.name)
	end
	duel = BattleDuel.new(names)
	streaks = {}
	Arena.stage(match.players, humans)
	for _, s in match.players do
		scores[s.name] = 0
		local hp = humans[s.id]
		if hp then
			hp:SetAttribute("InBattle", true)
			hp:SetAttribute("InBattleLobby", false)
		end
	end
	Arena.board(scores, duel)
	showQuestion()
end

function BrainBattle.play(plr, subject)
	if not plr.Parent then
		return
	end
	local seat = { id = pid(plr), name = plr.Name, bot = false }
	humans[seat.id] = plr
	local status = BattleSession.join(session, seat)
	if status == "busy" then
		BattleUpdate:FireClient(plr, { type = "busy", text = "Battle in progress. You're next!" })
		return
	end
	if status == "playing" then
		local match = session.active
		if match then
			BattleUpdate:FireClient(plr, {
				type = "start",
				question = publicQuestion(questions[match.index]),
				index = match.index,
				total = match.questionCount,
			})
		end
		return
	end
	if gathering then
		BattleUpdate:FireClient(plr, { type = "busy", text = "You're in! The battle starts in a moment." })
		return
	end
	if #Players:GetPlayers() > 1 then
		gathering = true
		plr:SetAttribute("InBattleLobby", true)
		BattleUpdate:FireClient(plr, { type = "busy", text = "Waiting " .. GATHER .. " seconds for friends to tap Battle..." })
		for _, other in Players:GetPlayers() do
			if other ~= plr then
				other:SetAttribute("Coach", plr.Name .. " is starting a Brain Battle. Tap Battle now to join!")
			end
		end
		task.delay(GATHER, function()
			launch(subject)
		end)
		return
	end
	launch(subject)
end

function BrainBattle.answer(plr, choice, timeLeft)
	local match = session.active
	if not match then
		return
	end
	local id = pid(plr)
	if not humans[id] then
		return
	end
	local q = questions[match.index]
	if not q then
		return
	end
	local correct = choice == q.answer
	local left = if type(timeLeft) == "number" then timeLeft else 10
	local add = BattleRules.score(correct, left, 15)
	local step = BattleSession.noteAnswer(session, id)
	if step == "ignored" then
		return
	end
	scores[plr.Name] = (scores[plr.Name] or 0) + add
	local note = attack(plr.Name, add)
	tell(match, {
		type = "score",
		player = plr.Name,
		add = add,
		scores = scores,
		correct = correct,
		note = note,
	})
	onStep(step, match)
end

JoinBattle.OnServerEvent:Connect(function(plr)
	BrainBattle.play(plr, "sci")
end)

StartBattle.OnServerEvent:Connect(function(plr, subject)
	BrainBattle.play(plr, if type(subject) == "string" then subject else "sci")
end)

BattleAnswer.OnServerEvent:Connect(function(plr, choice, timeLeft)
	if type(choice) == "string" then
		BrainBattle.answer(plr, choice, timeLeft)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	local id = pid(plr)
	local match = session.active
	local result = BattleSession.leave(session, id)
	humans[id] = nil
	if result == "ended" and match then
		finish(match)
	end
end)

task.spawn(function()
	local press = remotes:WaitForChild("ScreenPress")
	press.OnServerEvent:Connect(function(plr, action)
		if action == "battle" then
			BrainBattle.play(plr, "sci")
		end
	end)
end)

task.spawn(function()
	while true do
		task.wait(5)
		local match = session.active
		if match and BattleSession.expired(session, os.clock(), 90) then
			BattleSession.close(session)
			finish(match)
		elseif match and os.clock() - askedAt > 15 then
			local pending = {}
			for _, seat in match.players do
				if not match.answered[seat.id] then
					table.insert(pending, seat.id)
				end
			end
			local step = "scored"
			for _, id in pending do
				step = BattleSession.noteAnswer(session, id)
				if step == "next" or step == "done" then
					break
				end
			end
			if step == "next" or step == "done" then
				onStep(step, match)
			end
		end
	end
end)

local LeaveBattle = re("LeaveBattle")
LeaveBattle.OnServerEvent:Connect(function(plr)
	local id = pid(plr)
	local match = session.active
	local result = BattleSession.leave(session, id)
	plr:SetAttribute("InBattle", false)
	plr:SetAttribute("InBattleLobby", false)
	if result == "ended" and match then
		finish(match)
	end
end)

local AddBots = re("AddBots")
AddBots.OnServerEvent:Connect(function(plr)
	if plr.Parent then
		BrainBattle.play(plr, "sci")
	end
end)

local addBotsServer = Instance.new("BindableEvent")
addBotsServer.Name = "AddBotsServer"
addBotsServer.Event:Connect(function()
	BattleSession.fillBots(session)
end)
addBotsServer.Parent = game:GetService("ServerStorage")

return BrainBattle
