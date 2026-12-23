-- Polish.luau
-- Visual polish and learning feedback.
-- Particles, signs, glows, and clear feedback for correct/wrong.

local Polish = {}

function Polish.confetti(position, parent)
	for _ = 1, 12 do
		local p = Instance.new("Part")
		p.Size = Vector3.new(0.4, 0.4, 0.4)
		p.Position = position + Vector3.new(math.random(-2, 2), 3, math.random(-2, 2))
		p.Color = Color3.fromHSV(math.random(), 0.8, 1)
		p.Material = Enum.Material.Neon
		p.Anchored = false
		p.CanCollide = false
		p.Parent = parent or workspace
		p.AssemblyLinearVelocity = Vector3.new(math.random(-10, 10), math.random(15, 25), math.random(-10, 10))
		game:GetService("Debris"):AddItem(p, 2)
	end
end

function Polish.correctBurst(part)
	local att = Instance.new("Attachment")
	att.Parent = part
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(Color3.fromRGB(50, 255, 100))
	pe.Size = NumberSequence.new(0.5, 0)
	pe.Lifetime = NumberRange.new(0.5, 1)
	pe.Rate = 0
	pe.Speed = NumberRange.new(5, 10)
	pe.Parent = att
	pe:Emit(20)
	game:GetService("Debris"):AddItem(att, 2)
end

function Polish.wrongShake(part)
	local orig = part.CFrame
	for _ = 1, 6 do
		part.CFrame = orig * CFrame.new(math.random(-1, 1) * 0.3, 0, 0)
		task.wait(0.05)
	end
	part.CFrame = orig
end

function Polish.sign(text, position, parent, color)
	local p = Instance.new("Part")
	p.Name = "Sign"
	p.Size = Vector3.new(8, 4, 0.5)
	-- Build 23: signs hang above head height on a post and never block the way or the camera.
	p.Position = position + Vector3.new(0, 7, 0)
	p.Anchored = true
	p.CanCollide = false
	local post = Instance.new("Part")
	post.Name = "SignPost"
	post.Size = Vector3.new(0.6, position.Y + 5, 0.6)
	post.Position = Vector3.new(position.X, (position.Y + 5) / 2, position.Z)
	post.Anchored = true
	post.Color = Color3.fromRGB(90, 70, 50)
	post.Material = Enum.Material.Wood
	post.Parent = parent
	p.Color = color or Color3.fromRGB(30, 27, 75)
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = parent
	local sg = Instance.new("SurfaceGui")
	sg.Parent = p
	sg.Face = Enum.NormalId.Front
	local tl = Instance.new("TextLabel")
	tl.Parent = sg
	tl.Size = UDim2.fromScale(1, 1)
	tl.BackgroundTransparency = 1
	tl.Text = text
	tl.TextScaled = true
	tl.Font = Enum.Font.FredokaOne
	tl.TextColor3 = Color3.new(1, 1, 1)
	return p
end

function Polish.learningPath(parent)
	-- Glowing path on the plaza pointing to next zone
	local path = Instance.new("Part")
	path.Name = "LearningPath"
	path.Size = Vector3.new(4, 0.2, 30)
	path.Position = Vector3.new(0, 0.6, 15)
	path.Anchored = true
	path.Color = Color3.fromRGB(250, 204, 21)
	path.Material = Enum.Material.Neon
	path.Transparency = 0.3
	path.Parent = parent
	return path
end

-- Walkable stone path between two points on the ground (build 21).
function Polish.path(a: Vector3, b: Vector3, parent: Instance, width: number?)
	-- Build 53: paths are proper streets now: asphalt above the grass with a dashed centre line.
	-- Streets are paint only (no collisions), so cars and feet never trip on an edge.
	local from = Vector3.new(a.X, 2.0, a.Z)
	local to = Vector3.new(b.X, 2.0, b.Z)
	local length = (to - from).Magnitude
	if width and width <= 3 then
		-- Build 54: a narrow route is a footpath (paving, no lane paint), so it fits between pads.
		local walk = Instance.new("Part")
		walk.Name = "Footpath"
		walk.Anchored = true
		walk.CanCollide = false
		walk.Size = Vector3.new(width + 1, 0.3, length)
		walk.CFrame = CFrame.lookAt((from + to) / 2, to)
		walk.Color = Color3.fromRGB(203, 213, 225)
		walk.Material = Enum.Material.Pavement
		walk.TopSurface = Enum.SurfaceType.Smooth
		walk.Parent = parent
		return walk
	end
	local p = Instance.new("Part")
	p.Name = "Path"
	p.Anchored = true
	p.CanCollide = false
	p.Size = Vector3.new((width or 11) + 5, 0.3, length) -- build 60: every street is 16 wide unless a route says otherwise
	p.CFrame = CFrame.lookAt((from + to) / 2, to)
	p.Color = Color3.fromRGB(63, 63, 70)
	p.Material = Enum.Material.Asphalt
	p.TopSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	local dashes = math.max(1, math.floor(length / 6))
	for i = 1, dashes do
		local d = Instance.new("Part")
		d.Name = "LaneDash"
		d.Anchored = true
		d.CanCollide = false
		d.Size = Vector3.new(0.45, 0.06, 2.6)
		d.CFrame = p.CFrame * CFrame.new(0, 0.17, -length / 2 + (i - 0.5) * (length / dashes))
		d.Color = Color3.fromRGB(250, 250, 250)
		d.Material = Enum.Material.SmoothPlastic
		d.Parent = parent
	end
	for _, side in { -1, 1 } do
		local edge = Instance.new("Part")
		edge.Name = "RoadEdge"
		edge.Anchored = true
		edge.CanCollide = false
		edge.Size = Vector3.new(0.35, 0.06, length)
		edge.CFrame = p.CFrame * CFrame.new(side * (p.Size.X / 2 - 0.5), 0.17, 0)
		edge.Color = Color3.fromRGB(250, 204, 21)
		edge.Material = Enum.Material.SmoothPlastic
		edge.Parent = parent
	end
	return p
