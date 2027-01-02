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
const TOP={signs:/\\b(sign|signs|signal|signals|light|arrow|lines?|marking|painted|crosswalk|diamond|octagon|triangle|pennant|crossbuck|chevron)\\b/i,row:/(right-of-way|yield|four-way|intersection|pedestrian|emergency vehicle|school bus|roundabout|funeral|crossing guard)/i,dui:/(alcohol|blood alcohol|BAC|\\bBAL\\b|drug|DUI|DWI|DWAI|impair|points|suspen|revok|revoc|fine|insurance|consent|zero tolerance|marijuana|THC)/i,speed:/(speed|mph|park|hydrant|curb|feet of|following distance)/i};
function start(m){m=m||"p";try{window.slEv&&slEv("demo_start",((location.pathname.split("/").pop()||"drive").slice(0,32)+":"+m))}catch(_){}let qs;
 if(m==="state")qs=shuf(B.slice(0,NS));
 else if(m==="miss"){qs=shuf(B.filter(d=>M.includes(d.q)));if(!qs.length){$("quiz").innerHTML='<h2>Your Mistakes Bank is empty</h2><p>Questions you miss in any test here are saved on this phone. Take a practice test first.</p><button class="go" onclick="start()">Start a practice test</button>';go();return}}
 else if(TOP[m])qs=shuf(B.filter(d=>TOP[m].test(d.q+" "+d.c))).slice(0,30);
 else{const mm=shuf(B.filter(d=>M.includes(d.q))).slice(0,m==="sim"?0:8),st=shuf(B.slice(0,NS)).slice(0,Math.min(NS,m==="sim"?Math.round(SIM[0]/3):15)),rest=shuf(B.slice(NS)),all=[];mm.concat(st,rest).forEach(d=>{if(!all.includes(d))all.push(d)});qs=shuf(all.slice(0,m==="sim"?SIM[0]:N))}
 S={qs:qs,i:0,ok:0,bad:[],sim:m==="sim"};show();go()}
function go(){var q=$("quiz");if(!q)return;var tl=q.closest(".tool");if(tl)tl.style.display="";var t=q.getBoundingClientRect().top;if(t<0||t>innerHeight*.6)q.scrollIntoView({behavior:"smooth",block:"start"})}
function show(){const d=S.qs[S.i];S.o=shuf([d.c].concat(d.w));S.done=0;
 $("quiz").innerHTML='<p class="prog">'+(S.sim?'Exam Simulator · no hints until the end · ':'')+'Question '+(S.i+1)+' of '+S.qs.length+(S.sim?'':' · correct: '+S.ok)+'</p><h2>'+esc(d.q)+'</h2>'+S.o.map((t,k)=>'<button onclick="pick('+k+')">'+esc(t)+'</button>').join('')+'<div id="fb"></div>'}
function pick(k){if(S.done)return;S.done=1;const d=S.qs[S.i],bs=$("quiz").querySelectorAll("button"),r=S.o.indexOf(d.c);if(S.sim){if(k===r){S.ok++;M=M.filter(x=>x!==d.q)}else{S.bad.push(d);if(!M.includes(d.q))M.push(d.q)}svM();return next()}bs[r].className="ok";if(k===r){S.ok++;M=M.filter(x=>x!==d.q)}else{bs[k].className="no";S.bad.push(d);if(!M.includes(d.q))M.push(d.q)}svM();
 $("fb").innerHTML='<p>'+esc(d.e)+'</p><button class="go" onclick="next()">'+(S.i+1<S.qs.length?'Next question':'See my score')+'</button>'}
