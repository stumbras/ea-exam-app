# Phase 2 step 6 (Nov 29, 2026): one landing page per paid app, for ads, outreach and partners.
#   solvinglifewith.com/enrolled-agent-exam-prep-app, /series-65-exam-prep-app, /cdl-permit-test-prep-app
# Run from site_practice.py (uses OUT, SITE, FOOT, urls). Sample questions come from product_samples.json
# (real questions from the app, made by tmp/samples.js). Question counts: tmp/counts.js on Nov 29, 2026.
# Rules: no ratings, no user counts, no pass rates, no owner name or photo; prices and refund wording as on the site.
import html as _h, json as _j
from hero_quiz import hero_quiz
_S = _j.load(open("product_samples.json"))
_BUNDLE = "https://www.solvinglifellc.com/product-page/all-4-exam-study-apps-12-months-buy-one-get-all"
_CDLBUY = "https://www.solvinglifellc.com/product-page/cdl-permit-prep-app-12-months"
import time as _time
_PROMO_END = 1798786799000  # Sun Dec 6, 2026, 11:59 PM Mountain: end of the free week
_P = [
 dict(slug="enrolled-agent-exam-prep-app", key="ea", x="study", name="Enrolled Agent Exam Prep",
  title="Enrolled Agent Exam Prep App: 3,200+ SEE Practice Questions",
  desc="EA exam (IRS SEE) study app: 3,200+ practice questions for Parts 1, 2 and 3, explanations, mock exams and drills that repeat your misses. Free to try.",
  h1="Enrolled Agent exam prep app",
  lead="Practice for all three parts of the IRS Special Enrollment Examination (SEE): individuals, businesses, and representation, practices and procedures.",
  inside=["More than 3,200 practice questions: about 1,350 for Part 1, 840 for Part 2 and 1,050 for Part 3, each with an explanation",
          "Mock exams for each part, plus adaptive drills that bring back the questions you miss",
          "Short lessons and flashcards for every exam domain, written for the 2026-2027 testing window",
          "A bookkeeping and QuickBooks course, real IRS forms you can tap through, and practice returns",
          "Progress saved to your account: start on your phone, continue on a computer"],
  facts=[("Exam", "IRS Special Enrollment Examination, 3 parts"), ("Fee", "$317 per part (testing window July 1, 2026 to February 28, 2027)"),
         ("Where", "PSI test centers or online with remote proctoring"), ("Full guide", '<a href="enrolled-agent-exam-guide">Cost, dates, how to sign up</a>')],
  start="https://study.solvinglifewith.com/?study&go=ea", buy=_BUNDLE, price="$49 for 12 months, and it unlocks every Solving Life exam app",
  more='<a href="enrolled-agent-exam-practice-questions">Free EA practice questions page</a> · <a href="podcast">Free EA podcast</a>'),
 dict(slug="series-65-exam-prep-app", key="s65", x="s65", name="Series 65 Exam Prep",
  title="Series 65 Exam Prep App: 650+ Practice Questions with Explanations",
  desc="Series 65 exam study app: 650+ practice questions with explanations, mock exams and drills that repeat what you miss. Free to try.",
  h1="Series 65 exam prep app",
  lead="Practice for the NASAA Series 65 Uniform Investment Adviser Law Examination: economics, investment vehicles, client strategies, and laws, regulations and ethics.",
  inside=["More than 650 practice questions, each with an explanation",
          "Flashcards and drills for the four exam sections, weighted like the NASAA outline",
          "Mock exams and adaptive drills that bring back the questions you miss",
          "Progress saved to your account: start on your phone, continue on a computer"],
  facts=[("Exam", "NASAA Series 65, Uniform Investment Adviser Law Examination"), ("Free practice", '<a href="series-65-practice-questions">Series 65 practice questions page</a>'),
         ("Listen", '<a href="podcast">Free Series 65 podcast</a>')],
  start="https://study.solvinglifewith.com/?s65", buy=_BUNDLE, price="$49 for 12 months, and it unlocks every Solving Life exam app",
  more='<a href="series-65-practice-questions">Free Series 65 practice questions</a> · <a href="sie-exam-practice-questions">SIE practice questions</a>'),
 dict(slug="cdl-permit-test-prep-app", key="cdl", x="cdl", name="CDL Permit Prep",
  title="CDL Permit Test Prep App: Air Brakes, Combination, Endorsements",
  desc="CDL permit test prep: General Knowledge, Air Brakes, Combination and every endorsement, with explanations and a pre-trip checklist. Try free, then $10 a year.",
  h1="CDL permit test prep app",
  lead="Practice for the commercial driver's license knowledge tests you take at the DMV before you get your CDL permit.",
  inside=["More than 200 practice questions: General Knowledge, Air Brakes and Combination Vehicles",
          "Endorsement sections: Passenger (P), School bus (S), Doubles/triples (T), Tank vehicles (N) and Hazardous materials (H)",
          "A pre-trip inspection checklist to practice for the skills test",
          "Mock tests scored like the real ones (80% to pass) and drills that repeat what you miss",
          "Progress saved to your account: start on your phone, continue on a computer"],
  facts=[("Tests", "General Knowledge, Air Brakes, Combination Vehicles, plus the endorsements you need"), ("Passing score", "80% on each knowledge test"),
         ("Car permit first?", '<a href="drivers-license-practice-test">Free driver\'s permit practice test</a>')],
  start="https://study.solvinglifewith.com/cdl-app?cdl", buy=_CDLBUY, price="$10 for 12 months",
  more='<a href="drivers-license-practice-test">Free driver\'s permit test, all states</a> · <a href="motorcycle-permit-practice-test">Free motorcycle permit test</a>'),
]
_CSS = """.hero{background:linear-gradient(135deg,#102A49,#158A7E);color:#fff;border-radius:18px;padding:22px 20px;margin:12px 0 18px}
.hero h1{color:#fff;margin:0 0 8px}.hero p{color:#E4F0F7;margin:6px 0}.hero .cta{display:block;text-align:center;background:#FFD666;color:#3A2A00;font-weight:800;font-size:19px;border-radius:14px;padding:15px 16px;margin:14px 0 8px;text-decoration:none}
.hero .buy{display:block;text-align:center;color:#fff;font-weight:600}.hero .fw{background:#E1F5EE;border:1px solid #0E7C66;border-radius:12px;padding:10px 14px;margin:10px 0;color:#0B3D2E}
.facts{border-collapse:collapse;width:100%}.facts td{border-top:1px solid #D9E0EA;padding:8px 6px;vertical-align:top}.facts td:first-child{font-weight:700;width:34%}
.sq{border:1px solid #D9E0EA;border-radius:14px;padding:14px 16px;margin:12px 0;background:#fff}.sq button{display:block;width:100%;text-align:left;min-height:46px;font-size:16px;border-radius:10px;padding:10px 12px;margin:7px 0;border:1px solid #9AA8BC;background:#fff;color:#0F1B2D;cursor:pointer}
.sq button.ok{background:#E1F5EE;border-color:#0E7C66}.sq button.no{background:#FDECEA;border-color:#B42318}.sq .ex{display:none;color:#334}.sq.done .ex{display:block}"""
def _hq(q, start):
    """First sample question as the 'try it now' card at the very top (Nov 30 2026). Its follow-up button opens the app."""
    opts = [q["c"]] + q["w"]; order = [1, 0, 2, 3][:len(opts)] if len(opts) >= 2 else [0]
    shown = [opts[k] for k in order]; right = order.index(0)
    go = "location.href=" + _j.dumps(start.replace("&amp;", "&"))
    return hero_quiz("Try a real practice question now", q["q"], shown, right, q["e"], "Keep going in the free app", go,
                     ["Free through Dec 31", "No card", "Explanations for every answer", "Works on any phone"])
