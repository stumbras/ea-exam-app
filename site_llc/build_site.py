#!/usr/bin/env python3
"""Build the static solvinglifellc.com pages into llc/.

Blog text and links come from site_llc/wix/, captured from the live Wix site
on December 5, 2026. Run from the repo root: python3 site_llc/build_site.py
"""
import ast, html, json, os, re, sys
sys.path.insert(0, os.path.dirname(__file__))

ROOT = os.path.join(os.path.dirname(__file__), "..", "llc")
WIX = os.path.join(os.path.dirname(__file__), "wix")
SITE = "https://www.solvinglifellc.com"
PHONE = "(720) 640-1644"
TEL = "+17206401644"
EMAIL = "info@solvinglifellc.com"
PARTNER_EMAIL = "info@solvinglifewith.com"
FB = "https://www.facebook.com/solvinglifellc"
MSG = "https://m.me/solvinglifellc"
MSG_ICON = '<svg class="msg" viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><path fill="currentColor" d="M12 2C6.36 2 2 6.13 2 11.2c0 2.9 1.45 5.5 3.72 7.18V22l3.36-1.85c.93.26 1.91.4 2.92.4 5.64 0 10-4.13 10-9.35S17.64 2 12 2zm1.05 12.55-2.55-2.72-4.98 2.72 5.48-5.82 2.61 2.72 4.92-2.72-5.48 5.82z"/></svg>'
CHECK = '<svg class="tick" viewBox="0 0 20 20" width="16" height="16" aria-hidden="true"><circle cx="10" cy="10" r="8.2" fill="none" stroke="currentColor" stroke-width="1.6"/><path d="M6 10.2 8.6 13 14 7.5" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>'
TRUST = f'<ul class="trust-row"><li>{CHECK} IRS Annual Filing Season Program participant</li><li>{CHECK} Authorized IRS e-file provider</li><li>{CHECK} Registered tax preparer (PTIN)</li></ul>'
INTRO_VIDEO = "OCh7EJj8PQw"
E = html.escape

LOGO = '<svg width="36" height="36" viewBox="0 0 36 36" fill="none" aria-hidden="true"><rect x="1" y="1" width="34" height="34" rx="9" stroke="#0F1B2D" stroke-width="2"/><path d="M11 23c2 2 4 3 7 3 4 0 7-2 7-5 0-6-13-3-13-9 0-3 3-5 6-5 3 0 5 1 6 3" stroke="#0E7C66" stroke-width="2.4" stroke-linecap="round"/></svg>'

SERVICES = [
    ("/tax-preparation", "Individual tax returns"),
    ("/self-employed", "Self-employed and small business"),
    ("/itin-services", "ITIN applications and renewals"),
    ("/expat-taxes", "Expat taxes"),
    ("/nonresident-tax", "Nonresident returns (1040-NR)"),
    ("/gambling-taxes", "Gambling and poker taxes"),
    ("/irs-letters", "IRS letters and notices"),
    ("/bookkeeping", "Bookkeeping"),
    ("/investments-crypto-taxes", "Investments and crypto"),
    ("/bookkeeping-services-denver", "Bookkeeping in Denver"),
]
PLACES = [
    ("/tax-preparation-arvada", "Tax preparation in Arvada"),
    ("/tax-preparation-aurora", "Tax preparation in Aurora"),
    ("/tax-preparation-denver", "Tax preparation in Denver"),
    ("/tax-preparation-lakewood", "Tax preparation in Lakewood"),
]
PARTNERS_SOFT_HIDDEN = True
NAV = [("/", "Home"), ("/pricing", "Pricing"), ("/blog", "Blog"), ("/contact", "Contact")]

STATES = ["AL","AK","AZ","AR","CA","CO","CT","DE","DC","FL","GA","HI","ID","IL","IN","IA","KS","KY","LA","ME","MD","MA","MI","MN","MS","MO","MT","NE","NV","NH","NJ","NM","NY","NC","ND","OH","OK","OR","PA","RI","SC","SD","TN","TX","UT","VT","VA","WA","WV","WI","WY","Outside the US"]
STATE_NAMES = {"AL":"Alabama","AK":"Alaska","AZ":"Arizona","AR":"Arkansas","CA":"California","CO":"Colorado","CT":"Connecticut","DE":"Delaware","DC":"District of Columbia","FL":"Florida","GA":"Georgia","HI":"Hawaii","ID":"Idaho","IL":"Illinois","IN":"Indiana","IA":"Iowa","KS":"Kansas","KY":"Kentucky","LA":"Louisiana","ME":"Maine","MD":"Maryland","MA":"Massachusetts","MI":"Michigan","MN":"Minnesota","MS":"Mississippi","MO":"Missouri","MT":"Montana","NE":"Nebraska","NV":"Nevada","NH":"New Hampshire","NJ":"New Jersey","NM":"New Mexico","NY":"New York","NC":"North Carolina","ND":"North Dakota","OH":"Ohio","OK":"Oklahoma","OR":"Oregon","PA":"Pennsylvania","RI":"Rhode Island","SC":"South Carolina","SD":"South Dakota","TN":"Tennessee","TX":"Texas","UT":"Utah","VT":"Vermont","VA":"Virginia","WA":"Washington","WV":"West Virginia","WI":"Wisconsin","WY":"Wyoming","Outside the US":"Outside the United States"}

PRICES = [
    ("Single, simple return (W-2, standard deduction)", "$124"),
    ("Married filing jointly", "$144"),
    ("Any return with children", "$165"),
    ("Self-employed or gig income (Schedule C), added for each business", "+$98"),
    ("Itemized deductions, added", "+$41"),
    ("Investments and stock sales, added", "+$52"),
    ("Crypto sales, swaps and staking", "from +$52"),
    ("Rental property (Schedule E), each", "+$93"),
    ("Nonresident return (Form 1040-NR)", "$175"),
    ("Partnership (1065) or S corporation (1120-S)", "$510"),
    ("Each extra state return", "+$52"),
    ("Past-year or late return, added for each year", "+$77"),
    ("Expat return (Form 2555 or 1116, FBAR, Form 8938)", "From $206"),
    ("ITIN (Form W-7) with a return we prepare", "$155 first person"),
    ("ITIN renewal", "$103 per person"),
    ("IRS notice review", "$77"),
    ("Bookkeeping, monthly close", "from $155/month"),
    ("Bookkeeping with payroll", "from $258/month"),
    ("Bookkeeping cleanup", "$41/hour"),
    ("QuickBooks Online setup", "$155"),
    ("Form 1099-NEC filing", "$15 per contractor"),
    ("Day trader / high-volume trading", "from $258"),
    ("Trader tax-status review", "from $155"),
]

FORM_SERVICES = [
    ("individual", "Individual or family return — from $124"),
    ("self-employed", "Self-employed or gig income — +$98 per business"),
    ("investments", "Investments, stocks, or crypto — from +$52"),
    ("rental", "Rental property — +$93 each"),
    ("nonresident", "Nonresident return (1040-NR) — $175"),
    ("expat", "Expat return — from $206"),
    ("business-return", "Partnership or S corporation — $510"),
    ("itin", "ITIN with a return we prepare — $155 first person"),
    ("gambling", "Casino or gambling winnings — price confirmed first"),
    ("irs-letter", "IRS notice review — $77"),
    ("bookkeeping", "Monthly bookkeeping — from $155/month"),
    ("cleanup", "Bookkeeping cleanup — $41/hour"),
    ("other", "Something else — price confirmed first"),
]

JSONLD = {
    "@context": "https://schema.org",
    "@type": ["AccountingService", "LocalBusiness"],
    "name": "Solving Life LLC",
    "url": SITE + "/",
    "telephone": "+1-720-640-1644",
    "email": EMAIL,
    "image": SITE + "/media/shorts/money.jpg",
    "description": "Online tax preparation and bookkeeping for all 50 states, from a Filipino-American, family-owned practice in Arvada, Colorado.",
    "priceRange": "$124-$510",
    "address": {"@type": "PostalAddress", "streetAddress": "6350 Quitman Ct", "addressLocality": "Arvada", "addressRegion": "CO", "postalCode": "80003", "addressCountry": "US"},
    "areaServed": {"@type": "Country", "name": "United States"},
    "openingHoursSpecification": {"@type": "OpeningHoursSpecification", "dayOfWeek": ["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"], "opens": "05:00", "closes": "23:00"},
    "sameAs": [
        "https://www.youtube.com/@solvinglifellc",
        "https://www.tiktok.com/@solvinglifellc",
        "https://www.instagram.com/solvinglifellc/",
        FB,
        "https://x.com/solvinglifellc",
        "https://www.google.com/maps?cid=8785043262364146768",
        "https://g.page/r/CVBcp01Nvup5ECE/review"
    ]
}

SITEMAP = []

def price_table():
    rows = "".join(f"<tr><td>{E(a)}</td><td><b>{E(b)}</b></td></tr>" for a, b in PRICES)
    return f'<div class="tw"><table class="prices"><thead><tr><th>Service</th><th>Price</th></tr></thead><tbody>{rows}</tbody></table></div><p>These are posted starting prices. Itemized deductions are +$40. A past-year or late return adds $77 for each year. Show us last year&#x27;s preparer bill or any paid preparer&#x27;s written estimate and we beat it by at least $20. We are open to negotiation, and clients who bring referrals always get a discount. You get the full price in writing before any work starts. Our fee is never based on the size of your refund, and we do not take the fee out of your refund.</p>'

def cta():
    return '<div class="row"><a class="btn btn-main" href="/get-started">Start your return</a><a class="btn btn-line" href="/contact" style="color:#0F1B2D;border-color:#5B6B82">Text or email us</a></div>'

def page(path, title, desc, body, robots=""):
    canon = SITE + ("/" if path == "/" else path)
    nav_bits = []
    for h, t in NAV:
        current = ' aria-current="page"' if h == path else ""
        nav_bits.append(f'<a href="{h}"{current}>{t}</a>')
        if h == "/":
            menu = "".join(f'<a href="{sh}">{E(st)}</a>' for sh, st in SERVICES)
            nav_bits.append(f'<details><summary>Services</summary><div class="menu">{menu}</div></details>')
    nav = "".join(nav_bits)
    foot_s = "".join(f'<a href="{h}">{E(t)}</a>' for h, t in SERVICES)
    foot_p = "".join(f'<a href="{h}">{E(t)}</a>' for h, t in PLACES)
    robots_tag = f'<meta name="robots" content="{robots}">' if robots else ""
    partner = path == "/partners"
    body_class = ' class="partners"' if partner else ""
    partner_css = '\n<link rel="stylesheet" href="/partners-bold.css">' if partner else ""
    head_join = '<a class="btn btn-main" href="#join">Join the founding-partner list</a>' if partner else '<a class="btn btn-main" href="/get-started">Start your return</a>'
    portal_link = "" if partner else '<a class="portal" id="client-portal" href="/contact">Client portal</a>'
    msg_link = "" if partner else f'<a class="icon-btn msg-btn" href="{MSG}" aria-label="Messenger">{MSG_ICON}<span>Messenger</span></a>'
    quote_link = '<a class="btn btn-main" href="#join">Join the list</a>' if partner else '<a class="btn btn-main" href="/get-started">Get a written quote</a>'
    reach_link = '<a href="#join">Join the list</a>' if partner else '<a href="/get-started">Get a written quote</a>'
    review_p = "" if partner else '<p><a href="https://g.page/r/CVBcp01Nvup5ECE/review">Read our Google reviews</a></p>'
    review_line = "" if partner else ' · <a href="https://g.page/r/CVBcp01Nvup5ECE/review">Read our Google reviews</a>'
    bar = f'<div class="bar"><a href="mailto:{PARTNER_EMAIL}">{PARTNER_EMAIL}</a></div>' if partner else f'<div class="bar">We answer 7 days a week, 5 AM to 11 PM Mountain · <a href="sms:{TEL}">Text {PHONE}</a> · <a href="{MSG}">Messenger</a> · <a href="mailto:{EMAIL}">{EMAIL}</a></div>'
    text_btn = "" if partner else f'<a class="icon-btn" href="sms:{TEL}" aria-label="Text us {PHONE}">Text</a>'
    contact_block = f'''<section class="contact"><div class="wrap">
<div class="col"><h2>Email us</h2>
<div class="row">{quote_link}<a class="btn btn-line" href="mailto:{PARTNER_EMAIL}">Email {PARTNER_EMAIL}</a></div></div>
<div class="col"><h3>Contact</h3><a class="big" href="mailto:{PARTNER_EMAIL}">{PARTNER_EMAIL}</a><p>Solving Life LLC<br>Colorado</p></div>
</div></section>''' if partner else f'''<section class="contact"><div class="wrap">
<div class="col"><h2>Text, Messenger or email</h2><p>We answer 7 days a week, 5 AM to 11 PM Mountain.</p>
<div class="row">{quote_link}<a class="btn btn-line" href="sms:{TEL}">Text us</a><a class="btn btn-line msg-btn" href="{MSG}">{MSG_ICON} Messenger</a></div></div>
<div class="col"><h3>Contact</h3><a class="big" href="mailto:{EMAIL}">{EMAIL}</a><a class="big" href="sms:{TEL}">{PHONE} · text</a><a class="big" href="{MSG}">Messenger</a><p>Solving Life LLC<br>6350 Quitman Ct, Arvada, CO 80003<br>All 50 states.</p>{review_p}</div>
</div></section>'''
    foot_contacts = f'<p><a href="mailto:{PARTNER_EMAIL}">{PARTNER_EMAIL}</a></p>' if partner else f'<p><a href="sms:{TEL}">Text {PHONE}</a> · <a href="{MSG}">Messenger</a> · <a href="mailto:{EMAIL}">{EMAIL}</a>{review_line}</p>'
    foot_note = "General information, not tax or legal advice." if partner else "General information, not tax or legal advice. We answer 7 days a week, 5 AM to 11 PM Mountain."
    reach_bits = f'<a href="mailto:{PARTNER_EMAIL}">Email</a>' if partner else f'<a href="sms:{TEL}">Text us</a>\n<a href="{MSG}">{MSG_ICON} Messenger</a>\n<a href="mailto:{EMAIL}">Email</a>'
    msg_social = "" if partner else f'<a href="{MSG}" aria-label="Messenger">{MSG_ICON}</a>'
    login_head = '<span id="partner-login-head"></span>' if partner else ""
    login_foot = '<span id="partner-login-foot"></span>' if partner else ""
    ld = {
        "@context": "https://schema.org",
        "@type": "Service",
        "name": "Solving Life Tax office package",
        "provider": {"@type": "Organization", "name": "Solving Life LLC"},
        "areaServed": "US",
        "description": "Professional tax software, bank-product enrollment help, training and support for independent tax offices. $300 per office per season, or 4 payments of $75 with Klarna for 12 months.",
        "offers": [
            {"@type": "Offer", "name": "Office package", "price": "300", "priceCurrency": "USD", "description": "$300 per office, per season"},
            {"@type": "Offer", "name": "Monthly plan", "price": "25", "priceCurrency": "USD", "description": "$25 a month for 12 months, no interest"}
        ]
    } if partner else JSONLD
    doc = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{E(title)}</title>
