-- LearningFunEdge.server.luau
-- Keeps the game educational, fun, and a little edgy (kid-safe).
-- Learning: real facts on correct answers.
-- Fun: speed bonuses, streaks, confetti.
-- Edge: close-call messages, rival bot taunts, "almost" tension.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LearningFunEdge = {}

local FACTS = {
	math = { "Speed = distance / time", "Pi is about 3.14159", "A square has 4 equal sides" },
	sci = { "Moon gravity is 1/6 of Earth", "Light travels ~300,000 km/s", "Water freezes at 0°C" },
	word = { "A verb is an action word", "Synonyms mean the same", "Adjectives describe nouns" },
	comp = { "A bit is 0 or 1", "CPU is the computer brain", "HTML builds web pages" },
	world = { "There are 7 continents", "The equator is at 0° latitude", "The Pacific is the largest ocean" },
}

local EDGE_LINES = {
	"That was close!",
	"You almost had it!",
	"One more and you're unstoppable!",
	"The bots are sweating!",
	"Don't let the streak die!",
}

function LearningFunEdge.onCorrect(plr, subject)
	local fact = FACTS[subject] and FACTS[subject][math.random(#FACTS[subject])] or "Nice work!"
	plr:SetAttribute("LastFact", fact)
	plr:SetAttribute("StreakFlash", true)
end

function LearningFunEdge.onClose(plr)
	local line = EDGE_LINES[math.random(#EDGE_LINES)]
	plr:SetAttribute("EdgeLine", line)
end

function LearningFunEdge.botTaunt(plr)
	local taunts = { "Pixel is catching up!", "Nova just scored!", "Don't let Atlas win!" }
	plr:SetAttribute("BotTaunt", taunts[math.random(#taunts)])
end

-- Hook into existing quiz if possible
task.spawn(function()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		local quizAnswer = remotes:FindFirstChild("QuizAnswer")
		if quizAnswer then
			quizAnswer.OnServerEvent:Connect(function(plr, choice, timeLeft)
				if timeLeft and timeLeft < 3 then
					LearningFunEdge.onClose(plr)
				end
			end)
		end
	end
end)

return LearningFunEdge
