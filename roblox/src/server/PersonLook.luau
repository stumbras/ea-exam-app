-- PersonLook.luau (build 112)
-- Human-looking blocky people (Roblox style) for beachgoers, beach-game players and townsfolk.
-- Owner: "make more bots npc but human like, beach wear and all". Kid-safe clothes: everyone wears a
-- top (tee, tank, swim shirt or jersey) and shorts or board shorts. Real skin tones, hair, sun hats,
-- caps and sunglasses. The server poses each person every step (anchored parts, BulkMoveTo):
-- stand, walk, run, lie (on a towel), sit, kneel (sandcastles), reach (arms up for a volleyball),
-- kick, wave, fish.

local PersonLook = {}

local SKIN = {
	Color3.fromRGB(255, 219, 172), Color3.fromRGB(241, 194, 125), Color3.fromRGB(224, 172, 105),
	Color3.fromRGB(198, 134, 66), Color3.fromRGB(141, 85, 36), Color3.fromRGB(105, 64, 32),
	Color3.fromRGB(232, 190, 150), Color3.fromRGB(170, 112, 70),
}
local HAIR = {
	Color3.fromRGB(30, 24, 20), Color3.fromRGB(60, 40, 28), Color3.fromRGB(110, 74, 44),
	Color3.fromRGB(196, 160, 100), Color3.fromRGB(150, 60, 34), Color3.fromRGB(20, 18, 18), Color3.fromRGB(170, 166, 160),
}
-- beach and summer colours, natural not neon
local TOPS = {
	Color3.fromRGB(70, 130, 180), Color3.fromRGB(214, 92, 84), Color3.fromRGB(240, 236, 226), Color3.fromRGB(90, 160, 120),
	Color3.fromRGB(236, 190, 80), Color3.fromRGB(200, 120, 170), Color3.fromRGB(64, 160, 170), Color3.fromRGB(240, 150, 90),
	Color3.fromRGB(120, 110, 180), Color3.fromRGB(250, 214, 160),
}
local SHORTS = {
	Color3.fromRGB(40, 70, 120), Color3.fromRGB(30, 120, 140), Color3.fromRGB(200, 80, 60), Color3.fromRGB(60, 60, 66),
	Color3.fromRGB(230, 200, 120), Color3.fromRGB(110, 150, 90), Color3.fromRGB(180, 90, 140), Color3.fromRGB(70, 110, 170),
}
PersonLook.NAMES = {
	"Maya", "Leo", "Sofia", "Noah", "Ava", "Mateo", "Zoe", "Ethan", "Lily", "Kai", "Nina", "Omar", "Grace", "Diego", "Hana",
	"Liam", "Aria", "Jayden", "Mila", "Theo", "Rosa", "Sam", "Ivy", "Marcus", "Elena", "Jonah", "Priya", "Tariq", "Lucy", "Ben",
}

export type Person = {
	model: Model,
	parts: { BasePart },
	offs: { CFrame }, -- rest offset of each part from the hip centre
	roles: { string },
	label: TextLabel,
	name: string,
}

local smooth = Enum.Material.SmoothPlastic

