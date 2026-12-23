-- ArcadeGames.luau (build 115)
-- Owner: "add arcade place with 5 simple but top 5 all time real arcade games ... like in Yakuza
-- games! If not able due to copyright, make similar versions close but legal."
-- Our own games in the classic styles (game ideas are free to use; names, characters and art are
-- not, so everything here is original): MAZE MUNCHER (maze chase), STAR DEFENDER (alien waves),
-- BRICK BUSTER (paddle and ball), BLOCK STACK (falling blocks), ROAD HOPPER (cross road and river).
-- Each game is pure Luau: new(seed) -> state, step(state, input, dt), draw(state) -> rects in the
-- game's own units (W x H). The client (Arcade.client.luau) only draws rects and reads keys/buttons.
-- input = { left, right, up, down, a: held booleans; leftP, rightP, upP, downP, aP: pressed this step }

local Arcade = {}

export type Rect = { x: number, y: number, w: number, h: number, c: Color3, round: boolean? }
export type Input = { left: boolean, right: boolean, up: boolean, down: boolean, a: boolean, leftP: boolean, rightP: boolean, upP: boolean, downP: boolean, aP: boolean }

local Color3 = Color3 or (require :: any)("@lune/roblox").Color3
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function rand(st: any): number
	-- small LCG so a game replays the same in tests
	st.seed = (st.seed * 1103515245 + 12345) % 2147483648
	return st.seed / 2147483648
end

-- ======================================================================
-- MAZE MUNCHER: eat every dot, keep away from the 3 chasers. Big dots turn them blue for a while.
-- ======================================================================
local MAZE = {
	"###################",
	"#o.......#.......o#",
	"#.##.###.#.###.##.#",
	"#.................#",
	"#.##.#.#####.#.##.#",
	"#....#...#...#....#",
	"####.### # ###.####",
	"   #.#   G   #.#   ",
	"####.# ##-## #.####",
	"#........G........#",
	"#.##.###.#.###.##.#",
	"#o.#.....P.....#.o#",
	"##.#.#.#####.#.#.##",
	"#....#...#...#....#",
	"###################",
}
local Muncher = {}
Muncher.W, Muncher.H = #MAZE[1], #MAZE
local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local function mazeOpen(st: any, x: number, y: number): boolean
	if x < 1 or x > Muncher.W then
		return true -- tunnel off the side
	end
	local row = st.grid[y]
	if not row then
		return false
	end
	local c = row[x]
	return c ~= "#" and c ~= "-"
end
function Muncher.new(seed: number): any
	local st = { seed = seed, score = 0, lives = 3, level = 1, over = false, grid = {}, dots = 0, scared = 0, t = 0 }
	st.ghosts = {}
	for y, line in MAZE do
		st.grid[y] = {}
		for x = 1, #line do
			local c = string.sub(line, x, x)
			if c == "P" then
				st.px, st.py = x, y
				c = " "
			elseif c == "G" then
				table.insert(st.ghosts, { x = x, y = y, hx = x, hy = y, dx = 0, dy = 0, acc = 0 })
				c = " "
			end
			st.grid[y][x] = c
			if c == "." or c == "o" then
				st.dots += 1
			end
		end
	end
	table.insert(st.ghosts, { x = 8, y = 8, hx = 8, hy = 8, dx = 0, dy = 0, acc = 0.3 }) -- third chaser in the middle box
	st.sx, st.sy = st.px, st.py
	st.dx, st.dy, st.wx, st.wy, st.acc = 0, 0, 0, 0, 0
	return st
end
local function muncherReset(st: any)
	st.px, st.py, st.dx, st.dy, st.wx, st.wy = st.sx, st.sy, 0, 0, 0, 0
	for _, g in st.ghosts do
		g.x, g.y, g.dx, g.dy = g.hx, g.hy, 0, 0
	end
	st.scared = 0
