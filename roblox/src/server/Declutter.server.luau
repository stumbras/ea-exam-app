-- Declutter.server.luau (build 23)
-- Seen in a real play test: every floating label on the island showed from any distance, so the
-- plaza was a wall of overlapping text. Labels now show only when you are near what they name.
local Workspace = game:GetService("Workspace")

local NEAR = 32 -- pads, NPC tips, small labels
local FAR = 70 -- zone and portal names

local function tune(gui: Instance)
	if not gui:IsA("BillboardGui") then
		return
	end
	local wide = gui.Size.X.Offset >= 240 or gui.Size.X.Scale >= 8
	local limit = if wide then FAR else NEAR
	if gui.MaxDistance == 0 or gui.MaxDistance > limit then
		gui.MaxDistance = limit
	end
end

task.wait(3)
for _, d in Workspace:GetDescendants() do
	tune(d)
end
Workspace.DescendantAdded:Connect(function(d)
	task.defer(tune, d)
end)
