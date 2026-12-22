-- CityMissions.server.luau (build 62; Taxi Driver in 64; Bank Run and Police Chase in 65)
-- Missions out in the open city, taken from the app's city driving game (Brick Bay). First one:
-- PIZZA RUSH. Drive (or run) through the pizza ring by the Pizza Palace stall on South Street,
-- then get the pizza to the glowing column before the timer runs out. Tickets for a delivery,
-- a bonus for a fast one, and a pizza maths fact every time. Kid-safe, no brand names.

local Players = game:GetService("Players")
local Building = require(script.Parent.Building)
local SharedFolder = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local RoadGraph = require(SharedFolder:WaitForChild("RoadGraph"))
local BotBrain = require(SharedFolder:WaitForChild("BotBrain"))

local folder = Instance.new("Folder")
folder.Name = "CityMissions"
folder.Parent = workspace

local GROUND = 2
local smooth = Enum.Material.SmoothPlastic
local RED = Color3.fromRGB(220, 38, 38)
local CREAM = Color3.fromRGB(254, 243, 199)
local STALL = Vector3.new(-61, GROUND, -43)
local PICKUP = Vector3.new(-61, GROUND, -49.5) -- build 66: at the kerb in front of the stall, not in the driving lane

-- The stall: counter, striped awning on four posts, a big pizza on the roof and a sign
do
	Building.block(folder, "PizzaCounter", Vector3.new(9, 3, 2), STALL + Vector3.new(0, 1.5, 0), RED, smooth, true)
	Building.block(folder, "PizzaCounterTop", Vector3.new(9.6, 0.4, 2.6), STALL + Vector3.new(0, 3.2, 0), CREAM, smooth, false)
	for _, x in { -4.5, 4.5 } do
		for _, z in { -2.5, 2.5 } do
			Building.block(folder, "PizzaPost", Vector3.new(0.4, 8, 0.4), STALL + Vector3.new(x, 4, z), CREAM, Enum.Material.Metal, false)
		end
	end
	for i = 0, 4 do
		Building.block(folder, "PizzaAwning", Vector3.new(2, 0.4, 6.4), STALL + Vector3.new(-4 + i * 2, 8.2, 0), if i % 2 == 0 then RED else CREAM, smooth, false)
	end
	local pie = Building.block(folder, "PizzaPie", Vector3.new(0.6, 6, 6), STALL + Vector3.new(0, 9, 0), Color3.fromRGB(251, 191, 36), smooth, false)
	pie.Shape = Enum.PartType.Cylinder
	pie.CFrame = CFrame.new(pie.Position) * CFrame.Angles(0, 0, math.rad(90))
	for _, spot in { { -1.2, 1 }, { 1.4, 0.6 }, { 0.2, -1.5 }, { -1.6, -0.9 }, { 1.5, -1.3 } } do
		local dot = Building.block(folder, "Pepperoni", Vector3.new(0.3, 1.2, 1.2), STALL + Vector3.new(spot[1], 9.3, spot[2]), RED, smooth, false)
		dot.Shape = Enum.PartType.Cylinder
		dot.CFrame = CFrame.new(dot.Position) * CFrame.Angles(0, 0, math.rad(90))
	end
	local board = Building.block(folder, "PizzaSign", Vector3.new(10, 2.2, 0.4), STALL + Vector3.new(0, 6.6, -3.3), Color3.fromRGB(21, 128, 61), smooth, false)
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.CanvasSize = Vector2.new(600, 130)
	face.Parent = board
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Text = "PIZZA PALACE"
	text.Parent = face
end

-- Taxi stand (build 64): a yellow shelter with a checker stripe on Space Street
local TAXI = Vector3.new(60, GROUND, 87) -- build 65: further back, the camera sat inside the shelter
local TAXI_PICKUP = Vector3.new(56, GROUND, 80.5) -- at the kerb in front of the shelter
local YELLOW = Color3.fromRGB(250, 204, 21)
do
	Building.block(folder, "TaxiBack", Vector3.new(10, 6, 0.5), TAXI + Vector3.new(0, 3, 2), YELLOW, smooth, true)
	Building.block(folder, "TaxiRoof", Vector3.new(11, 0.5, 5), TAXI + Vector3.new(0, 6.25, 0), YELLOW, smooth, false)
	Building.block(folder, "TaxiBench", Vector3.new(8, 0.6, 1.6), TAXI + Vector3.new(0, 1.6, 1), Color3.fromRGB(30, 41, 59), smooth, true)
	for _, x in { -5, 5 } do
		Building.block(folder, "TaxiPost", Vector3.new(0.4, 6, 0.4), TAXI + Vector3.new(x, 3, -2.2), Color3.fromRGB(30, 41, 59), Enum.Material.Metal, false)
	end
	for i = 0, 9 do
		Building.block(folder, "TaxiChecker", Vector3.new(1, 0.6, 0.2), TAXI + Vector3.new(-4.5 + i, 6.8, -2.4), if i % 2 == 0 then Color3.fromRGB(15, 23, 42) else Color3.new(1, 1, 1), smooth, false)
	end
	local board = Building.block(folder, "TaxiSign", Vector3.new(8, 2, 0.4), TAXI + Vector3.new(0, 8.4, -2.4), Color3.fromRGB(15, 23, 42), smooth, false)
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.CanvasSize = Vector2.new(500, 120)
	face.Parent = board
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextColor3 = YELLOW
	text.Text = "TAXI STAND"
	text.Parent = face