end
function Muncher.step(st: any, inp: Input, dt: number)
	if st.over then
		return
	end
	st.t += dt
	if inp.left then
		st.wx, st.wy = -1, 0
	elseif inp.right then
		st.wx, st.wy = 1, 0
	elseif inp.up then
		st.wx, st.wy = 0, -1
	elseif inp.down then
		st.wx, st.wy = 0, 1
	end
	st.scared = math.max(0, st.scared - dt)
	st.acc += dt * (6.5 + st.level * 0.3)
	while st.acc >= 1 do
		st.acc -= 1
		if (st.wx ~= 0 or st.wy ~= 0) and mazeOpen(st, st.px + st.wx, st.py + st.wy) then
			st.dx, st.dy = st.wx, st.wy
		end
		if mazeOpen(st, st.px + st.dx, st.py + st.dy) then
			st.px += st.dx
			st.py += st.dy
			if st.px < 1 then
				st.px = Muncher.W
			elseif st.px > Muncher.W then
				st.px = 1
			end
		end
		local c = st.grid[st.py][st.px]
		if c == "." then
			st.score += 10
			st.dots -= 1
			st.grid[st.py][st.px] = " "
		elseif c == "o" then
			st.score += 50
			st.dots -= 1
			st.scared = 7
			st.grid[st.py][st.px] = " "
		end
		if st.dots <= 0 then
			local lv, sc, lives = st.level + 1, st.score, st.lives
			local fresh = Muncher.new(st.seed)
			for k, v in fresh do
				st[k] = v
			end
			st.level, st.score, st.lives = lv, sc, lives
			return
		end
	end
	-- chasers: at each square pick the way that gets closest to you (or furthest when blue)
	for i, g in st.ghosts do
		g.acc += dt * (if st.scared > 0 then 3.5 else 4.5 + st.level * 0.35 + i * 0.15)
		while g.acc >= 1 do
			g.acc -= 1
			local best, bestScore = nil, math.huge
			for _, d in DIRS do
				local nx, ny = g.x + d[1], g.y + d[2]
				local back = d[1] == -g.dx and d[2] == -g.dy and (g.dx ~= 0 or g.dy ~= 0)
				if mazeOpen(st, nx, ny) and not back and nx >= 1 and nx <= Muncher.W then
					local dist = (nx - st.px) ^ 2 + (ny - st.py) ^ 2
					local score = if st.scared > 0 then -dist else dist
					score += rand(st) * (if i == 3 then 60 else 12)
					if score < bestScore then
						best, bestScore = d, score
					end
				end
			end
			if best then
				g.dx, g.dy = best[1], best[2]
				g.x += g.dx
				g.y += g.dy
			else
				g.dx, g.dy = -g.dx, -g.dy
			end
		end
		if g.x == st.px and g.y == st.py then
			if st.scared > 0 then
				st.score += 200
				g.x, g.y, g.dx, g.dy = g.hx, g.hy, 0, 0
			else
				st.lives -= 1
				if st.lives <= 0 then
					st.over = true
				else
					muncherReset(st)
				end
				return
			end
		end
	end