def _sample_html(qs):
    out = []
    for i, q in enumerate(qs[:3]):
        opts = [q["c"]] + q["w"]
        order = sorted(range(len(opts)), key=lambda k: (k * 7 + i * 3) % len(opts))  # fixed shuffle, the right answer is not always first
        btns = "".join(f'<button data-ok="{1 if k == 0 else 0}">{_h.escape(opts[k])}</button>' for k in order)
        out.append(f'<div class="sq"><p><b>{i + 1}. {_h.escape(q["q"])}</b></p>{btns}<p class="ex">{_h.escape(q["e"])}</p></div>')
    return "".join(out)
_JS = """<script>(function(){var n=0;document.querySelectorAll('.sq').forEach(function(b){b.addEventListener('click',function(e){var t=e.target.closest('button');if(!t||b.classList.contains('done'))return;b.classList.add('done');
b.querySelectorAll('button').forEach(function(x){if(x.dataset.ok==='1')x.className='ok'});if(t.dataset.ok!=='1')t.className='no';
n++;try{if(window.slEv){if(n===1)slEv('demo_start',location.pathname.split('/').pop());if(n===document.querySelectorAll('.sq').length)slEv('demo_done',location.pathname.split('/').pop())}}catch(_){}})});
var fw=document.getElementById('fw');if(Date.now()>=%d){if(fw)fw.innerHTML=Date.now()<1798786799000?'<b>7 days free:</b> sign in with Google or an email code by December 31 and every Solving Life study app is free for 7 days. No card.':'Try it free: sign in with Google or an email code and study free for one hour. No card.';var q0=document.getElementById('fq0');if(q0&&q0.dataset.after)q0.textContent=q0.dataset.after}})()</script>""" % _PROMO_END
_HERO='<img src="img/exam/%s.webp" alt="" width="640" height="300" style="display:block;width:100%%;height:auto;aspect-ratio:32/15;object-fit:cover;border-radius:18px;margin:6px 0 16px;box-shadow:0 8px 22px rgba(16,42,73,.14)">'
for _p in _P:
    _u = f"utm_source=lp_{_p['key']}&amp;utm_medium=landing&amp;utm_campaign={_p['key']}"
    _start = _p["start"] + ("&amp;" if "?" in _p["start"] else "?") + _u
    _buy = _p["buy"] + "?" + _u
    _free_after = "Yes, to try: sign in with Google or an email code by December 31, 2026 and every app is free for 7 days, no card. After that it is " + _p["price"] + "."  # UPDATE after Dec 31, 2026: back to the one-hour wording
    _free_now = "Yes. Every Solving Life study app is completely free, with full access, through December 31, 2026. No sign-in needed and no card. After that it is " + _p["price"] + "."
    _faq = [("Is it free?", _free_now if _time.time() * 1000 < _PROMO_END else _free_after),
            ("Does it work on my phone?", "Yes. It runs in the browser on iPhone, Android and computers. You can add it to your home screen, and it works offline after the first visit."),
            ("Will it guarantee I pass?", "No study app can promise that. It helps you practice and find what you still miss. The app is not affiliated with or endorsed by the IRS, NASAA, FINRA or any state."),
            ("What if it does not work for me?", "For purchases on our website, write to us at info@solvinglifewith.com within 14 days if a product does not work as described.")]
    _ld = {"@context": "https://schema.org", "@graph": [
        {"@type": "SoftwareApplication", "name": "Solving Life " + _p["name"], "applicationCategory": "EducationalApplication", "operatingSystem": "Web, iOS, Android",
         "offers": {"@type": "Offer", "price": "10.00" if _p["key"] == "cdl" else "49.00", "priceCurrency": "USD", "url": _p["buy"]},
         "publisher": {"@type": "Organization", "name": "Solving Life LLC", "url": "https://solvinglifellc.com"}, "url": SITE + _p["slug"]},
        {"@type": "FAQPage", "mainEntity": [{"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": a}} for q, a in _faq]}]}
    _o = f'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{_h.escape(_p["title"])}</title>
