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
	lighting.ShadowSoftness = 0.25
	lighting.EnvironmentDiffuseScale = 1
	lighting.EnvironmentSpecularScale = 0.4 -- build 110: less shine, avatars and pets looked glowing
	lighting.Ambient = Color3.fromRGB(72, 72, 80)
	lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 134)
	lighting.ColorShift_Top = Color3.fromRGB(255, 246, 232)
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
	fx("Atmosphere", { Density = 0.26, Offset = 0.15, Color = Color3.fromRGB(205, 220, 235), Decay = Color3.fromRGB(140, 160, 185), Glare = 0, Haze = 0.5 })
	fx("BloomEffect", { Intensity = 0.12, Size = 18, Threshold = 1.8 })
	fx("SunRaysEffect", { Intensity = 0.03, Spread = 0.6 })
	fx("ColorCorrectionEffect", { Saturation = -0.04, Contrast = 0.05, Brightness = 0 })
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function()
			(terrain :: any).WaterColor = Color3.fromRGB(34, 118, 140);
			(terrain :: any).WaterTransparency = 0.45;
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

return Polish