local function add(p: Person, role: string, size: Vector3, off: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name = role
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Size = size
	part.Color = color
	part.Material = material or smooth
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		part.Shape = shape
	end
	part.CFrame = off
	part.Parent = p.model
	table.insert(p.parts, part)
	table.insert(p.offs, off)
	table.insert(p.roles, role)
	return part
end

-- opts: { seed: number, top: Color3?, shorts: Color3?, hat: string? ("sun" | "cap" | "none"),
--         glasses: boolean?, top_kind: string? ("tee" | "tank" | "swim"), name: string? }
function PersonLook.new(parent: Instance, opts: { [string]: any }): Person
	local seed = opts.seed or 1
	local function pick<T>(list: { T }, k: number): T
		return list[(seed * k) % #list + 1]
	end
	local skin = opts.skin or pick(SKIN, 7)
	local hair = pick(HAIR, 5)
	local top = opts.top or pick(TOPS, 3)
	local shorts = opts.shorts or pick(SHORTS, 11)
	local kind = opts.top_kind or ({ "tee", "tank", "swim" })[seed % 3 + 1]
	local hat = opts.hat or ({ "none", "sun", "cap", "none" })[seed % 4 + 1]
	local glasses = if opts.glasses ~= nil then opts.glasses else seed % 3 == 0
	local model = Instance.new("Model")
	model.Name = "Person"
	local p: Person = { model = model, parts = {}, offs = {}, roles = {}, label = nil :: any, name = opts.name or PersonLook.NAMES[seed % #PersonLook.NAMES + 1] }
	-- hip centre is the origin; legs hang 2 below it, torso 2 above
	local torso = add(p, "Torso", Vector3.new(2, 2, 1), CFrame.new(0, 1, 0), top)
	if kind == "tank" then
		-- tank top: shoulders show skin
		add(p, "Shoulders", Vector3.new(2.02, 0.4, 1.02), CFrame.new(0, 1.82, 0), skin)
	end
	add(p, "Neck", Vector3.new(0.6, 0.3, 0.6), CFrame.new(0, 2.1, 0), skin)
	local head = add(p, "Head", Vector3.new(1.25, 1.25, 1.25), CFrame.new(0, 2.85, 0), skin)
	local face = Instance.new("Decal")
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = head
	add(p, "Hair", Vector3.new(1.32, 0.45, 1.32), CFrame.new(0, 3.35, 0.05), hair)
	if seed % 2 == 0 then
		add(p, "HairBack", Vector3.new(1.32, 0.9, 0.35), CFrame.new(0, 2.95, 0.5), hair) -- longer hair
	end
	if hat == "sun" then
		add(p, "HatBrim", Vector3.new(0.12, 2.3, 2.3), CFrame.new(0, 3.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(226, 204, 150), Enum.Material.Fabric, Enum.PartType.Cylinder)
		add(p, "HatTop", Vector3.new(0.6, 1.3, 1.3), CFrame.new(0, 3.75, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(226, 204, 150), Enum.Material.Fabric, Enum.PartType.Cylinder)
	elseif hat == "cap" then
		add(p, "Cap", Vector3.new(1.36, 0.45, 1.36), CFrame.new(0, 3.5, 0), top:Lerp(Color3.new(1, 1, 1), 0.3))
		add(p, "CapPeak", Vector3.new(1.1, 0.12, 0.7), CFrame.new(0, 3.32, -0.95), top:Lerp(Color3.new(1, 1, 1), 0.3))
	end
	if glasses then
		add(p, "Sunglasses", Vector3.new(1.1, 0.3, 0.1), CFrame.new(0, 3.0, -0.66), Color3.fromRGB(20, 20, 24))
	end
	-- arms: upper part is the sleeve (tee/swim shirt) or skin (tank), lower part is skin
	local sleeve = if kind == "tank" then skin else top
	for _, side in { -1, 1 } do
		add(p, if side < 0 then "ArmUpperL" else "ArmUpperR", Vector3.new(0.95, 1, 0.95), CFrame.new(side * 1.48, 1.5, 0), sleeve)
		add(p, if side < 0 then "ArmLowerL" else "ArmLowerR", Vector3.new(0.9, 1, 0.9), CFrame.new(side * 1.48, 0.5, 0), if kind == "swim" then top else skin)
		add(p, if side < 0 then "LegUpperL" else "LegUpperR", Vector3.new(0.98, 1.05, 0.98), CFrame.new(side * 0.5, -0.5, 0), shorts)
		add(p, if side < 0 then "LegLowerL" else "LegLowerR", Vector3.new(0.92, 1, 0.92), CFrame.new(side * 0.5, -1.5, 0), skin)
		add(p, if side < 0 then "FootL" else "FootR", Vector3.new(0.9, 0.25, 1.1), CFrame.new(side * 0.5, -1.9, -0.1), skin:Lerp(Color3.new(0, 0, 0), 0.08))
	end
	-- name bubble, only shown while the person is talking (no floating name tags everywhere)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(200, 50)
	gui.StudsOffset = Vector3.new(0, 2.4, 0)
	gui.MaxDistance = 45
	gui.Enabled = false
	gui.Parent = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.new(1, 1, 1)
	label.BackgroundTransparency = 0.1
	label.TextColor3 = Color3.fromRGB(30, 30, 36)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = label
	p.label = label
	model.PrimaryPart = torso
	model.Parent = parent
	return p
end

-- How far the hip centre sits above the feet when standing.
PersonLook.HIP = 2.05

-- Pose the person. hip: CFrame of the hip centre (position + facing). anim: see top. t: time (s).
function PersonLook.pose(p: Person, hip: CFrame, anim: string, t: number)
	local cfs = table.create(#p.parts)
	local swing, armSwing, armRaise, legBend, kneel = 0, 0, 0, 0, 0
	local bodyTilt = CFrame.new()
	if anim == "walk" then
		swing = math.sin(t * 7) * math.rad(28)
		armSwing = -swing
	elseif anim == "run" then
		swing = math.sin(t * 11) * math.rad(42)
		armSwing = -swing * 1.1
	elseif anim == "reach" then
		armRaise = math.rad(165)
	elseif anim == "kick" then
		swing = math.rad(55)
		armSwing = math.rad(25)
	elseif anim == "wave" then
		armRaise = -1 -- right arm only, below
	elseif anim == "sit" then
		legBend = math.rad(90)
	elseif anim == "kneel" then
		kneel = 1
	elseif anim == "fish" then
		armSwing = math.rad(70)
	end
	for i, part in p.parts do
		local role = p.roles[i]
		local off = p.offs[i]
		local cf
		local side = if string.sub(role, -1) == "L" then -1 else 1
		if string.find(role, "^Arm") then
			local shoulder = CFrame.new(side * 1.48, 2, 0)
			local a = armSwing * side
			if anim == "reach" then
				a = -armRaise
			elseif anim == "wave" and side > 0 then
				a = -math.rad(150) + math.sin(t * 9) * math.rad(15)
			elseif anim == "wave" then
				a = 0
			elseif anim == "fish" then
				a = armSwing
			end
			cf = shoulder * CFrame.Angles(a, 0, 0) * (shoulder:Inverse() * off)
		elseif string.find(role, "^Leg") or string.find(role, "^Foot") then
			local hipJoint = CFrame.new(side * 0.5, 0, 0)
			local a = swing * side
			if anim == "kick" then
				a = if side > 0 then swing else math.rad(10)
			end
			if legBend ~= 0 then
				a = legBend
			end
			if kneel > 0 then
				-- thighs straight down, shins folded back on the sand
				if string.find(role, "Upper") then
					a = 0
				else
					local knee = CFrame.new(side * 0.5, -1, 0)
					cf = knee * CFrame.Angles(math.rad(-95), 0, 0) * (knee:Inverse() * off)
				end
			end
			cf = cf or (hipJoint * CFrame.Angles(a, 0, 0) * (hipJoint:Inverse() * off))
		else
			cf = off
		end
		local base = hip * bodyTilt
		if kneel > 0 then
			base = hip * CFrame.new(0, -1, 0)
		elseif anim == "sit" then
			base = hip * CFrame.new(0, -1.5, 0)
		end
		cfs[i] = base * cf
	end
	workspace:BulkMoveTo(p.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- A person lying on their back on a towel, head towards `headDir`.
function PersonLook.lie(p: Person, ground: Vector3, headDir: Vector3)
	local d = Vector3.new(headDir.X, 0, headDir.Z).Unit
	local at = ground + Vector3.new(0, 0.55, 0)
	-- body axis (hip -> head) along d, face up: rotate the standing pose so +Y -> d and -Z (face) -> up
	local hip = CFrame.fromMatrix(at, d:Cross(-Vector3.yAxis), d, -Vector3.yAxis)
	PersonLook.pose(p, hip, "stand", 0)
end

function PersonLook.say(p: Person, text: string)
	p.label.Text = text
	local gui = p.label.Parent
	if gui and gui:IsA("BillboardGui") then
		gui.Enabled = text ~= ""
	end
end

return PersonLook
