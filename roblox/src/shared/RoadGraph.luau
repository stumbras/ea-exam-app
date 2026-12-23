-- RoadGraph.luau (build 79)
-- The town's streets as a graph, for the GPS line on the road (GTA style).
-- Pure Luau, no Roblox types: points are { x, z } tables, so Lune can test it (tests/road_graph.luau).
-- The street list copies the streets in ZoneBuilder.luau (widths 7 and up) plus the short links
-- that the junction patches in Streets.server.luau join. Change both together.

local RoadGraph = {}

export type P = { x: number, z: number }

-- { x1, z1, x2, z2, width }: every street runs straight north-south or east-west.
-- build 110 (owner: "roads too small for the cars, too crowded"): each street has its full width here,
-- the one place ZoneBuilder, WorldRegions, Streets, CityGems, TownLife and the CI road check read it.
RoadGraph.STREETS = {
	{ -141, -58, -141, 60, 22 }, -- Ring Road, west side
	{ -141, 60, -85, 60, 20 }, -- North Street, west half
	{ -91, 54, 0, 54, 14 }, -- North Street
	{ -85, 40, -85, 120, 12 }, -- City Street
	{ 0, 54, 0, 59, 16 }, -- North Street into Lab Lane (junction patch)
	{ 0, 59, 28, 59, 9 }, -- Lab Lane
	{ 20, 59, 20, 70, 16 }, -- Career Road up to Space Street
	{ 20, 70, 98, 70, 16 }, -- Space Street (the Bank columns stand at the edge)
	{ 98, -116, 98, 70, 16 }, -- Ring Road, east side
	{ -141, -58, -42, -58, 16 }, -- South Street, west half
	{ 42, -58, 98, -58, 16 }, -- South Street, east half
	{ -42, -116, -42, -48, 20 }, -- Park Street
	{ 42, -116, 42, -34, 20 }, -- Pilot Street
	{ -125, -116, 136, -116, 20 }, -- Ocean Drive
	{ -125, -116, -125, -58, 22 }, -- Harbor Street
	-- build 84: the big map (WorldRegions.server.luau)
	{ 0, -116, 0, -660, 22 }, -- south over the sea bridge to Florida
	{ -180, -540, 180, -540, 26 }, -- Florida beach street
	{ -85, 120, -85, 660, 22 }, -- north over the red bridge to California
	{ -260, 560, 90, 560, 26 }, -- California coast road
	{ -700, 60, -141, 60, 22 }, -- west highway to Colorado
	{ -450, -100, -450, 220, 20 }, -- Colorado valley road
	-- build 85: New York (NewYork.server.luau)
	{ -450, 220, -450, 740, 16 }, -- main avenue (continues the Colorado valley road)
	{ -620, 330, -620, 740, 16 }, -- west avenue
	{ -700, 400, -400, 400, 16 },
	{ -700, 560, -260, 560, 16 }, -- across the channel bridge to the California coast road
	{ -700, 700, -400, 700, 16 },
}

local TOL = 1.5

local function onSeg(s, x: number, z: number): boolean
	local x1, z1, x2, z2 = s[1], s[2], s[3], s[4]
	if x1 == x2 then
		return math.abs(x - x1) <= TOL and z >= math.min(z1, z2) - TOL and z <= math.max(z1, z2) + TOL
	end
	return math.abs(z - z1) <= TOL and x >= math.min(x1, x2) - TOL and x <= math.max(x1, x2) + TOL
end

-- Nearest point on a segment.
local function project(s, x: number, z: number): (number, number)
	local x1, z1, x2, z2 = s[1], s[2], s[3], s[4]
	if x1 == x2 then
		return x1, math.clamp(z, math.min(z1, z2), math.max(z1, z2))
	end
	return math.clamp(x, math.min(x1, x2), math.max(x1, x2)), z1
end

local function along(s, x: number, z: number): number
	return if s[1] == s[3] then z else x
end

-- Points on each street (ends and crossings), built once.
local segPoints: { { number } } = {} -- per street: list of node ids
local nodes: { P } = {}

local function nodeAt(x: number, z: number): number
	for i, n in nodes do
		if math.abs(n.x - x) <= TOL and math.abs(n.z - z) <= TOL then
			return i
		end
	end
	table.insert(nodes, { x = x, z = z })
	return #nodes
end

do
	local candidates: { P } = {}
	for _, s in RoadGraph.STREETS do
		table.insert(candidates, { x = s[1], z = s[2] })
		table.insert(candidates, { x = s[3], z = s[4] })
	end
	for _, a in RoadGraph.STREETS do
		for _, b in RoadGraph.STREETS do
			if a[1] == a[3] and b[2] == b[4] then -- a runs north-south, b east-west
				local x, z = a[1], b[2]
				if onSeg(a, x, z) and onSeg(b, x, z) then
					table.insert(candidates, { x = x, z = z })
				end
			end
		end
	end
	for _, c in candidates do
		nodeAt(c.x, c.z)
	end
	for si, s in RoadGraph.STREETS do
		local list = {}
		for ni, n in nodes do
			if onSeg(s, n.x, n.z) then
				table.insert(list, ni)
			end
		end
		table.sort(list, function(p, q)
			return along(s, nodes[p].x, nodes[p].z) < along(s, nodes[q].x, nodes[q].z)
		end)
		segPoints[si] = list
	end
end

local function dist(a: P, b: P): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Nearest street to a point: street index and the point on it.
function RoadGraph.snap(p: P): (number, P, number)
	local best, bestP, bestD = 1, { x = 0, z = 0 }, math.huge
	for si, s in RoadGraph.STREETS do
		local x, z = project(s, p.x, p.z)
		local d = dist(p, { x = x, z = z })
		if d < bestD then
			best, bestP, bestD = si, { x = x, z = z }, d
		end
	end
	return best, bestP, bestD
