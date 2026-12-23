/* ================= Kids: daily study goal for Tomas (owner Dec 14 2026: "make sure not only games but lots of studying"; "add daily requirement to do 30 minutes to Tomas
   Kerbelis, it must show it and show how much done, left, could be done in small chunks, sends warning and reminders, if
   missed sends me email, and doubles requirement next day, shows daily streaks"; "Tomas uses rutakerbelis@gmail.com").
   Counts active minutes in Becoming Genius (screen visible and a tap, key or scroll in the last 60 s). Any number of
   short sessions add up. Missed day: next day's goal grows 15 min (30 -> 45 -> 60 max; was doubling until Dec 20 2026); a met day resets it to 30.
   Reports go to sync.solvinglifewith.com /api/kidsgoal; HQ emails the owner at 9 PM Denver time when a day is missed. */
(function(){
  const STUDY=new Set(["genius","learn","term","mine","jobs","music","hosp","show","brain","body","cyber","court","biz","desk","gui","powers","read","readq"]);
  /* Owner Dec 14: "games count for 50 percent because most games have studying component built in". Menus, rewards, videos and settings count 0. */
  const NONE=new Set(["home","hub","setup","rewards","reward","rwreel","shorts","short","trophies","sounds","badges","grown","res","capres","cert"]);
  const weight=()=>{try{if(typeof KBT!=="undefined"&&KBT)return 1}catch(_){}try{const s=KV.scr;if(!s||NONE.has(s))return 0;return 1}catch(_){return 0}};
  const BASE=30,MAX=60,ADD=15,RESET_ON="2026-12-20",STEP=5000,IDLE=60000,URL="https://sync.solvinglifewith.com/api/kidsgoal",ME="rutakerbelis@gmail.com";
  let lastIn=0,lastTick=0,lastSent=0,lastRep=0,lastMins=-1,nudged={};
  const day=(off=0)=>{const d=new Date(Date.now()+off*864e5);try{return d.toLocaleDateString("en-CA",{timeZone:"America/Denver"})}catch(_){return d.toISOString().slice(0,10)}};
  const hourMT=()=>{try{return +new Date().toLocaleString("en-US",{timeZone:"America/Denver",hour:"numeric",hour12:false})%24}catch(_){return new Date().getHours()}};
  function isTomas(){try{if(typeof cs!=="undefined"&&cs&&String(cs.email||"").toLowerCase()===ME)return true}catch(_){}try{const k=S.kids;if(k&&/^tomas\b/i.test(String(k.name||"").trim()))return true}catch(_){}return /[?&]kgtest\b/.test(location.search)}
  function G(){const k=S.kids||(S.kids={});const g=k.goal=k.goal||{d:{}};g.d=g.d||{};const t=day();
    if(isTomas()){const EX="2026-12-18";if(g.d[EX]||t===EX||t==="2026-12-19"){const r=g.d[EX]||(g.d[EX]={goal:BASE,ms:0,ch:0,why:""});const before=JSON.stringify([r.goal,r.ms,r.why,g.last,g.d[t]&&g.d[t].goal,g.d[t]&&g.d[t].why]);
      r.goal=BASE;r.ms=Math.max(r.ms||0,BASE*60000);r.why="";g.last=BASE;
      if(t==="2026-12-19"&&g.d[t]){g.d[t].goal=BASE;g.d[t].why="";g.last=BASE}
      if(JSON.stringify([r.goal,r.ms,r.why,g.last,g.d[t]&&g.d[t].goal,g.d[t]&&g.d[t].why])!==before)try{persist()}catch(_){}}}
    /* Owner Dec 20 2026: "Reset Tomas app limits to 30 minutes again, make it easier qualify". */
    if(isTomas()&&t>=RESET_ON&&g.reset!==RESET_ON){g.reset=RESET_ON;if(g.d[t]){g.d[t].goal=BASE;g.d[t].why=""}g.last=BASE;try{persist()}catch(_){}}
    if(!g.d[t]){const y=g.d[day(-1)],any=Object.keys(g.d).length;let goal=BASE,why="";
      if(any){const prevGoal=y?y.goal:(g.last||BASE);const met=y&&y.ms>=y.goal*60000;if(!met){goal=Math.min(MAX,prevGoal+ADD);why=y?"Yesterday's goal was missed, so today's goal is 15 minutes longer.":"No study yesterday, so today's goal is 15 minutes longer."}}
      g.d[t]={goal,ms:0,ch:0,why};g.last=goal;const ks=Object.keys(g.d).sort();while(ks.length>60)delete g.d[ks.shift()]}
    return g}
  function streak(g){let n=0;for(let i=0;i<400;i++){const r=g.d[day(-i)];if(!r){if(i===0)continue;break}if(r.ms>=r.goal*60000)n++;else if(i===0)continue;else break}return n}
  function best(g){let b=g.best||0;const s=streak(g);if(s>b)g.best=s;return Math.max(b,s)}
  const fmt=ms=>{const m=Math.floor(ms/60000);return m+" min"};const fmtUp=ms=>ms<=0?"0 min":ms<60000?Math.ceil(ms/1000)+" sec":Math.ceil(ms/60000)+" min";
  function report(force){if(!isTomas())return;const g=G(),r=g.d[day()],now=Date.now();const mm=Math.floor(r.ms/60000);if(!force&&now-lastRep<180000)return;if(mm===lastMins&&(force||now-lastRep<36e5))return;lastRep=now;lastMins=mm;
    const body={kid:"Tomas",day:day(),mins:Math.floor(r.ms/60000),goal:r.goal,streak:streak(g),chunks:r.ch,t:now,qa:/[?&]kgtest\b/.test(location.search)||undefined};
    const h={"content-type":"text/plain"};try{if(typeof cs!=="undefined"&&cs&&cs.token)h.authorization="Bearer "+cs.token}catch(_){}
    try{fetch(URL,{method:"POST",keepalive:true,headers:h,body:JSON.stringify(body)}).catch(()=>{})}catch(_){}}
  function notify(t){try{if(typeof kT==="function")kT(t)}catch(_){}try{if(document.hidden&&window.Notification&&Notification.permission==="granted"&&navigator.serviceWorker)navigator.serviceWorker.ready.then(r=>r.showNotification("Becoming Genius",{body:t,tag:"kgoal"})).catch(()=>{})}catch(_){}}
  function tick(){const now=Date.now();if(!isTomas()){lastTick=now;return}
    const active=typeof view!=="undefined"&&view==="kids"&&!document.hidden&&now-lastIn<IDLE&&weight()>0;const g=G(),r=g.d[day()];
    if(active){if(now-lastTick>5*60000||!r.open){r.ch++;r.open=1}r.ms+=Math.min(STEP,now-lastTick||STEP)*weight();
      const left=r.goal*60000-r.ms;
      if(left<=0&&!nudged.done){nudged.done=1;notify("🎉 Daily goal done! Streak: "+streak(g)+" days.");try{kBeep&&kBeep("win")}catch(_){}}
      else if(r.ms>=r.goal*30000&&!nudged.half){nudged.half=1;notify("Halfway there! "+fmtUp(left)+" left today.")}
      if(now-lastSent>30000){lastSent=now;try{persist()}catch(_){}}}
    else if(now-lastTick>5*60000)r.open=0;
    lastTick=now;const h=hourMT(),left=r.goal*60000-r.ms;
    if(left>0){for(const [hr,key,msg] of [[16,"r16","Reminder: "+fmtUp(left)+" of study left today. Small chunks count!"],[19,"r19","⚠️ Only a few hours left: "+fmtUp(left)+" to go, or tomorrow's goal grows by 15 min."],[20,"r20","⚠️ Last call: "+fmtUp(left)+" left before 9 PM. Dad gets an email if it's missed."]])if(h>=hr&&!nudged[key]&&!document.hidden&&typeof view!=="undefined"&&view==="kids"){nudged[key]=1;notify(msg)}}
    report(false)}
  ["pointerdown","keydown","touchstart","wheel","scroll"].forEach(e=>addEventListener(e,()=>{lastIn=Date.now()},{passive:true,capture:true}));
  document.addEventListener("visibilitychange",()=>{if(document.hidden){try{persist()}catch(_){}report(true)}else lastIn=Date.now()});
  setInterval(tick,STEP);lastTick=Date.now();
  function ring(p){const R=34,C=2*Math.PI*R,o=C*(1-Math.min(1,p));return `<svg width="88" height="88" viewBox="0 0 88 88" aria-hidden="true"><circle cx="44" cy="44" r="${R}" fill="none" stroke="rgba(255,255,255,.18)" stroke-width="10"/><circle cx="44" cy="44" r="${R}" fill="none" stroke="${p>=1?"#22c55e":"#fbbf24"}" stroke-width="10" stroke-linecap="round" stroke-dasharray="${C.toFixed(1)}" stroke-dashoffset="${o.toFixed(1)}" transform="rotate(-90 44 44)"/><text x="44" y="50" text-anchor="middle" font-size="18" font-weight="800" fill="#fff">${p>=1?100:Math.min(99,Math.floor(p*100))}%</text></svg>`}
  window.kGoalCard=function(){if(!isTomas())return "";const g=G(),r=g.d[day()],done=r.ms,goalMs=r.goal*60000,left=Math.max(0,goalMs-done),p=done/goalMs,s=streak(g),b=best(g),h=hourMT();
    const week=[6,5,4,3,2,1,0].map(i=>{const x=g.d[day(-i)],ok=x&&x.ms>=x.goal*60000,lbl=new Date(Date.now()-i*864e5).toLocaleDateString("en-US",{weekday:"narrow",timeZone:"America/Denver"});return `<span title="${day(-i)}" style="display:inline-flex;flex-direction:column;align-items:center;gap:2px;font-size:11px;opacity:${i?1:.95}"><span style="width:22px;height:22px;border-radius:50%;display:grid;place-items:center;background:${ok?"#22c55e":i===0?"rgba(255,255,255,.25)":x?"#ef4444":"rgba(255,255,255,.12)"}">${ok?"✓":i===0?"•":x?"✗":""}</span>${lbl}</span>`}).join("");
    const warn=p<1&&h>=17?`<div style="margin-top:8px;padding:8px 10px;border-radius:12px;background:rgba(239,68,68,.25);font-weight:700">⚠️ ${fmtUp(left)} left today. Finish before 9 PM or tomorrow's goal grows to ${Math.min(MAX,r.goal+ADD)} min.</div>`:"";
    const chunks=left>0?`Small chunks work: ${left>=20*60000?"try "+Math.ceil(left/600000)+" × 10 min":"just "+fmtUp(left)+" more. Open Daily Genius or the Learning Center: time counts while you learn, not on this home screen"}.`:"Done for today. Extra time still earns XP!";
    return `<div class="kcard" style="background:linear-gradient(135deg,#1e3a8a,#7c3aed);color:#fff;display:block;text-align:left" data-kgoal="1"><div style="display:flex;gap:14px;align-items:center">${ring(p)}<div style="flex:1;min-width:0"><div style="font-weight:800;font-size:17px">${p>=1?"🎉 Daily goal done!":"📚 Today's study goal: "+r.goal+" min"}</div><div style="margin-top:2px">Done <b>${fmt(done)}</b> · Left <b>${fmtUp(left)}</b> · ${r.ch} session${r.ch===1?"":"s"}</div><div style="margin-top:2px;opacity:.9;font-size:13px">${chunks}</div><div style="margin-top:4px">🔥 Streak <b>${s}</b> day${s===1?"":"s"} · Best ${b}</div></div></div>${r.why?`<div style="margin-top:6px;font-size:13px;opacity:.95">ℹ️ ${r.why}</div>`:""}${warn}<div style="display:flex;gap:6px;justify-content:space-between;margin-top:10px">${week}</div><div style="margin-top:8px;font-size:12.5px;opacity:.9">Learning counts full time: Daily Genius, Learning Center, Quiz Show, Genius Hospital, Computer Academy, Career Labs. Games count half (10 min of games = 5 min).</div>${p<1?`<div style="display:flex;gap:8px;margin-top:10px"><button class="kbtn" data-k="genius" style="flex:1">🧠 Study now: Daily Genius</button><button class="kbtn ghost" data-k="learnhub" style="flex:1">🎓 Learning Center</button></div>`:""}</div>`};
  window.kGoalState=function(){const g=G();return {today:g.d[day()],streak:streak(g)}};
  try{const RK=renderKids;renderKids=function(){const r=RK.apply(this,arguments);try{if(isTomas()&&!document.querySelector("[data-kgoal]")){const root=document.querySelector("#view .kids");if(root&&typeof KV!=="undefined"&&KV.scr==="home"){const d=document.createElement("div");d.innerHTML=kGoalCard();const top=root.querySelector(".ktop");if(top)top.insertAdjacentElement("afterend",d.firstElementChild);else root.prepend(d.firstElementChild)}}}catch(_){}return r}}catch(_){}
  try{if(window.Notification&&Notification.permission==="default"&&isTomas())addEventListener("pointerdown",function once(){removeEventListener("pointerdown",once,true);try{Notification.requestPermission()}catch(_){}},true)}catch(_){}
})();
