-- DayNight.server.luau (build 81)
-- Day and night cycle (owner: Tomas wants day and night). A whole day takes about 14 minutes:
-- daytime runs at normal pace, the night goes by twice as fast so it never gets boring or too dark.
-- At night the street lamps glow brighter and the cars switch on their headlights.
-- Kids learn why: the coach explains the Earth's spin at sunset and sunrise.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local DAY_MINUTES = 10 -- real minutes for 6:00 to 19:00
local NIGHT_SPEEDUP = 3 -- build 89: nights were too long and too dark (play test) -- the night (19:00 to 6:00) runs this much faster than the day
local HOURS_PER_SECOND = 13 / (DAY_MINUTES * 60)

local function isNight(clock: number): boolean
	return clock >= 19 or clock < 6
end

-- Night must still be playable: lift the ambient light so roads and cars stay easy to see.
local DAY_OUT = Color3.fromRGB(118, 122, 134) -- build 125: matches Polish.atmosphere (cooler shade, more depth)
local NIGHT_OUT = Color3.fromRGB(120, 130, 175)
local DAY_AMB = Color3.fromRGB(70, 72, 82)
local NIGHT_AMB = Color3.fromRGB(105, 110, 150)

local function darkness(clock: number): number
	-- 0 in full day, 1 in full night, smooth through dusk (18-20) and dawn (5-7)
	if clock >= 7 and clock <= 18 then
		return 0
	elseif clock > 18 and clock < 20 then
		return (clock - 18) / 2
	elseif clock > 5 and clock < 7 then
		return (7 - clock) / 2
	end
	return 1
end

local lamps: { PointLight } = {}
local heads: { BasePart } = {}
local headlights: { SpotLight } = {}

local function scan()
	table.clear(lamps)
	table.clear(heads)
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "LampHead" then
			table.insert(heads, d)
			local glow = d:FindFirstChildWhichIsA("PointLight")
			if glow then
				table.insert(lamps, glow)
			end
		end
	end
	local cars = workspace:FindFirstChild("CityCars")
	if cars then
		for _, d in cars:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "LightBar" and not d:FindFirstChild("Headlight") then
				local spot = Instance.new("SpotLight")
				spot.Name = "Headlight"
				spot.Face = Enum.NormalId.Front
				spot.Angle = 70
				spot.Range = 40
				spot.Brightness = 3
				spot.Color = Color3.fromRGB(255, 244, 214)
				spot.Enabled = false
				spot.Parent = d
			end
		end
		table.clear(headlights)
		for _, d in cars:GetDescendants() do
			if d:IsA("SpotLight") and d.Name == "Headlight" then
				table.insert(headlights, d)
			end
		end
	end
end

local function apply(clock: number)
	local k = darkness(clock)
	Lighting.OutdoorAmbient = DAY_OUT:Lerp(NIGHT_OUT, k)
	Lighting.Ambient = DAY_AMB:Lerp(NIGHT_AMB, k)
	Lighting.Brightness = 2 - k * 0.4
	local night = k > 0.5
	for _, glow in lamps do
		glow.Brightness = 0.8 + k * 2.6
		glow.Range = 22 + k * 14
	end
	for _, head in heads do
		head.Transparency = if night then 0 else 0.1
	end
	for _, spot in headlights do
		spot.Enabled = night
	end
end

local function sayAll(text: string)
	for _, plr in Players:GetPlayers() do
		if not plr:GetAttribute("OnJob") then
			plr:SetAttribute("Coach", text)
		end
	end
end

task.spawn(function()
	task.wait(3) -- let the town and the cars build first
	scan()
	local wasNight = isNight(Lighting.ClockTime)
	local rescanIn = 30
	local last = os.clock()
	while true do
		task.wait(0.5)
		local now = os.clock()
		local dt = now - last
		last = now
		local clock = Lighting.ClockTime
		local rate = HOURS_PER_SECOND * (if isNight(clock) then NIGHT_SPEEDUP else 1)
		clock = (clock + rate * dt) % 24
		Lighting.ClockTime = clock
		apply(clock)
		local night = isNight(clock)
		if night ~= wasNight then
			wasNight = night
			if night then
				sayAll("🌙 Night is falling. The Earth spins once every 24 hours, and now our side faces away from the Sun. Street lamps and headlights are on!")
			else
				sayAll("☀️ Good morning! Our side of the Earth has spun round to face the Sun again.")
			end
		end
		rescanIn -= dt
		if rescanIn <= 0 then
			rescanIn = 30
			scan()
		end
	end
end)
