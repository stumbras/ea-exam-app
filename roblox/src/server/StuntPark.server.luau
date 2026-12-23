-- StuntPark.server.luau (build 81)
-- Physics playground on the airport island, north of the runway (owner: more physics and
-- interactions). Jump ramps for the cars, crates that tumble, and giant bowling pins: knock
-- them down with a car or on foot, count the pins, and learn a physics fact. Everything resets
-- by itself. Kid-safe: things fall over, nobody gets hurt.

local Players = game:GetService("Players")

local GROUND = 2
local ORIGIN = Vector3.new(190, GROUND, 29) -- middle of the park (x 155-225, z 20-38 is free grass)

local folder = Instance.new("Folder")
folder.Name = "StuntPark"
folder.Parent = workspace

local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, anchored: boolean): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = anchored
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end

local function sign(at: Vector3, text: string, color: Color3)
	local post = part("StuntSign", Vector3.new(0.4, 6, 0.4), CFrame.new(at + Vector3.new(0, 3, 0)), Color3.fromRGB(71, 85, 105), Enum.Material.Metal, true)
	post.CanCollide = false
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(220, 50)
	gui.StudsOffset = Vector3.new(0, 4.5, 0)
	gui.MaxDistance = 160
	gui.Parent = post
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Text = text
	label.Parent = gui
end

-- Ground pad so the park reads as one place
part("StuntGround", Vector3.new(72, 0.2, 20), CFrame.new(ORIGIN + Vector3.new(0, 0.1, 0)), Color3.fromRGB(71, 85, 105), Enum.Material.Asphalt, true)
sign(ORIGIN + Vector3.new(-34, 0, -9), "🏁 STUNT PARK: ramps, crates, bowling!", Color3.fromRGB(250, 204, 21))

-- ---------- Jump ramps (drive east, from the west end) ----------
-- WedgePart: the tall end is at +Z of its CFrame, so turn it 90 degrees to rise towards +X (east).
local RAMPS = {
	{ x = -26, h = 2.5, len = 10, color = Color3.fromRGB(74, 222, 128), label = "small" },
	{ x = -8, h = 4.5, len = 14, color = Color3.fromRGB(250, 204, 21), label = "medium" },
	{ x = 14, h = 7, len = 18, color = Color3.fromRGB(239, 68, 68), label = "BIG" },
}
for _, r in RAMPS do
	local wedge = Instance.new("WedgePart")
	wedge.Name = "JumpRamp"
	wedge.Size = Vector3.new(10, r.h, r.len)
	wedge.CFrame = CFrame.new(ORIGIN + Vector3.new(r.x, r.h / 2, -4)) * CFrame.Angles(0, math.rad(90), 0)
	wedge.Color = r.color
	wedge.Material = Enum.Material.DiamondPlate
	wedge.Anchored = true
	wedge.TopSurface = Enum.SurfaceType.Smooth
	wedge.BottomSurface = Enum.SurfaceType.Smooth
	wedge.Parent = folder
	sign(ORIGIN + Vector3.new(r.x - r.len / 2 - 2, 0, -10), r.label .. " ramp", r.color)
end

-- ---------- Loose things: crates and bowling pins ----------
type Loose = { part: BasePart, home: CFrame }
local crates: { Loose } = {}
local pins: { Loose } = {}

local function loose(list: { Loose }, p: BasePart)
	table.insert(list, { part = p, home = p.CFrame })
end

-- A crate stack after the big ramp, to fly into
for row = 0, 2 do
	for col = 0, 3 - row do
		local at = ORIGIN + Vector3.new(30, 1.5 + row * 3, -6 + col * 3 + row * 1.5)
		local c = part("Crate", Vector3.new(3, 3, 3), CFrame.new(at), Color3.fromRGB(180, 120, 60), Enum.Material.WoodPlanks, false)
		pcall(function()
			c.CustomPhysicalProperties = PhysicalProperties.new(0.3, 0.5, 0.2)
		end)
		loose(crates, c)
	end
end

