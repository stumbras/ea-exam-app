-- WorldExplorer.server.luau
-- Tracks which region the player is standing on.
-- Later: load country questions from the geo bank.

local Players = game:GetService("Players")

local regions = {}

local WorldExplorer = {}

function WorldExplorer.setRegion(plr: Player, region: string)
	regions[plr] = region
	plr:SetAttribute("WorldRegion", region)
end

function WorldExplorer.getRegion(plr: Player): string?
	return regions[plr]
end

Players.PlayerRemoving:Connect(function(plr)
	regions[plr] = nil
end)

return WorldExplorer
