-- GeniusTown.server.luau (build 49; build 59: you walk into the four buildings, game inside)
-- Real places for the career games: a hospital, a cyber lab, a science lab and a business
-- tower stand behind their pads in the Career zone. More places follow in later builds.

local Building = require(script.Parent.Building)

local town = Instance.new("Folder")
town.Name = "GeniusTown"
town.Parent = workspace

local WHITE = Color3.fromRGB(248, 250, 252)
local RED = Color3.fromRGB(220, 38, 38)
local smooth = Enum.Material.SmoothPlastic
local GROUND = 1.2
local Z = 127 -- building centres; the career pads are at z = 112

-- Hospital: white with a red cross and a helipad H on the roof
do
	local at = Vector3.new(-26, GROUND, Z)
	local folder = Building.make(town, {
		name = "Hospital", at = at, size = Vector3.new(13, 13, 13),
		wall = WHITE, roof = Color3.fromRGB(148, 163, 184), sign = "HOSPITAL", signColor = RED, enter = true,
	})
	local front = at.Z - 6.5
	Building.block(folder, "CrossV", Vector3.new(1, 3.4, 0.3), Vector3.new(at.X, at.Y + 10.6, front - 0.2), RED, Enum.Material.Neon, false)
	Building.block(folder, "CrossH", Vector3.new(3.4, 1, 0.3), Vector3.new(at.X, at.Y + 10.6, front - 0.22), RED, Enum.Material.Neon, false)
	Building.block(folder, "HelipadL", Vector3.new(0.8, 0.1, 5), Vector3.new(at.X - 1.6, at.Y + 13.85, at.Z), RED, smooth, false)
	Building.block(folder, "HelipadR", Vector3.new(0.8, 0.1, 5), Vector3.new(at.X + 1.6, at.Y + 13.85, at.Z), RED, smooth, false)
	Building.block(folder, "HelipadM", Vector3.new(3.2, 0.1, 0.8), Vector3.new(at.X, at.Y + 13.85, at.Z), RED, smooth, false)
end

-- Cyber lab: dark, green lights, a dish on the roof
do
	local at = Vector3.new(-12.5, GROUND, Z) -- the path to the Fight Arena runs between the two labs
	local green = Color3.fromRGB(74, 222, 128)
	local folder = Building.make(town, {
		name = "CyberLab", at = at, size = Vector3.new(12, 11, 13),
		wall = Color3.fromRGB(15, 23, 42), roof = Color3.fromRGB(30, 41, 59), sign = "CYBER LAB",
		signColor = Color3.fromRGB(22, 101, 52), glass = green, enter = true,
	})
	Building.block(folder, "Mast", Vector3.new(0.4, 6, 0.4), Vector3.new(at.X + 4, at.Y + 14.5, at.Z + 2), Color3.fromRGB(100, 116, 139), Enum.Material.Metal, false)
	local dish = Building.block(folder, "Dish", Vector3.new(3, 3, 3), Vector3.new(at.X - 3, at.Y + 12.8, at.Z + 2), WHITE, smooth, false)
	dish.Shape = Enum.PartType.Ball
	local tip = Building.block(folder, "MastLight", Vector3.new(0.8, 0.8, 0.8), Vector3.new(at.X + 4, at.Y + 17.8, at.Z + 2), green, Enum.Material.Neon, false)
	tip.Shape = Enum.PartType.Ball
end

-- Science lab: light grey, teal glass, two chimneys
do
	local at = Vector3.new(12.5, GROUND, Z)
	local teal = Color3.fromRGB(45, 212, 191)
	local folder = Building.make(town, {
		name = "ScienceLab", at = at, size = Vector3.new(12, 10, 13),
		wall = Color3.fromRGB(226, 232, 240), roof = Color3.fromRGB(13, 148, 136), sign = "SCIENCE LAB",
		signColor = Color3.fromRGB(15, 118, 110), glass = teal, enter = true,
	})
	for _, x in { -3.5, 3.5 } do
		Building.block(folder, "Chimney", Vector3.new(1.6, 4, 1.6), Vector3.new(at.X + x, at.Y + 12.8, at.Z + 3), Color3.fromRGB(148, 163, 184), Enum.Material.Metal, false)
		local puff = Building.block(folder, "Bubble", Vector3.new(2.2, 2.2, 2.2), Vector3.new(at.X + x, at.Y + 16.4, at.Z + 3), teal, Enum.Material.Neon, false)
		puff.Shape = Enum.PartType.Ball
		puff.Transparency = 0.4
	end
end

-- Business tower: tall blue glass
do
	local at = Vector3.new(26, GROUND, Z)
	Building.make(town, {
		name = "BusinessTower", at = at, size = Vector3.new(13, 24, 13),
		wall = Color3.fromRGB(51, 65, 85), roof = Color3.fromRGB(30, 41, 59), sign = "BUSINESS TOWER",
		signColor = Color3.fromRGB(29, 78, 216), glass = Color3.fromRGB(147, 197, 253), floors = 4, enter = true,
	})
end

