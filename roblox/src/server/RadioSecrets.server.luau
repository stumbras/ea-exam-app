-- RadioSecrets.server.luau (build 25)
-- Every few minutes the radio announces a secret spot. Players who reach it in time get tickets
-- and a cosmetic unlock for this visit. Everything is decided on the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Secrets = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RadioSecrets"))

-- The client radio reads these attributes and puts the announcement on air.
ReplicatedStorage:SetAttribute("RadioSecretText", "")
ReplicatedStorage:SetAttribute("RadioSecretN", 0)

local function tickets(plr: Player): IntValue
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	local v = d:FindFirstChild("Tickets")
	if not v then
		v = Instance.new("IntValue")
		v.Name = "Tickets"
		v.Parent = d
	end
	return v :: IntValue
end

local TRAILS: { [string]: ColorSequence } = {
	GoldTrail = ColorSequence.new(Color3.fromRGB(250, 204, 21)),
	LightningTrail = ColorSequence.new(Color3.fromRGB(125, 211, 252), Color3.fromRGB(255, 255, 255)),
	RainbowTrail = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(239, 68, 68)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(250, 204, 21)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(34, 197, 94)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(59, 130, 246)),
	}),
}

local function applyUnlock(plr: Player, unlock: string)
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") then
		return
	end
	if TRAILS[unlock] and not root:FindFirstChild(unlock) then
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 1, 0)
		a0.Parent = root
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -1.5, 0)
		a1.Parent = root
		local trail = Instance.new("Trail")
		trail.Name = unlock
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Lifetime = 0.8
		trail.Color = TRAILS[unlock]
		trail.LightEmission = 0.8
		trail.Parent = root
	elseif unlock == "StarSparkles" and not root:FindFirstChild(unlock) then
		local s = Instance.new("Sparkles")
		s.Name = unlock
		s.SparkleColor = Color3.fromRGB(253, 224, 71)
		s.Parent = root
	elseif unlock == "NeonGlow" and not root:FindFirstChild(unlock) then
		local l = Instance.new("PointLight")
		l.Name = unlock
		l.Color = Color3.fromRGB(56, 189, 248)
		l.Range = 14
		l.Brightness = 3
		l.Parent = root
	elseif unlock == "SpeedyShoes" and hum then
		hum.WalkSpeed = math.max(hum.WalkSpeed, 24)
	elseif unlock == "HighJump" and hum then
		hum.UseJumpPower = true
		hum.JumpPower = math.max(hum.JumpPower, 70)
	end
end

-- Unlocks last for the visit, so they come back after a respawn.
Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function()
		task.wait(1)
		for name in TRAILS do
			if plr:GetAttribute("Unlock_" .. name) then
				applyUnlock(plr, name)
			end
		end
		for _, name in { "StarSparkles", "NeonGlow", "SpeedyShoes", "HighJump" } do
			if plr:GetAttribute("Unlock_" .. name) then
				applyUnlock(plr, name)
			end
		end
	end)
end)

task.spawn(function()
	local n = 0
	task.wait(75) -- let new players look around first
	while true do
		n += 1
		local secret = Secrets.get(n)
		local openedAt = os.clock()
		local claimed: { [Player]: boolean } = {}
		ReplicatedStorage:SetAttribute("RadioSecretText", secret.text)
		ReplicatedStorage:SetAttribute("RadioSecretN", n)
		while Secrets.open(openedAt, os.clock()) do
			for _, plr in Players:GetPlayers() do
				local char = plr.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") and not claimed[plr] and Secrets.inRange(secret, root.Position.X, root.Position.Z) then
					claimed[plr] = true
					tickets(plr).Value += secret.tickets
					plr:SetAttribute("Unlock_" .. secret.unlock, true)
					applyUnlock(plr, secret.unlock)
					plr:SetAttribute("Coach", "You heard the radio! +" .. secret.tickets .. " tickets and " .. secret.unlockName .. " unlocked.")
				end
			end
			task.wait(1)
		end
		ReplicatedStorage:SetAttribute("RadioSecretText", "")
		task.wait(Secrets.EVERY - Secrets.WINDOW)
	end
end)
