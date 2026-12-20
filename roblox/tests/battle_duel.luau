-- tests/battle_duel.luau
local BattleDuel = require("../src/shared/BattleDuel")

local function check(cond, msg)
	if not cond then error(msg or "fail") end
end

local s = BattleDuel.new({ "Ann", "Nova", "Pixel" })
check(s.hp.Ann == BattleDuel.MAX_HP and s.kos.Nova == 0, "fresh shields")

-- aims at the rival with the most points, never at itself
check(BattleDuel.target(s, "Ann", { Ann = 50, Nova = 10, Pixel = 30 }) == "Pixel", "aim at leader")
check(BattleDuel.target(s, "Pixel", { Ann = 50, Nova = 10, Pixel = 30 }) == "Ann", "leader is a rival")
-- tie on points: fullest shield, then name
s.hp.Nova = 20
check(BattleDuel.target(s, "Ann", { Nova = 10, Pixel = 10 }) == "Pixel", "tie goes to fullest shield")
s.hp.Nova = BattleDuel.MAX_HP
check(BattleDuel.target(s, "Ann", {}) == "Nova", "full tie goes by name")
check(BattleDuel.target(BattleDuel.new({ "Solo" }), "Solo", {}) == nil, "nobody to aim at")

-- damage, knockout, bonus and recharge
local h = BattleDuel.hit(s, "Ann", "Nova", 20)
check(h and h.hp == 40 and not h.ko and h.bonus == 0, "first hit")
BattleDuel.hit(s, "Ann", "Nova", 20)
local k = BattleDuel.hit(s, "Ann", "Nova", 25)
check(k and k.ko and k.hp == 0 and k.bonus == BattleDuel.KO_BONUS, "knockout")
check(s.hp.Nova == BattleDuel.MAX_HP and s.kos.Ann == 1, "shield recharges, KO counted")

-- bad hits do nothing
check(BattleDuel.hit(s, "Ann", "Ann", 10) == nil, "no self hit")
check(BattleDuel.hit(s, "Ann", "Ghost", 10) == nil, "unknown target")
check(BattleDuel.hit(s, "Ann", "Pixel", 0) == nil, "zero damage")

BattleDuel.leave(s, "Pixel")
check(s.hp.Pixel == nil and BattleDuel.target(s, "Ann", {}) == "Nova", "leaver is not a target")

print("battle_duel ok")