end

-- Simple low-poly tree made of Roblox primitives (build 22).
function Polish.tree(pos: Vector3, parent: Instance, scale: number?)
	local k = scale or 1
	local m = Instance.new("Model")
	m.Name = "Tree"
	local trunk = Instance.new("Part")
	trunk.Name = "Trunk"
	trunk.Anchored = true
	trunk.Size = Vector3.new(2 * k, 9 * k, 2 * k)
	trunk.Position = Vector3.new(pos.X, 4.5 * k, pos.Z)
	trunk.Color = Color3.fromRGB(120, 82, 50)
	trunk.Material = Enum.Material.Wood
	trunk.Parent = m
	local greens = { Color3.fromRGB(46, 139, 87), Color3.fromRGB(60, 160, 80), Color3.fromRGB(34, 120, 70) }
	for i = 1, 3 do
		local leaf = Instance.new("Part")
		leaf.Name = "Leaves"
		leaf.Shape = Enum.PartType.Ball
		leaf.Anchored = true
		leaf.CanCollide = false
		local d = (11 - i * 2) * k
		leaf.Size = Vector3.new(d, d, d)
		leaf.Position = Vector3.new(pos.X + (i - 2) * 1.5 * k, (8 + i * 2.6) * k, pos.Z + ((i % 2) * 2 - 1) * 1.2 * k)
		leaf.Color = greens[i]
		leaf.Material = Enum.Material.Grass
		leaf.Parent = m
	end
	m.Parent = parent
	return m
end

-- Sky, sun and air: makes the same parts look far better with no extra geometry (build 22).
function Polish.atmosphere()
	local lighting = game:GetService("Lighting")
	lighting.ClockTime = 15.2
	lighting.GeographicLatitude = 28
	lighting.Brightness = 2
	lighting.GlobalShadows = true
	lighting.ShadowSoftness = 0.15 -- build 125 (owner: "better colors more realistic"): crisper sun shadows
	lighting.EnvironmentDiffuseScale = 1
	lighting.EnvironmentSpecularScale = 0.4 -- build 110: less shine, avatars and pets looked glowing
	lighting.Ambient = Color3.fromRGB(70, 72, 82)
	lighting.OutdoorAmbient = Color3.fromRGB(118, 122, 134) -- a touch cooler sky light, so shade reads blue-grey like real daylight
	lighting.ColorShift_Top = Color3.fromRGB(255, 240, 220) -- warm sunlight
	local function fx(class: string, props: { [string]: any })
		local old = lighting:FindFirstChildOfClass(class)
		if old then
			old:Destroy()
		end
		local e = Instance.new(class)
		for k, val in props do
			(e :: any)[k] = val
		end
		e.Parent = lighting
	end
	-- build 110 (owner: "too bright, blurry, strange"): less haze and glare, softer bloom, no extra saturation
	-- build 125: clearer air (distant hills keep their colour), a little sun glare, gentle film-like grade:
	-- slightly lower saturation tames the toy-plastic colours, contrast and a warm tint add depth
	fx("Atmosphere", { Density = 0.22, Offset = 0.2, Color = Color3.fromRGB(199, 214, 232), Decay = Color3.fromRGB(120, 140, 170), Glare = 0.15, Haze = 0.6 })
	fx("BloomEffect", { Intensity = 0.1, Size = 20, Threshold = 2 })
	fx("SunRaysEffect", { Intensity = 0.02, Spread = 0.5 })
	fx("ColorCorrectionEffect", { Saturation = -0.1, Contrast = 0.1, Brightness = 0.01, TintColor = Color3.fromRGB(255, 250, 244) })
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function()
			(terrain :: any).WaterColor = Color3.fromRGB(28, 96, 118); -- build 125: deeper sea blue-green
			(terrain :: any).WaterTransparency = 0.5;
			(terrain :: any).WaterWaveSize = 0.12;
			(terrain :: any).WaterReflectance = 0.45
		end)
		-- build 110: natural ground colours (owner: "pick good colors ... more natural, realistic")
		local NATURAL = {
			{ Enum.Material.Grass, Color3.fromRGB(96, 132, 64) },
			{ Enum.Material.LeafyGrass, Color3.fromRGB(88, 124, 58) },
			{ Enum.Material.Sand, Color3.fromRGB(224, 204, 164) },
			{ Enum.Material.Mud, Color3.fromRGB(176, 152, 112) }, -- wet sand at the water's edge
			{ Enum.Material.Ground, Color3.fromRGB(124, 100, 74) },
			{ Enum.Material.Rock, Color3.fromRGB(122, 118, 112) },
			{ Enum.Material.Slate, Color3.fromRGB(104, 104, 102) },
			{ Enum.Material.Snow, Color3.fromRGB(238, 242, 246) },
			{ Enum.Material.Asphalt, Color3.fromRGB(70, 72, 76) },
			{ Enum.Material.Basalt, Color3.fromRGB(64, 62, 60) },
			{ Enum.Material.Sandstone, Color3.fromRGB(196, 150, 104) },
		}
		for _, mc in NATURAL do
			pcall(function()
				(terrain :: any):SetMaterialColor(mc[1], mc[2])
			end)
		end
	end
