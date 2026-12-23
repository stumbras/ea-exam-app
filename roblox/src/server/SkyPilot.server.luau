-- SkyPilot.server.luau
-- Missions, tickets, and a cartoon crash. Flight forces stay on the plane. Gravity is never changed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Flight = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Flight"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent
local answerEv = remotes:WaitForChild("ActivityAnswer") :: RemoteEvent

local exitEv = Instance.new("RemoteEvent")
exitEv.Name = "SkyExit"
exitEv.Parent = remotes

local shown: { [Player]: number } = {}
local flights: { [Player]: any } = {}

local function v3(p): Vector3
	return Vector3.new(p.x, p.y, p.z)
end

local function tooSoon(plr: Player): boolean
	local at = shown[plr]
	return at ~= nil and os.clock() - at < 0.45
end

local function mark(plr: Player)
	shown[plr] = os.clock()
end

local function ticketsOf(plr: Player): IntValue
	local folder = plr:FindFirstChild("AppData")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "AppData"
		folder.Parent = plr
	end
	local tickets = folder:FindFirstChild("Tickets")
	if tickets and tickets:IsA("IntValue") then
		return tickets
	end
	local created = Instance.new("IntValue")
	created.Name = "Tickets"
	created.Parent = folder
	return created
end

local function titleFor(plr: Player)
	local n = 0
	for _, mission in Flight.list() do
		if mission.id ~= "free" and plr:GetAttribute("SkyDone_" .. mission.id) == true then
			n += 1
		end
	end
	local ls = plr:FindFirstChild("leaderstats")
	if not ls or n < 1 then
		return
	end
	local title = ls:FindFirstChild("Title")
	if not title then
		title = Instance.new("StringValue")
		title.Name = "Title"
		title.Parent = ls
	end
	if title:IsA("StringValue") then
		title.Value = if n >= 5 then "Sky Captain" else "Sky Pilot"
	end
end

local function pay(plr: Player, id: string)
	local already = plr:GetAttribute("SkyDone_" .. id) == true
	local gift = Flight.ticketReward(already)
	plr:SetAttribute("SkyDone_" .. id, true)
	if gift > 0 then
		local tickets = ticketsOf(plr)
		tickets.Value += gift
		plr:SetAttribute("Tickets", tickets.Value)
	end
	titleFor(plr)
	return gift
end

local function sendMenu(plr: Player)
	local items = {}
	for _, mission in Flight.list() do
		local prefix = if plr:GetAttribute("SkyDone_" .. mission.id) == true then "Done · " else ""
		table.insert(items, { label = prefix .. mission.name, action = "sky:" .. mission.id })
	end
	mark(plr)
	openEv:FireClient(plr, {
		kind = "menu",
		title = "Sky Pilot",
		body = "Pick a flight. Throttle up, then ease the nose up. Buttons are on the screen.",
		items = items,
	})
end

local function sendLesson(plr: Player, id: string)
	local mission = Flight.get(id)
	if not mission then
		return
	end
	mark(plr)
	openEv:FireClient(plr, {
		kind = "read",
		title = mission.name,
		body = mission.lesson,
		button = "Take off",
		action = "skygo:" .. id,
	})
end

local function hangar(plr: Player)
	local character = plr.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid then
		humanoid.Sit = false
		humanoid.PlatformStand = false
	end
	if root and root:IsA("BasePart") then
		root.CFrame = CFrame.new(v3(Flight.field.hangar))
	end
end

local function clearFlight(plr: Player, poof: boolean)
	local flight = flights[plr]
	flights[plr] = nil
	if not flight or not flight.model then
		return
	end
	plr:SetAttribute("Flying", false)
	local model = flight.model
	local root = model.PrimaryPart
	if poof and root then
		local bits = Instance.new("ParticleEmitter")
		bits.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		bits.Lifetime = NumberRange.new(0.4, 0.8)
		bits.Rate = 60
		bits.Speed = NumberRange.new(4, 10)
		bits.Parent = root
		Debris:AddItem(model, 0.8)
	elseif model.Parent then
		model:Destroy()
	end
end

