-- Basketball.server.luau (build 123)
-- SHOOT HOOPS on the Manila court (owner: "play basketball in Manila courts"). Basketball is the
-- favourite sport in the Philippines. Tap PLAY at the court: you hold the ball, JUMP to shoot (the
-- jump button on a phone, Space on a computer). Closer shots go in more often; from behind the long
-- line a basket is worth 3. Robot-free: a friendly rebounder (a person) passes the ball back.
-- 60 seconds a round, tickets for points. Ball flight uses shared/BeachBall.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local BeachBall = require(Shared:WaitForChild("BeachBall"))
local WorldCities = require(Shared:WaitForChild("WorldCities"))
local PersonLook = require(script.Parent:WaitForChild("PersonLook"))

workspace:WaitForChild("GeniusAcademy", 60)
task.wait(2) -- after WorldCities.server has built the court

local GROUND = 2
local city = WorldCities.byId("manila")
if not city then
	return
end
local COURT = Vector3.new(city.center[1] + 30, GROUND, city.center[2] - 62)
local HOOP = COURT + Vector3.new(8.8, 7, 0) -- the hoop on the east end (WorldCities.server STYLE.manila)
local THREE = 13 -- studs from the hoop: the long line
local ROUND = 60
local smooth = Enum.Material.SmoothPlastic

local folder = Instance.new("Folder")
folder.Name = "ManilaBasketball"
folder.Parent = workspace

local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or smooth
	p.Parent = folder
	return p
end

-- the 3-point arc, painted as short dashes round the east hoop
for k = -6, 6 do
	local a = k / 6 * math.rad(80) + math.pi
	local p = HOOP + Vector3.new(math.cos(a) * THREE, 0, math.sin(a) * THREE)
	part("ThreeLine", Vector3.new(1.4, 0.06, 0.3), CFrame.new(Vector3.new(p.X, GROUND + 0.23, p.Z)) * CFrame.Angles(0, -a, 0), Color3.fromRGB(240, 240, 240))
end
-- the city's small hoop on this end is replaced by a bigger, friendlier rim and net
do
	local cities = workspace:FindFirstChild("WorldCities")
	local m = cities and cities:FindFirstChild("Manila")
	if m then
		for _, d in m:GetChildren() do
			if d:IsA("BasePart") and d.Name == "Hoop" and (d.CFrame.Position - HOOP).Magnitude < 2 then
				d.Transparency = 1
			end
		end
	end
