-- Disguises.server.luau (build 69)
-- Career uniforms, the open-city brick game idea of disguises with abilities. Step on the uniform
-- pad at a place to put on that career's hat and badge. Each uniform gives one ability out in the
-- city, and the message says what the real job does. One uniform at a time; a new one replaces it.
--   doctor    (Hospital)        deliveries get 20 percent more time
--   cyber     (Cyber Lab)       the taxi hint comes after 5 seconds instead of 15
--   scientist (Science Lab)     gem magnet: collects gems from further away
--   boss      (Business Tower)  +1 ticket on every delivery
--   police    (Police station)  wider bump range in the police chase
--   lawyer    (Courthouse)      +2 tickets for catching the Cake Bandit (build 73)
-- Other scripts read the player's "Disguise" attribute (CityMissions, CityGems).

local Players = game:GetService("Players")

local folder = Instance.new("Folder")
folder.Name = "Disguises"
folder.Parent = workspace

local FLOOR = 2.05
local UNIFORMS = {
	{ id = "doctor", at = Vector3.new(-108, FLOOR, -99), color = Color3.fromRGB(248, 250, 252), badge = Color3.fromRGB(220, 38, 38), label = "DOCTOR UNIFORM",
		say = "Doctor uniform on! Doctors find out what is wrong and help the body heal. Ability: 20 percent more time on deliveries." },
	{ id = "cyber", at = Vector3.new(-76, FLOOR, -99), color = Color3.fromRGB(15, 23, 42), badge = Color3.fromRGB(74, 222, 128), label = "CYBER UNIFORM",
		say = "Cyber uniform on! Cyber experts protect computers from hackers. Ability: the taxi hint comes after 5 seconds." },
	{ id = "scientist", at = Vector3.new(-74, FLOOR, -44), color = Color3.fromRGB(226, 232, 240), badge = Color3.fromRGB(45, 212, 191), label = "SCIENTIST UNIFORM",
		say = "Scientist uniform on! Scientists test ideas with experiments. Ability: gem magnet, gems come to you from further away." },
	{ id = "boss", at = Vector3.new(62, FLOOR, -99), color = Color3.fromRGB(30, 41, 59), badge = Color3.fromRGB(250, 204, 21), label = "BOSS UNIFORM",
		say = "Boss uniform on! A boss plans the work and pays the team. Ability: +1 ticket on every delivery." },
	{ id = "lawyer", at = Vector3.new(114, FLOOR, -99), color = Color3.fromRGB(30, 41, 59), badge = Color3.fromRGB(248, 250, 252), label = "LAWYER UNIFORM",
		say = "Lawyer uniform on! Lawyers use evidence and the law to argue a case in court. Ability: +2 tickets when you catch the Cake Bandit." },
	{ id = "police", at = Vector3.new(-98.5, FLOOR, -49), color = Color3.fromRGB(30, 58, 138), badge = Color3.fromRGB(250, 204, 21), label = "POLICE UNIFORM",
		say = "Police uniform on! Police officers keep people safe and enforce the law. Ability: wider bump range in the police chase." },
}

for _, u in UNIFORMS do
	local pad = Instance.new("Part")
	pad.Name = "UniformPad_" .. u.id
	pad.Anchored = true
	pad.CanCollide = false
	pad.Size = Vector3.new(4, 0.3, 4)
	pad.Position = u.at + Vector3.new(0, 0.15, 0)
	pad.Color = u.badge
	pad.Material = Enum.Material.Neon
	pad.Parent = folder
	-- a hat on a stand, so the pad reads as a wardrobe
	local stand = Instance.new("Part")
	stand.Name = "HatStand"
	stand.Anchored = true
	stand.CanCollide = false
	stand.Size = Vector3.new(0.3, 4, 0.3)
	stand.Position = u.at + Vector3.new(-2.6, 2, 0)
	stand.Color = Color3.fromRGB(100, 116, 139)
	stand.Material = Enum.Material.Metal
	stand.Parent = folder
	local hat = Instance.new("Part")
	hat.Name = "HatOnStand"
	hat.Anchored = true
	hat.CanCollide = false
	hat.Size = Vector3.new(1.6, 0.7, 1.6)
	hat.Position = u.at + Vector3.new(-2.6, 4.3, 0)
	hat.Color = u.color
	hat.Material = Enum.Material.SmoothPlastic
	hat.Parent = folder
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(170, 40)
	gui.StudsOffset = Vector3.new(0, 4.5, 0)
	gui.MaxDistance = 60
	gui.Parent = pad
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = u.label
	label.Parent = gui
end

local function wear(plr: Player, u)
	local char = plr.Character
	local head = char and char:FindFirstChild("Head")
	if not char or not head or not head:IsA("BasePart") then
		return
	end
	for _, old in char:GetChildren() do
		if old.Name == "DisguiseHat" or old.Name == "DisguiseBadge" then
			old:Destroy()
		end
	end
	local function attach(name, size, offset, color, material, to: BasePart)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material
		p.CanCollide = false
		p.Massless = true
		p.CFrame = to.CFrame * offset
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = to
		weld.Part1 = p
		weld.Parent = p
		p.Parent = char
		return p
	end
	attach("DisguiseHat", Vector3.new(1.7, 0.6, 1.7), CFrame.new(0, head.Size.Y / 2 + 0.3, 0), u.color, Enum.Material.SmoothPlastic, head)
	attach("DisguiseHat", Vector3.new(0.7, 0.35, 0.2), CFrame.new(0, head.Size.Y / 2 + 0.3, -0.9), u.badge, Enum.Material.Neon, head)
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if torso and torso:IsA("BasePart") then
		attach("DisguiseBadge", Vector3.new(0.6, 0.6, 0.15), CFrame.new(0.5, 0.3, -torso.Size.Z / 2 - 0.08), u.badge, Enum.Material.Neon, torso)
	end
	plr:SetAttribute("Disguise", u.id)
	plr:SetAttribute("Coach", u.say)
end

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function()
		plr:SetAttribute("Disguise", nil) -- the hat is gone after a respawn, so the ability goes too
	end)
end)

task.spawn(function()
	while true do
		task.wait(0.3)
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				for _, u in UNIFORMS do
					if plr:GetAttribute("Disguise") ~= u.id and math.abs(root.Position.X - u.at.X) < 2.5 and math.abs(root.Position.Z - u.at.Z) < 2.5 then
						wear(plr, u)
					end
				end
			end
		end
	end
end)