local function makePlane(pos: Vector3): Model
	local folder = workspace:FindFirstChild("SkyPlanes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "SkyPlanes"
		folder.Parent = workspace
	end
	local model = Instance.new("Model")
	model.Name = "SkyPlane"
	model:SetAttribute("SkyPlane", true)

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(2.2, 1.1, 7)
	body.Color = Color3.fromRGB(56, 189, 248)
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(-90), 0)
	body.Parent = model

	local wing = Instance.new("Part")
	wing.Name = "Wing"
	wing.Size = Vector3.new(9, 0.25, 1.8)
	wing.Color = Color3.fromRGB(224, 242, 254)
	wing.CanCollide = false
	wing.CFrame = body.CFrame
	wing.Parent = model
	local wingWeld = Instance.new("WeldConstraint")
	wingWeld.Part0 = body
	wingWeld.Part1 = wing
	wingWeld.Parent = body

	local tail = Instance.new("Part")
	tail.Name = "Tail"
	tail.Size = Vector3.new(0.3, 1.6, 1.2)
	tail.Color = Color3.fromRGB(224, 242, 254)
	tail.CanCollide = false
	tail.CFrame = body.CFrame * CFrame.new(0, 0.8, 2.6)
	tail.Parent = model
	local tailWeld = Instance.new("WeldConstraint")
	tailWeld.Part0 = body
	tailWeld.Part1 = tail
	tailWeld.Parent = body

	-- Build 37: make it look like a plane. Extra pieces are welded on, weightless and
	-- non-colliding, so the flight physics stay exactly as they were.
	local function extra(name, size, offset, color, material, shape, alpha)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material
		p.CanCollide = false
		p.Massless = true
		p.Transparency = alpha or 0
		if shape then
			p.Shape = shape
		end
		p.CFrame = body.CFrame * offset
		p.Parent = model
		local w = Instance.new("WeldConstraint")
		w.Part0 = body
		w.Part1 = p
		w.Parent = body
		return p
	end
	local white = Color3.fromRGB(224, 242, 254)
	local red = Color3.fromRGB(239, 68, 68)
	local dark = Color3.fromRGB(30, 41, 59)
	local smooth = Enum.Material.SmoothPlastic
	extra("Nose", Vector3.new(2.2, 2.2, 2.2), CFrame.new(0, 0, -3.5), Color3.fromRGB(250, 204, 21), smooth, Enum.PartType.Ball)
	extra("PropHub", Vector3.new(0.7, 0.7, 0.7), CFrame.new(0, 0, -4.7), dark, Enum.Material.Metal, Enum.PartType.Ball)
	extra("PropBlur", Vector3.new(0.15, 4, 4), CFrame.new(0, 0, -4.6) * CFrame.Angles(0, math.rad(90), 0), white, smooth, Enum.PartType.Cylinder, 0.6)
	extra("Canopy", Vector3.new(1.7, 1.3, 2.6), CFrame.new(0, 0.9, -0.7), Color3.fromRGB(125, 211, 252), Enum.Material.Glass, Enum.PartType.Ball, 0.45)
	extra("Stabilizer", Vector3.new(4.2, 0.2, 1.2), CFrame.new(0, 0.25, 2.9), white, smooth)
	extra("WingTipL", Vector3.new(1, 0.3, 1.85), CFrame.new(-4.05, 0, 0), red, smooth)
	extra("WingTipR", Vector3.new(1, 0.3, 1.85), CFrame.new(4.05, 0, 0), red, smooth)
	extra("TailStripe", Vector3.new(0.35, 0.5, 1.25), CFrame.new(0, 1.45, 2.6), red, smooth)
	extra("BodyStripe", Vector3.new(2.25, 0.3, 7.02), CFrame.new(0, 0.1, 0), white, smooth)
	for _, at in { Vector3.new(-1.1, -0.85, -1), Vector3.new(1.1, -0.85, -1), Vector3.new(0, -0.8, 2.7) } do
		extra("Wheel", Vector3.new(0.35, 0.9, 0.9), CFrame.new(at), dark, smooth, Enum.PartType.Cylinder)
	end

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(1.4, 0.5, 1.4)
	seat.MaxSpeed = 0
	seat.CFrame = body.CFrame * CFrame.new(0, 1, 0.2)
	seat.Parent = model
	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = body
	seatWeld.Part1 = seat
	seatWeld.Parent = body

	local att = Instance.new("Attachment")
	att.Name = "FlightAtt"
	att.Parent = body
	local velocity = Instance.new("LinearVelocity")
	velocity.Name = "FlightVelocity"
	velocity.Attachment0 = att
	velocity.MaxForce = 1e6
	velocity.VectorVelocity = Vector3.zero
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.Parent = body
	local align = Instance.new("AlignOrientation")
	align.Name = "FlightAlign"
	align.Mode = Enum.OrientationAlignmentMode.OneAttachment
	align.Attachment0 = att
	align.MaxTorque = 1e6
	align.Responsiveness = 40
	align.CFrame = body.CFrame
	align.Parent = body

	body:SetAttribute("Gear", true)
	body:SetAttribute("Flaps", false)
	model.PrimaryPart = body
	model.Parent = folder
	-- Build 39: the plane was smaller than its pilot. Scale the whole model so the pilot
	-- sits inside the fuselage under the canopy.
	pcall(function()
		model:ScaleTo(1.8)
	end)
	return model
