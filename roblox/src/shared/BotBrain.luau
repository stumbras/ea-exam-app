-- BotBrain.luau (build 106)
-- Small, cheap game AI shared by the bots and townsfolk. Plain maths only (no Roblox calls), so
-- tests/bot_brain.luau checks every rule with lune. Ideas taken from how big studios make bots fun
-- for kids, not just hard:
--   * steer around obstacles instead of walking through them
--   * take cover on the far side from the player, peek out, spread out (no clumping)
--   * a short "wind-up" before every shot (telegraph), so a watching player can dodge
--   * a reaction time: a bot must see you for a moment before it can shoot
--   * dynamic difficulty: bots ease off when you are losing and push a bit when you are winning
-- Boxes are 2D obstacles on the ground: { x, z, hx, hz } (centre and half sizes).

local BotBrain = {}

export type Box = { x: number, z: number, hx: number, hz: number }

-- does the segment a->b pass through the box grown by pad? (slab test)
function BotBrain.segmentHitsBox(ax: number, az: number, bx: number, bz: number, box: Box, pad: number): boolean
	local minx, maxx = box.x - box.hx - pad, box.x + box.hx + pad
	local minz, maxz = box.z - box.hz - pad, box.z + box.hz + pad
	local dx, dz = bx - ax, bz - az
	local t0, t1 = 0, 1
	for _, axis in { { ax, dx, minx, maxx }, { az, dz, minz, maxz } } do
		local p, d, lo, hi = axis[1], axis[2], axis[3], axis[4]
		if math.abs(d) < 1e-9 then
			if p < lo or p > hi then
				return false
			end
		else
			local ta, tb = (lo - p) / d, (hi - p) / d
			if ta > tb then
				ta, tb = tb, ta
			end
			t0 = math.max(t0, ta)
			t1 = math.min(t1, tb)
			if t0 > t1 then
				return false
			end
		end
	end
	return true
end

function BotBrain.inside(x: number, z: number, box: Box, pad: number): boolean
	return math.abs(x - box.x) <= box.hx + pad and math.abs(z - box.z) <= box.hz + pad
end

-- first box (nearest along the way) that blocks a->b, or nil
function BotBrain.blocker(ax: number, az: number, bx: number, bz: number, boxes: { Box }, pad: number): Box?
	local best, bestD = nil, math.huge
	for _, b in boxes do
		if not BotBrain.inside(ax, az, b, pad * 0.5) and BotBrain.segmentHitsBox(ax, az, bx, bz, b, pad) then
			local d = (b.x - ax) ^ 2 + (b.z - az) ^ 2
			if d < bestD then
				best, bestD = b, d
			end
		end
	end
	return best
end

-- Where to walk next: straight at the goal, or to the corner of the blocking box that makes the
-- shortest way round. Returns the next point.
function BotBrain.steer(ax: number, az: number, bx: number, bz: number, boxes: { Box }, pad: number): (number, number)
	local box = BotBrain.blocker(ax, az, bx, bz, boxes, pad)
	if not box then
		return bx, bz
	end
	local p = pad + 0.6
	local corners = {
		{ box.x - box.hx - p, box.z - box.hz - p }, { box.x + box.hx + p, box.z - box.hz - p },
		{ box.x - box.hx - p, box.z + box.hz + p }, { box.x + box.hx + p, box.z + box.hz + p },
	}
	local bestX, bestZ, bestCost = bx, bz, math.huge
	for _, c in corners do
		if not BotBrain.segmentHitsBox(ax, az, c[1], c[2], box, pad * 0.9) then
			local cost = math.sqrt((c[1] - ax) ^ 2 + (c[2] - az) ^ 2) + math.sqrt((bx - c[1]) ^ 2 + (bz - c[2]) ^ 2)
			if cost < bestCost then
				bestX, bestZ, bestCost = c[1], c[2], cost
			end
		end
	end
	if bestCost == math.huge then
		-- every corner is behind the box from here (we are touching it): slide along its long side
		if box.hx >= box.hz then
			return ax, if az < box.z then box.z - box.hz - p else box.z + box.hz + p
		end
		return if ax < box.x then box.x - box.hx - p else box.x + box.hx + p, az
	end
	return bestX, bestZ
end

