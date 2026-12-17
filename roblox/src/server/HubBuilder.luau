--!strict
-- Builds the "Genius Academy" hub island from code (Git is the source of truth: no hand-placed parts).
-- One glowing portal per subject; stepping in opens that subject's quiz on the player's screen.
local Players = game:GetService("Players")
local HubBuilder = {}

local function part(props: { [string]: any }, parent: Instance): Part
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

local function label(adornee: BasePart, text: string, color: Color3, size: UDim2, offset: Vector3)
	local g = Instance.new("BillboardGui")
	g.Size = size
	g.StudsOffset = offset
	g.AlwaysOnTop = false
	g.MaxDistance = 140
	g.Adornee = adornee
	g.Parent = adornee
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.2
	t.Parent = g
end

function HubBuilder.build(config: any, onEnter: (Player, string) -> ())
	local hub = Instance.new("Folder")
	hub.Name = "GeniusAcademy"
	hub.Parent = workspace
	workspace.Terrain:FillCylinder(CFrame.new(0, -8, 0), 16, 150, Enum.Material.Grass)
	workspace.Terrain:FillCylinder(CFrame.new(0, -22, 0), 20, 175, Enum.Material.Sand)
	workspace.Terrain:FillBlock(CFrame.new(0, -40, 0), Vector3.new(2000, 20, 2000), Enum.Material.Water)
	local plaza = part({
		Name = "Plaza",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(2, 70, 70),
		CFrame = CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(30, 27, 75),
	}, hub)
	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.Position = Vector3.new(0, 1.6, 0)
	spawn.Color = Color3.fromRGB(250, 204, 21)
	spawn.Material = Enum.Material.Neon
	spawn.Parent = hub
	label(plaza, "🧠 GENIUS ACADEMY", Color3.fromRGB(250, 204, 21), UDim2.fromOffset(420, 80), Vector3.new(0, 22, 0))

	local subjects = config.Subjects
	for i, s in subjects do
		local a = (i - 1) / #subjects * math.pi * 2
		local pos = Vector3.new(math.cos(a) * 55, 0, math.sin(a) * 55)
		local face = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
		local base = part({
			Name = s.key .. "Base",
			Size = Vector3.new(18, 1, 18),
			CFrame = face + Vector3.new(0, 0.5, 0),
			Color = s.color,
			Material = Enum.Material.SmoothPlastic,
		}, hub)
		local frameL = part({
			Size = Vector3.new(2, 16, 2),
			CFrame = face * CFrame.new(-6, 9, 0),
			Color = Color3.new(1, 1, 1),
			Material = Enum.Material.Neon,
		}, hub)
		part({
			Size = Vector3.new(2, 16, 2),
			CFrame = face * CFrame.new(6, 9, 0),
			Color = Color3.new(1, 1, 1),
			Material = Enum.Material.Neon,
		}, hub)
		part({
			Size = Vector3.new(14, 2, 2),
			CFrame = face * CFrame.new(0, 17, 0),
			Color = Color3.new(1, 1, 1),
			Material = Enum.Material.Neon,
		}, hub)
		local portal = part({
			Name = s.key .. "Portal",
			Size = Vector3.new(10, 14, 1),
			CFrame = face * CFrame.new(0, 8, 0),
			Color = s.color,
			Material = Enum.Material.ForceField,
			CanCollide = false,
			Transparency = 0.15,
		}, hub)
		local light = Instance.new("PointLight")
		light.Color = s.color
		light.Range = 18
		light.Brightness = 2
		light.Parent = portal
		label(frameL, s.name, Color3.new(1, 1, 1), UDim2.fromOffset(260, 50), Vector3.new(6, 11, 0))
		local cooldown: { [Player]: number } = {}
		portal.Touched:Connect(function(hit)
			local plr = Players:GetPlayerFromCharacter(hit.Parent)
			if not plr then
				return
			end
			if cooldown[plr] and os.clock() - cooldown[plr] < 3 then
				return
			end
			cooldown[plr] = os.clock()
			onEnter(plr, s.key)
		end)
		local _ = base
	end
end

-- Genius Level over each player's head.
function HubBuilder.title(character: Model, plr: Player)
	local head = character:WaitForChild("Head", 10) :: BasePart?
	if not head then
		return
	end
	local g = Instance.new("BillboardGui")
	g.Name = "GeniusTitle"
	g.Size = UDim2.fromOffset(200, 40)
	g.StudsOffset = Vector3.new(0, 2.6, 0)
	g.MaxDistance = 60
	g.Parent = head
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = Color3.fromRGB(250, 204, 21)
	t.TextStrokeTransparency = 0.3
	t.Parent = g
	local function upd()
		t.Text = "🧠 Genius Lv " .. tostring(plr:GetAttribute("GeniusLevel") or 0)
	end
	upd()
	plr:GetAttributeChangedSignal("GeniusLevel"):Connect(upd)
end

return HubBuilder
