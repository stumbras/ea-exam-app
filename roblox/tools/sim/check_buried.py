#!/usr/bin/env python3
"""Finds visible parts of the region games hidden under the grass. On the region and island land the
grass is filled to y 0 but its surface shows at y 2 (Mac raycast, Dec 21 2026), so a part on grass whose
top is below 1.9 cannot be seen. Checks only the region game folders, where kids must find things.
Usage: python3 tools/sim/check_buried.py world.json"""
import json, math, sys
d = json.load(open(sys.argv[1]))
GROUPS = ("RegionMissions", "RegionFun", "Beaches")
def on_grass(x, z):
    for f in d["fills"]:  # dug out later (swamp basin, ponds): not grass
        if f["material"] in ("Air", "Water") and f["kind"] == "FillBlock" and f.get("sx") and f["y"] >= -8 \
                and abs(x - f["x"]) <= f["sx"] / 2 and abs(z - f["z"]) <= f["sz"] / 2 and f["sx"] < 1000:
            return False
    for f in d["fills"]:
        if f["material"] != "Grass":
            continue
        if f["kind"] == "FillBlock" and f.get("sx"):
            if abs(x - f["x"]) <= f["sx"] / 2 - 4 and abs(z - f["z"]) <= f["sz"] / 2 - 4:
                return True
        elif f.get("radius") and math.hypot(x - f["x"], z - f["z"]) <= f["radius"] - 4:
            return True
    return False
bad = []
for p in d["parts"]:
    g = p.get("group") or ""
    if g.split("/")[0] not in GROUPS:
        continue
    top = p["y"] + p["sy"] / 2
    if p.get("transparency", 0) < 0.9 and -3 < top < 1.9 and on_grass(p["x"], p["z"]):
        bad.append((g, p["name"], round(p["x"]), round(p["z"]), round(top, 2)))
print(f"{len(bad)} region game parts hidden under the grass")
for b in bad[:30]:
    print("  BURIED:", b)
sys.exit(1 if bad else 0)
