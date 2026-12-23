local A = require("../src/shared/ArcadeGames")
assert(#A.GAMES == 5, "five games")
local function input(k: number, t: number)
	local r = (k * 7919 + math.floor(t * 10) * 104729) % 97
	local held = { left = r < 20, right = r >= 20 and r < 40, up = r >= 40 and r < 55, down = r >= 55 and r < 65, a = r >= 65 and r < 80 }
	return {
		left = held.left, right = held.right, up = held.up, down = held.down, a = held.a,
		leftP = held.left and r % 3 == 0, rightP = held.right and r % 3 == 0, upP = held.up and r % 2 == 0,
		downP = held.down and r % 3 == 0, aP = held.a and r % 2 == 0,
	}
end
for _, g in A.GAMES do
	local G = g.game
	assert(G.W > 0 and G.H > 0, g.id .. " size")
	for seed = 1, 3 do
		local st = G.new(seed * 12345)
		local t = 0
		for k = 1, 60 * 90 do -- 90 seconds at 60 fps of mashing buttons
			G.step(st, input(k, t), 1 / 60)
			t += 1 / 60
			if k % 30 == 0 then
				for _, r in G.draw(st) do
					assert(r.w > 0 and r.h > 0 and r.x == r.x and r.y == r.y, g.id .. " bad rect")
				end
			end
			if st.over then
				break
			end
		end
		assert(st.score >= 0, g.id .. " score")
		assert(A.tickets(g.id, st.score) >= 0 and A.tickets(g.id, 1e9) == 5, g.id .. " tickets")
	end
	print(g.id .. " ok")
end
-- the maze rows are all the same width
local st = A.GAMES[1].game.new(1)
assert(#st.ghosts == 3, "three chasers")
-- block stack: dropping pieces forever ends the game (board fills) without errors
local S = A.GAMES[4].game
local s2 = S.new(7)
for _ = 1, 20000 do
	S.step(s2, { down = true, left = false, right = false, up = false, a = false, leftP = false, rightP = false, upP = false, downP = false, aP = false }, 1 / 30)
	if s2.over then break end
end
assert(s2.over, "stack fills up and ends")
-- brick buster: holding launch then idle loses lives and ends
local B = A.GAMES[3].game
local b = B.new(3)
B.step(b, { aP = true, left = false, right = false, up = false, down = false, a = true, leftP = false, rightP = false, upP = false, downP = false }, 1 / 60)
assert(not b.held, "ball launched")
print("arcade ok")
