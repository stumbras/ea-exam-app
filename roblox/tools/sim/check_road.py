#!/usr/bin/env python3
"""build 110 (owner: "there's stuff in the road, move it to the side, on the grass"):
lists things that stand ON a drivable road (Asphalt 'Path' parts) in the simulated world.
Road markings, cars, bridges overhead and things meant to be on the road are allowed.
Usage: python3 tools/sim/check_road.py /tmp/world.json"""
import json, math, sys
from collections import Counter
d = json.load(open(sys.argv[1] if len(sys.argv) > 1 else "/tmp/world.json"))
roads = [p for p in d["parts"] if p["name"] in ("Path", "MainRoad", "Road") and p["material"] == "Asphalt"]
ROAD_GROUPS = ("ActivityZones/Paths", "WorldRegions/RegionRoads", "NewYork/NYRoads")
OK_NAMES = {"LaneDash", "RoadEdge", "Path", "Footpath", "Crosswalk", "CrosswalkStripe", "StopLine", "Zebra", "Manhole",
            "Arrow", "RoadArrow", "Marking", "Lane", "Road", "MainRoad", "ParkingLine", "Ramp",
            "Start", "ChargePad", "VehicleSeat", "Body"}  # driving starts and parked cars belong on the road
OK_GROUP_PARTS = ("TownLife", "Traffic", "Cars", "CakeBandit", "Train", "Railway")

def inside(road, x, z, shrink):
    a = math.radians(road.get("rot", 0))
    dx, dz = x - road["x"], z - road["z"]
    # rot is the yaw in degrees; local axes of the road
    lx = dx * math.cos(a) - dz * math.sin(a)
    lz = dx * math.sin(a) + dz * math.cos(a)
    return abs(lx) < road["sx"] / 2 - shrink and abs(lz) < road["sz"] / 2 - shrink

bad = []
for p in d["parts"]:
    if p["group"].startswith(ROAD_GROUPS) or p["name"] in OK_NAMES or p["transparency"] >= 0.95:
        continue
    if any(k in p["group"] for k in OK_GROUP_PARTS):
        continue
    bottom = p["y"] - p["sy"] / 2
    for r in roads:
        top = r["y"] + r["sy"] / 2
        if -0.6 <= bottom - top <= 4 and p["sy"] < 60 and inside(r, p["x"], p["z"], 1.0):
            # flat decals lying on the road (paint) are fine
            if p["sy"] <= 0.25:
                break
            bad.append((p["group"], p["name"], round(p["x"]), round(p["y"]), round(p["z"])))
            break
c = Counter((g, n) for g, n, *_ in bad)
for (g, n), k in c.most_common():
    ex = next(b for b in bad if b[0] == g and b[1] == n)
    print(f"{k:4d}  {g} / {n}   e.g. at {ex[2]},{ex[3]},{ex[4]}")
print(f"{len(bad)} things standing on roads")
sys.exit(1 if bad else 0)
