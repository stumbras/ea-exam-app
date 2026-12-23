local B = require("../src/shared/BeachBall")
local Vector3 = (require :: any)("@lune/roblox").Vector3
-- a lob lands where it was aimed
local p, q = Vector3.new(0, 5, 0), Vector3.new(20, 2, 8)
local v = B.lob(p, q, 60, 10)
local land = B.landing(p, v, 60, 2)
assert(land and (land - q).Magnitude < 0.01, "lob lands on target")
-- simulate: ball comes to rest on the sand
local b = B.new(Vector3.new(0, 10, 0), 60, 0.5, 3, 1)
b.vel = Vector3.new(10, 0, 0)
for _ = 1, 600 do B.step(b, 1 / 60, 2) end
assert(math.abs(b.pos.Y - 3) < 0.01, "rests on the sand")
assert(b.vel.Magnitude < 0.5, "sand stops it")
-- the net stops a low ball
local n = { axis = "x", at = 5, top = 8, lo = -10, hi = 10 }
local low = B.new(Vector3.new(0, 4, 0), 60, 0.5, 3, 1)
low.vel = Vector3.new(30, 0, 0)
for _ = 1, 30 do B.step(low, 1 / 60, 2, n) end
assert(low.pos.X < 5, "low ball stopped by the net")
local high = B.new(Vector3.new(0, 6, 0), 60, 0.5, 3, 1)
high.vel = B.lob(high.pos, Vector3.new(14, 3, 0), 60, 9)
for _ = 1, 120 do B.step(high, 1 / 60, 2, n) end
assert(high.pos.X > 5, "a good lob goes over")
-- keeper stays near own goal, striker gets behind the ball
local goal, other = Vector3.new(0, 2, 0), Vector3.new(60, 2, 0)
local k = B.soccerSpot("keeper", Vector3.new(30, 2, 5), goal, other)
assert((k - goal).Magnitude <= 6.01, "keeper near goal")
local st = B.soccerSpot("striker", Vector3.new(30, 2, 0), goal, other)
assert(st.X < 30, "striker behind the ball")
-- open spot avoids the defender
local spot = B.openSpot(Vector3.new(0, 2, 0), Vector3.new(10, 2, 20), { Vector3.new(2, 2, 2) }, 0)
assert((spot - Vector3.new(2, 2, 2)).Magnitude > 8, "aims away from defender")
print("beach ball ok")
