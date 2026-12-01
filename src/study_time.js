/* ================= Total study time, every app (owner Nov 30 2026: "add total study time too in apps") =================
   Counts only real study: the page is visible AND the person tapped, typed or scrolled in the last 60 seconds. Stored on the
   device in localStorage "slTime": {g: {s: study apps, k: kids app} each {t: total seconds, d: {"YYYY-MM-DD": seconds}}, a: {appKey: seconds}}; study and kids time are kept apart, since a parent and child often share a phone. Days older than
   60 are trimmed. Shown as a small card on the study home screens and on the kids home ("Learning time"). */
(function(){
  const KEY="slTime";let last=Date.now(),buf=0;
  const get=()=>{let o={};try{o=JSON.parse(localStorage.getItem(KEY)||"{}")||{}}catch(_){}o.a=o.a||{};o.g=o.g||{};for(const g of ["s","k"]){o.g[g]=o.g[g]||{};o.g[g].t=o.g[g].t||0;o.g[g].d=o.g[g].d||{};if(o.g[g].n==null)o.g[g].n=Object.keys(o.g[g].d).filter(k=>o.g[g].d[k]>=60).length}return o};
  const today=()=>{const n=new Date();return n.getFullYear()+"-"+String(n.getMonth()+1).padStart(2,"0")+"-"+String(n.getDate()).padStart(2,"0")};
  const appKey=()=>{try{if(typeof view!=="undefined"&&view==="kids")return "kids";if(typeof SLAPP==="function"&&SLAPP())return SLAPP();if(typeof part!=="undefined"&&typeof PARTS!=="undefined"&&PARTS[part])return "p"+part}catch(_){}return "study"};
  ["pointerdown","keydown","touchstart","scroll","wheel"].forEach(n=>addEventListener(n,()=>{last=Date.now()},{passive:true,capture:true}));
  function flush(){if(!buf)return;const o=get(),d=today(),k=appKey(),G=o.g[k==="kids"?"k":"s"];G.t+=buf;const was=G.d[d]||0;G.d[d]=was+buf;if(was<60&&G.d[d]>=60)G.n=(G.n||0)+1;o.a[k]=(o.a[k]||0)+buf;buf=0;
    for(const g of ["s","k"]){const D=o.g[g].d,keys=Object.keys(D).sort();while(keys.length>60)delete D[keys.shift()]}try{localStorage.setItem(KEY,JSON.stringify(o))}catch(_){}}
  setInterval(()=>{if(document.visibilityState==="visible"&&Date.now()-last<60000){buf+=5;if(buf>=30)flush()}},5000);
  addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden")flush()});addEventListener("pagehide",flush);
  window.slTimeHrs=s=>{const h=(s||0)/3600;return h>=10?Math.round(h)+" hours":h>=1?(Math.round(h*10)/10)+" hours":Math.round((s||0)/60)+" min"};window.slTimeFmt=s=>{s=Math.round(s||0);const h=Math.floor(s/3600),m=Math.floor(s%3600/60);return h?`${h} h ${m} min`:m?`${m} min`:`${s<60&&s>0?"<1":0} min`};
  window.slTimeStats=(kids)=>{flush();const O=get(),o=O.g[kids?"k":"s"],n=new Date();let wk=0;for(let i=0;i<7;i++){const x=new Date(n);x.setDate(n.getDate()-i);const k=x.getFullYear()+"-"+String(x.getMonth()+1).padStart(2,"0")+"-"+String(x.getDate()).padStart(2,"0");wk+=o.d[k]||0}
    let streak=0;for(let i=0;i<60;i++){const x=new Date(n);x.setDate(n.getDate()-i);const k=x.getFullYear()+"-"+String(x.getMonth()+1).padStart(2,"0")+"-"+String(x.getDate()).padStart(2,"0");if((o.d[k]||0)>=60)streak++;else if(i>0)break}
    return{today:o.d[today()]||0,week:wk,total:o.t,streak,days:o.n||0}};
  window.slTimeCard=(kids)=>{const s=slTimeStats(kids);
    return `<div class="sltime${kids?" kcard":""}" id="sltime"><b>⏱️ ${kids?"Learning time":"Study time"}</b><div class="sltot"><strong>${s.days}</strong> ${s.days===1?"day":"days"} · <strong>${slTimeHrs(s.total)}</strong> total</div><span>Today <em>${slTimeFmt(s.today)}</em></span><span>7 days <em>${slTimeFmt(s.week)}</em></span>${s.streak>1?`<span>🔥 ${s.streak}-day streak</span>`:""}</div>`};
  const st=document.createElement("style");st.textContent=`.sltime{display:flex;flex-wrap:wrap;gap:6px 14px;align-items:center;margin:10px 0;padding:10px 14px;border-radius:14px;background:rgba(127,127,127,.12);font-size:14px;line-height:1.3}.sltime b{width:100%;font-size:15px}.sltot{width:100%;font-size:17px}.sltot strong{font-size:22px;font-weight:900}.sltime em{font-style:normal;font-weight:800}.kids .sltime{background:rgba(255,255,255,.1)}`;document.head.appendChild(st);
  /* study app: show on the start screen and each section's home screen */
  const put=()=>{try{const v=document.getElementById("view");if(!v||document.getElementById("sltime")||(typeof view!=="undefined"&&view==="kids"))return;if(typeof view!=="undefined"&&view!=="home"&&view!=="start")return;v.insertAdjacentHTML("afterbegin",slTimeCard(false))}catch(_){}};
  try{if(typeof renderHome==="function"){const RH=renderHome;renderHome=function(){const r=RH.apply(this,arguments);put();return r}}
    if(typeof renderStart==="function"){const RS=renderStart;renderStart=function(){const r=RS.apply(this,arguments);put();return r}}}catch(_){}
  /* kids app: a card on the home screen */
  try{if(typeof kReportCard==="function"){const RC=kReportCard;kReportCard=function(){let h=RC.apply(this,arguments);try{if(KS().setup)h+=slTimeCard(true)}catch(_){}return h}}}catch(_){}
})();