<meta name="description" content="{E(desc)}">
<link rel="canonical" href="{canon}">
{robots_tag}
<meta property="og:title" content="{E(title)}">
<meta property="og:description" content="{E(desc)}">
<meta property="og:url" content="{canon}">
<meta property="og:site_name" content="Solving Life LLC">
<meta property="og:type" content="website">
<meta name="twitter:card" content="summary">
<link rel="preload" href="/fonts/fraunces-600.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="/fonts/outfit-400.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="/style.css">{partner_css}
<script type="application/ld+json">{json.dumps(ld, ensure_ascii=False)}</script>
</head>
<body{body_class}>
<a class="skip" href="#content">Skip to content</a>
{bar}
<header class="top"><div class="wrap">
<a class="brand" href="/">{LOGO}Solving Life LLC</a>
<button class="nav-toggle" type="button" aria-expanded="false" aria-controls="site-nav">Menu</button>
<nav class="main" id="site-nav" aria-label="Main">{nav}</nav>
<div class="head-cta">
{text_btn}
{msg_link}
{portal_link}{login_head}
{head_join}
</div>
</div></header>
<main id="content">
{body}
</main>
{contact_block}
<footer class="bottom"><div class="wrap" style="flex-direction:column;gap:18px">
<div style="display:flex;flex-wrap:wrap;gap:36px">
<nav aria-label="Services" style="display:flex;flex-direction:column;gap:8px"><b>Services</b>{foot_s}</nav>
<nav aria-label="Places" style="display:flex;flex-direction:column;gap:8px"><b>Metro Denver, online</b>{foot_p}<a href="/what-to-bring">What to bring</a><a href="/pay-an-invoice">Pay an invoice</a><a href="/apps">Free apps</a></nav>
<nav aria-label="More" style="display:flex;flex-direction:column;gap:8px"><b>Solving Life</b>
<a href="/about">About</a><a href="/videos">Videos</a><a href="/faq">FAQ</a><a href="/blog">Blog</a><a href="/privacy">Privacy</a><a href="/terms">Terms</a><a href="/disclaimer">Disclaimer</a><a href="/accessibility">Accessibility</a><a href="https://study.solvinglifewith.com/">Study apps</a>{login_foot}</nav>
</div>
<div class="socials" aria-label="Social profiles">
<a href="https://www.youtube.com/@solvinglifellc" aria-label="YouTube">▶</a>
<a href="https://www.instagram.com/solvinglifellc/" aria-label="Instagram">◎</a>
<a href="{FB}" aria-label="Facebook">f</a>
<a href="https://www.tiktok.com/@solvinglifellc" aria-label="TikTok">♪</a>
<a href="https://x.com/solvinglifellc" aria-label="X">𝕏</a>
<a href="https://www.google.com/maps?cid=8785043262364146768" aria-label="Google Business">G</a>
{msg_social}
</div>
{foot_contacts}
<span>© 2026 Solving Life LLC, a Colorado limited liability company. Not a law firm and not affiliated with the IRS. {foot_note}</span>
</div></footer>
<div class="reach">
<button class="reach-toggle btn btn-main" type="button" aria-expanded="false" aria-controls="reach-panel">Quick reach</button>
<div class="reach-panel" id="reach-panel" hidden>
{reach_bits}
{reach_link}
</div>
</div>
<dialog class="yt-modal" id="yt-modal"><button type="button" class="yt-close">Close</button><div id="yt-slot"></div></dialog>
<script>
function ytFrame(id, title) {{
  var f = document.createElement("iframe");
  f.src = "https://www.youtube-nocookie.com/embed/" + id + "?autoplay=1";
  f.title = title || "Video";
  f.allow = "autoplay; encrypted-media; picture-in-picture";
  f.allowFullscreen = true;
  return f;
}}
document.querySelectorAll("button.yt").forEach(function (b) {{
  b.addEventListener("click", function () {{
    if (b.getAttribute("data-modal") === "1") {{
      var slot = document.getElementById("yt-slot");
      var modal = document.getElementById("yt-modal");
      slot.replaceChildren(ytFrame(b.getAttribute("data-yt"), b.getAttribute("aria-label")));
      modal.showModal();
      return;
    }}
    b.replaceWith(ytFrame(b.getAttribute("data-yt"), b.getAttribute("aria-label")));
  }});
}});
var modal = document.getElementById("yt-modal");
if (modal) modal.addEventListener("close", function () {{ document.getElementById("yt-slot").replaceChildren(); }});
var closer = document.querySelector(".yt-close");
if (closer) closer.addEventListener("click", function () {{ modal.close(); }});
var toggle = document.querySelector(".nav-toggle");
var siteNav = document.getElementById("site-nav");
if (toggle && siteNav) toggle.addEventListener("click", function () {{
  var open = siteNav.classList.toggle("open");
  toggle.setAttribute("aria-expanded", open ? "true" : "false");
}});
var reachBtn = document.querySelector(".reach-toggle");
var reachPanel = document.getElementById("reach-panel");
function setReach(open) {{
  if (open) reachPanel.removeAttribute("hidden"); else reachPanel.setAttribute("hidden", "");
  reachBtn.setAttribute("aria-expanded", open ? "true" : "false");
}}
if (reachBtn && reachPanel) {{
  reachBtn.addEventListener("click", function () {{ setReach(reachPanel.hasAttribute("hidden")); }});
  if (location.hash === "#reach") setReach(true);
}}
document.querySelectorAll("form.stack").forEach(function (form) {{
  var started = form.querySelector("input[name=started]");
  if (started && !started.value) started.value = String(Date.now());
}});
document.querySelectorAll("form.estimator").forEach(function (form) {{
  function money(n) {{ return "$" + n; }}
  function total() {{
    var n = Number(form.querySelector("[name=base]").value || 120);
    form.querySelectorAll("[data-add]").forEach(function (box) {{ if (box.checked) n += Number(box.getAttribute("data-add")); }});
    form.querySelectorAll("[data-each]").forEach(function (input) {{ n += Number(input.value || 0) * Number(input.getAttribute("data-each")); }});
    return n;
  }}
  function labels() {{
    var bits = [form.querySelector("[name=base]").selectedOptions[0].text];
    form.querySelectorAll("[data-add]").forEach(function (box) {{ if (box.checked) bits.push(box.parentNode.textContent.trim()); }});
    form.querySelectorAll("[data-each]").forEach(function (input) {{ if (Number(input.value) > 0) bits.push(input.parentNode.textContent.trim() + " x " + input.value); }});
    return bits.join("; ");
  }}
  function paint() {{
    var n = total();
    var out = form.querySelector("[data-total]");
    if (out) out.textContent = money(n);
    var link = form.querySelector("[data-quote]");
    if (link) link.href = "/get-started?service=individual&note=" + encodeURIComponent("Estimate " + money(n) + ": " + labels() + ". This is an estimate from the posted prices.");
  }}
  form.addEventListener("change", paint);
  form.addEventListener("input", paint);
  paint();
}});
</script>
<script type="module">
import {{ CLIENT_PORTAL_URL, SECURE_UPLOAD_URL }} from "/config.js";
var portal = document.getElementById("client-portal");
var url = (CLIENT_PORTAL_URL || SECURE_UPLOAD_URL || "");
if (portal && url.indexOf("https://") === 0) portal.href = url;
</script>
</body>
</html>
"""
    rel = "index.html" if path == "/" else path.strip("/") + ".html"
    dest = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with open(dest, "w") as f:
        f.write(doc)
    if not robots:
        SITEMAP.append((path, canon))

def h1(text):
    return f'<h1 style="margin:0;font-size:clamp(32px,5vw,52px);line-height:1.1">{E(text)}</h1>'

def prose(paragraphs, heads=None):
    return "".join(f"<p>{E(p)}</p>" for p in paragraphs)

def state_options():
    return "".join(f'<option value="{E(s)}">{E(STATE_NAMES.get(s, s))}</option>' for s in STATES)

def form_script():
    return """<script>
document.querySelectorAll("form.stack").forEach(function (form) {
  var started = form.querySelector("input[name=started]");
  if (started) started.value = String(Date.now());
});
</script>
<script type="module">
import { TURNSTILE_SITE_KEY, SERVICES } from "/config.js";
var price = document.getElementById("price");
var select = document.getElementById("service");
var params = new URLSearchParams(location.search);
if (select && params.get("service")) select.value = params.get("service");
var situation = document.getElementById("situation");
if (situation && params.get("note") && !situation.value) situation.value = params.get("note");
if (select && SERVICES) {
  select.addEventListener("change", function () {
    var row = SERVICES.find(function (s) { return s.id === select.value; });
    if (price) price.textContent = row ? row.price : "";
  });
  select.dispatchEvent(new Event("change"));
}
if (TURNSTILE_SITE_KEY) {
  var s = document.createElement("script");
  s.src = "https://challenges.cloudflare.com/turnstile/v0/api.js";
  s.async = true;
  s.onload = function () { if (window.turnstile) turnstile.render("#turnstile", { sitekey: TURNSTILE_SITE_KEY }); };
  document.head.appendChild(s);
}
</script>"""

def intake_form(action_page):
    opts = "".join(f'<option value="{i}">{E(l)}</option>' for i, l in FORM_SERVICES)
    return f"""<form class="stack" action="/api/intake" method="post">
<p class="hp"><label for="company_website">Company website</label><input id="company_website" name="company_website" tabindex="-1" autocomplete="off"></p>
<input type="hidden" name="kind" value="intake">
<input type="hidden" name="page" value="{action_page}">
<input type="hidden" name="started" value="">
<label for="service">Service</label>
<select id="service" name="service" required><option value="">Choose a service</option>{opts}</select>
<p id="price" class="pricebox" role="status">Choose a service to see the posted price.</p>
<label for="name">Name</label><input id="name" name="name" required autocomplete="name" maxlength="120">
<label for="email">Email</label><input id="email" name="email" type="email" required autocomplete="email" maxlength="190">
<label for="mobile">Mobile number for texts</label><input id="mobile" name="mobile" type="tel" required autocomplete="tel" inputmode="tel" maxlength="40">
<label for="state">State</label><select id="state" name="state" required><option value="">Choose a state</option>{state_options()}</select>
<label for="situation">What is going on?</label>
<textarea id="situation" name="situation" required maxlength="2000" placeholder="For example: two W-2s and a child, or a first-year rideshare Schedule C."></textarea>
<fieldset><legend>How should we reply?</legend>
<label class="check"><input type="radio" name="contact_pref" value="email" checked> Email</label>
<label class="check"><input type="radio" name="contact_pref" value="text"> Text (needs the text consent box below)</label>
</fieldset>
<label class="check"><input type="checkbox" name="request_call" value="yes"> Request a call</label>
<label class="check sms-consent"><input type="checkbox" name="sms_consent" value="yes"> Yes, text me about my request and my tax return (quotes, document requests, status updates, reminders) at the mobile number above.</label>
<p class="note">By checking this box you agree to receive text messages from Solving Life LLC at (720) 640-1644. Message frequency varies. Message and data rates may apply. Reply STOP to opt out or HELP for help. Consent is not a condition of any purchase. We never sell or share your number for marketing. See our <a href="/privacy">Privacy Policy</a> and <a href="/terms">Terms</a>.</p>
<p class="note">We work by text and email. We call only if you check that box. Do not type a Social Security number, bank details, or attach documents.</p>
<div id="turnstile"></div>
<button class="btn btn-main" type="submit">Start your return</button>
</form>"""

def contact_form():
    return f"""<form class="stack" action="/api/intake" method="post">
