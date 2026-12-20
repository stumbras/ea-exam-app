-- GeniusTown.server.luau (build 49; rooms in 59; big rooms on their own streets in build 60)
-- Real places you drive to and walk into. Each is one big room (26 wide) with the career game
-- pad on the floor and furniture that makes it read as the real place:
--   Hospital and Cyber Lab on Ocean Drive (west), Business Tower on Ocean Drive (east),
--   Science Lab on South Street, Courthouse at the east end of Ocean Drive (build 73).
--   Fronts face the street (-Z).

local Building = require(script.Parent.Building)

local town = Instance.new("Folder")
town.Name = "GeniusTown"
town.Parent = workspace

local WHITE = Color3.fromRGB(248, 250, 252)
local RED = Color3.fromRGB(220, 38, 38)
local STEEL = Color3.fromRGB(148, 163, 184)
local smooth = Enum.Material.SmoothPlastic
local GROUND = 1.2
local FLOOR = GROUND + 0.85 -- floor level inside
local W, D = 26, 22

-- Furniture helper: x and z are offsets from the room centre, y is height above the floor.
local function room(folder, at)
	return function(name, size, x, y, z, color, material, shape)
		local p = Building.block(folder, name, size, Vector3.new(at.X + x, FLOOR + y, at.Z + z), color, material or smooth, true)
		if shape then
			p.Shape = shape
		end
		return p
	end
end

-- Hospital: white with a red cross and a helipad H on the roof; two beds, monitors, a cabinet
do
	local at = Vector3.new(-100, GROUND, -92)
	local h = 14
	local folder = Building.make(town, {
		name = "Hospital", at = at, size = Vector3.new(W, h, D),
		wall = WHITE, roof = STEEL, sign = "HOSPITAL", signColor = RED, enter = true,
	})
	local front = at.Z - D / 2
	Building.block(folder, "CrossV", Vector3.new(1, 3.4, 0.3), Vector3.new(at.X + 9, at.Y + 9.6, front - 0.2), RED, Enum.Material.Neon, false)
	Building.block(folder, "CrossH", Vector3.new(3.4, 1, 0.3), Vector3.new(at.X + 9, at.Y + 9.6, front - 0.22), RED, Enum.Material.Neon, false)
	Building.block(folder, "HelipadL", Vector3.new(1, 0.1, 7), Vector3.new(at.X - 2.4, at.Y + h + 0.85, at.Z), RED, smooth, false)
	Building.block(folder, "HelipadR", Vector3.new(1, 0.1, 7), Vector3.new(at.X + 2.4, at.Y + h + 0.85, at.Z), RED, smooth, false)
	Building.block(folder, "HelipadM", Vector3.new(4.8, 0.1, 1), Vector3.new(at.X, at.Y + h + 0.85, at.Z), RED, smooth, false)
	local put = room(folder, at)
	for _, x in { -9, -3 } do
		put("BedFrame", Vector3.new(3.4, 0.6, 6), x, 0.3, 7, STEEL, Enum.Material.Metal)
		put("Bed", Vector3.new(3.2, 1, 5.8), x, 1.1, 7, WHITE)
		put("Pillow", Vector3.new(2.4, 0.5, 1.5), x, 1.85, 9, Color3.fromRGB(191, 219, 254))
		put("MonitorStand", Vector3.new(0.4, 4.4, 0.4), x + 2.6, 2.2, 9.4, STEEL, Enum.Material.Metal)
		put("HeartMonitor", Vector3.new(2, 1.4, 0.3), x + 2.6, 4.8, 9.4, Color3.fromRGB(74, 222, 128), Enum.Material.Neon)
	end
	put("Cabinet", Vector3.new(5, 6, 1.4), 8, 3, 9.6, WHITE)
	put("CabinetCross", Vector3.new(1.6, 1.6, 0.2), 8, 4, 8.8, RED, Enum.Material.Neon)
	put("FrontDesk", Vector3.new(6, 3, 1.6), 8.5, 1.5, -6, Color3.fromRGB(191, 219, 254))
