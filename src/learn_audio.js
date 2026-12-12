/* ================= Audio only lessons (Dec 11, 2026, Solving Life LLC) =================
   Owner: "add audio only option for tax preparers, useful basics how USA taxes work ... nice dialog, beautiful voices,
   same for bookkeeping accounting foundation ... make that audio only mode easily visible in app, also add how tax
   preparing business works in a nutshell and our processes".
   Two dialog courses (Maya teaches, Nate asks): Tax Basics on the Go (5 parts, part 5 = the tax business and our
   10-step process) and Bookkeeping Basics on the Go (4 parts). Save for offline, keeps playing with the screen locked,
   remembers where you stopped. Big buttons on the start screen, the Tax Preparer Path home and the bookkeeping home. */
window.LEARN_AUDIO=[
 {c:"tax",n:1,f:"t1.mp3",min:12,t:"How US taxes work: the big picture"},
 {c:"tax",n:2,f:"t2.mp3",min:11,t:"Filing status, dependents, standard deduction, brackets"},
 {c:"tax",n:3,f:"t3.mp3",min:11,t:"Income: wages, self-employment, 1099s, investments, retirement"},
 {c:"tax",n:4,f:"t4.mp3",min:10,t:"Credits and the paid preparer's duties"},
 {c:"tax",n:5,f:"t5.mp3",min:10,t:"How a tax business works + our 10-step process"},
 {c:"bk",n:1,f:"b1.mp3",min:9,t:"The accounting equation, debits and credits"},
 {c:"bk",n:2,f:"b2.mp3",min:8,t:"Chart of accounts, 3 statements, cash vs accrual"},
 {c:"bk",n:3,f:"b3.mp3",min:8,t:"Bank feeds, receipts, reconciling, month-end close"},
 {c:"bk",n:4,f:"b4.mp3",min:9,t:"Payroll vs contractors, sales tax, owner pay, our process"}];