<p class="hp"><label for="company_website">Company website</label><input id="company_website" name="company_website" tabindex="-1" autocomplete="off"></p>
<input type="hidden" name="kind" value="contact">
<input type="hidden" name="page" value="/contact">
<input type="hidden" name="started" value="">
<label for="name">Name</label><input id="name" name="name" required autocomplete="name" maxlength="120">
<label for="email">Email</label><input id="email" name="email" type="email" required autocomplete="email" maxlength="190">
<label for="mobile">Mobile (optional)</label><input id="mobile" name="mobile" type="tel" autocomplete="tel" inputmode="tel" maxlength="40">
<label for="message">Message</label><textarea id="message" name="message" required maxlength="2000"></textarea>
<fieldset><legend>How should we reply?</legend>
<label class="check"><input type="radio" name="contact_pref" value="email" checked> Email</label>
<label class="check"><input type="radio" name="contact_pref" value="text"> Text (needs the text consent box below)</label>
</fieldset>
<label class="check"><input type="checkbox" name="request_call" value="yes"> Request a call</label>
<label class="check sms-consent"><input type="checkbox" name="sms_consent" value="yes"> Yes, text me about my request and my tax return (quotes, document requests, status updates, reminders) at the mobile number above.</label>
<p class="note">By checking this box you agree to receive text messages from Solving Life LLC at (720) 640-1644. Message frequency varies. Message and data rates may apply. Reply STOP to opt out or HELP for help. Consent is not a condition of any purchase. We never sell or share your number for marketing. See our <a href="/privacy">Privacy Policy</a> and <a href="/terms">Terms</a>.</p>
<p class="note">Do not include a Social Security number, bank details, or documents.</p>
<div id="turnstile"></div>
<button class="btn btn-main" type="submit">Send message</button>
</form>"""

def ico(inner):
    return f'<svg class="ico" viewBox="0 0 48 48" aria-hidden="true"><rect width="48" height="48" rx="12" fill="#ECFDF5"/>{inner}</svg>'

def svc(href, title, text, price, icon, accent=False):
    klass = "card accent" if accent else "card"
    return f'<article class="{klass}">{icon}<h3>{title}</h3><p>{text}</p><span class="price">{price}</span><a href="{href}">See details and start</a></article>'

def estimator(compact=False):
    extra = "" if compact else """<label class="check"><input type="checkbox" data-add="41"> Itemized deductions, +$41 added to an individual return</label>"""
    return f"""<form class="estimator card">
<p class="kicker">Estimate</p>
<label>Return<select name="base"><option value="124">Single, simple W-2 · $124</option><option value="144">Married filing jointly · $144</option><option value="165">Return with children · $165</option></select></label>
<label class="check"><input type="checkbox" data-add="98"> Gig work or Schedule C, +$98 for each business, added to an individual return</label>
<label class="check"><input type="checkbox" data-add="52"> Stocks, +$52 added to an individual return</label>
<label class="check"><input type="checkbox" data-add="52"> Crypto, from +$52 added to an individual return</label>
<label>Rental properties, +$93 each <input type="number" min="0" max="8" value="0" data-each="93"></label>
<label>Extra state returns, +$52 each <input type="number" min="0" max="5" value="0" data-each="52"></label>
{extra}
<p class="est-total">Estimate <b data-total>$124</b></p>
<p class="note">This is an estimate from the prices on this site. The final price is confirmed in writing before we start.</p>
<a class="btn btn-main" data-quote href="/get-started">Get this price in writing</a>
</form>"""

def video_card(vid, dur, title, modal=False):
    flag = ' data-modal="1"' if modal else ""
    return f'<article class="vid-card"><button class="yt" type="button" data-yt="{vid}"{flag} aria-label="Play {E(title)}"><img src="/img/yt/{vid}.webp" width="640" height="360" alt=""><b class="dur">{dur}</b><span>▶</span></button><h3>{E(title)}</h3></article>'

def build_pages():
    people = ico('<circle cx="24" cy="18" r="6" fill="#A7F3D0" stroke="#0F766E" stroke-width="1.6"/><path d="M14 36c1.5-6 5-9 10-9s8.5 3 10 9" fill="none" stroke="#0F766E" stroke-width="1.8" stroke-linecap="round"/>')
    brief = ico('<rect x="12" y="16" width="24" height="16" rx="3" fill="#A7F3D0" stroke="#0F766E" stroke-width="1.6"/><path d="M20 16v-2h8v2" fill="none" stroke="#0F766E" stroke-width="1.6"/>')
    book = ico('<path d="M14 14h14a6 6 0 0 1 6 6v14H20a6 6 0 0 0-6 6z" fill="#A7F3D0" stroke="#0F766E" stroke-width="1.6"/><path d="M14 14v26" stroke="#0F766E" stroke-width="1.6"/>')
    plane = ico('<path d="M14 28 34 16l-6 16-6-4-4 6" fill="#A7F3D0" stroke="#0F766E" stroke-width="1.6" stroke-linejoin="round"/>')
    form = ico('<rect x="14" y="12" width="20" height="24" rx="2" fill="#A7F3D0" stroke="#0F766E" stroke-width="1.6"/><path d="M18 20h12M18 26h12M18 32h8" stroke="#0F766E" stroke-width="1.6"/>')
    cards = "".join([
        svc("/tax-preparation", "Individual and family taxes", "W-2 jobs, families, retirees and students. One state return and e-file are included.", "Single $124 · married filing jointly $144 · with children $165", people, True),
        svc("/self-employed", "Self-employed and business", "Gig work: +$98 for each business, added to your individual return. A partnership or S corporation is its own return.", "Gig +$98 per business · entity $510 on its own", brief, True),
        svc("/bookkeeping", "Bookkeeping", "Monthly books, a payroll add-on and catch-up. This price stands on its own.", "From $155 a month", book, True),
        svc("/itin-services", "ITIN services", "Form W-7 with a return we prepare. This price stands on its own.", "$155 first · $103 renewal", form),
        svc("/expat-taxes", "Expat taxes", "U.S. citizens and green-card holders abroad. This price stands on its own. The FBAR is included when it is required.", "From $206", plane),
        svc("/nonresident-tax", "Nonresident returns", "Form 1040-NR for visa holders, students and others who are not U.S. tax residents. This price stands on its own.", "$175", form),
        svc("/gambling-taxes", "Casino and gambling taxes", "W-2G, losses and Form 1042-S. A U.S. return uses the individual price. A foreign visitor's price is confirmed first.", "Ask for a quote", form),
        svc("/investments-crypto-taxes", "Investments and crypto", "Stocks: +$52 added to your individual return. Crypto: from +$52 added to your individual return.", "Stocks +$52 · crypto from +$52", form),
        svc("/irs-letters", "IRS letters", "We explain the notice and draft a response for you to sign and send. This price stands on its own. We do not represent you before the IRS.", "$77", form),
    ])
    vids = video_card("OCh7EJj8PQw", "2:27", "How to install the free tax organizer") + video_card("NhELFHhFvak", "5:00", "Contractor and 1099 bookkeeping sheet") + video_card("f-ehtHOIoKQ", "4:24", "Free contractor and 1099 manager")
    page("/", "Online Tax Prep & Bookkeeping | Arvada & Denver",
         "Tax preparation and bookkeeping in Arvada and Denver, online for all 50 states. Personal, self-employed and small business returns from $120, plus ITIN help. Your price in writing first.",
         f"""<section class="hero"><div class="wrap">
<div>
<p class="kicker">Family-run · Arvada and Denver</p>
{h1("Online tax prep and bookkeeping, from $120.")}
<p class="lead">Family-run in Arvada and Denver, serving all 50 states and U.S. expats worldwide. Your price in writing before we start.</p>
<div class="row"><a class="btn btn-main" href="/get-started">Start your return online</a><a class="btn btn-line" href="sms:{TEL}">Text us {PHONE}</a><a class="btn btn-line msg-btn" href="{MSG}">{MSG_ICON} Messenger</a></div>
{TRUST}
</div>
<figure class="hero-collage">
<div class="hero-main"><img src="/img/hero-desk.webp" width="900" height="1241" alt="A Solving Life LLC bookkeeper at her desk, with charts on the monitor"><button class="yt play-intro" type="button" data-modal="1" data-yt="{INTRO_VIDEO}" aria-label="Watch the intro">Watch the intro</button></div>
<img src="/img/p03.webp" width="1400" height="1400" alt="A person reviewing paperwork at a desk" loading="lazy">
<img src="/img/p10.webp" width="1400" height="1866" alt="A family going through papers together at the kitchen table" loading="lazy">
</figure>
</div></section>
<section class="block"><div class="wrap">
<div class="head"><h2>What do you need help with?</h2><p>The price below is a starting point. You get your price in writing before we begin. Add-ons say so. Other prices stand on their own.</p></div>
<div class="grid cols-3">{cards}</div>
</div></section>
<section class="block alt"><div class="wrap split">
<div>{estimator(True)}<p><a href="/pricing#estimate">Full estimator on the pricing page</a></p></div>
<div class="about-band">
<img src="/img/cristy-esplanada.jpg" width="900" height="783" alt="Cristy Esplanada, co-owner of Solving Life LLC" loading="lazy">
<div>
<h2>Meet Cristy, our co-owner</h2>
<p>Solving Life LLC is a Filipino-American, family-owned business based in Arvada, Colorado. Co-owner Cristy Esplanada leads client service; she holds her own IRS PTIN and is listed in the IRS Directory of Federal Tax Return Preparers (Annual Filing Season Program). We do not represent clients before the IRS.</p>
<p><a class="btn btn-line" href="/about">About the practice</a></p>
</div>
</div>
</div></section>
<section class="block"><div class="wrap">
<div class="photos">
<img src="/img/p11.webp" width="1400" height="1866" alt="A person reviewing a document on a laptop at home" loading="lazy">
<img src="/img/p31.webp" width="1400" height="1866" alt="A person working through paperwork on a laptop, with a calculator nearby" loading="lazy">
<img src="/img/p10.webp" width="1400" height="1866" alt="A family going through papers together at the kitchen table" loading="lazy">
</div>
</div></section>
<section class="block alt"><div class="wrap">
<div class="head"><h2>Latest videos and walkthroughs</h2><p>Tax, bookkeeping and small-business videos from our channel. Exam-prep videos stay on the study site.</p></div>
<div class="grid cols-3">{vids}</div>
<p><a href="/videos">All videos</a></p>
</div></section>
<section class="block" id="how"><div class="wrap">
<div class="head"><h2>How it works</h2><p>No office visits or waiting rooms. Work with the same family-run preparer from your phone or laptop, by text, Messenger or email.</p></div>
<div class="steps">
<div class="step"><h3>Text, Messenger or email</h3><p>Use the start form or a message. We answer 7 days a week, 5 AM to 11 PM Mountain. You get the price in writing before we start.</p></div>
<div class="step"><h3>Upload securely</h3><p>Send documents through the client portal. Never by plain email.</p></div>
<div class="step"><h3>Review together</h3><p>Questions go by text, Messenger or email, or a short video call if you want one.</p></div>
<div class="step"><h3>E-sign, then e-file</h3><p>You approve and sign. We e-file federal and state. Your copies stay in the portal.</p></div>
</div></div></section>
<section class="block alt"><div class="wrap">
<div class="head"><h2>Why clients choose us</h2></div>
<div class="grid cols-3">
<div class="card"><h3>A real person</h3><p>Someone at the practice reviews the return and explains the result in plain language.</p></div>
<div class="card"><h3>All 50 states</h3><p>Federal and state e-file from Arvada, for clients anywhere in the country and for U.S. expats.</p></div>
<div class="card"><h3>Price before work</h3><p>Posted prices. The final number is confirmed in writing before we start, and it is never a share of your refund.</p></div>
</div>
<div class="magnet">
<div>
<h2>2027 tax document checklist</h2>
<p>Leave your email and we'll send the checklist for the return you file in 2027. The same lists are on <a href="/what-to-bring">What to bring</a>.</p>
<form class="stack" action="/api/waitlist" method="post">
<p class="hp"><label for="company_website_c">Company website</label><input id="company_website_c" name="company_website" tabindex="-1" autocomplete="off"></p>
<input type="hidden" name="started" value="">
<input type="hidden" name="service" value="checklist-2027">
<input type="hidden" name="page" value="/">
<label for="clist">Email</label><input id="clist" name="email" type="email" required maxlength="190" autocomplete="email">
<button class="btn btn-main" type="submit">Email me the checklist</button>
</form>
<p class="note">Please don't send a Social Security number.</p>
</div>
<p><a href="https://solvinglifewith.com/bookkeeper/">Free contractor and 1099 app</a> for small crews, on solvinglifewith.com.</p>
</div>
<p><a href="https://g.page/r/CVBcp01Nvup5ECE/review">Read our Google reviews</a></p>
</div></section>
<section class="block" id="inquiry"><div class="wrap">
<h2>Quick question</h2>
<p>Tell us what you need. Please don't send a Social Security number, bank details, or documents.</p>
<form class="stack" action="/api/intake" method="post">
<p class="hp"><label for="company_website_q">Company website</label><input id="company_website_q" name="company_website" tabindex="-1" autocomplete="off"></p>
<input type="hidden" name="kind" value="inquiry">
<input type="hidden" name="page" value="/">
<input type="hidden" name="contact_pref" value="email">
<input type="hidden" name="started" value="">
<label for="qname">Name</label><input id="qname" name="name" required maxlength="120" autocomplete="name">
<label for="qemail">Email</label><input id="qemail" name="email" type="email" required maxlength="190" autocomplete="email">
<label for="qphone">Phone (optional)</label><input id="qphone" name="mobile" type="tel" maxlength="40" autocomplete="tel">
<label for="qservice">Service</label><select id="qservice" name="service" required><option value="">Choose a service</option>{"".join(f'<option value="{i}">{E(l)}</option>' for i, l in FORM_SERVICES)}</select>
<label for="qmsg">Message</label><textarea id="qmsg" name="message" required maxlength="2000"></textarea>
<button class="btn btn-main" type="submit">Send</button>
</form>
</div></section>""")

    page("/pricing", "Pricing | Solving Life LLC",
         "Tax return prices from $124 with your state return included. Posted prices for W-2, self-employed, nonresident and ITIN returns, all online.",
         f"""<section class="block" id="estimate"><div class="wrap"><div class="head">{h1("Tax preparation and bookkeeping prices")}<p>Flat posted prices. Every individual return price includes your federal return, one state return and e-filing of both. You get your price in writing before any work starts. Our fee is never based on the size of your refund.</p></div>