end
local GHOST_COLORS = { rgb(230, 80, 80), rgb(240, 160, 200), rgb(90, 200, 220), rgb(240, 170, 80) }
function Muncher.draw(st: any): { Rect }
	local out: { Rect } = {}
	for y, row in st.grid do
		for x, c in row do
			if c == "#" then
				table.insert(out, { x = x - 1, y = y - 1, w = 1, h = 1, c = rgb(40, 60, 170) })
			elseif c == "." then
				table.insert(out, { x = x - 0.6, y = y - 0.6, w = 0.2, h = 0.2, c = rgb(250, 220, 190) })
			elseif c == "o" then
				table.insert(out, { x = x - 0.75, y = y - 0.75, w = 0.5, h = 0.5, c = rgb(250, 220, 190), round = true })
			elseif c == "-" then
				table.insert(out, { x = x - 1, y = y - 0.6, w = 1, h = 0.2, c = rgb(240, 170, 200) })
			end
		end
	end
	local open = math.abs(math.sin(st.t * 12)) > 0.4
	table.insert(out, { x = st.px - 0.95, y = st.py - 0.95, w = 0.9, h = 0.9, c = rgb(250, 220, 60), round = true })
	if open and (st.dx ~= 0 or st.dy ~= 0) then
		-- the mouth: a dark wedge in the way you are going
		table.insert(out, { x = st.px - 0.5 + st.dx * 0.25 - 0.2, y = st.py - 0.5 + st.dy * 0.25 - 0.2, w = 0.4, h = 0.4, c = rgb(0, 0, 0) })
	end
	for i, g in st.ghosts do
		local col = if st.scared > 0 then (if st.scared < 2 and math.floor(st.t * 6) % 2 == 0 then rgb(240, 240, 240) else rgb(60, 80, 230)) else GHOST_COLORS[i]
		table.insert(out, { x = g.x - 0.95, y = g.y - 0.95, w = 0.9, h = 0.9, c = col, round = true })
		table.insert(out, { x = g.x - 0.8, y = g.y - 0.7, w = 0.22, h = 0.25, c = rgb(255, 255, 255) })
		table.insert(out, { x = g.x - 0.45, y = g.y - 0.7, w = 0.22, h = 0.25, c = rgb(255, 255, 255) })
	end
	return out
end

-- ======================================================================
-- STAR DEFENDER: stop the alien waves. Move with left/right, fire with A.
-- ======================================================================
local Defender = {}
Defender.W, Defender.H = 40, 30
function Defender.new(seed: number): any
	local st = { seed = seed, score = 0, lives = 3, level = 1, over = false, x = 20, shot = nil, bombs = {}, t = 0, bombT = 1.5 }
	Defender.wave(st)
	return st
end
function Defender.wave(st: any)
	st.aliens = {}
	for r = 1, 5 do
		for c = 1, 8 do
			table.insert(st.aliens, { x = 4 + c * 3.6, y = 3 + r * 2.4 + math.min(4, st.level - 1), row = r, alive = true })
		end
	end
	st.dir, st.speed = 1, 2.5 + st.level * 0.6
end
function Defender.step(st: any, inp: Input, dt: number)
	if st.over then
		return
	end
	st.t += dt
	if inp.left then
		st.x -= 22 * dt
	end
	if inp.right then
		st.x += 22 * dt
	end
	st.x = math.clamp(st.x, 1.5, Defender.W - 1.5)
	if (inp.aP or inp.a or inp.upP) and not st.shot then
		st.shot = { x = st.x, y = 26.5 }
	end
	if st.shot then
		st.shot.y -= 40 * dt
		if st.shot.y < 0 then
			st.shot = nil
		end
	end
	-- the wave marches; fewer aliens = faster
	local alive, edge = 0, false
	for _, a in st.aliens do
		if a.alive then
			alive += 1
		end
	end
	local speed = st.speed * (1 + (40 - alive) / 14)
	for _, a in st.aliens do
		if a.alive then
			a.x += st.dir * speed * dt
			if (st.dir > 0 and a.x > Defender.W - 2) or (st.dir < 0 and a.x < 2) then
				edge = true
			end
		end
	end
	if edge then
		st.dir = -st.dir
		for _, a in st.aliens do
			a.y += 1
			if a.alive and a.y > 25.5 then
				st.over = true
			end
		end
	end
	-- hits
	if st.shot then
		for _, a in st.aliens do
			if a.alive and math.abs(a.x - st.shot.x) < 1.3 and math.abs(a.y - st.shot.y) < 0.9 then
				a.alive = false
				st.shot = nil
				st.score += (6 - a.row) * 10
				break
			end
		end
	end
	if alive == 0 then
		st.level += 1
		Defender.wave(st)
	end
	-- bombs from a random bottom alien
	st.bombT -= dt
	if st.bombT <= 0 and alive > 0 then
		st.bombT = math.max(0.5, 1.4 - st.level * 0.12) + rand(st) * 0.6
		local pick = math.floor(rand(st) * alive) + 1
		for _, a in st.aliens do
			if a.alive then
				pick -= 1
				if pick == 0 then
					table.insert(st.bombs, { x = a.x, y = a.y + 1 })
					break
				end
			end
		end
	end
	for i = #st.bombs, 1, -1 do
		local b = st.bombs[i]
		b.y += 14 * dt
		if b.y > 27 and b.y < 28.5 and math.abs(b.x - st.x) < 1.5 then
			table.remove(st.bombs, i)
			st.lives -= 1
			if st.lives <= 0 then
				st.over = true
			end
		elseif b.y > Defender.H then
			table.remove(st.bombs, i)
		end
	end