-- Build 59: inside each building. The career game pad now sits on the floor inside (see
-- CareerSims.server.luau), with furniture along the back wall so the room reads as the real place.
do
	local F = GROUND + 0.85 -- floor level inside
	local function thing(parent, name, size, x, y, z, color, material, shape)
		local p = Building.block(parent, name, size, Vector3.new(x, F + y, z), color, material or smooth, true)
		if shape then
			p.Shape = shape
		end
		return p
	end
	local back = Z + 4.6
	local steel = Color3.fromRGB(148, 163, 184)

	-- Hospital: a bed, a heart monitor and a medicine cabinet
	local hx = -26
	thing(town.Hospital, "Bed", Vector3.new(3, 1, 5.5), hx - 3.6, 1, back - 1, WHITE)
	thing(town.Hospital, "BedFrame", Vector3.new(3.2, 0.6, 5.7), hx - 3.6, 0.3, back - 1, steel, Enum.Material.Metal)
	thing(town.Hospital, "Pillow", Vector3.new(2.2, 0.5, 1.4), hx - 3.6, 1.7, back + 0.9, Color3.fromRGB(191, 219, 254))
	thing(town.Hospital, "MonitorStand", Vector3.new(0.4, 4, 0.4), hx - 1.2, 2, back + 1, steel, Enum.Material.Metal)
	thing(town.Hospital, "HeartMonitor", Vector3.new(2, 1.4, 0.3), hx - 1.2, 4.4, back + 1, Color3.fromRGB(74, 222, 128), Enum.Material.Neon)
	thing(town.Hospital, "Cabinet", Vector3.new(3, 5, 1.2), hx + 4, 2.5, back + 0.9, WHITE)
	thing(town.Hospital, "CabinetCross", Vector3.new(1.4, 1.4, 0.2), hx + 4, 3.6, back + 0.2, RED, Enum.Material.Neon)

	-- Cyber lab: a desk with three glowing screens and a server rack
	local cx = -12.5
	local green = Color3.fromRGB(74, 222, 128)
	thing(town.CyberLab, "Desk", Vector3.new(8, 0.4, 2), cx, 2.6, back + 0.4, Color3.fromRGB(51, 65, 85))
	thing(town.CyberLab, "DeskLegL", Vector3.new(0.4, 2.4, 1.8), cx - 3.6, 1.2, back + 0.4, steel, Enum.Material.Metal)
	thing(town.CyberLab, "DeskLegR", Vector3.new(0.4, 2.4, 1.8), cx + 3.6, 1.2, back + 0.4, steel, Enum.Material.Metal)
	for i = -1, 1 do
		thing(town.CyberLab, "Screen", Vector3.new(2.2, 1.6, 0.2), cx + i * 2.5, 3.9, back + 0.9, if i == 0 then Color3.fromRGB(56, 189, 248) else green, Enum.Material.Neon)
	end
	thing(town.CyberLab, "ServerRack", Vector3.new(1.6, 7, 1.6), cx + 4.6, 3.5, Z - 1, Color3.fromRGB(2, 6, 23))
	for i = 1, 5 do
		thing(town.CyberLab, "RackLight", Vector3.new(0.2, 0.3, 1), cx + 3.75, i * 1.2, Z - 1, green, Enum.Material.Neon)
	end

	-- Science lab: a bench with flasks, and a periodic-table style wall of tiles
	local sx = 12.5
	local teal = Color3.fromRGB(45, 212, 191)
	thing(town.ScienceLab, "Bench", Vector3.new(8, 0.5, 2.2), sx, 2.6, back + 0.3, WHITE)
	thing(town.ScienceLab, "BenchBase", Vector3.new(7.4, 2.3, 1.8), sx, 1.15, back + 0.3, Color3.fromRGB(100, 116, 139))
	local flaskColors = { teal, Color3.fromRGB(244, 114, 182), Color3.fromRGB(250, 204, 21), Color3.fromRGB(167, 139, 250) }
	for i, color in flaskColors do
		local flask = thing(town.ScienceLab, "Flask", Vector3.new(1.1, 1.1, 1.1), sx - 3.75 + i * 1.5, 3.4, back + 0.3, color, Enum.Material.Neon, Enum.PartType.Ball)
		flask.Transparency = 0.25
	end
	for row = 0, 1 do
		for col = 0, 4 do
			thing(town.ScienceLab, "ElementTile", Vector3.new(1.2, 1.2, 0.2), sx - 3 + col * 1.5, 5.2 + row * 1.5, back + 1.4, flaskColors[(row + col) % 4 + 1], smooth)
		end
	end

	-- Business tower: a boss desk, a chair and a sales chart going up
	local bx = 26
	thing(town.BusinessTower, "Desk", Vector3.new(6, 0.5, 2.4), bx, 2.6, back - 0.4, Color3.fromRGB(120, 53, 15), Enum.Material.Wood)
	thing(town.BusinessTower, "DeskBase", Vector3.new(5.4, 2.3, 2), bx, 1.15, back - 0.4, Color3.fromRGB(69, 26, 3), Enum.Material.Wood)
	thing(town.BusinessTower, "Chair", Vector3.new(2, 3.6, 0.5), bx, 1.8, back + 1.2, Color3.fromRGB(30, 41, 59))
	thing(town.BusinessTower, "ChartBoard", Vector3.new(0.2, 4.4, 6), bx + 5.6, 5, Z, WHITE)
	for i = 1, 4 do
		thing(town.BusinessTower, "ChartBar", Vector3.new(0.3, i * 0.9, 0.9), bx + 5.4, 3 + i * 0.45, Z - 3 + i * 1.2, Color3.fromRGB(34, 197, 94), Enum.Material.Neon)
	end
end
