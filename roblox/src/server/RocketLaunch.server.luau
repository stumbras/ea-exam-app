-- RocketLaunch.server.luau
-- Launches the rocket to the next destination and makes THAT player feel its gravity.
-- Build 18: gravity is per player. Workspace.Gravity is never changed, so one child flying
-- to the Moon no longer makes every other player on the island float.
-- Uses the SpaceExplorer pure module.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpaceExplorer = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpaceExplorer"))

local RocketLaunch = {}

-- Each player has their own place on the trip (index into the destination list).
local destOf: { [Player]: number } = {}

local LIFT_NAME = "SpaceLift"

-- Pushes the player's own character up (or down) so their weight matches the planet.
local function applyGravity(player: Player, factor: number)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local old = root:FindFirstChild(LIFT_NAME)
	if old then
		old:Destroy()
	end
	local oldAtt = root:FindFirstChild(LIFT_NAME .. "Att")
	if oldAtt then
		oldAtt:Destroy()
	end
	if math.abs(factor - 1) < 0.01 then
		return
	end
	local att = Instance.new("Attachment")
	att.Name = LIFT_NAME .. "Att"
	att.Parent = root
	local force = Instance.new("VectorForce")
	force.Name = LIFT_NAME
	force.Attachment0 = att
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.ApplyAtCenterOfMass = true
	force.Force = Vector3.new(0, root.AssemblyMass * Workspace.Gravity * (1 - factor), 0)
	force.Parent = root
end

function RocketLaunch.launch(player: Player)
	local dest = SpaceExplorer.current(destOf[player] or 1)
	local factor = SpaceExplorer.gravity(dest.key)
	applyGravity(player, factor)
	player:SetAttribute("SpaceDest", dest.key)
	player:SetAttribute("SpaceGravity", factor)
	return dest
end

function RocketLaunch.advance(player: Player, streak: number)
	local nextIdx, advanced, fact = SpaceExplorer.onCorrect(destOf[player] or 1, streak)
	if advanced then
		destOf[player] = nextIdx
		RocketLaunch.launch(player)
	end
	return advanced, fact
end

-- Back to Earth for one player.
function RocketLaunch.reset(player: Player?)
	if not player then
		return
	end
	destOf[player] = 1
	applyGravity(player, 1)
	player:SetAttribute("SpaceDest", nil)
	player:SetAttribute("SpaceGravity", nil)
end

game:GetService("Players").PlayerRemoving:Connect(function(player)
	destOf[player] = nil
end)

return RocketLaunch
