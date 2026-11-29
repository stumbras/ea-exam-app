"""Share images (1200x630) for solvinglifewith.com pages: pwa/company/og/<key>.png.
Plain facts only (same numbers as the pages). Run: python3 tools/og_cards.py"""
from PIL import Image, ImageDraw, ImageFont
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "pwa/company/og")
F = "/usr/share/fonts/opentype/inter/Inter-%s.otf"
NAVY, TEAL, MINT, GREY, WHITE = (15, 27, 45), (14, 124, 102), (143, 217, 196), (190, 201, 216), (255, 255, 255)
CARDS = {
  "cit":  ("FREE PRACTICE · NO SIGN-IN", "U.S. Citizenship Test Practice", "All 128 official civics questions for the 2025 test, with Spanish study help"),
  "drive":("FREE PRACTICE · NO SIGN-IN", "Driver's Permit Practice Test", "All 50 states and DC: road signs and rules of the road"),
  "moto": ("FREE PRACTICE · NO SIGN-IN", "Motorcycle Permit Practice Test", "Braking, turning, lane position, gear and hazards"),
  "ea":   ("ENROLLED AGENT EXAM (SEE)", "EA Exam Practice Questions", "3,100+ practice questions across Parts 1, 2 and 3"),
  "s65":  ("SERIES 65 EXAM", "Series 65 Practice Questions", "650+ questions with explanations"),
  "cdl":  ("CDL KNOWLEDGE TESTS", "CDL Permit Test Prep", "General Knowledge, Air Brakes, Combination and endorsements"),
  "default": ("FREE PRACTICE TESTS", "Study for Your License Exam", "Driver's permit, citizenship, Enrolled Agent, Series 65, CDL and more"),
}
def wrap(d, text, font, width):
    words, lines, cur = text.split(), [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if d.textlength(t, font=font) <= width: cur = t
        else: lines.append(cur); cur = w
    return lines + [cur] if cur else lines
def mark():
    p = os.path.join(ROOT, "tmp/logo/logo_orig.png")
    if not os.path.exists(p): return None
    im = Image.open(p).convert("RGBA"); h = im.size[1]
    return im.crop((0, 0, h, h)).resize((96, 96), Image.LANCZOS)
def card(key, kicker, title, sub):
    im = Image.new("RGB", (1200, 630), NAVY); d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 1200, 10], fill=TEAL)
    m = mark()
    if m: im.paste(m, (72, 64), m)
    d.text((184, 84), "Solving Life", font=ImageFont.truetype(F % "Bold", 44), fill=WHITE)
    d.text((72, 214), kicker, font=ImageFont.truetype(F % "SemiBold", 30), fill=MINT)
    ft = ImageFont.truetype(F % "Bold", 74); y = 262
    for l in wrap(d, title, ft, 1056)[:2]: d.text((72, y), l, font=ft, fill=WHITE); y += 86
    fs = ImageFont.truetype(F % "Regular", 34); y += 14
    for l in wrap(d, sub, fs, 1056)[:2]: d.text((72, y), l, font=fs, fill=GREY); y += 46
    d.text((72, 556), "solvinglifewith.com", font=ImageFont.truetype(F % "SemiBold", 32), fill=MINT)
    im.save(os.path.join(OUT, key + ".png"), optimize=True)
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for k, v in CARDS.items(): card(k, *v); print(k, os.path.getsize(os.path.join(OUT, k + ".png")))
