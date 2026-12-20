-- GeniusTown.server.luau (build 49)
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
		wall = WHITE, roof = Color3.fromRGB(148, 163, 184), sign = "HOSPITAL", signColor = RED,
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
		signColor = Color3.fromRGB(22, 101, 52), glass = green,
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
		signColor = Color3.fromRGB(15, 118, 110), glass = teal,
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
		signColor = Color3.fromRGB(29, 78, 216), glass = Color3.fromRGB(147, 197, 253), floors = 4,
	})
end
