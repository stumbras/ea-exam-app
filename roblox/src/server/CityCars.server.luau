-- CityCars.server.luau (build 50)
-- Cars to drive around the island. Four electric cars wait in a car park by the plaza: walk up,
-- sit in the driver's seat and drive anywhere (W/S or the thumbstick, A/D to steer, jump to get
-- out). There is a passenger seat too. A car left empty away from the car park drives itself
-- home after a while. No brand names or logos.

local RunService = game:GetService("RunService")
local RoadGraph = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RoadGraph"))

-- build 110 (owner: "roads too small for car sizes, hard to drive"): cars are 82% of their old size
-- (about 5 studs wide in an 8-stud lane), steer by a real turning circle (tight when slow, wide when
-- fast, smooth on a phone stick), slow down in hard turns, and hold the road's direction when you
-- drive straight. Tyres smoke when you turn hard at speed; brake lights; the speed shows on screen.
local K = 0.82
local function sc(cf: CFrame): CFrame
	return CFrame.new(cf.Position * K) * cf.Rotation
end
local MIN_RADIUS = 13 -- studs: the tightest turning circle at low speed
local MAX_YAW = 2.4 -- radians per second

local MAX_SPEED = 46 -- studs per second forward
local REVERSE = 16
local LOT = Vector3.new(-36, 2.1, -36) -- centre of the car park
-- Build 79: Rocket Boost. A short burst of thrust: much faster, and the thrusters lift the car
-- off the road for a hop (gravity is mostly cancelled while they fire). 3 charges, 1 back every 4 s.
local BOOST_SPEED = 85
local BOOST_TIME = 1.6
local BOOST_LIFT = 38 -- upward speed at the start
local BOOST_ANTIGRAV = 0.7 -- share of gravity the thrusters cancel
local BOOST_CHARGES = 3
local BOOST_REFILL = 4
local BOOST_CEILING = 28 -- studs above the road: no flying away
local GROUND = 2.1

local folder = Instance.new("Folder")
folder.Name = "CityCars"
folder.Parent = workspace