end

-- Route from a to b along the streets. Returns the points to draw, a first and b last.
-- Close together (or nearer to each other than to a street) it is just a straight line.
function RoadGraph.route(a: P, b: P): { P }
	local direct = dist(a, b)
	local sa, pa, da = RoadGraph.snap(a)
	local sb, pb, db = RoadGraph.snap(b)
	if direct < 40 or direct <= da + db then
		return { a, b }
	end
	-- Graph: street nodes plus the two snapped points, each joined to its street neighbours.
	local pts: { P } = table.clone(nodes)
	table.insert(pts, pa)
	local ia = #pts
	table.insert(pts, pb)
	local ib = #pts
	local adj: { { { number } } } = {}
	for i = 1, #pts do
		adj[i] = {}
	end
	local function link(i: number, j: number)
		local w = dist(pts[i], pts[j])
		table.insert(adj[i], { j, w })
		table.insert(adj[j], { i, w })
	end
	for si, s in RoadGraph.STREETS do
		local list = table.clone(segPoints[si])
		if si == sa then
			table.insert(list, ia)
		end
		if si == sb then
			table.insert(list, ib)
		end
		table.sort(list, function(p, q)
			return along(s, pts[p].x, pts[p].z) < along(s, pts[q].x, pts[q].z)
		end)
		for k = 1, #list - 1 do
			link(list[k], list[k + 1])
		end
	end
	-- Dijkstra (about 40 points, plain loop is enough).
	local best: { number } = {}
	local prev: { number } = {}
	local done: { boolean } = {}
	for i = 1, #pts do
		best[i] = math.huge
	end
	best[ia] = 0
	while true do
		local u, ud = nil, math.huge
		for i = 1, #pts do
			if not done[i] and best[i] < ud then
				u, ud = i, best[i]
			end
		end
		if u == nil or u == ib then
			break
		end
		done[u] = true
		for _, e in adj[u] do
			local v, w = e[1], e[2]
			if ud + w < best[v] then
				best[v] = ud + w
				prev[v] = u
			end
		end
	end
	if best[ib] == math.huge then
		return { a, b }
	end
	local path = {}
	local at = ib
	while at do
		table.insert(path, 1, pts[at])
		at = prev[at]
	end
	table.insert(path, 1, a)
	table.insert(path, b)
	-- Drop points that sit on top of each other.
	local out = { path[1] }
	for k = 2, #path do
		if dist(path[k], out[#out]) > 0.5 then
			table.insert(out, path[k])
		elseif k == #path then
			out[#out] = b -- the route always ends on the place itself
		end
	end
	return out
end

-- build 109: the street network itself, for bots that pick their own way (the Cake Bandit).
-- nodes: every street end and crossing; adj[i]: the nodes next to node i along a street.
local adjCache: { { number } }? = nil
function RoadGraph.graph(): ({ P }, { { number } })
	if not adjCache then
		local adj: { { number } } = {}
		for i = 1, #nodes do
			adj[i] = {}
		end
		for _, list in segPoints do
			for k = 1, #list - 1 do
				local a, b = list[k], list[k + 1]
				if not table.find(adj[a], b) then
					table.insert(adj[a], b)
					table.insert(adj[b], a)
				end
			end
		end
		adjCache = adj
	end
	return nodes, adjCache :: { { number } }
end

-- build 110: road width helpers
RoadGraph.DEFAULT_WIDTH = 16
function RoadGraph.widthOf(x1: number, z1: number, x2: number, z2: number): number
	for _, s in RoadGraph.STREETS do
		if (s[1] == x1 and s[2] == z1 and s[3] == x2 and s[4] == z2) or (s[1] == x2 and s[2] == z2 and s[3] == x1 and s[4] == z1) then
			return s[5] or RoadGraph.DEFAULT_WIDTH
		end
	end
	return RoadGraph.DEFAULT_WIDTH
end
-- The widest street whose paved area covers (x, z), padded by `pad`; returns its half width, the
-- street, and how far (x, z) is from the centre line. nil if not on any street.
function RoadGraph.onRoad(x: number, z: number, pad: number): (number?, { number }?, number?)
	local bestHalf, bestS, bestOff = nil, nil, nil
	for _, s in RoadGraph.STREETS do
		local half = (s[5] or RoadGraph.DEFAULT_WIDTH) / 2
		local x1, z1, x2, z2 = s[1], s[2], s[3], s[4]
		local off, inside
		if x1 == x2 then
			off = x - x1
			inside = z >= math.min(z1, z2) - half and z <= math.max(z1, z2) + half
		else
			off = z - z1
			inside = x >= math.min(x1, x2) - half and x <= math.max(x1, x2) + half
		end
		if inside and math.abs(off) < half + pad and (bestHalf == nil or half > bestHalf) then
			bestHalf, bestS, bestOff = half, s, off
		end
	end
	return bestHalf, bestS, bestOff
end
-- Push a roadside thing (sign, lamp, tree) off the paved road onto the verge: moves it straight
-- out from the centre line until it is `pad` studs clear of the edge. Repeats for crossing streets.
function RoadGraph.toVerge(x: number, z: number, pad: number): (number, number)
	for _ = 1, 4 do
		local half, s, off = RoadGraph.onRoad(x, z, pad)
		if not half or not s or off == nil then
			break
		end
		local sign = if off >= 0 then 1 else -1
		if s[1] == s[3] then
			x = s[1] + sign * (half + pad)
		else
			z = s[2] + sign * (half + pad)
		end
	end
	return x, z
end

function RoadGraph.length(path: { P }): number
	local total = 0
	for k = 2, #path do
		total += dist(path[k - 1], path[k])
	end
	return total
end

return RoadGraph