end

-- Cyber lab: dark, green lights, a dish on the roof; a wall of screens and two server racks
do
	local at = Vector3.new(-68, GROUND, -92)
	local h = 13
	local green = Color3.fromRGB(74, 222, 128)
	local folder = Building.make(town, {
		name = "CyberLab", at = at, size = Vector3.new(W, h, D),
		wall = Color3.fromRGB(15, 23, 42), roof = Color3.fromRGB(30, 41, 59), sign = "CYBER LAB",
		signColor = Color3.fromRGB(22, 101, 52), glass = green, enter = true,
	})
	Building.block(folder, "Mast", Vector3.new(0.4, 6, 0.4), Vector3.new(at.X + 8, at.Y + h + 3.4, at.Z + 4), Color3.fromRGB(100, 116, 139), Enum.Material.Metal, false)
	local dish = Building.block(folder, "Dish", Vector3.new(4, 4, 4), Vector3.new(at.X - 6, at.Y + h + 2, at.Z + 4), WHITE, smooth, false)
	dish.Shape = Enum.PartType.Ball
	local tip = Building.block(folder, "MastLight", Vector3.new(0.8, 0.8, 0.8), Vector3.new(at.X + 8, at.Y + h + 6.8, at.Z + 4), green, Enum.Material.Neon, false)
	tip.Shape = Enum.PartType.Ball
	local put = room(folder, at)
	put("Desk", Vector3.new(14, 0.4, 2.4), 0, 2.6, 8.6, Color3.fromRGB(51, 65, 85))
	put("DeskLegL", Vector3.new(0.4, 2.4, 2), -6.6, 1.2, 8.6, STEEL, Enum.Material.Metal)
	put("DeskLegR", Vector3.new(0.4, 2.4, 2), 6.6, 1.2, 8.6, STEEL, Enum.Material.Metal)
	for i = -2, 2 do
		put("Screen", Vector3.new(2.4, 1.8, 0.2), i * 2.8, 4.1, 9.4, if i % 2 == 0 then Color3.fromRGB(56, 189, 248) else green, Enum.Material.Neon)
	end
	put("BigScreen", Vector3.new(12, 3, 0.2), 0, 8, 10.2, green, Enum.Material.Neon)
	for _, x in { -10.5, 10.5 } do
		put("ServerRack", Vector3.new(2, 8, 4), x, 4, 2, Color3.fromRGB(2, 6, 23))
		for i = 1, 6 do
			put("RackLight", Vector3.new(0.2, 0.3, 2.4), x - (if x > 0 then 1.05 else -1.05), i * 1.15, 2, green, Enum.Material.Neon)
		end
	end
end

-- Science lab: light grey, teal glass, two chimneys; a long bench with flasks and an element wall
do
	local at = Vector3.new(-82, GROUND, -38)
	local d = 18
	local h = 12
	local teal = Color3.fromRGB(45, 212, 191)
	local folder = Building.make(town, {
		name = "ScienceLab", at = at, size = Vector3.new(W, h, d),
		wall = Color3.fromRGB(226, 232, 240), roof = Color3.fromRGB(13, 148, 136), sign = "SCIENCE LAB",
		signColor = Color3.fromRGB(15, 118, 110), glass = teal, enter = true,
	})
	for _, x in { -8, 8 } do
		Building.block(folder, "Chimney", Vector3.new(1.8, 4, 1.8), Vector3.new(at.X + x, at.Y + h + 2.8, at.Z + 4), STEEL, Enum.Material.Metal, false)
		local puff = Building.block(folder, "Bubble", Vector3.new(2.4, 2.4, 2.4), Vector3.new(at.X + x, at.Y + h + 6.4, at.Z + 4), teal, Enum.Material.Neon, false)
		puff.Shape = Enum.PartType.Ball
		puff.Transparency = 0.4
	end
	local put = room(folder, at)
	put("Bench", Vector3.new(14, 0.5, 2.4), 0, 2.6, 6.6, WHITE)
	put("BenchBase", Vector3.new(13.4, 2.3, 2), 0, 1.15, 6.6, Color3.fromRGB(100, 116, 139))
	local colors = { teal, Color3.fromRGB(244, 114, 182), Color3.fromRGB(250, 204, 21), Color3.fromRGB(167, 139, 250) }
	for i = 1, 7 do
		local flask = put("Flask", Vector3.new(1.2, 1.2, 1.2), -7.2 + i * 1.8, 3.45, 6.6, colors[i % 4 + 1], Enum.Material.Neon, Enum.PartType.Ball)
		flask.Transparency = 0.25
	end
	for row = 0, 2 do
		for col = 0, 8 do
			put("ElementTile", Vector3.new(1.3, 1.3, 0.2), -6.4 + col * 1.6, 5.4 + row * 1.6, 8.2, colors[(row + col) % 4 + 1], smooth)
		end
	end
	put("Telescope", Vector3.new(1, 1, 4), -10, 3.2, -4, Color3.fromRGB(51, 65, 85), Enum.Material.Metal)
	put("TelescopeStand", Vector3.new(0.5, 3, 0.5), -10, 1.5, -4, STEEL, Enum.Material.Metal)
