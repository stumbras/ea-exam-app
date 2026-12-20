-- BrainBattleZone.luau
-- The Brain Battle arena: a round glowing floor, four fighter podiums, corner pylons,
-- a power core in the middle and a big scoreboard. Stays inside the old 40 x 40 footprint.

local BrainBattleZone = {}

local CENTER = Vector3.new(-80, 0, 0)
local NAVY = Color3.fromRGB(30, 27, 75)
local GOLD = Color3.fromRGB(250, 204, 21)

BrainBattleZone.CENTER = CENTER
-- Where fighters stand (top of each podium), in seat order.
BrainBattleZone.SEATS = {
	CENTER + Vector3.new(-10, 3.5, -10),
	CENTER + Vector3.new(10, 3.5, 10),
	CENTER + Vector3.new(10, 3.5, -10),
	CENTER + Vector3.new(-10, 3.5, 10),
}
BrainBattleZone.SEAT_COLORS = {
	Color3.fromRGB(59, 130, 246),
	Color3.fromRGB(239, 68, 68),
	Color3.fromRGB(34, 197, 94),
	Color3.fromRGB(168, 85, 247),
}

local function part(props, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function disc(name, radius, height, y, color, material, parent)
	return part({
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, radius * 2, radius * 2),
		CFrame = CFrame.new(CENTER.X, y, CENTER.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = material,
	}, parent)
end

function BrainBattleZone.build(parent: Instance)
	local zone = Instance.new("Folder")
	zone.Name = "BrainBattle"
	zone.Parent = parent

	-- Floor: dark disc with a glowing rim and an inner ring
	disc("ArenaRim", 20, 0.6, 0.9, GOLD, Enum.Material.Neon, zone)
	disc("ArenaFloor", 19, 1, 1, NAVY, Enum.Material.SmoothPlastic, zone)
	disc("ArenaRing", 7, 0.2, 1.45, Color3.fromRGB(99, 102, 241), Enum.Material.Neon, zone)
	disc("ArenaRingFill", 6.4, 0.2, 1.5, Color3.fromRGB(17, 16, 50), Enum.Material.SmoothPlastic, zone)

	-- Power core: beams look like they come out of the brains in the room
	local core = part({
		Name = "Core",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(4, 4, 4),
		Position = CENTER + Vector3.new(0, 9, 0),
		Color = Color3.fromRGB(125, 211, 252),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.15,
	}, zone)
	local glow = Instance.new("PointLight")
	glow.Color = core.Color
	glow.Range = 30
	glow.Brightness = 2
	glow.Parent = core

	-- Podiums, one per fighter
	for i, seat in BrainBattleZone.SEATS do
		part({
			Name = "Podium" .. i,
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(2, 7, 7),
			CFrame = CFrame.new(seat.X, 2.5, seat.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = BrainBattleZone.SEAT_COLORS[i],
			Material = Enum.Material.Neon,
		}, zone)
	end

	-- Pylons with lights behind each podium (the east and west sides stay open for the path)
	for i, off in { Vector3.new(-12.4, 0, -12.4), Vector3.new(12.4, 0, 12.4), Vector3.new(12.4, 0, -12.4), Vector3.new(-12.4, 0, 12.4) } do
		part({
			Name = "Pylon" .. i,
			Size = Vector3.new(1.5, 12, 1.5),
			Position = CENTER + off + Vector3.new(0, 7.5, 0),
			Color = Color3.fromRGB(51, 65, 85),
			Material = Enum.Material.Metal,
		}, zone)
		local lamp = part({
			Name = "PylonLamp" .. i,
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(3, 3, 3),
			Position = CENTER + off + Vector3.new(0, 14.5, 0),
			Color = GOLD,
			Material = Enum.Material.Neon,
			CanCollide = false,
		}, zone)
		local light = Instance.new("PointLight")
		light.Color = GOLD
		light.Range = 24
		light.Parent = lamp
	end

	-- Join pad at the east edge, where the path from the plaza arrives
	part({
		Name = "JoinPad",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.6, 9, 9),
		CFrame = CFrame.new(CENTER.X + 13, 1.6, CENTER.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = GOLD,
		Material = Enum.Material.Neon,
	}, zone)

	-- Scoreboard on the west side, facing the plaza
	local board = part({
		Name = "Scoreboard",
		Size = Vector3.new(1, 12, 22),
		Position = CENTER + Vector3.new(-18.5, 13, 0),
		Color = Color3.fromRGB(15, 23, 42),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	}, zone)
	for _, z in { -9, 9 } do
		part({
			Name = "ScoreboardLeg",
			Size = Vector3.new(1, 7, 1),
			Position = CENTER + Vector3.new(-18.5, 4, z),
			Color = Color3.fromRGB(51, 65, 85),
			Material = Enum.Material.Metal,
		}, zone)
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Screen"
	gui.Face = Enum.NormalId.Right
	gui.CanvasSize = Vector2.new(880, 480)
	gui.Parent = board
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 0.22, 0)
	title.BackgroundTransparency = 1
	title.Text = "BRAIN BATTLE"
	title.TextScaled = true
	title.Font = Enum.Font.FredokaOne
	title.TextColor3 = GOLD
	title.Parent = gui
	local lines = Instance.new("TextLabel")
	lines.Name = "Lines"
	lines.Size = UDim2.new(1, -40, 0.74, 0)
	lines.Position = UDim2.new(0, 20, 0.24, 0)
	lines.BackgroundTransparency = 1
	lines.Text = "Stand on the gold pad to fight.\nRight answers fire brain beams!"
	lines.TextScaled = true
	lines.Font = Enum.Font.GothamBold
	lines.TextColor3 = Color3.new(1, 1, 1)
	lines.Parent = gui

	return zone
end

return BrainBattleZone
