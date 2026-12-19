/* ================= MY TAX SCHOOL: the guided path (owner Dec 10 2026) =================
   "super fool proof, easy to follow, fun, not confusing, even for someone with no knowledge of the U.S. tax system.
   Start easy, early wins, build confidence, show performance and readiness, AI coach help, small bits, from zero to expert.
   Simulator integrated. Performance and times on HQ."
   Opens at study.solvinglifewith.com/?tp=me. One ordered path: short lessons (existing Tax Preparer Path lessons) and
   practice returns in the Solving Life Tax Pro simulator (/sim/, same site, so its progress is read from this browser).
   Progress lives in S.set.tp (cloud-synced with the signed-in account) and is reported to HQ by study_report.js. */
(function(){try{
const TJ_SIMKEY="sltax_pro_v1";
const TJ=[
 {id:"s1",ic:"👋",t:"Welcome: your first win",why:"Ten easy minutes. You will see what a tax preparer does and take your first look at the tax software.",sk:"basics",st:[
   ["intro","hello","How this course works",2],["les","u0a"],["sim","l2","Take a 3-minute tour of the tax software","#lesson=l2",3]]},
 {id:"shq",ic:"📱",t:"Using Solving Life HQ",why:"Install HQ on your iPhone and MacBook, learn the daily screens, handle calls and texts, and use the live Call Coach.",sk:"basics",st:[["les","uhq1"],["les","uhq2"],["les","uhq3"],["les","uhq4"]]},
 {id:"ssoc",ic:"📣",t:"Social Media in 30 Minutes",why:"Start with Lesson 1, then add one small area at a time: Reply, Video & Share, the rules, and later Leads.",sk:"basics",st:[["les","usoc1"],["les","usoc2"],["les","usoc3"],["les","usoc4"],["les","usoc5"],["les","usoc6"]]},
 {id:"s2",ic:"🇺🇸",t:"U.S. taxes from zero",why:"The words, the math and the calendar. No experience needed.",sk:"basics",st:[["les","u0b"],["les","u0c"],["les","u0d"],["les","u0e"],["les","u0f"]]},
 {id:"s3",ic:"☕",t:"Your first real return",why:"One person, one W-2. First you watch, then the software walks you through it, then you do it yourself.",sk:"w2",st:[
   ["les","u3a"],["sim","l1","Guided: Nina's return, step by step with arrows","#lesson=l1",12],["sim","w2-single","Your turn: Nina's return on your own","#case=w2-single",10],["sim","w2-two-jobs","Two jobs and a 401(k)","#case=w2-two-jobs",10]]},
 {id:"s4",ic:"🗂️",t:"Clients and their papers",why:"What clients bring, what to ask, and how to answer calls, emails and texts.",sk:"clients",st:[["les","u2a"],["les","u2b"],["les","u2g"],["les","u2h"],["les","u2c"],["les","u2d"]]},
 {id:"s5",ic:"👨‍👦",t:"Families and credits",why:"Children, head of household and the big refundable credits, with the due diligence questions.",sk:"credits",st:[
   ["les","u3b"],["sim","hoh-eitc","Single mom, two kids, earned income credit","#case=hoh-eitc",12],["sim","mfj-kids","Married couple, two kids","#case=mfj-kids",12],["sim","care-charity-2026","New 2026 rules: daycare and charity","#case=care-charity-2026",12]]},
 {id:"s6",ic:"🩺",t:"Health insurance (Form 1095-A)",why:"Marketplace insurance and Form 8962. For 2026 the help is smaller and must be paid back in full when it was too much.",sk:"health",st:[
   ["les","u3c"],["sim","aca-8962","Marketplace insurance return","#case=aca-8962",12]]},
 {id:"s7",ic:"🪪",t:"Becoming a paid preparer",why:"PTIN, e-file, the yearly classes, your duties and how our office works.",sk:"pro",st:[["les","u1a"],["les","u1b"],["les","u1c"],["les","u1d"],["les","u1e"],["les","u1f"],["les","u2e"],["les","u2f"]]},
 {id:"s8",ic:"🏠",t:"More real-life returns",why:"Unemployment, homeowners, tips and overtime, retirees, students.",sk:"more",st:[
   ["les","u4a"],["sim","early-ira","Job loss: unemployment and a 401(k) cash-out","#case=early-ira",12],["les","u4b"],["sim","landlord","Teacher with a rental condo","#case=landlord",15],
   ["sim","tips-overtime","Server with tips and overtime","#case=tips-overtime",10],["sim","retiree-ssa","Retired couple: pension and Social Security","#case=retiree-ssa",12],
   ["sim","senior-single","Widow, part-time job","#case=senior-single",10],["sim","student-aotc","College student and the education credit","#case=student-aotc",10]]},
 {id:"s9",ic:"🚗",t:"Self-employed clients",why:"Gig workers and small sellers: Schedule C, mileage and self-employment tax.",sk:"self",st:[
   ["les","u4c"],["sim","gig-sch-c","Rideshare driver with 1099s","#case=gig-sch-c",15],["sim","sp-hsa-1099k","Side seller with a 1099-K and an HSA","#case=sp-hsa-1099k",15],["sim","investor","W-2 plus a brokerage account","#case=investor",12]]},
 {id:"s10",ic:"💵",t:"The money side and the software",why:"How the office gets paid, refund bank products, e-file and what every tax program has in common.",sk:"pro",st:[
   ["les","u5a"],["les","u5b"],["les","u6a"],["les","u6b"],["les","u3d"],["sim","efile","E-file a return and read the acknowledgement","#side=efile",5]]},
 {id:"s11",ic:"🏁",t:"Season ready: practice exam",why:"Three returns with no hints, timed, like a real day at the desk. Pass it and you are ready for real clients with a reviewer.",sk:"exam",st:[
   ["exam","exam","Practice exam: 3 returns, no hints","#exam=1",45]]},
 {id:"s12",ic:"📈",t:"Your own tax business",why:"For later: how a tax office runs, finds clients and adds bookkeeping.",sk:"biz",st:[["les","u7a"],["les","u7b"],["les","u7c"],["les","u7d"],["les","u7e"]]}
];
const TJ_SK={basics:"U.S. tax basics",w2:"W-2 returns",clients:"Clients and documents",credits:"Families and credits",health:"Health insurance",pro:"Rules of the job",more:"Everyday returns",self:"Self-employed",exam:"Season-ready exam",biz:"Business"};
const TJ_EXAM=["hoh-eitc","gig-sch-c","retiree-ssa"];
const e=s=>typeof esc==="function"?esc(s):String(s);
function tjS(){const t=TPS();t.j=t.j||{};const j=t.j;j.d=j.d||{};j.ls=j.ls||{};j.sim=j.sim||{};j.wins=j.wins||{};return j}
function tjDay(ms){const d=new Date(ms||Date.now());return d.getFullYear()+"-"+String(d.getMonth()+1).padStart(2,"0")+"-"+String(d.getDate()).padStart(2,"0")}
function tjSim(){let o=null;try{o=JSON.parse(localStorage.getItem(TJ_SIMKEY)||"null")}catch(_){}const j=tjS(),R=(o&&o.returns)||{},L=(o&&o.learn&&o.learn.done)||{};let ch=0;
  Object.values(R).forEach(r=>{if(!r||!r.caseId||r.score==null)return;const c=j.sim[r.caseId]||{b:0,n:0};const sc=Math.round(+r.score||0);if(sc>c.b||c.t!==r.t){if(sc>c.b){c.b=sc;ch=1}c.t=r.t;c.n=(c.n||0)+(c.t2!==r.t?1:0);c.t2=r.t}if(r.secs&&r.secs>(c.secs||0)){c.secs=r.secs;ch=1}if(r.examTime&&(!c.ex||r.examTime<c.ex)&&sc>=90){c.ex=r.examTime;ch=1}if(r.ack==="Accepted"&&!c.acc){c.acc=Date.now();ch=1}j.sim[r.caseId]=c});
  Object.keys(L).forEach(k=>{if(!j.sim[k]){j.sim[k]={b:100,t:L[k],lesson:1};ch=1}});
  if(Object.values(R).some(r=>r&&r.ack==="Accepted")&&!j.sim.efile){j.sim.efile={b:100,t:Date.now()};ch=1}
  if(o&&o.examPass&&!j.sim.exam){j.sim.exam={b:o.examPass.score||100,t:o.examPass.t,ex:o.examPass.ms};ch=1}
  if(ch)try{persist()}catch(_){}return j.sim}
function tjSkipped(id){try{return !!(JSON.parse(localStorage.getItem("tjSkip")||"{}")[id])}catch(_){return false}}
function tjDone(s){const t=TPS(),j=tjS();if(s[0]==="les")return !!t.done[s[1]];if(s[0]==="intro")return !!j.wins[s[1]];const r=j.sim[s[1]];return !!(r&&r.b>=90)||((s[0]==="sim"||s[0]==="exam")&&tjSkipped(s[1]))}
function tjAll(){const out=[];TJ.forEach((g,gi)=>g.st.forEach((s,si)=>out.push({g,gi,s,si,key:g.id+"."+si})));return out}
function tjTitle(s){if(s[0]==="les"){const l=tpLesson(s[1]);return l?l.t:s[1]}return s[2]}
function tjMins(s){if(s[0]==="les"){const l=tpLesson(s[1]);return l?l.mins:5}return s[3]&&typeof s[3]==="number"?s[3]:s[4]||10}
function tjIcon(s){return s[0]==="les"?((tpLesson(s[1])||{}).ic||"📘"):s[0]==="sim"?"🧾":s[0]==="exam"?"🏁":"✨"}
function tjNext(){return tjAll().find(x=>!tjDone(x.s))}
function tjStreak(){const j=tjS();let n=0;const d=new Date();for(let i=0;i<400;i++){const k=tjDay(d.getTime());if((j.d[k]||0)>=60)n++;else if(i>0)break;d.setDate(d.getDate()-1)}return n}
function tjXP(){const t=TPS(),j=tjS();let x=0;TP_ALL.forEach(l=>{if(t.done[l.id])x+=10});Object.keys(t.rev||{}).forEach(k=>{x+=(t.rev[k].b||0)*2});Object.values(j.sim).forEach(r=>{x+=r.b>=90?25:r.b>=60?10:0});Object.keys(j.wins).forEach(()=>x+=5);return x}
function tjLevel(x){const L=[[0,"Newcomer"],[60,"Learner"],[200,"Junior preparer"],[450,"Preparer"],[800,"Confident preparer"],[1200,"Season ready"],[1700,"Expert"]];let cur=L[0],nx=null;for(let i=0;i<L.length;i++){if(x>=L[i][0]){cur=L[i];nx=L[i+1]||null}}return{name:cur[1],from:cur[0],to:nx?nx[0]:cur[0],next:nx?nx[1]:""}}
function tjSkills(){const A=tjAll(),out={};A.forEach(x=>{const k=x.g.sk;if(k==="biz")return;const o=out[k]||(out[k]={n:0,v:0});const w=x.s[0]==="les"?1:2;o.n+=w;if(x.s[0]==="les")o.v+=tjDone(x.s)?1:0;else{const r=tjS().sim[x.s[1]];o.v+=r?Math.min(1,r.b/100)*w:0}});Object.keys(out).forEach(k=>out[k].p=Math.round(out[k].v/out[k].n*100));return out}
function tjReady(){const S=tjSkills(),W={basics:1,w2:2,clients:1,credits:2,health:1,pro:1,more:2,self:2,exam:3};let n=0,v=0;Object.keys(W).forEach(k=>{if(S[k]){n+=W[k];v+=S[k].p*W[k]}});return n?Math.round(v/n):0}
function tjTimes(){const j=tjS(),n=new Date();let wk=0;for(let i=0;i<7;i++){const d=new Date(n);d.setDate(n.getDate()-i);wk+=j.d[tjDay(d.getTime())]||0}const tot=Object.values(j.d).reduce((a,b)=>a+b,0);return{today:j.d[tjDay()]||0,week:wk,total:tot,days:Object.keys(j.d).filter(k=>j.d[k]>=60).length}}
function tjFmt(s){s=Math.round(s||0);if(s<60)return s?"1 min":"0 min";const m=Math.round(s/60);return m<60?m+" min":Math.floor(m/60)+" h "+(m%60)+" min"}
function tjName(){try{const c=JSON.parse(localStorage.getItem("slCloud")||"null");const n=(c&&(c.name||c.given||""))||"";if(n)return String(n).split(" ")[0];const em=c&&c.email||"";if(/^cristy/i.test(em))return "Cristy";if(/^linas/i.test(em))return "Linas";return ""}catch(_){return ""}}
const TJ_BADGES=[["first","🌱","First step","Finished your first lesson",()=>Object.keys(TPS().done).length>=1],["ret1","🧾","First return","Prepared your first practice return",()=>Object.values(tjS().sim).some(r=>!r.lesson&&r.b>=90)],
 ["streak3","🔥","3-day streak","Studied three days in a row",()=>tjStreak()>=3],["basics","🇺🇸","U.S. tax basics","Finished U.S. taxes from zero",()=>tjSkills().basics&&tjSkills().basics.p>=100],
 ["credits","👨‍👦","Credits pro","Families and credits done",()=>tjSkills().credits&&tjSkills().credits.p>=90],["five","🖐️","Five returns","Five practice returns at 90% or better",()=>Object.values(tjS().sim).filter(r=>!r.lesson&&r.b>=90).length>=5],
 ["efile","📤","First e-file","A practice return accepted",()=>!!tjS().sim.efile],["ready","🏁","Season ready","Passed the practice exam",()=>{const r=tjS().sim.exam;return !!(r&&r.b>=90)}]];
function tjCss(){if(document.getElementById("tjcss"))return;const st=document.createElement("style");st.id="tjcss";st.textContent=`
.tj{max-width:760px;margin:0 auto;padding:6px 2px 40px;font-size:16px}
.tj .hi{display:flex;align-items:center;gap:12px;margin:6px 0 12px}.tj .hi b{font-size:24px;line-height:1.15}.tj .hi span{display:block;font-size:14px;opacity:.75}
.tj .today{border-radius:22px;padding:18px;background:linear-gradient(145deg,#0A1B33,#0E7C66);color:#fff;box-shadow:0 10px 30px rgba(10,27,51,.25)}
.tj .today small{display:block;letter-spacing:.06em;text-transform:uppercase;font-size:12px;opacity:.8}.tj .today h2{color:#fff;margin:6px 0 4px;font-size:22px;line-height:1.25}
.tj .today p{margin:0 0 14px;opacity:.9;font-size:15px}.tj .go{display:block;width:100%;border:0;border-radius:16px;padding:16px;font-size:18px;font-weight:800;background:#F4B740;color:#0A1B33;cursor:pointer;text-align:center;text-decoration:none}
.tj .go:active{transform:scale(.98)}.tj .ghost{background:rgba(255,255,255,.14);color:#fff;margin-top:8px;font-size:15px;padding:12px}
.tj .stats{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin:12px 0}.tj .stat{background:var(--surface,#fff);border:1.5px solid var(--line,#e2e8f0);border-radius:16px;padding:10px;text-align:center}
.tj .stat b{display:block;font-size:22px}.tj .stat span{font-size:12px;opacity:.75}
.tj .card{background:var(--surface,#fff);border:1.5px solid var(--line,#e2e8f0);border-radius:18px;padding:14px;margin:12px 0}
.tj .card h3{margin:0 0 8px;font-size:17px}.tj .bar{height:10px;border-radius:9px;background:#e2e8f0;overflow:hidden}.tj .bar i{display:block;height:100%;border-radius:9px;background:linear-gradient(90deg,#0E7C66,#22c55e)}
.tj .ready{display:flex;gap:14px;align-items:center}.tj .ring{width:92px;height:92px;flex:none;border-radius:50%;display:grid;place-items:center;font-weight:900;font-size:22px}
.tj .ring span{background:var(--surface,#fff);width:72px;height:72px;border-radius:50%;display:grid;place-items:center}
.tj .sk{display:grid;grid-template-columns:1fr 46px;gap:4px 10px;align-items:center;font-size:14px;margin-top:6px}.tj .sk em{font-style:normal;text-align:right;opacity:.75}
.tj .stage{border:1.5px solid var(--line,#e2e8f0);border-radius:18px;margin:10px 0;overflow:hidden;background:var(--surface,#fff)}
.tj .stage>button{all:unset;box-sizing:border-box;display:flex;gap:12px;align-items:center;width:100%;padding:14px;cursor:pointer}
.tj .stage .ic{font-size:26px}.tj .stage b{display:block}.tj .stage small{opacity:.7}.tj .stage .pc{margin-left:auto;font-weight:800;font-size:13px;white-space:nowrap;padding:5px 9px;border-radius:999px;background:rgba(14,124,102,.12);border:0;flex:none}.tj .stage>button>span:nth-child(2){flex:1;min-width:0}
.tj .steps{padding:0 10px 10px}.tj .step{all:unset;box-sizing:border-box;display:flex;gap:10px;align-items:center;width:100%;padding:11px 10px;border-radius:12px;cursor:pointer;font-size:15px}
.tj .step:hover{background:rgba(14,124,102,.08)}.tj .step .dot{width:28px;height:28px;border-radius:50%;display:grid;place-items:center;flex:none;background:#e2e8f0;font-size:14px}
.tj .step.done .dot{background:#16a34a;color:#fff}.tj .step.now{background:rgba(244,183,64,.18);font-weight:700}.tj .step .m{margin-left:auto;font-size:12px;opacity:.65;white-space:nowrap}
.tj .badges{display:flex;gap:8px;overflow-x:auto;padding-bottom:4px}.tj .bdg{flex:none;width:92px;text-align:center;font-size:12px;border-radius:14px;padding:8px 4px;border:1.5px solid var(--line,#e2e8f0)}
.tj .bdg b{display:block;font-size:26px}.tj .bdg.off{opacity:.35;filter:grayscale(1)}
.tj .win{border-radius:20px;padding:16px;margin:0 0 12px;background:linear-gradient(145deg,#065f46,#10b981);color:#fff;text-align:center;animation:tjpop .5s ease}
.tj .win b{font-size:22px;display:block}@keyframes tjpop{0%{transform:scale(.8);opacity:0}100%{transform:scale(1);opacity:1}}
.tj .coach textarea{width:100%;box-sizing:border-box;border-radius:12px;border:1.5px solid var(--line,#cbd5e1);padding:10px;font-size:16px;min-height:70px;font-family:inherit}
.tj .coach .out{white-space:pre-wrap;font-size:15px;line-height:1.5;margin-top:10px;background:rgba(14,124,102,.07);border-radius:12px;padding:10px}
.tj .chips{display:flex;flex-wrap:wrap;gap:6px;margin:8px 0}.tj .chips button{border:1.5px solid var(--line,#cbd5e1);background:transparent;border-radius:999px;padding:7px 11px;font-size:13px;cursor:pointer;color:inherit}
.tj .intro{border-radius:22px;padding:20px;background:linear-gradient(160deg,#0A1B33,#0E7C66);color:#fff;min-height:320px;display:flex;flex-direction:column;gap:10px}
.tj .intro h2{color:#fff;margin:0;font-size:24px}.tj .intro .art{font-size:54px}.tj .intro p{font-size:17px;line-height:1.5;margin:0}
.tjback{all:unset;cursor:pointer;display:inline-block;font-weight:700;padding:10px 12px;border-radius:12px;background:rgba(14,124,102,.12);margin:4px 0 8px}
@media (prefers-color-scheme:dark){.tj .ring span{background:#0f172a}}`;document.head.appendChild(st)}
const TJ_INTRO=[["👋","Welcome to your tax school","This course takes you from zero to preparing real tax returns. You do not need to know anything about U.S. taxes or accounting. We start with the very basics."],
 ["🧩","Small bites","Each step is 3 to 15 minutes. Do one or two a day, on your phone or your Mac. Everything saves to your account, so you can stop anytime and continue on the other device."],
 ["🧾","Learn, then do","After each short lesson you prepare the same kind of return in our practice tax software. It looks and works like the real Solving Life Tax software you will use for clients. Nothing is ever filed."],
 ["🤖","Your AI coach","Stuck? Ask the coach anytime, in plain words. In the tax software the coach also explains every box as you go."],
 ["📈","Your progress","You earn points, keep a daily streak and see your readiness grow. When you pass the practice exam you are ready for real returns with a reviewer."]];
let tjv={open:null,coach:"",busy:0,intro:0};
function tjHome(){tjSim();const j=tjS(),nx=tjNext(),x=tjXP(),lv=tjLevel(x),T=tjTimes(),R=tjReady(),Sk=tjSkills(),nm=tjName(),A=tjAll(),done=A.filter(a=>tjDone(a.s)).length;
  const win=tpv.win;tpv.win=null;const hr=new Date().getHours(),hello=hr<12?"Good morning":hr<18?"Good afternoon":"Good evening";
  const ringC=R>=80?"#16a34a":R>=40?"#F4B740":"#0E7C66";
  const openG=tjv.open!=null?tjv.open:nx?nx.gi:TJ.length-1;
  return `<div class="tj">${win?`<div class="win"><b>🎉 ${e(win.t)}</b>+${win.xp} points. ${e(win.msg||"Nice work. Keep the streak going.")}</div>`:""}
  <div class="hi"><div style="font-size:40px">🎓</div><div><b>${hello}${nm?", "+e(nm):""}!</b><span>${done?`${done} of ${A.length} steps done. You are a ${e(lv.name)}.`:"Your tax school starts here. Ten easy minutes today."}</span></div></div>
  ${nx?`<div class="today"><small>${done?"Your next step":"Start here"} · about ${tjMins(nx.s)} min</small><h2>${tjIcon(nx.s)} ${e(tjTitle(nx.s))}</h2><p>${e(nx.g.t)}${nx.s[0]==="sim"||nx.s[0]==="exam"?" · in the practice tax software":""}</p>
    <button class="go" data-tp="tj:go:${nx.gi}.${nx.si}">${done?"Continue ›":"Let's start ›"}</button>
    ${nx.s[0]==="sim"||nx.s[0]==="exam"?`<button class="go ghost" data-tp="tj:skip:${nx.gi}.${nx.si}">Skip for now, next step ›</button>`:""}
    <div style="font-size:13px;opacity:.8;margin-top:8px">Stuck on anything? Ask the AI coach below, or call or text <a href="tel:+17206401644">(720) 640-1644</a>. You can always skip a practice return and come back.</div>${tpDue().length?`<button class="go ghost" data-tp="review">🔁 ${tpDue().length} quick review question${tpDue().length===1?"":"s"} (2 min)</button>`:""}</div>`:`<div class="today"><h2>🏆 You finished the whole path</h2><p>Keep your skills sharp with reviews and new practice returns.</p><a class="go" href="/sim/#from=tp">Open the tax software ›</a></div>`}
  <div class="stats"><div class="stat"><b>🔥 ${tjStreak()}</b><span>day streak</span></div><div class="stat"><b>⭐ ${x}</b><span>points</span></div><div class="stat"><b>${tjFmt(T.today)}</b><span>today · ${tjFmt(T.week)} this week</span></div></div>
  <div class="card"><div class="ready"><div class="ring" style="background:conic-gradient(${ringC} ${R*3.6}deg,#e2e8f0 0)"><span>${R}%</span></div><div style="flex:1"><h3>Ready for real returns</h3><div style="font-size:14px;opacity:.8">${R<20?"Just getting started. Every step counts.":R<50?"Good progress. The practice returns grow this fastest.":R<80?"You can already do the common returns. Keep going.":"Almost season ready. Take the practice exam."}</div>
    <div style="font-size:13px;margin-top:6px">Level: <b>${e(lv.name)}</b>${lv.next?` · ${lv.to-x} points to ${e(lv.next)}`:""}</div></div></div>
    <div class="sk">${Object.keys(TJ_SK).filter(k=>Sk[k]).map(k=>`<span>${e(TJ_SK[k])}<div class="bar"><i style="width:${Sk[k].p}%"></i></div></span><em>${Sk[k].p}%</em>`).join("")}</div></div>
  <div class="card coach"><h3>🤖 Ask your AI coach</h3><div style="font-size:14px;opacity:.8">Any question about the lessons, U.S. taxes or the software. Plain words, any time.</div>
    <div class="chips">${["What does a tax preparer do?","What is a W-2?","Standard deduction vs itemized?","What is a refundable credit?","What should I do next?"].map(q=>`<button data-tp="tj:q:${e(q)}">${e(q)}</button>`).join("")}</div>
    <textarea id="tjq" placeholder="Type your question…"></textarea><button class="go" data-tp="tj:ask" style="margin-top:8px;font-size:16px;padding:12px" ${tjv.busy?"disabled":""}>${tjv.busy?"Thinking…":"Ask the coach"}</button>${tjv.coach?`<div class="out">${e(tjv.coach)}</div>`:""}</div>
  <h2 style="margin:18px 4px 6px">Your path</h2>
  ${TJ.map((g,gi)=>{const n=g.st.length,d=g.st.filter(s=>tjDone(s)).length,op=gi===openG;return `<div class="stage"><button data-tp="tj:open:${gi}"><span class="ic">${d===n?"✅":g.ic}</span><span><b>${gi+1}. ${e(g.t)}</b><small>${e(g.why)}</small></span><span class="pc">${d}/${n}</span></button>
    ${op?`<div class="steps">${g.st.map((s,si)=>{const dn=tjDone(s),now=nx&&nx.gi===gi&&nx.si===si;const r=s[0]!=="les"&&s[0]!=="intro"?j.sim[s[1]]:null;return `<button class="step ${dn?"done":""} ${now?"now":""}" data-tp="tj:go:${gi}.${si}"><span class="dot">${dn?"✓":s[0]==="les"?"📘":s[0]==="intro"?"✨":"🧾"}</span><span>${e(tjTitle(s))}${r&&!r.lesson?` <small style="opacity:.7">· best ${r.b}%</small>`:""}</span><span class="m">${tjMins(s)} min</span></button>`}).join("")}</div>`:""}</div>`}).join("")}
  <div class="card"><h3>Your badges</h3><div class="badges">${TJ_BADGES.map(b=>`<div class="bdg ${b[4]()?"":"off"}" title="${e(b[3])}"><b>${b[1]}</b>${e(b[2])}</div>`).join("")}</div></div>
  <div class="card" style="font-size:14px"><h3>Tips</h3>• One or two steps a day beats a long session once a week.<br>• Use your phone for lessons and your Mac for the tax software: the bigger screen is easier for returns.<br>• Install it: on iPhone, Safari › Share › Add to Home Screen. On the Mac, Safari › File › Add to Dock.<br>• Everything saves to <b>${e((JSON.parse(localStorage.getItem("slCloud")||"null")||{}).email||"your account")}</b> automatically.</div>
  <p class="tpsrc" style="font-size:12px;opacity:.7">Tax year 2026 rules (returns filed in 2027). Independent training by Solving Life LLC. Practice clients are made up.</p></div>`}
function tjIntro(){const k=tjv.intro||0,s=TJ_INTRO[k],last=k===TJ_INTRO.length-1;return `<div class="tj"><button class="tjback" data-tp="tj:home">‹ My path</button><div class="intro"><div class="art">${s[0]}</div><h2>${e(s[1])}</h2><p>${e(s[2])}</p><div style="margin-top:auto;display:flex;gap:6px;justify-content:center">${TJ_INTRO.map((_,i)=>`<i style="width:8px;height:8px;border-radius:50%;background:${i===k?"#F4B740":"rgba(255,255,255,.35)"}"></i>`).join("")}</div></div>
  <div style="display:flex;gap:8px;margin-top:12px">${k?`<button class="go" style="background:#e2e8f0;flex:1" data-tp="tj:ib">‹ Back</button>`:""}<button class="go" style="flex:2" data-tp="${last?"tj:idone":"tj:in"}">${last?"I'm ready ›":"Next ›"}</button></div></div>`}
async function tjAsk(q){q=String(q||"").trim();if(!q||tjv.busy)return;const tok=typeof tutorToken==="function"?tutorToken():"";if(!tok){tjv.coach="Sign in first (top of the app) so the coach knows it is you.";renderTp();if(typeof window.slCloudOpen==="function")window.slCloudOpen();return}
  tjv.busy=1;tjv.coach="";renderTp();const nx=tjNext();const ctx="A beginner in the Solving Life Tax Preparer course (tax year 2026, returns filed in 2027). The learner may be new to the U.S. tax system and to accounting. Explain simply, with a small example, short sentences, and say what to do next in the course. Current step: "+(nx?tjTitle(nx.s)+" ("+nx.g.t+")":"finished")+".";
  const body={exam:"taxsim",part:0,question:ctx,choices:[],ask:q.slice(0,800)};
  try{const go=async ex=>{body.exam=ex;const r=await fetch("https://sync.solvinglifewith.com/api/tutor",{method:"POST",headers:{"content-type":"application/json",authorization:"Bearer "+tok},body:JSON.stringify(body)});return{st:r.status,j:await r.json().catch(()=>({}))}};
    let x=await go("taxsim");if(x.st===401){tjv.coach="Your sign-in needs a refresh. Sign in again (the window just opened), then ask again.";try{window.slCloudOpen&&window.slCloudOpen()}catch(_){}}else tjv.coach=x.st===200&&x.j.ok?x.j.text:((x.j.msg||x.j.error||"The coach is not available right now. Try again in a minute.")+" (code "+x.st+(x.j.code?" "+x.j.code:"")+")")}catch(e){tjv.coach="The coach could not be reached ("+String(e&&e.message||e).slice(0,60)+"). Check the connection and try again."}
  tjv.busy=0;const tj=tjS();tj.asks=(tj.asks||0)+1;try{persist()}catch(_){}renderTp()}
function tjGo(gi,si){const g=TJ[gi],s=g&&g.st[si];if(!s)return;const j=tjS();j.at=Date.now();try{persist()}catch(_){}
  if(s[0]==="les"){window.TPJ=1;tpv={s:"les",id:s[1],i:0,u:"",tj:1};return renderTp()}
  if(s[0]==="intro"){tjv.intro=0;tpv={s:"me",intro:1};return renderTp()}
  const h=s[0]==="exam"?"#exam="+TJ_EXAM.join(","):s[3];location.href="/sim/"+h+(h.indexOf("#")===0?"&":"#")+"from=tp"}
/* wire into the Tax Preparer Path */
const OHA=tpHasAccess;tpHasAccess=function(){try{const c=JSON.parse(localStorage.getItem("slCloud")||"null");if(c&&c.acc&&c.acc.access==="full")return true}catch(_){}try{if(typeof cs!=="undefined"&&cs&&cs.acc&&cs.acc.access==="full")return true}catch(_){}return OHA()};
const ORT=renderTp;renderTp=function(){if(tpv.s==="me"){tjCss();tpCss();const keep=tpv;tpv={s:"home"};try{ORT()}catch(_){}tpv=keep;const V=document.getElementById("view");if(!V)return;V.innerHTML=tpv.intro?tjIntro():tjHome();try{const tb=document.getElementById("tabs");if(tb)tb.innerHTML=`<button class="bkback" data-tp="tj:all">‹ All lessons</button>`}catch(_){}return}
  ORT();if(window.TPJ){try{const V=document.querySelector("#view .tp");if(V&&!V.querySelector(".tjback")){const b=document.createElement("button");b.className="tjback";b.setAttribute("data-tp","tj:home");b.textContent="‹ My path";V.insertBefore(b,V.firstChild)}}catch(_){}}};
const OCL=tpClick;tpClick=function(a){
  if(a.slice(0,3)==="tj:"){const p=a.slice(3);tjCss();
    if(p==="home"){tpStop();window.TPJ=1;tpv={s:"me"}}
    else if(p==="all"){window.TPJ=0;tpv={s:"home"}}
    else if(p.slice(0,3)==="go:"){const[gi,si]=p.slice(3).split(".").map(Number);return tjGo(gi,si)}
    else if(p.slice(0,5)==="skip:"){const[gi,si]=p.slice(5).split(".").map(Number),st=TJ[gi]&&TJ[gi].st[si];if(st){let m={};try{m=JSON.parse(localStorage.getItem("tjSkip")||"{}")}catch(_){}m[st[1]]=Date.now();try{localStorage.setItem("tjSkip",JSON.stringify(m))}catch(_){}}}
    else if(p.slice(0,5)==="open:"){const g=+p.slice(5);tjv.open=tjv.open===g?-1:g}
    else if(p==="in"){tjv.intro=(tjv.intro||0)+1}else if(p==="ib"){tjv.intro=Math.max(0,(tjv.intro||0)-1)}
    else if(p==="idone"){const j=tjS();j.wins.hello=Date.now();try{persist()}catch(_){}tpv={s:"me",win:{t:"First step done!",xp:5,msg:"That was easy. Now your first short lesson."}}}
    else if(p.slice(0,2)==="q:"){return tjAsk(p.slice(2))}
    else if(p==="ask"){const el=document.getElementById("tjq");return tjAsk(el&&el.value)}
    renderTp();window.scrollTo(0,0);return}
  const wasLes=tpv.s==="les"&&tpv.tj,l=tpLesson(tpv.id);
  if(window.TPJ&&(a==="unit"||a==="home")){tpStop();tpv={s:"me"};renderTp();window.scrollTo(0,0);return}
  OCL(a);
  if(wasLes&&a==="qnext"&&l&&TPS().done[l.id]&&(tpv.qi||0)>=l.q.length){tpv={s:"me",win:{t:"Lesson done: "+l.t,xp:10,msg:"The check-in questions come back in a few days so they stick."}};renderTp();window.scrollTo(0,0)}};
/* time: count active minutes in the course (visible tab) */
setInterval(()=>{try{if(document.hidden||typeof view==="undefined"||view!=="tp")return;const j=tjS(),k=tjDay();j.d[k]=(j.d[k]||0)+15;const id=tpv.s==="les"?tpv.id:tpv.s==="me"?"path":tpv.s;j.ls[id]=(j.ls[id]||0)+15;if(Math.random()<.25)persist()}catch(_){}},15000);
/* open by link: ?tp=me (also the default for the course once started) */
try{const q=new URLSearchParams(location.search).get("tp");if(q==="me"||q==="path"){window.TPJ_FORCE=Date.now();const off=()=>{window.TPJ_FORCE=0};["pointerdown","keydown"].forEach(t=>addEventListener(t,off,{once:true,capture:true}));let n=0;const hook=()=>{if(typeof render!=="function")return n++<200?setTimeout(hook,25):0;const R=render;render=function(){if(window.TPJ_FORCE&&Date.now()-window.TPJ_FORCE<8000&&view!=="tp"){view="tp";tpv={s:"me"};window.TPJ=1}return R.apply(this,arguments)};try{if(document.getElementById("view")){view="tp";tpv={s:"me"};window.TPJ=1;render()}}catch(_){}};hook()}}catch(_){}
/* coming back from the simulator: refresh progress and celebrate */
window.addEventListener("pageshow",()=>{try{if(typeof view!=="undefined"&&view==="tp"&&tpv.s==="me")renderTp()}catch(_){}});
/* summary for HQ (study_report.js) */
window.tjReport=function(){tjSim();const j=tjS(),A=tjAll(),nx=tjNext(),T=tjTimes(),sims={};Object.keys(j.sim).forEach(k=>{const r=j.sim[k];sims[k]={b:r.b,secs:Math.round(r.secs||0),ex:r.ex||0,t:r.t||0}});
  const ls={};Object.keys(j.ls).forEach(k=>ls[k]=Math.round(j.ls[k]));
  return{ready:tjReady(),xp:tjXP(),streak:tjStreak(),steps:A.filter(a=>tjDone(a.s)).length,total:A.length,next:nx?tjTitle(nx.s):"done",stage:nx?nx.g.t:"done",today:T.today,week:T.week,tot:T.total,days:T.days,asks:j.asks||0,skills:Object.fromEntries(Object.entries(tjSkills()).map(([k,v])=>[k,v.p])),sims,ls,at:j.at||0}};
/* for tp_plus.js (Dec 11 2026): achievements, leaderboard, next-step button */
window.TJX={S:tjS,next:tjNext,xp:tjXP,streak:tjStreak,name:tjName,icon:tjIcon,title:tjTitle,wrapHome:function(f){const o=tjHome;tjHome=function(){return f(o)}}};
}catch(_){}})();

/* Dec 11 2026: iPhone fit. Inside a lesson opened from My path there is already a "‹ My path" button, so the top
   tab bar is emptied (it was a second back bar). The bar itself loses its card edge and shadow on small screens. */
try{const R2=renderTp;renderTp=function(){const r=R2.apply(this,arguments);try{const tb=document.getElementById("tabs");if(tb&&typeof tpv!=="undefined"&&tpv&&((tpv.tj&&tpv.s!=="me")||(tpv.s==="me"&&tpv.intro)))tb.innerHTML=""}catch(_){}return r}}catch(_){}
try{const st=document.createElement("style");st.textContent="#tabs.tabs{box-shadow:none!important;border:0!important;outline:0!important}#tabs.tabs.bk.navin{margin:8px 0 0!important;padding:6px 0!important;border-radius:0!important}.tj,.tp{max-width:100%;overflow-x:hidden}";document.head.appendChild(st)}catch(_){}