end

local function startFlight(plr: Player, id: string)
	if flights[plr] then
		return
	end
	local mission = Flight.get(id)
	if not mission then
		return
	end
	local character = plr.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart or not rootPart:IsA("BasePart") then
		return
	end
	if humanoid.Sit then
		humanoid.Sit = false -- step out of a city car first
		task.wait(0.1)
	end
	local spot = v3(Flight.field.start)
	rootPart.CFrame = CFrame.new(spot + Vector3.new(0, 6, 0))
	local model = makePlane(spot)
	model:SetAttribute("Pilot", plr.UserId)
	local body = model.PrimaryPart
	if not body then
		model:Destroy()
		return
	end
	rootPart.CFrame = body.CFrame * CFrame.new(0, 4, 0)
	local seat = model:FindFirstChild("Seat")
	if seat and seat:IsA("VehicleSeat") then
		seat:Sit(humanoid)
	end
	if not (seat and seat:IsA("VehicleSeat") and seat.Occupant == humanoid) then
		local hold = Instance.new("WeldConstraint")
		hold.Name = "PilotHold"
		hold.Part0 = body
		hold.Part1 = rootPart
		hold.Parent = body
		humanoid.PlatformStand = true
	end
	body.Anchored = false
	pcall(function()
		body:SetNetworkOwner(plr)
	end)
	plr:SetAttribute("Flying", true)
	flights[plr] = {
		model = model,
		id = id,
		rings = {},
		ringCount = 0,
		lastY = body.Position.Y,
		wasAir = false,
		watched = 0,
		launched = false,
	}
	plr:SetAttribute("Coach", mission.name .. " — " .. mission.lesson)
end

local function finish(plr: Player, won: boolean)
	local flight = flights[plr]
	if not flight then
		return
	end
	local id = flight.id
	clearFlight(plr, not won)
	hangar(plr)
	local mission = Flight.get(id)
	if not mission then
		return
	end
	if not won then
		plr:SetAttribute("Coach", "The plane poofed. Gear and a gentle nose save a landing.")
		return
	end
	if id == "free" then
		plr:SetAttribute("Coach", "Nice practice flight.")
		return
	end
	local gift = pay(plr, id)
	local extra = if gift > 0 then " +" .. tostring(gift) .. " tickets." else " Already finished."
	plr:SetAttribute("Coach", mission.name .. " complete." .. extra)
	openEv:FireClient(plr, {
		kind = "ask",
		title = mission.name,
		body = mission.question,
		choices = mission.choices,
		token = "skyq:" .. id,
	})
end

local function boxHit(box, pos: Vector3): boolean
	return pos.X >= box.minX and pos.X <= box.maxX and pos.Z >= box.minZ and pos.Z <= box.maxZ
end

local function rocketShow()
	local zones = workspace:FindFirstChild("ActivityZones")
	local sky = zones and zones:FindFirstChild("SkyPilot")
	local rocket = sky and sky:FindFirstChild("StarRocket")
	if not rocket or not rocket:IsA("BasePart") then
		return
	end
	if rocket:GetAttribute("Launching") then
		return
	end
	rocket:SetAttribute("Launching", true)
	local base = rocket.Position
	task.spawn(function()
		for i = 1, 45 do
			rocket.Position = base + Vector3.new(0, i * 2.5, 0)
			task.wait(0.1)
		end
		task.wait(1.5)
		rocket.Position = base
		rocket:SetAttribute("Launching", false)
	end)
end

local function tick(plr: Player)
	local flight = flights[plr]
	if not flight or not flight.model.Parent then
		flights[plr] = nil
		return
	end
	local root = flight.model.PrimaryPart
	if not root then
		return
	end
	local pos = root.Position
	local dt = 0.5
	local sink = math.max(0, (flight.lastY - pos.Y) / dt)
	flight.lastY = pos.Y
	local altitude = pos.Y - Flight.field.ground
	if altitude > 8 then
		flight.wasAir = true
	end
	if flight.id == "rings" then
		local zones = workspace:FindFirstChild("ActivityZones")
		local sky = zones and zones:FindFirstChild("SkyPilot")
		if sky then
			for _, child in sky:GetChildren() do
				if string.sub(child.Name, 1, 4) == "Ring" and child:IsA("BasePart") and not flight.rings[child.Name] then
					if (child.Position - pos).Magnitude < 12 then
						flight.rings[child.Name] = true
						flight.ringCount += 1
						child.Color = Color3.fromRGB(34, 197, 94)
					end
				end
			end
		end
	end
	if flight.id == "rocket" and (v3(Flight.field.rocket) - pos).Magnitude < 40 then
		flight.watched += dt
		rocketShow()
	end
	local snap = {
		altitude = altitude,
		rings = flight.ringCount,
		gear = root:GetAttribute("Gear") == true,
		flaps = root:GetAttribute("Flaps") == true,
		sink = sink,
		onRunway = boxHit(Flight.field.runway, pos),
		onFar = boxHit(Flight.field.far, pos),
		watched = flight.watched,
		airborne = altitude > 3,
		speed = root.AssemblyLinearVelocity.Magnitude,
	}
	if Flight.cleared(flight.id, snap) then
		finish(plr, true)
		return
	end
	local dumped = flight.wasAir and altitude <= 1 and not snap.onRunway and not snap.onFar
	local hard = Flight.hardHit(flight.wasAir, altitude, sink)
	if dumped or hard then
		finish(plr, false)
	end
