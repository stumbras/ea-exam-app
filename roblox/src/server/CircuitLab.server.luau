-- CircuitLab.server.luau
-- Generates endless boards with CircuitGen and stores them per player.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CircuitGen = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CircuitGen"))

local boards = {}

local CircuitLab = {}

function CircuitLab.newBoard(plr: Player, level: number)
	local board = CircuitGen.generate(level, math.random)
	boards[plr] = board
	plr:SetAttribute("CircuitLevel", level)
	plr:SetAttribute("CircuitBulbs", board.bulbs)
	return board
end

function CircuitLab.getBoard(plr: Player)
	return boards[plr]
end

Players.PlayerRemoving:Connect(function(plr)
	boards[plr] = nil
end)

return CircuitLab
