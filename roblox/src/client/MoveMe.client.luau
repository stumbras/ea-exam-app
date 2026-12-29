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

-- build 126 (owner: "ability get out ocean"): the sea is 30 studs below the land, so most shores are
-- a wall you can't climb. While you swim, a big "Swim to land" button shows; tap it (or keep swimming
-- 20 s) and you are put on the nearest dry land, wherever you are: home island, beaches or a world city.
-- The server's old lifeguard loop could not see the Swimming state (it lives on the client).
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Terrain }
params.IgnoreWater = true

local land = RaycastParams.new()
land.FilterType = Enum.RaycastFilterType.Exclude
land.IgnoreWater = false

local gui = Instance.new("ScreenGui")
gui.Name = "SwimHelp"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = plr:WaitForChild("PlayerGui")
local btn = Instance.new("TextButton")
btn.Name = "ToLand"
btn.AnchorPoint = Vector2.new(0.5, 1)
btn.Position = UDim2.new(0.5, 0, 1, -110)
btn.Size = UDim2.fromOffset(230, 52)
btn.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
btn.TextColor3 = Color3.fromRGB(20, 20, 40)
btn.Font = Enum.Font.FredokaOne
btn.TextSize = 24
btn.Text = "🏝️ Swim to land"
btn.Visible = false
btn.Parent = gui
local bc = Instance.new("UICorner")
bc.CornerRadius = UDim.new(0, 14)
bc.Parent = btn

-- nearest dry, flat, solid spot above the sea, in rings around you
local function findLand(from: Vector3, char: Model): Vector3?
	land.FilterDescendantsInstances = { char }
	for r = 6, 420, 8 do
		local n = math.max(8, math.floor(r / 5))
		local off = math.random() * math.pi * 2
		for k = 1, n do
			local a = off + k / n * math.pi * 2
			local x, z = from.X + math.cos(a) * r, from.Z + math.sin(a) * r
			local hit = workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -170, 0), land)
			if hit and hit.Material ~= Enum.Material.Water and hit.Position.Y > -12 and hit.Normal.Y > 0.8 then
				local inst = hit.Instance
				local solid = inst == workspace.Terrain or (inst:IsA("BasePart") and inst.CanCollide and inst.Anchored and inst.Size.X >= 4 and inst.Size.Z >= 4)
				if solid then
					return hit.Position + Vector3.new(0, 4, 0)
				end
			end
		end
	end
	return nil
end

local swimSince: number? = nil
local function toLand()
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (char and root and root:IsA("BasePart")) then
		return
	end
	swimSince = nil
	btn.Visible = false
	local spot = findLand(root.Position, char)
	if not spot then
		local pad = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
		spot = if pad and pad:IsA("BasePart") then pad.Position + Vector3.new(0, 4, 0) else Vector3.new(0, 8, 0)
	end
	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	char:PivotTo(CFrame.lookAt(spot, spot + (if look.Magnitude > 0.1 then look.Unit else Vector3.new(0, 0, -1))))
	root.AssemblyLinearVelocity = Vector3.zero
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
	plr:SetAttribute("Coach", "🛟 Back on dry land! Tip: always swim near a lifeguard, and with a buddy.")
end
btn.Activated:Connect(toLand)

local nextHop = 0
RunService.Heartbeat:Connect(function()
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root and root:IsA("BasePart")) then
		btn.Visible = false
		return
	end
	local now = os.clock()
	if hum:GetState() ~= Enum.HumanoidStateType.Swimming then
		if swimSince and now - swimSince > 1.5 then
			swimSince = nil
		end
		if not swimSince then
			btn.Visible = false
		end
		return
	end
	swimSince = swimSince or now
	local swum = now - swimSince
	btn.Visible = swum > 2
	if swum > 20 then
		toLand()
		return
	end
	if hum.MoveDirection.Magnitude < 0.3 or now < nextHop then
		return
	end
	-- wade assist: land ahead, at about waist to knee height?
	local dir = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z).Unit
	local hit = workspace:Raycast(root.Position + Vector3.new(0, -1.5, 0), dir * 5, params)
	local below = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), params)
	if hit or below then
		nextHop = now + 0.6
		root.AssemblyLinearVelocity = dir * 18 + Vector3.new(0, 30, 0)
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)
