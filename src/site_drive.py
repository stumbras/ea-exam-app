"""Builds the free driver's license and motorcycle permit practice pages in pwa/company/:
drivers-license-practice-test.html (hub), motorcycle-permit-practice-test.html, and one page per state and D.C.
Questions are in free/car.txt and free/moto.txt (question|right|wrong|wrong|wrong|explanation), written by Solving Life LLC to
cover rules and signs that hold in every state. State-specific rules (speed limits, test length, fees) are NOT included yet:
each state page says so and points to the official state handbook. Also writes free/urls.txt for the sitemap."""
import json, html, hashlib
from promo import PROMO, PROMO_CSS, TOPBAR
E = html.escape
def load(f): return [dict(zip("qcabxe", [p for p in l.rstrip("\n").split("|")])) for l in open(f, encoding="utf-8") if l.strip()]
def norm(rows): return [dict(q=r["q"], c=r["c"], w=[r["a"], r["b"], r["x"]], e=r["e"]) for r in rows]
CAR, MOTO = norm(load("free/car.txt")), norm(load("free/moto.txt"))
STATES = ["Alabama","Alaska","Arizona","Arkansas","California","Colorado","Connecticut","Delaware","District of Columbia","Florida","Georgia","Hawaii","Idaho","Illinois","Indiana","Iowa","Kansas","Kentucky","Louisiana","Maine","Maryland","Massachusetts","Michigan","Minnesota","Mississippi","Missouri","Montana","Nebraska","Nevada","New Hampshire","New Jersey","New Mexico","New York","North Carolina","North Dakota","Ohio","Oklahoma","Oregon","Pennsylvania","Rhode Island","South Carolina","South Dakota","Tennessee","Texas","Utah","Vermont","Virginia","Washington","West Virginia","Wisconsin","Wyoming"]
slug = lambda s: s.lower().replace(" ", "-") + "-permit-practice-test"
SITE = "https://solvinglifewith.com/"
h = lambda s: int(hashlib.md5(s.encode()).hexdigest(), 16)
CSS = """.cta{background:#0F1B2D;color:#fff;border-radius:14px;padding:22px;margin:28px 0}.cta p{color:#DDE5F0}.cta h2{color:#fff;margin-top:0}.cta a.lk{color:#9FE1CB}
.tool{border:1px solid #D9E0EA;border-radius:14px;padding:18px;background:#fff;margin:18px 0}.prog{color:#44546A;font-size:14px}
#quiz h2{font-size:21px;margin:6px 0 12px}#quiz button{display:block;width:100%;text-align:left;min-height:48px;font-size:16px;border-radius:10px;padding:12px 14px;margin:8px 0;border:1px solid #9AA8BC;background:#fff;color:#0F1B2D;cursor:pointer}
#quiz button.ok{background:#E1F5EE;border-color:#0E7C66}#quiz button.no{background:#FDECEA;border-color:#B42318}#quiz button.go{background:#0E7C66;color:#fff;border-color:#0E7C66;font-weight:600;text-align:center}
.pq{border:1px solid #D9E0EA;border-radius:12px;padding:14px 16px;margin:12px 0;background:#fff}.pq ol{margin:8px 0 8px 22px;padding:0}.pq summary{cursor:pointer;color:#0E7C66;font-weight:600;min-height:32px}
.states{columns:2;list-style:none;padding:0}.states li{margin:6px 0}"""
JS = """const $=id=>document.getElementById(id),esc=s=>String(s).replace(/[&<>"]/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;"})[c]);
function shuf(a){a=a.slice();for(let i=a.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[a[i],a[j]]=[a[j],a[i]]}return a}
let S,M=[];try{M=JSON.parse(localStorage.getItem("drv-miss")||"[]")}catch(e){}function svM(){try{localStorage.setItem("drv-miss",JSON.stringify(M.slice(-60)))}catch(e){}}
function start(){try{window.slEv&&slEv("demo_start",(location.pathname.split("/").pop()||"drive").slice(0,40))}catch(_){}const mm=shuf(B.filter(d=>M.includes(d.q))).slice(0,8),st=shuf(B.slice(0,NS)).slice(0,Math.min(NS,15)),rest=shuf(B.slice(NS)),all=[];mm.concat(st,rest).forEach(d=>{if(!all.includes(d))all.push(d)});S={qs:shuf(all.slice(0,N)),i:0,ok:0,bad:[]};show()}
function show(){const d=S.qs[S.i];S.o=shuf([d.c].concat(d.w));S.done=0;
 $("quiz").innerHTML='<p class="prog">Question '+(S.i+1)+' of '+S.qs.length+' · correct: '+S.ok+'</p><h2>'+esc(d.q)+'</h2>'+S.o.map((t,k)=>'<button onclick="pick('+k+')">'+esc(t)+'</button>').join('')+'<div id="fb"></div>'}
function pick(k){if(S.done)return;S.done=1;const d=S.qs[S.i],bs=$("quiz").querySelectorAll("button"),r=S.o.indexOf(d.c);bs[r].className="ok";if(k===r){S.ok++;M=M.filter(x=>x!==d.q)}else{bs[k].className="no";S.bad.push(d);if(!M.includes(d.q))M.push(d.q)}svM();
 $("fb").innerHTML='<p>'+esc(d.e)+'</p><button class="go" onclick="next()">'+(S.i+1<S.qs.length?'Next question':'See my score')+'</button>'}
function next(){S.i++;if(S.i<S.qs.length)return show();const p=Math.round(100*S.ok/S.qs.length);try{window.slEv&&slEv("demo_done",(location.pathname.split("/").pop()||"drive").slice(0,30)+":"+p)}catch(_){}
 $("quiz").innerHTML='<h2>Your score: '+S.ok+' of '+S.qs.length+' ('+p+'%)</h2><p>'+(p>=80?'Good. Most states require between 70% and 88% to pass.':'Keep practicing. Most states require between 70% and 88% to pass.')+'</p>'+
 (S.bad.length?'<p><b>Review:</b></p><ul>'+S.bad.map(d=>'<li>'+esc(d.q)+' <i>'+esc(d.c)+'</i></li>').join('')+'</ul>':'')+'<button class="go" onclick="start()">Try a new test</button>'+((a=>a?'<a href="'+a.href+(a.href.includes('?')?'&':'?')+'utm_source=free_test_page&utm_medium=score" style="display:block;text-align:center;text-decoration:none;margin:16px 0 0;padding:14px 16px;border-radius:14px;background:#158A7E;color:#fff;font-weight:800">Keep practicing in the free app: it repeats what you miss →</a>':'')(document.querySelector('a[href*="study.solvinglifewith.com"]')))}"""
