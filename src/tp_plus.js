/* ---------- TAX PREPARER PATH PLUS (Dec 11 2026). Owner: "narrator is so robotic, push natural voice, ability to pick voices
   (male, female), add link to simulator (easy to go back to course), full beautification but nobody loses progress, I should see
   my progress, Cristy can see other people's progress like a leaderboard, AI coach helpful in the course, refresh button or
   automatic updates, easy to follow path, clearly say (flash red) do this next, show progress and achievements, install on
   iPhone, Android and PC; QuickBooks course comes after the tax path and simulator."
   This file only ADDS to tp_path.js / tp_journey.js. Progress stays where it was (S.set.tp, saved to the account), nothing is
   renamed or reset. Recorded narration: audio/tp/<f|m>/<hash of the card text>.mp3 (made by tools/tp_voice; a card with no
   recording yet falls back to the phone's own voice). ---------- */
(function(){
if(typeof tpLes!=="function"||!window.TJX)return;
const tjS=TJX.S,tjNext=TJX.next,tjXP=TJX.xp,tjStreak=TJX.streak,tjName=TJX.name,tjIcon=TJX.icon,tjTitle=TJX.title;
const SYNC="https://sync.solvinglifewith.com";
const X={coach:0,busy:0,out:"",upd:"",board:null,boardAt:0,boardErr:""};
const H=s=>{let x=0x811c9dc5;for(let i=0;i<s.length;i++){x^=s.charCodeAt(i);x=Math.imul(x,16777619)>>>0}return x.toString(16).padStart(8,"0")};
const keepY=f=>{const y=window.scrollY;f();window.scrollTo(0,y)};
function tok(){try{return typeof tutorToken==="function"?tutorToken():""}catch(_){return ""}}

/* ----- 1. natural recorded voices, female or male; the phone voice stays as a choice and as the fallback ----- */
function voice(){const v=TPS().voice;return v==="m"||v==="dev"?v:"f"}
let au=null,auFin=null;const oSpeak=tpSpeak;
tpSpeak=function(text){const v=voice();if(v==="dev")return oSpeak(text);
  return new Promise(res=>{let done=false;
    const fin=()=>{if(done)return;done=true;auFin=null;res()};
    const fb=()=>{if(done)return;done=true;auFin=null;oSpeak(text).then(res,res)};
    try{if(!au){au=new Audio();au.preload="auto"}auFin=fin;au.onended=fin;au.onerror=fb;au.src="./audio/tp/"+v+"/"+H(String(text))+".mp3";
      try{au.playbackRate=1}catch(_){}const p=au.play();if(p&&p.catch)p.catch(fb)}catch(_){fb()}})};
const oStop=tpStop;tpStop=function(){try{if(auFin)auFin();if(au&&!au.paused)au.pause()}catch(_){}return oStop.apply(this,arguments)};

/* ----- 2. lesson screen: voice picker, simulator link, AI coach, clear next step ----- */
function tools(){const v=voice();return `<div class="tpx-tools"><label class="tpx-v"><span>🔊 Voice</span><select data-tpxv aria-label="Narrator voice"><option value="f"${v==="f"?" selected":""}>Natural · woman</option><option value="m"${v==="m"?" selected":""}>Natural · man</option><option value="dev"${v==="dev"?" selected":""}>This device's voice</option></select></label><a class="tpbtn alt tpx-a" href="/sim/#from=tp" target="_blank" rel="noopener" title="Opens in a new tab. This lesson stays open here.">🧾 Simulator</a><button class="tpbtn alt" data-tpx="coach">🤖 ${X.coach?"Hide coach":"Ask coach"}</button></div>`}
function coachBox(l){if(!X.coach)return "";const e=esc;return `<div class="tpx-coach" id="tpxcoach"><b>🤖 Your AI coach</b><span>Ask anything about this card. Plain words are fine.</span>
  <div class="tpx-chips"><button data-tpx="ask:simple">Explain it simpler</button><button data-tpx="ask:example">Give me an example</button><button data-tpx="ask:quiz">Quiz me</button><button data-tpx="ask:why">Why does this matter?</button></div>
  <textarea id="tpxq" placeholder="Type your question…" aria-label="Question for the coach"></textarea><button class="tpbtn" data-tpx="ask" ${X.busy?"disabled":""} style="width:100%">${X.busy?"Thinking…":"Ask ›"}</button>
  ${X.out?`<div class="tpx-out">${e(X.out)}</div>`:""}</div>`}
const oLes=tpLes;tpLes=function(){let h=oLes();h=h.replace(/(<div class="tpslide" id="tpslide">[\s\S]*?<h3>[\s\S]*?<\/h3><p>)([\s\S]*?)(<\/p>)/,(m,x,t,z)=>x+t.replace(/([.!?])\s+(?=[A-Z0-9“"$])/g,"$1\n")+z);const l=tpLesson(tpv.id);if(!l)return h;const n=l.s.length,i=Math.min(tpv.i||0,n);
  const k=h.indexOf('<h2 style="margin-top:12px">');if(k>=0){const bar=i<n?`<div class="tpx-prog" aria-hidden="true"><i style="width:${Math.round((i+1)/(n+l.q.length)*100)}%"></i></div><div class="tpx-count">Card ${i+1} of ${n} · then ${l.q.length} quick questions</div>`:`<div class="tpx-prog" aria-hidden="true"><i style="width:${Math.min(100,Math.round((n+(tpv.qi||0))/(n+l.q.length)*100))}%"></i></div>`;h=h.slice(0,k)+tools()+bar+h.slice(k)}
  if(i<n)h+=coachBox(l);
  else if((tpv.qi||0)>=l.q.length){let nx=null;try{nx=tjNext()}catch(_){}
    if(nx)h=h.replace('<div class="tprow" style="margin-top:16px"><button class="tpbtn" data-tp="unit" style="flex:1">Back to lessons</button></div>',`<div class="tpx-nextwrap"><span class="tpx-do">👉 Do this next</span><button class="tpbtn tpx-next" data-tp="tj:go:${nx.gi}.${nx.si}">${tjIcon(nx.s)} ${esc(tjTitle(nx.s))} ›</button></div><div class="tprow" style="margin-top:10px"><button class="tpbtn alt" data-tp="unit" style="flex:1">Back to lessons</button></div>`)}
  return h};
async function ask(kind){const l=tpLesson(tpv.id);if(!l||X.busy)return;const el=document.getElementById("tpxq");let q=String(el&&el.value||"").trim();
  const s=l.s[Math.min(tpv.i||0,l.s.length-1)],card=s[1]+". "+s[2];
  if(kind==="simple")q="Explain this card in simpler words, like to a friend who has never done taxes.";
  else if(kind==="example")q="Give me one short, realistic example with invented numbers for this card.";
  else if(kind==="quiz")q="Ask me one short practice question about this card. Give the answer and a one-line reason after a blank line.";
  else if(kind==="why")q="Why does this matter for a tax preparer in a real appointment?";
  if(!q)return;const t=tok();if(!t){X.out="Sign in first (top of the app) so the coach knows it is you.";keepY(renderTp);try{if(typeof window.slCloudOpen==="function")window.slCloudOpen()}catch(_){}return}
  X.busy=1;X.out="";keepY(renderTp);
  const ctx="A learner in the Solving Life Tax Preparer course (tax year 2026, returns filed in 2027). The learner may be new to the U.S. tax system. Answer in short, simple sentences, at most 120 words, with a small example when it helps. Lesson: "+l.t+". Card on screen: "+card.slice(0,900);
  try{const r=await fetch(SYNC+"/api/tutor",{method:"POST",headers:{"content-type":"application/json",authorization:"Bearer "+t},body:JSON.stringify({exam:"taxsim",part:0,question:ctx,choices:[],ask:q.slice(0,800)})});const j=await r.json().catch(()=>({}));
    if(r.status===401){X.out="Your sign-in needs a refresh. Sign in again (the window just opened), then ask again.";try{window.slCloudOpen&&window.slCloudOpen()}catch(_){}}else X.out=r.status===200&&j.ok?j.text:((j.msg||j.error||"The coach is not available right now. Try again in a minute.")+" (code "+r.status+(j.code?" "+j.code:"")+")")}catch(e){X.out="The coach could not be reached ("+String(e&&e.message||e).slice(0,60)+"). Check the connection and try again."}
  X.busy=0;try{const j=tjS();j.asks=(j.asks||0)+1;persist()}catch(_){}keepY(renderTp)}

/* ----- 3. achievements ----- */
function badges(){const t=TPS(),j=tjS(),dn=TP_ALL.filter(l=>t.done[l.id]).length,st=tjStreak(),xp=tjXP(),sims=Object.values(j.sim||{}),ok=sims.filter(r=>r.b>=60).length,top=sims.filter(r=>r.b>=90).length;
  const unit=k=>{const u=TP_UNITS[k];return !!u&&u[2].every(l=>t.done[l.id])};
  return [["🌱","First lesson","Finish one lesson",dn>=1],["📚","5 lessons","Finish 5 lessons",dn>=5],["🇺🇸","Tax basics","Finish U.S. taxes from zero",unit("u0")],["🪪","Preparer basics","Finish Becoming a paid tax preparer",unit("u1")],
    ["🧾","First return","Score 60% or more on a practice return",ok>=1],["🎯","Sharp eye","Score 90% or more on a practice return",top>=1],["🗂️","5 returns","Pass 5 practice returns",ok>=5],
    ["🔥","3-day streak","Study 3 days in a row",st>=3],["⚡","7-day streak","Study 7 days in a row",st>=7],["⭐","100 points","Earn 100 points",xp>=100],["🏅","500 points","Earn 500 points",xp>=500],
    ["🤖","Curious","Ask the AI coach a question",(j.asks||0)>=1],["🎓","Halfway","Finish half of the lessons",dn>=Math.ceil(TP_ALL.length/2)],["🏆","All lessons","Finish every lesson",dn>=TP_ALL.length]]}
function badgeCard(){const B=badges(),got=B.filter(b=>b[3]).length,nx=B.find(b=>!b[3]);return `<div class="card tpx-ach"><h3>🏅 Achievements <small>${got} of ${B.length}</small></h3>${nx?`<div class="tpx-nextb">Next badge: <b>${nx[0]} ${esc(nx[1])}</b> · ${esc(nx[2])}</div>`:""}<div class="tpx-bgrid">${B.map(b=>`<div class="tpx-b${b[3]?" on":""}" title="${esc(b[2])}"><i>${b[3]?b[0]:"🔒"}</i><span>${esc(b[1])}</span></div>`).join("")}</div></div>`}

/* ----- 4. leaderboard (signed-in learners; names are shown in full only to the Solving Life team) ----- */
function myRow(){const t=TPS();let name="";try{name=tjName()||""}catch(_){}return {pct:tpPct(),done:TP_ALL.filter(l=>t.done[l.id]).length,total:TP_ALL.length,xp:tjXP(),streak:tjStreak(),name:String(name).slice(0,30)}}
let lastPost="";
function boardSync(force){const t=tok();if(!t||!navigator.onLine)return;const me=myRow(),sig=JSON.stringify(me),post=sig!==lastPost;if(!force&&!post&&Date.now()-X.boardAt<5*60000)return;lastPost=sig;X.boardAt=Date.now();
  fetch(SYNC+"/api/board",{method:post?"POST":"GET",headers:{"content-type":"application/json",authorization:"Bearer "+t},body:post?sig:undefined}).then(r=>r.ok?r.json():null).then(j=>{if(j&&j.rows){X.board=j;try{if(view==="tp"&&tpv.s==="me"&&!tpv.intro&&!document.querySelector("#tjq:focus"))keepY(renderTp)}catch(_){}}}).catch(()=>{})}
function boardCard(){const e=esc;if(!tok())return `<div class="card tpx-lb"><h3>🏆 Leaderboard</h3><div class="tpx-note">Sign in (top of the app) to save your progress to your account and see your rank.</div></div>`;
  const b=X.board;if(!b||!b.rows)return `<div class="card tpx-lb"><h3>🏆 Leaderboard</h3><div class="tpx-note">Loading the ranking…</div></div>`;
  return `<div class="card tpx-lb"><h3>🏆 Leaderboard <small>${b.rows.length} learner${b.rows.length===1?"":"s"}</small></h3>${b.rows.slice(0,b.team?50:10).map((r,i)=>`<div class="tpx-lr${r.me?" me":""}"><i>${i<3?["🥇","🥈","🥉"][i]:i+1}</i><span><b>${e(r.name)}${r.me?" (you)":""}</b>${b.team&&r.email?`<small>${e(r.email)}</small>`:""}<small>${r.done} of ${r.total} lessons · ${r.streak||0} day streak${b.team&&r.t?" · last seen "+e(new Date(r.t).toLocaleDateString(undefined,{month:"short",day:"numeric"})):""}</small></span><em>${r.xp} pts</em></div>`).join("")}${b.team?`<div class="tpx-note">Team view: you see every learner's name and email. Learners see only first names.</div>`:""}</div>`}

/* ----- 5. install, refresh and automatic updates ----- */
function standalone(){try{return matchMedia("(display-mode: standalone)").matches||!!navigator.standalone}catch(_){return false}}
function installCard(){if(standalone())return "";const ua=navigator.userAgent,ios=/iPhone|iPad|iPod/.test(ua)||(/Macintosh/.test(ua)&&navigator.maxTouchPoints>1),and=/Android/.test(ua);
  return `<div class="card tpx-inst"><h3>📲 Install this course</h3>${window.__bip?`<button class="tpbtn" data-tpx="install" style="width:100%">Install the app ›</button>`:`<div class="tpx-note">${ios?"On iPhone or iPad: open this page in Safari, tap the Share button, then “Add to Home Screen”.":and?"On Android: tap the ⋮ menu in Chrome, then “Install app” or “Add to Home screen”.":"On a computer: in Chrome or Edge, click the install icon at the right end of the address bar, or open the ⋮ menu and choose “Install”."}</div>`}<div class="tpx-note">Your progress is saved to your account, so it is the same on every phone and computer where you sign in.</div></div>`}
function afterCard(){return `<div class="card tpx-road"><h3>🗺️ The whole road</h3><ol><li class="on"><b>Tax Preparer Path</b><span>Short lessons. You are here.</span></li><li class="on"><b>Tax software simulator</b><span>Practice returns, graded line by line. It is part of this path.</span></li><li><b>QuickBooks course and Books Trainer</b><span>Bookkeeping comes after you finish the tax path. <a href="/qb/" target="_blank" rel="noopener">Take a look ›</a></span></li></ol></div>`}
function check(auto){if(!navigator.onLine)return Promise.resolve(false);return fetch("./version.json?t="+Date.now(),{cache:"no-store"}).then(r=>r.ok?r.json():null).then(j=>{if(!j||!j.v||j.v===BUILD)return false;X.upd=j.v;
    let tried=null;try{tried=JSON.parse(sessionStorage.getItem("updTry")||"null")}catch(_){}
    const home=typeof view!=="undefined"&&view==="tp"&&tpv.s==="me"&&!tpv.intro&&!X.busy;
    if(auto&&home&&!(tried&&tried.v===j.v&&Date.now()-tried.t<6e5)){go();return true}
    try{if(view==="tp")keepY(renderTp)}catch(_){}return true}).catch(()=>false)}
function go(){try{persist()}catch(_){}try{updateReady=X.upd}catch(_){}try{if(typeof applyUpdate==="function"&&X.upd){applyUpdate();return}}catch(_){}location.reload()}
function updBar(){return X.upd?`<div class="tpx-upd"><span>✨ A new version of the course is ready.</span><button data-tpx="upd">Update now</button></div>`:""}
setTimeout(()=>check(true),6000);setInterval(()=>{if(!document.hidden)check(true)},5*60000);
document.addEventListener("visibilitychange",()=>{if(!document.hidden){check(true);boardSync(false)}});

/* ----- 6. path home: flashing "do this next", achievements, leaderboard, install, road, refresh ----- */
TJX.wrapHome(function(oHome){let h=oHome();setTimeout(()=>boardSync(false),50);
  h=h.replace('<div class="today"><small>','<div class="today tpx-today"><span class="tpx-do">👉 Do this next</span><small>');
  const extra=signCard()+badgeCard()+boardCard()+afterCard()+installCard()+`<div class="tpx-foot"><button class="tpbtn alt" data-tpx="refresh">↻ Refresh · check for updates</button><small>Updates install by themselves when you are on this page. Your progress is never lost.</small></div>`;
  const k=h.lastIndexOf("</div>");return updBar()+(k>=0?h.slice(0,k)+extra+h.slice(k):h+extra)});
const oRT=renderTp;renderTp=function(){css();const r=oRT.apply(this,arguments);try{if(X.upd&&tpv.s!=="me"){const V=document.querySelector("#view .tp");if(V&&!V.querySelector(".tpx-upd"))V.insertAdjacentHTML("afterbegin",updBar())}}catch(_){}return r};

document.addEventListener("click",function(ev){const b=ev.target.closest&&ev.target.closest("[data-tpx]");if(!b)return;ev.preventDefault();ev.stopPropagation();const a=b.getAttribute("data-tpx");
  if(a==="coach"){X.coach=X.coach?0:1;keepY(renderTp);if(X.coach)setTimeout(()=>{const c=document.getElementById("tpxcoach");if(c&&c.scrollIntoView)c.scrollIntoView({block:"nearest",behavior:"smooth"})},60)}
  else if(a==="ask")ask("");else if(a.slice(0,4)==="ask:")ask(a.slice(4));
  else if(a==="upd")go();
  else if(a==="signin"){try{if(typeof window.slCloudOpen==="function")window.slCloudOpen()}catch(_){}}
  else if(a==="refresh"){b.textContent="Checking…";try{persist()}catch(_){}check(false).then(n=>{if(n)go();else location.reload()})}
  else if(a==="install"){try{const p=window.__bip;if(p){p.prompt();window.__bip=null}}catch(_){}}},true);
document.addEventListener("change",function(ev){const s=ev.target;if(!s||!s.hasAttribute||!s.hasAttribute("data-tpxv"))return;tpStop();TPS().voice=s.value;try{persist()}catch(_){}keepY(renderTp)},true);

/* ----- 6b. road map page (where older links land): one obvious way to start, above everything else ----- */
const oTH=tpHome;tpHome=function(){let h=oTH();let nx=null,started=false;try{nx=tjNext();started=TP_ALL.some(l=>TPS().done[l.id])||!!tjS().wins.hello}catch(_){}
  const box=`<div class="tpx-start"><span class="tpx-do">👉 ${started?"Do this next":"Start here"}</span><b>${started?"Continue your course":"Start the course. It is free to try."}</b><span>One step at a time. Each step takes 2 to 10 minutes. ${tok()?"":"Signing in with Google is free and only saves your progress."}</span><button class="tpbtn tpx-next" data-tp="tj:home">${started?"▶ Continue where I left off":"▶ Start lesson 1 now"} ›</button></div>`;
  const k=h.indexOf('<div class="tphero"'),e2=k>=0?h.indexOf("</div></div>",k):-1;return k>=0&&e2>=0?h.slice(0,k)+box+h.slice(k):box+h};
function signCard(){return tok()?"":`<div class="card tpx-sign"><h3>☁️ Save your progress (free)</h3><div class="tpx-note" style="margin:0 0 10px">Sign in with Google. It is free, with no card. It only saves your progress so you can continue on any phone or computer.</div><button class="tpbtn" data-tpx="signin" style="width:100%">Sign in with Google, free ›</button></div>`}
/* ----- 7. look ----- */
function css(){if(document.getElementById("tpxcss"))return;const st=document.createElement("style");st.id="tpxcss";st.textContent=`
.tp{max-width:820px;color:var(--fg,#0A1B33)}.tp h2{color:var(--fg,#0A1B33);font-size:21px}.tp .tpbtn.alt{color:var(--fg,#0A1B33);font-weight:700}
.tp .tpslide p{font-weight:400;font-size:19px;line-height:1.65;color:#F3F6FA}.tp .tpslide h3{margin-bottom:12px}
.tp .tppaper{transform:none;padding:16px;border-radius:14px}.tp .tppt b{font-size:18px}.tp .tppt span{font-size:13px;color:#44403c}
.tp .tppr{font-size:16.5px;line-height:1.35;padding:10px 6px;color:#1c1917}.tp .tppr span small{font-size:14.5px;line-height:1.45;color:#292524;margin-top:3px}.tp .tppr i{font-size:14px;color:#44403c}.tp .tppr.tpph em{font-size:13px;color:#44403c}
.tp .tpsrc,.tp .tpsrc a{color:var(--fg,#0A1B33)}.tp .tpsrc a{text-decoration:underline}
.tp .tppt span{font-size:15px}.tp .tppr span small{font-size:16px;font-weight:500}.tp .tppr i{font-size:15px}.tp .tppr.tpph em{font-size:15px}
.tp .tpcard span{font-size:14.5px}.tp .tpcard b{font-size:17px}.tp .tpq>span{font-size:15px!important;opacity:1!important}.tp .tpsrc{font-size:15px}.tp .tpwhy{font-size:16px}
.tj small,.tj .card small{font-size:14px}.tpx-lr small{font-size:14px!important}.tpx-b span{font-size:13.5px!important}.tpx-note{font-size:15px!important}.tpx-foot small{font-size:14px!important}.tpx-road li span{font-size:15px!important}.tpx-coach>span{font-size:15px!important}
.tpx-count{opacity:1!important;font-size:14.5px!important;font-weight:600}.tp h1{font-family:Fraunces,Georgia,serif;font-weight:600;letter-spacing:-.01em}
.tp .tpbtn{border-radius:14px;box-shadow:0 1px 0 rgba(10,27,51,.08);transition:transform .12s,filter .12s}.tp .tpbtn:active{transform:scale(.97)}
.tp .tpbtn:not(.alt):not(.gold){background:#0E7C66}.tp .tpbtn:not(.alt):not(.gold):hover{filter:brightness(1.08)}
.tp .tpbtn.alt{background:rgba(10,27,51,.07);border:1px solid rgba(10,27,51,.1)}
.tp .tpbtn:focus-visible,.tp select:focus-visible,.tpx-chips button:focus-visible{outline:3px solid #F4B740;outline-offset:2px}
.tp .tpslide{border-radius:26px;padding:26px 22px;background:radial-gradient(520px 260px at 100% -10%,rgba(14,124,102,.55),transparent 62%),radial-gradient(420px 240px at -10% 110%,rgba(244,183,64,.16),transparent 60%),linear-gradient(160deg,#0A1B33,#102a4c);box-shadow:0 14px 34px rgba(10,27,51,.28)}
.tp .tpslide h3{font-family:Fraunces,Georgia,serif;font-weight:600;font-size:26px}.tp .tpslide p{font-size:18.5px;line-height:1.55}
.tp .tpdots i{transition:all .2s}.tp .tpcard{border-radius:20px;box-shadow:0 6px 18px rgba(10,27,51,.14);transition:transform .14s}.tp .tpcard:not(.off):hover{transform:translateY(-2px)}
.tp .tpq{border-radius:22px}.tp .tpa{border-radius:14px}
.tpx-tools{display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:10px 0 2px}
.tpx-v{display:flex;white-space:nowrap;align-items:center;gap:8px;min-height:48px;padding:0 6px 0 12px;border-radius:14px;background:rgba(10,27,51,.07);border:1px solid rgba(10,27,51,.1);font-weight:700;font-size:14px}
.tpx-v select{font:inherit;font-weight:600;font-size:15px;min-height:40px;border:0;background:transparent;color:inherit;max-width:190px}
.tpx-a{display:inline-flex;align-items:center;text-decoration:none}
.tpx-prog{height:8px;border-radius:99px;background:rgba(10,27,51,.1);overflow:hidden;margin-top:12px}.tpx-prog i{display:block;height:100%;border-radius:99px;background:linear-gradient(90deg,#0E7C66,#F4B740);transition:width .4s}
.tpx-count{margin:6px 2px 0}
.tpx-coach{margin-top:14px;padding:16px;border-radius:20px;background:rgba(14,124,102,.08);border:1.5px solid rgba(14,124,102,.35);display:flex;flex-direction:column;gap:8px}.tpx-coach>b{font-size:17px}.tpx-coach>span{font-size:14px;opacity:.8}
.tpx-chips{display:flex;gap:8px;flex-wrap:wrap}.tpx-chips button{min-height:44px;padding:0 14px;border-radius:99px;border:1.5px solid #0E7C66;background:transparent;color:inherit;font:inherit;font-weight:600;font-size:14px;cursor:pointer}
.tpx-coach textarea{width:100%;box-sizing:border-box;min-height:70px;border-radius:12px;border:1.5px solid rgba(10,27,51,.25);padding:10px;font:inherit;font-size:16px;background:rgba(255,255,255,.7);color:#0A1B33}
.tpx-out{white-space:pre-wrap;font-size:16px;line-height:1.5;background:#fff;color:#0A1B33;border-radius:12px;padding:12px}
.tpx-do{display:inline-block;background:#DC2626;color:#fff;font-weight:800;font-size:13px;letter-spacing:.04em;text-transform:uppercase;padding:5px 12px;border-radius:99px;margin-bottom:8px;animation:tpxblink 1.1s ease-in-out infinite}
@keyframes tpxblink{0%,100%{box-shadow:0 0 0 0 rgba(220,38,38,.75);opacity:1}50%{box-shadow:0 0 0 10px rgba(220,38,38,0);opacity:.78}}
.tj .tpx-today{border:3px solid #DC2626;box-shadow:0 0 0 4px rgba(220,38,38,.18),0 12px 30px rgba(10,27,51,.3)}.tj .tpx-today .go:first-of-type{animation:tpxpulse 1.6s ease-in-out infinite}
@keyframes tpxpulse{0%,100%{transform:scale(1)}50%{transform:scale(1.03)}}
.tpx-start{margin:0 0 14px;padding:16px;border-radius:22px;border:3px solid #DC2626;background:rgba(220,38,38,.06);display:flex;flex-direction:column;align-items:flex-start;gap:6px}.tpx-start>b{font-size:21px;line-height:1.2}.tpx-start>span:not(.tpx-do){font-size:14.5px;opacity:.85;line-height:1.4}.tpx-start .tpx-next{margin-top:6px;text-align:center}
.tpx-nextwrap{margin-top:16px;padding:14px;border-radius:20px;border:3px solid #DC2626;display:flex;flex-direction:column;align-items:flex-start;gap:4px}.tpx-next{width:100%;min-height:56px;font-size:17px;background:#DC2626!important;text-align:left}
@media(prefers-reduced-motion:reduce){.tpx-do,.tj .tpx-today .go:first-of-type{animation:none}}
.tj .card h3 small{font-weight:600;font-size:13px;opacity:.65;margin-left:6px}
.tpx-nextb{font-size:14px;margin:2px 0 10px;padding:8px 10px;border-radius:10px;background:rgba(244,183,64,.2)}
.tpx-bgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(88px,1fr));gap:8px}
.tpx-b{display:flex;flex-direction:column;align-items:center;gap:4px;padding:10px 4px;border-radius:14px;background:rgba(127,127,127,.12);text-align:center;opacity:.6}.tpx-b i{font-style:normal;font-size:26px;filter:grayscale(1)}.tpx-b span{font-size:12px;font-weight:700;line-height:1.2}
.tpx-b.on{opacity:1;background:linear-gradient(160deg,rgba(244,183,64,.35),rgba(14,124,102,.18));box-shadow:inset 0 0 0 1.5px rgba(244,183,64,.8)}.tpx-b.on i{filter:none}
.tpx-lr{display:flex;align-items:center;gap:10px;padding:9px 6px;border-bottom:1px solid rgba(127,127,127,.2)}.tpx-lr i{font-style:normal;min-width:30px;text-align:center;font-weight:800;font-size:17px}.tpx-lr span{flex:1;min-width:0}.tpx-lr b{display:block;font-size:15px}.tpx-lr small{display:block;font-size:12px;opacity:.7;overflow:hidden;text-overflow:ellipsis}.tpx-lr em{font-style:normal;font-weight:800;color:#0E7C66;white-space:nowrap}
.tpx-lr.me{background:rgba(244,183,64,.22);border-radius:12px;border-bottom-color:transparent}
.tpx-note{font-size:13.5px;opacity:.8;line-height:1.45;margin-top:8px}
.tpx-road ol{margin:6px 0 0;padding:0;list-style:none;counter-reset:r}.tpx-road li{counter-increment:r;position:relative;padding:8px 0 8px 44px;opacity:.6}.tpx-road li.on{opacity:1}.tpx-road li::before{content:counter(r);position:absolute;left:0;top:8px;width:32px;height:32px;border-radius:50%;background:rgba(127,127,127,.25);display:flex;align-items:center;justify-content:center;font-weight:800}.tpx-road li.on::before{background:#0E7C66;color:#fff}.tpx-road li b{display:block}.tpx-road li span{font-size:13.5px;opacity:.85}
.tpx-foot{margin:18px 0 0;display:flex;flex-direction:column;gap:6px;align-items:stretch;text-align:center}.tpx-foot small{font-size:12.5px;opacity:.7}
.tpx-upd{display:flex;gap:10px;align-items:center;justify-content:space-between;flex-wrap:wrap;margin:0 0 12px;padding:10px 14px;border-radius:14px;background:#0A1B33;color:#fff;font-size:14.5px;font-weight:600}.tpx-upd button{min-height:44px;padding:0 16px;border-radius:12px;border:0;background:#F4B740;color:#0A1B33;font:inherit;font-weight:800;cursor:pointer}
`;document.head.appendChild(st)}
window.tpxState=X;
})();
