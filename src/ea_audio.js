/* ================= EA Part 3: 2-hour car audio course (Dec 11, 2026, Solving Life LLC) =================
   "Hard points cram": 8 episodes, 160 of the Part 3 questions people miss most (Circular 230, representation,
   exams/appeals/collection, e-file). Maya asks, you answer out loud in the pause, Nate answers (often wrong), Maya explains.
   Same player as the CO Health car cram: offline save, keeps playing with the screen locked, remembers your spot. */
window.EAP3_AUDIO=[{"n": 1, "f": "ep1.mp3?v=1211", "min": 14, "t": "Circular 230 and ethics"}, {"n": 2, "f": "ep2.mp3?v=1211", "min": 15, "t": "Circular 230 and ethics"}, {"n": 3, "f": "ep3.mp3?v=1211", "min": 15, "t": "Representation"}, {"n": 4, "f": "ep4.mp3?v=1211", "min": 16, "t": "Representation"}, {"n": 5, "f": "ep5.mp3?v=1211", "min": 13, "t": "Collection and deadlines"}, {"n": 6, "f": "ep6.mp3?v=1211", "min": 16, "t": "Collection and deadlines"}, {"n": 7, "f": "ep7.mp3?v=1211", "min": 14, "t": "Collection and e-file"}, {"n": 8, "f": "ep8.mp3?v=1211", "min": 18, "t": "E-file and records"}];