CTA = ('<div class="cta"><h2>Going for a CDL?</h2><p>CDL Permit Prep covers General Knowledge, Air Brakes, Combination Vehicles and every endorsement, for all 50 states. $10 for 12 months.</p>'
       '<p><a class="btn btn-main" href="https://www.solvinglifellc.com/product-page/cdl-permit-prep-app-12-months?utm_source=free_test_page&utm_medium=site&utm_campaign=drive">Get CDL Prep</a></p>'
       '<h2>Tax returns from $60</h2><p>Solving Life LLC prepares tax returns from simple to complicated. Single $60, married filing jointly $80, any return with kids $100, one state return included. We beat any posted price by $20.</p>'
       '<p><a class="btn btn-main" href="https://www.solvinglifellc.com/pricing?utm_source=free_test_page&utm_medium=site&utm_campaign=drive">See tax prices</a></p>'
       '<p>Studying for a career license? Every exam app (Enrolled Agent, Series 65, SIE, MLO, Texas Adjuster, Customs Broker, EDPNA, CDL) for 12 months: $49. <a class="lk" href="https://www.solvinglifellc.com/product-page/all-4-exam-study-apps-12-months-buy-one-get-all?utm_source=free_test_page&utm_medium=site&utm_campaign=drive">See the bundle</a> or <a class="lk" href="apps">see the study apps</a>.</p></div>')