<meta name="description" content="{_h.escape(_p["desc"])}">
<link rel="canonical" href="{SITE}{_p["slug"]}">
<meta property="og:title" content="{_h.escape(_p["title"])}"><meta property="og:description" content="{_h.escape(_p["desc"])}"><meta property="og:url" content="{SITE}{_p["slug"]}"><meta property="og:type" content="website">
<link rel="stylesheet" href="style.css">
<style>{_CSS}{PROMO_CSS}</style>
<script type="application/ld+json">{_j.dumps(_ld)}</script>
</head>
<body>
<header class="top"><div class="wrap"><a class="brand" href="./">Solving Life LLC</a><nav class="main" aria-label="Main"><a href="./">Home</a><a href="apps">Study apps</a><a href="free-practice-questions">Free practice questions</a></nav></div></header>
<main class="page">
<h1 class="ph1">{_h.escape(_p["h1"])}</h1>
{_HERO % ("ea" if "enrolled" in _p["slug"] else "s65" if "series-65" in _p["slug"] else "cdl")}
{_hq(_S[_p["key"]][0], _start)}
<section class="hero"><p>{_h.escape(_p["lead"])}</p>
<p class="fw" id="fw"><b>Free through December 31:</b> every Solving Life study app is completely free, with full access, through Thursday, December 31, 2026. No sign-in needed and no card. Sign in only if you want your progress saved.</p>
<a class="cta" href="{_start}">Start studying free &rarr;</a><a class="buy" href="{_buy}">Or get 12 months now: {_h.escape(_p["price"])}</a></section>
<h2>Try more questions from the app</h2>
{_sample_html(_S[_p["key"]][1:])}
<p><a class="btn btn-main" href="{_start}">Keep going in the app &rarr;</a></p>
<h2>What is inside</h2>
<ul>{"".join(f"<li>{_h.escape(x)}</li>" for x in _p["inside"])}</ul>
<h2>About the exam</h2>
<table class="facts">{"".join(f"<tr><td>{_h.escape(k)}</td><td>{v}</td></tr>" for k, v in _p["facts"])}</table>
<h2>Questions</h2>
{"".join(f"<details><summary>{_h.escape(q)}</summary><p{' id=\"fq0\" data-after=\"' + _h.escape(_free_after) + '\"' if i == 0 else ''}>{_h.escape(a)}</p></details>" for i, (q, a) in enumerate(_faq))}
<p>More free practice: {_p["more"]}</p>
{FOOT}{_JS}'''
    open(f"{OUT}/{_p['slug']}.html", "w").write(_o)
    urls.append(SITE + _p["slug"])
