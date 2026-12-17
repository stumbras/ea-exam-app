-- RocketLaunch.server.luau
-- Launches the rocket and changes workspace gravity based on destination.
-- Uses SpaceExplorer pure module.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpaceExplorer = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpaceExplorer"))

local RocketLaunch = {}

local currentDest = 1

function RocketLaunch.launch(player: Player)
	local dest = SpaceExplorer.current(currentDest)
	Workspace.Gravity = 196.2 * SpaceExplorer.gravity(dest.key)
	player:SetAttribute("SpaceDest", dest.key)
	player:SetAttribute("SpaceGravity", SpaceExplorer.gravity(dest.key))
	return dest
end

function RocketLaunch.advance(player: Player, streak: number)
	local nextIdx, advanced, fact = SpaceExplorer.onCorrect(currentDest, streak)
	if advanced then
		currentDest = nextIdx
		RocketLaunch.launch(player)
	end
	return advanced, fact
end

function RocketLaunch.reset()
	currentDest = 1
	Workspace.Gravity = 196.2
end

return RocketLaunch