end

-- Bank (build 65): stone front with columns on Space Street. You are the bank's delivery driver.
local BANK = Vector3.new(82, GROUND - 0.8, 87)
local BANK_PICKUP = Vector3.new(82, GROUND, 78.5) -- at the kerb in front of the bank steps (build 74: off the Laser Tag footpath)
do
	local stone = Color3.fromRGB(226, 232, 240)
	local bank = Building.make(folder, {
		name = "Bank", at = BANK, size = Vector3.new(16, 11, 10),
		wall = stone, roof = Color3.fromRGB(100, 116, 139), sign = "BANK", signColor = Color3.fromRGB(21, 128, 61),
		glass = Color3.fromRGB(253, 224, 71),
	})
	for _, x in { -6.5, -2.2, 2.2, 6.5 } do
		local column = Building.block(bank, "Column", Vector3.new(9, 1.4, 1.4), Vector3.new(BANK.X + x, BANK.Y + 4.5, BANK.Z - 6.2), stone, Enum.Material.Marble, false)
		column.Shape = Enum.PartType.Cylinder
		column.CFrame = CFrame.new(column.Position) * CFrame.Angles(0, 0, math.rad(90))
	end
	Building.block(bank, "Porch", Vector3.new(16, 0.8, 3), Vector3.new(BANK.X, BANK.Y + 9.4, BANK.Z - 6.2), stone, Enum.Material.Marble, false)
end

-- Police station (build 65): small blue station on South Street with a flashing light
local POLICE = Vector3.new(-104, GROUND - 0.8, -42)
local POLICE_PICKUP = Vector3.new(-104, GROUND, -52) -- at the kerb in front of the station
local BLUE = Color3.fromRGB(37, 99, 235)
local beacon
do
	local station = Building.make(folder, {
		name = "PoliceStation", at = POLICE, size = Vector3.new(9, 9, 9),
		wall = Color3.fromRGB(30, 58, 138), roof = Color3.fromRGB(15, 23, 42), sign = "POLICE", signColor = BLUE,
	})
	beacon = Building.block(station, "Beacon", Vector3.new(1.4, 1.4, 1.4), Vector3.new(POLICE.X, POLICE.Y + 10.4, POLICE.Z), BLUE, Enum.Material.Neon, false)
	beacon.Shape = Enum.PartType.Ball
end
task.spawn(function()
	local red = Color3.fromRGB(239, 68, 68)
	while true do
		beacon.Color = BLUE
		task.wait(0.5)
		beacon.Color = red
		task.wait(0.5)
	end
end)

local function banner(part, textValue, color)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(260, 60)
	gui.StudsOffset = Vector3.new(0, 9, 0)
	gui.MaxDistance = 400
	gui.AlwaysOnTop = true
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Text = textValue
	label.Parent = gui
	return label
end

local ORANGE = Color3.fromRGB(251, 146, 60)
local GREEN = Color3.fromRGB(74, 222, 128)

local function ringAt(name, at, color, words)
	local ring = Building.block(folder, name, Vector3.new(0.4, 7, 7), at + Vector3.new(0, 0.3, 0), color, Enum.Material.Neon, false)
	ring.Shape = Enum.PartType.Cylinder
	ring.CFrame = CFrame.new(ring.Position) * CFrame.Angles(0, 0, math.rad(90))
	ring.Transparency = 0.35
	local label = banner(ring, words, color)
	local gui = label.Parent :: BillboardGui
	gui.MaxDistance = 110 -- build 89: ring labels piled into one strip at spawn (play test)
	gui.AlwaysOnTop = false
end
ringAt("PizzaPickup", PICKUP, ORANGE, "PIZZA RUSH: pull up here")
ringAt("TaxiPickup", TAXI_PICKUP, YELLOW, "TAXI DRIVER: pull up here")
ringAt("BankPickup", BANK_PICKUP, GREEN, "BANK RUN: pull up here")
ringAt("PolicePickup", POLICE_PICKUP, BLUE, "POLICE CHASE: pull up here in a car")