local function block(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Car park: asphalt, painted bays and a sign
do
	local lot = block(folder, "CarPark", Vector3.new(30, 0.3, 18), CFrame.new(LOT.X, GROUND - 0.1, LOT.Z), Color3.fromRGB(71, 85, 105), Enum.Material.Asphalt)
	lot.Anchored = true
	lot.CanCollide = false
	for i = 0, 4 do
		local line = block(folder, "BayLine", Vector3.new(0.4, 0.1, 10), CFrame.new(LOT.X - 14 + i * 7, GROUND + 0.1, LOT.Z), Color3.fromRGB(248, 250, 252), Enum.Material.SmoothPlastic)
		line.Anchored = true
		line.CanCollide = false
	end
	local post = block(folder, "CarParkPost", Vector3.new(0.6, 7, 0.6), CFrame.new(LOT.X + 16.5, GROUND + 3.5, LOT.Z + 7), Color3.fromRGB(100, 116, 139), Enum.Material.Metal)
	post.Anchored = true
	local sign = block(folder, "CarParkSign", Vector3.new(9, 3, 0.5), CFrame.new(LOT.X + 16.5, GROUND + 8, LOT.Z + 7), Color3.fromRGB(29, 78, 216), Enum.Material.SmoothPlastic)
	sign.Anchored = true
	sign.CanCollide = false
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(450, 150)
		gui.Parent = sign
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Font = Enum.Font.FredokaOne
		text.TextScaled = true
		text.TextColor3 = Color3.new(1, 1, 1)
		text.Text = "CAR PARK\nSit in a car and drive!"
		text.Parent = gui
	end
end

type Car = { model: Model, chassis: BasePart, seat: VehicleSeat, home: CFrame, speed: number, steer: number, drift: number, tail: BasePart?, smoke: { ParticleEmitter }, shownSpeed: number, idle: number, lastOccupant: Humanoid?, stun: number, cool: number, boost: number, charges: number, recharge: number, flames: { ParticleEmitter } }
local cars: { Car } = {}

local function makeCar(home: CFrame, color: Color3, police: boolean?): Car
	local model = Instance.new("Model")
	model.Name = "CityCar"

	local chassis = block(model, "Chassis", Vector3.new(6, 1.4, 12) * K, home, color, Enum.Material.SmoothPlastic)
	pcall(function()
		chassis.CustomPhysicalProperties = PhysicalProperties.new(1.2, 0.15, 0.1)
	end)

	local function trim(name, size, offset, tint, material, shape, alpha)
		local p = block(model, name, size * K, home * sc(offset), tint, material)
		p.CanCollide = false
		p.Massless = true
		p.Transparency = alpha or 0
		if shape then
			p.Shape = shape
		end
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = chassis
		weld.Part1 = p
		weld.Parent = chassis
		return p
	end
	local dark = Color3.fromRGB(15, 23, 42)
	local smooth = Enum.Material.SmoothPlastic
	trim("Hood", Vector3.new(5.6, 0.5, 3.4), CFrame.new(0, 0.85, -4.1), color, smooth)
	trim("Trunk", Vector3.new(5.6, 0.5, 2.4), CFrame.new(0, 0.85, 4.6), color, smooth)
	trim("Cabin", Vector3.new(5.2, 1.5, 5.6), CFrame.new(0, 1.9, 0.6), dark, Enum.Material.Glass, nil, 0.45)
	trim("RoofPanel", Vector3.new(5.3, 0.25, 4.4), CFrame.new(0, 2.75, 0.8), color, smooth)
	trim("LightBar", Vector3.new(5.4, 0.25, 0.2), CFrame.new(0, 0.75, -5.95), Color3.fromRGB(248, 250, 252), Enum.Material.Neon)
	local tail = trim("TailBar", Vector3.new(5.4, 0.25, 0.2), CFrame.new(0, 0.75, 5.95), Color3.fromRGB(150, 30, 30), Enum.Material.Neon)
	for _, x in { -3, 3 } do
		for _, z in { -3.7, 3.9 } do
			trim("Wheel", Vector3.new(0.9, 2.2, 2.2), CFrame.new(x, -0.45, z), dark, smooth, Enum.PartType.Cylinder)
			trim("Hub", Vector3.new(0.95, 1, 1), CFrame.new(x, -0.45, z), Color3.fromRGB(203, 213, 225), Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end

	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriverSeat"
	seat.Size = Vector3.new(2, 0.5, 2)
	seat.CFrame = home * sc(CFrame.new(-1.3, 0.95, 0.2))
	seat.MaxSpeed = 0
	seat.Torque = 0
	seat.TurnSpeed = 0
	seat.HeadsUpDisplay = false
	seat.Color = dark
	seat.Massless = true
	seat.Parent = model
	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = chassis
	seatWeld.Part1 = seat
	seatWeld.Parent = chassis

	local passenger = Instance.new("Seat")
	passenger.Name = "PassengerSeat"
	passenger.Size = Vector3.new(2, 0.5, 2)
	passenger.CFrame = home * sc(CFrame.new(1.3, 0.95, 0.2))
	passenger.Color = dark
	passenger.Massless = true
	passenger.Parent = model
	local passengerWeld = Instance.new("WeldConstraint")
	passengerWeld.Part0 = chassis
	passengerWeld.Part1 = passenger
	passengerWeld.Parent = chassis

	-- Keeps the car the right way up but lets it turn freely
	pcall(function()
		local att = Instance.new("Attachment")
		att.Name = "UprightAtt"
		att.Axis = Vector3.new(0, 1, 0)
		att.Parent = chassis
		local upright = Instance.new("AlignOrientation")
		upright.Name = "Upright"
		upright.Mode = Enum.OrientationAlignmentMode.OneAttachment
		upright.AlignType = Enum.AlignType.PrimaryAxisParallel
		upright.Attachment0 = att
		upright.PrimaryAxis = Vector3.new(0, 1, 0)
		upright.MaxTorque = 1e6
		upright.Responsiveness = 30
		upright.Parent = chassis
	end)

	-- Build 51: a "Drive" prompt, so nobody has to climb onto the car to reach the seat.
	-- The first player gets the driver's seat, the next one the passenger seat.
	pcall(function()
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "DrivePrompt"
		prompt.ActionText = "Drive"
		prompt.ObjectText = "Car"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Parent = chassis
		prompt.Triggered:Connect(function(plr)
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Sit or hum.Health <= 0 then
				return
			end
			if not seat.Occupant then
				seat:Sit(hum)
			elseif not passenger.Occupant then
				passenger:Sit(hum)
			end
		end)
	end)

	-- Build 79: Rocket Boost thrusters at the back (owner: Tomas wants rocket thrusters on his car).
	local flames: { ParticleEmitter } = {}
	pcall(function()
		for _, x in { -1.6, 1.6 } do
			local nozzle = Instance.new("Part")
			nozzle.Name = "Thruster"
			nozzle.Shape = Enum.PartType.Cylinder
			nozzle.Size = Vector3.new(1.2, 1, 1) * K
			nozzle.CFrame = home * sc(CFrame.new(x, 0.3, 6.3)) * CFrame.Angles(0, math.rad(90), 0)
			nozzle.Color = Color3.fromRGB(71, 85, 105)
			nozzle.Material = Enum.Material.Metal
			nozzle.CanCollide = false
			nozzle.Massless = true
			nozzle.Parent = model
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = chassis
			weld.Part1 = nozzle
			weld.Parent = nozzle
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(x, 0.3, 6.9) * K
			att.Axis = Vector3.new(0, 0, 1)
			att.Parent = chassis
			local fire = Instance.new("ParticleEmitter")
			fire.EmissionDirection = Enum.NormalId.Back
			fire.Color = ColorSequence.new(Color3.fromRGB(125, 211, 252), Color3.fromRGB(249, 115, 22))
			fire.LightEmission = 1
			fire.Size = NumberSequence.new(1.2, 0)
			fire.Lifetime = NumberRange.new(0.15, 0.35)
			fire.Speed = NumberRange.new(20, 30)
			fire.SpreadAngle = Vector2.new(8, 8)
			fire.Rate = 120
			fire.Enabled = false
			fire.Parent = att
			table.insert(flames, fire)
		end
	end)

	-- Build 80: the police car parked across the street from the station, with flashing roof lights.
	if police then
		model.Name = "PoliceCar"
		local red = trim("SirenRed", Vector3.new(2.2, 0.5, 1), CFrame.new(-1.2, 3.1, 0.8), Color3.fromRGB(239, 68, 68), Enum.Material.Neon)
		local blue = trim("SirenBlue", Vector3.new(2.2, 0.5, 1), CFrame.new(1.2, 3.1, 0.8), Color3.fromRGB(37, 99, 235), Enum.Material.Neon)
		for _, side in { Enum.NormalId.Left, Enum.NormalId.Right } do
			local gui = Instance.new("SurfaceGui")
			gui.Face = side
			gui.CanvasSize = Vector2.new(400, 60)
			gui.Parent = chassis
			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Font = Enum.Font.FredokaOne
			text.TextScaled = true
			text.TextColor3 = Color3.fromRGB(30, 58, 138)
			text.Text = "POLICE"
			text.Parent = gui
		end
		task.spawn(function()
			local on = true
			while true do
				on = not on
				red.Transparency = if on then 0 else 0.7
				blue.Transparency = if on then 0.7 else 0
				task.wait(0.4)
			end
		end)
	end

	-- tyre smoke at the back wheels (hard turns at speed)
	local smoke: { ParticleEmitter } = {}
	pcall(function()
		for _, x in { -3, 3 } do
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(x, -1, 4) * K
			att.Parent = chassis
			local puff = Instance.new("ParticleEmitter")
			puff.Color = ColorSequence.new(Color3.fromRGB(226, 226, 222))
			puff.Transparency = NumberSequence.new(0.5, 1)
			puff.Size = NumberSequence.new(0.8, 3.2)
			puff.Lifetime = NumberRange.new(0.5, 1)
			puff.Speed = NumberRange.new(1, 3)
			puff.SpreadAngle = Vector2.new(60, 60)
			puff.Rate = 40
			puff.Enabled = false
			puff.Parent = att
			table.insert(smoke, puff)
		end
	end)

	model.PrimaryPart = chassis
	model.Parent = folder
	return { model = model, chassis = chassis, seat = seat, home = home, speed = 0, steer = 0, drift = 0, tail = tail, smoke = smoke, shownSpeed = -1, idle = 0, lastOccupant = nil, stun = 0, cool = 0, boost = 0, charges = BOOST_CHARGES, recharge = 0, flames = flames }
end

local COLORS = {
	Color3.fromRGB(220, 38, 38),
	Color3.fromRGB(248, 250, 252),
	Color3.fromRGB(37, 99, 235),
	Color3.fromRGB(30, 41, 59),
}
for i, color in COLORS do
	-- Nose pointing out of the bay, towards the plaza side (+Z)
	local home = CFrame.new(LOT.X - 10.5 + (i - 1) * 7, GROUND + 1.2, LOT.Z) * CFrame.Angles(0, math.rad(180), 0)
	table.insert(cars, makeCar(home, color))
end
-- Build 80: police car on the grass across South Street from the station, nose to the east.
table.insert(cars, makeCar(CFrame.new(-100, GROUND + 1.2, -72) * CFrame.Angles(0, math.rad(-90), 0), Color3.fromRGB(248, 250, 252), true))

local function sendHome(car: Car)
	car.speed = 0
	car.idle = 0
	car.chassis.AssemblyLinearVelocity = Vector3.zero
	car.chassis.AssemblyAngularVelocity = Vector3.zero
	car.model:PivotTo(car.home)
end

-- Build 58: crash physics. The server sets each car's speed every frame, so a wall used to just
-- stop it silently. Now a hit at speed is a crash: the car bounces back and spins, sparks and
-- smoke fly from the nose, CRASH! pops up, and the driver loses control for a moment. Parked cars
-- get shoved. Street poles get knocked flat (Streets.server.luau). Nobody is hurt: kid-safe.
local function crash(car: Car, hitSpeed: number)
	car.stun = 0.7
	car.cool = 1.2
	-- Build 65: missions count the driver's crashes (Bank Run spills money on each one)
	local driver = car.seat.Occupant
	local who = driver and game:GetService("Players"):GetPlayerFromCharacter(driver.Parent)
	if who then
		who:SetAttribute("CarCrashes", (who:GetAttribute("CarCrashes") or 0) + 1)
	end
	car.speed = -math.min(16, hitSpeed * 0.45)
	local side = if math.random() < 0.5 then -1 else 1
	car.chassis.AssemblyAngularVelocity = Vector3.new(0, side * math.clamp(hitSpeed / 8, 1.5, 4.5), 0)
	pcall(function()
		local nose = Instance.new("Attachment")
		nose.Position = Vector3.new(0, 0.2, -6) * K
		nose.Parent = car.chassis
		local sparks = Instance.new("ParticleEmitter")
		sparks.Color = ColorSequence.new(Color3.fromRGB(253, 224, 71), Color3.fromRGB(249, 115, 22))
		sparks.LightEmission = 1
		sparks.Size = NumberSequence.new(0.5, 0)
		sparks.Lifetime = NumberRange.new(0.3, 0.7)
		sparks.Speed = NumberRange.new(18, 34)
		sparks.SpreadAngle = Vector2.new(70, 70)
		sparks.Acceleration = Vector3.new(0, -60, 0)
		sparks.Rate = 0
		sparks.Parent = nose
		sparks:Emit(math.clamp(math.floor(hitSpeed), 12, 45))
		local smoke = Instance.new("ParticleEmitter")
		smoke.Color = ColorSequence.new(Color3.fromRGB(203, 213, 225))
		smoke.Transparency = NumberSequence.new(0.4, 1)
		smoke.Size = NumberSequence.new(1.5, 5)
		smoke.Lifetime = NumberRange.new(0.8, 1.6)
		smoke.Speed = NumberRange.new(2, 6)
		smoke.SpreadAngle = Vector2.new(180, 180)
		smoke.Rate = 0
		smoke.Parent = nose
		smoke:Emit(10)
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(170, 50)
		gui.StudsOffset = Vector3.new(0, 6, 0)
		gui.AlwaysOnTop = true
		gui.Parent = nose
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.LuckiestGuy
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(250, 204, 21)
		label.TextStrokeTransparency = 0
		label.Text = if hitSpeed > 34 then "BIG CRASH!" else "CRASH!"
		label.Parent = gui
		local bang = Instance.new("Sound")
		bang.SoundId = "rbxasset://sounds/collide.wav"
		bang.Volume = 1
		bang.RollOffMaxDistance = 120
		bang.Parent = nose
		bang:Play()
		task.delay(1.8, function()
			nose:Destroy()
		end)
	end)
end

-- build 114 (Mac: a car drove off the sand bank and across the sea at 29 mph): a car that ends up on
-- water or off the island is put back on the nearest road, facing along it, with a friendly note.
local waterParams = RaycastParams.new()
waterParams.FilterType = Enum.RaycastFilterType.Include
waterParams.FilterDescendantsInstances = { workspace.Terrain }
waterParams.IgnoreWater = false
local seaCheck = 0
local driftPaid: { [Player]: number } = {}
local camSeen: { [Player]: number } = {}
local SPEED_CAM = Vector3.new(30, 3, -116) -- Ocean Drive, in front of the Genius Town buildings
do
	local pole = Instance.new("Part")
	pole.Name = "SpeedCameraPole"
	pole.Anchored = true
	pole.Size = Vector3.new(0.5, 8, 0.5)
	pole.Position = Vector3.new(SPEED_CAM.X, 6, SPEED_CAM.Z - RoadGraph.widthOf(-125, -116, 136, -116) / 2 - 2.5)
	pole.Color = Color3.fromRGB(80, 80, 86)
	pole.Material = Enum.Material.Metal
	pole.Parent = folder
	local box = Instance.new("Part")
	box.Name = "SpeedCamera"
	box.Anchored = true
	box.CanCollide = false
	box.Size = Vector3.new(1.4, 1, 2)
	box.Position = pole.Position + Vector3.new(0, 4.4, 0.6)
	box.Color = Color3.fromRGB(240, 200, 60)
	box.Parent = folder
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(150, 34)
	gui.StudsOffset = Vector3.new(0, 1.8, 0)
	gui.MaxDistance = 70
	gui.Parent = box
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.2
	l.Text = "📸 25 mph"
	l.Parent = gui
end
game:GetService("Players").PlayerRemoving:Connect(function(plr)
	driftPaid[plr] = nil
	camSeen[plr] = nil
end)
local function backToRoad(car: Car)
	local p = car.chassis.Position
	local si, at = RoadGraph.snap({ x = p.X, z = p.Z })
	local st = RoadGraph.STREETS[si]
	local dir = Vector3.new(st[3] - st[1], 0, st[4] - st[2])
	dir = if dir.Magnitude > 0.1 then dir.Unit else Vector3.new(0, 0, -1)
	local spot = Vector3.new(at.x, GROUND + 1.2, at.z)
	car.speed = 0
	car.chassis.AssemblyLinearVelocity = Vector3.zero
	car.chassis.AssemblyAngularVelocity = Vector3.zero
	car.model:PivotTo(CFrame.lookAt(spot, spot + dir))
	local driver = car.seat.Occupant
	local who = driver and game:GetService("Players"):GetPlayerFromCharacter(driver.Parent)
	if who then
		who:SetAttribute("Coach", "🌊 Cars can't drive on water! A tow truck put you back on the road. (Real cars sink: water is too soft to hold them up.)")
	end
end

RunService.Heartbeat:Connect(function(dt)
	seaCheck += dt
	if seaCheck >= 0.3 then
		seaCheck = 0
		for _, car in cars do
			local p = car.chassis.Position
			local hit = workspace:Raycast(p + Vector3.new(0, 2, 0), Vector3.new(0, -14, 0), waterParams)
			if p.Y < -6 or (hit and hit.Material == Enum.Material.Water) then
				backToRoad(car)
			end
		end
	end
	for _, car in cars do
		car.cool = math.max(0, car.cool - dt)
		car.stun = math.max(0, car.stun - dt)
		if car.charges < BOOST_CHARGES then
			car.recharge += dt
			if car.recharge >= BOOST_REFILL then
				car.recharge = 0
				car.charges += 1
			end
		end
		local boosting = car.boost > 0
		if boosting then
			car.boost = math.max(0, car.boost - dt)
			if car.boost <= 0 or not car.seat.Occupant then
				car.boost = 0
				for _, f in car.flames do
					f.Enabled = false
				end
			end
		end
		local driverPlr = car.seat.Occupant and game:GetService("Players"):GetPlayerFromCharacter(car.seat.Occupant.Parent)
		if driverPlr and driverPlr:GetAttribute("BoostCharges") ~= car.charges then
			driverPlr:SetAttribute("BoostCharges", car.charges)
		end
		local chassis, seat = car.chassis, car.seat
		local occupant = seat.Occupant
		if occupant ~= car.lastOccupant then
			local before = car.lastOccupant and game:GetService("Players"):GetPlayerFromCharacter(car.lastOccupant.Parent)
			if before then
				before:SetAttribute("CarSpeed", nil)
			end
			car.shownSpeed = -1
			for _, puff in car.smoke do
				puff.Enabled = false
			end
			car.lastOccupant = occupant
			car.idle = 0
			-- The server drives the car, so it must own the physics even with a player sitting in it.
			pcall(function()
				chassis:SetNetworkOwner(nil)
			end)
		end
		if occupant then
			local throttle = if car.stun > 0 then 0 else seat.ThrottleFloat
			local target = if throttle >= 0 then throttle * MAX_SPEED else throttle * REVERSE
			if boosting and car.stun <= 0 then
				target = BOOST_SPEED
			end
			local look = chassis.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude > 0.01 then
				flat = flat.Unit
			end
			-- What the car really did since last frame: far slower than asked means it hit something.
			local moved = chassis.AssemblyLinearVelocity:Dot(flat)
			if car.cool <= 0 and car.speed > 14 and moved < car.speed * 0.4 then
				crash(car, car.speed)
			end
			-- smooth steering (a phone stick jumps straight to full lock)
			car.steer += (seat.SteerFloat - car.steer) * math.min(1, dt * 7)
			-- ease off in a hard turn at speed, like a real driver
			if not boosting and target > 24 then
				target *= 1 - 0.3 * math.abs(car.steer)
			end
			local braking = (throttle < -0.1 and car.speed > 2) or target < car.speed - 6
			car.speed += (target - car.speed) * math.min(1, dt * (if boosting then 6 elseif braking then 4 else 2.5))
			local vy = chassis.AssemblyLinearVelocity.Y
			if boosting then
				vy += workspace.Gravity * BOOST_ANTIGRAV * dt
				if chassis.Position.Y > GROUND + BOOST_CEILING and vy > 0 then
					vy = 0
				end
			end
			chassis.AssemblyLinearVelocity = flat * car.speed + Vector3.new(0, vy, 0)
			if car.stun <= 0 then
				-- a turning circle: yaw = speed / radius, the radius growing with speed
				local v = car.speed
				local radius = MIN_RADIUS + math.abs(v) * 0.25
				local yaw = math.min(MAX_YAW, math.abs(v) / radius) * (if v < 0 then -1 else 1)
				local spin = -car.steer * yaw
				-- lane assist: driving straight down a street, the car settles onto the street's direction
				if math.abs(car.steer) < 0.12 and math.abs(v) > 8 then
					local p = chassis.Position
					if RoadGraph.onRoad(p.X, p.Z, 0) then
						local heading = math.atan2(-flat.X, -flat.Z)
						local axis = math.floor(heading / (math.pi / 2) + 0.5) * (math.pi / 2)
						local off = heading - axis
						if math.abs(off) < math.rad(14) then
							spin -= off * 2.2
						end
					end
				end
				chassis.AssemblyAngularVelocity = Vector3.new(0, spin, 0)
			end
			local skid = math.abs(car.steer) > 0.75 and math.abs(car.speed) > 30
			for _, puff in car.smoke do
				puff.Enabled = skid
			end
			-- build 117: drift score: hold a smoky turn and get a score when it ends
			if skid then
				car.drift += dt
			elseif car.drift > 0 then
				if car.drift >= 1.2 and driverPlr then
					local secs = math.floor(car.drift * 10 + 0.5) / 10
					driverPlr:SetAttribute("FlashText", "🔥 DRIFT " .. secs .. " s!" .. (if car.drift >= 3 then " +1 ticket" else ""))
					if car.drift >= 3 and os.clock() - (driftPaid[driverPlr] or -999) > 30 then
						driftPaid[driverPlr] = os.clock()
						local d = driverPlr:FindFirstChild("AppData")
						local t = d and d:FindFirstChild("Tickets")
						if t and t:IsA("IntValue") then
							t.Value += 1
						end
					end
				end
				car.drift = 0
			end
			-- build 117: speed camera on Ocean Drive teaches the town speed limit (no fines, kid-safe)
			if driverPlr and (chassis.Position - SPEED_CAM).Magnitude < 14 then
				local mph = math.floor(math.abs(car.speed) * 0.68 + 0.5)
				if mph > 30 and os.clock() - (camSeen[driverPlr] or -999) > 40 then
					camSeen[driverPlr] = os.clock()
					driverPlr:SetAttribute("Coach", "📸 SPEED CAMERA: " .. mph .. " mph! The town limit is 25 mph. A car's braking distance grows with speed squared: at 40 mph it needs about 2.5 times as far to stop as at 25 mph.")
				end
			end
			if car.tail then
				car.tail.Color = if braking then Color3.fromRGB(255, 50, 50) else Color3.fromRGB(150, 30, 30)
			end
			if driverPlr then
				local shown = math.floor(math.abs(car.speed) + 0.5)
				if shown ~= car.shownSpeed then
					car.shownSpeed = shown
					driverPlr:SetAttribute("CarSpeed", shown)
				end
			end
		elseif math.abs(car.speed) > 0.5 then
			car.speed *= math.max(0, 1 - dt * 3)
		else
			car.speed = 0
			local away = (chassis.Position - car.home.Position).Magnitude
			if chassis.Position.Y < -30 then
				sendHome(car)
			elseif away > 8 then
				car.idle += dt
				if car.idle > 45 then
					sendHome(car)
				end
			end
		end
	end
end)

-- Build 56: cars drive through the helper robots instead of jamming against them (in the Studio
-- drive test a car stopped dead on Luna, twice). Players still bump and punch the robots.
task.spawn(function()
	local ok = pcall(function()
		local physics = game:GetService("PhysicsService")
		physics:RegisterCollisionGroup("CityCars")
		physics:RegisterCollisionGroup("Helpers")
		physics:CollisionGroupSetCollidable("CityCars", "Helpers", false)
	end)
	if not ok then
		return
	end
	local function group(model: Instance, name: string)
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.CollisionGroup = name
			end
		end
	end
	for _, car in cars do
		group(car.model, "CityCars")
	end
	local players = game:GetService("Players")
	for _ = 1, 6 do
		for _, child in workspace:GetChildren() do
			if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") and not players:GetPlayerFromCharacter(child) then
				group(child, "Helpers")
			end
		end
		task.wait(5)
	end
end)

-- Build 79: Rocket Boost request from the driver (CarBoost.client.luau: button or Shift/B key).
do
	local Players = game:GetService("Players")
	local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
	local boostEv = Instance.new("RemoteEvent")
	boostEv.Name = "CarBoost"
	boostEv.Parent = remotes
	local taught: { [Player]: number } = {}
	local FACTS = {
		"Rocket fact: thrusters push hot gas backwards, so the car is pushed forwards. That is Newton's third law.",
		"Rocket fact: a rocket needs to go about 17,500 miles an hour to stay in orbit round Earth.",
		"Rocket fact: gravity pulls everything down. The thrusters push up harder for a moment, so you fly!",
		"Rocket fact: thrust is a push. More thrust and less weight means more speed.",
	}
	Players.PlayerRemoving:Connect(function(plr)
		taught[plr] = nil
	end)
	boostEv.OnServerEvent:Connect(function(plr)
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return
		end
		for _, car in cars do
			if car.seat.Occupant == hum then
				if car.boost > 0 or car.stun > 0 or car.charges <= 0 then
					return
				end
				car.charges -= 1
				car.boost = BOOST_TIME
				car.cool = math.max(car.cool, 0.4)
				car.speed = math.max(car.speed, MAX_SPEED)
				local v = car.chassis.AssemblyLinearVelocity
				car.chassis.AssemblyLinearVelocity = Vector3.new(v.X, BOOST_LIFT, v.Z)
				for _, f in car.flames do
					f.Enabled = true
				end
				plr:SetAttribute("BoostCharges", car.charges)
				local n = (taught[plr] or 0) + 1
				taught[plr] = n
				if n == 1 or n % 6 == 0 then
					plr:SetAttribute("Coach", "🚀 ROCKET BOOST! " .. FACTS[(n // 6) % #FACTS + 1])
				end
				return
			end
		end
	end)
end
