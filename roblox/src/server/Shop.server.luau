-- Shop.server.luau (build 87)
-- TICKET SHOP in Genius Town: tickets finally buy fun things (owner: keep pushing super updates).
--   Car paints (shown on any city car you drive), neon underglow, a sparkle trail,
--   and robot pets that follow you around.
-- Learning: every purchase shows the money maths (tickets - price = what is left), and items you
-- cannot afford yet show how many more tickets you need (saving for a goal).
-- Saved by Main.server.luau: Owned_<id> attributes and Equip_Paint / Equip_Pet / Equip_Glow / Equip_Trail.
-- No Robux, nothing real to buy: tickets are earned by playing and learning.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local press = remotes:WaitForChild("ScreenPress") :: RemoteEvent
local openEv = remotes:WaitForChild("ActivityOpen") :: RemoteEvent

local GROUND = 2
local smooth = Enum.Material.SmoothPlastic
local SHOP_AT = Vector3.new(22, GROUND, -22)

local folder = Instance.new("Folder")
folder.Name = "TicketShop"
folder.Parent = workspace

type Item = { id: string, kind: string, name: string, price: number, color: Color3? }
local ITEMS: { Item } = {
	{ id = "paint_red", kind = "paint", name = "🎨 Fire Red paint", price = 10, color = Color3.fromRGB(220, 38, 38) },
	{ id = "paint_blue", kind = "paint", name = "🎨 Ocean Blue paint", price = 10, color = Color3.fromRGB(37, 99, 235) },
	{ id = "paint_lime", kind = "paint", name = "🎨 Lime Green paint", price = 15, color = Color3.fromRGB(132, 204, 22) },
	{ id = "paint_black", kind = "paint", name = "🎨 Midnight Black paint", price = 20, color = Color3.fromRGB(15, 23, 42) },
	{ id = "paint_gold", kind = "paint", name = "🎨 GOLD paint", price = 40, color = Color3.fromRGB(234, 179, 8) },
	{ id = "paint_rainbow", kind = "paint", name = "🌈 RAINBOW paint", price = 60 },
	{ id = "glow", kind = "glow", name = "💡 Neon underglow", price = 25 },
	{ id = "trail", kind = "trail", name = "✨ Sparkle trail", price = 20 },
	{ id = "pet_pup", kind = "pet", name = "🐶 Robo-Pup pet", price = 30 },
	{ id = "pet_drone", kind = "pet", name = "🛸 Mini Drone pet", price = 40 },
	{ id = "pet_cat", kind = "pet", name = "🐱 Space Cat pet", price = 50 },
}
local function item(id: string): Item?
	for _, it in ITEMS do
		if it.id == id then
			return it
		end
	end
	return nil
end

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, solid: boolean): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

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

local function equipped(plr: Player, it: Item): boolean
	if it.kind == "paint" then
		return plr:GetAttribute("Equip_Paint") == it.id
	elseif it.kind == "pet" then
		return plr:GetAttribute("Equip_Pet") == it.id
	elseif it.kind == "glow" then
		return plr:GetAttribute("Equip_Glow") == true
	end
	return plr:GetAttribute("Equip_Trail") == true
end

local function openShop(plr: Player)
	local have = tickets(plr).Value
	local items = {}
	for _, it in ITEMS do
		local label2
		if plr:GetAttribute("Owned_" .. it.id) == true then
			label2 = (if equipped(plr, it) then "⭐ Using: " else "✅ Use: ") .. it.name
		elseif have >= it.price then
			label2 = it.name .. "  ·  " .. it.price .. " 🎟"
		else
			label2 = it.name .. "  ·  " .. it.price .. " 🎟 (need " .. (it.price - have) .. " more)"
		end
		table.insert(items, { label = label2, action = "shop:" .. it.id })
	end
	openEv:FireClient(plr, {
		kind = "menu",
		title = "🛍️ Ticket Shop",
		body = "You have " .. have .. " tickets. Earn more by playing missions and answering questions!",
		items = items,
	})
end

