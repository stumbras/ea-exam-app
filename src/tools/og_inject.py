"""Add og:image + twitter:card to every pwa/company page that has no og:image (idempotent).
Run after the site generators; ship.sh runs it before copying pwa/."""
import glob, os, re, html
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = "https://solvinglifewith.com/og/"
ALT = {"cit": "U.S. Citizenship Test Practice: all 128 civics questions", "drive": "Driver's permit practice test for all 50 states and DC",
       "moto": "Motorcycle permit practice test", "ea": "Enrolled Agent (SEE) exam practice questions", "s65": "Series 65 exam practice questions",
       "cdl": "CDL permit test prep", "default": "Solving Life free license exam practice tests"}
def key(fn):
    f = os.path.basename(fn)
    if f.startswith("citizenship"): return "cit"
    if f.startswith("motorcycle"): return "moto"
    if f.endswith("permit-practice-test.html") or f.startswith("drivers-license"): return "drive"
    if f.startswith("enrolled-agent"): return "ea"
    if f.startswith("series-65"): return "s65"
    if f.startswith("cdl"): return "cdl"
    return "default"
n = 0
for fn in glob.glob(os.path.join(ROOT, "pwa/company/**/*.html"), recursive=True):
    s = open(fn, encoding="utf-8").read()
    if 'property="og:image"' in s or "</head>" not in s or re.search(r'<meta[^>]+name=["\']robots["\'][^>]*noindex', s): continue
    k = key(fn)
    tags = (f'<meta property="og:image" content="{BASE}{k}.png"><meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">'
            f'<meta property="og:image:alt" content="{html.escape(ALT[k])}"><meta name="twitter:card" content="summary_large_image">')
    s = s.replace("</head>", tags + "\n</head>", 1)
    open(fn, "w", encoding="utf-8").write(s); n += 1
print("og tags added:", n)
