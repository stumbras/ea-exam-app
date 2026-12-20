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
	p.Size = Vector3.new(8, 4, 0.5)
	p.Position = position
	p.Anchored = true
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
	local from = Vector3.new(a.X, 0.3, a.Z)
	local to = Vector3.new(b.X, 0.3, b.Z)
	local p = Instance.new("Part")
	p.Name = "Path"
	p.Anchored = true
	p.Size = Vector3.new(width or 6, 0.4, (to - from).Magnitude)
	p.CFrame = CFrame.lookAt((from + to) / 2, to)
	p.Color = Color3.fromRGB(214, 196, 160)
	p.Material = Enum.Material.Cobblestone
	p.TopSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

return Polish
