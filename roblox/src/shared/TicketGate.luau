-- TicketGate.luau
-- EV Drive and other premium activities require tickets.
-- Port of the web ticket spend system.

local TicketGate = {}

function TicketGate.needsTicket(activityKey: string): boolean
	return activityKey == "drive" or activityKey == "fly" or activityKey == "rocket"
end

function TicketGate.tryEnter(tickets: number, activityKey: string): (boolean, number)
	if not TicketGate.needsTicket(activityKey) then
		return true, tickets
	end
	if tickets < 1 then
		return false, tickets
	end
	return true, tickets - 1
end

return TicketGate
