-- Becoming Genius island simulator (lune). Runs the real island-building code in a fake Roblox
-- world and writes every part to JSON so a map picture can be drawn. No Roblox account needed.
-- Usage (from roblox/): lune run tools/sim/run.luau [out.json]
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")

local out = process.args[1] or "tools/sim/world.json"
local game = roblox.Instance.new("DataModel")
local ws = game:GetService("Workspace")
local notes: { string } = {}
local fills = {}

local function fakeSignal()
	local s = {}
	function s.Connect(_, _fn) return { Disconnect = function() end, Connected = true } end
	s.Once = s.Connect
	s.ConnectParallel = s.Connect
	function s.Wait() return nil end
	return s
end
local SIGNALS = {
	BasePart = { "Touched", "TouchEnded" },
	Instance = { "ChildAdded", "ChildRemoved", "DescendantAdded", "DescendantRemoving", "AncestryChanged", "Changed", "AttributeChanged", "Destroying" },
	Players = { "PlayerAdded", "PlayerRemoving" },
	ProximityPrompt = { "Triggered", "PromptShown" },
	ClickDetector = { "MouseClick" },
	RemoteEvent = { "OnServerEvent" },
	BindableEvent = { "Event" },
	Seat = {}, VehicleSeat = {},
	RunService = { "Heartbeat", "Stepped", "PostSimulation", "PreSimulation" },
	Humanoid = { "Died", "Seated" },
}
for class, list in SIGNALS do
	for _, name in list do
		pcall(roblox.implementProperty, class, name, function() return fakeSignal() end)
	end
end
local function method(class, name, fn) pcall(roblox.implementMethod, class, name, fn) end
method("Instance", "WaitForChild", function(self, n) return self:FindFirstChild(n) end)
method("Instance", "GetAttributeChangedSignal", function() return fakeSignal() end)
method("Instance", "GetPropertyChangedSignal", function() return fakeSignal() end)
method("Players", "GetPlayers", function() return {} end)
method("Players", "GetPlayerFromCharacter", function() return nil end)
method("RunService", "IsStudio", function() return false end)
method("RunService", "IsServer", function() return true end)
method("TweenService", "Create", function() return { Play = function() end, Cancel = function() end, Completed = fakeSignal() } end)
method("Debris", "AddItem", function() end)
method("Workspace", "Raycast", function() return nil end) -- build 108: no physics here; callers fall back to a default
method("Workspace", "BulkMoveTo", function(_, parts, cfs) -- build 108: really move them (the train is placed this way)
	for i, p in parts do p.CFrame = cfs[i] end
end)
method("DataStoreService", "GetDataStore", function() error("no datastores in the simulator") end)
method("DataStoreService", "GetOrderedDataStore", function() error("no datastores in the simulator") end)
method("BasePart", "SetNetworkOwner", function() end)
method("DataModel", "BindToClose", function() end)
method("RemoteFunction", "InvokeClient", function() end)
method("RemoteEvent", "FireClient", function() end)
method("RemoteEvent", "FireAllClients", function() end)
method("BindableEvent", "Fire", function() end)
for _, pr in { { "RemoteFunction", "OnServerInvoke" }, { "BindableFunction", "OnInvoke" } } do
	pcall(roblox.implementProperty, pr[1], pr[2], function() return nil end, function() end)
