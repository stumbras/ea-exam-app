-- NPCs.server.luau
-- Friendly bots with chat lines and portal pointing.

local Players = game:GetService("Players")
local Chat = game:GetService("Chat")
local NPCs = {}

local BOTS = {
	{ name = "Nova", color = Color3.fromRGB(250, 204, 21), lines = { "Try the Math Arena!", "Correct answers make you faster!", "Keep your streak going!" } },
	{ name = "Pixel", color = Color3.fromRGB(59, 130, 246), lines = { "Brain Battle is fun with friends!", "Join the gold pad!", "Same questions, fastest wins!" } },
	{ name = "Atlas", color = Color3.fromRGB(34, 197, 94), lines = { "Space Explorer is that way →", "Moon gravity is 1/6 of Earth!", "Earn tickets by learning!" } },
	{ name = "Luna", color = Color3.fromRGB(236, 72, 153), lines = { "Word Tower grows when you answer right!", "Daily chest gives tickets!", "You got this!" } },
}

local RobotLook = require(script.Parent.RobotLook)

local function makeBot(bot, position)
	local model = Instance.new("Model")
	model.Name = bot.name

	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayName = bot.name
	humanoid.Parent = model
	-- Build 57: helper robots never sit. A car seat that brushed Luna took her along as a passenger
	-- (seen in the Studio drive tests of builds 54 to 56).
	pcall(function()
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	end)

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Position = position
	root.Anchored = false
	root.CanCollide = true
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = RobotLook.HEAD_SIZE
	head.Position = position + Vector3.new(0, RobotLook.HEAD_UP, 0)
	head.Color = bot.color
	head.CanCollide = false
	head.Massless = true
	head.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = head
	weld.Parent = root

	-- Keeps the bot standing up while it still moves freely (only rotation is constrained).
	local att = Instance.new("Attachment")
	att.Name = "UprightAttachment"
	att.Parent = root
	local upright = Instance.new("AlignOrientation")
	upright.Name = "Upright"
	upright.Mode = Enum.OrientationAlignmentMode.OneAttachment
	upright.Attachment0 = att
	upright.RigidityEnabled = true
	upright.CFrame = CFrame.new()
	upright.Parent = root
	humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)

	-- Build 46: a sleek humanoid robot instead of two blocks. The root floats at hip height
	-- on legs that are decoration only.
	pcall(function()
		humanoid.RigType = Enum.HumanoidRigType.R15
		humanoid.HipHeight = RobotLook.LEG
	end)
	RobotLook.dress(model, root, head, bot.color, false)

	model.PrimaryPart = root
	model.Parent = workspace

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(120, 40)
	gui.StudsOffset = Vector3.new(0, 4.2, 0)
	gui.MaxDistance = 28
	gui.Parent = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "🤖 " .. bot.name
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = gui

	-- Chat lines
	task.spawn(function()
		while model.Parent do
			task.wait(math.random(8, 15))
			-- Build 47: back to talking as often as before (Linas wants them chatty), but
			-- still only when a player is near enough to read it.
			local near = false
			for _, plr in game:GetService("Players"):GetPlayers() do
				local char = plr.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") and (root.Position - head.Position).Magnitude < 45 then
					near = true
					break
				end
			end
			if near then
				local line = bot.lines[math.random(#bot.lines)]
				pcall(function()
					Chat:Chat(head, line, Enum.ChatColor.White)
				end)
			end
		end
	end)

	return model
end

function NPCs.spawnAll()
	local positions = {
		-- Build 47: spread out, the plaza was too crowded
		Vector3.new(22, 3, 14),
		Vector3.new(-22, 3, 14),
		Vector3.new(30, 3, -12),
		Vector3.new(-30, 3, -12),
	}
	for i, bot in BOTS do
		makeBot(bot, positions[i])
	end
end

task.spawn(function()
	while true do
		task.wait(10)
		for _, model in workspace:GetChildren() do
			if model:IsA("Model") and model:FindFirstChild("Humanoid") and not Players:GetPlayerFromCharacter(model) then
				local root = model:FindFirstChild("HumanoidRootPart")
				if root then
					local offset = Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))
					if offset.Magnitude > 0 then
						root.AssemblyLinearVelocity = offset.Unit * 3
						local upright = root:FindFirstChild("Upright")
						if upright and upright:IsA("AlignOrientation") then
							upright.CFrame = CFrame.lookAt(Vector3.zero, offset.Unit)
						end
					end
				end
			end
		end
	end
end)

NPCs.spawnAll()

return NPCs
