-- Badges.luau
-- Simple badge rules ported from web milestones.
-- Actual BadgeService IDs are added later by Linas.

local Badges = {}

function Badges.check(profile): {string}
	local earned = {}
	if (profile.xp or 0) >= 100 then
		table.insert(earned, "xp100")
	end
	if (profile.streak or 0) >= 7 then
		table.insert(earned, "streak7")
	end
	if (profile.lv and profile.lv.math or 0) >= 5 then
		table.insert(earned, "math5")
	end
	if (profile.tickets or 0) >= 10 then
		table.insert(earned, "tickets10")
	end
	return earned
end

return Badges