<div class="split">{estimator(False)}<div>{price_table()}{cta()}</div></div>
</div></section>""")

    page("/about", "About Solving Life LLC | Arvada Tax Prep & Bookkeeping",
         "Filipino-American, family-owned tax preparation and bookkeeping based in Arvada, Colorado, online for all 50 states. Co-owner Cristy Esplanada leads client service.",
         f"""<section class="block"><div class="wrap" style="max-width:820px">{h1("About Solving Life LLC")}
{TRUST}
<p>Solving Life LLC is a Filipino-American, family-owned tax preparation and bookkeeping practice based at 6350 Quitman Ct in Arvada, Colorado. No office visits or waiting rooms. Work with the same family-run preparer from your phone or laptop, by text, Messenger or email. A short form, a price in writing, a secure upload, and e-file when the return is ready. We serve people in all 50 states the same way.</p>
<p>Co-owner Cristy Esplanada leads client service. She holds her own IRS PTIN and is listed in the IRS Directory of Federal Tax Return Preparers as an Annual Filing Season Program participant. Solving Life LLC is not a law firm and does not represent clients before the IRS.</p>
<div class="about-band" style="margin:28px 0">
<img src="/img/cristy-esplanada.jpg" width="900" height="783" alt="Cristy Esplanada, co-owner of Solving Life LLC" loading="lazy">
<div>
<h2>Meet Cristy Esplanada</h2>
<p><strong>Co-owner, Solving Life LLC.</strong> Filipina mom, creator and business graduate. She holds her own IRS PTIN and is listed in the IRS Directory of Federal Tax Return Preparers (Annual Filing Season Program).</p>
<p>What we do:</p>
<ul>
<li><a href="/partners">Solving Life Tax</a>: partner program opening for the 2027 season</li>
<li><a href="/get-started">Tax preparation</a> for individuals, families, gig workers and small businesses</li>
<li><a href="/bookkeeping">Bookkeeping</a> and payroll for small businesses</li>
<li><a href="/courses">Courses and study apps</a>, including Enrolled Agent exam practice</li>
<li>Moving Systems: CRM software for moving companies and other service businesses</li>
<li>Marketing for service businesses: Google profile setup, local SEO and social media posting</li>
<li>Local Quotes: homeowner quote requests for local movers, handymen and cleaners</li>
</ul>
<p>Our websites: <a href="https://solvinglifellc.com">solvinglifellc.com</a> (taxes, bookkeeping, Solving Life Tax), <a href="https://study.solvinglifewith.com">study.solvinglifewith.com</a> (courses and study apps), <a href="https://solvinglifewith.com/apps">solvinglifewith.com</a> (apps and free practice tests) and <a href="https://localmovequotes.com">localmovequotes.com</a> (moving quotes).</p>
<p>Follow Cristy on <a href="https://www.tiktok.com/@xty_anne" rel="noopener">TikTok</a> and <a href="https://www.facebook.com/xtyjazz" rel="noopener">Facebook</a>. Follow Solving Life LLC on <a href="https://www.facebook.com/solvinglifellc" rel="noopener">Facebook</a>, <a href="https://www.instagram.com/solvinglifellc/" rel="noopener">Instagram</a>, <a href="https://www.tiktok.com/@solvinglifellc" rel="noopener">TikTok</a>, <a href="https://www.youtube.com/@solvinglifellc" rel="noopener">YouTube</a> and <a href="https://x.com/solvinglifellc" rel="noopener">X</a>.</p>
</div>
</div>
<p>We prepare individual and family returns, from $124 with one state return included; self-employed and gig returns; partnership and S corporation returns; expat returns, including the FBAR when it applies; nonresident Form 1040-NR; gambling winnings, including foreign visitors with Form 1042-S; stocks, funds, and crypto; and monthly QuickBooks Online bookkeeping. ITIN help on Form W-7 is opening soon and is prepared only together with a return. An IRS letter review is $75. We explain the notice and draft a response for you to sign and send.</p>
<p>Tax documents do not travel by ordinary email. The firm keeps a Written Information Security Plan under the FTC Safeguards Rule and follows the safeguards described in IRS Publication 4557, including multi-factor sign-in on the systems that hold client files. You get the price in writing before any work starts. The fee is never a share of the refund.</p>
<p>We are the local preparer for Arvada, and we work the same way with households and small businesses in Denver, Aurora, and Lakewood. Hours are every day, 5:00 AM to 11:00 PM Mountain Time. Text {PHONE} or email {EMAIL}, or start your return on this site.</p>
</div></section>""")

    faqs = [
        ("How do I pay?", "After we review your documents, we send a final invoice by email or text with a secure payment link (card or bank transfer). You pay before we e-file."),
        ("Can you take your fee out of my refund?", "No. We do not offer pay-from-refund products. Your full refund goes to you, with no extra bank fee from us."),
        ("How do I get my refund?", "By direct deposit to your bank account. You enter bank details in the secure portal, never by text or email, and we confirm them before you sign. A refund can be split into up to three accounts."),
        ("Can the price change?", "You get your price in writing before any work starts. It changes only if you add forms or services, and we tell you the new price first."),
        ("Do you prepare state returns?", "Yes. We prepare federal and state returns for clients in all 50 states."),
        ("Do you prepare expat returns?", "Yes. We help U.S. citizens and green-card holders living abroad with Form 1040, Form 2555 and Form 1116, including the FBAR and the foreign tax credit when they apply."),
        ("How do ITIN applications work?", "Ask us before you mail anything. We explain the safest way to submit documents. We do not certify identification documents for the IRS. ITIN help is opening soon."),
        ("When can I file?", "The IRS usually opens e-file in late January. Send documents earlier and we prepare so you can file when e-file opens."),
        ("Is everything online?", "Yes. The form, secure upload, review by text or email, e-sign and e-file all happen online. A video call is available if you want one. We do not take walk-ins or paper drop-offs."),
        ("Can you deal with the IRS for me?", "We explain IRS letters and draft a response or a payment-plan request for you to sign and send. We do not represent you before the IRS."),
        ("Do I report crypto if I did not sell?", "Buying and holding usually is not taxable, but you still answer the digital-asset question. Staking, rewards, swaps and sales are reported."),
        ("Can you fix messy books?", "Yes. Catch-up work is $41 an hour, and monthly bookkeeping starts at $150."),
    ]
    page("/faq", "Tax Preparation FAQ | Solving Life LLC",
         "Answers on price, payment, refunds, ITINs, expat returns and working fully online with Solving Life LLC.",
         '<section class="block"><div class="wrap" style="max-width:820px">' + h1("Tax, ITIN and expat questions") +
         "".join(f"<details><summary>{E(q)}</summary><p>{E(a)}</p></details>" for q, a in faqs) + "</div></section>")

    groups = [
        ("Everyone", ["Photo ID (you and your spouse)", "Social Security cards or ITIN letters", "Dates of birth", "Last year's return", "Bank details for direct deposit (portal only)", "IRS IP PIN and any IRS or state letters"]),
        ("W-2 and families", ["All W-2s, 1099-G and 1099-INT forms", "Children's Social Security numbers and birth dates", "Child-care provider info and amounts", "Form 1098 mortgage interest and property tax"]),
        ("Self-employed", ["Forms 1099-NEC and 1099-K", "Income and expense records", "Mileage log", "Home-office details", "Estimated payments already made"]),
        ("Small business", ["EIN and formation documents", "Profit and loss and balance sheet", "Bank and card statements", "Payroll reports and 1099s you issued", "Asset purchases"]),
        ("ITIN", ["Valid passport", "Visa or entry documents", "Proof of a foreign address, if you live abroad", "The tax return, or the reason for Form W-7"]),
        ("Abroad", ["Foreign income statements", "Days in and out of the United States", "Foreign bank balances, if an FBAR may apply", "Foreign taxes paid"]),
        ("Students and visas", ["Forms 1098-T and 1098-E", "Scholarships and grants", "Visa type, Form I-20 or DS-2019", "U.S. entry and travel dates"]),
        ("Casino", ["All W-2G and 1099-MISC forms", "Casino win/loss statements", "Online sportsbook statements", "Foreign visitors: Form 1042-S, passport, visa or ESTA, and travel dates"]),
        ("Investments and crypto", ["Forms 1099-B, 1099-DA, 1099-DIV and 1099-INT", "Year-end brokerage statements", "Cost basis that was not reported", "Exchange and wallet CSV exports", "Last year's return for loss carryovers"]),
        ("Bookkeeping", ["QuickBooks Online access, if you have a file", "Bank and credit-card statements", "Receipts and invoices", "Loan statements", "Prior financial reports"]),
    ]
    cards = "".join("<article class=\"card\"><h2>" + E(title) + "</h2><ul class=\"list\">" + "".join(f"<li>{E(i)}</li>" for i in items) + "</ul></article>" for title, items in groups)
    page("/what-to-bring", "What to Bring for Your Tax Return | Solving Life LLC",
         "Checklist of documents to upload for your tax return: IDs, W-2s, 1099s, last year's return, and records for kids, a business, or investments.",
         f"""<section class="block"><div class="wrap"><div class="head">{h1("What to bring: document checklists")}<p>Everything is online. Find the cards that fit you and upload what applies through the secure portal. Missing something? Send what you have and we will tell you what else we need. We use Solving Life Tax for tax documents. Do not email these documents.</p></div><div class="grid">{cards}</div></div></section>""")

    page("/tax-preparation", "Individual Tax Returns | Solving Life LLC",
         "Federal and state tax preparation for families and individuals, from $124 with the state return included. Fully online, all 50 states.",
         f"""<section class="block"><div class="wrap"><div class="head">{h1("Individual tax returns")}<p>Professional preparation for families and individuals. W-2 jobs, retirees and students. From $120, with one state return included.</p></div>
