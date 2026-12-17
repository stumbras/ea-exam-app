-- Rewards.luau
-- Base reward for one correct quiz answer, used by GameLogic.server.luau.
-- Uses the same XP per correct answer as Main.server.luau (Config.XpPerCorrect).
-- Coins come from rounds in Main and combo bonuses in GameLogic, so base coins are 0.

local Config = require(script.Parent:WaitForChild("Config")) :: any

local Rewards = {}

function Rewards.quizCorrect(_level: number): { xp: number, coins: number }
	return { xp = Config.XpPerCorrect, coins = 0 }
end

return Rewards
