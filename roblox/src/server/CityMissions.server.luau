-- CityMissions.server.luau (build 62)
-- Missions out in the open city, taken from the app's city driving game (Brick Bay). First one:
-- PIZZA RUSH. Drive (or run) through the pizza ring by the Pizza Palace stall on South Street,
-- then get the pizza to the glowing column before the timer runs out. Tickets for a delivery,
-- a bonus for a fast one, and a pizza maths fact every time. Kid-safe, no brand names.

local Players = game:GetService("Players")
local Building = require(script.Parent.Building)

local folder = Instance.new("Folder")
folder.Name = "CityMissions"
folder.Parent = workspace

local GROUND = 2
local smooth = Enum.Material.SmoothPlastic
local RED = Color3.fromRGB(220, 38, 38)
local CREAM = Color3.fromRGB(254, 243, 199)
local STALL = Vector3.new(-61, GROUND, -43)
local PICKUP = Vector3.new(-61, GROUND, -56) -- on South Street, in front of the stall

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

-- Pickup ring on the street
local ring = Building.block(folder, "PizzaPickup", Vector3.new(0.4, 9, 9), PICKUP + Vector3.new(0, 0.3, 0), Color3.fromRGB(251, 146, 60), Enum.Material.Neon, false)
ring.Shape = Enum.PartType.Cylinder
ring.CFrame = CFrame.new(ring.Position) * CFrame.Angles(0, 0, math.rad(90))
ring.Transparency = 0.35
banner(ring, "PIZZA RUSH: drive through to start", Color3.fromRGB(253, 186, 116))

-- Where a pizza can go: the street in front of each place
local DROPS = {
	{ name = "the HOSPITAL", at = Vector3.new(-100, GROUND, -109) },
	{ name = "the CYBER LAB", at = Vector3.new(-68, GROUND, -109) },
	{ name = "the BUSINESS TOWER", at = Vector3.new(70, GROUND, -109) },
	{ name = "the AIRPORT", at = Vector3.new(104, GROUND, 0) },
	{ name = "SPACE EXPLORER", at = Vector3.new(98, GROUND, 64) },
	{ name = "CITY STREET", at = Vector3.new(-85, GROUND, 92) },
	{ name = "the WORLD MAP on Ocean Drive", at = Vector3.new(0, GROUND, -116) },
	{ name = "VOLT ROAD", at = Vector3.new(-141, GROUND, 0) },
}

local FACTS = {
	"Pizza maths: 8 slices, you eat 2. That is 2/8, which is 1/4 of the pizza.",
	"Pizza maths: half of a 12-slice pizza is 6 slices. 6/12 = 1/2.",
	"Pizza maths: 3 pizzas with 8 slices each is 3 x 8 = 24 slices.",
	"Pizza maths: a pizza is a circle. All the way round is 360 degrees, so 4 equal slices are 90 degrees each.",
	"Pizza maths: 4 friends share 2 pizzas equally. Each gets 2/4 = 1/2 a pizza.",
	"Pizza maths: a 16 inch pizza is 4 times as big as an 8 inch one, not 2 times. Area grows with the square.",
	"Pizza maths: $12 pizza split by 3 friends is 12 / 3 = $4 each.",
	"Pizza maths: 10 slices, 3 left. 3/10 is 30 percent of the pizza.",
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

type Run = { drop: number, marker: BasePart, label: TextLabel, deadline: number, allowed: number }
local runs: { [Player]: Run } = {}
local rest: { [Player]: number } = {} -- no instant restart while still sitting in the ring
local served = 0

local function flat(a: Vector3, b: Vector3)
	return (Vector3.new(a.X, 0, a.Z) - Vector3.new(b.X, 0, b.Z)).Magnitude
end

local function finish(plr: Player)
	local run = runs[plr]
	if run then
		run.marker:Destroy()
		runs[plr] = nil
		rest[plr] = os.clock() + 4
	end
end

local function start(plr: Player, from: Vector3)
	served += 1
	local pick = (served * 3 + plr.UserId) % #DROPS + 1
	local drop = DROPS[pick]
	local allowed = math.floor(flat(from, drop.at) / 9 + 30) -- build 63: was /14 + 25, too tight on foot
	local marker = Building.block(folder, "PizzaDrop", Vector3.new(60, 10, 10), drop.at + Vector3.new(0, 30, 0), Color3.fromRGB(251, 146, 60), Enum.Material.Neon, false)
	marker.Shape = Enum.PartType.Cylinder
	marker.CFrame = CFrame.new(marker.Position) * CFrame.Angles(0, 0, math.rad(90))
	marker.Transparency = 0.6
	local label = banner(marker, "PIZZA HERE", Color3.fromRGB(253, 186, 116))
	runs[plr] = { drop = pick, marker = marker, label = label, deadline = os.clock() + allowed, allowed = allowed }
	plr:SetAttribute("Coach", "PIZZA RUSH! Get the pizza to " .. drop.name .. " in " .. allowed .. " seconds. Follow the orange column.")
end

Players.PlayerRemoving:Connect(function(plr)
	finish(plr)
	rest[plr] = nil
end)

task.spawn(function()
	while true do
		task.wait(0.25)
		local now = os.clock()
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local run = runs[plr]
				if not run then
					if flat(root.Position, PICKUP) < 7 and (rest[plr] or 0) < now then
						start(plr, root.Position)
					end
				else
					local left = math.ceil(run.deadline - now)
					run.label.Text = "PIZZA HERE  " .. math.max(0, left) .. " s"
					if flat(root.Position, DROPS[run.drop].at) < 11 then
						local fast = (run.deadline - now) > run.allowed * 0.4
						local won = if fast then 5 else 3
						tickets(plr).Value += won
						plr:SetAttribute("Coach", "Delivered" .. (if fast then ", and FAST" else "") .. "! +" .. won .. " tickets. " .. FACTS[(served + run.drop) % #FACTS + 1])
						finish(plr)
					elseif left <= 0 then
						plr:SetAttribute("Coach", "The pizza went cold. Drive back through the ring at Pizza Palace to try again.")
						finish(plr)
					end
				end
			end
		end
	end
end)
