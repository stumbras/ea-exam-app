-- WorldCities.server.luau (build 116)
-- MANILA, LONDON and CAPE TOWN (owner: "add one Asian city - Manila!", "add London and pick one
-- African city, as realistic as possible"). Each is an island out at sea with a main avenue, cross
-- streets, buildings in the city's own style, people walking the pavements, and 8 landmarks to
-- discover (built by Landmarks.server from shared/Landmarks). You get there by plane: the WORLD
-- AIRPORT desk near the plaza in Genius Town, and a desk in every city flies you on or home.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local WorldCities = require(Shared:WaitForChild("WorldCities"))
local Landmarks = require(Shared:WaitForChild("Landmarks"))
local Polish = require(script.Parent:WaitForChild("Polish"))
local PersonLook = require(script.Parent:WaitForChild("PersonLook"))
local Teleport = require(script.Parent:WaitForChild("Teleport"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent

workspace:WaitForChild("GeniusAcademy", 60)

local GROUND = 2
local terrain = workspace.Terrain
local smooth = Enum.Material.SmoothPlastic
local root = Instance.new("Folder")
root.Name = "WorldCities"
root.Parent = workspace

local function C(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, solid: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid ~= false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or smooth
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function words(p: BasePart, text: string, color: Color3, bg: Color3)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(600, 150)
		gui.Parent = p
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundColor3 = bg
		l.TextColor3 = color
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.Text = text
		l.Parent = gui
	end
end

-- ---------- city buildings, in each city's style ----------
local function tower(f: Instance, x: number, z: number, w: number, d: number, h: number, glass: Color3, frame: Color3)
	part(f, "Tower", Vector3.new(w, h, d), CFrame.new(x, GROUND + h / 2, z), glass, Enum.Material.Glass)
	for y = 6, h - 2, 6 do
		part(f, "Floor", Vector3.new(w + 0.2, 0.5, d + 0.2), CFrame.new(x, GROUND + y, z), frame, Enum.Material.Concrete, false)
	end
	part(f, "TowerTop", Vector3.new(w + 0.4, 1, d + 0.4), CFrame.new(x, GROUND + h + 0.5, z), frame, Enum.Material.Concrete)
end
local function rowHouses(f: Instance, x: number, z: number, n: number, cols: { Color3 }, roof: Color3, material: Enum.Material, gable: boolean)
	for k = 1, n do
		local hx = x + (k - (n + 1) / 2) * 6.2
		local h = 9 + (k % 2) * 2
		local col = cols[(k - 1) % #cols + 1]
		part(f, "House", Vector3.new(6, h, 10), CFrame.new(hx, GROUND + h / 2, z), col, material)
		part(f, "Door", Vector3.new(1.6, 3, 0.2), CFrame.new(hx, GROUND + 1.5, z - 5.05), C(60, 44, 34), Enum.Material.Wood, false)
		for _, wy in { 5, 8 } do
			if wy < h - 1 then
				part(f, "Window", Vector3.new(1.6, 1.6, 0.15), CFrame.new(hx + 1.6, GROUND + wy, z - 5.05), C(200, 220, 230), Enum.Material.Glass, false)
				part(f, "Window", Vector3.new(1.6, 1.6, 0.15), CFrame.new(hx - 1.6, GROUND + wy, z - 5.05), C(200, 220, 230), Enum.Material.Glass, false)
			end
		end
		if gable then
			-- Cape Dutch / London-style curved or pointed gable over the door
			part(f, "Gable", Vector3.new(3, 2.4, 0.6), CFrame.new(hx, GROUND + h + 1.2, z - 4.7), col, material)
		end
		part(f, "Roof", Vector3.new(6.2, 0.8, 10.4), CFrame.new(hx, GROUND + h + 0.4, z), roof, Enum.Material.Slate)
	end
end
local function palm(f: Instance, x: number, z: number)
	part(f, "PalmTrunk", Vector3.new(1, 12, 1), CFrame.new(x, GROUND + 6, z) * CFrame.Angles(0, 0, math.rad(6)), C(140, 110, 80), Enum.Material.Wood)
	for k = 0, 5 do
		part(f, "PalmFrond", Vector3.new(1.4, 0.2, 6), CFrame.new(x + 0.6, GROUND + 12, z) * CFrame.Angles(0, k * math.pi / 3, 0) * CFrame.Angles(math.rad(-22), 0, 0) * CFrame.new(0, -0.6, -2.8), C(70, 120, 60), Enum.Material.Grass, false)
	end
end

local STYLE = {}
STYLE.manila = function(f: Instance, cx: number, cz: number)
	-- Makati-style glass towers behind the avenue, colourful low shops in front of them
	local glass = { C(90, 140, 150), C(110, 150, 170), C(80, 120, 140), C(130, 160, 150) }
	for k, x in { -84, -30, 30, 84 } do
		tower(f, cx + x, cz + 62, 18, 16, 34 + (k % 3) * 14, glass[k], C(220, 220, 214))
	end
	rowHouses(f, cx - 84, cz - 62, 3, { C(236, 160, 90), C(120, 190, 170), C(240, 210, 110) }, C(150, 70, 50), Enum.Material.Concrete, false)
	rowHouses(f, cx - 30, cz - 62, 3, { C(220, 120, 120), C(130, 170, 220), C(240, 180, 120) }, C(150, 70, 50), Enum.Material.Concrete, false)
	rowHouses(f, cx + 84, cz - 62, 3, { C(170, 210, 130), C(230, 140, 170), C(240, 210, 110) }, C(150, 70, 50), Enum.Material.Concrete, false)
	-- a basketball court (Filipinos love basketball)
	local court = Vector3.new(cx + 30, GROUND, cz - 62)
	part(f, "Court", Vector3.new(22, 0.2, 14), CFrame.new(court + Vector3.new(0, 0.1, 0)), C(80, 120, 160), Enum.Material.Concrete, false)
	for _, x in { -10, 10 } do
		part(f, "HoopPole", Vector3.new(0.5, 8, 0.5), CFrame.new(court + Vector3.new(x, 4, 0)), C(220, 220, 220), Enum.Material.Metal)
		part(f, "Backboard", Vector3.new(0.3, 2.4, 3.6), CFrame.new(court + Vector3.new(x * 0.95, 8, 0)), C(240, 240, 240))
		local hoop = part(f, "Hoop", Vector3.new(0.2, 1.6, 1.6), CFrame.new(court + Vector3.new(x * 0.88, 7, 0)) * CFrame.Angles(0, 0, math.rad(90)), C(230, 100, 50), Enum.Material.Metal, false)
		hoop.Shape = Enum.PartType.Cylinder
	end
	for _, p in { { -108, 40 }, { -108, -40 }, { 108, 40 }, { 108, -40 }, { 0, 84 }, { -60, 84 }, { 60, 84 } } do
		palm(f, cx + p[1], cz + p[2])
	end
end
STYLE.london = function(f: Instance, cx: number, cz: number)
	-- brick terraces, white stucco houses, a tall glass shard and a domed cathedral
	rowHouses(f, cx - 84, cz + 60, 3, { C(150, 80, 60), C(160, 90, 70), C(140, 76, 58) }, C(70, 70, 76), Enum.Material.Brick, false)
	rowHouses(f, cx - 30, cz + 60, 3, { C(236, 232, 222), C(240, 236, 228) }, C(70, 70, 76), Enum.Material.Concrete, false)
	tower(f, cx + 30, cz + 62, 14, 14, 62, C(150, 170, 190), C(190, 196, 204))
	part(f, "ShardTip", Vector3.new(6, 16, 6), CFrame.new(cx + 30, GROUND + 71, cz + 62), C(150, 170, 190), Enum.Material.Glass)
	part(f, "Cathedral", Vector3.new(20, 14, 16), CFrame.new(cx + 84, GROUND + 7, cz + 62), C(214, 206, 186), Enum.Material.Limestone)
	local dome = part(f, "Dome", Vector3.new(12, 12, 12), CFrame.new(cx + 84, GROUND + 18, cz + 62), C(140, 160, 160), Enum.Material.Slate)
	dome.Shape = Enum.PartType.Ball
	part(f, "Lantern", Vector3.new(2, 4, 2), CFrame.new(cx + 84, GROUND + 26, cz + 62), C(214, 206, 186), Enum.Material.Limestone)
	for k, x in { -84, -30, 30, 84 } do
		rowHouses(f, cx + x, cz - 62, 3, if k % 2 == 0 then { C(150, 80, 60), C(170, 100, 80), C(140, 76, 58) } else { C(236, 232, 222), C(240, 236, 228), C(230, 226, 214) }, C(70, 70, 76), if k % 2 == 0 then Enum.Material.Brick else Enum.Material.Concrete, false)
	end
	-- the River Thames along the south edge, with a stone embankment
	part(f, "Thames", Vector3.new(230, 0.3, 10), CFrame.new(cx, GROUND + 0.05, cz - 82), C(70, 100, 110), Enum.Material.Glass, false).Transparency = 0.15
	part(f, "Embankment", Vector3.new(230, 1.2, 1), CFrame.new(cx, GROUND + 0.6, cz - 76.5), C(180, 170, 150), Enum.Material.Granite)
	for _, p in { { -108, 40 }, { 108, 40 }, { -108, -40 }, { 108, -40 } } do
		Polish.tree(Vector3.new(cx + p[1], 0, cz + p[2]), f, 0.9)
	end
end
STYLE.capetown = function(f: Instance, cx: number, cz: number)
	-- Table Mountain fills the back of the city; white Cape Dutch houses and a harbour clock tower in front
	local back = cz + 72
	part(f, "TableMountainBack", Vector3.new(220, 40, 26), CFrame.new(cx, GROUND + 18, back + 4), C(120, 116, 106), Enum.Material.Slate)
	part(f, "MountainTop", Vector3.new(200, 1, 22), CFrame.new(cx, GROUND + 38.5, back + 4), C(140, 136, 124), Enum.Material.Slate)
	part(f, "MountainFoot", Vector3.new(230, 10, 16), CFrame.new(cx, GROUND + 4, back - 10), C(100, 120, 80), Enum.Material.Grass)
	part(f, "Tablecloth", Vector3.new(190, 3, 20), CFrame.new(cx, GROUND + 40.5, back + 4), C(250, 250, 252), smooth, false).Transparency = 0.3
	rowHouses(f, cx - 84, cz - 62, 3, { C(244, 242, 236) }, C(60, 60, 64), Enum.Material.Concrete, true)
	rowHouses(f, cx - 30, cz - 62, 3, { C(244, 242, 236), C(236, 220, 190) }, C(60, 60, 64), Enum.Material.Concrete, true)
	rowHouses(f, cx + 84, cz - 62, 3, { C(236, 220, 190), C(244, 242, 236) }, C(60, 60, 64), Enum.Material.Concrete, true)
	local ct = Vector3.new(cx + 30, GROUND, cz - 62)
	part(f, "ClockTower", Vector3.new(5, 16, 5), CFrame.new(ct + Vector3.new(0, 8, 0)), C(200, 70, 60), Enum.Material.Brick)
	part(f, "ClockRoof", Vector3.new(6, 3, 6), CFrame.new(ct + Vector3.new(0, 17.5, 0)), C(60, 60, 64), Enum.Material.Slate)
	for _, p in { { -108, 40 }, { 108, 40 }, { -108, -40 }, { 108, -40 } } do
		palm(f, cx + p[1], cz + p[2])
	end
end

-- ---------- the cities ----------
type Walker = { person: any, x0: number, x1: number, z: number, x: number, dir: number, speed: number }
local walkers: { Walker } = {}
local desks: { [string]: BasePart } = {}
for _, city in WorldCities.LIST do
	local cx, cz = city.center[1], city.center[2]
	local sx, sz = city.size[1], city.size[2]
	local f = Instance.new("Folder")
	f.Name = city.name
	f.Parent = root
	terrain:FillBlock(CFrame.new(cx, -22, cz), Vector3.new(sx + 50, 20, sz + 50), Enum.Material.Sand)
	terrain:FillBlock(CFrame.new(cx, -8, cz), Vector3.new(sx, 16, sz), Enum.Material.Grass)
	local roads = Instance.new("Folder")
	roads.Name = "CityRoads"
	roads.Parent = f
	Polish.path(Vector3.new(cx - sx / 2 + 4, 0, cz), Vector3.new(cx + sx / 2 - 4, 0, cz), roads, 11)
	for _, x in { -60, 0, 60 } do
		Polish.path(Vector3.new(cx + x, 0, cz - 9), Vector3.new(cx + x, 0, cz - sz / 2 + 18), roads, 11)
		Polish.path(Vector3.new(cx + x, 0, cz + 9), Vector3.new(cx + x, 0, cz + (if city.id == "capetown" then 50 else sz / 2 - 18)), roads, 11)
	end
	-- pavements on both sides of the avenue
	for _, z in { -10.5, 10.5 } do
		part(f, "Pavement", Vector3.new(sx - 8, 0.25, 4), CFrame.new(cx, GROUND + 0.12, cz + z), C(180, 176, 168), Enum.Material.Concrete, false)
	end
	local style = STYLE[city.id]
	if style then
		style(f, cx, cz)
	end
	-- welcome arch
	local ax, az = WorldCities.arrival(city.id)
	for _, z in { -9, 9 } do
		part(f, "ArchPost", Vector3.new(1, 12, 1), CFrame.new(ax + 8, GROUND + 6, az + z), C(220, 214, 200), Enum.Material.Concrete)
	end
	local arch = part(f, "WelcomeArch", Vector3.new(1, 3, 20), CFrame.new(ax + 8, GROUND + 13, az), C(30, 60, 90))
	words(arch, city.flag .. " WELCOME TO " .. string.upper(city.name) .. " " .. city.flag, C(255, 230, 160), C(30, 60, 90))
	-- airport desk beside the arrival spot
	local desk = part(f, "AirportDesk", Vector3.new(6, 3, 2), CFrame.new(ax, GROUND + 1.5, az + 14), C(70, 120, 190))
	local deskSign = part(f, "AirportSign", Vector3.new(8, 2, 0.4), CFrame.new(ax, GROUND + 6, az + 15.2), C(30, 60, 90), smooth, false)
	words(deskSign, "✈️ AIRPORT", C(255, 255, 255), C(30, 60, 90))
	desks[city.id] = desk
	-- people on the pavements
	for k = 1, 9 do
		local z = cz + (if k % 2 == 0 then 10.5 else -10.5)
		local p = PersonLook.new(f, { seed = k * 13 + #city.id * 7 })
		p.model.Name = "CityPerson"
		local x0, x1 = cx - sx / 2 + 14, cx + sx / 2 - 14
		table.insert(walkers, { person = p, x0 = x0, x1 = x1, z = z, x = x0 + (x1 - x0) * ((k * 0.37) % 1), dir = if k % 3 == 0 then -1 else 1, speed = 3.4 + (k % 3) * 0.5 })
	end
end

-- Genius Town desk: open spot near the plaza (simulator)
do
	local at = Vector3.new(-24, GROUND, -4) -- build 122: was beside the Today's Quest board (Mac)
	local f = Instance.new("Folder")
	f.Name = "WorldAirport"
	f.Parent = root
	local desk = part(f, "AirportDesk", Vector3.new(6, 3, 2), CFrame.new(at + Vector3.new(0, 1.5, 0)), C(70, 120, 190))
	local sign = part(f, "AirportSign", Vector3.new(9, 2.4, 0.4), CFrame.new(at + Vector3.new(0, 6.5, 1.2)), C(30, 60, 90), smooth, false)
	words(sign, "✈️ WORLD AIRPORT", C(255, 255, 255), C(30, 60, 90))
	for _, x in { -4, 4 } do
		part(f, "SignPost", Vector3.new(0.4, 6, 0.4), CFrame.new(at + Vector3.new(x, 3, 1.2)), C(60, 60, 64), Enum.Material.Metal)
	end
	desks.home = desk
end

local function openDesk(plr: Player, here: string)
	local items = {}
	for _, city in WorldCities.LIST do
		if city.id ~= here then
			table.insert(items, { label = "✈️ Fly to " .. city.flag .. " " .. city.name .. " (" .. city.fly .. " hours in a real plane)", action = "fly:" .. city.id })
		end
	end
	if here ~= "home" then
		table.insert(items, { label = "🏠 Fly home to Genius Town", action = "fly:home" })
	end
	openEv:FireClient(plr, { kind = "menu", title = "✈️ World Airport", body = "Where do you want to go? Discover 8 real places in every city!", items = items })
end
for id, desk in desks do
	local p = Instance.new("ProximityPrompt")
	p.ActionText = "Fly"
	p.ObjectText = "World Airport"
	p.HoldDuration = 0
	p.MaxActivationDistance = 10
	p.RequiresLineOfSight = false
	p.Parent = desk
	p.Triggered:Connect(function(plr)
		openDesk(plr, id)
	end)
end

local flying: { [Player]: boolean } = {}
press.OnServerEvent:Connect(function(plr, action)
	if type(action) ~= "string" or string.sub(action, 1, 4) ~= "fly:" or flying[plr] then
		return
	end
	local dest = string.sub(action, 5)
	local x, z
	local city = WorldCities.byId(dest)
	if city then
		x, z = WorldCities.arrival(dest)
	elseif dest == "home" then
		x, z = -24, -12
	else
		return
	end
	flying[plr] = true
	plr:SetAttribute("FlashText", "✈️ Taking off" .. (if city then " for " .. city.name else " for home") .. "...")
	task.delay(1.6, function()
		flying[plr] = nil
		if not plr.Parent then
			return
		end
		Teleport.place(plr, CFrame.new(x, GROUND + 3, z) * CFrame.Angles(0, math.rad(-90), 0))
		if city then
			plr:SetAttribute("Stamp_" .. city.id, true)
			-- build 122 (Mac: GPS abroad still pointed at the Car Park across the sea): lead to this city's
			-- nearest place not found yet, and clear the town objective
			plr:SetAttribute("GoTo", nil)
			local best, bestD = nil, math.huge
			for _, l in Landmarks.inRegion(city.id) do
				if not plr:GetAttribute("Stamp_lm_" .. l.id) then
					local dd = ((l.x :: number) - x) ^ 2 + ((l.z :: number) - z) ^ 2
					if dd < bestD then
						best, bestD = l, dd
					end
				end
			end
			if best then
				plr:SetAttribute("PlanTo", Vector3.new(best.x :: number, GROUND, best.z :: number))
				plr:SetAttribute("PlanText", "📍 Next: " .. best.title)
			end
			plr:SetAttribute("Coach", city.flag .. " Welcome to " .. city.name .. "! " .. city.fact .. " Walk along the avenue and find all 8 📍 places.")
			plr:SetAttribute("FlashText", city.flag .. " " .. city.name)
		else
			plr:SetAttribute("Coach", "🏠 Welcome home to Genius Town!")
		end
	end)
end)
Players.PlayerRemoving:Connect(function(plr)
	flying[plr] = nil
end)

-- people stroll the pavements
local last = os.clock()
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	local dt = now - last
	if dt < 0.1 then
		return
	end
	last = now
	for _, w in walkers do
		w.x += w.dir * w.speed * dt
		if w.x > w.x1 or w.x < w.x0 then
			w.dir = -w.dir
			w.x = math.clamp(w.x, w.x0, w.x1)
		end
		local hip = Vector3.new(w.x, GROUND + PersonLook.HIP, w.z)
		PersonLook.pose(w.person, CFrame.lookAt(hip, hip + Vector3.new(w.dir, 0, 0)), "walk", now + w.speed)
	end
end)