-- ---------- The shop building ----------
do
	part(folder, "ShopFloor", Vector3.new(12, 0.4, 9), CFrame.new(SHOP_AT + Vector3.new(0, 0.2, 0)), Color3.fromRGB(226, 232, 240), smooth, false)
	part(folder, "ShopBack", Vector3.new(12, 8, 0.6), CFrame.new(SHOP_AT + Vector3.new(0, 4, 4.2)), Color3.fromRGB(236, 72, 153), smooth, true)
	for _, x in { -5.7, 5.7 } do
		part(folder, "ShopPost", Vector3.new(0.6, 8, 0.6), CFrame.new(SHOP_AT + Vector3.new(x, 4, -4.2)), Color3.fromRGB(236, 72, 153), smooth, true)
	end
	for i = 0, 5 do
		part(folder, "ShopAwning", Vector3.new(2, 0.4, 9.6), CFrame.new(SHOP_AT + Vector3.new(-5 + i * 2, 8.2, 0)), if i % 2 == 0 then Color3.fromRGB(250, 204, 21) else Color3.new(1, 1, 1), smooth, false)
	end
	local counter = part(folder, "ShopCounter", Vector3.new(8, 3, 1.6), CFrame.new(SHOP_AT + Vector3.new(0, 1.5, 1.5)), Color3.fromRGB(30, 41, 59), smooth, true)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(240, 56)
	gui.StudsOffset = Vector3.new(0, 8, 0)
	gui.MaxDistance = 160
	gui.Parent = counter
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(250, 204, 21)
	label.TextStrokeTransparency = 0
	label.Text = "🛍️ TICKET SHOP"
	label.Parent = gui
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Open the shop"
	prompt.ObjectText = "Ticket Shop"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = counter
	prompt.Triggered:Connect(function(plr)
		openShop(plr)
	end)
end

-- ---------- Effects: paint and underglow on the car you drive ----------
type CarLook = { originals: { [BasePart]: Color3 }, glow: BasePart?, owner: Player? }
local looks: { [Model]: CarLook } = {}
local PAINTED = { Chassis = true, Hood = true, Trunk = true, RoofPanel = true }

local function restore(car: Model)
	local look = looks[car]
	if not look then
		return
	end
	for p, c in look.originals do
		if p.Parent then
			p.Color = c
		end
	end
	if look.glow then
		look.glow:Destroy()
	end
	looks[car] = nil
end

local function dress(car: Model, plr: Player)
	restore(car)
	local look: CarLook = { originals = {}, glow = nil, owner = plr }
	local paint = plr:GetAttribute("Equip_Paint")
	local it = type(paint) == "string" and item(paint) or nil
	for _, d in car:GetDescendants() do
		if d:IsA("BasePart") and PAINTED[d.Name] then
			look.originals[d] = d.Color
			if it and it.color then
				d.Color = it.color
			end
		end
	end
	local chassis = car:FindFirstChild("Chassis")
	if plr:GetAttribute("Equip_Glow") == true and chassis and chassis:IsA("BasePart") then
		local glow = Instance.new("Part")
		glow.Name = "Underglow"
		glow.Size = Vector3.new(5.4, 0.2, 11)
		glow.CFrame = chassis.CFrame * CFrame.new(0, -0.8, 0)
		glow.Color = Color3.fromRGB(34, 211, 238)
		glow.Material = Enum.Material.Neon
		glow.CanCollide = false
		glow.Massless = true
		glow.Transparency = 0.2
		local light = Instance.new("PointLight")
		light.Color = glow.Color
		light.Range = 14
		light.Brightness = 3
		light.Parent = glow
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = chassis
		weld.Part1 = glow
		weld.Parent = glow
		glow.Parent = car
		look.glow = glow
	end
	looks[car] = look
end

local function watchCar(car: Instance)
	if not car:IsA("Model") then
		return
	end
	local seat = car:FindFirstChild("DriverSeat")
	if not (seat and seat:IsA("VehicleSeat")) then
		return
	end
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local hum = seat.Occupant
		local plr = hum and Players:GetPlayerFromCharacter(hum.Parent)
		if plr then
			dress(car, plr)
		else
			restore(car)
		end
	end)
end