end
method("Humanoid", "SetStateEnabled", function() end)
method("Humanoid", "ChangeState", function() end)
method("Humanoid", "MoveTo", function() end)
method("Model", "PivotTo", function(self, target) -- build 93: really move the parts, so a model placed by PivotTo shows on the map
	local pp = self.PrimaryPart
	local from = if pp then pp.CFrame else roblox.CFrame.new()
	local delta = target * from:Inverse()
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") then d.CFrame = delta * d.CFrame end
	end
end)
method("Model", "MoveTo", function() end)
for _, n in { "FillCylinder", "FillBlock", "FillBall" } do
	method("Terrain", n, function(_, cf, a, b, c)
		local isNum = typeof(a) == "number"
		local at = if typeof(cf) == "Vector3" then cf else cf.Position -- FillBall takes a Vector3 centre
		if n == "FillBall" then -- FillBall(centre, radius, material)
			table.insert(fills, { kind = n, x = at.X, y = at.Y, z = at.Z, radius = a, material = b.Name })
			return
		end
		table.insert(fills, { kind = n, x = at.X, y = at.Y, z = at.Z, height = isNum and a or nil, radius = isNum and b or nil, sx = (not isNum) and a.X or nil, sz = (not isNum) and a.Z or nil, material = (isNum and c or b).Name })
	end)
end
pcall(roblox.implementProperty, "Workspace", "Gravity", function() return 196.2 end)

-- Script tree like Rojo builds it.
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local shared = roblox.Instance.new("Folder") shared.Name = "Shared" shared.Parent = RS
local server = roblox.Instance.new("Folder") server.Name = "Server" server.Parent = SSS
local pathOf: { [string]: string } = {}
local function key(inst) return (inst.Parent and inst.Parent.Name or "?") .. "/" .. inst.ClassName .. "/" .. inst.Name end
local scripts = {}
local function addDir(dir, parent)
	for _, f in fs.readDir(dir) do
		local base = f:gsub("%.server%.luau$", ""):gsub("%.client%.luau$", ""):gsub("%.luau$", "")
		local isScript = f:find("%.server%.luau$") ~= nil
		local inst = roblox.Instance.new(isScript and "Script" or "ModuleScript")
		inst.Name = base
		inst.Parent = parent
		pathOf[key(inst)] = dir .. "/" .. f
		if isScript then table.insert(scripts, inst) end
	end
end
addDir("src/shared", shared)
addDir("src/server", server)

local cache = {}
local env
local function makeEnv(scriptInst)
	local e = table.clone(env)
	e.script = scriptInst
	return e
end
local function load(inst)
	local src = fs.readFile(pathOf[key(inst)])
	local fn = luau.load(luau.compile(src), { debugName = inst.Name, environment = makeEnv(inst) })
	return fn()
end
local function req(inst)
	if typeof(inst) ~= "Instance" or not pathOf[key(inst)] then error("require: not a module: " .. tostring(inst)) end
	local k = key(inst)
	if cache[k] == nil then cache[k] = { load(inst) } end
	return cache[k][1]
end
local taskLib = {
	spawn = function() end, -- background loops do not run in the simulator
	defer = function() end,
	delay = function() end,
	wait = function() return 0 end,
	cancel = function() end,
}
env = {
	game = game, workspace = ws, Instance = roblox.Instance, Vector3 = roblox.Vector3, Vector2 = roblox.Vector2,
	CFrame = roblox.CFrame, Color3 = roblox.Color3, Enum = roblox.Enum, UDim2 = roblox.UDim2, UDim = roblox.UDim,
	BrickColor = roblox.BrickColor, NumberSequence = roblox.NumberSequence, ColorSequence = roblox.ColorSequence,
	NumberRange = roblox.NumberRange, TweenInfo = roblox.TweenInfo, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
	ColorSequenceKeypoint = roblox.ColorSequenceKeypoint, Rect = roblox.Rect, Font = roblox.Font, Ray = roblox.Ray,
	require = req, task = taskLib, wait = function() return 0 end, spawn = function() end, delay = function() end,
	typeof = typeof, type = type, print = function() end, warn = function(...) local t = {} for _, v in { ... } do table.insert(t, tostring(v)) end table.insert(notes, "warn: " .. table.concat(t, " ")) end,
	math = math, table = table, string = string, os = os, pcall = pcall, xpcall = xpcall, error = error, assert = assert,
	tostring = tostring, tonumber = tonumber, pairs = pairs, ipairs = ipairs, next = next, select = select, unpack = table.unpack,
	setmetatable = setmetatable, getmetatable = getmetatable, rawget = rawget, rawset = rawset, rawequal = rawequal,
	tick = os.clock, time = os.clock, utf8 = utf8, bit32 = bit32, coroutine = coroutine, buffer = buffer,
	-- build 90: plain stand-ins for engine types Lune does not have
	RaycastParams = { new = function() return { FilterType = nil, FilterDescendantsInstances = {} } end },
	PhysicalProperties = { new = function(...) return { ... } end },
	-- build 104: Random stand-in (servers use Random.new() for answer shuffles)
	Random = { new = function() return {
		NextInteger = function(_, a, b) return math.random(a, b) end,
		NextNumber = function(_, a, b) a = a or 0; b = b or 1; return a + math.random() * (b - a) end,
	} end },
}

