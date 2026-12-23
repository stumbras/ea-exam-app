-- Vip.luau
-- Who counts as VIP, and the once-a-day ticket gift. No Roblox calls, so tests can run it.

local Vip = {}

Vip.names = { "tk100087", "TKstumbras" }

function Vip.has(userId: number, ids: { number }): boolean
	if type(userId) ~= "number" then
		return false
	end
	for _, id in ids do
		if id == userId then
			return true
		end
	end
	return false
end

function Vip.dailyTickets(lastDay: number, today: number): number
	if lastDay == today then
		return 0
	end
	return 50
end

return Vip