task.spawn(function()
	local cars = workspace:WaitForChild("CityCars", 60)
	if not cars then
		return
	end
	for _, c in cars:GetChildren() do
		watchCar(c)
	end
	cars.ChildAdded:Connect(watchCar)
end)

-- ---------- Trail ----------
local function applyTrail(plr: Player)
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local old = root:FindFirstChild("ShopTrail")
	if old then
		old:Destroy()
	end
	for _, n in { "TrailA", "TrailB" } do
		local a = root:FindFirstChild(n)
		if a then
			a:Destroy()
		end
	end
	if plr:GetAttribute("Equip_Trail") ~= true then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Name = "TrailA"
	a0.Position = Vector3.new(0, 1, 0)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Name = "TrailB"
	a1.Position = Vector3.new(0, -1, 0)
	a1.Parent = root
	local trail = Instance.new("Trail")
	trail.Name = "ShopTrail"
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Lifetime = 0.6
	trail.LightEmission = 1
	trail.Color = ColorSequence.new(Color3.fromRGB(250, 204, 21), Color3.fromRGB(236, 72, 153))
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.Parent = root
end

-- ---------- Pets ----------
local pets: { [Player]: Model } = {}

local function makePet(id: string): Model
	local m = Instance.new("Model")
	m.Name = "Pet"
	local body
	if id == "pet_pup" then
		body = part(m, "Body", Vector3.new(1.6, 1.2, 2.4), CFrame.new(), Color3.fromRGB(203, 213, 225), smooth, false)
		part(m, "Head", Vector3.new(1.3, 1.2, 1.2), CFrame.new(0, 0.6, -1.4), Color3.fromRGB(226, 232, 240), smooth, false)
		part(m, "Eyes", Vector3.new(1, 0.25, 0.1), CFrame.new(0, 0.75, -2.02), Color3.fromRGB(34, 211, 238), Enum.Material.Neon, false)
		for _, x in { -0.5, 0.5 } do
			part(m, "Ear", Vector3.new(0.3, 0.6, 0.3), CFrame.new(x, 1.4, -1.3), Color3.fromRGB(71, 85, 105), smooth, false)
			for _, z in { -0.8, 0.8 } do
				part(m, "Leg", Vector3.new(0.35, 0.8, 0.35), CFrame.new(x, -0.9, z), Color3.fromRGB(71, 85, 105), smooth, false)
			end
		end
		part(m, "Tail", Vector3.new(0.25, 0.25, 0.9), CFrame.new(0, 0.5, 1.5) * CFrame.Angles(math.rad(30), 0, 0), Color3.fromRGB(250, 204, 21), Enum.Material.Neon, false)
	elseif id == "pet_drone" then
		body = part(m, "Body", Vector3.new(1.6, 0.6, 1.6), CFrame.new(), Color3.fromRGB(30, 41, 59), smooth, false)
		part(m, "Eye", Vector3.new(0.6, 0.3, 0.1), CFrame.new(0, 0, -0.85), Color3.fromRGB(239, 68, 68), Enum.Material.Neon, false)
		for _, x in { -1.1, 1.1 } do
			for _, z in { -1.1, 1.1 } do
				local rotor = part(m, "Rotor", Vector3.new(0.1, 1.2, 1.2), CFrame.new(x, 0.4, z) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(148, 163, 184), smooth, false)
				rotor.Shape = Enum.PartType.Cylinder
				rotor.Transparency = 0.4
			end
		end
	else
		body = part(m, "Body", Vector3.new(1.8, 1.8, 1.8), CFrame.new(), Color3.fromRGB(167, 139, 250), smooth, false)
		body.Shape = Enum.PartType.Ball
		part(m, "Visor", Vector3.new(1.4, 0.6, 0.2), CFrame.new(0, 0.2, -0.85), Color3.fromRGB(125, 211, 252), Enum.Material.Glass, false)
		for _, x in { -0.55, 0.55 } do
			part(m, "Ear", Vector3.new(0.4, 0.7, 0.2), CFrame.new(x, 1, 0) * CFrame.Angles(0, 0, math.rad(x > 0 and -20 or 20)), Color3.fromRGB(124, 58, 237), smooth, false)
		end
	end
	m.PrimaryPart = body
	-- every part follows the body
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d ~= body then
			d.Anchored = false
			local w = Instance.new("WeldConstraint")
			w.Part0 = body
			w.Part1 = d
			w.Parent = d
		end
		if d:IsA("BasePart") then
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
		end
	end
	m.Parent = folder
	return m
