/* ================= Total study time, every app (owner Nov 30 2026: "add total study time too in apps") =================
   Counts only real study: the page is visible AND the person tapped, typed or scrolled in the last 60 seconds. Stored on the
   device in localStorage "slTime": {g: {s: study apps, k: kids app} each {t: total seconds, d: {"YYYY-MM-DD": seconds}}, a: {appKey: seconds}}; study and kids time are kept apart, since a parent and child often share a phone. Days older than
   60 are trimmed. Shown as a small card on the study home screens and on the kids home ("Learning time"). */
(function(){
  /* Version Dec 12 2026, owner: "count study time better, separately by exam and all".
     - Time is now kept per exam AND per day (o.ad[key][day]), so each exam shows today, 7 days and total, beside the
       all-study figures. Older data stays: totals per exam carried over from o.a.
     - Counted by the real clock between ticks (at most 6 s a tick), not a fixed 5 s, so a throttled tab cannot over-count.
     - Idle limit: 60 s on menus, 3 minutes while a question, lesson or mock is open (long questions are read, not tapped).
     - Audio study counts while it plays, even with the screen off where the phone lets the page run. */
  const KEY="slTime";let last=Date.now(),buf=0,bufKey=null,prev=Date.now();
  const get=()=>{let o={};try{o=JSON.parse(localStorage.getItem(KEY)||"{}")||{}}catch(_){}o.a=o.a||{};o.ad=o.ad||{};o.g=o.g||{};for(const g of ["s","k"]){o.g[g]=o.g[g]||{};o.g[g].t=o.g[g].t||0;o.g[g].d=o.g[g].d||{};if(o.g[g].n==null)o.g[g].n=Object.keys(o.g[g].d).filter(k=>o.g[g].d[k]>=60).length}return o};
  const dk=x=>x.getFullYear()+"-"+String(x.getMonth()+1).padStart(2,"0")+"-"+String(x.getDate()).padStart(2,"0");
  const today=()=>dk(new Date());
  const appKey=()=>{try{if(typeof view!=="undefined"&&view==="kids")return "kids";if(typeof part!=="undefined"&&typeof PARTS!=="undefined"&&PARTS[part]&&!(typeof view!=="undefined"&&view==="start"))return "p"+part;if(typeof SLAPP==="function"&&SLAPP())return SLAPP()}catch(_){}return "study"};
  const label=k=>{try{if(/^p\d+$/.test(k)){const P=PARTS[k.slice(1)];if(P)return P.short||P.name||("Part "+k.slice(1))}if(typeof SLAPPS!=="undefined"&&SLAPPS[k])return SLAPPS[k].short||SLAPPS[k].name}catch(_){}return k==="study"?"Menus and other":k};
  const busy=()=>{try{return typeof view!=="undefined"&&["session","lessons","audio","labs","results"].includes(view)}catch(_){return false}};
  const playing=()=>{try{return [...document.querySelectorAll("audio,video")].some(a=>!a.paused&&!a.ended&&a.readyState>2)}catch(_){return false}};
  ["pointerdown","keydown","touchstart","scroll","wheel"].forEach(n=>addEventListener(n,()=>{last=Date.now()},{passive:true,capture:true}));
  function flush(){if(!buf)return;const o=get(),d=today(),k=bufKey||appKey(),G=o.g[k==="kids"?"k":"s"];G.t+=buf;const was=G.d[d]||0;G.d[d]=was+buf;if(was<60&&G.d[d]>=60)G.n=(G.n||0)+1;o.a[k]=(o.a[k]||0)+buf;
    const A=o.ad[k]=o.ad[k]||{};A[d]=(A[d]||0)+buf;buf=0;bufKey=null;
    for(const g of ["s","k"]){const D=o.g[g].d,keys=Object.keys(D).sort();while(keys.length>60)delete D[keys.shift()]}
    for(const a in o.ad){const D=o.ad[a],keys=Object.keys(D).sort();while(keys.length>60)delete D[keys.shift()]}
    try{localStorage.setItem(KEY,JSON.stringify(o))}catch(_){}}
  function tick(){const now=Date.now(),dt=Math.min(6000,Math.max(0,now-prev));prev=now;const idle=busy()?180000:60000;
    const on=(document.visibilityState==="visible"&&now-last<idle)||playing();if(!on||!dt)return;const k=appKey();if(bufKey&&bufKey!==k)flush();bufKey=k;buf+=dt/1000;if(buf>=30)flush()}
  setInterval(tick,5000);addEventListener("timeupdate",tick,true);
  addEventListener("visibilitychange",()=>{tick();if(document.visibilityState==="hidden")flush();else prev=Date.now()});addEventListener("pagehide",()=>{tick();flush()});
  window.slTimeHrs=s=>{const h=(s||0)/3600;return h>=10?Math.round(h)+" hours":h>=1?(Math.round(h*10)/10)+" hours":Math.round((s||0)/60)+" min"};window.slTimeFmt=s=>{s=Math.round(s||0);const h=Math.floor(s/3600),m=Math.floor(s%3600/60);return h?`${h} h ${m} min`:m?`${m} min`:`${s<60&&s>0?"<1":0} min`};
  const week=D=>{const n=new Date();let w=0;for(let i=0;i<7;i++){const x=new Date(n);x.setDate(n.getDate()-i);w+=D[dk(x)]||0}return w};
  window.slTimeStats=(kids)=>{tick();flush();const O=get(),o=O.g[kids?"k":"s"],n=new Date();
    let streak=0;for(let i=0;i<60;i++){const x=new Date(n);x.setDate(n.getDate()-i);if((o.d[dk(x)]||0)>=60)streak++;else if(i>0)break}
    return{today:o.d[today()]||0,week:week(o.d),total:o.t,streak,days:o.n||0}};
  /* per exam: [{k,name,today,week,total}], biggest total first */
  window.slTimeByExam=()=>{tick();flush();const O=get(),t=today(),out=[];const keys=new Set([...Object.keys(O.a),...Object.keys(O.ad)]);
    keys.forEach(k=>{if(k==="kids")return;const D=O.ad[k]||{},tot=Math.max(O.a[k]||0,Object.values(D).reduce((a,b)=>a+b,0));if(tot<30)return;out.push({k,name:label(k),today:D[t]||0,week:week(D),total:tot})});
    return out.sort((a,b)=>b.total-a.total)};
  window.slTimeCard=(kids)=>{const s=slTimeStats(kids);let ex="",list="";
    if(!kids){try{const L=slTimeByExam(),k=appKey(),cur=L.find(x=>x.k===k);
      if(cur&&k!=="study")ex=`<div class="slex"><b>${cur.name}</b><span>Today <em>${slTimeFmt(cur.today)}</em></span><span>7 days <em>${slTimeFmt(cur.week)}</em></span><span>Total <em>${slTimeHrs(cur.total)}</em></span></div>`;
      if(L.length>1)list=`<details class="slall"><summary>Time by exam (${L.length})</summary>${L.map(x=>`<div><span>${x.name}</span><span>${slTimeFmt(x.today)} today · ${slTimeFmt(x.week)} 7 days · <em>${slTimeHrs(x.total)}</em></span></div>`).join("")}</details>`}catch(_){}}
    return `<div class="sltime${kids?" kcard":""}" id="sltime"><b>⏱️ ${kids?"Learning time":"Study time"}</b>${ex}<div class="sltot">${ex?"<small>All study</small> ":""}<strong>${s.days}</strong> ${s.days===1?"day":"days"} · <strong>${slTimeHrs(s.total)}</strong> total</div><span>Today <em>${slTimeFmt(s.today)}</em></span><span>7 days <em>${slTimeFmt(s.week)}</em></span>${s.streak>1?`<span>🔥 ${s.streak}-day streak</span>`:""}${list}</div>`};
  const st=document.createElement("style");st.textContent=`.sltime{display:flex;flex-wrap:wrap;gap:6px 14px;align-items:center;margin:10px 0;padding:10px 14px;border-radius:14px;background:rgba(127,127,127,.12);font-size:14px;line-height:1.3}.sltime b{width:100%;font-size:15px}.sltot{width:100%;font-size:17px}.sltot small{font-size:13px;opacity:.75;font-weight:700}.sltot strong{font-size:22px;font-weight:900}.sltime em{font-style:normal;font-weight:800}.kids .sltime{background:rgba(255,255,255,.1)}
.slex{width:100%;display:flex;flex-wrap:wrap;gap:4px 14px;padding:8px 10px;border-radius:10px;background:rgba(14,124,102,.14)}.slex b{width:100%;font-size:14px}.slall{width:100%}.slall summary{cursor:pointer;font-weight:700;min-height:32px;display:flex;align-items:center}.slall div{display:flex;flex-wrap:wrap;justify-content:space-between;gap:2px 10px;padding:6px 0;border-top:1px solid rgba(127,127,127,.2);font-size:13px}`;document.head.appendChild(st);
  /* study app: show on the start screen and each section's home screen */
  const put=()=>{try{const v=document.getElementById("view");if(!v||document.getElementById("sltime")||(typeof view!=="undefined"&&view==="kids"))return;if(typeof view!=="undefined"&&view!=="home"&&view!=="start")return;v.insertAdjacentHTML("afterbegin",slTimeCard(false))}catch(_){}};
  try{if(typeof renderHome==="function"){const RH=renderHome;renderHome=function(){const r=RH.apply(this,arguments);put();return r}}
    if(typeof renderStart==="function"){const RS=renderStart;renderStart=function(){const r=RS.apply(this,arguments);put();return r}}}catch(_){}
  /* kids app: a card on the home screen */
  try{if(typeof kReportCard==="function"){const RC=kReportCard;kReportCard=function(){let h=RC.apply(this,arguments);try{if(KS().setup)h+=slTimeCard(true)}catch(_){}return h}}}catch(_){}
})();
