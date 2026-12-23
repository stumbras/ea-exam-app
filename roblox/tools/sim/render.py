#!/usr/bin/env python3
"""Draw a top-down map of the simulated Becoming Genius island.
Usage: python3 tools/sim/render.py world.json map.jpg [xmin xmax zmin zmax]"""
import json, math, sys
from PIL import Image, ImageDraw, ImageFont

src, dst = sys.argv[1], sys.argv[2]
box = [float(v) for v in sys.argv[3:7]] if len(sys.argv) >= 7 else [-240, 260, -240, 240]
xmin, xmax, zmin, zmax = box
W = 1800
S = W / (xmax - xmin)
H = int((zmax - zmin) * S)
d = json.load(open(src))
d["parts"] = [p for p in d["parts"] if p["class"] != "Terrain"]
img = Image.new("RGB", (W, H), (56, 150, 214))
dr = ImageDraw.Draw(img, "RGBA")
def font(n):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"):
        try: return ImageFont.truetype(p, n)
        except Exception: pass
    return ImageFont.load_default()
F, FS = font(17), font(12)
# North (+z in Roblox) is drawn at the top.
def P(x, z): return ((x - xmin) * S, (zmax - z) * S)
MAT = {"Grass": (74, 160, 80), "Sand": (226, 204, 150), "Rock": (120, 113, 108), "Snow": (241, 245, 249), "Basalt": (68, 64, 60), "Water": (56, 150, 214)}
# Build 84: blocks and balls too (the big map regions), drawn in fill order (water last at its own height)
for f in sorted(d["fills"], key=lambda f: (f["y"] if f["material"] != "Water" or f.get("sx", 0) < 1500 else -999)):
    if f["material"] not in MAT or (f["material"] == "Water" and f.get("sx", 0) >= 1500):
        continue
    col = MAT[f["material"]]
    cx, cz = P(f["x"], f["z"])
    if f["kind"] in ("FillCylinder", "FillBall") and f.get("radius"):
        r = f["radius"] * S
        dr.ellipse([cx - r, cz - r, cx + r, cz + r], fill=col)
    elif f["kind"] == "FillBlock" and f.get("sx"):
        hx, hz = f["sx"] * S / 2, f["sz"] * S / 2
        dr.rectangle([cx - hx, cz - hz, cx + hx, cz + hz], fill=col)
for p in sorted(d["parts"], key=lambda p: p["y"] + p["sy"] / 2):
    a = math.radians(p.get("rot", 0) or 0)
    hx, hz = p["sx"] / 2, p["sz"] / 2
    if p.get("shape") == "Cylinder":  # the plaza disc lies on its side
        hx = hz = max(p["sy"], p["sz"]) / 2
    pts = []
    for ox, oz in ((-hx, -hz), (hx, -hz), (hx, hz), (-hx, hz)):
        rx = ox * math.cos(a) + oz * math.sin(a); rz = -ox * math.sin(a) + oz * math.cos(a)
        pts.append(P(p["x"] + rx, p["z"] + rz))
    alpha = int(255 * (1 - min(max(p.get("transparency") or 0, 0), 0.85)))
    col = (p["r"], p["g"], p["b"], alpha)
    if p.get("shape") == "Cylinder":
        cx, cz = P(p["x"], p["z"]); r = hx * S
        dr.ellipse([cx - r, cz - r, cx + r, cz + r], fill=col, outline=(0, 0, 0, 160))
    else:
        dr.polygon(pts, fill=col, outline=(0, 0, 0, 170))
# Labels: sign text first, then the names of the bigger parts.
seen = []
def put(x, z, text, f, fill):
    px, pz = P(x, z)
    w = dr.textlength(text, font=f)
    r = [px - w / 2 - 3, pz - 9, px + w / 2 + 3, pz + 9]
    for s in seen:
        if not (r[2] < s[0] or s[2] < r[0] or r[3] < s[1] or s[3] < r[1]):
            return False
    seen.append(r)
    dr.rectangle(r, fill=(255, 255, 255, 215))
    dr.text((px - w / 2, pz - 8), text, font=f, fill=fill)
    return True
def clean(t): return " ".join("".join(ch for ch in t if ord(ch) < 0x2190).split())[:34]
for p in d["parts"]:
    if p.get("label") and clean(p["label"]):
        put(p["x"], p["z"], clean(p["label"]), F, (20, 20, 60))
for p in sorted(d["parts"], key=lambda p: -p["sx"] * p["sz"]):
    if p["sx"] * p["sz"] >= 60 and p["name"] not in ("Part",):
        put(p["x"], p["z"], p["name"], FS, (90, 30, 30))
# Compass, scale and grid ticks every 50 studs.
for v in range(int(xmin // 50 * 50), int(xmax) + 1, 50):
    x, _ = P(v, 0); dr.line([x, H - 12, x, H], fill=(255, 255, 255, 255)); dr.text((x + 2, H - 14), str(v), font=FS, fill=(255, 255, 255))
for v in range(int(zmin // 50 * 50), int(zmax) + 1, 50):
    _, z = P(0, v); dr.line([0, z, 12, z], fill=(255, 255, 255, 255)); dr.text((14, z - 7), "z " + str(v), font=FS, fill=(255, 255, 255))
dr.text((W - 150, 10), "N (+z) is up", font=F, fill=(255, 255, 255))
img.save(dst, quality=88)
print("wrote", dst, img.size, len(d["parts"]), "parts")
