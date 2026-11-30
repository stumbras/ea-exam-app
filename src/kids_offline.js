/* ================= Kids videos offline =================
   The service worker (sw.src.js, cache "kids-shorts-v1") saves every Genius Short and Reward reel a child watches,
   and plays saved copies with byte ranges when there is no internet. Here: the Shorts screen shows how many are saved,
   a "Save all for offline" button (with progress and Stop), a ✅ offline mark on saved cards, and a clear note when an
   unsaved video is opened offline. Sizes are averages of the real files (Nov 30, 2026): Short ≈ 3.5 MB, reel ≈ 5.3 MB. */
const KOFF_CACHE="kids-shorts-v1",KOFF_SH_MB=3.5,KOFF_RW_MB=5.3;
let kOffRun=null;
function kOffUrls(){const u=[];for(const S of KSHORTS)u.push([KSH_BASE+S[0]+".mp4",KSH_BASE+S[0]+".jpg","s"]);
  if(typeof KREWARDS!=="undefined")for(const R of KREWARDS)u.push([KRW_BASE+R[0]+".mp4",KRW_BASE+R[0]+".jpg","r"]);return u}
async function kOffSaved(){try{if(!("caches" in window))return null;const c=await caches.open(KOFF_CACHE);return new Set((await c.keys()).map(r=>r.url.split(/[?#]/)[0]))}catch(_){return null}}
async function kOffFill(){const el=document.getElementById("koff");if(!el)return;
  if(!("caches" in window)||!navigator.serviceWorker){el.innerHTML=`<div class="kh">📴 Offline videos</div><div class="ksmall">This browser can't save videos. Open the app in Safari (iPhone) or Chrome (Android).</div>`;return}
  const saved=await kOffSaved()||new Set(),U=kOffUrls(),sh=U.filter(x=>x[2]==="s"),rw=U.filter(x=>x[2]==="r");
  const sN=sh.filter(x=>saved.has(x[0])).length,rN=rw.filter(x=>saved.has(x[0])).length,leftMB=Math.round((sh.length-sN)*KOFF_SH_MB+(rw.length-rN)*KOFF_RW_MB);
  const all=sN===sh.length&&rN===rw.length,run=kOffRun&&!kOffRun.done;
  el.innerHTML=`<div class="kh">📴 Offline videos <span class="ksmall">${sN} of ${sh.length} Shorts${rw.length?` · ${rN} of ${rw.length} reels`:""} saved on this phone</span></div>
   <div class="kbar sm"><i style="width:${Math.round((sN+rN)/Math.max(1,U.length)*100)}%"></i></div>
   ${run?`<div class="ksmall" style="margin:6px 0">💾 Saving… ${kOffRun.n} of ${kOffRun.total}. Keep this screen open.</div><button class="kbtn" style="width:100%" onclick="kOffStop()">⏹ Stop</button>`
   :all?`<div class="ksmall" style="margin-top:6px">✅ Every video works without internet.</div>`
   :`<div class="ksmall" style="margin:6px 0">Shorts you watch save automatically. Save the rest now to watch them with no internet (about ${leftMB} MB; use Wi-Fi).</div><button class="kbtn green" style="width:100%" onclick="kOffSave()">💾 Save all for offline</button>`}
   ${kOffRun&&kOffRun.msg?`<div class="ksmall" style="margin-top:6px">${esc(kOffRun.msg)}</div>`:""}`}
async function kOffMark(){const saved=await kOffSaved();if(!saved)return;document.querySelectorAll(".kshg[data-ksh]").forEach(b=>{const id=b.dataset.ksh;if(saved.has(KSH_BASE+id+".mp4")&&!b.querySelector(".koffm")){const i=b.querySelector("i");if(i)i.insertAdjacentHTML("beforeend",' <span class="koffm">· ✅ offline</span>')}})}
function kOffStop(){if(kOffRun)kOffRun.stop=true}
async function kOffSave(){if(kOffRun&&!kOffRun.done)return;try{if(navigator.storage&&navigator.storage.persist)await navigator.storage.persist()}catch(_){}
  const c=await caches.open(KOFF_CACHE),saved=await kOffSaved()||new Set(),todo=[];for(const x of kOffUrls()){if(!saved.has(x[0]))todo.push(x[0]);if(!saved.has(x[1]))todo.push(x[1])}
  kOffRun={n:0,total:todo.length,stop:false,done:false,msg:""};kOffFill();
  for(const url of todo){if(kOffRun.stop){kOffRun.msg="Stopped. Tap Save all again to continue.";break}
    try{const res=await fetch(url,{mode:"cors"});if(!res.ok)throw new Error("HTTP "+res.status);await c.put(url,res)}
    catch(e){kOffRun.msg=/quota/i.test(String(e&&(e.name||e.message)))?"The phone is out of storage space. Free some space, then tap Save all again.":navigator.onLine?"Some videos could not be saved. Tap Save all again later.":"No internet. Connect to Wi-Fi, then tap Save all again.";break}
    kOffRun.n++;if(kOffRun.n%4===0||kOffRun.n===kOffRun.total){kOffFill();kOffMark()}}
  kOffRun.done=true;if(!kOffRun.msg&&kOffRun.n===kOffRun.total){kOffRun.msg="";try{kT("✅ All videos saved. They work with no internet now!")}catch(_){}}kOffFill();kOffMark()}
/* hooks: Shorts screen gets the offline card and marks; a video that is not saved shows a clear note when offline */
(function(){const V=kShortsView;kShortsView=function(v){V(v);try{const first=v.querySelector(".kids .kcard");if(first){const d=document.createElement("div");d.className="kcard koff";d.id="koff";d.innerHTML='<div class="kh">📴 Offline videos</div><div class="ksmall">Checking…</div>';first.after(d)}kOffFill();kOffMark()}catch(_){}};
  const W=kShortView;kShortView=function(v){W(v);try{const vid=document.getElementById("kshv");if(vid)vid.addEventListener("error",()=>{if(navigator.onLine)return;const p=vid.closest(".kshplay");if(p&&!p.querySelector(".koffn")){p.insertAdjacentHTML("afterend",'<div class="kcard koffn">📴 No internet, and this Short isn\'t saved on this phone yet. Watch it once with internet, or use "Save all for offline" on the Shorts screen.</div>')}})}catch(_){}}})();
(function(){const st=document.createElement("style");st.textContent=`.koffm{color:#1f8a4c;font-weight:800}.koffn{font-weight:700}`;document.head.appendChild(st)})();
