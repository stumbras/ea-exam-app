-- tests/ev_drive.luau
local EVDrive = require("../src/shared/EVDrive")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

local s = EVDrive.startScore()
s = EVDrive.addDistance(s, 100)
check(s == 10, "distance")
s = EVDrive.brainGate(s, true)
check(s == 60, "gate")
local f = EVDrive.final(s, 2)
check(f.score == 60 and f.tickets == 2, "final")

print("ev_drive tests passed")
