-- tests/flight.luau
local Flight = require("../src/shared/Flight")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

check(Flight.stallSpeed(true) < Flight.stallSpeed(false), "flaps lower stall speed")
check(Flight.liftFactor(40, false) > Flight.liftFactor(10, false), "more speed, more lift")
check(Flight.dragFactor(true, true) > Flight.dragFactor(false, false), "flaps and gear add drag")
check(Flight.ticketReward(false) == 2, "first finish pays more")
check(Flight.ticketReward(true) == 0, "repeat finish pays none")
check(Flight.count() == 6, "six missions")
check(#Flight.field.rings == 6, "six rings on the map")
check(Flight.get("takeoff").name == "First Takeoff", "takeoff name")

local plane = Flight.blank(0, 4, 0)
plane.pitch = 8
for _ = 1, 250 do
	plane = Flight.step(plane, 0.1, 1, 1, 0)
end
check(plane.airborne, "throttle and pitch take off")
check(plane.altitude >= 100, "climbs to 100 m")
check(plane.x > 20, "heading flies east")

check(Flight.cleared("takeoff", {
	altitude = 100, rings = 0, gear = true, flaps = false, sink = 0,
	onRunway = false, onFar = false, watched = 0, airborne = true, speed = 40,
}), "takeoff done")
check(Flight.cleared("rings", {
	altitude = 20, rings = 6, gear = true, flaps = false, sink = 0,
	onRunway = false, onFar = false, watched = 0, airborne = true, speed = 30,
}), "six rings")
check(not Flight.cleared("land", {
	altitude = 0, rings = 0, gear = true, flaps = true, sink = 9,
	onRunway = true, onFar = false, watched = 0, airborne = false, speed = 4,
}), "hard landing fails")
check(Flight.cleared("land", {
	altitude = 0, rings = 0, gear = true, flaps = true, sink = 1,
	onRunway = true, onFar = false, watched = 0, airborne = false, speed = 4,
}), "gentle landing")
check(Flight.cleared("hop", {
	altitude = 0, rings = 0, gear = true, flaps = false, sink = 1,
	onRunway = false, onFar = true, watched = 0, airborne = false, speed = 5,
}), "island hop")
check(not Flight.cleared("free", {
	altitude = 200, rings = 6, gear = true, flaps = true, sink = 0,
	onRunway = true, onFar = true, watched = 20, airborne = true, speed = 10,
}), "free flight has no finish")
local thr, pitch, roll = Flight.nudge(0, 0, 0, "throttle+")
check(thr == 0.25, "one throttle tap")
thr = Flight.nudge(thr, pitch, roll, "throttle+")
thr = Flight.nudge(thr, pitch, roll, "throttle+")
thr = Flight.nudge(thr, pitch, roll, "throttle+")
check(thr == 1, "four taps is full throttle")
_, pitch = Flight.nudge(thr, 0, 0, "nose+")
_, pitch = Flight.nudge(thr, pitch, 0, "nose+")
check(pitch == 12, "two nose taps")
check(Flight.hardHit(true, 0, 12), "hard hit")
check(not Flight.hardHit(true, 0, 2), "soft touch is not a crash")

print("flight tests passed")
-- build 118: roll right turns the plane right (owner: steering was the wrong way)
do
	local F = require("../src/shared/Flight")
	local p = F.blank(0, 0, 0)
	do
		p.airborne, p.speed, p.throttle, p.altitude, p.roll = true, 40, 0.8, 100, 20
		local before = p.heading
		local after = F.step(p, 0.5, 0, 0, 0).heading
		-- facing -z, right is +x: heading must go down (heading up = turn left)
		assert(after < before, "banking right must turn right")
	end
end