end

local function applyPet(plr: Player)
	local old = pets[plr]
	if old then
		old:Destroy()
		pets[plr] = nil
	end
	local id = plr:GetAttribute("Equip_Pet")
	if type(id) == "string" and plr:GetAttribute("Owned_" .. id) == true then
		pets[plr] = makePet(id)
	end
end

task.spawn(function()
	local t = 0
	while true do
		t += task.wait(0.05)
		for plr, pet in pets do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local body = pet.PrimaryPart
			if root and root:IsA("BasePart") and body then
				local fly = pet:FindFirstChild("Rotor") ~= nil
				local bob = math.sin(t * 4) * (if fly then 0.4 else 0.15)
				local want = root.CFrame * CFrame.new(3, (if fly then 3 else -1.6) + bob, 2.5)
				local now = body.CFrame
				local pos = now.Position:Lerp(want.Position, 0.18)
				if (pos - want.Position).Magnitude > 40 then
					pos = want.Position -- caught up after a teleport or the subway
				end
				body.CFrame = CFrame.lookAt(pos, pos + root.CFrame.LookVector)
			end
		end
		-- rainbow paint on cars that are driven by rainbow owners
		for car, look in looks do
			local owner = look.owner
			if owner and owner:GetAttribute("Equip_Paint") == "paint_rainbow" then
				local c = Color3.fromHSV((t * 0.15) % 1, 0.8, 1)
				for p in look.originals do
					p.Color = c
				end
			end
			if not car.Parent then
				looks[car] = nil
			end
		end
	end
end)

-- ---------- Buying and using ----------
press.OnServerEvent:Connect(function(plr, action)
	if type(action) ~= "string" or string.sub(action, 1, 5) ~= "shop:" then
		return
	end
	local it = item(string.sub(action, 6))
	if not it then
		return
	end
	local t = tickets(plr)
	if plr:GetAttribute("Owned_" .. it.id) ~= true then
		if t.Value < it.price then
			plr:SetAttribute("Coach", "🛍️ " .. it.name .. " costs " .. it.price .. " tickets. You have " .. t.Value .. ". Save up " .. (it.price - t.Value) .. " more: " .. it.price .. " - " .. t.Value .. " = " .. (it.price - t.Value) .. ".")
			return
		end
		local before = t.Value
		t.Value -= it.price
		plr:SetAttribute("Owned_" .. it.id, true)
		plr:SetAttribute("Coach", "🛍️ You bought " .. it.name .. "! " .. before .. " - " .. it.price .. " = " .. t.Value .. " tickets left.")
		task.defer(openShop, plr) -- build 91: show the new ticket count right away (Mac play test)
	end
	-- use it (or switch off glow / trail if already on)
	if it.kind == "paint" then
		plr:SetAttribute("Equip_Paint", it.id)
	elseif it.kind == "pet" then
		plr:SetAttribute("Equip_Pet", if plr:GetAttribute("Equip_Pet") == it.id then nil else it.id)
		applyPet(plr)
	elseif it.kind == "glow" then
		plr:SetAttribute("Equip_Glow", not (plr:GetAttribute("Equip_Glow") == true))
	else
		plr:SetAttribute("Equip_Trail", not (plr:GetAttribute("Equip_Trail") == true))
		applyTrail(plr)
	end
	-- repaint the car you are sitting in right now
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if seat and seat.Name == "DriverSeat" and seat.Parent and seat.Parent:IsA("Model") then
		dress(seat.Parent, plr)
	end
end)

-- Saved items come back on join and after a respawn
Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function()
		task.wait(2) -- Main.server.luau restores the saved attributes first
		applyTrail(plr)
		applyPet(plr)
	end)
end)
Players.PlayerRemoving:Connect(function(plr)
	local pet = pets[plr]
	if pet then
		pet:Destroy()
	end
	pets[plr] = nil
end)