-- A spot right behind a box, on the far side from the player.
function BotBrain.coverSpot(box: Box, px: number, pz: number, gap: number): (number, number)
	local dx, dz = box.x - px, box.z - pz
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 1e-6 then
		dx, dz, len = 0, -1, 1
	end
	dx, dz = dx / len, dz / len
	-- distance from the centre to the box edge along (dx, dz), plus the gap
	local tx = if math.abs(dx) > 1e-6 then box.hx / math.abs(dx) else math.huge
	local tz = if math.abs(dz) > 1e-6 then box.hz / math.abs(dz) else math.huge
	local t = math.min(tx, tz) + gap
	return box.x + dx * t, box.z + dz * t
end

-- Can a straight line from a to b be seen past the boxes? (same test the shots use on the ground)
function BotBrain.clearLine(ax: number, az: number, bx: number, bz: number, boxes: { Box }): boolean
	for _, b in boxes do
		if not BotBrain.inside(ax, az, b, 0) and not BotBrain.inside(bx, bz, b, 0) and BotBrain.segmentHitsBox(ax, az, bx, bz, b, 0) then
			return false
		end
	end
	return true
end

-- 0.6 (player losing badly) .. 1 (even) .. 1.25 (player winning big)
function BotBrain.difficulty(playerHits: number, timesTagged: number): number
	local lead = playerHits - timesTagged
	if lead <= -3 then
		return math.max(0.6, 1 + (lead + 2) * 0.1)
	elseif lead >= 5 then
		return math.min(1.25, 1 + (lead - 4) * 0.05)
	end
	return 1
end

-- Chance that a bot's shot tags the player. Far shots and a running target miss more.
function BotBrain.hitChance(dist: number, playerSpeed: number, diff: number): number
	local c = 0.42
	c -= math.clamp((dist - 12) / 40, 0, 1) * 0.2
	if playerSpeed > 8 then
		c -= 0.1
	end
	return math.clamp(c * diff, 0.08, 0.5)
end

-- Roles give a team its shape: holders keep a cover between you and them, flankers come round the
-- side, chasers press in. Returns a goal point inside the bounds { minx, maxx, minz, maxz }.
-- others: goals already taken by teammates (kept at least `spread` apart). rnd: a function giving 0..1.
function BotBrain.pickGoal(role: string, bx: number, bz: number, px: number, pz: number, boxes: { Box }, others: { { number } }, bounds: { number }, rnd: () -> number): (number, number)
	local spread = 8
	local function free(x: number, z: number): boolean
		for _, o in others do
			if (o[1] - x) ^ 2 + (o[2] - z) ^ 2 < spread * spread then
				return false
			end
		end
		for _, b in boxes do
			if BotBrain.inside(x, z, b, 1.2) then
				return false
			end
		end
		return x >= bounds[1] and x <= bounds[2] and z >= bounds[3] and z <= bounds[4]
	end
	local function clampIn(x: number, z: number): (number, number)
		return math.clamp(x, bounds[1], bounds[2]), math.clamp(z, bounds[3], bounds[4])
	end
	if role == "holder" then
		-- the cover spot 14..32 studs from the player that is closest to me
		local bestX, bestZ, bestD = nil, nil, math.huge
		for _, b in boxes do
			local cx, cz = BotBrain.coverSpot(b, px, pz, 1.8)
			local fromPlayer = math.sqrt((cx - px) ^ 2 + (cz - pz) ^ 2)
			if fromPlayer >= 14 and fromPlayer <= 32 and free(cx, cz) then
				local d = (cx - bx) ^ 2 + (cz - bz) ^ 2
				if d < bestD then
					bestX, bestZ, bestD = cx, cz, d
				end
			end
		end
		if bestX then
			return bestX, bestZ
		end
	elseif role == "flanker" then
		-- 18 studs to the player's side, the side I am already on
		local dx, dz = bx - px, bz - pz
		local len = math.max(1e-6, math.sqrt(dx * dx + dz * dz))
		local sx, sz = -dz / len, dx / len
		for _, sign in { 1, -1 } do
			local gx, gz = clampIn(px + sx * 18 * sign + dx / len * 6, pz + sz * 18 * sign + dz / len * 6)
			if free(gx, gz) then
				return gx, gz
			end
		end
	elseif role == "chaser" then
		-- close in to about 12 studs, with a little sideways wobble so it is not a straight line
		local dx, dz = bx - px, bz - pz
		local len = math.max(1e-6, math.sqrt(dx * dx + dz * dz))
		local wob = (rnd() - 0.5) * 8
		local gx, gz = clampIn(px + dx / len * 12 - dz / len * wob, pz + dz / len * 12 + dx / len * wob)
		if free(gx, gz) then
			return gx, gz
		end
	end
	-- anything else, or nothing good found: a free random spot
	for _ = 1, 12 do
		local gx = bounds[1] + (bounds[2] - bounds[1]) * rnd()
		local gz = bounds[3] + (bounds[4] - bounds[3]) * rnd()
		if free(gx, gz) then
			return gx, gz
		end
	end
	return clampIn(bx, bz)