-- Run every server Script the way Roblox would (top to bottom), Main first.
table.sort(scripts, function(a, b) if a.Name == "Main" then return true elseif b.Name == "Main" then return false end return a.Name < b.Name end)
local ran, failed = 0, {}
for _, s in scripts do
	local ok, err = pcall(load, s)
	if ok then ran += 1 else table.insert(failed, { name = s.Name, err = tostring(err):sub(1, 300) }) end
end

-- Dump parts.
local parts = {}
local function topFolder(inst)
	local names = {}
	local p = inst.Parent
	while p and p ~= ws do table.insert(names, 1, p.Name) p = p.Parent end
	return table.concat(names, "/")
end
local function labelOf(inst)
	for _, d in inst:GetDescendants() do
		if d:IsA("TextLabel") then
			local ok, t = pcall(function() return d.Text end)
			if ok and t and t ~= "" then return t end
		end
	end
	return nil
end
local function get(inst, prop, default)
	local ok, v = pcall(function() return (inst :: any)[prop] end)
	if ok and v ~= nil then return v end
	return default
end
for _, d in ws:GetDescendants() do
	if d:IsA("BasePart") then
		local cf = get(d, "CFrame", nil)
		local pos = get(d, "Position", nil)
		-- lune keeps Position and CFrame as separate values; use whichever the code set.
		if cf and (pos == nil or (pos.Magnitude == 0 and cf.Position.Magnitude > 0)) then pos = cf.Position end
		pos = pos or roblox.Vector3.new(0, 0, 0)
		local size = get(d, "Size", roblox.Vector3.new(4, 1, 2))
		if d.ClassName == "SpawnLocation" and get(d, "Size", nil) == nil then size = roblox.Vector3.new(12, 1, 12) end
		local color = get(d, "Color", roblox.Color3.fromRGB(163, 162, 165))
		local mat = get(d, "Material", nil)
		local shape = get(d, "Shape", nil)
		local rot = 0
		if cf then
			local lv = cf.LookVector
			rot = math.deg(math.atan2(lv.X, lv.Z))
		end
		table.insert(parts, {
			name = d.Name, class = d.ClassName, group = topFolder(d),
			x = pos.X, y = pos.Y, z = pos.Z, sx = size.X, sy = size.Y, sz = size.Z,
			r = math.floor(color.R * 255 + 0.5), g = math.floor(color.G * 255 + 0.5), b = math.floor(color.B * 255 + 0.5),
			material = mat and mat.Name or "Plastic", shape = shape and shape.Name or "Block", rot = rot,
			transparency = get(d, "Transparency", 0), anchored = get(d, "Anchored", false), label = labelOf(d),
		})
	end
end
fs.writeFile(out, serde.encode("json", { parts = parts, fills = fills, scriptsRun = ran, failed = failed, notes = notes }))
print(("sim: %d parts, %d terrain fills, %d scripts ran, %d failed"):format(#parts, #fills, ran, #failed))
for _, f in failed do print("  FAILED " .. f.name .. ": " .. f.err) end
if #failed > 0 then process.exit(1) end