-- Giant bowling pins in a triangle on the north side
local PIN_AT = ORIGIN + Vector3.new(-40, 0, 7) -- west end, clear of the ramps
local n = 0
for row = 0, 3 do
	for k = 0, row do
		n += 1
		local at = PIN_AT + Vector3.new(row * 3.2, 3, (k - row / 2) * 3.2)
		local pin = part("BowlingPin", Vector3.new(1.6, 6, 1.6), CFrame.new(at), Color3.fromRGB(248, 250, 252), Enum.Material.SmoothPlastic, false)
		pcall(function()
			pin.CustomPhysicalProperties = PhysicalProperties.new(0.25, 0.4, 0.3)
		end)
		local stripe = Instance.new("Part")
		stripe.Name = "Stripe"
		stripe.Size = Vector3.new(1.7, 0.4, 1.7)
		stripe.CFrame = pin.CFrame * CFrame.new(0, 1.6, 0)
		stripe.Color = Color3.fromRGB(239, 68, 68)
		stripe.Material = Enum.Material.SmoothPlastic
		stripe.CanCollide = false
		stripe.Massless = true
		stripe.Parent = pin
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = pin
		weld.Part1 = stripe
		weld.Parent = pin
		loose(pins, pin)
	end
end
sign(PIN_AT + Vector3.new(-6, 0, 0), "🎳 DRIVE a car into the pins: knock all 10 down!", Color3.fromRGB(248, 250, 252))

local FACTS = {
	"Physics fact: a moving car has momentum (mass x speed). More momentum knocks down more pins.",
	"Physics fact: things stay still until a force pushes them. That is Newton's first law.",
	"Physics fact: on a ramp your speed carries you up and gravity pulls you back down in a curve.",
	"Physics fact: the faster you hit the ramp, the farther you fly.",
}
local told = 0

local function down(p: BasePart, home: CFrame): boolean
	return p.CFrame.UpVector.Y < 0.6 or (p.Position - home.Position).Magnitude > 4
end

local function reset(list: { Loose })
	for _, l in list do
		l.part.AssemblyLinearVelocity = Vector3.zero
		l.part.AssemblyAngularVelocity = Vector3.zero
		l.part.CFrame = l.home
	end
end

local function nearestPlayer(at: Vector3, range: number): Player?
	local best, bestD = nil, range
	for _, plr in Players:GetPlayers() do
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local d = (root.Position - at).Magnitude
			if d < bestD then
				best, bestD = plr, d
			end
		end
	end
	return best
end

local function tickets(plr: Player): IntValue
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	local t = d:FindFirstChild("Tickets")
	if not t then
		t = Instance.new("IntValue")
		t.Name = "Tickets"
		t.Parent = d
	end
	return t :: IntValue
end

-- Watch the pins: once some fall and things settle, count, praise, and reset.
task.spawn(function()
	local fallenSince: number? = nil
	local cratesMovedAt: number? = nil
	while true do
		task.wait(0.5)
		local now = os.clock()
		local fallen = 0
		for _, l in pins do
			if down(l.part, l.home) then
				fallen += 1
			end
		end
		if fallen > 0 and not fallenSince then
			fallenSince = now
		end
		if fallenSince and now - fallenSince > 4 then
			local plr = nearestPlayer(PIN_AT, 70)
			if plr then
				local strike = fallen >= #pins
				told += 1
				if strike then
					tickets(plr).Value += 2
				end
				plr:SetAttribute("Coach", (if strike then "🎳 STRIKE! All 10 pins! +2 tickets. " else "🎳 " .. fallen .. " of 10 pins down. " .. (10 - fallen) .. " still standing. ") .. FACTS[(told - 1) % #FACTS + 1])
			end
			task.wait(3)
			reset(pins)
			fallenSince = nil
		end
		local moved = false
		for _, l in crates do
			if down(l.part, l.home) then
				moved = true
				break
			end
		end
		if moved and not cratesMovedAt then
			cratesMovedAt = now
		elseif cratesMovedAt and now - cratesMovedAt > 25 then
			reset(crates)
			cratesMovedAt = nil
		end
	end
end)
