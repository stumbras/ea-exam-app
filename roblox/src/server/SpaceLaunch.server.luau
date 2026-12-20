-- SpaceLaunch.server.luau (build 80)
-- The rocket at the Space Explorer site really launches now (owner: rockets did not work; the
-- old RocketLaunch.server.luau is a module nobody could require). Walk up and tap "Ride the
-- rocket": countdown, flames, you ride it up into space, learn why rockets rise, then land back
-- on the pad. One rider at a time; everyone can watch. Kid-safe, nothing can hurt you.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local zones = workspace:WaitForChild("ActivityZones", 30)
local zone = zones and zones:WaitForChild("SpaceExplorer", 30)
local body = zone and zone:WaitForChild("RocketBody", 30)
local nose = zone and zone:FindFirstChild("Nose")
if not (body and body:IsA("BasePart")) then
	warn("SpaceLaunch: no rocket found")
	return
end

local HEIGHT = 320 -- studs climbed
local CLIMB = 8 -- seconds to the top
local HOLD = 5 -- seconds in space
local bodyHome = body.CFrame
local noseHome = if nose and nose:IsA("BasePart") then nose.CFrame else nil
local busy = false
local paid: { [Player]: number } = {}

local FACTS = {
	"A rocket goes up because its thrust (the push of the engines) is bigger than its weight.",
	"On the Moon you would weigh only 1/6 of what you weigh on Earth.",
	"Space starts about 62 miles (100 km) up. There is no air there to breathe.",
	"Rockets carry their own oxygen, because there is no air in space to burn fuel with.",
	"From space the sky looks black, because there is no air to scatter the sunlight.",
}
local factAt = 0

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

-- Flames under the rocket, off until launch.
local flameAtt = Instance.new("Attachment")
flameAtt.Position = Vector3.new(0, -body.Size.Y / 2, 0)
flameAtt.Parent = body
local flames = Instance.new("ParticleEmitter")
flames.EmissionDirection = Enum.NormalId.Bottom
flames.Color = ColorSequence.new(Color3.fromRGB(253, 224, 71), Color3.fromRGB(249, 115, 22))
flames.LightEmission = 1
flames.Size = NumberSequence.new(3, 0)
flames.Lifetime = NumberRange.new(0.4, 0.8)
flames.Speed = NumberRange.new(25, 40)
flames.SpreadAngle = Vector2.new(15, 15)
flames.Rate = 150
flames.Enabled = false
flames.Parent = flameAtt
local smoke = Instance.new("ParticleEmitter")
smoke.EmissionDirection = Enum.NormalId.Bottom
smoke.Color = ColorSequence.new(Color3.fromRGB(226, 232, 240))
smoke.Transparency = NumberSequence.new(0.3, 1)
smoke.Size = NumberSequence.new(4, 12)
smoke.Lifetime = NumberRange.new(1.5, 3)
smoke.Speed = NumberRange.new(8, 16)
smoke.SpreadAngle = Vector2.new(60, 60)
smoke.Rate = 40
smoke.Enabled = false
smoke.Parent = flameAtt

local function place(lift: number)
	local up = CFrame.new(0, lift, 0)
	body.CFrame = up * bodyHome
	if nose and noseHome then
		(nose :: BasePart).CFrame = up * noseHome
	end
end

local function say(plr: Player, text: string)
	if plr.Parent then
		plr:SetAttribute("Coach", text)
	end
end

local function ride(plr: Player)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root and root:IsA("BasePart")) or hum.Health <= 0 then
		return
	end
	busy = true
	if hum.Sit then
		hum.Sit = false
		task.wait(0.2)
	end
	-- Strap in on the side of the rocket, facing out so the camera sees the ground drop away.
	hum.PlatformStand = true
	root.CFrame = body.CFrame * CFrame.new(0, 2, -4.5)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = body
	weld.Part1 = root
	weld.Parent = body
	plr:SetAttribute("OnJob", true)
	plr:SetAttribute("GoText", "🚀 Rocket launch! Hold on!")
	for n = 3, 1, -1 do
		say(plr, "🚀 Launch in " .. n .. "...")
		if n == 2 then
			smoke.Enabled = true
		end
		task.wait(1)
	end
	flames.Enabled = true
	say(plr, "🚀 LIFT OFF! Thrust is bigger than weight, so up we go!")
	local t = 0
	while t < CLIMB and weld.Parent and plr.Parent do
		t += RunService.Heartbeat:Wait()
		local f = math.min(1, t / CLIMB)
		place(HEIGHT * f * f) -- speeds up like a real rocket
	end
	smoke.Enabled = false
	flames.Enabled = false
	factAt += 1
	local now = os.clock()
	local fresh = (paid[plr] or 0) < now
	if fresh then
		paid[plr] = now + 180
		tickets(plr).Value += 2
	end
	say(plr, "🌍 You are in SPACE!" .. (if fresh then " +2 tickets. " else " ") .. FACTS[(factAt - 1) % #FACTS + 1])
	task.wait(HOLD)
	-- Back to Earth: unstrap and land softly beside the pad, then the rocket resets.
	weld:Destroy()
	if root.Parent then
		root.CFrame = CFrame.new(bodyHome.Position.X, 5, bodyHome.Position.Z - 18) -- build 89: on the ground, not in the air
		root.AssemblyLinearVelocity = Vector3.zero
	end
	if hum.Parent then
		hum.PlatformStand = false
	end
	plr:SetAttribute("OnJob", false)
	plr:SetAttribute("GoText", nil)
	task.wait(0.8)
	say(plr, "Welcome back to Earth! Tap the rocket to fly again.")
	place(0)
	task.wait(2)
	busy = false
end

local prompt = Instance.new("ProximityPrompt")
prompt.Name = "RidePrompt"
prompt.ActionText = "Ride the rocket"
prompt.ObjectText = "Rocket"
prompt.HoldDuration = 0
prompt.MaxActivationDistance = 18
prompt.RequiresLineOfSight = false
prompt.Parent = body
prompt.Triggered:Connect(function(plr)
	if busy then
		say(plr, "The rocket is flying right now. Watch it go, then it's your turn!")
		return
	end
	if plr:GetAttribute("OnJob") then
		say(plr, "Finish your job first, then ride the rocket.")
		return
	end
	task.spawn(function()
		local ok, err = pcall(ride, plr)
		if not ok then
			warn("SpaceLaunch: " .. tostring(err))
			flames.Enabled = false
			smoke.Enabled = false
			place(0)
			plr:SetAttribute("OnJob", false)
			busy = false
		end
	end)
end)

Players.PlayerRemoving:Connect(function(plr)
	paid[plr] = nil
end)