<h2>What's included</h2><ul class="list"><li>Federal Form 1040 and one state return</li><li>E-file and direct deposit</li><li>A review of credits and deductions you qualify for</li><li>A plain-language explanation of the result</li><li>Copies in the encrypted client portal (uploaded through Solving Life Tax)</li><li>Help understanding an IRS letter, if one arrives ($77 if you want a written response drafted)</li></ul>
<h2>Price</h2>{price_table()}
<p>The IRS often issues e-filed refunds with direct deposit in less than 21 days. Refunds that include the earned income credit or the additional child tax credit cannot be released before mid-February. Timing is set by the IRS, not by us. We do not take our fee out of your refund.</p>
{cta()}</div></section>""")

    page("/self-employed", "Self-Employed and Small Business Taxes | Solving Life LLC",
         "Schedule C, partnership and S corporation returns prepared online. Gig income is +$98 per business. A partnership or S corporation return is $495.",
         f"""<section class="block"><div class="wrap">{h1("Self-employed and small business")}
<p>Schedule C, partnerships and S corporations, prepared online for clients in every state.</p>
<h2>What's included</h2><ul class="list"><li>Schedule C and self-employment tax</li><li>A review of business expenses, including home office, vehicle and mileage</li><li>Quarterly estimated-tax planning</li><li>Federal and state e-file</li></ul>
<p><b>+$98</b> for each business, added to your individual return for gig or Schedule C income. A partnership (Form 1065) or S corporation (Form 1120-S) is <b>$510</b>.</p>
<h2>Didn't keep receipts?</h2><p>We help you rebuild reasonable records from bank statements, app reports and a mileage history.</p>
{cta()}</div></section>""")

    page("/itin-services", "ITIN Applications and Renewals | Solving Life LLC",
         "Form W-7 ITIN applications and renewals prepared with your tax return. $155 for the first person and $103 to renew.",
         f"""<section class="block"><div class="wrap">{h1("ITIN applications and renewals")}<p>Open now. $155 for the first person on a return we prepare. A renewal is $103 per person. Married to a U.S. citizen? See <a href="/itin-for-spouse">ITIN for a spouse</a>.</p>
<h2>What an ITIN is</h2><p>An Individual Taxpayer Identification Number is a tax processing number issued by the IRS for people who need to file a U.S. tax return and cannot get a Social Security number. It is for federal tax only. It does not give permission to work and it does not change immigration status.</p>
<p>We help with Form W-7 preparation and explain how to submit documents. We do not certify identification documents for the IRS, and we do not review original passports.</p>
<h2>Document safety</h2><ul class="list"><li>We explain the safest way to submit documents before you send anything.</li><li>We do not collect passports or Social Security numbers on this website.</li><li>The W-7 package is tracked when it is mailed to the IRS.</li></ul>
<h2>Ask about your ITIN</h2>
<form class="stack" action="/api/waitlist" method="post">
<p class="hp"><label for="company_website_i">Company website</label><input id="company_website_i" name="company_website" tabindex="-1" autocomplete="off"></p>
<input type="hidden" name="started" value="">
<input type="hidden" name="service" value="itin">
<input type="hidden" name="page" value="/itin-services">
<label for="itin-email">Email</label><input id="itin-email" name="email" type="email" required maxlength="190" autocomplete="email">
<button class="btn btn-main" type="submit">Email me about my ITIN</button>
</form>
<p class="note">Please don't send a Social Security number or a passport.</p>
{cta()}</div></section>""")

    page("/itin-for-spouse", "ITIN for the Spouse of a U.S. Citizen | Solving Life LLC",
         "Married to a U.S. citizen and living abroad? We prepare Form W-7 with your joint U.S. tax return. $155 for the first ITIN. Message us to start.",
         f"""<section class="block"><div class="wrap"><div class="head">{h1("Married to a U.S. citizen? Get your ITIN and file together")}<p>A spouse who cannot get a Social Security number needs an ITIN to file a joint U.S. return or to be listed on one. We prepare Form W-7 and the joint return as one package. $150 for the first ITIN with a return we prepare.</p></div>
<figure style="margin:0 0 22px"><img src="/img/cristy-at-work.webp" width="900" height="444" alt="Cristy Esplanada, co-owner of Solving Life LLC, at her desk" style="width:100%;max-width:760px;border-radius:20px;box-shadow:0 16px 40px rgba(15,23,42,.14)"><figcaption class="note">Cristy Esplanada, co-owner. Message us and you work with the same family-run team from start to finish.</figcaption></figure>
<h2>Who this is for</h2><ul class="list"><li>A spouse living in the Philippines or anywhere abroad, married to a U.S. citizen or green-card holder</li><li>Couples waiting on a K-1 or spouse visa who still have a U.S. return to file</li><li>A U.S. citizen abroad who wants to file jointly, or to claim a spouse on the return</li></ul>
<h2>How it works</h2><ol class="list"><li>Message us. We confirm you qualify and send the price in writing.</li><li>We prepare the joint Form 1040 and Form W-7 (reason: spouse of a U.S. citizen or resident).</li><li>You sign, and the W-7 is mailed with the original return to the IRS ITIN office in Austin, Texas.</li><li>The IRS mails the ITIN letter and returns the identity documents.</li></ol>
<h2>Identity documents</h2><p>The IRS accepts only original documents or copies certified by the agency that issued them. A copy certified by a U.S. embassy or consulate counts. A passport by itself proves both identity and foreign status. We explain the safest way to send documents before anything is mailed, and we never ask for a passport through this website.</p>
<h2>Price</h2><ul class="list"><li>First ITIN (Form W-7) with a return we prepare: <b>$155</b></li><li>ITIN renewal: <b>$103</b> per person</li><li>U.S. citizen abroad, joint return: from <b>$206</b>, with the FBAR included when it applies</li></ul>
<p class="note">General information, not legal or immigration advice. An ITIN is for federal tax only. It does not give permission to work and does not change immigration status.</p>
<div class="row"><a class="btn btn-main" href="{MSG}">Message us on Messenger</a><a class="btn btn-line" href="/get-started">Start online</a></div>
</div></section>""")

    page("/expat-taxes", "Expat Taxes | Solving Life LLC",
         "U.S. tax returns for citizens and green-card holders living abroad, from $200, with the FBAR included when it is required.",
         f"""<section class="block"><div class="wrap">{h1("Expat taxes")}<p>U.S. citizens and green-card holders abroad. From $200, with the FBAR included when the foreign-account filing applies. Written quote before we start.</p>
<h2>What's included</h2><ul class="list"><li>Federal Form 1040 prepared for life abroad</li><li>FinCEN Form 114 (FBAR) when foreign accounts are over $10,000</li><li>Form 2555, foreign earned income exclusion</li><li>Form 1116, foreign tax credit</li><li>Form 8938 when the foreign-asset thresholds apply</li><li>Review and e-file</li></ul>
{cta()}</div></section>""")

    page("/nonresident-tax", "Nonresident Tax Returns (Form 1040-NR) | Solving Life LLC",
         "Form 1040-NR for visa holders, foreign workers and investors who are not U.S. tax residents. $170, prepared online.",
         f"""<section class="block"><div class="wrap">{h1("Nonresident returns (Form 1040-NR)")}<p>For visa holders, foreign workers, investors, and anyone who is not a U.S. tax resident but has U.S. income. $170.</p>
<p>We explain the substantial presence test in plain English and review tax-treaty benefits and dual-status years when they apply. You get the price in writing before we start.</p>
{cta()}</div></section>""")

    page("/gambling-taxes", "Casino, Jackpot and Poker Taxes | Solving Life LLC",
         "Tax filing for U.S. gambling winnings and for foreign visitors who had tax withheld at a U.S. casino. Treaty review, ITIN help and Form 1040-NR.",
         f"""<section class="block"><div class="wrap">{h1("Casino, jackpot and poker winnings")}
<p>U.S. players report winnings. Foreign visitors may be able to claim back tax a U.S. casino withheld. This is general information. A refund depends on the treaty and the IRS. We do not promise a refund or a date.</p>
<h2>If you live in the U.S.</h2><ul class="list"><li>Forms W-2G for jackpots and larger wins</li><li>Form 1099-MISC for prizes and drawings</li><li>Winnings with no form, which are still taxable</li><li>Losses if you itemize</li><li>Professional gambler returns on Schedule C</li><li>State tax on winnings</li></ul>
<p>All gambling winnings are taxable, even without a W-2G. For 2026 returns, slot, bingo and keno jackpots under $2,000 generally do not get a W-2G, and they are still income. Deductible gambling losses are limited and cannot exceed winnings, and you must itemize. Check the rules for the year you are filing. Included in the Form 1040 price, from $120.</p>
<h2>If you are a foreign visitor</h2><p>U.S. casinos usually withhold 30% of a nonresident's slot, keno, bingo or poker-tournament winnings and issue Form 1042-S. A tax treaty may let you claim some or all of it back. Blackjack, baccarat, craps, roulette and big-6 wheel winnings generally are not withheld for nonresidents.</p>
<ul class="list"><li>We check whether your country's treaty allows a claim before you pay anything beyond the review. That review is free.</li><li>ITIN (Form W-7) is $155 if you need one. We do not certify identification documents for the IRS.</li><li>Form 1040-NR with the treaty claim is $170.</li><li>Bring Form 1042-S, your passport, visa or ESTA, travel dates, and a casino win/loss statement if you are a resident of Canada.</li></ul>
{cta()}</div></section>""")

    page("/investments-crypto-taxes", "Taxes on Stocks, Day Trading and Crypto | Solving Life LLC",
         "Stock, fund, day-trading and crypto taxes, including Form 1099-DA. Stock sales +$50. Crypto from +$50. Prepared online.",
         f"""<section class="block"><div class="wrap">{h1("Taxes on stocks, day trading and crypto")}
<p>From a few stock sales to a busy trading year. Upload securely, review by text or email, then e-sign and we e-file.</p>
<h2>Who it's for</h2><p>App investors, day traders, options and futures traders, and people who hold, stake or mine crypto.</p>
<h2>What we handle</h2><ul class="list"><li>Form 8949 and Schedule D</li><li>Short-term and long-term gains</li><li>Wash sales on stocks</li><li>Capital losses, including the $3,000 yearly limit against other income and the carryforward</li><li>Dividends and interest</li><li>Options and Section 1256 contracts (Form 6781)</li><li>Crypto sales, swaps, spending, staking and mining</li><li>Form 1099-DA and the digital-asset question on Form 1040</li><li>The state return</li></ul>
<h2>Prices</h2><ul class="list"><li>Stocks, ETFs and funds: +$52</li><li>Crypto sales, swaps and staking: from +$52</li><li>High-volume day trading: from $258</li><li>Trader tax-status and mark-to-market review: from $155</li></ul>
<p>These are 2027 introductory prices. You get a written quote before we start. An amended return to add missing trades is $75.</p>
<p>General information, not investment or tax advice for your trades.</p>
{cta()}</div></section>""")

    page("/irs-letters", "IRS Letter Explained for $77 | Solving Life LLC",
         "Upload the notice. We explain it in plain language and draft a response for you to sign and send. $75, confirmed in writing before we start.",
         f"""<section class="block"><div class="wrap">{h1("IRS letters and notices")}<p>We explain the letter and help you respond. $75.</p>
<ul class="list"><li>Review and a plain-language explanation</li><li>A written plan with the deadlines on the notice</li><li>A draft response for you to sign and send</li></ul>
<h2>How it works</h2>
<div class="steps"><div class="step"><h3>Read the notice</h3><p>We identify the issue, such as a balance, a missing form, or a possible identity-theft letter.</p></div>
<div class="step"><h3>Upload the letter</h3><p>A photo or scan goes to the secure portal, not to email.</p></div>
<div class="step"><h3>Draft the response</h3><p>We write a response you can review.</p></div>
<div class="step"><h3>You send it</h3><p>You sign and send the response. We stay available by text or email if another letter comes. We do not represent you before the IRS.</p></div></div>
{cta()}</div></section>""")

    page("/bookkeeping", "Monthly Bookkeeping in QuickBooks Online | Solving Life LLC",
         "Monthly QuickBooks Online bookkeeping from $150, payroll from $250, and catch-up at $41 an hour. Online for small businesses in all 50 states.",
         f"""<section class="block"><div class="wrap">{h1("Monthly bookkeeping in QuickBooks Online")}
