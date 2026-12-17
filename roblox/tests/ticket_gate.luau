-- tests/ticket_gate.luau
local TicketGate = require("../src/shared/TicketGate")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

check(TicketGate.needsTicket("drive"), "drive needs ticket")
check(not TicketGate.needsTicket("quiz"), "quiz free")

local ok, left = TicketGate.tryEnter(2, "fly")
check(ok and left == 1, "spend on fly")

local no, same = TicketGate.tryEnter(0, "rocket")
check(not no and same == 0, "blocked")

print("ticket_gate tests passed")
