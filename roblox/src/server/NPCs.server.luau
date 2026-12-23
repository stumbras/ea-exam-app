-- NPCs.server.luau
-- Friendly bots with chat lines and portal pointing.

local Players = game:GetService("Players")
local Chat = game:GetService("Chat")
local NPCs = {}

-- build 109: each helper looks after one activity (zone, place, a tip) and acts like a real guide:
-- it strolls near its spot, turns to face kids nearby, and walks over to a kid who has stood still
-- for a while (maybe lost) to suggest its activity and switch on the gold GPS line to it.
local BOTS = {
	{ name = "Nova", color = Color3.fromRGB(250, 204, 21), lines = { "Try the Math Arena!", "Correct answers make you faster!", "Keep your streak going!" },
		zone = "Math Arena", place = Vector3.new(80, 2, 2), tip = "race with maths: every right answer makes you faster" },
	{ name = "Pixel", color = Color3.fromRGB(59, 130, 246), lines = { "Brain Battle is fun with friends!", "Join the gold pad!", "Same questions, fastest wins!" },
		zone = "Brain Battle", place = Vector3.new(-77, 2, 2), tip = "a quiz battle: same questions, fastest brain wins" },
	{ name = "Atlas", color = Color3.fromRGB(34, 197, 94), lines = { "Space Explorer is that way →", "Moon gravity is 1/6 of Earth!", "Earn tickets by learning!" },
		zone = "Space Explorer", place = Vector3.new(127, 2, 83), tip = "fly to the planets and learn about space" },
	{ name = "Luna", color = Color3.fromRGB(236, 72, 153), lines = { "Word Tower grows when you answer right!", "Daily chest gives tickets!", "You got this!" },
		zone = "Word Tower", place = Vector3.new(60, 2, 100), tip = "build the Word Tower higher with every word you know" },
}
local helpers: { { model: Model, bot: any, home: Vector3, nextWander: number } } = {}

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
		local m = makeBot(bot, positions[i])
		table.insert(helpers, { model = m, bot = bot, home = positions[i], nextWander = 0 })
	end
end

local function isHelper(m: Model): boolean
	for _, h in helpers do
		if h.model == m then
			return true
		end
	end
	return false
end

-- Smart helpers (build 109)
local stillFor: { [Player]: number } = {}
local lastPos: { [Player]: Vector3 } = {}
local helpedAt: { [Player]: number } = {}
local going: { [Model]: Player } = {}
local function face(root: BasePart, at: Vector3)
	local d = Vector3.new(at.X - root.Position.X, 0, at.Z - root.Position.Z)
	local upright = root:FindFirstChild("Upright")
	if d.Magnitude > 0.5 and upright and upright:IsA("AlignOrientation") then
		upright.CFrame = CFrame.lookAt(Vector3.zero, d.Unit)
	end
end
task.spawn(function()
	while true do
		task.wait(0.5)
		local now = os.clock()
		local roots: { [Player]: BasePart } = {}
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local r = char and char:FindFirstChild("HumanoidRootPart")
			if r and r:IsA("BasePart") then
				roots[plr] = r
				local p = lastPos[plr]
				if p and (p - r.Position).Magnitude < 1 and not plr:GetAttribute("OnJob") then
					stillFor[plr] = (stillFor[plr] or 0) + 0.5
				else
					stillFor[plr] = 0
				end
				lastPos[plr] = r.Position
			end
		end
		for _, h in helpers do
			local hum = h.model:FindFirstChildOfClass("Humanoid")
			local root = h.model:FindFirstChild("HumanoidRootPart")
			if not (hum and root and root:IsA("BasePart")) then
				continue
			end
			local target = going[h.model]
			if target and roots[target] then
				-- walking over to help a kid
				local r = roots[target]
				local d = (r.Position - root.Position)
				if Vector3.new(d.X, 0, d.Z).Magnitude < 6 then
					going[h.model] = nil
					hum:MoveTo(root.Position)
					face(root, r.Position)
					helpedAt[target] = now
					stillFor[target] = 0
					target:SetAttribute("PlanTo", h.bot.place)
					target:SetAttribute("PlanText", h.bot.zone)
					target:SetAttribute("Coach", "🤖 " .. h.bot.name .. ": Hi " .. target.DisplayName .. "! Looking for something to do? Try the " .. h.bot.zone .. ": " .. h.bot.tip .. ". Follow the gold line, I switched it on for you!")
				else
					hum:MoveTo(r.Position - d.Unit * 4)
					face(root, r.Position)
				end
				continue
			end
			going[h.model] = nil
			-- someone standing still for a while, not helped lately, and close enough to my spot?
			local lost, lostD = nil, 30
			for plr, r in roots do
				local dd = (r.Position - h.home).Magnitude
				if (stillFor[plr] or 0) >= 8 and now - (helpedAt[plr] or -999) > 120 and dd < lostD then
					local taken = false
					for _, p in going do
						if p == plr then
							taken = true
						end
					end
					if not taken then
						lost, lostD = plr, dd
					end
				end
			end
			if lost then
				going[h.model] = lost
				continue
			end
			-- otherwise: look at anyone close, or stroll around my spot
			local nearest, nearestD = nil, 12
			for _, r in roots do
				local dd = (r.Position - root.Position).Magnitude
				if dd < nearestD then
					nearest, nearestD = r, dd
				end
			end
			if nearest then
				face(root, nearest.Position)
			elseif now >= h.nextWander or (root.Position - h.home).Magnitude > 20 then
				h.nextWander = now + 6 + math.random() * 6
				local goal = h.home + Vector3.new(math.random(-8, 8), 0, math.random(-8, 8))
				hum:MoveTo(goal)
				face(root, goal)
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(plr)
	stillFor[plr] = nil
	lastPos[plr] = nil
	helpedAt[plr] = nil
	for m, p in going do
		if p == plr then
			going[m] = nil
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(10)
		for _, model in workspace:GetChildren() do
			if model:IsA("Model") and model:FindFirstChild("Humanoid") and not Players:GetPlayerFromCharacter(model) and not isHelper(model) then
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