import json as _json
from hero_quiz import hero_quiz
_HQGO = "start();var q=document.getElementById('quiz');if(q)q.scrollIntoView({behavior:'smooth',block:'start'})"
HQD = hero_quiz("Try a test question now", "You come to a red, eight-sided sign. What must you do?",
    ["Slow down and go if clear", "Come to a complete stop", "Yield only to trucks", "Stop only at night"], 1,
    "A red octagon is a STOP sign. Stop completely at the line (or before the crosswalk or intersection), yield to traffic and pedestrians, then go when it is safe.",
    "Keep going: full practice test", _HQGO, ["Free", "No sign-in", "All 50 states", "Answers explained"])
HQM = hero_quiz("Try a test question now", "When riding a motorcycle through a curve, where should you look?",
    ["At the road right in front of your wheel", "Through the turn, where you want to go", "At the center line only", "Down at your speedometer"], 1,
    "Turn your head and look through the turn to where you want to go. The motorcycle tends to go where you look.",
    "Keep going: full practice test", _HQGO, ["Free", "No sign-in", "Answers explained", "Works on any phone"])
_SG=[l.rstrip("\n").split("|") for l in open("free/signs.txt") if l.strip() and not l.startswith("#")]
_CAR=[l.rstrip("\n").split("|") for l in open("free/car.txt") if l.strip() and not l.startswith("#")]
SIGNS_GAL=('<h2>Road signs and signals you must know</h2><p>Tap a sign to see what it means.</p><div id="signgal" style="display:grid;grid-template-columns:repeat(auto-fill,minmax(140px,1fr));gap:10px"></div>'
 '<script>'+open("signs.js").read()+'window.SIGNQ='+_json.dumps({r[1]:r[0] for r in _SG})+';'
 '(function(){var L='+_json.dumps([[r[1],r[2]] for r in _SG]+[[r[0],r[1]] for r in _CAR])+';var g=document.getElementById("signgal"),h="";'
 'L.forEach(function(x){var pic=signPic(x[0]);if(!pic)return;h+=\'<details style="border:1px solid #D9E0EA;border-radius:12px;padding:10px;background:#fff;text-align:center"><summary style="list-style:none;cursor:pointer">\'+pic+\'<div style="font-size:13px;color:#44546A;margin-top:4px">What does it mean?</div></summary><div style="font-weight:700;margin-top:6px">\'+x[1].replace(/</g,"&lt;")+\'</div></details>\'});g.innerHTML=h})();</script>')
def static(qs):
    o = ""
    for i, d in enumerate(qs, 1):
        opts = sorted([d["c"]] + d["w"], key=lambda t: h(d["q"] + t)); L = "ABCD"[opts.index(d["c"])]
        o += (f'<div class="pq"><p><b>{i}.</b> {E(d["q"])}</p><ol type="A">' + "".join(f"<li>{E(t)}</li>" for t in opts) +
              f'</ol><details><summary>Show answer</summary><p><b>{L}. {E(d["c"])}</b></p><p>{E(d["e"])}</p></details></div>\n')
    return o
APPBTN_D = '<a href="https://study.solvinglifewith.com/drive-app?drive" data-ev="app_open" style="display:block;text-decoration:none;margin:18px 0;padding:18px 20px;border-radius:16px;background:linear-gradient(135deg,#102A49,#158A7E);color:#fff;font-weight:800;font-size:19px;line-height:1.25;box-shadow:0 8px 22px rgba(16,42,73,.2)">Open the full free app →<span style="display:block;font-weight:500;font-size:15px;margin-top:4px;color:#DCEBF5">Signs, rules and state questions with adaptive drills and mock tests. Free.</span></a>\n'
APPBTN_M = '<a href="https://study.solvinglifewith.com/moto-app?moto" data-ev="app_open" style="display:block;text-decoration:none;margin:18px 0;padding:18px 20px;border-radius:16px;background:linear-gradient(135deg,#102A49,#158A7E);color:#fff;font-weight:800;font-size:19px;line-height:1.25;box-shadow:0 8px 22px rgba(16,42,73,.2)">Open the full free app →<span style="display:block;font-weight:500;font-size:15px;margin-top:4px;color:#DCEBF5">Adaptive drills and mock tests for the motorcycle permit test. Free.</span></a>\n'
def faq_html(faqs):
    if not faqs: return ""
    return "<h2>Common questions</h2>" + "".join(f'<div class="pq"><h3 style="font-size:18px;margin:4px 0 8px">{E(q)}</h3><p>{E(a)}</p></div>' for q, a in faqs)
