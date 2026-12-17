-- tests/space_explorer.luau
local SpaceExplorer = require("../src/shared/SpaceExplorer")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

check(#SpaceExplorer.destinations() == 5, "5 places including Earth")
check(SpaceExplorer.current(2).key == "moon", "moon")
check(SpaceExplorer.gravity("moon") == 0.16, "real moon gravity")
check(SpaceExplorer.gravity("mars") == 0.38, "real mars gravity")
check(SpaceExplorer.needsTicket(), "ticket required")

local idx, advanced = SpaceExplorer.onCorrect(2, 2)
check(advanced and idx == 3, "advances to Mars")

print("space_explorer tests passed")