function next(){S.i++;if(S.i<S.qs.length)return show();const p=Math.round(100*S.ok/S.qs.length);try{window.slEv&&slEv("demo_done",(location.pathname.split("/").pop()||"drive").slice(0,30)+":"+p)}catch(_){}
 $("quiz").innerHTML='<h2>Your score: '+S.ok+' of '+S.qs.length+' ('+p+'%)</h2>'+(S.sim?'<p style="font-size:20px;font-weight:800;color:'+(p>=SIM[1]?'#127A68">PASS':'#B42318">NOT YET')+' (pass mark '+SIM[1]+'%)</p>':'')+'<p>'+(p>=80?'Good. Most states require between 70% and 88% to pass.':'Keep practicing. Most states require between 70% and 88% to pass.')+'</p>'+
 (S.bad.length?'<p><b>Review:</b></p><ul>'+S.bad.map(d=>'<li>'+esc(d.q)+' <i>'+esc(d.c)+'</i></li>').join('')+'</ul>':'')+'<button class="go" onclick="start()">Try a new test</button>'+((a=>a?'<a href="'+a.href+(a.href.includes('?')?'&':'?')+'utm_source=free_test_page&utm_medium=score" style="display:block;text-align:center;text-decoration:none;margin:16px 0 0;padding:14px 16px;border-radius:14px;background:#158A7E;color:#fff;font-weight:800">Keep practicing in the free app: it repeats what you miss →</a>':'')(document.querySelector('a[href*="study.solvinglifewith.com"]')))}"""
CTA = ('<div class="cta"><h2>Going for a CDL?</h2><p>CDL Permit Prep covers General Knowledge, Air Brakes, Combination Vehicles and every endorsement, for all 50 states. $10 for 12 months.</p>'
       '<p><a class="btn btn-main" href="https://www.solvinglifellc.com/product-page/cdl-permit-prep-app-12-months?utm_source=free_test_page&utm_medium=site&utm_campaign=drive">Get CDL Prep</a></p>'
       '<h2>Tax returns from $124</h2><p>Solving Life LLC prepares tax returns from simple to complicated. Single $124, married filing jointly $144, any return with kids $165, one state return included. We beat any posted price by $20.</p>'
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

import re as _re
_TOP={"signs":r"\b(sign|signs|signal|signals|light|arrow|lines?|marking|painted|crosswalk|diamond|octagon|triangle|pennant|crossbuck|chevron)\b","row":r"(right-of-way|yield|four-way|intersection|pedestrian|emergency vehicle|school bus|roundabout|funeral|crossing guard)","dui":r"(alcohol|blood alcohol|BAC|\bBAL\b|drug|DUI|DWI|DWAI|impair|points|suspen|revok|revoc|fine|insurance|consent|zero tolerance|marijuana|THC)","speed":r"(speed|mph|park|hydrant|curb|feet of|following distance)"}
def _tc(bank,k): return sum(1 for d in bank if _re.search(_TOP[k],d["q"]+" "+d["c"],_re.I))
# Official test length and pass mark, only where the state's own handbook or agency gives both (see free/state/*.txt and TESTFACT)
SIMF={"Florida":(50,80),"Georgia":(20,75),"Illinois":(35,80),"Massachusetts":(25,72),"Missouri":(25,80),"New Jersey":(50,80),"New York":(20,70),"Ohio":(40,75),"Pennsylvania":(18,83),"Wisconsin":(15,80),"Arizona":(30,80),"Oregon":(35,80),"Washington":(40,80)}
CARD_CSS=".pick{display:flex;flex-direction:column;gap:6px;margin:14px 0 6px;padding:14px;border-radius:16px;background:#F1F6F9}.pick select{font:inherit;font-size:17px;padding:12px;border-radius:12px;border:1px solid #C9D3DF;background:#fff}.tc{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:12px;margin:18px 0 8px}.tc a{all:unset}.tc button,.tc a{all:unset;box-sizing:border-box;cursor:pointer;display:flex;flex-direction:column;overflow:hidden;position:relative;border-radius:16px;background:#fff;border:1px solid #D9E0EA;box-shadow:0 2px 8px rgba(16,42,73,.06);min-height:128px}.tc a:hover,.tc button:hover{border-color:#158A7E;box-shadow:0 6px 18px rgba(16,42,73,.12)}.tc img{width:100%;height:104px;object-fit:cover;display:block;background:#E8EEF3}.tc div{display:flex;flex-direction:column;gap:4px;padding:22px 14px 14px;flex:1}.tc .i{position:absolute;left:12px;top:82px;width:38px;height:38px;border-radius:11px;display:flex;align-items:center;justify-content:center;border:3px solid #fff;box-sizing:border-box}.tc .sim .i{border-color:#14496A}.tc b{font-size:16px;color:#102A49}.tc span{font-size:13px;color:#44546A;line-height:1.35}.tc em{font-style:normal;font-size:13px;font-weight:800;color:#127A68;margin-top:auto}.tc .sim{background:linear-gradient(135deg,#102A49,#158A7E);border:0}.tc .sim b,.tc .sim span,.tc .sim em{color:#fff}.facts{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin:14px 0}.facts div{background:#F1F6F9;border-radius:14px;padding:10px 12px}.facts b{display:block;font-size:20px;color:#102A49}.facts span{font-size:12px;color:#44546A;line-height:1.3;display:block}"
_IC={"sim": ["#0E7C66", "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"12\" cy=\"13\" r=\"8\"/><path d=\"M12 9v4l3 2M9 2h6\"/></svg>"], "p": ["#2563EB", "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M9 5h10M9 12h10M9 19h10M4 5h.01M4 12h.01M4 19h.01\"/></svg>"], "state": ["#7C3AED", "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M3 21h18M5 21V10M9 21V10M15 21V10M19 21V10M2 10l10-6 10 6z\"/></svg>"], "signs": ["#DC2626", "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M8 2h8l6 6v8l-6 6H8l-6-6V8z\"/><path d=\"M8 12h8\"/></svg>"], "row": ["#D97706", "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M12 2l10 10-10 10L2 12z\"/><path d=\"M12 8v4m0 4h.01\"/></svg>"], "dui": ["#9333EA", "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M8 2h8l-1 9a3 3 0 0 1-6 0zM12 14v6M8 22h8\"/></svg>"], "speed": ["#0284C7", "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M5 3h14v18H5z\"/><path d=\"M9 17V7h4a3 3 0 0 1 0 6H9\"/></svg>"], "miss": ["#E11D48", "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" fill=\"none\" stroke=\"#fff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M21 12a9 9 0 1 1-3-6.7L21 8M21 3v5h-5\"/></svg>"]}
def cards(bank, ns, st, sim, signs=True, imgs=None):
    sq, sp = sim; real = st in SIMF
    c=[("sim","⏱️","Exam Simulator",f"{sq} questions, {sp}% to pass. No hints until the end." if real else f"{sq} questions, {sp}% to pass. Full-test practice.","Start exam")]
    c.append(("p","📝","Practice Test","25 mixed questions with answers explained after each one.","Start test"))
    if ns: c.append(("state","🏛️",f"{st} Laws",f"All {ns} questions on rules that {st} sets itself, from its handbook.","Start test"))
    for k,ic,t,dsc in [("signs","🛑","Road Signs & Signals","Shapes, colors, lights and pavement markings."),("row","🚸","Right-of-Way","Intersections, pedestrians, school buses, emergency vehicles."),("dui","🍺","Alcohol, Drugs & Penalties","Limits, points, suspensions and insurance."),("speed","🅿️","Speed, Distance & Parking","Speed rules, following distance and where not to park.")]:
        n=_tc(bank,k)
        if n>=10: c.append((k,ic,t,dsc,f"{min(n,30)} of {n} questions"))
    c.append(("miss","🔁","Mistakes Bank","Re-drill only the questions you missed. Saved on this phone.","Review mistakes"))
    facts=(f'<div class="facts"><div><b>{len(bank)+(len(_SG) if signs else 0)}</b><span>questions{" for "+E(st) if st else ""}</span></div>'
           +(f'<div><b>{sq} / {sp}%</b><span>real test / pass mark</span></div>' if real else '<div><b>Free</b><span>no sign-in needed</span></div>')
           +(f'<div><b>{len(_SG)}</b><span>road sign pictures</span></div></div>' if signs else '<div><b>Any phone</b><span>works offline in the app</span></div></div>'))
    return facts+'<h2 style="margin-top:6px">Choose a test</h2><div class="tc">'+"".join(f'<button class="{"sim" if k=="sim" else ""}" onclick="start(\'{k}\')" data-ev="test_{k}"><img src="img/drive/{(imgs or {}).get(k,k)}.webp" alt="" loading="lazy" width="300" height="180"><i class="i" style="background:{_IC[k][0]}">{_IC[k][1]}</i><div><b>{E(t)}</b><span>{E(d)}</span><em>{E(a)} →</em></div></button>' for k,ic,t,d,a in c)+'</div>'

_SOPT="".join(f'<option value="{slug(x)}">{E(x)}</option>' for x in STATES)
VEH=('<h2 style="margin-top:6px">What are you studying for?</h2><div class="tc veh">'
 '<a href="#pickstate" data-ev="veh_car"><img src="img/drive/sim.webp" alt="" loading="lazy" width="300" height="180"><div><b>Car (Class D/C)</b><span>Learner\'s permit and driver\'s license knowledge test.</span><em>Pick your state →</em></div></a>'
 '<a href="motorcycle-permit-practice-test" data-ev="veh_moto"><img src="img/drive/moto.webp" alt="" loading="lazy" width="300" height="180"><div><b>Motorcycle</b><span>Braking, curves, lane position, gear and hazards.</span><em>Start free →</em></div></a>'
 '<a href="https://study.solvinglifewith.com/cdl-app?cdl" data-ev="veh_cdl"><img src="img/drive/truck.webp" alt="" loading="lazy" width="300" height="180"><div><b>CDL</b><span>General Knowledge, Air Brakes, Combination and endorsements.</span><em>Open CDL app →</em></div></a></div>'
 '<div id="pickstate" class="pick"><label for="stsel"><b>Your state</b></label><select id="stsel" onchange="if(this.value)location.href=this.value"><option value="">Choose your state…</option>'+_SOPT+'</select></div>')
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
def page(fn, title, desc, h1, intro, bank, n, shown, extra="", ns=0, faqs=None, st="", tests="", sim=(25,80)):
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
{PROMO_CSS}{CARD_CSS}</style>
</head>
<body>
<header class="top"><div class="wrap"><a class="brand" href="./">Solving Life LLC</a><nav class="main" aria-label="Main"><a href="drivers-license-practice-test">Driver's test</a><a href="motorcycle-permit-practice-test">Motorcycle test</a><a href="citizenship-test">Citizenship test</a></nav></div></header>
<main class="page">
<h1>{E(h1)}</h1>
{tests}
{'' if tests else (HQM if fn.startswith("motorcycle") else HQD)}
<div class="tool"{' style="display:none"' if tests else ''}><div id="quiz"><button class="go" onclick="start()">Start a free {n}-question practice test &rarr;</button><p class="prog">No sign-in. Answers and explanations after every question.</p></div></div>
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
<script>const B={json.dumps(bank, ensure_ascii=False).replace("</", "<\\/")},N={n},NS={ns},SIM={list(sim)};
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
     CAR, 25, CAR, links, tests=VEH+cards(CAR, 0, "", (25,80)), faqs=[
      ("How many questions are on the permit test?", "It depends on the state. Most written knowledge tests have between 18 and 50 multiple-choice questions, and most states require 70 to 88 percent to pass. Pick your state above: state pages list the number from that state's handbook where we have it."),
      ("Is the permit test the same as the learner's permit test?", "Yes. States call it the knowledge test, written test, learner's permit test or instruction permit test. It is the multiple-choice test you pass before you can practice driving with a licensed adult."),
      ("What is the best study guide for the permit test?", "Your state's official driver handbook is the study guide: every question comes from it. " + STUDY)])
page("motorcycle-permit-practice-test", "Free Motorcycle Permit Practice Test 2026, Every State",
     "Free motorcycle permit practice test: braking, turning, lane position, gear, hazards and passenger questions with answers and explanations. No sign-in.",
     "Free motorcycle permit practice test",
     "<p>Free practice for the motorcycle written knowledge test. The questions follow the safe-riding rules taught in state motorcycle operator manuals across the country. No sign-in.</p><p>Helmet laws, permit rules and test length differ by state, so read your state's official motorcycle manual too.</p>",
     MOTO, 20, MOTO, tests=cards(MOTO, 0, "", (25,80), signs=False, imgs={"sim":"moto"}))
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
             ST + CAR, 25, ST, ns=len(ST), faqs=fq, tests=cards(ST + CAR, len(ST), s, SIMF.get(s,(25,80))), sim=SIMF.get(s,(25,80)), extra=f'<p>Riding a motorcycle in {E(s)}? Try the <a href="motorcycle-permit-practice-test">motorcycle permit practice test</a>.</p>', st=s)
        urls.append(slug(s)); print("state bank:", s, len(ST)); continue
    rot = sorted(CAR, key=lambda d: h(s + d["q"]))[:25]
    page(slug(s), f"Free {s} DMV Permit Practice Test 2026 with Answers",
         f"Free {s} driver's permit practice test: road signs, right-of-way and safe driving questions with answers. No sign-in.",
         f"Free {s} permit practice test",
         f"<p>Free practice for the {E(s)} written knowledge test. These questions cover the road signs, signals and rules of the road that apply in {E(s)} and every other state.</p><p><b>Not included yet:</b> rules that only {E(s)} sets, such as its speed limits, fines, permit ages and the length of its test. Read the official {E(s)} driver handbook from the state's licensing agency before test day.</p>",
         CAR, 25, rot, f'<p>Riding a motorcycle in {E(s)}? Try the <a href="motorcycle-permit-practice-test">motorcycle permit practice test</a>.</p>', st=s)
    urls.append(slug(s))
open("free/urls.txt", "w").write("\n".join(urls) + "\n"); print(len(urls), "pages")
