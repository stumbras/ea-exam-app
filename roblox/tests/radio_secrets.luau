-- tests/radio_secrets.luau
local S = require("../src/shared/RadioSecrets")
local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end
check(S.count() >= 7, "at least seven secrets")
local ids, unlocks = {}, {}
for i = 1, S.count() do
	local s = S.get(i)
	check(ids[s.id] == nil, "unique id " .. s.id)
	ids[s.id] = true
	unlocks[s.unlock] = true
	check(string.sub(s.text, 1, 8) == "SECRET: ", "announcement is marked")
	check(#s.text <= 140, "fits the radio bar: " .. s.text)
	check(s.tickets >= 1 and s.tickets <= 5, "small ticket reward")
	check(s.radius >= 10, "spot is big enough to find")
	check(math.sqrt(s.x * s.x + s.z * s.z) + s.radius < 190, "spot is on the island")
	check(S.inRange(s, s.x, s.z), "centre counts")
	check(S.inRange(s, s.x + s.radius, s.z), "edge counts")
	check(not S.inRange(s, s.x + s.radius + 1, s.z), "outside does not count")
end
check(S.get(S.count() + 1).id == S.get(1).id, "secrets wrap")
check(S.open(100, 100) and S.open(100, 100 + S.WINDOW), "open during the window")
check(not S.open(100, 101 + S.WINDOW), "closed after the window")
check(not S.open(100, 99), "not open before it starts")
check(S.EVERY > S.WINDOW, "a gap between secrets")
print("radio secrets tests passed")