-- Balloon Grab (build 78, from the app's Brick Bay city): pick up 5 party balloons, drive them to the party.
-- Every crash pops one balloon. At the party you learn the multiplication: balloons x price.
local BALLOON_PICKUP = Vector3.new(-28, GROUND, -49.5) -- grass east of the junction, clear of the car park and the reel pads
local PINK = Color3.fromRGB(244, 114, 182)
ringAt("BalloonPickup", BALLOON_PICKUP, PINK, "BALLOON GRAB: pull up here")
do
	local colors = { PINK, Color3.fromRGB(96, 165, 250), Color3.fromRGB(250, 204, 21), Color3.fromRGB(74, 222, 128), Color3.fromRGB(167, 139, 250) }
	for i, c in colors do
		local b = Building.block(folder, "BalloonDecor", Vector3.new(2.2, 2.6, 2.2), BALLOON_PICKUP + Vector3.new(-6 + i * 2, 9 + (i % 2), -5), c, smooth, false)
		b.Shape = Enum.PartType.Ball
		Building.block(folder, "BalloonString", Vector3.new(0.08, 6, 0.08), BALLOON_PICKUP + Vector3.new(-6 + i * 2, 5, -5), Color3.new(1, 1, 1), smooth, false)
	end
end

-- Genius Raceway (build 72): a timed lap of the whole ring road, checkpoint by checkpoint.
local RACE_PICKUP = Vector3.new(108, GROUND, -50)
local RACE_START = Vector3.new(98, GROUND, -50)
local RACE_RED = Color3.fromRGB(239, 68, 68)
ringAt("RacePickup", RACE_PICKUP, RACE_RED, "GENIUS RACEWAY: pull up here in a car")
do
	for _, x in { -9, 9 } do
		Building.block(folder, "RaceArchPost", Vector3.new(0.8, 12, 0.8), RACE_START + Vector3.new(x, 6, 0), Color3.fromRGB(15, 23, 42), Enum.Material.Metal, false)
	end
	local span = Building.block(folder, "RaceArch", Vector3.new(19, 2.4, 0.6), RACE_START + Vector3.new(0, 11.5, 0), RACE_RED, smooth, false)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(800, 100)
		gui.Parent = span
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Font = Enum.Font.FredokaOne
		text.TextScaled = true
		text.TextColor3 = Color3.new(1, 1, 1)
		text.Text = "GENIUS RACEWAY  START / FINISH"
		text.Parent = gui
	end
	for i = -5, 5 do
		Building.block(folder, "RaceChecker", Vector3.new(1.5, 0.06, 1.5), RACE_START + Vector3.new(i * 1.5, 0.2, if i % 2 == 0 then -0.75 else 0.75), Color3.new(1, 1, 1), smooth, false)
	end
end

-- Where a job can go: the street in front of each place. The clue is what a taxi passenger says:
-- you have to work out the place (learning built in). The column shows up later as a hint.
local DROPS = {
	{ name = "the HOSPITAL", clue = "the place where doctors and nurses help sick people", at = Vector3.new(-100, GROUND, -109) },
	{ name = "the CYBER LAB", clue = "the place where experts stop hackers", at = Vector3.new(-68, GROUND, -109) },
	{ name = "the BUSINESS TOWER", clue = "the tall place where a boss runs a company", at = Vector3.new(70, GROUND, -109) },
	{ name = "the AIRPORT", clue = "the place where planes take off and land", at = Vector3.new(104, GROUND, 0) },
	{ name = "the SCIENCE LAB", clue = "the place with flasks, experiments and the table of elements", at = Vector3.new(-82, GROUND, -55) },
	{ name = "CITY STREET", clue = "the street between the tall city buildings", at = Vector3.new(-85, GROUND, 92) },
	{ name = "the WORLD MAP on Ocean Drive", clue = "the place where you can see every continent", at = Vector3.new(0, GROUND, -116) },
	{ name = "VOLT ROAD", clue = "the road where electric cars race and charge", at = Vector3.new(-141, GROUND, 0) },
	{ name = "the COURTHOUSE", clue = "the place where a judge and jury decide what is fair", at = Vector3.new(122, GROUND, -109) },
}

local FACTS = {
	pizza = {
		"Pizza maths: 8 slices, you eat 2. That is 2/8, which is 1/4 of the pizza.",
		"Pizza maths: half of a 12-slice pizza is 6 slices. 6/12 = 1/2.",
		"Pizza maths: 3 pizzas with 8 slices each is 3 x 8 = 24 slices.",
		"Pizza maths: a pizza is a circle. All the way round is 360 degrees, so 4 equal slices are 90 degrees each.",
		"Pizza maths: 4 friends share 2 pizzas equally. Each gets 2/4 = 1/2 a pizza.",
		"Pizza maths: a 16 inch pizza is 4 times as big as an 8 inch one, not 2 times. Area grows with the square.",
		"Pizza maths: $12 pizza split by 3 friends is 12 / 3 = $4 each.",
		"Pizza maths: 10 slices, 3 left. 3/10 is 30 percent of the pizza.",
	},
	taxi = {
		"Taxi maths: speed = distance / time. 60 miles in 2 hours is 30 miles an hour.",
		"Taxi maths: a $2 start fee plus $3 a mile for 4 miles is 2 + 3 x 4 = $14.",
		"Taxi maths: a 15 percent tip on a $20 ride is $3.",
		"Map fact: north, east, south, west go clockwise. Never Eat Soggy Waffles.",
		"Taxi maths: 3 rides of 12 minutes each take 36 minutes.",
		"Map fact: a map scale of 1 inch to 1 mile means 5 inches on the map is 5 miles.",
	},
	balloon = {
		"Party maths: 5 balloons at $3 each cost 5 x 3 = $15.",
		"Science fact: helium is lighter than air, so helium balloons float up.",
		"Party maths: 4 friends and 12 balloons is 12 / 4 = 3 balloons each.",
		"Science fact: a balloon rubbed on your hair sticks to the wall. That is static electricity.",
		"Party maths: 3 of 5 balloons saved is 3/5, which is 60 percent.",
	},
	bank = {
		"Money fact: a bank keeps your money safe and pays you a little extra called interest.",
		"Money fact: $100 at 5 percent interest earns $5 in a year.",
		"Money fact: saving $5 a week for a year is 5 x 52 = $260.",
		"Money fact: a budget is a plan for your money: some to spend, some to save, some to share.",
		"Money fact: 4 quarters, 10 dimes, 20 nickels or 100 pennies all make $1.",
	},
	police = {
		"Detective fact: every fingerprint is different, even on identical twins.",
		"Law fact: police officers enforce laws, courts decide if a law was broken, and lawmakers write the laws.",
		"Detective fact: an alibi is proof you were somewhere else when it happened.",
		"Safety fact: in an emergency in the USA you call 911 and say where you are first.",
		"Detective fact: evidence is anything that helps prove what really happened.",
	},
}

local function tickets(plr)
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	local t = d:FindFirstChild("Tickets")
	if not t then
		t = Instance.new("IntValue")
		t.Name = "Tickets"
		t.Parent = d
	end
	return t
end

local function flat(a: Vector3, b: Vector3)
	return (Vector3.new(a.X, 0, a.Z) - Vector3.new(b.X, 0, b.Z)).Magnitude
end

local served = 0
local function fact(kind: string, n: number)
	local list = FACTS[kind]
	return list[(served + n) % #list + 1]
end

-- ---------- Delivery jobs: pizza, taxi, bank ----------
type Run = { kind: string, drop: number, marker: BasePart?, label: TextLabel?, deadline: number, allowed: number, hintAt: number, hinted: boolean, crashes: number }
local runs: { [Player]: Run } = {}
local rest: { [Player]: number } = {} -- no instant restart while still sitting in a ring

local function column(at: Vector3, color: Color3, words: string)
	local marker = Building.block(folder, "JobDrop", Vector3.new(60, 10, 10), at + Vector3.new(0, 30, 0), color, Enum.Material.Neon, false)
	marker.Shape = Enum.PartType.Cylinder
	marker.CFrame = CFrame.new(marker.Position) * CFrame.Angles(0, 0, math.rad(90))
	marker.Transparency = 0.6
	return marker, banner(marker, words, color)
end

-- Build 79: GTA-style objective. GoTo/GoText/GoColor tell GPS.client.luau where to draw the road line.
local function goTo(plr: Player, at: Vector3?, text: string, color: Color3)
	plr:SetAttribute("GoTo", at)
	plr:SetAttribute("GoText", text)
	plr:SetAttribute("GoColor", color)
end

local function goClear(plr: Player)
	plr:SetAttribute("GoTo", nil)
	plr:SetAttribute("GoText", nil)
end

local function finish(plr: Player)
	local run = runs[plr]
	if run then
		if run.marker then
			run.marker:Destroy()
		end
		runs[plr] = nil
		rest[plr] = os.clock() + 4
		goClear(plr)
		plr:SetAttribute("OnJob", false)
	end
end

local function crashCount(plr: Player): number
	return plr:GetAttribute("CarCrashes") or 0
end

local function start(plr: Player, kind: string, from: Vector3)
	served += 1
	local pick = (served * 3 + plr.UserId) % #DROPS + 1
	if flat(from, DROPS[pick].at) < 40 then
		pick = pick % #DROPS + 1 -- never a job to the place you are standing at
	end
	local drop = DROPS[pick]
	local allowed = math.floor(flat(from, drop.at) / 9 + 30)
	local uniform = plr:GetAttribute("Disguise") -- build 69: career uniforms give abilities (Disguises.server.luau)
	if uniform == "doctor" then
		allowed = math.floor(allowed * 1.2)
	end
	local now = os.clock()
	local run: Run = { kind = kind, drop = pick, marker = nil, label = nil, deadline = now + allowed, allowed = allowed, hintAt = now, hinted = true, crashes = crashCount(plr) }
	if kind == "pizza" then
		run.marker, run.label = column(drop.at, ORANGE, "PIZZA HERE")
		goTo(plr, drop.at, "🍕 Deliver the pizza to " .. drop.name, ORANGE)
		plr:SetAttribute("Coach", "PIZZA RUSH! Get the pizza to " .. drop.name .. " in " .. allowed .. " seconds. Follow the orange column.")
	elseif kind == "balloon" then
		run.marker, run.label = column(drop.at, PINK, "PARTY HERE")
		goTo(plr, drop.at, "🎈 Take the balloons to the party at " .. drop.name, PINK)
		plr:SetAttribute("Coach", "BALLOON GRAB! Take 5 balloons to the party at " .. drop.name .. ". Every crash pops one! " .. allowed .. " seconds.")
	elseif kind == "bank" then
		run.marker, run.label = column(drop.at, GREEN, "PAYROLL HERE")
		goTo(plr, drop.at, "💰 Take the pay to " .. drop.name .. ". Don't crash!", GREEN)
		plr:SetAttribute("Coach", "BANK RUN! You are carrying $1,000 of pay to " .. drop.name .. ". Every crash drops a $100 bag. " .. allowed .. " seconds.")
	else
		-- Taxi: only a clue at first. Work out the place. The yellow column appears after 15 s.
		run.allowed = allowed + 15
		run.deadline = now + run.allowed
		run.hintAt = now + (if uniform == "cyber" then 5 else 15)
		run.hinted = false
		goTo(plr, nil, "🚕 Where does the passenger want to go? Think! A hint comes soon.", YELLOW)
		plr:SetAttribute("Coach", "TAXI! Your passenger says: take me to " .. drop.clue .. ". You have " .. run.allowed .. " seconds.")
	end
	runs[plr] = run
	plr:SetAttribute("OnJob", true) -- Guidance stays quiet during a job
end

local function stepRun(plr: Player, run: Run, pos: Vector3, now: number)
	local drop = DROPS[run.drop]
	local left = math.ceil(run.deadline - now)
	if not run.hinted and now >= run.hintAt then
		run.hinted = true
		run.marker, run.label = column(drop.at, YELLOW, "TAXI DROP")
		plr:SetAttribute("Coach", "Hint: it is " .. drop.name .. ". Follow the yellow column.")
		goTo(plr, drop.at, "🚕 Drive your passenger to " .. drop.name, YELLOW)
	end
	local cash = math.max(0, 1000 - (crashCount(plr) - run.crashes) * 100)
	if run.label then
		local balloons = math.max(0, 5 - (crashCount(plr) - run.crashes))
		local word = if run.kind == "pizza" then "PIZZA HERE  " elseif run.kind == "bank" then "PAYROLL $" .. cash .. "  " elseif run.kind == "balloon" then "PARTY  🎈x" .. balloons .. "  " else "TAXI DROP  "
		run.label.Text = word .. math.max(0, left) .. " s"
	end
	if flat(pos, drop.at) < 11 then
		local won, praise
		if run.kind == "taxi" then
			local noHint = run.marker == nil
			won = if noHint then 7 else 4
			praise = (if noHint then "You worked it out with no hint!" else "Passenger delivered!") .. " It was " .. drop.name .. "."
		elseif run.kind == "balloon" then
			local saved = math.max(0, 5 - (crashCount(plr) - run.crashes))
			local price = 2 + (run.drop % 4)
			won = 1 + saved
			praise = "Party saved! " .. saved .. " of 5 balloons made it. " .. saved .. " balloons x $" .. price .. " = $" .. (saved * price) .. "."
		elseif run.kind == "bank" then
			won = 2 + math.floor(cash / 250)
			praise = "Payroll delivered: $" .. (if cash >= 1000 then "1,000" else tostring(cash)) .. " of $1,000. That is " .. math.floor(cash / 10) .. " percent."
		else
			local quick = (run.deadline - now) > run.allowed * 0.4
			won = if quick then 5 else 3
			praise = "Delivered" .. (if quick then ", and FAST!" else "!")
		end
		if plr:GetAttribute("Disguise") == "boss" then
			won += 1
			praise ..= " Boss bonus!"
		end
		tickets(plr).Value += won
		plr:SetAttribute("Coach", praise .. " +" .. won .. " tickets. " .. fact(run.kind, run.drop))
		finish(plr)
	elseif left <= 0 then
		local sorry = if run.kind == "pizza" then "The pizza went cold. Pull up at Pizza Palace to try again."
			elseif run.kind == "bank" then "Too late, the workers went home. Try again at the Bank."
			elseif run.kind == "balloon" then "The party started without the balloons. Try again at the pink ring."
			else "The passenger gave up waiting. It was " .. drop.name .. ". Try again at the Taxi Stand."
		plr:SetAttribute("Coach", sorry)
		finish(plr)
	end
end

-- ---------- Police chase: catch the Cake Bandit (from the app's Undercover Cop) ----------
-- The bandit's car laps the block round the Hospital and Cyber Lab. Bump it 3 times in your car.
local LOOP = { Vector3.new(-125, GROUND, -116), Vector3.new(-42, GROUND, -116), Vector3.new(-42, GROUND, -58), Vector3.new(-125, GROUND, -58) }
-- build 109: during a chase the bandit is a getaway driver (BotBrain.fleeNext): at every crossing he
-- picks the street that takes him away from your police car, avoids turning back, jukes round corners
-- when you're right behind him, and stays on Genius Town's island. He slows down when you fall far
-- behind (so you can always catch up) and races when you're close.
type Chase = { car: Model, leg: number, along: number, bumps: number, deadline: number, nextBump: number, speed: number, from: number, to: number, came: number? }
local NODES, ADJ = RoadGraph.graph()
local function onIsland(i: number): boolean
	local n = NODES[i]
	return math.sqrt(n.x * n.x + n.z * n.z) < 175
end
local function nearestNode(at: Vector3): number
	local best, bestD = 1, math.huge
	for i, n in NODES do
		if onIsland(i) then
			local d = (n.x - at.X) ^ 2 + (n.z - at.Z) ^ 2
			if d < bestD then
				best, bestD = i, d
			end
		end
	end
	return best
end
local chases: { [Player]: Chase } = {}
local banditRest: { [Player]: number } = {} -- no instant new chase right after one ends

local function banditCar()
	local model = Instance.new("Model")
	model.Name = "CakeBandit"
	local body = Building.block(model, "Body", Vector3.new(6, 1.6, 11), Vector3.new(0, 1.4, 0), Color3.fromRGB(124, 58, 237), smooth, false)
	Building.block(model, "Cabin", Vector3.new(5, 1.6, 5), Vector3.new(0, 3, 0.5), Color3.fromRGB(30, 27, 75), smooth, false)
	local cake = Building.block(model, "Cake", Vector3.new(1.6, 3, 3), Vector3.new(0, 4.6, 0.5), Color3.fromRGB(253, 164, 175), smooth, false)
	cake.Shape = Enum.PartType.Cylinder
	cake.CFrame = CFrame.new(cake.Position) * CFrame.Angles(0, 0, math.rad(90))
	Building.block(model, "Cherry", Vector3.new(0.8, 0.8, 0.8), Vector3.new(0, 5.8, 0.5), Color3.fromRGB(220, 38, 38), Enum.Material.Neon, false).Shape = Enum.PartType.Ball
	for _, x in { -3, 3 } do
		for _, z in { -3.6, 3.6 } do
			local wheel = Building.block(model, "Wheel", Vector3.new(0.8, 2.2, 2.2), Vector3.new(x, 1.1, z), Color3.fromRGB(15, 23, 42), smooth, false)
			wheel.Shape = Enum.PartType.Cylinder
		end
	end
	banner(body, "CAKE BANDIT", Color3.fromRGB(253, 164, 175))
	model.PrimaryPart = body
	model.Parent = folder
	return model
end

local function endChase(plr: Player)
	local chase = chases[plr]
	if chase then
		chase.car:Destroy()
		chases[plr] = nil
		banditRest[plr] = os.clock() + 20
		rest[plr] = os.clock() + 4
		goClear(plr)
		plr:SetAttribute("OnJob", false)
	end
end

-- Build 80: the Cake Bandit is always out there (owner: police had nobody to chase). His car
-- drives the block round the Hospital and Cyber Lab, slow and cheeky, shown on the minimap.
-- Drive up to him in any car (or the police car across from the station) and the chase starts.
local roam = { car = banditCar(), leg = 1, along = 0 }
roam.car.Name = "CakeBanditRoaming"
do
	local tag = roam.car.PrimaryPart and roam.car.PrimaryPart:FindFirstChildWhichIsA("BillboardGui")
	local label = tag and tag:FindFirstChildWhichIsA("TextLabel")
	if label then
		label.Text = "CAKE BANDIT: catch me if you can!"
	end
end
local ROAM_SPEED = 16

local function roamStep(dt: number)
	if next(chases) ~= nil then
		roam.car.Parent = nil -- the one being chased is the real bandit
		return
	end
	roam.car.Parent = folder
	roam.along += ROAM_SPEED * dt
	local a, b = LOOP[roam.leg], LOOP[roam.leg % #LOOP + 1]
	local length = (b - a).Magnitude
	if roam.along >= length then
		roam.along -= length
		roam.leg = roam.leg % #LOOP + 1
		a, b = LOOP[roam.leg], LOOP[roam.leg % #LOOP + 1]
	end
	local at = a + (b - a).Unit * roam.along
	roam.car:PivotTo(CFrame.lookAt(at, at + (b - a)))
end

local function roamAt(): Vector3?
	if roam.car.Parent == nil then
		return nil
	end
	return roam.car:GetPivot().Position
end

local function startChase(plr: Player)
	served += 1
	local now = os.clock()
	local leg, along = 1, 30
	if roam.car.Parent ~= nil then
		leg, along = roam.leg, roam.along + 12 -- he speeds off from where he was
	end
	local a, b = LOOP[leg], LOOP[leg % #LOOP + 1]
	local start = a + (b - a).Unit * math.min(along, (b - a).Magnitude)
	local first = nearestNode(start)
	chases[plr] = { car = banditCar(), leg = leg, along = 0, bumps = 0, deadline = now + 90, nextBump = now + 2, speed = 24, from = first, to = first, came = nil }
	chases[plr].car:PivotTo(CFrame.new(Vector3.new(NODES[first].x, GROUND, NODES[first].z)))
	plr:SetAttribute("OnJob", true)
	plr:SetAttribute("Coach", "POLICE CHASE! The Cake Bandit stole a cake. Bump his purple car 3 times to catch him. 90 seconds.")
end

local function stepChase(plr: Player, chase: Chase, pos: Vector3, seated: boolean, now: number, dt: number)
	-- Drive the getaway: along the street from node `from` to node `to`, then pick the next street
	local here = chase.car:GetPivot().Position
	chase.speed = BotBrain.getawaySpeed(flat(pos, here), chase.bumps)
	local a = Vector3.new(NODES[chase.from].x, GROUND, NODES[chase.from].z)
	local b = Vector3.new(NODES[chase.to].x, GROUND, NODES[chase.to].z)
	local length = (b - a).Magnitude
	chase.along += chase.speed * dt
	if chase.along >= length then
		chase.along = 0
		chase.came = chase.from
		chase.from = chase.to
		chase.to = BotBrain.fleeNext(NODES, ADJ, chase.from, chase.came, pos.X, pos.Z, math.random(), onIsland)
		a = Vector3.new(NODES[chase.from].x, GROUND, NODES[chase.from].z)
		b = Vector3.new(NODES[chase.to].x, GROUND, NODES[chase.to].z)
		length = (b - a).Magnitude
	end
	local dir = if length > 0.01 then (b - a).Unit else Vector3.new(0, 0, -1)
	-- drive in the right-hand lane
	local at = a + dir * math.min(chase.along, length) + Vector3.new(-dir.Z, 0, dir.X) * 3
	chase.car:PivotTo(CFrame.lookAt(at, at + dir))
	goTo(plr, at, "🚓 Bump the Cake Bandit's purple car! " .. chase.bumps .. " of 3", BLUE)
	local range = if plr:GetAttribute("Disguise") == "police" then 15 else 10
	if now >= chase.nextBump and seated and flat(pos, at) < range then
		chase.bumps += 1
		chase.nextBump = now + 2.5
		if chase.bumps >= 3 then
			local won = if plr:GetAttribute("Disguise") == "lawyer" then 10 else 8 -- the lawyer wins the case too
			tickets(plr).Value += won
			plr:SetAttribute("Coach", "CAUGHT! The cake is safe. +" .. won .. " tickets. " .. fact("police", chase.from))
			plr:SetAttribute("FlashText", "🚓 CAUGHT! +" .. won .. " tickets")
			endChase(plr)
			return
		end
		plr:SetAttribute("Coach", "Bump " .. chase.bumps .. " of 3! He is speeding up. " .. fact("police", chase.bumps))
	elseif now >= chase.deadline then
		plr:SetAttribute("Coach", "The Cake Bandit got away with " .. chase.bumps .. " bumps. Try again at the Police station.")
		plr:SetAttribute("FlashText", "🚓 The Cake Bandit got away! " .. chase.bumps .. " of 3 bumps.")
		endChase(plr)
	end
end

-- ---------- Genius Raceway: one timed lap of the ring road ----------
-- Checkpoints in order (clockwise from the arch on the east Ring Road). The last one is the arch.
local LAP = {
	Vector3.new(98, GROUND, -116), Vector3.new(-125, GROUND, -116), Vector3.new(-141, GROUND, -58), Vector3.new(-141, GROUND, 60),
	Vector3.new(-85, GROUND, 57), Vector3.new(0, GROUND, 54), Vector3.new(20, GROUND, 70), Vector3.new(98, GROUND, 70), RACE_START,
}
local LAP_LENGTH = 0
do
	local from = RACE_START
	for _, cp in LAP do
		LAP_LENGTH += (cp - from).Magnitude
		from = cp
	end
	LAP_LENGTH = math.floor(LAP_LENGTH)
end
type Race = { cp: number, marker: BasePart, label: TextLabel, began: number, deadline: number }
local races: { [Player]: Race } = {}

local function endRace(plr: Player)
	local race = races[plr]
	if race then
		race.marker:Destroy()
		races[plr] = nil
		rest[plr] = os.clock() + 4
		goClear(plr)
		plr:SetAttribute("OnJob", false)
	end
end

local function startRace(plr: Player)
	served += 1
	local now = os.clock()
	local marker, label = column(LAP[1], RACE_RED, "CHECKPOINT 1")
	races[plr] = { cp = 1, marker = marker, label = label, began = now, deadline = now + 180 }
	goTo(plr, LAP[1], "🏁 Checkpoint 1 of " .. #LAP .. ". GO!", RACE_RED)
	plr:SetAttribute("OnJob", true)
	plr:SetAttribute("Coach", "GENIUS RACEWAY! One lap of the ring road, " .. LAP_LENGTH .. " studs. Drive through each red column. GO!")
end

local function stepRace(plr: Player, race: Race, pos: Vector3, now: number)
	local took = now - race.began
	race.label.Text = (if race.cp == #LAP then "FINISH  " else "CHECKPOINT " .. race.cp .. "  ") .. math.floor(took) .. " s"
	if flat(pos, LAP[race.cp]) < 14 then
		if race.cp == #LAP then
			local secs = math.floor(took * 10) / 10
			local speed = math.floor(LAP_LENGTH / took * 10) / 10
			local won = if took <= 45 then 8 elseif took <= 60 then 6 elseif took <= 80 then 4 else 2
			local best = plr:GetAttribute("BestLap")
			local record = best == nil or secs < best
			if record then
				plr:SetAttribute("BestLap", secs)
			end
			tickets(plr).Value += won
			plr:SetAttribute("Coach", "LAP " .. secs .. " s" .. (if record then ", your best!" else ".") .. " Speed = distance / time: " .. LAP_LENGTH .. " / " .. secs .. " = " .. speed .. " studs a second. +" .. won .. " tickets.")
			endRace(plr)
			return
		end
		race.cp += 1
		race.marker:Destroy()
		race.marker, race.label = column(LAP[race.cp], RACE_RED, "CHECKPOINT")
		goTo(plr, LAP[race.cp], if race.cp == #LAP then "🏁 FINISH at the arch!" else "🏁 Checkpoint " .. race.cp .. " of " .. #LAP, RACE_RED)
	elseif now >= race.deadline then
		plr:SetAttribute("Coach", "Race over, 3 minutes are up. You reached checkpoint " .. (race.cp - 1) .. " of " .. #LAP .. ". Try again at the arch.")
		endRace(plr)
	end
end

Players.PlayerRemoving:Connect(function(plr)
	finish(plr)
	endChase(plr)
	endRace(plr)
	rest[plr] = nil
end)

local STARTS = { { PICKUP, "pizza" }, { TAXI_PICKUP, "taxi" }, { BANK_PICKUP, "bank" }, { BALLOON_PICKUP, "balloon" } }
local last = os.clock()
task.spawn(function()
	while true do
		task.wait(0.1)
		local now = os.clock()
		local dt = now - last
		last = now
		roamStep(dt)
		local bandit = roamAt()
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if root and root:IsA("BasePart") then
				local pos = root.Position
				local run, chase, race = runs[plr], chases[plr], races[plr]
				if run then
					stepRun(plr, run, pos, now)
				elseif race then
					stepRace(plr, race, pos, now)
				elseif chase then
					stepChase(plr, chase, pos, hum ~= nil and hum.SeatPart ~= nil, now, dt)
				elseif (rest[plr] or 0) < now then
					if bandit and flat(pos, bandit) < 24 and (banditRest[plr] or 0) < now then
						-- build 89: only the police car starts a chase here (any car started it by accident)
						local seat = hum and hum.SeatPart
						local inPolice = seat ~= nil and seat.Parent ~= nil and seat.Parent.Name == "PoliceCar"
						if inPolice then
							startChase(plr)
						else
							plr:SetAttribute("Coach", "That's the Cake Bandit! Chase him in the POLICE CAR across from the station, or pull up on the blue ring.")
							banditRest[plr] = now + 20
						end
					elseif flat(pos, RACE_PICKUP) < 4.5 then
						if hum and hum.SeatPart then
							startRace(plr)
						else
							plr:SetAttribute("Coach", "The raceway needs a car. Get one from the car park and pull up on the red ring.")
							rest[plr] = now + 6
						end
					elseif flat(pos, POLICE_PICKUP) < 4.5 then
						if hum and hum.SeatPart then
							startChase(plr)
						else
							plr:SetAttribute("Coach", "Police chase needs a car. The police car is parked right across the street!")
							rest[plr] = now + 6
						end
					else
						for _, s in STARTS do
							if flat(pos, s[1]) < 4.5 then
								start(plr, s[2], pos)
								break
							end
						end
					end
				end
			end
		end
	end
end)
