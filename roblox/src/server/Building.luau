-- Building.luau (build 49)
-- Makes a simple low-poly building: walls, overhanging roof, door, rows of lit windows and a
-- sign over the door. The front faces -Z. Returns the folder and the wall block so a caller can
-- add its own details (a red cross, an antenna, columns...).

local Building = {}

export type Options = {
	name: string,
	at: Vector3, -- centre of the footprint, at ground level
	size: Vector3, -- width (x), height (y), depth (z)
	wall: Color3,
	roof: Color3,
	sign: string,
	signColor: Color3?,
	glass: Color3?,
	floors: number?,
	enter: boolean?, -- build 59: hollow, with an open doorway, a floor, a ceiling and a light inside
}

local function block(parent, name, size, pos, color, material, solid)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = material
	p.CanCollide = solid
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

Building.block = block

function Building.make(parent: Instance, o: Options)
	local folder = Instance.new("Folder")
	folder.Name = o.name
	folder.Parent = parent
	local w, h, d = o.size.X, o.size.Y, o.size.Z
	local base = o.at
	local front = base.Z - d / 2
	local glass = o.glass or Color3.fromRGB(125, 211, 252)
	local smooth = Enum.Material.SmoothPlastic

	local walls
	if o.enter then
		-- A real room: four thin walls with a doorway you walk through, a floor level with the
		-- street, a ceiling and a lamp. Callers put furniture and the game pad inside.
		local t = 0.6
		local doorW, doorH = 10, 8 -- build 61: 7 still needed lining up (walked into the wall beside it in Studio)
		local floorTop = 0.85 -- above base: level with the streets
		local concrete = Enum.Material.Concrete
		walls = block(folder, "WallBack", Vector3.new(w, h, t), base + Vector3.new(0, h / 2, d / 2 - t / 2), o.wall, concrete, true)
		block(folder, "WallLeft", Vector3.new(t, h, d), base + Vector3.new(-w / 2 + t / 2, h / 2, 0), o.wall, concrete, true)
		block(folder, "WallRight", Vector3.new(t, h, d), base + Vector3.new(w / 2 - t / 2, h / 2, 0), o.wall, concrete, true)
		local side = (w - doorW) / 2
		block(folder, "WallFrontL", Vector3.new(side, h, t), Vector3.new(base.X - doorW / 2 - side / 2, base.Y + h / 2, front + t / 2), o.wall, concrete, true)
		block(folder, "WallFrontR", Vector3.new(side, h, t), Vector3.new(base.X + doorW / 2 + side / 2, base.Y + h / 2, front + t / 2), o.wall, concrete, true)
		local lintel = h - floorTop - doorH
		block(folder, "WallOverDoor", Vector3.new(doorW, lintel, t), Vector3.new(base.X, base.Y + h - lintel / 2, front + t / 2), o.wall, concrete, true)
		block(folder, "Floor", Vector3.new(w, 0.4, d), base + Vector3.new(0, floorTop - 0.2, 0), Color3.fromRGB(100, 116, 139), smooth, true)
		block(folder, "Ceiling", Vector3.new(w, 0.5, d), base + Vector3.new(0, h - 0.25, 0), Color3.fromRGB(71, 85, 105), concrete, true)
		local liner = Color3.fromRGB(148, 163, 184)
		block(folder, "LinerBack", Vector3.new(w - 2 * t, h - 1.4, 0.1), base + Vector3.new(0, h / 2 + 0.2, d / 2 - t - 0.05), liner, smooth, false)
		block(folder, "LinerLeft", Vector3.new(0.1, h - 1.4, d - 2 * t), base + Vector3.new(-w / 2 + t + 0.05, h / 2 + 0.2, 0), liner, smooth, false)
		block(folder, "LinerRight", Vector3.new(0.1, h - 1.4, d - 2 * t), base + Vector3.new(w / 2 - t - 0.05, h / 2 + 0.2, 0), liner, smooth, false)
		block(folder, "DoorFrameL", Vector3.new(0.4, doorH, 0.8), Vector3.new(base.X - doorW / 2, base.Y + floorTop + doorH / 2, front), glass, Enum.Material.Neon, false)
		block(folder, "DoorFrameR", Vector3.new(0.4, doorH, 0.8), Vector3.new(base.X + doorW / 2, base.Y + floorTop + doorH / 2, front), glass, Enum.Material.Neon, false)
		block(folder, "DoorFrameTop", Vector3.new(doorW + 0.4, 0.4, 0.8), Vector3.new(base.X, base.Y + floorTop + doorH, front), glass, Enum.Material.Neon, false)
		local lamp = block(folder, "CeilingLamp", Vector3.new(3, 0.3, 3), base + Vector3.new(0, math.min(h - 0.7, 11), 0), Color3.fromRGB(254, 249, 195), smooth, false)
		local glow = Instance.new("PointLight")
		glow.Range = 34
		glow.Brightness = 0.35 -- build 61: 1.4 on white walls washed the whole room out to white
		glow.Parent = lamp
	else
		walls = block(folder, "Walls", Vector3.new(w, h, d), base + Vector3.new(0, h / 2, 0), o.wall, Enum.Material.Concrete, true)
		block(folder, "Door", Vector3.new(3, 5, 0.3), Vector3.new(base.X, base.Y + 2.5, front - 0.1), Color3.fromRGB(30, 41, 59), smooth, false)
		block(folder, "DoorGlass", Vector3.new(2.2, 2.2, 0.32), Vector3.new(base.X, base.Y + 3.4, front - 0.12), glass, Enum.Material.Neon, false)
	end
	block(folder, "Roof", Vector3.new(w + 1.6, 0.8, d + 1.6), base + Vector3.new(0, h + 0.4, 0), o.roof, smooth, false)
	block(folder, "Step", Vector3.new(if o.enter then 11 else 5, 0.5, 2), Vector3.new(base.X, base.Y + 0.25, front - 1), Color3.fromRGB(148, 163, 184), Enum.Material.Concrete, false)

	-- Windows: one row per floor, skipping the door on the ground floor
	local floors = o.floors or math.max(1, math.floor((h - 2) / 5))
	local cols = math.max(2, math.floor((w - 2) / 3.2))
	local gap = (w - 2) / cols
	for floor = 1, floors do
		local y = base.Y + 3.6 + (floor - 1) * 5
		if y < base.Y + h - 1.4 then
			for c = 1, cols do
				local x = base.X - (w - 2) / 2 + gap * (c - 0.5)
				if not (floor == 1 and math.abs(x - base.X) < (if o.enter then 6.2 else 2.6)) and not (o.enter and floor == 2 and math.abs(x - base.X) < 7) then
					block(folder, "Window", Vector3.new(1.8, 2, 0.3), Vector3.new(x, y, front - 0.1), glass, Enum.Material.Neon, false)
				end
			end
		end
	end

	-- Sign over the door
	local board = block(folder, "Sign", Vector3.new(math.min(w - 1, 13), 2.2, 0.5), Vector3.new(base.X, base.Y + (if o.enter then math.min(h - 1.3, 9.8) else math.min(h - 1.4, 7.2)), front - 0.5), o.signColor or Color3.fromRGB(30, 27, 75), smooth, false)
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.CanvasSize = Vector2.new(600, 100)
	face.Parent = board
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Text = o.sign
	text.Parent = face

	return folder, walls
end

return Building