end

-- Business tower: tall blue glass; boss desk, chair, meeting table and a sales chart going up
do
	local at = Vector3.new(70, GROUND, -92)
	local folder = Building.make(town, {
		name = "BusinessTower", at = at, size = Vector3.new(W, 26, D),
		wall = Color3.fromRGB(51, 65, 85), roof = Color3.fromRGB(30, 41, 59), sign = "BUSINESS TOWER",
		signColor = Color3.fromRGB(29, 78, 216), glass = Color3.fromRGB(147, 197, 253), floors = 4, enter = true,
	})
	local put = room(folder, at)
	local wood = Color3.fromRGB(120, 53, 15)
	put("Desk", Vector3.new(8, 0.5, 2.8), 0, 2.6, 6.6, wood, Enum.Material.Wood)
	put("DeskBase", Vector3.new(7.4, 2.3, 2.4), 0, 1.15, 6.6, Color3.fromRGB(69, 26, 3), Enum.Material.Wood)
	put("Chair", Vector3.new(2.4, 4, 0.6), 0, 2, 9, Color3.fromRGB(30, 41, 59))
	put("ChartBoard", Vector3.new(0.2, 6, 10), 12, 5, 2, WHITE)
	for i = 1, 6 do
		put("ChartBar", Vector3.new(0.3, i * 0.8, 1), 11.8, 2.4 + i * 0.4, -3 + i * 1.5, Color3.fromRGB(34, 197, 94), Enum.Material.Neon)
	end
	put("MeetingTable", Vector3.new(4, 0.5, 8), -8.5, 2.4, 2, wood, Enum.Material.Wood)
	put("MeetingTableBase", Vector3.new(1.2, 2.2, 5), -8.5, 1.1, 2, Color3.fromRGB(69, 26, 3), Enum.Material.Wood)
end

