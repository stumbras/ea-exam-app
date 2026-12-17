-- Feedback.server.luau
-- Smart visual + attribute feedback when player answers.
-- Ties into GameLogic.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Polish = require(script.Parent.Polish)

local Feedback = {}

function Feedback.onCorrect(plr, position)
	Polish.confetti(position or plr.Character and plr.Character:GetPivot().Position or Vector3.new(0, 5, 0))
	plr:SetAttribute("LastFeedback", "correct")
	plr:SetAttribute("FeedbackTime", os.clock())
end

function Feedback.onWrong(plr)
	plr:SetAttribute("LastFeedback", "wrong")
	plr:SetAttribute("FeedbackTime", os.clock())
end

function Feedback.onLevelUp(plr, position)
	Polish.confetti(position or Vector3.new(0, 5, 0))
	Polish.confetti((position or Vector3.new(0, 5, 0)) + Vector3.new(2, 0, 0))
	plr:SetAttribute("LastFeedback", "levelup")
end

return Feedback
