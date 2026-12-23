-- MoveMe.client.luau (build 110)
-- 1) The server asks the client to move its own character (server/Teleport.luau sets MoveMeTo), because
--    the client owns the character and a server-only move can be undone (train drop-off, Mac's test).
-- 2) Wade assist: swimming next to a beach or shore, a little hop lifts you onto the sand, so you can walk
--    out of the sea on your own (Mac's test: stuck swimming at the waterline). Works on phone and computer.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local plr = Players.LocalPlayer

local function apply()
	local cf = plr:GetAttribute("MoveMeTo")
	local char = plr.Character
	if typeof(cf) == "CFrame" and char then
		char:PivotTo(cf)
		local root = char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end
end
plr:GetAttributeChangedSignal("MoveMeTo"):Connect(apply)

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Terrain }
params.IgnoreWater = true
local nextHop = 0
RunService.Heartbeat:Connect(function()
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root and root:IsA("BasePart")) then
		return
	end
	if hum:GetState() ~= Enum.HumanoidStateType.Swimming or hum.MoveDirection.Magnitude < 0.3 then
		return
	end
	local now = os.clock()
	if now < nextHop then
		return
	end
	-- land ahead, at about waist to knee height?
	local dir = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z).Unit
	local hit = workspace:Raycast(root.Position + Vector3.new(0, -1.5, 0), dir * 5, params)
	local below = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), params)
	if hit or below then
		nextHop = now + 0.6
		root.AssemblyLinearVelocity = dir * 18 + Vector3.new(0, 30, 0)
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)
