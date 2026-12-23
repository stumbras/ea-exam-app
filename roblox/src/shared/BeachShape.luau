-- BeachShape.luau (build 110)
-- The shape of a real beach, shared by Beaches.server (sand, towers, pier) and BeachLife.server
-- (games, beachgoers). Pure maths, tested in tests/beach_shape.luau.
--
-- Owner: "make beach less steep, more like real beach, learn from Santa Monica and Miami Beach".
-- Real wide beaches have a flat, dry "berm" at the top (where towels, courts and lifeguard towers are),
-- then a long gentle slope (the "foreshore") down to the water, then a shallow shelf you can wade on.
-- Our land sits 30 studs above the sea, so the slope has to be long: Miami runs 200 studs (about 8.5
-- degrees), California 160 (about 12, the bay to Colorado is narrower).
--
--   d: studs from the edge of the grass out to sea.  s: studs along the shore.
--   fillTop(d): height the sand is filled to. Terrain shows its surface about SHOW studs higher.

-- lune tests have no Roblox globals: take Vector3 from @lune/roblox there
local Vector3 = Vector3 or (require :: any)("@lune/roblox").Vector3

local BeachShape = {}

BeachShape.TOP = 0
BeachShape.SEA = -30
BeachShape.SHOW = 2

export type Beach = {
	edge: Vector3,
	out: Vector3,
	side: Vector3,
	width: number,
	berm: number,
	wet: number,
	depth: number,
}

function BeachShape.new(edge: Vector3, out: Vector3, width: number, berm: number, wet: number, depth: number): Beach
	return { edge = edge, out = out, side = Vector3.new(out.Z, 0, out.X), width = width, berm = berm, wet = wet, depth = depth }
end

-- smooth start and end of the slope (no sharp kink at the berm or at the water)
local function ease(t: number): number
	t = math.clamp(t, 0, 1)
	-- mostly straight, rounded over the first and last 15%
	local r = 0.15
	if t < r then
		return t * t / (2 * r * (1 - r))
	elseif t > 1 - r then
		local u = 1 - t
		return 1 - u * u / (2 * r * (1 - r))
	end
	return (t - r / 2) / (1 - r)
end

function BeachShape.fillTop(b: Beach, d: number): number
	local TOP, SEA = BeachShape.TOP, BeachShape.SEA
	if d <= b.berm then
		return TOP
	elseif d <= b.wet then
		return TOP - ease((d - b.berm) / (b.wet - b.berm)) * (TOP - SEA)
	end
	return SEA - math.min(1, (d - b.wet) / 40) * 6 -- shallow shelf: wade out, wade back
end

-- the ground you walk on, d out to sea and s along the shore
function BeachShape.ground(b: Beach, d: number, s: number): Vector3
	local p = b.edge + b.out * d + b.side * s
	return Vector3.new(p.X, BeachShape.fillTop(b, d) + BeachShape.SHOW, p.Z)
end

-- d and s of a world point
function BeachShape.local_(b: Beach, p: Vector3): (number, number)
	local v = p - b.edge
	return v.X * b.out.X + v.Z * b.out.Z, v.X * b.side.X + v.Z * b.side.Z
end

-- steepest slope in degrees (for the test)
function BeachShape.steepest(b: Beach): number
	local worst = 0
	for d = 0, b.wet, 1 do
		local drop = BeachShape.fillTop(b, d) - BeachShape.fillTop(b, d + 1)
		worst = math.max(worst, math.deg(math.atan(drop)))
	end
	return worst
end

-- The two beaches.
-- MIAMI: east coast of Florida (grass ends at x 210). Wide flat berm for the soccer and volleyball courts.
BeachShape.MIAMI = BeachShape.new(Vector3.new(210, 0, -555), Vector3.new(1, 0, 0), 240, 50, 250, 290)
-- CALIFORNIA: south coast of California. Starts 22 studs into the grass (z 452) so the berm is wide
-- enough for a volleyball court; the pier runs out to sea at x -140.
BeachShape.CALIFORNIA = BeachShape.new(Vector3.new(-180, 0, 452), Vector3.new(0, 0, -1), 150, 26, 186, 226)

return BeachShape
