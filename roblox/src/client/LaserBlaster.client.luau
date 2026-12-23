-- LaserBlaster.client.luau (build 82)
-- While you hold the Laser Blaster (LaserBattle.server.luau), a click or tap fires at the point
-- under the mouse or finger. The server checks the hit. A crosshair shows where you aim.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local fireEv = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("LaserFire") :: RemoteEvent

local hooked = setmetatable({}, { __mode = "k" }) :: { [Instance]: boolean }

local function hook(tool: Instance)
	if not tool:IsA("Tool") or tool.Name ~= "Laser Blaster" or hooked[tool] then
		return
	end
	hooked[tool] = true -- the tool moves between Backpack and character; connect once
	tool.Activated:Connect(function()
		fireEv:FireServer(mouse.Hit.Position)
	end)
	tool.Equipped:Connect(function()
		mouse.Icon = "rbxasset://textures/GunCursor.png"
	end)
	tool.Unequipped:Connect(function()
		mouse.Icon = ""
	end)
end

local function watch(container: Instance)
	for _, child in container:GetChildren() do
		hook(child)
	end
	container.ChildAdded:Connect(hook)
end

watch(player:WaitForChild("Backpack"))
player.CharacterAdded:Connect(function(char)
	watch(char)
	local backpack = player:WaitForChild("Backpack")
	watch(backpack)
end)
if player.Character then
	watch(player.Character)
end