end

-- build 125 (owner: "better colors more realistic"): give the built town real-world surfaces.
-- Roads become asphalt, kerbs and paths concrete, trunks wood, and big plastic buildings get a
-- concrete texture with their candy colours toned down. Small parts (pads, signs, props, game
-- pieces) and Neon / Glass / ForceField parts are left alone so nothing a kid uses changes look.
local function hasAncestorNamed(part: Instance, words: { string }): boolean
	local node: Instance? = part
	for _ = 1, 4 do
		if not node or node == workspace then
			return false
		end
		local n = string.lower(node.Name)
		for _, w in words do
			if string.find(n, w, 1, true) then
				return true
			end
		end
		node = node.Parent
	end
	return false
end

local NAMED: { [string]: Enum.Material } = {
	RoadEdge = Enum.Material.Concrete, -- kerbs
	TrackEdge = Enum.Material.Metal,
	PierRail = Enum.Material.WoodPlanks,
	PierRailLow = Enum.Material.WoodPlanks,
	PlatformRoof = Enum.Material.Metal,
	CarRoof = Enum.Material.Metal,
	CarSideL = Enum.Material.Metal,
	CarSideR = Enum.Material.Metal,
	BeachHouse = Enum.Material.WoodPlanks,
	BeachRoof = Enum.Material.WoodPlanks,
	DigRope = Enum.Material.Fabric,
	BackWall = Enum.Material.Concrete,
}

function Polish.realism()
	local PLASTIC = { [Enum.Material.SmoothPlastic] = true, [Enum.Material.Plastic] = true }
	local changed = 0
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") and PLASTIC[d.Material] and not d:IsA("Terrain") then
			local model = d:FindFirstAncestorOfClass("Model")
			if model and model:FindFirstChildOfClass("Humanoid") then
				continue -- avatars, townsfolk, robots
			end
			-- build 125: named parts the Mac play test found still in plain plastic
			local byName = NAMED[d.Name]
			if byName then
				d.Material = byName
				changed += 1
				continue
			end
			local sz = d.Size
			local h, s, v = d.Color:ToHSV()
			local flat = sz.Y < 2 and sz.X > 6 and sz.Z > 6
			if flat and v < 0.4 and s < 0.25 and hasAncestorNamed(d, { "road", "street", "lane", "bridge" }) then
				d.Material = Enum.Material.Asphalt
				changed += 1
			elseif flat and s < 0.15 and v >= 0.55 and hasAncestorNamed(d, { "road", "street", "path", "sidewalk", "plaza", "kerb", "curb" }) then
				d.Material = Enum.Material.Concrete
				changed += 1
			elseif hasAncestorNamed(d, { "trunk" }) then
				d.Material = Enum.Material.Wood
				changed += 1
			elseif sz.Y >= 12 and sz.X >= 8 and sz.Z >= 8 and d.Transparency < 0.2 then
				-- a building block: concrete texture, candy colours toned down a little
				d.Material = Enum.Material.Concrete
				if s > 0.45 then
					d.Color = Color3.fromHSV(h, s * 0.78, math.min(v, 0.92))
				end
				changed += 1
			end
		end
	end
	return changed
end

return Polish