def ld(fn, h1, faqs):
    crumbs = [("Home", SITE), ("Driver's license practice test", SITE + "drivers-license-practice-test")]
    if fn != "drivers-license-practice-test": crumbs.append((h1, SITE + fn))
    g = [{"@type": "BreadcrumbList", "itemListElement": [{"@type": "ListItem", "position": i + 1, "name": n, "item": u} for i, (n, u) in enumerate(crumbs)]}]
    if faqs: g.append({"@type": "FAQPage", "mainEntity": [{"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": a}} for q, a in faqs]})
    return '<script type="application/ld+json">' + json.dumps({"@context": "https://schema.org", "@graph": g}, ensure_ascii=False).replace("</", "<\\/") + "</script>"
STUDY = "Read the official handbook once from start to finish, then learn the road signs by shape and color. Take practice tests until you score at least 85 to 90 percent several times in a row, and go back over every question you miss. Most mistakes are on numbers: following distance, how far ahead to signal, parking distances, speed limits and blood alcohol limits."
def page(fn, title, desc, h1, intro, bank, n, shown, extra="", ns=0, faqs=None, st=""):
    url = SITE + fn
    o = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{E(title)}</title>
<meta name="description" content="{E(desc)}">
<link rel="canonical" href="{url}">
<meta property="og:title" content="{E(title)}"><meta property="og:description" content="{E(desc)}"><meta property="og:url" content="{url}"><meta property="og:type" content="website">
<link rel="stylesheet" href="style.css">
{ld(fn, h1, faqs)}
<style>{CSS}
{PROMO_CSS}</style>
</head>
<body>
<header class="top"><div class="wrap"><a class="brand" href="./">Solving Life LLC</a><nav class="main" aria-label="Main"><a href="drivers-license-practice-test">Driver's test</a><a href="motorcycle-permit-practice-test">Motorcycle test</a><a href="citizenship-test">Citizenship test</a></nav></div></header>
<main class="page">
<h1>{E(h1)}</h1>
{HQM if fn.startswith("motorcycle") else HQD}
<div class="tool"><div id="quiz"><button class="go" onclick="start()">Start a free {n}-question practice test &rarr;</button><p class="prog">No sign-in. Answers and explanations after every question.</p></div></div>
{intro}
{APPBTN_M if fn.startswith("motorcycle") else (APPBTN_D.replace("drive-app?drive","drive-app?drive&amp;st="+st.replace(" ","+")) if st else APPBTN_D)}
{TOPBAR}
{extra}
{SIGNS_GAL if not fn.startswith("motorcycle") else ""}
{faq_html(faqs)}
{CTA}
<h2>Practice questions with answers</h2>
{static(shown)}
{PROMO}
<p>More free practice: <a href="drivers-license-practice-test">driver's license test, all states</a> · <a href="motorcycle-permit-practice-test">motorcycle permit test</a> · <a href="citizenship-test">U.S. citizenship test</a></p>
</main>
<footer class="bottom"><div class="wrap"><span>© 2026 Solving Life LLC. Practice questions are written by Solving Life LLC and are not official test questions. Not affiliated with any state DMV. Always study your state's official handbook.</span></div></footer>
<script>const B={json.dumps(bank, ensure_ascii=False).replace("</", "<\\/")},N={n},NS={ns};
{JS}</script>
</body></html>
"""
    open(f"pwa/company/{fn}.html", "w", encoding="utf-8").write(o)
urls = ["citizenship-test", "drivers-license-practice-test", "motorcycle-permit-practice-test"]
links = '<h2>Pick your state</h2><ul class="states">' + "".join(f'<li><a href="{slug(s)}">{E(s)}</a></li>' for s in STATES) + "</ul>"
page("drivers-license-practice-test", "Free Driver's Permit Practice Test 2026: All 50 States + DC",
     "Free DMV permit practice test for every state: road signs, right-of-way, signals and safe driving questions with answers and explanations. No sign-in.",
     "Free driver's license practice test",
     "<p>Free practice for the written knowledge (permit) test. These questions cover the road signs, signals and rules of the road that are the same in every state. No sign-in.</p><p>Each state also sets its own speed limits, test length and some rules, so read your state's official driver handbook before test day.</p>",
     CAR, 25, CAR, links, faqs=[
      ("How many questions are on the permit test?", "It depends on the state. Most written knowledge tests have between 18 and 50 multiple-choice questions, and most states require 70 to 88 percent to pass. Pick your state above: state pages list the number from that state's handbook where we have it."),
      ("Is the permit test the same as the learner's permit test?", "Yes. States call it the knowledge test, written test, learner's permit test or instruction permit test. It is the multiple-choice test you pass before you can practice driving with a licensed adult."),
      ("What is the best study guide for the permit test?", "Your state's official driver handbook is the study guide: every question comes from it. " + STUDY)])
page("motorcycle-permit-practice-test", "Free Motorcycle Permit Practice Test 2026, Every State",
     "Free motorcycle permit practice test: braking, turning, lane position, gear, hazards and passenger questions with answers and explanations. No sign-in.",
     "Free motorcycle permit practice test",
     "<p>Free practice for the motorcycle written knowledge test. The questions follow the safe-riding rules taught in state motorcycle operator manuals across the country. No sign-in.</p><p>Helmet laws, permit rules and test length differ by state, so read your state's official motorcycle manual too.</p>",
     MOTO, 20, MOTO)
import os
# Official test length / passing score, only where the state's own site states it. Checked Nov 30, 2026.
TESTFACT = {
 "North Carolina": "The North Carolina Driver Knowledge Test has 25 questions drawn from a pool of 100, and you must answer 20 correctly (80 percent). There is also a separate traffic signs test. Source: NCDMV, ncdot.gov/dmv, Driver License Sample Test Questions and Driver License Tests (checked November 2026).",
 "Nevada": "The Nevada written knowledge test has 25 multiple-choice questions and the passing score is 80 percent, which is 20 correct answers. Source: Nevada DMV, dmv.nv.gov, Written Knowledge Test (checked November 2026).",
 "Indiana": "The Indiana knowledge exam has two components, one on traffic signs and one on traffic rules and laws, and you must score 80 percent or higher on each component to pass. Source: Indiana BMV, in.gov/bmv, Driver's Manual chapter 9 and the BMV practice knowledge exam (checked November 2026).",
 "Virginia": "The Virginia knowledge exam has two parts. Part one is 10 road sign questions and you must answer all 10 correctly. Part two is 30 general knowledge questions and you must answer 24 correctly (80 percent). Source: Virginia DMV, dmv.virginia.gov, The Knowledge Exam (checked November 2026).",
 "Arizona": "The Arizona written permit test has 30 multiple-choice questions and you need 80 percent or higher to pass. Source: Arizona MVD, azdot.gov, Permit Test (at Home or in an Office) (checked November 2026).",
 "Oregon": "The Oregon Class C knowledge test has 35 multiple-choice questions and you must answer 28 correctly to pass (80 percent). Source: Oregon Driver Manual 2026-2027, oregon.gov/odot/dmv (checked November 2026).",
 "Washington": "The Washington knowledge test has 40 questions and you must get 32 correct to pass (80 percent). Source: Washington State Department of Licensing, dol.wa.gov, 'Do I need to take a test?' (checked November 2026).",
 "California": "California requires a passing score of 80 percent on the multiple-choice knowledge test, which is based on the California Driver's Handbook. The DMV's permit page does not list the number of questions. Source: California DMV, dmv.ca.gov, Instruction and Learner's Permits (checked November 2026).",
}
for s in STATES:
    sf = "free/state/" + s.lower().replace(" ", "-") + ".txt"
    if os.path.exists(sf):
        src = open(sf, encoding="utf-8").readline().lstrip("#").strip()
        rows = [dict(zip("qcabxe", l.rstrip("\n").split("|"))) for l in open(sf, encoding="utf-8") if l.strip() and not l.startswith("#")]
        assert all(len(r) == 6 for r in rows), sf
        ST = norm(rows)
        hm = next((r for r in rows if r["q"].lower().startswith("how many questions")), None)
        nq = (hm["e"] if hm else TESTFACT[s] if s in TESTFACT else f"{s} sets its own number of questions and passing score, and its licensing agency does not always publish the count. Most states use 20 to 50 multiple-choice questions and require 70 to 80 percent. The {src} and the agency's permit page have the current rules for {s}.")
        fq = [(f"How many questions are on the {s} permit test?", nq),
              (f"Is this the same as the {s} learner's permit test?", f"Yes. The written knowledge test for {'an' if s[0] in 'AEIOU' else 'a'} {s} learner's permit (also called an instruction permit) covers the rules in the {s} handbook plus the road signs and rules used in every state. That is what this practice test covers."),
              (f"How should I study for the {s} permit test?", f"Use the {src} as your study guide. " + STUDY)]
        lp = "Learner's Permit" if s in ("Maryland", "Massachusetts") else "Permit"
        page(slug(s), f"Free {s} DMV Permit Practice Test 2026 ({len(ST)+len(CAR)+len(_SG)} Questions)",
             f"Free {s} permit practice test 2026: {len(ST)+len(CAR)+len(_SG)} questions, {len(ST)} on {s} laws from the official handbook plus road signs and rules. Answers explained, no sign-in.",
             f"Free {s} {lp.lower()} practice test",
             f"<p>Free practice for the {E(s)} written knowledge test (the learner's permit test): {len(ST)+len(CAR)+len(_SG)} questions in all: {len(ST)} on rules that {E(s)} sets itself, plus {len(CAR)+len(_SG)} on the road signs, signals and rules of the road used in every state. No sign-in.</p><p class=\"prog\">{E(s)} questions are based on the {E(src)}. Laws change, so check the current handbook before test day.</p>",
             ST + CAR, 25, ST, ns=len(ST), faqs=fq, extra=f'<p>Riding a motorcycle in {E(s)}? Try the <a href="motorcycle-permit-practice-test">motorcycle permit practice test</a>.</p>', st=s)
        urls.append(slug(s)); print("state bank:", s, len(ST)); continue
    rot = sorted(CAR, key=lambda d: h(s + d["q"]))[:25]
    page(slug(s), f"Free {s} DMV Permit Practice Test 2026 with Answers",
         f"Free {s} driver's permit practice test: road signs, right-of-way and safe driving questions with answers. No sign-in.",
         f"Free {s} permit practice test",
         f"<p>Free practice for the {E(s)} written knowledge test. These questions cover the road signs, signals and rules of the road that apply in {E(s)} and every other state.</p><p><b>Not included yet:</b> rules that only {E(s)} sets, such as its speed limits, fines, permit ages and the length of its test. Read the official {E(s)} driver handbook from the state's licensing agency before test day.</p>",
         CAR, 25, rot, f'<p>Riding a motorcycle in {E(s)}? Try the <a href="motorcycle-permit-practice-test">motorcycle permit practice test</a>.</p>', st=s)
    urls.append(slug(s))
open("free/urls.txt", "w").write("\n".join(urls) + "\n"); print(len(urls), "pages")
