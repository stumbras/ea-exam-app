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

	local walls = block(folder, "Walls", Vector3.new(w, h, d), base + Vector3.new(0, h / 2, 0), o.wall, Enum.Material.Concrete, true)
	block(folder, "Roof", Vector3.new(w + 1.6, 0.8, d + 1.6), base + Vector3.new(0, h + 0.4, 0), o.roof, smooth, false)
	block(folder, "Step", Vector3.new(5, 0.5, 2), Vector3.new(base.X, base.Y + 0.25, front - 1), Color3.fromRGB(148, 163, 184), Enum.Material.Concrete, false)
	block(folder, "Door", Vector3.new(3, 5, 0.3), Vector3.new(base.X, base.Y + 2.5, front - 0.1), Color3.fromRGB(30, 41, 59), smooth, false)
	block(folder, "DoorGlass", Vector3.new(2.2, 2.2, 0.32), Vector3.new(base.X, base.Y + 3.4, front - 0.12), glass, Enum.Material.Neon, false)

	-- Windows: one row per floor, skipping the door on the ground floor
	local floors = o.floors or math.max(1, math.floor((h - 2) / 5))
	local cols = math.max(2, math.floor((w - 2) / 3.2))
	local gap = (w - 2) / cols
	for floor = 1, floors do
		local y = base.Y + 3.6 + (floor - 1) * 5
		if y < base.Y + h - 1.4 then
			for c = 1, cols do
				local x = base.X - (w - 2) / 2 + gap * (c - 0.5)
				if not (floor == 1 and math.abs(x - base.X) < 2.6) then
					block(folder, "Window", Vector3.new(1.8, 2, 0.3), Vector3.new(x, y, front - 0.1), glass, Enum.Material.Neon, false)
				end
			end
		end
	end

	-- Sign over the door
	local board = block(folder, "Sign", Vector3.new(math.min(w - 1, 13), 2.2, 0.5), Vector3.new(base.X, base.Y + math.min(h - 1.4, 7.2), front - 0.5), o.signColor or Color3.fromRGB(30, 27, 75), smooth, false)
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
