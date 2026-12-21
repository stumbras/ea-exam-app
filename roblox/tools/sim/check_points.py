#!/usr/bin/env python3
"""Check every MapPoints destination (Phone + minimap) against the simulated world:
it must be on land (a grass/sand terrain fill or a solid part under it), not in the sea.
Usage: python3 tools/sim/check_points.py world.json"""
import json, re, sys, math
d = json.load(open(sys.argv[1]))
src = open("src/shared/MapPoints.luau", encoding="utf-8").read()
pts = [(m.group(1), float(m.group(2)), float(m.group(3))) for m in re.finditer(r'name = "([^"]+)", icon = "[^"]*", x = (-?[\d.]+), z = (-?[\d.]+)', src)]
def on_fill(x, z):
    for f in d["fills"]:
        if f["material"] not in ("Grass", "Sand", "Rock", "Snow"):
            continue
        if f["kind"] == "FillBlock" and f.get("sx"):
            if abs(x - f["x"]) <= f["sx"] / 2 and abs(z - f["z"]) <= f["sz"] / 2:
                return True
        elif f.get("radius") and math.hypot(x - f["x"], z - f["z"]) <= f["radius"]:
            return True
    return False
def on_part(x, z):
    for p in d["parts"]:
        if p.get("transparency", 0) < 0.9 and p["sx"] >= 6 and p["sz"] >= 6 and abs(x - p["x"]) <= p["sx"] / 2 and abs(z - p["z"]) <= p["sz"] / 2:
            return True
    return False
bad = [(n, x, z) for n, x, z in pts if not (on_fill(x, z) or on_part(x, z))]
print(f"{len(pts)} map points, {len(bad)} not on land")
for b in bad:
    print("  NOT ON LAND:", b)
sys.exit(1 if bad else 0)