<p>Books closed every month so tax time is calmer and you can see profit. The work is online.</p>
<h2>What's included monthly</h2><ul class="list"><li>Bank and card reconciliation</li><li>Categorizing transactions</li><li>Receipts matched</li><li>Monthly profit and loss and balance sheet</li><li>A short check-in by text or email</li><li>A year-end package ready for the tax return</li></ul>
<h2>Add-ons</h2><ul class="list"><li>Payroll through QuickBooks Payroll, from $258 a month including the books</li><li>1099 tracking and filing, $15 per contractor</li><li>Catch-up for past months at $41 an hour</li><li>QuickBooks setup for a new business, $155</li></ul>
<h2>Who it's for</h2><p>One-person LLCs, contractors and crews, cleaners, drivers, small shops and rentals.</p>
<ol class="list"><li>We look at what you already have.</li><li>We connect as your accountant in QuickBooks. You keep ownership of the file.</li><li>Cleanup first, if the file needs it.</li><li>Monthly close by the 15th.</li></ol>
{cta()}</div></section>""")

    page("/bookkeeping-services-denver", "Bookkeeping for Denver-Area Small Businesses | Solving Life LLC",
         "Online bookkeeping for Denver-area businesses from $155 a month, including the Denver occupational privilege tax on the books. Based in Arvada. No office visits.",
         f"""<section class="block"><div class="wrap">{h1("Bookkeeping for Denver-area small businesses")}
<p>Clean books every month, from the same practice that prepares tax returns. Based in Arvada, including for shops in Denver.</p>
<h2>Denver payroll detail</h2><p>Employers with staff working in Denver withhold the $5.75 monthly occupational privilege tax and pay $4.00 per employee. Owners and partners owe the $4.00 business portion too. We keep those amounts on the books.</p>
<h2>What it costs</h2><p>Monthly close from $150. Cleanup of past months is $41 an hour. You get a written quote first. 1099 filing, payroll records and a tax-ready profit and loss can go to the same practice that prepares the return.</p>
<h2>Questions</h2>
<details><summary>Which software do you use?</summary><p>QuickBooks Online. We can work in your file or set up a new one. Setup is $150.</p></details>
<details><summary>How much does a bookkeeper cost in Denver?</summary><p>Monthly bookkeeping starts at $150. Cleanup is $41 an hour. You get a written quote before we start.</p></details>
<details><summary>Can you fix a year of messy books?</summary><p>Yes. Cleanup is $41 an hour and we tell you the estimate before starting.</p></details>
<details><summary>Do I have to come to an office?</summary><p>No. Upload, text, Messenger and email cover the work, with a video call if you want one.</p></details>
{cta()}</div></section>""")

    cities = [
        ("/tax-preparation-arvada", "Tax Preparation in Arvada | Solving Life LLC",
         "Online tax preparation for Arvada households from $120, with the Colorado return included. Based in Arvada. No office visits.",
         "Tax preparation in Arvada",
         "We live and work here. Solving Life LLC is a family-run tax and bookkeeping practice based in Arvada, serving neighbors fully online: upload, review and sign from your phone.",
         [("No city head tax", "Arvada does not charge an occupational privilege tax. If your job is in Denver, the $5.75 monthly Denver tax can still come out of your pay, and we account for it."),
          ("Colorado return included", "Colorado uses a flat income tax (4.4% for tax year 2025). Your state return is prepared with the federal one.")]),
        ("/tax-preparation-aurora", "Tax Preparation in Aurora | Solving Life LLC",
         "Online tax preparation for Aurora households from $120, with the Colorado return included. No office visits. Based in Arvada.",
         "Tax preparation in Aurora",
         "Aurora households work with us fully online: secure upload from your phone, your price in writing first, and help by text or email from 5:00 AM to 11:00 PM.",
         [("Aurora's head tax ended", "Aurora repealed its $2 monthly occupational privilege tax effective January 1, 2025. If it still shows on a pay stub after that date, ask your employer about it."),
          ("Several states in one year", "Moved to Colorado mid-year, or keeping a different home state? Each extra state return is +$50."),
          ("Returns with ITIN holders", "We prepare returns for families where a spouse or dependent uses an ITIN instead of a Social Security number. We do not certify identification documents for the IRS.")]),
        ("/tax-preparation-denver", "Tax Preparation in Denver | Solving Life LLC",
         "Online federal and Colorado tax preparation for Denver households, gig workers and small businesses. From $120. No office visits.",
         "Tax preparation for Denver",
         "A family-run tax practice in Arvada, just northwest of Denver. We prepare federal and Colorado returns for Denver households, gig workers and small businesses, fully online.",
         [("Denver's head tax", "If you work in Denver and earn $500 or more in a month, your employer withholds the $5.75 monthly occupational privilege tax. Self-employed owners working in Denver owe the $4.00 business portion each month. We check that it was handled."),
          ("Colorado return included", "Colorado uses a flat income tax (4.4% for tax year 2025). Your state return is prepared with the federal one."),
          ("Rideshare and delivery", "Driving for apps around the airport or downtown? We use your mileage, phone and fee records so the return is based on profit, not on gross payouts.")]),
        ("/tax-preparation-lakewood", "Tax Preparation in Lakewood | Solving Life LLC",
         "Online tax preparation for Lakewood households, retirees and small businesses. From $124 with the Colorado return included. No office visits.",
         "Tax preparation in Lakewood",
         "Based next door in Arvada, we prepare federal and Colorado returns for Lakewood households, retirees and small-business owners, fully online.",
         [("No city head tax", "Lakewood does not charge an occupational privilege tax. If you commute to a Denver job, the $5.75 monthly Denver tax can still apply, and we account for it."),
          ("Retirement income", "Social Security, pensions and IRA withdrawals follow different Colorado rules. We apply the subtractions you qualify for."),
          ("Side business or rental", "Schedule C adds $98 for each side business, and each rental property adds $90, so you know the price before we start.")]),
    ]
    city_faq = """<h2>Questions</h2>
<details><summary>Can I drop off paper documents?</summary><p>No. We do not take walk-ins or paper drop-offs. Documents go through the secure upload, and we never ask you to email tax documents.</p></details>
<details><summary>What do I need to upload?</summary><p>Photo ID, Social Security cards or ITIN letters for everyone on the return, W-2 and 1099 forms, Form 1095-A if you had Marketplace insurance, last year's return, and bank details entered in the portal. Self-employed clients add income and expense totals and a mileage log.</p></details>
<details><summary>Can you file prior-year or amended returns?</summary><p>Yes. We prepare late and prior-year returns and amended returns (Form 1040-X), federal and Colorado.</p></details>
<details><summary>Do I have to come to an office?</summary><p>No. You can do the whole return from your phone or laptop, by text, Messenger or email. That is also how we serve clients in all 50 states.</p></details>"""
    for path, title, desc, heading, intro, sections in cities:
        body = f'<section class="block"><div class="wrap">{h1(heading)}<p>{E(intro)}</p>'
        body += "".join(f"<h2>{E(h)}</h2><p>{E(p)}</p>" for h, p in sections)
        body += f"<h2>Income tax preparation near {E(heading.split()[-1])}</h2><p>Solving Life LLC prepares federal and Colorado returns for individuals, families, self-employed workers and small businesses, including prior-year and amended returns, and help reading an IRS letter. You work with the same practice each year.</p><h2>Posted prices</h2>{price_table()}{city_faq}{cta()}</div></section>"
        page(path, title, desc, body)

    page("/get-started", "Get Started with Your Tax Return | Solving Life LLC",
         "Start your tax return with Solving Life LLC. Pick a service, see the posted price, and tell us whether to reply by text or email.",
         f"""<section class="block"><div class="wrap">{h1("Let's get started")}
<p>Pick a service, see the posted price, and tell us how to reach you. We answer 7 days a week, 5 AM to 11 PM Mountain. This is not a phone appointment. We call only if you check the box.</p>
{intake_form("/get-started")}
{form_script()}
</div></section>""")

    page("/book-online", "Start Your Tax Return Online | Solving Life LLC",
         "Start your Solving Life LLC tax return online. Choose a service, see the price, and tell us to reply by text or email.",
         f"""<section class="block"><div class="wrap">{h1("Start your return")}
<p>Older links to this address still land here. Pick a service, see the posted price, and choose text or email. Check the box only if you want a call.</p>
{intake_form("/book-online")}
{form_script()}
</div></section>""")

    page("/contact", "Contact Solving Life LLC | Tax Preparation and Bookkeeping",
         "Questions about a tax return, ITIN or bookkeeping? Text (720) 640-1644 or email info@solvinglifellc.com. Online in all 50 states.",
         f"""<section class="block"><div class="wrap">{h1("Get in touch")}
<div class="grid cols-2"><div class="card"><h2>Text</h2><p><a href="sms:{TEL}">{PHONE}</a></p></div><div class="card"><h2>Messenger</h2><p><a href="{MSG}">{MSG_ICON} Message us on Messenger</a></p></div><div class="card"><h2>Email</h2><p><a href="mailto:{EMAIL}">{EMAIL}</a></p></div><div class="card"><h2>Hours</h2><p>We answer 7 days a week, 5 AM to 11 PM Mountain.</p></div></div>
<p>Solving Life LLC, 6350 Quitman Ct, Arvada, CO 80003. Service area: all 50 states, online. No in-person visits.</p>
<h2>Send a message</h2>
{contact_form()}
{form_script()}
</div></section>""")

    page("/pay-an-invoice", "Pay an Invoice | Solving Life LLC",
         "Pay a Solving Life LLC invoice for tax preparation, ITIN help or bookkeeping. Questions about a bill? Text (720) 640-1644.",
         f"""<section class="block"><div class="wrap">{h1("Pay an invoice")}
<p>Payments are processed by QuickBooks (Intuit). We never see or store your card number. Each invoice has its own payment link, which we text or email to you. For a bank transfer, text us and we will send instructions.</p>
<p id="pay-slot">Lost the link? Text {PHONE} and we will resend it. Do not send a card number by text or email.</p>
<p><a class="btn btn-line" href="sms:{TEL}" style="color:#0F1B2D;border-color:#5B6B82">Text us about an invoice</a></p>
<script type="module">
import {{ INVOICE_PAY_URL }} from "/config.js";
if (INVOICE_PAY_URL && INVOICE_PAY_URL.indexOf("https://") === 0 && INVOICE_PAY_URL.indexOf('"') < 0) {{
  var slot = document.getElementById("pay-slot");
  var a = document.createElement("a");
  a.className = "btn btn-main";
  a.href = INVOICE_PAY_URL;
  a.textContent = "Pay your invoice";
  slot.prepend(a);
}}
</script>
</div></section>""", robots="noindex, follow")

    page("/apps", "Free Apps from Solving Life LLC",
         "Free tools from Solving Life LLC: a tax organizer, bookkeeping for small crews, citizenship practice, permit tests, and exam practice.",
         f"""<section class="block"><div class="wrap">{h1("Free apps from the Solving Life family")}
<p>We build free tools for tax paperwork, small-business books, and the tests that open doors, such as citizenship, a driver permit, a CDL, or a career exam. When you want a person to prepare the return or the books, start online. No appointment is required.</p>
<div class="grid">
<a class="card" href="https://solvinglifewith.com/organizer/"><h2>Solving Life Organizer</h2><p>Keep receipts, tax forms and dates on your phone.</p></a>
<a class="card" href="https://solvinglifewith.com/"><h2>Solving Life Books</h2><p>Jobs, worker pay, 1099 tracking and receipt photos for small crews.</p></a>
<a class="card" href="https://solvinglifewith.com/citizenship-test"><h2>Citizenship practice</h2><p>Civics questions for the naturalization interview.</p></a>
<a class="card" href="https://solvinglifewith.com/drivers-license-practice-test"><h2>Driver permit practice</h2><p>State-by-state permit practice.</p></a>
<a class="card" href="https://study.solvinglifewith.com/cdl/"><h2>CDL permit prep</h2><p>General knowledge, air brakes and combination vehicles.</p></a>
<a class="card" href="https://study.solvinglifewith.com/"><h2>Career exam practice</h2><p>Enrolled Agent exam, Series 65, SIE, and more. These are study apps, not a statement that we hold those licenses.</p></a>
<a class="card" href="https://study.solvinglifewith.com/kids/"><h2>Becoming Genius</h2><p>Learning games for kids. Free, no ads.</p></a>
</div>
<p><a class="btn btn-main" href="/get-started">Need a tax return? Start here</a></p>
</div></section>""")

    page("/category/all-products", "Study Apps | Solving Life LLC",
         "Solving Life study apps: every exam app for $49 for 12 months, or the CDL permit app alone for $10.",
         f"""<section class="block"><div class="wrap">{h1("All products")}
<div class="grid cols-2">
<a class="card" href="/product-page/all-4-exam-study-apps-12-months-buy-one-get-all"><h2>All exam study apps, 12 months</h2><p>One purchase unlocks every Solving Life exam app.</p><span class="price">$49</span></a>
<a class="card" href="/product-page/cdl-permit-prep-app-12-months"><h2>CDL permit prep, 12 months</h2><p>The CDL knowledge tests only.</p><span class="price">$10</span></a>
</div></div></section>""")

    def product(path, title, desc, heading, price, body, key):
        page(path, title, desc, f"""<section class="block"><div class="wrap">{h1(heading)}
