-- RobotLook.luau
-- Dresses a robot as a sleek humanoid: white shell, dark joints, black visor with glowing eyes,
-- chest light in the robot's own colour. Used by the plaza helpers and the Brain Battle rivals.
-- The pieces are decoration only: no collisions, no weight.

local RobotLook = {}

local WHITE = Color3.fromRGB(241, 245, 249)
local DARK = Color3.fromRGB(30, 41, 59)
local BLACK = Color3.fromRGB(2, 6, 23)

-- How far the root sits above the feet (use as Humanoid.HipHeight for walking robots).
RobotLook.LEG = 3.3
-- Where the head centre sits above the root centre.
RobotLook.HEAD_UP = 2.15
RobotLook.HEAD_SIZE = Vector3.new(1.3, 1.4, 1.3)

local function piece(model, root, anchored, name, size, offset, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.CanCollide = false
	p.Massless = true
	p.Anchored = anchored
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.CFrame = root.CFrame * offset
	p.Parent = model
	if not anchored then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = p
		weld.Parent = root
	end
	return p
end

-- root: the 2 x 2 x 1 body part. head: the head part (already placed HEAD_UP above the root).
function RobotLook.dress(model: Model, root: BasePart, head: BasePart, accent: Color3, anchored: boolean)
	local smooth = Enum.Material.SmoothPlastic
	local ball = Enum.PartType.Ball
	local function add(name, size, offset, color, material, shape)
		return piece(model, root, anchored, name, size, offset, color, material, shape)
	end
	root.Color = WHITE
	root.Material = smooth
	head.Color = WHITE
	head.Material = smooth

	-- Chest
	add("ChestPanel", Vector3.new(1.3, 0.9, 0.12), CFrame.new(0, 0.3, -0.53), BLACK, Enum.Material.Glass)
	add("ChestLight", Vector3.new(0.34, 0.34, 0.34), CFrame.new(0, 0.3, -0.6), accent, Enum.Material.Neon, ball)
	add("Waist", Vector3.new(1.5, 0.5, 0.9), CFrame.new(0, -1.2, 0), DARK, smooth)
	add("Neck", Vector3.new(0.5, 0.5, 0.5), CFrame.new(0, 1.2, 0), DARK, smooth)

	-- Head: visor, eyes, ear discs
	local up = RobotLook.HEAD_UP
	add("Visor", Vector3.new(1.15, 0.5, 0.14), CFrame.new(0, up + 0.1, -0.62), BLACK, Enum.Material.Glass)
	add("EyeL", Vector3.new(0.22, 0.22, 0.22), CFrame.new(-0.28, up + 0.1, -0.68), accent, Enum.Material.Neon, ball)
	add("EyeR", Vector3.new(0.22, 0.22, 0.22), CFrame.new(0.28, up + 0.1, -0.68), accent, Enum.Material.Neon, ball)
	add("EarL", Vector3.new(0.16, 0.6, 0.6), CFrame.new(-0.7, up, 0), accent, smooth)
	add("EarR", Vector3.new(0.16, 0.6, 0.6), CFrame.new(0.7, up, 0), accent, smooth)

	-- Arms and legs
	for _, side in { -1, 1 } do
		local x = side * 1.35
		add("Shoulder", Vector3.new(0.8, 0.8, 0.8), CFrame.new(x, 0.7, 0), DARK, smooth, ball)
		add("UpperArm", Vector3.new(0.55, 1.2, 0.55), CFrame.new(x, -0.1, 0), WHITE, smooth)
		add("Elbow", Vector3.new(0.5, 0.5, 0.5), CFrame.new(x, -0.8, 0), DARK, smooth, ball)
		add("Forearm", Vector3.new(0.5, 1.1, 0.5), CFrame.new(x, -1.45, 0), WHITE, smooth)
		add("Hand", Vector3.new(0.55, 0.55, 0.55), CFrame.new(x, -2.15, 0), DARK, smooth, ball)
		local lx = side * 0.5
		add("Thigh", Vector3.new(0.7, 1.4, 0.8), CFrame.new(lx, -1.9, 0), WHITE, smooth)
		add("Knee", Vector3.new(0.6, 0.6, 0.6), CFrame.new(lx, -2.65, 0), DARK, smooth, ball)
		add("Shin", Vector3.new(0.6, 1.2, 0.7), CFrame.new(lx, -3.35, 0), WHITE, smooth)
		add("Foot", Vector3.new(0.75, 0.35, 1.2), CFrame.new(lx, -4.12, -0.15), DARK, smooth)
	end
end

return RobotLook
