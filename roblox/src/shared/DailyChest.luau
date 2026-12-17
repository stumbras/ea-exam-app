-- DailyChest.luau
-- Pure daily chest from web app.
-- Coins scale with streak. Always +1 ticket.

local DailyChest = {}

function DailyChest.open(streak: number, alreadyOpened: boolean): {coins: number, tickets: number, opened: boolean}?
	if alreadyOpened then return nil end
	local coins = 10 + 5 * math.min(6, streak)
	return { coins = coins, tickets = 1, opened = true }
end

return DailyChest
