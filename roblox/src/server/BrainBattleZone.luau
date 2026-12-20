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
	CENTER + Vector3.new(-10, 4.9, -10),
	CENTER + Vector3.new(10, 4.9, 10),
	CENTER + Vector3.new(10, 4.9, -10),
	CENTER + Vector3.new(-10, 4.9, 10),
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
	-- Build 30: everything sits 1.4 studs higher. The grass terrain covered the old floor.
	disc("ArenaRim", 20, 0.6, 2.3, GOLD, Enum.Material.Neon, zone)
	disc("ArenaFloor", 19, 1, 2.4, NAVY, Enum.Material.SmoothPlastic, zone)
	disc("ArenaRing", 7, 0.2, 2.9, Color3.fromRGB(99, 102, 241), Enum.Material.Neon, zone)
	disc("ArenaRingFill", 6.4, 0.2, 2.95, Color3.fromRGB(17, 16, 50), Enum.Material.SmoothPlastic, zone)

	-- Power core: beams look like they come out of the brains in the room
	local core = part({
		Name = "Core",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(4, 4, 4),
		Position = CENTER + Vector3.new(0, 11, 0),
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
			CFrame = CFrame.new(seat.X, seat.Y - 1, seat.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Color = BrainBattleZone.SEAT_COLORS[i],
			Material = Enum.Material.Neon,
		}, zone)
	end

	-- Pylons with lights on the north and south sides, clear of the paths and of the battle camera
	for i, off in { Vector3.new(-6.9, 0, -16.6), Vector3.new(6.9, 0, 16.6), Vector3.new(6.9, 0, -16.6), Vector3.new(-6.9, 0, 16.6) } do
		part({
			Name = "Pylon" .. i,
			Size = Vector3.new(1.5, 12, 1.5),
			Position = CENTER + off + Vector3.new(0, 8.9, 0),
			Color = Color3.fromRGB(51, 65, 85),
			Material = Enum.Material.Metal,
		}, zone)
		local lamp = part({
			Name = "PylonLamp" .. i,
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(1.8, 1.8, 1.8),
			Position = CENTER + off + Vector3.new(0, 15.6, 0),
			Color = GOLD,
			Material = Enum.Material.Neon,
			CanCollide = false,
		}, zone)
		local light = Instance.new("PointLight")
		light.Color = GOLD
		light.Range = 18
		light.Parent = lamp
	end

	-- Join pad at the east edge, where the path from the plaza arrives
	part({
		Name = "JoinPad",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.6, 9, 9),
		CFrame = CFrame.new(CENTER.X + 14, 3, CENTER.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = GOLD,
		Material = Enum.Material.Neon,
	}, zone)

	-- Scoreboard high on the north-east side, turned to face the centre: the first fighter's
	-- camera looks straight at it, above the rival's head.
	local boardAt = CENTER + Vector3.new(15, 16, 15)
	local board = part({
		Name = "Scoreboard",
		Size = Vector3.new(16, 9, 1),
		CFrame = CFrame.lookAt(boardAt, Vector3.new(CENTER.X, boardAt.Y, CENTER.Z)),
		Color = Color3.fromRGB(15, 23, 42),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	}, zone)
	for _, side in { -7, 7 } do
		part({
			Name = "ScoreboardLeg",
			Size = Vector3.new(1, 10, 1),
			CFrame = board.CFrame * CFrame.new(side, -9.5, 0),
			Color = Color3.fromRGB(51, 65, 85),
			Material = Enum.Material.Metal,
			CanCollide = false,
		}, zone)
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Screen"
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(800, 450)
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