end
-- a bigger, friendlier rim and net on the east hoop
local rim = part("Rim", Vector3.new(0.25, 2.6, 2.6), CFrame.new(HOOP) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(230, 100, 50), Enum.Material.Metal)
rim.Shape = Enum.PartType.Cylinder
local net = part("Net", Vector3.new(1.4, 2, 2.2), CFrame.new(HOOP - Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(245, 245, 245), Enum.Material.Fabric)
net.Shape = Enum.PartType.Cylinder
net.Transparency = 0.45

local ball = part("Basketball", Vector3.new(1.2, 1.2, 1.2), CFrame.new(COURT + Vector3.new(0, 0.8, 0)), Color3.fromRGB(220, 110, 40))
ball.Shape = Enum.PartType.Ball

local post = part("HoopsPost", Vector3.new(0.5, 6, 0.5), CFrame.new(COURT + Vector3.new(0, 3, -8.5)), Color3.fromRGB(60, 64, 70), Enum.Material.Metal)
post.CanCollide = true
local gui = Instance.new("BillboardGui")
gui.Size = UDim2.fromOffset(320, 60)
gui.StudsOffset = Vector3.new(0, 4.5, 0)
gui.MaxDistance = 90
gui.Parent = post
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Font = Enum.Font.FredokaOne
label.TextScaled = true
label.TextColor3 = Color3.fromRGB(255, 230, 160)
label.TextStrokeTransparency = 0.2
label.Text = "🏀 SHOOT HOOPS: tap PLAY, then JUMP to shoot!"
label.Parent = gui

-- the rebounder (a person) waits under the hoop
local friend = PersonLook.new(folder, { seed = 77, top = Color3.fromRGB(40, 70, 160), shorts = Color3.fromRGB(240, 240, 240), top_kind = "tank", hat = "none", name = "Paolo" })
local friendSpot = HOOP + Vector3.new(-2.5, 0, 2.5)
local function placeFriend(anim: string, t: number)
	local hip = Vector3.new(friendSpot.X, GROUND + PersonLook.HIP, friendSpot.Z)
	PersonLook.pose(friend, CFrame.lookAt(hip, Vector3.new(COURT.X, hip.Y, COURT.Z)), anim, t)
end
placeFriend("stand", 0)

local FACTS = {
	"Basketball was invented in 1891 by James Naismith, a teacher in the USA. The first hoops were peach baskets!",
	"The Philippines loves basketball. Its pro league, the PBA, started in 1975 and was the first pro basketball league in Asia.",
	"A shot from behind the long line is worth 3 points, inside it is worth 2, and a free throw is worth 1.",
	"The ball goes up and comes down in a curve called a parabola, the same shape a jump makes.",
}

type Game = { plr: Player, endsAt: number, score: number, shots: number, made: number, flying: boolean, held: boolean, coolUntil: number, shotFrom: number }
local game_: Game? = nil
local flight = BeachBall.new(ball.CFrame.Position, 60, 0.55, 2.5, 0.6)
local landAt = 0
local willScore = false

local function rootOf(plr: Player): BasePart?
	local char = plr.Character
	local r = char and char:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

local function finish(g: Game)
	game_ = nil
	local won = math.min(4, g.score // 6)
	if g.plr.Parent then
		local d = g.plr:FindFirstChild("AppData")
		local t = d and d:FindFirstChild("Tickets")
		if won > 0 and t and t:IsA("IntValue") then
			t.Value += won
		end
		g.plr:SetAttribute("GoText", nil)
		g.plr:SetAttribute("InRide", nil)
		g.plr:SetAttribute("Coach", "🏀 Time! " .. g.score .. " points, " .. g.made .. " of " .. g.shots .. " shots in" .. (if won > 0 then ", +" .. won .. " tickets!" else "!") .. " " .. FACTS[(g.shots % #FACTS) + 1])
	end
	label.Text = "🏀 Last round: " .. g.score .. " points. Tap PLAY!"
	ball.CFrame = CFrame.new(COURT + Vector3.new(0, 0.8, 0))
	placeFriend("stand", 0)
end

local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "PLAY"
prompt.ObjectText = "Shoot Hoops"
prompt.HoldDuration = 0
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = post
prompt.Triggered:Connect(function(plr)
	if game_ then
		plr:SetAttribute("Coach", "🏀 " .. game_.plr.DisplayName .. " is shooting. Your turn next!")
		return
	end
	game_ = { plr = plr, endsAt = os.clock() + ROUND, score = 0, shots = 0, made = 0, flying = false, held = true, coolUntil = os.clock() + 0.6, shotFrom = 0 }
	plr:SetAttribute("InRide", true)
	plr:SetAttribute("Coach", "🏀 SHOOT HOOPS! Face the hoop and JUMP to shoot. Close shots go in more often; behind the white line it's 3 points. 60 seconds!")
	label.Text = "🏀 " .. plr.DisplayName .. " is shooting!"
end)

local function shoot(g: Game, r: BasePart)
	g.held = false
	g.flying = true
	g.shots += 1
	local from = r.Position + Vector3.new(0, 3.2, 0)
	local dist = Vector3.new(HOOP.X - from.X, 0, HOOP.Z - from.Z).Magnitude
	g.shotFrom = dist
	-- the closer you are, the better your chance (and facing the hoop helps)
	local facing = r.CFrame.LookVector:Dot(Vector3.new(HOOP.X - from.X, 0, HOOP.Z - from.Z).Unit)
	local chance = math.clamp(0.95 - dist * 0.035, 0.25, 0.92) * (if facing > 0.3 then 1 else 0.5)
	willScore = math.random() < chance
	local target = HOOP + Vector3.new(0, 0.6, 0)
	if not willScore then
		local miss = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)
		target += (if miss.Magnitude > 0.01 then miss.Unit else Vector3.new(1, 0, 0)) * (1.3 + math.random() * 0.8)
	end
	flight.pos = from
	flight.vel = BeachBall.lob(from, target, flight.g, math.max(3, target.Y - from.Y + 3 + dist * 0.12))
	local _, t = BeachBall.landing(from, flight.vel, flight.g, target.Y)
	landAt = os.clock() + (t or 1)
end

RunService.Heartbeat:Connect(function(dt)
	local g = game_
	if not g then
		return
	end
	local now = os.clock()
	if not g.plr.Parent then
		finish(g)
		return
	end
	local r = rootOf(g.plr)
	local left = math.max(0, math.ceil(g.endsAt - now))
	g.plr:SetAttribute("GoText", "🏀 " .. g.score .. " points   " .. g.made .. "/" .. g.shots .. "   ⏱ " .. left .. " s")
	if now >= g.endsAt and not g.flying then
		finish(g)
		return
	end
	if g.held and r then
		-- the ball in your hands, above your head
		ball.CFrame = r.CFrame * CFrame.new(0, 3.2, -0.6)
		placeFriend("stand", now)
		if now > g.coolUntil and r.AssemblyLinearVelocity.Y > 12 then
			shoot(g, r)
		end
		return
	end
	if g.flying then
		BeachBall.step(flight, dt, GROUND + 0.2)
		ball.CFrame = CFrame.new(flight.pos)
		if now >= landAt then
			g.flying = false
			if willScore then
				local pts = if g.shotFrom >= THREE then 3 else 2
				g.score += pts
				g.made += 1
				g.plr:SetAttribute("FlashText", if pts == 3 then "🏀 THREE POINTER!" else "🏀 SWISH! +2")
				-- through the net and down to the rebounder
				flight.pos = HOOP - Vector3.new(0, 1.2, 0)
				flight.vel = Vector3.new(0, -4, 0)
			else
				g.plr:SetAttribute("FlashText", "🏀 Off the rim!")
				local bounce = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)
				flight.vel = Vector3.new(bounce.X * 14, 8, bounce.Z * 14)
			end
			g.coolUntil = now + 1.4 -- the ball bounces, then Paolo passes it back
		end
		return
	end
	-- loose ball: bounce a moment, then the rebounder catches it and passes it back to you
	BeachBall.step(flight, dt, GROUND + 0.2)
	ball.CFrame = CFrame.new(flight.pos)
	placeFriend("reach", now)
	if now >= g.coolUntil then
		g.held = true
		g.coolUntil = now + 0.5
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	if game_ and game_.plr == plr then
		finish(game_)
	end
end)
