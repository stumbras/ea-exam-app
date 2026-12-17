-- NPCs.server.luau
-- Spawns a few friendly bots so the island feels alive.
-- They stand near portals and the plaza. Simple idle movement.

local Players = game:GetService("Players")
local NPCs = {}

local BOT_NAMES = { "Nova", "Pixel", "Atlas", "Luna" }
local BOT_COLORS = {
	Color3.fromRGB(250, 204, 21),
	Color3.fromRGB(59, 130, 246),
	Color3.fromRGB(34, 197, 94),
	Color3.fromRGB(236, 72, 153),
}

local function makeBot(name, color, position)
	local model = Instance.new("Model")
	model.Name = name

	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayName = name
	humanoid.Parent = model

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Position = position
	root.Anchored = false
	root.CanCollide = true
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(2, 1, 1)
	head.Position = position + Vector3.new(0, 1.5, 0)
	head.Color = color
	head.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = head
	weld.Parent = root

	model.PrimaryPart = root
	model.Parent = workspace

	-- Name tag
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(100, 30)
	gui.StudsOffset = Vector3.new(0, 3, 0)
	gui.Parent = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "🤖 " .. name
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = gui

	return model
end

function NPCs.spawnAll()
	local positions = {
		Vector3.new(10, 3, 10),
		Vector3.new(-10, 3, 10),
		Vector3.new(15, 3, -5),
		Vector3.new(-15, 3, -5),
	}
	for i, name in BOT_NAMES do
		local pos = positions[i] or Vector3.new(0, 3, 0)
		makeBot(name, BOT_COLORS[i], pos)
	end
end

-- Idle wander (simple)
task.spawn(function()
	while true do
		task.wait(8)
		for _, model in workspace:GetChildren() do
			if model:IsA("Model") and model:FindFirstChild("Humanoid") and not Players:GetPlayerFromCharacter(model) then
				local root = model:FindFirstChild("HumanoidRootPart")
				if root then
					local offset = Vector3.new(math.random(-8, 8), 0, math.random(-8, 8))
					root.AssemblyLinearVelocity = offset.Unit * 4
				end
			end
		end
	end
end)

NPCs.spawnAll()

return NPCs