end
local ROW_COLORS = { rgb(230, 90, 120), rgb(240, 160, 80), rgb(240, 220, 90), rgb(120, 220, 120), rgb(110, 190, 240) }
function Defender.draw(st: any): { Rect }
	local out: { Rect } = {}
	local wiggle = math.floor(st.t * 3) % 2
	for _, a in st.aliens do
		if a.alive then
			local col = ROW_COLORS[a.row]
			table.insert(out, { x = a.x - 1.1, y = a.y - 0.5, w = 2.2, h = 1, c = col })
			table.insert(out, { x = a.x - 1.3 + wiggle * 0.3, y = a.y + 0.4, w = 0.5, h = 0.5, c = col })
			table.insert(out, { x = a.x + 0.8 - wiggle * 0.3, y = a.y + 0.4, w = 0.5, h = 0.5, c = col })
			table.insert(out, { x = a.x - 0.6, y = a.y - 0.25, w = 0.3, h = 0.3, c = rgb(20, 20, 30) })
			table.insert(out, { x = a.x + 0.3, y = a.y - 0.25, w = 0.3, h = 0.3, c = rgb(20, 20, 30) })
		end
	end
	table.insert(out, { x = st.x - 1.5, y = 27.6, w = 3, h = 1, c = rgb(120, 230, 140) })
	table.insert(out, { x = st.x - 0.3, y = 26.8, w = 0.6, h = 0.9, c = rgb(120, 230, 140) })
	if st.shot then
		table.insert(out, { x = st.shot.x - 0.15, y = st.shot.y - 0.6, w = 0.3, h = 1.2, c = rgb(255, 255, 255) })
	end
	for _, b in st.bombs do
		table.insert(out, { x = b.x - 0.2, y = b.y - 0.5, w = 0.4, h = 1, c = rgb(250, 120, 90) })
	end
	table.insert(out, { x = 0, y = 29, w = Defender.W, h = 0.2, c = rgb(120, 230, 140) })
	return out
end

-- ======================================================================
-- BRICK BUSTER: bounce the ball with the paddle and break every brick. A launches the ball.
-- ======================================================================
local Bricks = {}
Bricks.W, Bricks.H = 30, 40
function Bricks.new(seed: number): any
	local st = { seed = seed, score = 0, lives = 3, level = 1, over = false, px = 15, pw = 6, held = true, bx = 15, by = 36, vx = 0, vy = 0 }
	Bricks.wall(st)
	return st
end
function Bricks.wall(st: any)
	st.bricks = {}
	for r = 1, 6 do
		for c = 1, 10 do
			table.insert(st.bricks, { x = (c - 1) * 3, y = 4 + r * 1.5, row = r, alive = true })
		end
	end
	st.held = true