(function(){
const V="1211a",CN="learn-audio-v1",KEY="learn_audio_pos";
const NAME={tax:"Tax Basics on the Go",bk:"Bookkeeping Basics on the Go"};
const url=p=>"audio/learn/"+p.f+"?v="+V;
const ls={get(){try{return JSON.parse(localStorage.getItem(KEY)||"{}")}catch(_){return{}}},set(v){try{localStorage.setItem(KEY,JSON.stringify(v))}catch(_){}}};
async function cached(p){try{const c=await caches.open(CN);return await c.match(url(p))}catch(_){return null}}
let el=null,au=null,cur=-1,blobUrl=null,list=[];
function fmt(s){s=Math.max(0,Math.round(s||0));return Math.floor(s/60)+":"+String(s%60).padStart(2,"0")}
async function play(i,at){const p=list[i];if(!p)return;cur=i;
  let src=url(p);if(!navigator.onLine){const r=await cached(p);if(r){try{const b=await r.blob();if(blobUrl)URL.revokeObjectURL(blobUrl);blobUrl=URL.createObjectURL(new Blob([b],{type:"audio/mpeg"}));src=blobUrl}catch(_){}}}
  au.src=src;au.playbackRate=+(ls.get().rate||1);
  au.onloadedmetadata=()=>{if(at&&at<au.duration-3)au.currentTime=at};
  au.play().catch(()=>{});
  if("mediaSession" in navigator){try{navigator.mediaSession.metadata=new MediaMetadata({title:NAME[p.c]+" · part "+p.n+": "+p.t,artist:"Solving Life LLC",album:NAME[p.c]});
    navigator.mediaSession.setActionHandler("nexttrack",()=>play(cur+1));navigator.mediaSession.setActionHandler("previoustrack",()=>play(Math.max(0,cur-1)));
    navigator.mediaSession.setActionHandler("seekbackward",()=>{au.currentTime=Math.max(0,au.currentTime-15)});navigator.mediaSession.setActionHandler("seekforward",()=>{au.currentTime+=30})}catch(_){}}
  draw()}
async function draw(){if(!el)return;let rows="",last="";
  for(let i=0;i<list.length;i++){const p=list[i],ok=await cached(p);
    if(p.c!==last){rows+=`<h3 style="margin:14px 0 2px">${p.c==="tax"?"🧾":"📒"} ${NAME[p.c]}</h3>`;last=p.c}
    rows+=`<button class="btn" data-la="${i}" style="display:block;width:100%;text-align:left;margin:6px 0;padding:12px;${i===cur?"border:2px solid #0e7c66":""}">${i===cur&&au&&!au.paused?"⏸":"▶"} Part ${p.n} · ${p.t} · ${p.min} min${ok?" · ✓ offline":""}</button>`}
  el.querySelector(".lalist").innerHTML=rows;
  const r=+(ls.get().rate||1);el.querySelectorAll("[data-larate]").forEach(b=>b.style.fontWeight=(+b.dataset.larate===r?"700":"400"))}
async function saveAll(btn){let done=0;const c=await caches.open(CN);
  for(const p of list){btn.textContent="Saving "+(done+1)+" of "+list.length+"…";
    if(!(await c.match(url(p)))){try{const res=await fetch(url(p),{cache:"no-cache"});if(res.ok)await c.put(url(p),res)}catch(_){btn.textContent="No connection. Try again later.";draw();return}}
    done++;draw()}
  btn.textContent="✓ All "+done+" parts saved for offline";draw()}
function open(which){if(el){el.remove();el=null}
  list=window.LEARN_AUDIO.filter(p=>which==="all"||p.c===which);
  if(which==="bk")list=list.concat(window.LEARN_AUDIO.filter(p=>p.c==="tax"));
  if(which==="tax")list=list.concat(window.LEARN_AUDIO.filter(p=>p.c==="bk"));
  el=document.createElement("div");el.style.cssText="position:fixed;inset:0;z-index:9999;overflow:auto;background:var(--bg,#fff);color:inherit;padding:16px";
  el.innerHTML=`<div style="max-width:640px;margin:0 auto"><button class="btn" data-lax>‹ Back</button>
  <h2 style="margin:10px 0 4px">🎧 Audio only lessons</h2>
  <div class="small muted">Listen in the car, on a walk or while you cook. No screen needed. Maya, a tax preparer, teaches; Nate asks the questions you would ask. Every part ends with a short spoken quiz: answer out loud before Maya does. Keeps playing with the screen locked and picks up where you stopped.</div>
  <button class="btn pri" data-lasave style="margin:10px 0;width:100%;padding:14px">⬇ Save all for offline (do this on Wi-Fi)</button>
  <audio controls preload="none" style="width:100%"></audio>
  <div class="row" style="gap:6px;margin:6px 0;flex-wrap:wrap"><span class="small">Speed:</span><button class="btn" data-larate="1">1×</button><button class="btn" data-larate="1.15">1.15×</button><button class="btn" data-larate="1.3">1.3×</button><button class="btn" data-larate="1.5">1.5×</button><button class="btn" data-laskip="-15">↺ 15s</button><button class="btn" data-laskip="30">30s ↻</button></div>
  <div class="lalist"></div>
  <p class="small muted" style="margin-top:14px">Independent training by Solving Life LLC. Not affiliated with the IRS. 2026 figures from IRS Rev. Proc. 2025-32.</p></div>`;
  document.body.appendChild(el);au=el.querySelector("audio");
  au.addEventListener("ended",()=>{if(cur+1<list.length)play(cur+1);else draw()});
  au.addEventListener("play",draw);au.addEventListener("pause",()=>{save();draw()});
  au.addEventListener("timeupdate",()=>{if(Math.round(au.currentTime)%10===0)save()});
  draw();const v=ls.get();
  if(v.f){const i=list.findIndex(p=>p.f===v.f);if(i>=0){const b=document.createElement("button");b.className="btn pri";b.style.cssText="width:100%;margin:4px 0;padding:12px";
    b.textContent="▶ Continue "+NAME[list[i].c]+" part "+list[i].n+" at "+fmt(v.t);b.onclick=()=>{b.remove();play(i,v.t)};au.before(b)}}}
function save(){if(cur<0||!list[cur])return;const v=ls.get();v.f=list[cur].f;v.t=au.currentTime;ls.set(v)}
document.addEventListener("click",e=>{const t=e.target.closest("[data-laopen],[data-la],[data-lax],[data-lasave],[data-larate],[data-laskip]");if(!t)return;
  if(t.hasAttribute("data-laopen")){e.preventDefault();e.stopPropagation();open(t.dataset.laopen||"all");return}
  if(!el||!el.contains(t))return;e.preventDefault();
  if(t.hasAttribute("data-lax")){save();au.pause();if(blobUrl)URL.revokeObjectURL(blobUrl);blobUrl=null;el.remove();el=null;cur=-1;return}
  if(t.hasAttribute("data-lasave")){saveAll(t);return}
  if(t.hasAttribute("data-larate")){const v=ls.get();v.rate=+t.dataset.larate;ls.set(v);au.playbackRate=v.rate;draw();return}
  if(t.hasAttribute("data-laskip")){au.currentTime=Math.max(0,au.currentTime+(+t.dataset.laskip));return}
  const i=+t.dataset.la;if(i===cur&&!au.paused){au.pause()}else if(i===cur&&au.src){au.play()}else play(i)},true);
/* big visible buttons */
const BTN=(w,label,sub)=>`<button class="btn pri" data-laopen="${w}" style="display:block;width:100%;text-align:left;padding:14px 16px;margin:10px 0;background:#F4B740;color:#0A1B33;border-color:#F4B740;font-size:1.05em"><b>🎧 ${label}</b><br><span style="font-size:.85em">${sub}</span></button>`;
window.LA_BTN=BTN;
try{if(typeof tpHome==="function"){const P=tpHome;tpHome=function(){return BTN("tax","Audio only: Tax Basics on the Go","5 parts · about 55 min · how US taxes work, the preparer's duties, how a tax business works and our process")+P.apply(this,arguments)}}}catch(_){}
try{if(window.TJX&&TJX.wrapHome)TJX.wrapHome(function(o){const h=o();return h.replace('<div class="tj">','<div class="tj">'+BTN("tax","Audio only: Tax Basics on the Go","5 parts · about 55 min · listen while you drive · works offline")+BTN("bk","Audio only: Bookkeeping Basics on the Go","4 parts · about 35 min · debits and credits, statements, payroll"))})}catch(_){}
function inject(sel,w,label,sub){try{const v=document.getElementById("view");if(!v||v.querySelector("[data-laopen]"))return;const box=v.querySelector(sel)||v.firstElementChild;if(!box)return;
  const d=document.createElement("div");d.innerHTML=BTN(w,label,sub);box.parentNode.insertBefore(d.firstChild,box)}catch(_){}}
try{const RS=renderStart;renderStart=function(){const r=RS.apply(this,arguments);inject(".startgrid","all","Audio only lessons · listen while you drive","Tax Basics (5 parts) + Bookkeeping Basics (4 parts) · dialog lessons · works offline");return r}}catch(_){}
try{const RB=renderBk;renderBk=function(){const r=RB.apply(this,arguments);inject("section","bk","Audio only: Bookkeeping Basics on the Go","4 parts · about 35 min · debits and credits, statements, reconciling, payroll, our process");return r}}catch(_){}
})();
