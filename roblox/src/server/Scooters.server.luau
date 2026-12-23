-- Scooters.server.luau (build 117)
-- Exploring on foot, faster (owner: "exploring walking, driving, public transport"): scooter stands
-- in Genius Town and next to every city's airport desk. Tap "Ride a scooter" and you zoom around at
-- almost twice walking speed; tap any stand again (or sit in a car) to give it back. Kid-safe: the
-- scooter comes with a helmet.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WorldCities = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WorldCities"))

workspace:WaitForChild("GeniusAcademy", 60)

local GROUND = 2
local smooth = Enum.Material.SmoothPlastic
local folder = Instance.new("Folder")
folder.Name = "ScooterStands"
folder.Parent = workspace

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, solid: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid == true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or smooth
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local SPOTS = { Vector3.new(-60, GROUND, -32), Vector3.new(-696, GROUND, 384) } -- town (simulator open spot), New York by the arcade
for _, city in WorldCities.LIST do
	local ax, az = WorldCities.arrival(city.id)
	table.insert(SPOTS, Vector3.new(ax + 2, GROUND, az - 16))
end

local FACT = "🛴 Scooters roll on wheels. Rolling is much easier than sliding, so a small push takes you far! Helmet on, and stay on the pavement."

type Ride = { model: Model, speed: number, jump: number }
local rides: { [Player]: Ride } = {}

local function stopRide(plr: Player)
	local r = rides[plr]
	if not r then
		return
	end
	rides[plr] = nil
	r.model:Destroy()
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = r.speed
	end
	plr:SetAttribute("OnScooter", nil)
end

local function startRide(plr: Player)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root and root:IsA("BasePart")) or hum.SeatPart then
		return
	end
	local m = Instance.new("Model")
	m.Name = "Scooter"
	local function piece(name: string, size: Vector3, off: CFrame, color: Color3, material: Enum.Material?)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material or smooth
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = (root :: BasePart).CFrame * off
		p.Parent = m
		local w = Instance.new("WeldConstraint")
		w.Part0 = root :: BasePart
		w.Part1 = p
		w.Parent = p
		return p
	end
	piece("Deck", Vector3.new(1.2, 0.25, 4), CFrame.new(0, -2.9, -0.2), Color3.fromRGB(40, 44, 52))
	piece("Stem", Vector3.new(0.25, 3.6, 0.25), CFrame.new(0, -1.1, -2.1), Color3.fromRGB(200, 60, 60), Enum.Material.Metal)
	piece("Bar", Vector3.new(2.4, 0.25, 0.25), CFrame.new(0, 0.7, -2.1), Color3.fromRGB(30, 30, 34), Enum.Material.Metal)
	for _, z in { -2.1, 1.6 } do
		local w = piece("Wheel", Vector3.new(0.4, 1, 1), CFrame.new(0, -3.1, z), Color3.fromRGB(20, 20, 22))
		w.Shape = Enum.PartType.Cylinder
	end
	local head = char:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		local helmet = Instance.new("Part")
		helmet.Name = "Helmet"
		helmet.Shape = Enum.PartType.Ball
		helmet.Size = Vector3.new(1.5, 1.2, 1.5)
		helmet.Color = Color3.fromRGB(240, 200, 60)
		helmet.CanCollide = false
		helmet.CanQuery = false
		helmet.Massless = true
		helmet.CFrame = head.CFrame * CFrame.new(0, 0.35, 0)
		helmet.Parent = m
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = helmet
		w.Parent = helmet
	end
	m.Parent = char
	rides[plr] = { model = m, speed = hum.WalkSpeed, jump = hum.JumpPower }
	hum.WalkSpeed = 28
	plr:SetAttribute("OnScooter", true)
	plr:SetAttribute("Coach", FACT)
	-- sitting down (a car, a bus, a ride) or a new character gives the scooter back
	local con
	con = hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
		if hum.SeatPart then
			if con then
				con:Disconnect()
			end
			stopRide(plr)
		end
	end)
end

for i, at in SPOTS do
	local f = Instance.new("Folder")
	f.Name = "ScooterStand" .. i
	f.Parent = folder
	local rack = part(f, "ScooterRack", Vector3.new(6, 0.4, 2), CFrame.new(at + Vector3.new(0, 0.2, 0)), Color3.fromRGB(70, 74, 82), Enum.Material.Metal, false)
	for k = -1, 1 do
		local x = at.X + k * 1.8
		part(f, "ParkedStem", Vector3.new(0.2, 3, 0.2), CFrame.new(x, GROUND + 1.6, at.Z - 0.6), Color3.fromRGB(200, 60, 60), Enum.Material.Metal, false)
		part(f, "ParkedDeck", Vector3.new(0.9, 0.2, 2.6), CFrame.new(x, GROUND + 0.5, at.Z + 0.4), Color3.fromRGB(40, 44, 52), smooth, false)
	end
	local sign = part(f, "ScooterSign", Vector3.new(0.3, 2, 3), CFrame.new(at + Vector3.new(3.4, 3, 0)), Color3.fromRGB(60, 160, 120), smooth, false)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(160, 36)
	gui.StudsOffset = Vector3.new(0, 2, 0)
	gui.MaxDistance = 80
	gui.Parent = sign
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.2
	l.Text = "🛴 Free scooters"
	l.Parent = gui
	local p = Instance.new("ProximityPrompt")
	p.ActionText = "Ride a scooter"
	p.ObjectText = "Scooter stand"
	p.HoldDuration = 0
	p.MaxActivationDistance = 10
	p.RequiresLineOfSight = false
	p.Parent = rack
	p.Triggered:Connect(function(plr)
		if rides[plr] then
			stopRide(plr)
			plr:SetAttribute("Coach", "🛴 Scooter parked. Thanks!")
		else
			startRide(plr)
		end
	end)
end

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function()
		if rides[plr] then
			rides[plr] = nil
			plr:SetAttribute("OnScooter", nil)
		end
	end)
end)
for _, plr in Players:GetPlayers() do
	plr.CharacterAdded:Connect(function()
		rides[plr] = nil
		plr:SetAttribute("OnScooter", nil)
	end)
end
Players.PlayerRemoving:Connect(function(plr)
	rides[plr] = nil
end)