end
function Bricks.step(st: any, inp: Input, dt: number)
	if st.over then
		return
	end
	if inp.left then
		st.px -= 30 * dt
	end
	if inp.right then
		st.px += 30 * dt
	end
	st.px = math.clamp(st.px, st.pw / 2, Bricks.W - st.pw / 2)
	if st.held then
		st.bx, st.by = st.px, 36.4
		if inp.aP or inp.upP then
			st.held = false
			local sp = 20 + st.level * 2
			st.vx, st.vy = sp * 0.45, -sp * 0.89
		end
		return
	end
	local steps = 4
	for _ = 1, steps do
		local h = dt / steps
		st.bx += st.vx * h
		st.by += st.vy * h
		if st.bx < 0.5 then
			st.bx, st.vx = 0.5, math.abs(st.vx)
		elseif st.bx > Bricks.W - 0.5 then
			st.bx, st.vx = Bricks.W - 0.5, -math.abs(st.vx)
		end
		if st.by < 0.5 then
			st.by, st.vy = 0.5, math.abs(st.vy)
		end
		-- paddle: where it hits changes the angle
		if st.vy > 0 and st.by > 36.5 and st.by < 37.6 and math.abs(st.bx - st.px) < st.pw / 2 + 0.5 then
			local off = (st.bx - st.px) / (st.pw / 2)
			local sp = math.sqrt(st.vx ^ 2 + st.vy ^ 2)
			local ang = math.rad(-90 + off * 60)
			st.vx, st.vy = sp * math.cos(ang), sp * math.sin(ang)
			st.by = 36.5
		end
		for _, b in st.bricks do
			if b.alive and st.bx > b.x - 0.5 and st.bx < b.x + 3.5 and st.by > b.y - 0.5 and st.by < b.y + 1.7 then
				b.alive = false
				st.score += (7 - b.row) * 10
				-- bounce off the side we came in from
				local fromSide = math.min(math.abs(st.bx - (b.x - 0.5)), math.abs(st.bx - (b.x + 3.5))) < math.min(math.abs(st.by - (b.y - 0.5)), math.abs(st.by - (b.y + 1.7)))
				if fromSide then
					st.vx = -st.vx
				else
					st.vy = -st.vy
				end
				break
			end
		end
	end
	if st.by > Bricks.H then
		st.lives -= 1
		if st.lives <= 0 then
			st.over = true
		else
			st.held = true
		end
	end
	local left = 0
	for _, b in st.bricks do
		if b.alive then
			left += 1
		end
	end
	if left == 0 then
		st.level += 1
		Bricks.wall(st)
	end
end
local BRICK_COLORS = { rgb(220, 80, 80), rgb(240, 150, 70), rgb(240, 210, 80), rgb(110, 200, 110), rgb(90, 170, 230), rgb(160, 120, 220) }
function Bricks.draw(st: any): { Rect }
	local out: { Rect } = {}
	for _, b in st.bricks do
		if b.alive then
			table.insert(out, { x = b.x + 0.1, y = b.y, w = 2.8, h = 1.2, c = BRICK_COLORS[b.row] })
		end
	end
	table.insert(out, { x = st.px - st.pw / 2, y = 37, w = st.pw, h = 0.8, c = rgb(230, 230, 240) })
	table.insert(out, { x = st.bx - 0.5, y = st.by - 0.5, w = 1, h = 1, c = rgb(255, 255, 255), round = true })
	return out
end

-- ======================================================================
-- BLOCK STACK: fit the falling shapes together; a full row clears. A or up turns, down drops faster.
-- ======================================================================
local Stack = {}
Stack.W, Stack.H = 10, 20
local SHAPES = {
	{ { 0, 0 }, { 1, 0 }, { 2, 0 }, { 3, 0 } }, -- long
	{ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }, -- square
	{ { 0, 0 }, { 1, 0 }, { 2, 0 }, { 1, 1 } }, -- T
	{ { 0, 0 }, { 1, 0 }, { 2, 0 }, { 0, 1 } }, -- L
	{ { 0, 0 }, { 1, 0 }, { 2, 0 }, { 2, 1 } }, -- J
	{ { 1, 0 }, { 2, 0 }, { 0, 1 }, { 1, 1 } }, -- S
	{ { 0, 0 }, { 1, 0 }, { 1, 1 }, { 2, 1 } }, -- Z
}
local SHAPE_COLORS = { rgb(90, 200, 220), rgb(240, 210, 80), rgb(170, 110, 220), rgb(240, 150, 70), rgb(80, 120, 220), rgb(110, 200, 110), rgb(220, 80, 80) }
function Stack.new(seed: number): any
	local st = { seed = seed, score = 0, lines = 0, level = 1, over = false, board = {}, fall = 0, moveT = 0 }
	for y = 1, Stack.H do
		st.board[y] = {}
	end
	Stack.spawn(st)
	return st
