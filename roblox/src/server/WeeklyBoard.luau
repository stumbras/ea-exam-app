-- WeeklyBoard.luau
-- OrderedDataStore weekly XP board stub.
-- Key format: "xp-YYYY-WW"

local DataStoreService = game:GetService("DataStoreService")
local WeeklyBoard = {}

local function weekKey()
	local t = os.date("!*t")
	return string.format("xp-%04d-W%02d", t.year, math.floor((t.yday - 1) / 7) + 1)
end

function WeeklyBoard.add(player: Player, xp: number)
	local ok, store = pcall(function()
		return DataStoreService:GetOrderedDataStore(weekKey())
	end)
	if not ok or not store then return end
	pcall(function()
		store:UpdateAsync(tostring(player.UserId), function(old)
			return (old or 0) + xp
		end)
	end)
end

function WeeklyBoard.top(n: number)
	local ok, store = pcall(function()
		return DataStoreService:GetOrderedDataStore(weekKey())
	end)
	if not ok or not store then return {} end
	local pages = store:GetSortedAsync(false, n or 10)
	return pages:GetCurrentPage()
end

return WeeklyBoard
