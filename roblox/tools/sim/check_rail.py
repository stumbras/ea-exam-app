#!/usr/bin/env python3
"""Checks the Genius Express railway (Train.server.luau) for anything in the way: parts or terrain
mountains that reach within 7 studs under the track deck, 6 studs either side of the line.
Usage: python3 tools/sim/check_rail.py world.json"""
import json, math, re, sys
d = json.load(open(sys.argv[1]))
src = open("src/server/Train.server.luau", encoding="utf-8").read()
rail = float(re.search(r"local RAIL = (\d+)", src).group(1))
block = src[src.index("local ROUTE = {"):src.index("}\n", src.index("local ROUTE = {")) + 1]
pts = [(float(a), float(b)) for a, b in re.findall(r"\{ (-?\d+), (-?\d+) \}", block)]
pts.append(pts[0])
parts = [p for p in d["parts"] if not (p.get("group") or "").startswith("Railway") and p["sx"] <= 300 and p["sz"] <= 300
         and p["y"] + p["sy"] / 2 > rail - 7]
fills = [f for f in d["fills"] if f.get("radius") and f["material"] in ("Rock", "Snow", "Grass", "Ground") and f.get("height")
         and f["y"] + f["height"] / 2 > rail - 7]
bad = {}
for (ax, az), (bx, bz) in zip(pts, pts[1:]):
    n = int(math.hypot(bx - ax, bz - az) / 3) + 1
    for i in range(n + 1):
        x, z = ax + (bx - ax) * i / n, az + (bz - az) * i / n
        for p in parts:
            if abs(p["x"] - x) < p["sx"] / 2 + 6 and abs(p["z"] - z) < p["sz"] / 2 + 6:
                bad.setdefault((p["group"], p["name"]), (round(x), round(z), round(p["y"] + p["sy"] / 2, 1)))
        for f in fills:
            if math.hypot(f["x"] - x, f["z"] - z) < f["radius"] + 4:
                bad.setdefault(("terrain", f["material"]), (round(x), round(z), f["y"] + f["height"] / 2))
print(f"railway: {len(pts) - 1} legs at height {rail:g}, {len(bad)} things in the way")
for k, v in list(bad.items())[:30]:
    print("  IN THE WAY:", k, v)
sys.exit(1 if bad else 0)