<p class="price">{price}</p>
{body}
<p id="buy-{key}"><a class="btn btn-line" href="/contact" style="color:#0F1B2D;border-color:#5B6B82">Text or email us to buy</a></p>
<script type="module">
import {{ CHECKOUT_URLS }} from "/config.js";
var url = CHECKOUT_URLS && CHECKOUT_URLS["{key}"];
if (url && url.indexOf("https://") === 0 && url.indexOf('"') < 0) {{
  var slot = document.getElementById("buy-{key}");
  var a = document.createElement("a");
  a.className = "btn btn-main";
  a.href = url;
  a.textContent = "Buy now";
  slot.prepend(a);
}}
</script>
<p class="note">The old Wix cart is not part of this site. Until a checkout link is connected, text or email us and use the email address you will sign in with. Access to the study apps is still turned on from the study site after payment is recorded.</p>
</div></section>""")

    product("/product-page/all-4-exam-study-apps-12-months-buy-one-get-all",
            "All Exam Study Apps, 12 Months | Solving Life LLC",
            "All Solving Life exam study apps for 12 months, $49. EA exam, Series 65, SIE, MLO, Texas adjuster, EDPNA, customs broker and CDL.",
            "All exam study apps, 12 months", "$49",
            """<p>One purchase unlocks every Solving Life exam app for 12 months: Enrolled Agent exam prep with a bookkeeping and QuickBooks course, Series 65, SIE, MLO prep, Texas all-lines adjuster, EDPNA, the customs broker exam, and CDL permit prep.</p>
<p>Adaptive drills, timed mock exams, audio lessons and exam-style questions. It runs in the browser on a phone or computer. Nothing to install. Try the free preview at <a href="https://study.solvinglifewith.com/">study.solvinglifewith.com</a>. The CDL app alone is $10.</p>
<p>These apps help you study for the exams. Buying one does not mean Solving Life LLC holds that license.</p>""", "bundle")

    product("/product-page/cdl-permit-prep-app-12-months",
            "CDL Permit Prep App, 12 Months | Solving Life LLC",
            "CDL permit knowledge-test practice for 12 months, $10. General knowledge, air brakes and combination vehicles.",
            "CDL permit prep app, 12 months", "$10",
            """<p>Study for the CDL permit knowledge tests: General Knowledge, Air Brakes and Combination Vehicles, with questions built from the national model commercial driver manual. Check your own state's manual for local rules and fees.</p>
<p>Free one-hour preview at <a href="https://study.solvinglifewith.com/cdl/">study.solvinglifewith.com/cdl/</a>. Studying for more than the CDL? The <a href="/product-page/all-4-exam-study-apps-12-months-buy-one-get-all">all-apps bundle is $49</a>.</p>""", "cdl")

    page("/privacy", "Privacy Policy | Solving Life LLC",
         "How Solving Life LLC collects, protects and uses your information, including the written information security plan, tax-data rules and a 7-year retention period.",
         f"""<section class="block"><div class="wrap" style="max-width:820px">{h1("Privacy and security")}<p class="muted">Updated December 5, 2026</p>
<h2>What we collect</h2><p>We collect what we need to answer you and to prepare a return or keep books: your name, phone number, email address, state, and the service you ask about. The website forms never ask for a Social Security number, an ITIN, a bank account, or a tax document. Those go only through the encrypted client portal, which uses multi-factor authentication.</p>
<h2>How we protect it</h2><p>We keep a Written Information Security Plan (WISP) under the FTC Safeguards Rule and follow the safeguards described in IRS Publication 4557. Measures include multi-factor authentication on client systems, encrypted devices, limited access to files, and a breach-response plan that includes notifying affected clients and authorities when the law requires it.</p>
<h2>How we use it</h2><p>We use your information to reply by text or email and to prepare the work you asked for. We do not sell or rent it. Tax return information is protected by Internal Revenue Code section 7216 and is used only to prepare your return and as you authorize in writing.</p>
<h2>How long we keep it</h2><p>Client records are kept for at least 7 years and then destroyed. If a team member outside the United States would see tax return information, that happens only after you sign a consent.</p>
<h2>Text messages (SMS)</h2><p>Solving Life LLC sends text messages from (720) 640-1644 only to people who check the text consent box on our forms or who text us first. Texts are about your request and your tax return: quotes, document requests, status updates and reminders. Message frequency varies. Message and data rates may apply. Reply STOP at any time to stop texts, or HELP for help; you can also email info@solvinglifellc.com. Consent to texts is not a condition of any purchase. We do not sell, rent or share mobile numbers or text-message consent with any third party or affiliate for their marketing purposes. Text-messaging originator opt-in data and consent are never shared with third parties, except the phone carrier and texting provider that deliver the messages.</p><h2>Your choices</h2><p>You may ask what contact information we hold, ask us to correct it, or ask us to delete what we are not required to keep. Email {EMAIL}.</p>
<p>General information about our practices, not legal advice.</p>
</div></section>""", robots="noindex, follow")

    page("/terms", "Terms of Service | Solving Life LLC",
         "Terms for using the Solving Life LLC website and for tax preparation, ITIN help and bookkeeping.",
         f"""<section class="block"><div class="wrap" style="max-width:820px">{h1("Terms of service")}<p class="muted">Updated December 5, 2026</p>
<p>These terms cover the website and the services you engage Solving Life LLC to perform. If you do not agree, do not use the site. A written engagement for a return or a bookkeeping job controls if it differs from this page.</p>
<h2>Services and fees</h2><p>Solving Life LLC provides tax preparation, ITIN help and bookkeeping. Fees are posted on the pricing page. We confirm your price in writing before work starts. We do not take payment out of your refund. You pay the invoice before we e-file.</p>
<h2>Your information</h2><p>You are responsible for complete and accurate information and for the documents that support it. We rely on what you provide.</p>
<h2>The website</h2><p>The text, graphics and software on this site belong to Solving Life LLC. You may not copy them for a commercial use without written permission. Pages are general information, not tax or legal advice.</p>
<h2>No promised results</h2><p>We do not guarantee a refund amount, a processing time, or a particular outcome. The IRS and state agencies set those timelines. Solving Life LLC is not liable for an agency delay or an agency action.</p>
<h2>Text messages (SMS)</h2><p>If you check the text consent box or text us, you agree to receive texts from Solving Life LLC at (720) 640-1644 about your request and your tax return (quotes, document requests, status updates, reminders). Message frequency varies. Message and data rates may apply. Reply STOP to cancel or HELP for help. Carriers are not liable for delayed or undelivered messages. Consent is not a condition of purchase. See the Privacy Policy for how we handle your number.</p><h2>Colorado law</h2><p>These terms are governed by Colorado law. Contact {EMAIL} or text {PHONE}.</p>
</div></section>""", robots="noindex, follow")

    page("/disclaimer", "Disclaimer | Solving Life LLC",
         "Solving Life LLC is not a law firm and is not affiliated with the IRS. Website content is general information, not tax or legal advice.",
         f"""<section class="block"><div class="wrap" style="max-width:820px">{h1("Disclaimer")}
<p>Solving Life LLC provides tax preparation, help with IRS notices, ITIN services and bookkeeping. We are not a law firm. Our staff are not attorneys. We do not give legal or immigration advice and we do not prepare immigration forms. We are not affiliated with or endorsed by the Internal Revenue Service or any government agency.</p>
<p>Website content is general information, not tax, legal, or accounting advice for your situation. We do not guarantee refunds, refund amounts, processing times, or outcomes. Timing is set by the IRS and state agencies.</p>
<p>We do not represent clients before the IRS. A letter-review service means we explain the notice and draft a response for you to send.</p>
</div></section>""", robots="noindex, follow")

    page("/accessibility", "Accessibility | Solving Life LLC",
         "Solving Life LLC aims to meet WCAG 2.1 Level AA. If a page is hard to use, text (720) 640-1644 or email info@solvinglifellc.com.",
         f"""<section class="block"><div class="wrap" style="max-width:820px">{h1("Accessibility")}
<p>We aim to meet the Web Content Accessibility Guidelines (WCAG) 2.1 Level AA. Pages use real headings, labels on form fields, visible keyboard focus, text that can resize, and color that is not the only way to understand a price or a status. Decorative icons are hidden from screen readers because the words next to them carry the meaning.</p>
<p>If something is hard to use, text {PHONE} or email {EMAIL}. We will help you complete the task another way, including by text or email if the website gets in the way.</p>
</div></section>""", robots="noindex, follow")

    page("/videos", "Videos | Solving Life LLC",
         "Tax, bookkeeping and small-business videos from Solving Life LLC. Tap to play. Exam-prep videos stay on the study site.",
         f"""<section class="block"><div class="wrap">{h1("Videos")}
