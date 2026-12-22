-- Passport.server.luau (build 88)
-- TRAVEL PASSPORT: get a stamp the first time you reach each region of the big map. Each stamp
-- teaches real geography (state capital, nickname, a fact). All stamps = World Traveler bonus.
-- Open it from the Phone (GPS.client.luau sends "passport"). Saved as Stamp_<id> by Main.server.luau.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent

type Region = { id: string, name: string, inside: (Vector3) -> boolean, fact: string }
local function box(x0: number, x1: number, z0: number, z1: number): (Vector3) -> boolean
	return function(p: Vector3)
		return p.X > x0 and p.X < x1 and p.Z > z0 and p.Z < z1
	end
end
local REGIONS: { Region } = {
	{
		id = "town", name = "🧠 Genius Town",
		inside = function(p)
			return Vector2.new(p.X, p.Z).Magnitude < 185
		end,
		fact = "Your home town! Every town has a plan: streets, homes, shops, a bank, a hospital and a police station.",
	},
	{ id = "florida", name = "🌴 Florida", inside = box(-210, 210, -690, -430), fact = "Florida: capital Tallahassee, nickname the Sunshine State. It is a peninsula: water on three sides." },
	{ id = "california", name = "🌉 California", inside = box(-295, 125, 430, 690), fact = "California: capital Sacramento, nickname the Golden State. More people live there than in any other state, about 39 million." },
	{ id = "colorado", name = "⛰️ Colorado", inside = box(-760, -200, -150, 270), fact = "Colorado: capital Denver, the Mile High City, 5,280 feet up. Nickname the Centennial State: it joined the USA in 1876, 100 years after 1776." },
	{ id = "newyork", name = "🗽 New York", inside = box(-760, -400, 300, 770), fact = "New York: the capital is Albany, not New York City! Nickname the Empire State." },
	-- build 116: world cities (reached by plane from the World Airport desk)
	{ id = "manila", name = "🇵🇭 Manila", inside = box(530, 770, 285, 475), fact = "Manila is the capital of the Philippines, a country of more than 7,000 islands." },
	{ id = "london", name = "🇬🇧 London", inside = box(740, 980, -95, 95), fact = "London is the capital of the United Kingdom. The River Thames flows through it." },
	{ id = "capetown", name = "🇿🇦 Cape Town", inside = box(600, 840, -695, -505), fact = "Cape Town is in South Africa, under flat-topped Table Mountain." },
	{
		id = "island", name = "🏝️ Tropical Island",
		inside = function(p)
			return (Vector2.new(p.X, p.Z) - Vector2.new(535, 0)).Magnitude < 72
		end,
		fact = "Islands like this are often made by volcanoes. Hawaii is the only US state made only of islands. Its capital is Honolulu.",
	},
}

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

local function count(plr: Player): number
	local n = 0
	for _, r in REGIONS do
		if plr:GetAttribute("Stamp_" .. r.id) == true then
			n += 1
		end
	end
	return n
end

local function showPassport(plr: Player)
	local lines = {}
	for _, r in REGIONS do
		local got = plr:GetAttribute("Stamp_" .. r.id) == true
		table.insert(lines, (if got then "✅ " else "⬜ ") .. r.name)
	end
	local n = count(plr)
	openEv:FireClient(plr, {
		kind = "read",
		title = "🛂 My Passport  " .. n .. " / " .. #REGIONS,
		body = table.concat(lines, "\n") .. "\n\n" .. (if n >= #REGIONS then "🌎 WORLD TRAVELER! You visited every region." else "Visit the rest! Use the 🚇 subway or drive over the bridges."),
	})
end

press.OnServerEvent:Connect(function(plr, action)
	if action == "passport" then
		showPassport(plr)
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		for _, plr in Players:GetPlayers() do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				for _, r in REGIONS do
					local key = "Stamp_" .. r.id
					if plr:GetAttribute(key) ~= true and r.inside(root.Position) then
						plr:SetAttribute(key, true)
						tickets(plr).Value += 2
						local n = count(plr)
						if n >= #REGIONS then
							tickets(plr).Value += 10
							plr:SetAttribute("Coach", "🛂 NEW STAMP: " .. r.name .. "! You have ALL " .. #REGIONS .. " stamps: WORLD TRAVELER! +12 tickets. " .. r.fact)
						else
							plr:SetAttribute("Coach", "🛂 NEW STAMP: " .. r.name .. "! +2 tickets. " .. n .. " of " .. #REGIONS .. " stamps. " .. r.fact)
						end
						break
					end
				end
			end
		end
	end
end)
