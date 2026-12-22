-- Flight.luau
-- Arcade flight numbers for Sky Pilot. Speeds are m/s. This never touches gravity.

local Flight = {}

export type Plane = {
	x: number,
	y: number,
	z: number,
	speed: number,
	altitude: number,
	heading: number,
	pitch: number,
	roll: number,
	throttle: number,
	flaps: boolean,
	gear: boolean,
	airborne: boolean,
	sink: number,
}

export type Snap = {
	altitude: number,
	rings: number,
	gear: boolean,
	flaps: boolean,
	sink: number,
	onRunway: boolean,
	onFar: boolean,
	watched: number,
	airborne: boolean,
	speed: number,
}

local missions = {
	{
		id = "takeoff",
		name = "First Takeoff",
		lesson = "Wings make lift when air rushes over them. More speed makes more lift. Throttle up, then ease the nose up.",
		question = "Why must a plane go fast on the runway?",
		choices = { "More speed makes more lift", "So the wheels get loud", "To use up fuel" },
		answer = "More speed makes more lift",
	},
	{
		id = "rings",
		name = "Ring Run",
		lesson = "To turn, roll the wings. Lift tilts with the wings and pulls the plane around the curve.",
		question = "To turn, a pilot first…",
		choices = { "Rolls the wings", "Turns off the engine", "Opens the door" },
		answer = "Rolls the wings",
	},
	{
		id = "land",
		name = "Smooth Landing",
		lesson = "Gear down and flaps down. Flaps add lift and drag, so you can fly slower. Touch down gently, then throttle to zero.",
		question = "Flaps help a plane…",
		choices = { "Fly slowly for landing", "Go much faster", "Turn the radio on" },
		answer = "Fly slowly for landing",
	},
	{
		id = "rocket",
		name = "Rocket Watch",
		lesson = "A rocket rises when thrust is bigger than its weight. Fly to the pad and watch the launch.",
		question = "A rocket lifts off when…",
		choices = { "Thrust is bigger than weight", "The paint is shiny", "The countdown is skipped" },
		answer = "Thrust is bigger than weight",
	},
	{
		id = "hop",
		name = "Island Hop",
		lesson = "Take off, fly east over the water, and land on the far island with gear down.",
		question = "Planes like to take off into the wind because…",
		choices = { "More air over the wings gives lift", "Wind is always warm", "It makes the wheels spin" },
		answer = "More air over the wings gives lift",
	},
	{
		id = "free",
		name = "Free Flight",
		lesson = "No goal. Practice throttle, pitch, roll, gear, and flaps. Tap Exit when you want the hangar.",
		question = "What is a stall?",
		choices = { "The wings stop making enough lift", "The plane is parked", "The engine is too quiet" },
		answer = "The wings stop making enough lift",
	},
}

function Flight.stallSpeed(flaps: boolean): number
	return if flaps then 17 else 21
end

function Flight.takeoffSpeed(flaps: boolean): number
	return if flaps then 22 else 25
end

function Flight.liftFactor(speed: number, flaps: boolean): number
	local stall = Flight.stallSpeed(flaps)
	if stall <= 0 then
		return 0
	end
	return math.clamp(speed / stall, 0, 1.8)
end

function Flight.dragFactor(flaps: boolean, gear: boolean): number
	local drag = 0.2
	if flaps then
		drag += 0.35
	end
	if gear then
		drag += 0.2
	end
	return drag
end

function Flight.ticketReward(already: boolean): number
	return if already then 0 else 2
end

function Flight.count(): number
	return #missions
end

function Flight.get(id: string)
	for _, mission in missions do
		if mission.id == id then
			return mission
		end
	end
	return nil
end

function Flight.list()
	return missions
end

function Flight.blank(x: number, y: number, z: number): Plane
	return {
		x = x,
		y = y,
		z = z,
		speed = 0,
		altitude = 0,
		heading = -90,
		pitch = 0,
		roll = 0,
		throttle = 0,
		flaps = false,
		gear = true,
		airborne = false,
		sink = 0,
	}
end

