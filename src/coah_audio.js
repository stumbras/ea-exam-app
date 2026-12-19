/* ================= CO Health: car audio cram (Dec 11, 2026, Solving Life LLC) =================
   Every CO Health fact and question read aloud: question, pause to answer in your head, then the answer.
   About 15-minute parts. "Save all for offline" keeps them on the phone (Cache Storage) and plays them from a blob,
   so they work with no signal and keep playing with the screen locked. Remembers the part and spot you stopped at. */
var COAH_AUDIO=window.COAH_AUDIO||[];
(function(){
const CN="coah-audio-v2",KEY="coah_audio_pos";
const url=p=>"audio/coah/"+p.f;
const ls={get(){try{return JSON.parse(localStorage.getItem(KEY)||"{}")}catch(_){return{}}},set(v){try{localStorage.setItem(KEY,JSON.stringify(v))}catch(_){}}};
async function cached(p){try{const c=await caches.open(CN);return await c.match(url(p))}catch(_){return null}}
let el=null,au=null,cur=-1,blobUrl=null;
function fmt(s){s=Math.max(0,Math.round(s||0));return Math.floor(s/60)+":"+String(s%60).padStart(2,"0")}
async function play(i,at){const p=COAH_AUDIO[i];if(!p)return;cur=i;
  let src=url(p);if(!navigator.onLine){const r=await cached(p);if(r){try{const b=await r.blob();if(blobUrl)URL.revokeObjectURL(blobUrl);blobUrl=URL.createObjectURL(new Blob([b],{type:"audio/mpeg"}));src=blobUrl}catch(_){}}}
  au.src=src;au.playbackRate=+(ls.get().rate||1);
  au.onloadedmetadata=()=>{if(at&&at<au.duration-3)au.currentTime=at};
  au.play().catch(()=>{});
  if("mediaSession" in navigator){try{navigator.mediaSession.metadata=new MediaMetadata({title:"CO Health audio cram · part "+p.n,artist:"Solving Life LLC",album:"Colorado Accident & Health"});
    navigator.mediaSession.setActionHandler("nexttrack",()=>play(cur+1));navigator.mediaSession.setActionHandler("previoustrack",()=>play(Math.max(0,cur-1)));
    navigator.mediaSession.setActionHandler("seekbackward",()=>{au.currentTime=Math.max(0,au.currentTime-15)});navigator.mediaSession.setActionHandler("seekforward",()=>{au.currentTime+=30})}catch(_){}}
  draw()}
async function draw(){if(!el)return;const pos=ls.get();let rows="";
  for(let i=0;i<COAH_AUDIO.length;i++){const p=COAH_AUDIO[i],ok=await cached(p);
    rows+=`<button class="btn" data-ap="${i}" style="display:block;width:100%;text-align:left;margin:6px 0;${i===cur?"border:2px solid #0e7c66":""}">${i===cur&&au&&!au.paused?"⏸":"▶"} Part ${p.n} · ${p.min} min${p.t?" · "+p.t:""}${ok?" · ✓ offline":""}</button>`}
  el.querySelector(".aplist").innerHTML=rows||"<p>Audio is being prepared.</p>";
  const r=+(pos.rate||1);el.querySelectorAll("[data-rate]").forEach(b=>b.style.fontWeight=(+b.dataset.rate===r?"700":"400"))}
async function saveAll(btn){let done=0;const c=await caches.open(CN);
  for(const p of COAH_AUDIO){btn.textContent="Saving "+(done+1)+" of "+COAH_AUDIO.length+"…";
    if(!(await c.match(url(p)))){try{const res=await fetch(url(p),{cache:"no-cache"});if(res.ok)await c.put(url(p),res)}catch(_){btn.textContent="No connection. Try again later.";draw();return}}
    done++;draw()}
  try{const keep=new Set(COAH_AUDIO.map(p=>new URL(url(p),location.href).href));for(const k of await c.keys())if(!keep.has(k.url))await c.delete(k)}catch(_){}
  btn.textContent="✓ All "+done+" parts saved for offline";draw()}
function open(){try{caches.delete("coah-audio-v1")}catch(_){}if(el){el.remove();el=null}
  el=document.createElement("div");el.style.cssText="position:fixed;inset:0;z-index:9999;overflow:auto;background:var(--bg,#fff);color:inherit;padding:16px";
  const total=COAH_AUDIO.reduce((a,p)=>a+p.min,0);
  el.innerHTML=`<div style="max-width:640px;margin:0 auto"><button class="btn" data-apx>‹ Back</button>
  <h2 style="margin:10px 0 4px">🎧 Car audio cram</h2>
  <div class="small muted">Two programs, read by a professional narrator. Fast cram (parts 1 to 10): every fact, answer, why, then the answer again. Full course (parts 11 to 19): every exam topic taught start to finish, then exam-style scenarios where you pause and answer before you hear it, the numbers marathon and a final review. Quick drills (parts 20 to 35): the question, then only the correct answer, no answer choices read. Your study guide parts (36 to 38) are your own notes read aloud. Part 39 is a short Colorado-law quick drill. ${COAH_AUDIO.length} parts, about ${Math.round(total/60*10)/10} hours. Keeps playing with the screen locked. Picks up where you stopped.</div>
  <button class="btn pri" data-apsave style="margin:10px 0;width:100%;padding:14px">⬇ Save all for offline (do this on Wi-Fi)</button>
  <audio controls preload="none" style="width:100%"></audio>
  <div class="row" style="gap:6px;margin:6px 0"><span class="small">Speed:</span><button class="btn" data-rate="1">1×</button><button class="btn" data-rate="1.15">1.15×</button><button class="btn" data-rate="1.3">1.3×</button><button class="btn" data-rate="1.5">1.5×</button><button class="btn" data-skip="-15">↺ 15s</button><button class="btn" data-skip="30">30s ↻</button></div>
  <div class="aplist"></div></div>`;
  document.body.appendChild(el);au=el.querySelector("audio");
  au.addEventListener("ended",()=>{if(cur+1<COAH_AUDIO.length)play(cur+1);else draw()});
  au.addEventListener("play",draw);au.addEventListener("pause",()=>{const v=ls.get();v.i=cur;v.t=au.currentTime;ls.set(v);draw()});
  au.addEventListener("timeupdate",()=>{if(Math.round(au.currentTime)%10===0){const v=ls.get();v.i=cur;v.t=au.currentTime;ls.set(v)}});
  const v=ls.get();draw();
  if(v.i!=null&&COAH_AUDIO[v.i]){const b=document.createElement("button");b.className="btn";b.style.cssText="width:100%;margin:4px 0";
    b.textContent="▶ Continue part "+COAH_AUDIO[v.i].n+" at "+fmt(v.t);b.onclick=()=>{b.remove();play(v.i,v.t)};el.querySelector("audio").before(b)}}
document.addEventListener("click",e=>{const t=e.target.closest("[data-coaudio],[data-ap],[data-apx],[data-apsave],[data-rate],[data-skip]");if(!t)return;
  if(t.hasAttribute("data-coaudio")){e.preventDefault();open();return}
  if(!el||!el.contains(t))return;e.preventDefault();
  if(t.hasAttribute("data-apx")){const v=ls.get();if(cur>=0){v.i=cur;v.t=au.currentTime;ls.set(v)}au.pause();if(blobUrl)URL.revokeObjectURL(blobUrl);blobUrl=null;el.remove();el=null;cur=-1;return}
  if(t.hasAttribute("data-apsave")){saveAll(t);return}
  if(t.hasAttribute("data-rate")){const v=ls.get();v.rate=+t.dataset.rate;ls.set(v);au.playbackRate=v.rate;draw();return}
  if(t.hasAttribute("data-skip")){au.currentTime=Math.max(0,au.currentTime+(+t.dataset.skip));return}
  const i=+t.dataset.ap;if(i===cur&&!au.paused){au.pause()}else if(i===cur&&au.src){au.play()}else play(i)});
})();