(function(){
const CN="eap3-audio-v1",KEY="eap3_audio_pos";
const url=p=>"audio/eap3/"+p.f;
const ls={get(){try{return JSON.parse(localStorage.getItem(KEY)||"{}")}catch(_){return{}}},set(v){try{localStorage.setItem(KEY,JSON.stringify(v))}catch(_){}}};
async function cached(p){try{const c=await caches.open(CN);return await c.match(url(p))}catch(_){return null}}
let el=null,au=null,cur=-1,blobUrl=null;
function fmt(s){s=Math.max(0,Math.round(s||0));return Math.floor(s/60)+":"+String(s%60).padStart(2,"0")}
async function play(i,at){const p=EAP3_AUDIO[i];if(!p)return;cur=i;
  let src=url(p);if(!navigator.onLine){const r=await cached(p);if(r){try{const b=await r.blob();if(blobUrl)URL.revokeObjectURL(blobUrl);blobUrl=URL.createObjectURL(new Blob([b],{type:"audio/mpeg"}));src=blobUrl}catch(_){}}}
  au.src=src;au.playbackRate=+(ls.get().rate||1);
  au.onloadedmetadata=()=>{if(at&&at<au.duration-3)au.currentTime=at};
  au.play().catch(()=>{});
  if("mediaSession" in navigator){try{navigator.mediaSession.metadata=new MediaMetadata({title:"EA Part 3 audio course · episode "+p.n,artist:"Solving Life LLC",album:"Enrolled Agent Part 3"});
    navigator.mediaSession.setActionHandler("nexttrack",()=>play(cur+1));navigator.mediaSession.setActionHandler("previoustrack",()=>play(Math.max(0,cur-1)));
    navigator.mediaSession.setActionHandler("seekbackward",()=>{au.currentTime=Math.max(0,au.currentTime-15)});navigator.mediaSession.setActionHandler("seekforward",()=>{au.currentTime+=30})}catch(_){}}
  draw()}
async function draw(){if(!el)return;const pos=ls.get();let rows="";
  for(let i=0;i<EAP3_AUDIO.length;i++){const p=EAP3_AUDIO[i],ok=await cached(p);
    rows+=`<button class="btn" data-eap="${i}" style="display:block;width:100%;text-align:left;margin:6px 0;${i===cur?"border:2px solid #0e7c66":""}">${i===cur&&au&&!au.paused?"⏸":"▶"} Episode ${p.n} · ${p.min} min${p.t?" · "+p.t:""}${ok?" · ✓ offline":""}</button>`}
  el.querySelector(".eaplist").innerHTML=rows||"<p>Audio is being prepared.</p>";
  const r=+(pos.rate||1);el.querySelectorAll("[data-earate]").forEach(b=>b.style.fontWeight=(+b.dataset.earate===r?"700":"400"))}
async function saveAll(btn){let done=0;const c=await caches.open(CN);
  for(const p of EAP3_AUDIO){btn.textContent="Saving "+(done+1)+" of "+EAP3_AUDIO.length+"…";
    if(!(await c.match(url(p)))){try{const res=await fetch(url(p),{cache:"no-cache"});if(res.ok)await c.put(url(p),res)}catch(_){btn.textContent="No connection. Try again later.";draw();return}}
    done++;draw()}
  try{const keep=new Set(EAP3_AUDIO.map(p=>new URL(url(p),location.href).href));for(const k of await c.keys())if(!keep.has(k.url))await c.delete(k)}catch(_){}
  btn.textContent="✓ All "+done+" episodes saved for offline";draw()}
function open(){if(el){el.remove();el=null}
  el=document.createElement("div");el.style.cssText="position:fixed;inset:0;z-index:9999;overflow:auto;background:var(--bg,#fff);color:inherit;padding:16px";
  const total=EAP3_AUDIO.reduce((a,p)=>a+p.min,0);
  el.innerHTML=`<div style="max-width:640px;margin:0 auto"><button class="btn" data-eapx>‹ Back</button>
  <h2 style="margin:10px 0 4px">🎧 EA Part 3 audio course</h2>
  <div class="small muted">2 hours, 8 episodes: the Part 3 points most people miss. Maya asks, you answer out loud in the pause, Nate answers, Maya explains the trap. Circular 230, representation, exams, appeals, collection and e-file rules. Keeps playing with the screen locked. Picks up where you stopped.</div>
  <button class="btn pri" data-eapsave style="margin:10px 0;width:100%;padding:14px">⬇ Save all for offline (do this on Wi-Fi)</button>
  <audio controls preload="none" style="width:100%"></audio>
  <div class="row" style="gap:6px;margin:6px 0"><span class="small">Speed:</span><button class="btn" data-earate="1">1×</button><button class="btn" data-earate="1.15">1.15×</button><button class="btn" data-earate="1.3">1.3×</button><button class="btn" data-earate="1.5">1.5×</button><button class="btn" data-easkip="-15">↺ 15s</button><button class="btn" data-easkip="30">30s ↻</button></div>
  <div class="eaplist"></div></div>`;
  document.body.appendChild(el);au=el.querySelector("audio");
  au.addEventListener("ended",()=>{if(cur+1<EAP3_AUDIO.length)play(cur+1);else draw()});
  au.addEventListener("play",draw);au.addEventListener("pause",()=>{const v=ls.get();v.i=cur;v.t=au.currentTime;ls.set(v);draw()});
  au.addEventListener("timeupdate",()=>{if(Math.round(au.currentTime)%10===0){const v=ls.get();v.i=cur;v.t=au.currentTime;ls.set(v)}});
  const v=ls.get();draw();
  if(v.i!=null&&EAP3_AUDIO[v.i]){const b=document.createElement("button");b.className="btn";b.style.cssText="width:100%;margin:4px 0";
    b.textContent="▶ Continue episode "+EAP3_AUDIO[v.i].n+" at "+fmt(v.t);b.onclick=()=>{b.remove();play(v.i,v.t)};el.querySelector("audio").before(b)}}
document.addEventListener("click",e=>{const t=e.target.closest("[data-eaaudio],[data-eap],[data-eapx],[data-eapsave],[data-earate],[data-easkip]");if(!t)return;
  if(t.hasAttribute("data-eaaudio")){e.preventDefault();open();return}
  if(!el||!el.contains(t))return;e.preventDefault();
  if(t.hasAttribute("data-eapx")){const v=ls.get();if(cur>=0){v.i=cur;v.t=au.currentTime;ls.set(v)}au.pause();if(blobUrl)URL.revokeObjectURL(blobUrl);blobUrl=null;el.remove();el=null;cur=-1;return}
  if(t.hasAttribute("data-eapsave")){saveAll(t);return}
  if(t.hasAttribute("data-earate")){const v=ls.get();v.rate=+t.dataset.earate;ls.set(v);au.playbackRate=v.rate;draw();return}
  if(t.hasAttribute("data-easkip")){au.currentTime=Math.max(0,au.currentTime+(+t.dataset.easkip));return}
  const i=+t.dataset.eap;if(i===cur&&!au.paused){au.pause()}else if(i===cur&&au.src){au.play()}else play(i)});
})();

/* big button at the top of the EA home (Parts 1-3) */
window.EA_AUDIO_BTN=`<button class="btn pri" data-eaaudio style="display:block;width:100%;text-align:left;padding:14px 16px;margin:0 0 12px;background:#F4B740;color:#0A1B33;border-color:#F4B740;font-size:1.05em"><b>🎧 NEW: EA Part 3 audio course · 2 hours</b><br><span style="font-size:.85em">8 episodes · the points most people miss · works offline, screen locked</span></button>`;
try{const RH=renderHome;renderHome=function(){const r=RH.apply(this,arguments);try{if(typeof part!=="undefined"&&[1,2,3].includes(+part)&&!(PARTS[part]||{}).bk){const v=document.getElementById("view");if(v&&!v.querySelector("[data-eaaudio]")){const d=document.createElement("div");d.innerHTML=window.EA_AUDIO_BTN;v.insertBefore(d.firstChild,v.firstChild)}}}catch(_){}return r}}catch(_){}