<p>Tax, bookkeeping and small-business walkthroughs from <a href="https://www.youtube.com/@solvinglifellc">@SolvingLifeLLC</a>. Exam-prep videos are not on this site. Tap to play. The video loads only after you press play.</p>
<div class="grid cols-3">
{video_card("OCh7EJj8PQw", "2:27", "How to install the free tax organizer")}
{video_card("NhELFHhFvak", "5:00", "Contractor and 1099 bookkeeping sheet")}
{video_card("f-ehtHOIoKQ", "4:24", "Free contractor and 1099 manager")}
</div>
<p class="note">A longer file from the previous site could not be downloaded. More of the channel is at <a href="https://www.youtube.com/@solvinglifellc">youtube.com/@solvinglifellc</a>.</p>
</div></section>""")

    partner_states = "".join(f'<option value="{E(s)}">{E(STATE_NAMES[s])}</option>' for s in STATES if s != "Outside the US")
    # Partner hero. Change the headline and subhead here. The rest of /partners stays in site_llc/partners_body.html.
    PARTNER_HERO_H1 = "Your clients, your pricing, your practice."
    PARTNER_HERO_SUB = [
        "Start with family. Then help friends, coworkers and your whole network, as a favor or as paying clients. You set your prices. You keep your preparation fees. We take no cut. The knowledge is permanent. The income is optional: even if you stop preparing returns, the skills stay with you. Grow as much as you want, at your own pace, your own way. We put no cap on how many clients you serve. Scale to full-time work, or a career you can take into retirement, whenever you choose.",
        "Prepare your own and your family's returns with confidence instead of paying someone else, and understand the credits and deductions your family may qualify for. One season fee covers the software, training, support and the full toolkit. There is no bureau fee on returns without a bank product. For many families, that alone can make the fee worth it.",
        "A PTIN is $18.75. Start for $25 a month, with free training and free Enrolled Agent exam prep. Filing season opens in late January, and an EFIN can take up to 45 days, so apply now. Anyone who prepares returns for pay needs a PTIN, and e-filing for others requires your own EFIN. Use skills you already have, from numbers and bookkeeping to customer service, teaching or military experience.",
    ]
    hero_sub = "".join(f'<p class="lead">{E(p)}</p>' for p in PARTNER_HERO_SUB)
    from partner_personas import personas_html
    partner_body = open(os.path.join(os.path.dirname(__file__), "partners_body.html"), encoding="utf-8").read().replace("%%STATES%%", partner_states).replace("%%HERO_H1%%", E(PARTNER_HERO_H1)).replace("%%HERO_SUB%%", hero_sub).replace("%%PERSONAS%%", personas_html())
    page("/partners", "Become a Tax Office Partner | Solving Life Tax",
         "Professional tax software, bank-product enrollment help, training and support for independent preparers. Every fee is published. Join the founding-partner list.",
         partner_body)
    page("/404", "Page not found | Solving Life LLC",
         "That page is not on the Solving Life LLC site.",
         f"""<section class="block"><div class="wrap">{h1("Page not found")}<p>Try the <a href="/">home page</a>, <a href="/pricing">pricing</a>, or <a href="/get-started">start your return</a>.</p></div></section>""",
         robots="noindex")
    # 404.html is what Workers serves for unknown paths. The generator wrote 404.html via path /404.
    # Also keep it out of the public sitemap (robots noindex path still added? we passed robots so not added). Good.

def scrub(text):
    text = text.replace("WhatsApp", "Messenger")
    text = text.replace("Price-beat guarantee:", "")
    text = re.sub(r"\bofficial IRS\b", "IRS", text, flags=re.I)
    text = text.replace("Call or text", "Text or email")
    text = text.replace("call or text", "text or email")
    text = text.replace("Book a time", "Start your return")
    text = text.replace("Book an appointment", "Start your return")
    text = text.replace("including the in-person options above", "including the IRS submission options above")
    return text

SKIP_LABELS = {
    "Home", "Services", "Pricing", "About", "FAQ", "Blog", "Contact", "Contact Us",
    "IRS Representation", "Free Apps", "All Posts", "Tax Tips", "See All",
    "How it works", "What to bring", "Client portal", "Pay an invoice",
    "Privacy & Security", "Terms", "Disclaimer", "Accessibility",
}

def rewrite_href(href):
    if "irs-representation" in href:
        return "/irs-letters"
    if "/blog/categories/tax-tips" in href:
        return "/blog"
    if href.startswith("https://www.solvinglifellc.com"):
        path = href.split("solvinglifellc.com", 1)[1] or "/"
        if path.startswith("/profile/"):
            return ""
        return path
    if "/profile/" in href:
        return ""
    return href

def linkify(text, links):
    raw = scrub(text)
    usable = []
    for item in links:
        label = item["label"].strip()
        href = rewrite_href(item["href"])
        if not href or not label or label in SKIP_LABELS or label.startswith("IRS Representation"):
            continue
        if "profile/" in item["href"] or len(label) < 3:
            continue
        usable.append((label, href))
    usable.sort(key=lambda x: len(x[0]), reverse=True)
    spans = []
    for m in re.finditer(r"https?://\S+", raw):
        href = rewrite_href(m.group(0)) or m.group(0)
        spans.append((m.start(), m.end(), m.group(0), href))
    def overlaps(span, other):
        return not (other[1] <= span[0] or span[1] <= other[0])
    for label, href in usable:
        start = 0
        while True:
            i = raw.find(label, start)
            if i < 0:
                break
            end = i + len(label)
            if any(overlaps((i, end), (a, b)) for a, b, _, _ in spans):
                start = i + 1
                continue
            spans.append((i, end, label, href))
            break
    if "Start your return" in raw:
        i = raw.find("Start your return")
        end = i + len("Start your return")
        if not any(overlaps((i, end), (a, b)) for a, b, _, _ in spans):
            spans.append((i, end, "Start your return", "/get-started"))
    spans.sort()
    out = []
    cursor = 0
    for start, end, label, href in spans:
        if start < cursor:
            continue
        out.append(E(raw[cursor:start]))
        out.append(f'<a href="{E(href)}">{E(label)}</a>')
        cursor = end
    out.append(E(raw[cursor:]))
    return "".join(out)

def load_posts():
    links = {}
    link_path = os.path.join(WIX, "links.json")
    if os.path.exists(link_path):
        links = json.load(open(link_path))
    posts = []
    folder = WIX
    for name in sorted(os.listdir(folder)):
        if not name.startswith("post__") or not name.endswith(".txt"):
            continue
        slug = name[len("post__"):-4]
        lines = open(os.path.join(folder, name), encoding="utf-8").read().splitlines()
        h1s = ""
        blocks = []
        for line in lines:
            if line.startswith("H1 "):
                h1s = line[3:].strip()
            m = re.match(r"^(p|h2|h3|li): (.*)$", line)
            if not m:
                continue
            kind, val = m.group(1), m.group(2)
            if val.startswith("©") or val.startswith("Sensitive documents") or val.startswith("Solving Life LLC is an online"):
                break
            if val.strip() in ("Recent Posts", "QuickBooks ProAdvisor"):
                break
            blocks.append((kind, val))
        title = slug.replace("-", " ")
        if h1s.startswith("["):
            try:
                got = ast.literal_eval(h1s)
                if got:
                    title = got[0]
            except Exception:
                pass
        body_blocks = []
        started = False
        for kind, val in blocks:
            if not started:
                if "min read" in val:
                    val = val.split("min read", 1)[1].strip()
                    if val.lower().startswith(title.lower()):
                        val = val[len(title):].strip()
                    started = True
                    if val and not val.startswith("Updated:"):
                        body_blocks.append(("p", val))
                continue
            if kind == "p" and (val.startswith("Individual & family taxes") or val.startswith("How it works")):
                break
            if val.strip() in ("Tax Tips",) or val.strip().startswith("Updated:"):
                continue
            body_blocks.append((kind, val))
        if not body_blocks:
            continue
        posts.append({"slug": slug, "title": title, "blocks": body_blocks, "links": links.get(slug, [])})
    return posts

DATES = {
    "get-an-itin-without-mailing-your-passport-to-the-irs": "2026-11-29",
    "married-to-a-non-u-s--citizen-you-can-file-a-joint-return-while-the-green-card-is-pending": "2026-11-29",
    "2027-tax-deadlines-add-them-to-your-phone-calendar": "2026-12-04",
    "stop-overpaying-for-exam-prep-every-solving-life-study-app-in-one-place": "2026-12-04",
    "solving-life-llc-tax-preparation-bookkeeping-quickbooks-arvada-colorado": "2026-12-04",
    "tax-document-checklist-for-2027-filing-your-2026-return": "2026-12-04",
    "contractor-1099-bookkeeping-sheet-video-tutorial": "2026-12-04",
    "free-contractor--1099-manager-app-for-small-crews": "2026-12-04",
    "free-solving-life-organizer-app-how-to-install": "2026-12-04",
}

def build_posts(posts):
    cards = []
    tax_slugs = []
    for post in posts:
        slug = post["slug"]
        title = post["title"]
        date = DATES.get(slug, "2026-11-28")
        html_bits = []
        first_p = ""
        for kind, val in post["blocks"]:
            if "price-beat" in val.lower():
                continue
            linked = linkify(val, post["links"])
            if kind == "h2":
                html_bits.append(f"<h2>{E(scrub(val))}</h2>")
            elif kind == "h3":
                html_bits.append(f"<h3>{E(scrub(val))}</h3>")
            elif kind == "li":
                html_bits.append(f"<li>{linked}</li>")
            else:
                if not first_p and not val.strip().startswith("Updated:"):
                    first_p = scrub(val)
                html_bits.append(f"<p>{linked}</p>")
        # Wrap consecutive <li> in ul. Simple pass.
        joined = []
        buffer = []
        def flush():
            if buffer:
                joined.append("<ul>" + "".join(buffer) + "</ul>")
                buffer.clear()
        for bit in html_bits:
            if bit.startswith("<li>"):
                buffer.append(bit)
            else:
                flush()
                joined.append(bit)
        flush()
        desc = re.sub(r"\s+", " ", first_p)[:155]
        feat = f"/img/posts/{slug}.webp"
        feat_tag = ""
        if os.path.exists(os.path.join(ROOT, "img", "posts", slug + ".webp")):
            feat_tag = f'<p><img src="{feat}" width="1200" height="630" alt="{E(title)}" loading="lazy"></p>'
        post_videos = {
            "free-solving-life-organizer-app-how-to-install": ("OCh7EJj8PQw", "2:27", "How to install the free tax organizer"),
            "contractor-1099-bookkeeping-sheet-video-tutorial": ("NhELFHhFvak", "5:00", "Contractor and 1099 bookkeeping sheet"),
            "free-contractor--1099-manager-app-for-small-crews": ("f-ehtHOIoKQ", "4:24", "Free contractor and 1099 manager"),
        }
        vid_tag = video_card(*post_videos[slug]) if slug in post_videos else ""
        body = f'<article class="post wrap"><p class="meta"><a href="/blog">Blog</a> · <time datetime="{date}">{date}</time></p>{h1(title)}{vid_tag}{feat_tag}{"".join(joined)}<p class="note">General information, not tax or legal advice.</p><p><a href="/get-started">Start your return</a> · <a href="/blog">More from the blog</a></p></article>'
        page(f"/post/{slug}", f"{title} | Solving Life LLC", desc or title, body)
        tab = "videos" if slug in post_videos else "expat" if any(k in slug for k in ("expat", "nonresident", "f-1", "itin", "abroad", "non-u", "1040-nr", "foreign", "casino")) else "business" if any(k in slug for k in ("contractor", "1099", "bookkeep", "crew")) else "checklist" if any(k in slug for k in ("checklist", "deadline", "tax-move", "refund", "document", "calendar")) else "other"
        cards.append((date, slug, title, desc, tab))
        if not any(k in slug for k in ("permit", "citizenship", "enrolled-agent", "nmls", "customs-broker", "series-65", "sie-exam", "adjuster", "exam-prep", "study-app")):
            tax_slugs.append(slug)
    cards.sort(reverse=True)
    def card_img(slug):
        if os.path.exists(os.path.join(ROOT, "img", "posts", slug + ".webp")):
            return f'<img src="/img/posts/{slug}.webp" width="640" height="360" alt="" loading="lazy">'
        return ""
    grid = "".join(f'<a class="card post-card" data-tab="{tab}" href="/post/{slug}">{card_img(slug)}<span class="meta">{date}</span><h2>{E(title)}</h2><p>{E(desc)}</p></a>' for date, slug, title, desc, tab in cards)
    video_row = video_card("OCh7EJj8PQw", "2:27", "How to install the free tax organizer") + video_card("NhELFHhFvak", "5:00", "Contractor and 1099 bookkeeping sheet") + video_card("f-ehtHOIoKQ", "4:24", "Free contractor and 1099 manager")
    page("/blog", "Blog and Vlog | Solving Life LLC",
         "Tax checklists, small-business tools, expat notes and short videos from Solving Life LLC.",
         f"""<section class="hero"><div class="wrap">{h1("Blog and Vlog")}<p class="lead">Tax, bookkeeping and small-business notes, plus short videos. Exam-prep videos stay on the study site.</p></div></section>
<section class="block"><div class="wrap">
<div class="tabs" role="tablist">
<button type="button" data-filter="videos" aria-pressed="false">Videos</button>
<button type="button" data-filter="checklist" aria-pressed="false">Tax checklists</button>
<button type="button" data-filter="business" aria-pressed="false">Small business tools</button>
<button type="button" data-filter="expat" aria-pressed="false">Expat and nonresident</button>
</div>
<div class="grid cols-3" id="vlog-row">{video_row}</div>
<div class="grid" id="post-grid">{grid}</div>
</div></section>
<script>
document.querySelectorAll(".tabs button").forEach(function (btn) {{
  btn.addEventListener("click", function () {{
    var on = btn.getAttribute("aria-pressed") === "true";
    document.querySelectorAll(".tabs button").forEach(function (b) {{ b.setAttribute("aria-pressed", "false"); }});
    var filter = on ? "" : btn.getAttribute("data-filter");
    if (!on) btn.setAttribute("aria-pressed", "true");
    document.querySelectorAll("#post-grid .post-card").forEach(function (card) {{
      card.hidden = filter && filter !== "videos" && card.getAttribute("data-tab") !== filter;
    }});
    var row = document.getElementById("vlog-row");
    if (row) row.hidden = filter && filter !== "videos";
  }});
}});
</script>""")
def write_sitemap():
    # De-duplicate while keeping order.
    seen = set()
    lines = ['<?xml version="1.0" encoding="UTF-8"?>', '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">']
    for path, canon in SITEMAP:
        if canon in seen or path == "/404":
            continue
        seen.add(canon)
        lines.append(f"<url><loc>{canon}</loc></url>")
    lines.append("</urlset>")
    with open(os.path.join(ROOT, "sitemap.xml"), "w") as f:
        f.write("\n".join(lines) + "\n")
    robots = """User-agent: *
Allow: /
Disallow: /api/

Sitemap: https://www.solvinglifellc.com/sitemap.xml
"""
    with open(os.path.join(ROOT, "robots.txt"), "w") as f:
        f.write(robots)

def main():
    # GUARD (Dec 16 2026): llc/*.html has been edited by hand since Dec 8 (prices, cash/ACH notes,
    # FAQ, heroes, og:image, SMS sections). A test run on Dec 16 changed 69 pages and removed
    # 2,246 lines. Do not rebuild until this generator is brought up to date with llc/.
    if os.environ.get("FORCE_STALE_BUILD") != "1":
        raise SystemExit("STOP: site_llc/build_site.py is out of date with llc/ and would roll back the live site. "
                         "Edit llc/*.html directly. See HISTORY.md (Dec 16 2026).")
    post_dir = os.path.join(ROOT, "post")
    if os.path.isdir(post_dir):
        for name in os.listdir(post_dir):
            if name.endswith(".html"):
                os.remove(os.path.join(post_dir, name))
    services = os.path.join(ROOT, "services.html")
    if os.path.exists(services):
        os.remove(services)
    # Drop the empty tax-tips placeholder's duplicate by building pages first, then posts overwrite tax-tips.
    build_pages()
    posts = load_posts()
    if not posts:
        raise SystemExit("No captured blog posts in site_llc/wix/. Refusing to publish an empty blog.")
    build_posts(posts)
    # Partners page is softly hidden until the tax bureau is approved (Dec 6, 2026).
    # The full page is saved in site_llc/partners_full_saved.html. Set to False to bring it back.
    if PARTNERS_SOFT_HIDDEN:
        import shutil
        shutil.copy(os.path.join(os.path.dirname(__file__), "partners_soon.html"), os.path.join(ROOT, "partners.html"))
        SITEMAP[:] = [u for u in SITEMAP if u[0] != "/partners"]
    write_sitemap()
    # Move 404 to the filename Workers expects. page() already wrote llc/404.html via path /404.
    print("pages in sitemap", len(SITEMAP), "posts", len(posts))

if __name__ == "__main__":
    main()