end
local function cells(st: any): { { number } }
	local out = {}
	for _, c in st.cur do
		table.insert(out, { st.cx + c[1], st.cy + c[2] })
	end
	return out
end
local function fits(st: any, shape: { { number } }, cx: number, cy: number): boolean
	for _, c in shape do
		local x, y = cx + c[1], cy + c[2]
		if x < 1 or x > Stack.W or y > Stack.H then
			return false
		end
		if y >= 1 and st.board[y][x] then
			return false
		end
	end
	return true
end
function Stack.spawn(st: any)
	local k = math.floor(rand(st) * #SHAPES) + 1
	st.cur, st.kind, st.cx, st.cy = table.clone(SHAPES[k]), k, 4, 0
	if not fits(st, st.cur, st.cx, st.cy) then
		st.over = true
	end
end
local function rotate(shape: { { number } }): { { number } }
	local out = {}
	for _, c in shape do
		table.insert(out, { 1 - c[2] + 1, c[1] })
	end
	return out
end
function Stack.step(st: any, inp: Input, dt: number)
	if st.over then
		return
	end
	-- left/right: a tap moves one, holding repeats
	st.moveT -= dt
	local dir = if inp.leftP then -1 elseif inp.rightP then 1 else 0
	if dir == 0 and st.moveT <= 0 and (inp.left or inp.right) then
		dir = if inp.left then -1 else 1
	end
	if dir ~= 0 then
		st.moveT = if inp.leftP or inp.rightP then 0.22 else 0.07
		if fits(st, st.cur, st.cx + dir, st.cy) then
			st.cx += dir
		end
	end
	if inp.aP or inp.upP then
		local r = rotate(st.cur)
		for _, kick in { 0, -1, 1, -2, 2 } do
			if fits(st, r, st.cx + kick, st.cy) then
				st.cur, st.cx = r, st.cx + kick
				break
			end
		end
	end
	local gravity = math.max(0.08, 0.6 - (st.level - 1) * 0.05)
	st.fall += dt
	if inp.down then
		st.fall += dt * 12
	end
	while st.fall >= gravity do
		st.fall -= gravity
		if fits(st, st.cur, st.cx, st.cy + 1) then
			st.cy += 1
		else
			for _, c in cells(st) do
				if c[2] >= 1 then
					st.board[c[2]][c[1]] = st.kind
				else
					st.over = true
				end
			end
			-- clear full rows
			local cleared = 0
			local y = Stack.H
			while y >= 1 do
				local full = true
				for x = 1, Stack.W do
					if not st.board[y][x] then
						full = false
						break
					end
				end
				if full then
					table.remove(st.board, y)
					table.insert(st.board, 1, {})
					cleared += 1
				else
					y -= 1
				end
			end
			st.score += ({ 0, 100, 300, 500, 800 })[cleared + 1] * st.level
			st.lines += cleared
			st.level = 1 + st.lines // 10
			if not st.over then
				Stack.spawn(st)
			end
			break
		end
	end
end
function Stack.draw(st: any): { Rect }
	local out: { Rect } = {}
	for y = 1, Stack.H do
		for x = 1, Stack.W do
			local k = st.board[y][x]
			if k then
				table.insert(out, { x = x - 1 + 0.05, y = y - 1 + 0.05, w = 0.9, h = 0.9, c = SHAPE_COLORS[k] })
			end
		end
	end
	-- ghost: where the piece will land
	local gy = st.cy
	while fits(st, st.cur, st.cx, gy + 1) do
		gy += 1
	end
	for _, c in st.cur do
		table.insert(out, { x = st.cx + c[1] - 1 + 0.3, y = gy + c[2] - 1 + 0.3, w = 0.4, h = 0.4, c = rgb(90, 90, 110) })
	end
	for _, c in cells(st) do
		if c[2] >= 1 then
			table.insert(out, { x = c[1] - 1 + 0.05, y = c[2] - 1 + 0.05, w = 0.9, h = 0.9, c = SHAPE_COLORS[st.kind] })
		end
	end
	return out
end

-- ======================================================================
-- ROAD HOPPER: hop across the road and the river to the 5 homes at the top. Ride the logs!
-- ======================================================================
local Hopper = {}
Hopper.W, Hopper.H = 13, 13
-- rows (y): 1 homes, 2-6 river, 7 grass, 8-12 road, 13 start
local LANES = {
	[2] = { kind = "log", speed = 2.2, len = 3, gap = 6 },
	[3] = { kind = "log", speed = -1.6, len = 4, gap = 7 },
	[4] = { kind = "log", speed = 2.8, len = 2, gap = 5 },
	[5] = { kind = "log", speed = -2.0, len = 3, gap = 6 },
	[6] = { kind = "log", speed = 1.4, len = 5, gap = 7 },
	[8] = { kind = "car", speed = -3.0, len = 2, gap = 6 },
	[9] = { kind = "car", speed = 2.2, len = 1, gap = 5 },
	[10] = { kind = "car", speed = -1.8, len = 3, gap = 7 },
	[11] = { kind = "car", speed = 3.4, len = 1, gap = 6 },
	[12] = { kind = "car", speed = -2.4, len = 2, gap = 5 },
}
local HOMES = { 1.5, 4, 6.5, 9, 11.5 }
function Hopper.new(seed: number): any
	local st = { seed = seed, score = 0, lives = 3, level = 1, over = false, t = 0, timer = 30, homes = {}, best = 13 }
	st.x, st.y = 6.5, 13
	return st
end
local function laneXs(st: any, y: number): { number }
	local lane = LANES[y]
	local out = {}
	if not lane then
		return out
	end
	local period = lane.len + lane.gap
	local shift = (st.t * lane.speed * (1 + (st.level - 1) * 0.15)) % period
	for k = -1, math.ceil(Hopper.W / period) + 1 do
		table.insert(out, k * period + shift + y * 1.7 % period)
	end
	return out
end
local function hopperDie(st: any)
	st.lives -= 1
	if st.lives <= 0 then
		st.over = true
	end
	st.x, st.y, st.timer, st.best = 6.5, 13, 30, 13
end
function Hopper.step(st: any, inp: Input, dt: number)
	if st.over then
		return
	end
	st.t += dt
	st.timer -= dt
	if st.timer <= 0 then
		hopperDie(st)
		return
	end
	if inp.upP then
		st.y -= 1
		if st.y < st.best then
			st.best = st.y
			st.score += 10
		end
	elseif inp.downP and st.y < 13 then
		st.y += 1
	elseif inp.leftP then
		st.x = math.max(0.5, st.x - 1)
	elseif inp.rightP then
		st.x = math.min(Hopper.W - 0.5, st.x + 1)
	end
	local lane = LANES[st.y]
	if st.y == 1 then
		-- reached the top: is it an empty home?
		for i, hx in HOMES do
			if math.abs(st.x - hx) < 0.9 and not st.homes[i] then
				st.homes[i] = true
				st.score += 50 + math.floor(st.timer) * 2
				local all = true
				for k = 1, #HOMES do
					if not st.homes[k] then
						all = false
					end
				end
				if all then
					st.level += 1
					st.homes = {}
					st.score += 200
				end
				st.x, st.y, st.timer, st.best = 6.5, 13, 30, 13
				return
			end
		end
		hopperDie(st)
		return
	end
	if lane then
		local on = false
		for _, lx in laneXs(st, st.y) do
			if st.x > lx - 0.35 and st.x < lx + lane.len + 0.35 then
				on = true
			end
		end
		if lane.kind == "car" and on then
			hopperDie(st)
		elseif lane.kind == "log" then
			if not on then
				hopperDie(st) -- splash
			else
				st.x += lane.speed * (1 + (st.level - 1) * 0.15) * dt
				if st.x < 0 or st.x > Hopper.W then
					hopperDie(st)
				end
			end
		end
	end
end
function Hopper.draw(st: any): { Rect }
	local out: { Rect } = {}
	table.insert(out, { x = 0, y = 0, w = Hopper.W, h = 1, c = rgb(40, 110, 60) })
	table.insert(out, { x = 0, y = 1, w = Hopper.W, h = 5, c = rgb(40, 80, 160) })
	table.insert(out, { x = 0, y = 6, w = Hopper.W, h = 1, c = rgb(90, 150, 80) })
	table.insert(out, { x = 0, y = 7, w = Hopper.W, h = 5, c = rgb(50, 50, 56) })
	table.insert(out, { x = 0, y = 12, w = Hopper.W, h = 1, c = rgb(90, 150, 80) })
	for i, hx in HOMES do
		table.insert(out, { x = hx - 0.6, y = 0.1, w = 1.2, h = 0.8, c = if st.homes[i] then rgb(120, 220, 120) else rgb(30, 60, 40) })
	end
	for y, lane in LANES do
		for _, lx in laneXs(st, y) do
			if lane.kind == "log" then
				table.insert(out, { x = lx, y = y - 1 + 0.15, w = lane.len, h = 0.7, c = rgb(130, 90, 50) })
			else
				local col = ({ rgb(220, 80, 80), rgb(240, 200, 80), rgb(110, 170, 230), rgb(200, 200, 210), rgb(160, 110, 210) })[y % 5 + 1]
				table.insert(out, { x = lx, y = y - 1 + 0.15, w = lane.len, h = 0.7, c = col })
			end
		end
	end
	table.insert(out, { x = st.x - 0.4, y = st.y - 0.9, w = 0.8, h = 0.8, c = rgb(120, 230, 100), round = true })
	return out
end

Arcade.GAMES = {
	{ id = "muncher", title = "MAZE MUNCHER", game = Muncher, color = rgb(240, 200, 60), per = 400,
		how = "Arrows/WASD or the pad to steer. Eat every dot. Big dots make the chasers blue: eat them for 200!",
		fact = "Maze chase games became famous in 1980. Pac-Man was the most famous: its designer, Toru Iwatani, wanted a game that everyone would enjoy." },
	{ id = "defender", title = "STAR DEFENDER", game = Defender, color = rgb(120, 230, 140), per = 300,
		how = "Left/right to move, A (or Space) to fire. Stop the wave before it lands!",
		fact = "Space Invaders (1978) was one of the first big arcade hits. The aliens speed up as you shoot them because the computer had less to draw!" },
	{ id = "bricks", title = "BRICK BUSTER", game = Bricks, color = rgb(240, 150, 70), per = 300,
		how = "Left/right to move the paddle, A to launch. Hit the ball with the paddle's edge to aim it.",
		fact = "Breakout (1976) was a paddle-and-bricks game. Steve Wozniak, who later co-founded Apple, helped design it." },
	{ id = "stack", title = "BLOCK STACK", game = Stack, color = rgb(90, 200, 220), per = 500,
		how = "Left/right to move, A or up to turn, down to drop faster. Fill a whole row to clear it.",
		fact = "The falling-blocks puzzle Tetris was made in 1984 by Alexey Pajitnov, a computer scientist in Moscow. The shapes are tetrominoes: 4 squares each." },
	{ id = "hopper", title = "ROAD HOPPER", game = Hopper, color = rgb(120, 220, 100), per = 250,
		how = "Tap up to hop forward. Dodge the cars, ride the logs across the river, fill all 5 homes.",
		fact = "Frogger (1981) was about getting a frog across a busy road and river. Always cross real roads at a crossing and look both ways!" },
}

function Arcade.byId(id: string): any
	for _, g in Arcade.GAMES do
		if g.id == id then
			return g
		end
	end
	return nil
end

-- Tickets for a score (shared by client display and server award), at most 5 a game.
function Arcade.tickets(id: string, score: number): number
	local g = Arcade.byId(id)
	if not g then
		return 0
	end
	return math.clamp(score // g.per, 0, 5)
end

return Arcade