-- Courthouse (build 73): stone, columns, the scales of justice; on the east end of Ocean Drive.
-- Inside: the judge's bench with a gavel, a witness stand, two tables and the jury box. The
-- lawyer career game (look at the evidence, make a verdict) starts from the pad on the floor.
do
	local at = Vector3.new(122, GROUND, -92)
	local h = 14
	local stone = Color3.fromRGB(226, 232, 240)
	local wood = Color3.fromRGB(120, 53, 15)
	local dark = Color3.fromRGB(69, 26, 3)
	local gold = Color3.fromRGB(250, 204, 21)
	local folder = Building.make(town, {
		name = "Courthouse", at = at, size = Vector3.new(W, h, D),
		wall = stone, roof = STEEL, sign = "COURTHOUSE", signColor = Color3.fromRGB(30, 41, 59),
		glass = Color3.fromRGB(253, 224, 71), enter = true,
	})
	local front = at.Z - D / 2
	for _, x in { -11, -7, 7, 11 } do
		local column = Building.block(folder, "Column", Vector3.new(11, 1.6, 1.6), Vector3.new(at.X + x, at.Y + 5.5, front - 1.4), stone, Enum.Material.Marble, false)
		column.Shape = Enum.PartType.Cylinder
		column.CFrame = CFrame.new(column.Position) * CFrame.Angles(0, 0, math.rad(90))
	end
	Building.block(folder, "Porch", Vector3.new(W, 1, 3.4), Vector3.new(at.X, at.Y + 11.5, front - 1.4), stone, Enum.Material.Marble, false)
	-- scales of justice on the roof
	Building.block(folder, "ScalePost", Vector3.new(0.4, 4, 0.4), Vector3.new(at.X, at.Y + h + 2.8, at.Z), gold, Enum.Material.Metal, false)
	Building.block(folder, "ScaleBeam", Vector3.new(5, 0.3, 0.3), Vector3.new(at.X, at.Y + h + 4.6, at.Z), gold, Enum.Material.Metal, false)
	for _, x in { -2.4, 2.4 } do
		Building.block(folder, "ScalePan", Vector3.new(1.6, 0.3, 1.6), Vector3.new(at.X + x, at.Y + h + 3.4, at.Z), gold, Enum.Material.Metal, false)
	end
	local put = room(folder, at)
	put("JudgeBench", Vector3.new(10, 4, 2.4), 0, 2, 8.4, wood, Enum.Material.Wood)
	put("JudgeBenchTop", Vector3.new(10.6, 0.4, 3), 0, 4.2, 8.4, dark, Enum.Material.Wood)
	put("JudgeChair", Vector3.new(2.4, 6, 0.6), 0, 3, 10, Color3.fromRGB(30, 41, 59))
	put("GavelBlock", Vector3.new(1, 0.3, 1), 2.2, 4.55, 8, dark, Enum.Material.Wood)
	put("GavelHead", Vector3.new(1.2, 0.6, 0.6), 2.2, 5, 8, wood, Enum.Material.Wood)
	put("GavelHandle", Vector3.new(0.25, 0.25, 1.6), 2.2, 5, 8.9, wood, Enum.Material.Wood)
	put("WitnessStand", Vector3.new(3, 3, 3), -8, 1.5, 7.6, wood, Enum.Material.Wood)
	put("TableLeft", Vector3.new(6, 0.4, 2.4), -5, 2.4, 0, wood, Enum.Material.Wood)
	put("TableLeftBase", Vector3.new(5.4, 2.2, 1.6), -5, 1.1, 0, dark, Enum.Material.Wood)
	put("TableRight", Vector3.new(6, 0.4, 2.4), 5, 2.4, 0, wood, Enum.Material.Wood)
	put("TableRightBase", Vector3.new(5.4, 2.2, 1.6), 5, 1.1, 0, dark, Enum.Material.Wood)
	put("JuryBox", Vector3.new(2, 2.6, 10), 11.4, 1.3, 2, wood, Enum.Material.Wood)
	for i = 0, 3 do
		put("JurySeat", Vector3.new(1.4, 1.4, 1.4), 9.8, 1.6, -1.5 + i * 2.4, Color3.fromRGB(30, 41, 59))
	end
	put("FlagPole", Vector3.new(0.3, 8, 0.3), -11, 4, 9.6, STEEL, Enum.Material.Metal)
	put("Flag", Vector3.new(2.6, 1.6, 0.15), -9.6, 7, 9.6, Color3.fromRGB(37, 99, 235))

	-- The lawyer game pad (same button system as the other career pads)
	local pad = Building.block(folder, "Sim_lawyer", Vector3.new(7, 1, 7), Vector3.new(at.X, 1.75, at.Z - 5), Color3.fromRGB(80, 140, 220), Enum.Material.Neon, true)
	pad:SetAttribute("ScreenButton", "Courtroom: make the verdict")
	pad:SetAttribute("ScreenAction", "career:lawyer")
end
