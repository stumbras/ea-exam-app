-- BeachBall.luau (build 110)
-- Ball physics and robot-player thinking for the beach games (soccer and volleyball). Pure maths,
-- tested in tests/beach_ball.luau. The server moves an anchored ball part with this every frame, so
-- the ball acts the same for every player on phone and computer (no physics ownership fights).

-- lune tests have no Roblox globals: take Vector3 from @lune/roblox there
local Vector3 = Vector3 or (require :: any)("@lune/roblox").Vector3

local BeachBall = {}

export type Ball = { pos: Vector3, vel: Vector3, g: number, bounce: number, roll: number, r: number }

function BeachBall.new(pos: Vector3, g: number, bounce: number, roll: number, r: number): Ball
	return { pos = pos, vel = Vector3.zero, g = g, bounce = bounce, roll = roll, r = r }
end

-- One step. ground: y of the sand. net: optional { x or z plane, at, top, from, to } that the ball
-- bounces off below its top. Returns "ground" on the frame it lands from the air, else nil.
export type Net = { axis: string, at: number, top: number, lo: number, hi: number }
function BeachBall.step(b: Ball, dt: number, ground: number, net: Net?): string?
	local landed = nil
	local before = b.pos
	b.vel -= Vector3.new(0, b.g * dt, 0)
	b.vel *= (1 - 0.15 * dt) -- air drag
	b.pos += b.vel * dt
	if net then
		local a0 = if net.axis == "x" then before.X else before.Z
		local a1 = if net.axis == "x" then b.pos.X else b.pos.Z
		local along = if net.axis == "x" then b.pos.Z else b.pos.X
		if (a0 - net.at) * (a1 - net.at) < 0 and b.pos.Y - b.r < net.top and along > net.lo and along < net.hi then
			-- hit the net: bounce back, lose speed
			if net.axis == "x" then
				b.pos = Vector3.new(before.X, b.pos.Y, b.pos.Z)
				b.vel = Vector3.new(-b.vel.X * 0.3, b.vel.Y * 0.5, b.vel.Z * 0.5)
			else
				b.pos = Vector3.new(b.pos.X, b.pos.Y, before.Z)
				b.vel = Vector3.new(b.vel.X * 0.5, b.vel.Y * 0.5, -b.vel.Z * 0.3)
			end
		end
	end
	local floor = ground + b.r
	if b.pos.Y < floor then
		if b.vel.Y < -4 then
			landed = "ground"
		end
		b.pos = Vector3.new(b.pos.X, floor, b.pos.Z)
		if b.vel.Y < -3 then
			b.vel = Vector3.new(b.vel.X * 0.8, -b.vel.Y * b.bounce, b.vel.Z * 0.8)
		else
			-- rolling on sand: sand is slow
			local flat = Vector3.new(b.vel.X, 0, b.vel.Z) * math.max(0, 1 - b.roll * dt)
			if flat.Magnitude < 0.3 then
				flat = Vector3.zero
			end
			b.vel = flat
		end
	end
	return landed
end

-- Where (and when) the ball comes down to height y, ignoring drag. nil if it never does.
function BeachBall.landing(pos: Vector3, vel: Vector3, g: number, y: number): (Vector3?, number?)
	-- y(t) = pos.Y + vel.Y t - g/2 t^2 = y
	local a, bq, c = -g / 2, vel.Y, pos.Y - y
	local disc = bq * bq - 4 * a * c
	if disc < 0 then
		return nil, nil
	end
	local t = (-bq - math.sqrt(disc)) / (2 * a)
	if t < 0 then
		return nil, nil
	end
	return Vector3.new(pos.X + vel.X * t, y, pos.Z + vel.Z * t), t
end

-- Velocity that throws from p to land on q (same or other height) reaching `apex` studs above p.
function BeachBall.lob(p: Vector3, q: Vector3, g: number, apex: number): Vector3
	apex = math.max(apex, q.Y - p.Y + 1)
	local vy = math.sqrt(2 * g * apex)
	local up = vy / g
	local down = math.sqrt(2 * (apex - (q.Y - p.Y)) / g)
	local t = up + down
	local flat = Vector3.new(q.X - p.X, 0, q.Z - p.Z) / t
	return Vector3.new(flat.X, vy, flat.Z)
end

-- A kick along the sand towards q: fast, a little lift.
function BeachBall.kick(p: Vector3, q: Vector3, speed: number, lift: number): Vector3
	local d = Vector3.new(q.X - p.X, 0, q.Z - p.Z)
	if d.Magnitude < 0.01 then
		d = Vector3.new(1, 0, 0)
	end
	return d.Unit * speed + Vector3.new(0, lift, 0)
end

-- Soccer: where a robot should stand.
-- role "keeper": between the ball and the middle of its own goal, a few studs out.
-- role "striker": behind the ball, on the far side from the goal it attacks, so its kick goes goalward.
function BeachBall.soccerSpot(role: string, ball: Vector3, ownGoal: Vector3, attackGoal: Vector3): Vector3
	if role == "keeper" then
		local toBall = Vector3.new(ball.X - ownGoal.X, 0, ball.Z - ownGoal.Z)
		local k = math.min(6, toBall.Magnitude * 0.3)
		return ownGoal + (if toBall.Magnitude > 0.01 then toBall.Unit * k else Vector3.zero)
	end
	local aim = Vector3.new(attackGoal.X - ball.X, 0, attackGoal.Z - ball.Z)
	if aim.Magnitude < 0.01 then
		return ball
	end
	return ball - aim.Unit * 2.5
end

-- Volleyball: where to send the ball on the other side. Picks the spot inside the court half
-- (corners lo..hi on the far side) that is furthest from the nearest defender. rnd 0..1 adds variety.
function BeachBall.openSpot(lo: Vector3, hi: Vector3, defenders: { Vector3 }, rnd: number): Vector3
	local best, bestScore = (lo + hi) / 2, -math.huge
	for i = 0, 2 do
		for j = 0, 2 do
			local p = Vector3.new(lo.X + (hi.X - lo.X) * (0.2 + 0.3 * i), lo.Y, lo.Z + (hi.Z - lo.Z) * (0.2 + 0.3 * j))
			local near = math.huge
			for _, d in defenders do
				near = math.min(near, (Vector3.new(d.X, p.Y, d.Z) - p).Magnitude)
			end
			if #defenders == 0 then
				near = 10
			end
			local score = near + ((i * 3 + j * 7 + math.floor(rnd * 10)) % 5) * 0.8
			if score > bestScore then
				best, bestScore = p, score
			end
		end
	end
	return best
end

-- Move from a towards b at speed for dt (flat), returns new position.
function BeachBall.approach(a: Vector3, b: Vector3, speed: number, dt: number): Vector3
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local step = speed * dt
	if d.Magnitude <= step then
		return Vector3.new(b.X, a.Y, b.Z)
	end
	return a + d.Unit * step
end

return BeachBall