end

press.OnServerEvent:Connect(function(plr, action)
	if type(action) ~= "string" or not plr.Parent then
		return
	end
	if action == "sky" then
		sendMenu(plr)
		return
	end
	if string.sub(action, 1, 6) == "skygo:" then
		startFlight(plr, string.sub(action, 7))
		return
	end
	if tooSoon(plr) then
		return
	end
	if string.sub(action, 1, 4) == "sky:" then
		sendLesson(plr, string.sub(action, 5))
	end
end)

exitEv.OnServerEvent:Connect(function(plr)
	if not flights[plr] then
		return
	end
	clearFlight(plr, false)
	hangar(plr)
	plr:SetAttribute("Coach", "Back at the hangar.")
end)

answerEv.OnServerEvent:Connect(function(plr, token, choice)
	if type(token) ~= "string" or type(choice) ~= "string" then
		return
	end
	if string.sub(token, 1, 5) ~= "skyq:" then
		return
	end
	local mission = Flight.get(string.sub(token, 6))
	if not mission then
		return
	end
	if choice == mission.answer then
		plr:SetAttribute("Coach", "Yes. " .. mission.answer .. ".")
	else
		plr:SetAttribute("Coach", "The idea was: " .. mission.answer .. ".")
	end
end)

local pad = Instance.new("Part")
pad.Name = "SkyPad"
pad.Size = Vector3.new(8, 1, 8)
pad.Position = Vector3.new(36, 2.2, -26)
pad.Anchored = true
pad.Material = Enum.Material.Neon
pad.Color = Color3.fromRGB(14, 165, 233)
pad:SetAttribute("ScreenButton", "Sky Pilot")
pad:SetAttribute("ScreenAction", "sky")
pad.Parent = workspace
local padGui = Instance.new("BillboardGui")
padGui.Size = UDim2.fromOffset(160, 48)
padGui.StudsOffset = Vector3.new(0, 6, 0)
padGui.MaxDistance = 80
padGui.Parent = pad
local padText = Instance.new("TextLabel")
padText.Size = UDim2.fromScale(1, 1)
padText.BackgroundTransparency = 1
padText.Font = Enum.Font.FredokaOne
padText.TextScaled = true
padText.TextColor3 = Color3.new(1, 1, 1)
padText.Text = "Sky Pilot"
padText.Parent = padGui

-- Build 80: the airport itself lets you fly (owner: the airport did nothing). A second pad on the
-- apron in front of the hangar, and a "Fly a plane" prompt on both pads, so you can walk up and
-- tap instead of looking for the screen button.
local function flyPrompt(part: BasePart)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "FlyPrompt"
	prompt.ActionText = "Fly a plane"
	prompt.ObjectText = "Sky Pilot"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	prompt.Triggered:Connect(function(plr)
		if not flights[plr] then
			sendMenu(plr)
		end
	end)
end
flyPrompt(pad)
do
	local airPad = pad:Clone()
	airPad.Name = "SkyPadAirport"
	airPad.Size = Vector3.new(7, 1, 7)
	airPad.Position = Vector3.new(148, 2.2, -14.5) -- on the apron, in front of the hangar doors
	airPad.Parent = workspace
	local gui = airPad:FindFirstChildWhichIsA("BillboardGui")
	local text = gui and gui:FindFirstChildWhichIsA("TextLabel")
	if text then
		text.Text = "✈️ FLY A PLANE"
	end
	local old = airPad:FindFirstChild("FlyPrompt")
	if old then
		old:Destroy()
	end
	flyPrompt(airPad)
end

Players.PlayerRemoving:Connect(function(plr)
	clearFlight(plr, false)
	shown[plr] = nil
	flights[plr] = nil
end)

task.spawn(function()
	while true do
		task.wait(0.5)
		for _, plr in Players:GetPlayers() do
			tick(plr)
		end
	end
end)