function Flight.step(plane: Plane, dt: number, throttleKey: number, pitchKey: number, rollKey: number): Plane
	local thr = math.clamp(plane.throttle + throttleKey * dt * 0.45, 0, 1)
	local pitch = math.clamp(plane.pitch + pitchKey * dt * 35, -20, 22)
	local roll = math.clamp(plane.roll + rollKey * dt * 55, -35, 35)
	if throttleKey == 0 and pitchKey == 0 and rollKey == 0 then
		roll *= math.clamp(1 - dt * 1.5, 0, 1)
	end
	-- build 118 (owner: "airplane steering is wrong, opposite sides"): heading grows to the LEFT
	-- (LookVector = -sin, -cos), so banking right (roll > 0) must turn right: heading goes down
	local heading = plane.heading - roll * dt * 1.1
	local drag = Flight.dragFactor(plane.flaps, plane.gear)
	local target = thr * 58
	local blend = math.clamp(dt * (0.55 + drag), 0, 1)
	local speed = math.max(0, plane.speed + (target - plane.speed) * blend)
	local airborne = plane.airborne
	local altitude = plane.altitude
	local sink = 0
	if not airborne then
		pitch = math.clamp(pitch, 0, 18)
		if speed >= Flight.takeoffSpeed(plane.flaps) and pitch > 3 then
			airborne = true
		else
			altitude = 0
		end
	else
		local lift = Flight.liftFactor(speed, plane.flaps)
		local climb = (lift - 0.82) * 18 + pitch * 0.45
		if speed < Flight.stallSpeed(plane.flaps) then
			climb = -12
		end
		altitude = math.max(0, altitude + climb * dt)
		if climb < 0 then
			sink = -climb
		end
		if altitude <= 0 then
			airborne = false
			altitude = 0
			pitch = 0
		end
	end
	local rad = math.rad(heading)
	local x = plane.x + (-math.sin(rad)) * speed * dt
	local z = plane.z + (-math.cos(rad)) * speed * dt
	local y = plane.y - plane.altitude + altitude
	return {
		x = x,
		y = y,
		z = z,
		speed = speed,
		altitude = altitude,
		heading = heading,
		pitch = pitch,
		roll = roll,
		throttle = thr,
		flaps = plane.flaps,
		gear = plane.gear,
		airborne = airborne,
		sink = sink,
	}
end

function Flight.cleared(id: string, snap: Snap): boolean
	if id == "takeoff" then
		return snap.altitude >= 100
	end
	if id == "rings" then
		return snap.rings >= 6
	end
	if id == "land" then
		return (not snap.airborne) and snap.gear and snap.flaps and snap.onRunway and snap.sink < 3 and snap.speed < 12
	end
	if id == "rocket" then
		return snap.watched >= 8
	end
	if id == "hop" then
		return (not snap.airborne) and snap.gear and snap.onFar and snap.sink < 3 and snap.speed < 12
	end
	return false
end

Flight.field = {
	ground = 4,
	start = { x = 150, y = 8, z = 0 },
	hangar = { x = 150, y = 8, z = -28 },
	rocket = { x = 200, y = 8, z = 48 },
	runway = { minX = 130, maxX = 240, minZ = -14, maxZ = 14 },
	far = { minX = 500, maxX = 570, minZ = -18, maxZ = 18 },
	rings = {
		{ x = 210, y = 22, z = 0 },
		{ x = 250, y = 28, z = 12 },
		{ x = 290, y = 24, z = -10 },
		{ x = 330, y = 30, z = 8 },
		{ x = 370, y = 22, z = -6 },
		{ x = 410, y = 18, z = 0 },
	},
}

-- One tap on a flight button. Throttle stays where the tap left it.
function Flight.nudge(throttle: number, pitch: number, roll: number, control: string): (number, number, number)
	if control == "throttle+" then
		return math.clamp(throttle + 0.25, 0, 1), pitch, roll
	elseif control == "throttle-" then
		return math.clamp(throttle - 0.25, 0, 1), pitch, roll
	elseif control == "nose+" then
		return throttle, math.clamp(pitch + 6, -20, 22), roll
	elseif control == "nose-" then
		return throttle, math.clamp(pitch - 6, -20, 22), roll
	elseif control == "left" then
		return throttle, pitch, math.clamp(roll - 10, -35, 35)
	elseif control == "right" then
		return throttle, pitch, math.clamp(roll + 10, -35, 35)
	end
	return throttle, pitch, roll
end

function Flight.hardHit(wasAirborne: boolean, altitude: number, sink: number): boolean
	return wasAirborne and altitude <= 1 and sink > 8
end

return Flight