end

-- ---------- traffic ----------
-- How fast a robot car should go. gap: distance to what is ahead in its lane (math.huge if nothing),
-- turn: angle in degrees of the next bend, turnDist: how far away that bend is, caution: a person is
-- near the road ahead.
function BotBrain.carSpeed(maxSpeed: number, gap: number, turn: number, turnDist: number, caution: boolean): number
	local v = maxSpeed
	-- keep about a one-second gap plus 6 studs; stop when closer than 6
	if gap < 6 then
		return 0
	end
	v = math.min(v, (gap - 6) * 1.2)
	-- slow into bends: a right angle within 14 studs means about 9 studs a second
	if turn > 25 and turnDist < 14 then
		v = math.min(v, maxSpeed * (1 - math.clamp(turn / 90, 0, 1) * 0.5))
	end
	if caution then
		v = math.min(v, maxSpeed * 0.45)
	end
	return math.max(0, v)
end

-- angle in degrees between two directions on the ground
function BotBrain.turnAngle(ax: number, az: number, bx: number, bz: number): number
	local la, lb = math.sqrt(ax * ax + az * az), math.sqrt(bx * bx + bz * bz)
	if la < 1e-6 or lb < 1e-6 then
		return 0
	end
	local c = math.clamp((ax * bx + az * bz) / (la * lb), -1, 1)
	return math.deg(math.acos(c))
end

-- ---------- getaway driver (Cake Bandit) ----------
-- At a crossing, pick the next street node to run to. It wants to end up far from the police car,
-- doesn't like turning back, and when the police are right behind it tends to turn (a juke) rather
-- than go straight. Only nodes allowed by `ok` count (keeps the chase on the island).
-- nodes: { {x, z} }, adj: neighbours, here/came: node ids, px/pz: police car, r: 0..1
function BotBrain.fleeNext(nodes: { any }, adj: { { number } }, here: number, came: number?, px: number, pz: number, r: number, ok: ((number) -> boolean)?): number
	local h = nodes[here]
	local close = math.sqrt((h.x - px) ^ 2 + (h.z - pz) ^ 2) < 35
	local best, bestScore = nil, -math.huge
	for k, n in adj[here] do
		if ok == nil or ok(n) then
			local p = nodes[n]
			local score = math.sqrt((p.x - px) ^ 2 + (p.z - pz) ^ 2)
			if n == came then
				score -= 60 -- turning back is a last resort
			end
			if close and came then
				-- going straight on is easy to follow: prefer a turn
				local c = nodes[came]
				local ax, az = h.x - c.x, h.z - c.z
				local bx, bz = p.x - h.x, p.z - h.z
				if BotBrain.turnAngle(ax, az, bx, bz) < 30 then
					score -= 25
				end
			end
			score += ((r * 7 + k * 3) % 10) -- a little unpredictable
			if score > bestScore then
				best, bestScore = n, score
			end
		end
	end
	return best or came or here
end

-- Getaway speed: slows down when the police are far behind (so a kid can catch up), races when
-- they are close. bumps: times caught so far.
function BotBrain.getawaySpeed(dist: number, bumps: number): number
	local v
	if dist > 90 then
		v = 13
	elseif dist > 50 then
		v = 19
	elseif dist > 22 then
		v = 25
	else
		v = 29
	end
	return v + bumps * 2.5
end

-- ---------- townsfolk ----------
-- Next fact for this player from this robot's list: every fact once before any repeats.
function BotBrain.nextFact(heard: { [number]: boolean }, count: number, start: number): number
	for k = 0, count - 1 do
		local i = (start + k - 1) % count + 1
		if not heard[i] then
			heard[i] = true
			return i
		end
	end
	table.clear(heard)
	local i = (start - 1) % count + 1
	heard[i] = true
	return i
end

return BotBrain
