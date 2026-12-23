/* 🎬 Genius Shorts screens. Needs kids_shorts_data.js. Loaded after kids_coach.js. */
const KSH_BASE="https://www.solvinglifellc.com/media/shorts/";
function kShK(){const k=KS();k.shorts=k.shorts||{};return k.shorts}
function kShOpts(S){if(Array.isArray(S[9])&&S[9].length===3)return S[9];const o=[S[5],S[6],S[7]];let h=7;for(const c of S[0])h=(h*31+c.charCodeAt(0))>>>0;const r=h%3;const a=o.slice();if(r===1){a.reverse()}else if(r===2){a.push(a.shift())}return a}
function kShGrLine(S,g){const b=kShBand(S);if(!b)return "";const ok=g.stage==="a"&&g.right;return `<div class="kshgr${ok?" ok":""}"><b>🎓 ${kGrRange(b)}</b><span>${ok?`✅ You just answered a ${esc(kGrRangePlain(b))} question!`:`Grade level: ${esc(kGrRangeLong(b))} (estimate)`}</span></div>`}
function kShFam(S){return S[1][0]==="q"?"📚 Knowledge":S[1][0]==="h"?"🧑‍🚀 Careers & life":"🎓 Lessons"}
/* short of the day: unseen first, preferring areas in today's path or next due in the Genius Brain plan */
function kShPick(){const K=kShK();let pref=[];try{pref=(kRot().path||[]).concat(kAreaPlan(12).map(o=>o.a.id))}catch(_){}
  const rank=S=>{const s=K[S[0]]||{};const i=pref.indexOf(S[1]);return(s.ok?200:s.w?100:0)+(i<0?50:i)};return KSHORTS.slice().sort((a,b)=>rank(a)-rank(b))[0]}
function kShCard(){const K=kShK(),S=kShPick(),nw=KSHORTS.filter(x=>!(K[x[0]]||{}).w).length;if(!S)return "";
  return `<div class="kcard kshortc"><div class="kh">🎬 Genius Shorts <span class="ksmall">${nw} new of ${KSHORTS.length}</span></div>
   <button class="kshday" data-ksh="${S[0]}"><img src="${KSH_BASE}${S[0]}.jpg" alt="" loading="lazy"><span><em>Short of the day</em><b>${S[2]} ${esc(S[3])}</b><i>${kShFam(S)} · 🎓 ${kGrRange(kShBand(S))} · quick check = 🎟️</i></span></button>
   <button class="kbtn" data-k="shorts" style="width:100%;margin-top:8px">🎬 All Genius Shorts</button></div>`}
function kShortsView(v){const K=kShK(),done=KSHORTS.filter(x=>(K[x[0]]||{}).ok).length;
  v.innerHTML=`<div class="kids">${kToastHtml()}${kTop("🎬 Genius Shorts","home")}
   <div class="kcard"><div class="ksmall">Short anime-style fact videos. Watch one, then answer the quick check. First right answer = +1 🎟️. ${done}/${KSHORTS.length} mastered.</div></div>
   <div class="kshchips">${[["all","All"],["q","📚 Knowledge"],["h","🧑‍🚀 Careers & life"],["l","🎓 Lessons"],["j","🔬 Labs"]].map(([f,n])=>`<button class="kshchip${(KV.f||"all")===f?" on":""}" data-kshf="${f}">${n}</button>`).join("")}</div><div class="kshgrid">${KSHORTS.filter(S=>!KV.f||KV.f==="all"||S[1][0]===KV.f).map(S=>{const s=K[S[0]]||{};return `<button class="kshg" data-ksh="${S[0]}"><img src="${KSH_BASE}${S[0]}.jpg" alt="" loading="lazy"><b>${S[2]} ${esc(S[3])}</b><i>${s.ok?"⭐ mastered":s.w?"👀 watched":"🆕 new"} · 🎓 ${kGrRange(kShBand(S))}</i></button>`}).join("")}</div></div>`}
function kShSrc(S,live){return KSH_BASE+S[0]+".mp4"+(live?"?live=1":"")}
function kShOpen(id){KV={scr:"short",id,stage:null,live:0,err:"",needTap:0,ended:0};kBeep("click")}
function kShErrHtml(){const g=KV,off=!navigator.onLine;return `<div class="kcard ksherr" id="ksherr"><div class="kh">⚠️ This Short did not play</div>
  <div class="ksmall">${off?"No internet, and this Short may not be saved on this phone yet.":(g.err||"The video stalled or the phone blocked autoplay.")} Tap Retry, or stream a fresh copy that skips the saved cache.</div>
  <button class="kbtn green" data-k="shretry" style="width:100%;margin-top:8px">🔁 Retry</button>
  <button class="kbtn" data-k="shlive" style="width:100%;margin-top:8px">📡 Stream live (skip cache)</button>
  <button class="kbtn ghost" data-k="shclear" style="width:100%;margin-top:8px">🧹 Clear this Short's saved copy</button></div>`}
function kShortView(v){const S=KSHORTS.find(x=>x[0]===KV.id);if(!S){KV={scr:"shorts"};return kShortsView(v)}const g=KV,K=kShK(),s=K[S[0]]||{};
  const keep=document.getElementById("kshv"),same=keep&&keep.dataset.id===S[0]&&keep.dataset.live===String(g.live||0)&&document.body.contains(keep);
  const held=same?keep.closest(".kshplay"):null;if(held)held.remove();
  let body;
  if(g.stage==="q"||g.stage==="a"){const o=kShOpts(S);body=`<div class="kcard"><div class="kh">❓ Quick check</div><div class="kshq">${esc(S[4])}</div>
     ${o.map((x,i)=>{const right=x===S[5],picked=g.pick===i;const cls=g.stage==="a"?(right?" ok":picked?" bad":""):"";return `<button class="kshopt${cls}" data-kshq="${i}">${"ABC"[i]}. ${esc(x)}</button>`}).join("")}
     ${g.stage==="a"?`<div class="ksmall" style="margin-top:8px">${g.pred!=null?(kShOpts(S)[g.pred]===S[5]?(g.paid?"🔮 Your guess during the video was right too! +5 ⚡<br>":"🔮 Your guess during the video was right too!<br>"):"🔮 Your guess during the video was "+esc(kShOpts(S)[g.pred])+". Now you know!<br>"):""}${g.right?(g.paid?"✅ Right! "+(g.tix?"+1 🎟️ ":"")+"+10 ⚡":"✅ Right! Already mastered, so no extra points."):"Not quite. The answer is: <b>"+esc(S[5])+"</b>."}<br>${S[8].map(f=>"• "+esc(f)).join("<br>")}</div>
       ${g.ret&&g.right?`<button class="kbtn green" data-k="shret" style="width:100%;margin-top:10px">◀ Back to what I was doing</button>`:""}<button class="kbtn${g.ret&&g.right?"":" green"}" data-k="shnext" style="width:100%;margin-top:10px">▶ Next short</button>${g.right?"":`<button class="kbtn" data-ksh="${S[0]}" style="width:100%;margin-top:8px">🔁 Watch again</button>`}`:""}</div>`}
  else body=`<button class="kbtn green" data-k="shquiz" style="width:100%;margin-top:10px">❓ I watched it: quick check</button>`;
  if(same&&held){v.innerHTML=`<div class="kids">${kToastHtml()}${kTop(S[2]+" "+S[3],g.ret?"shret":"shorts")}<div class="kshplay" id="kshhold"></div>${kShGrLine(S,g)}${g.err||g.needTap?kShErrHtml():""}${body}</div>`;
    const hold=document.getElementById("kshhold");if(hold)hold.replaceWith(held);return}
  v.innerHTML=`<div class="kids">${kToastHtml()}${kTop(S[2]+" "+S[3],g.ret?"shret":"shorts")}
   <div class="kshplay"><video id="kshv" data-id="${S[0]}" data-live="${g.live||0}" src="${kShSrc(S,g.live)}" poster="${KSH_BASE}${S[0]}.jpg" controls playsinline webkit-playsinline preload="metadata" ${g.stage||g.ended?"":"autoplay"}></video>
   <button class="kshbigplay" data-k="shplay" type="button">▶ Tap to play</button></div>${kShGrLine(S,g)}${g.err?kShErrHtml():""}${body}</div>`}
/* interactive pause: just before the answer is revealed, the video stops and asks the child to predict (no penalty), then plays on */
function kShPzHook(){const S=KSHORTS.find(x=>x[0]===KV.id),v=document.getElementById("kshv");if(!S||!v||!S[11]||KV.stage)return;const pz=S[11];
  v.addEventListener("timeupdate",()=>{if(KV.scr!=="short"||KV.pzDone||v.currentTime<pz)return;KV.pzDone=true;v.pause();kShPzShow(S,v)})}
function kShPzShow(S,v){document.querySelectorAll(".kshpz").forEach(x=>x.remove());const o=kShOpts(S),el=document.createElement("div");el.className="kcard kshpz";
  const draw=()=>{el.innerHTML=KV.pred==null?`<div class="kh">🤔 Your turn! What do you think?</div><div class="ksmall" style="margin:2px 0 8px">Guess before the video tells you. No wrong guesses here.</div><div class="kshq">${esc(S[4])}</div>${o.map((x,i)=>`<button class="kshopt" data-pz="${i}">${"ABC"[i]}. ${esc(x)}</button>`).join("")}`
    :`<div class="kh">🔒 Locked in: ${"ABC"[KV.pred]}. ${esc(o[KV.pred])}</div><button class="kbtn green" data-pz="go" style="width:100%;margin-top:8px">▶ Let's find out!</button>`};
  draw();el.addEventListener("click",e=>{const b=e.target.closest("[data-pz]");if(!b)return;e.stopPropagation();e.preventDefault();
    if(b.dataset.pz==="go"){el.remove();v.play().catch(()=>{});return}KV.pred=+b.dataset.pz;kBeep("click");draw()});
  const pl=document.querySelector(".kshplay");(pl||v).after(el);el.scrollIntoView({block:"nearest",behavior:"smooth"})}
function kShEnded(){const K=kShK(),S=KSHORTS.find(x=>x[0]===KV.id);if(!S||KV.scr!=="short")return;K[S[0]]=Object.assign(K[S[0]]||{},{w:1,d:kToday()});persist();KV.ended=1;if(!KV.stage){KV.stage="q";KV.ansLock=0;render()}}
function kShBindVideo(){const v=document.getElementById("kshv");if(!v||v.dataset.bound)return;v.dataset.bound="1";
  v.setAttribute("playsinline","");v.setAttribute("webkit-playsinline","");v.playsInline=true;
  const fail=msg=>{KV.err=msg||"The video could not load.";KV.needTap=1;try{render()}catch(_){}};
  v.addEventListener("ended",kShEnded);
  v.addEventListener("error",()=>fail(navigator.onLine?"The video failed to load.":"No internet, and this Short isn't saved yet."));
  v.addEventListener("stalled",()=>{if(v.readyState<2)fail("The video stalled.")});
  v.addEventListener("playing",()=>{KV.needTap=0;KV.err="";const b=document.querySelector(".kshplay .kshbigplay");if(b)b.hidden=true});
  v.addEventListener("loadeddata",()=>{const b=document.querySelector(".kshplay .kshbigplay");if(b&&!v.paused)b.hidden=true});
  const tryPlay=()=>{const p=v.play();if(p&&p.catch)p.catch(()=>{KV.needTap=1;const b=document.querySelector(".kshplay .kshbigplay");if(b)b.hidden=false})};
  if(!KV.stage&&!KV.ended)tryPlay();
  setTimeout(()=>{if(KV.scr==="short"&&v.readyState<1&&!KV.stage)fail("The video is taking too long to start.")},8000)}
async function kShClearCache(){try{const S=KSHORTS.find(x=>x[0]===KV.id);if(!S||!("caches" in window))return;const c=await caches.open(typeof KOFF_CACHE!=="undefined"?KOFF_CACHE:"kids-shorts-v2");await c.delete(KSH_BASE+S[0]+".mp4");await c.delete(KSH_BASE+S[0]+".jpg")}catch(_){}}
function kShAnswer(i){const g=KV,S=KSHORTS.find(x=>x[0]===g.id);if(!S||g.stage!=="q"||g.ansLock)return;g.ansLock=1;const o=kShOpts(S),ok=o[i]===S[5],K=kShK(),k=KS(),s=K[S[0]]=Object.assign(K[S[0]]||{},{w:1,d:kToday()});
  g.stage="a";g.pick=i;g.right=ok;g.tix=false;g.paid=false;
  try{k.covr=k.covr||{};const c=k.covr[S[1]]=k.covr[S[1]]||{n:0,c:0};c.n++;if(ok)c.c++}catch(_){}
  if(ok){if(!s.ok){k.coins+=10+(g.pred!=null&&o[g.pred]===S[5]?5:0);k.xp+=15;s.ok=1;kTix(1,"Genius Short");g.tix=true;g.paid=true}kBeep("ok");kLine(g.paid?"Right! Genius!":"Right! You already mastered this short.",1)}else{kBeep("no");kLine("Almost! Watch it again and you'll get it.",1)}
  if(KSHORTS.every(x=>(K[x[0]]||{}).ok)){try{kTrophy("shorts21","🎬","Shorts Master!","Answered every Genius Short right.")}catch(_){}}persist()}
(function(){
  const RK=renderKids;renderKids=function(){if(KV&&(KV.scr==="shorts"||KV.scr==="short")&&KS().setup){const v=$("#view");if(KV.scr==="shorts")kShortsView(v);else{kShortView(v);try{kShBindVideo()}catch(_){}try{kShPzHook()}catch(_){}}try{const root=v.querySelector(".kids");if(root)root.classList.add("th-"+(KS().theme||"galaxy"))}catch(_){}try{kAfterRender()}catch(_){}return}return RK()};
  const G=kGate;kGate=function(d){if(d&&d.k==="shorts"){KV={scr:"shorts"};kBeep("click");return true}
    if(d&&d.ksh){kShOpen(d.ksh);return true}
    if(d&&d.k==="shplay"){const v=document.getElementById("kshv");KV.needTap=0;KV.err="";if(v){const p=v.play();if(p&&p.catch)p.catch(()=>{KV.needTap=1;KV.err="The phone blocked playback. Tap play again."})}return true}
    if(d&&d.k==="shretry"){KV.err="";KV.needTap=0;KV.ended=0;KV.stage=null;const old=document.getElementById("kshv");if(old)old.removeAttribute("id");return true}
    if(d&&d.k==="shlive"){KV.live=1;KV.err="";KV.needTap=0;KV.ended=0;KV.stage=null;const old=document.getElementById("kshv");if(old)old.removeAttribute("id");return true}
    if(d&&d.k==="shclear"){kShClearCache().then(()=>{KV.live=1;KV.err="";KV.needTap=0;KV.ended=0;KV.stage=null;const old=document.getElementById("kshv");if(old)old.removeAttribute("id");try{render()}catch(_){}});return true}
    if(d&&d.k==="shquiz"){KV.stage="q";KV.ansLock=0;const K=kShK();K[KV.id]=Object.assign(K[KV.id]||{},{w:1,d:kToday()});persist();return true}
    if(d&&d.kshq!==undefined){kShAnswer(+d.kshq);return true}
    if(d&&d.k==="shnext"){const K=kShK(),cur=KV.id,nx=KSHORTS.find(x=>x[0]!==cur&&!(K[x[0]]||{}).ok)||KSHORTS[(KSHORTS.findIndex(x=>x[0]===cur)+1)%KSHORTS.length];KV={scr:"short",id:nx[0],stage:null,ret:KV.ret,live:0};return true}
    return G(d)};
  const BC=kGeniusCard;kGeniusCard=function(){let h=BC();try{h+=kShCard()}catch(_){}return h};
})();
(function(){const st=document.createElement("style");st.textContent=`.kshgrid{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:10px 0}.kshg{display:flex;flex-direction:column;gap:4px;background:#fff;border:2px solid rgba(0,0,0,.12);border-radius:16px;padding:6px;text-align:left;cursor:pointer;color:#14163a;font:inherit}.kshg img{width:100%;aspect-ratio:9/16;object-fit:cover;border-radius:12px;background:#222}.kshg b{font-size:14px;line-height:1.2}.kshg i{font-size:12px;opacity:.75;font-style:normal}
.kshday{display:flex;gap:10px;align-items:center;width:100%;background:none;border:2px solid rgba(0,0,0,.12);border-radius:16px;padding:6px;text-align:left;cursor:pointer;color:inherit;font:inherit}.kshday img{width:72px;aspect-ratio:9/16;object-fit:cover;border-radius:10px;background:#222}.kshday span{display:flex;flex-direction:column;gap:2px}.kshday em{font-style:normal;font-size:12px;font-weight:700;color:#0E7C66;text-transform:uppercase;letter-spacing:.04em}.kshday i{font-style:normal;font-size:12px;opacity:.75}
.kshctx{display:flex;gap:10px;align-items:center;width:100%;margin:8px 0;background:linear-gradient(135deg,#fff7d6,#ffe1f0);border:3px solid #14163a;border-radius:18px;padding:8px;text-align:left;cursor:pointer;color:#14163a;font:inherit}.kshctx img{width:54px;aspect-ratio:9/16;object-fit:cover;border-radius:10px;background:#222}.kshctx span{display:flex;flex-direction:column;gap:2px}.kshctx em{font-style:normal;font-size:12px;font-weight:800;color:#b45309}.kshctx b{font-size:16px}.kshctx i{font-style:normal;font-size:12px;opacity:.75}.kshchips{display:flex;gap:6px;flex-wrap:wrap;margin:8px 0}.kshchip{border:2px solid rgba(255,255,255,.4);background:rgba(255,255,255,.12);color:inherit;border-radius:999px;padding:6px 12px;font:700 14px system-ui;cursor:pointer}.kshchip.on{background:#fff;color:#14163a}
.kshplay{display:flex;flex-direction:column;align-items:center;margin:8px 0;position:relative;z-index:2}.kshplay video{width:100%;max-width:420px;max-height:68vh;aspect-ratio:9/16;border-radius:18px;background:#000}.kshg,.kshday,.kshortc,.kshctx{position:relative;z-index:2;touch-action:manipulation;-webkit-tap-highlight-color:rgba(0,0,0,.08)}.kshg img,.kshday img,.kshctx img{pointer-events:none}.kshbigplay{display:block;width:100%;max-width:420px;margin-top:8px;min-height:56px;border:0;border-radius:16px;background:#16a34a;color:#fff;font:900 20px system-ui;cursor:pointer}.ksherr{border:3px solid #b45309;background:#fff7ed;color:#14163a}.kshopt{display:block;width:100%;margin:6px 0;padding:14px 16px;text-align:left;font:800 18px/1.3 system-ui,sans-serif;color:#14163a;background:#fff;border:3px solid #c7cdf5;border-radius:16px;cursor:pointer;min-height:56px}.kshopt.ok{background:#16a34a;border-color:#0f7a35;color:#fff}.kshopt.bad{background:#dc2626;border-color:#a11d1d;color:#fff}.kshq{background:#fff;color:#14163a;border-radius:16px;padding:14px 16px;margin:6px 0 10px;font:800 19px/1.35 system-ui,sans-serif}`;document.head.appendChild(st)})();
/* ---------- Shorts mixed into learning (Nov 30 2026, owner: "100 videos ... mixed in with other learning") ----------
   Each short belongs to a learning area. Wherever that area is being studied, a "Watch the short" card appears:
   quiz-show topic screens (before and after a round), Learning Center tracks, career labs, terminal and desktop labs.
   After a round with mistakes, the coach line also points to the short. Opening a short from there remembers where the
   child came from, so Back (and the button after the quick check) returns to the same lesson or quiz. */
function kShFor(area){return KSHORTS.filter(S=>S[1]===area)}
function kShAreaNow(){const g=KV||{};
  if(g.scr==="show"&&g.cat&&g.stage!=="play"&&g.stage!=="launch"){return (typeof KHERO!=="undefined"&&KHERO.some(H=>H[0]===g.cat))?"h:"+g.cat:"q:"+g.cat}
  if(g.scr==="learn"&&g.ltr&&!g.les)return "l:"+g.ltr;
  const M={term:"h:cli",circ:"j:circ",cyber:"l:cyber",court:"l:logic",biz:"h:biz",body:"h:musc",hosp:"h:doc",jobs:"h:biz",gui:(g.gos==="mint"?"h:osl":"h:osw"),pschool:"l:pilot",fly:"l:pilot"};
  return M[g.scr]||null}
function kShCtxCard(){const a=kShAreaNow();if(!a)return "";const L=kShFor(a);if(!L.length)return "";const K=kShK();
  const S=L.find(x=>!(K[x[0]]||{}).ok)||L[0],s=K[S[0]]||{};
  return `<button class="kshctx" data-ksh="${S[0]}"><img src="${KSH_BASE}${S[0]}.jpg" alt="" loading="lazy"><span><em>🎬 Genius Short${L.length>1?` · ${L.length} on this topic`:""}</em><b>${S[2]} ${esc(S[3])}</b><i>${s.ok?"⭐ mastered · watch again":"about 30 seconds · quick check = 🎟️"}</i></span></button>`}
(function(){
  const RK2=renderKids;renderKids=function(){const out=RK2.apply(this,arguments);
    try{if(KV&&KV.scr!=="short"&&KV.scr!=="shorts"){const host=document.querySelector("#view .kids");if(host&&!host.querySelector(".kshctx")){const h=kShCtxCard();if(h){const d=document.createElement("div");d.innerHTML=h;const t=host.querySelector(".kwarmtop")||host.querySelector(".ktop");t?t.after(d.firstChild):host.prepend(d.firstChild)}}}}catch(_){}
    return out};
  const G2=kGate;kGate=function(d){
    if(d&&d.ksh&&KV&&KV.scr!=="short"&&KV.scr!=="shorts"){const ret=Object.assign({},KV);KV={scr:"short",id:d.ksh,stage:null,ret,live:0,err:"",needTap:0,ended:0};kBeep("click");return true}
    if(d&&d.ksh&&KV&&KV.scr==="short"&&KV.ret){KV={scr:"short",id:d.ksh,stage:null,ret:KV.ret,live:0,err:"",needTap:0,ended:0};return true}
    if(d&&d.k==="shret"){KV=(KV&&KV.ret)?KV.ret:{scr:"shorts"};return true}
    if(d&&d.kshf!==undefined){KV={scr:"shorts",f:d.kshf};return true}
    return G2(d)};
  if(typeof kCoachRound==="function"){const CR=kCoachRound;kCoachRound=function(){let r=CR.apply(this,arguments);try{const g=KV;if(g&&g.scr==="show"&&(g.miss||0)>0){const a=(typeof KHERO!=="undefined"&&KHERO.some(H=>H[0]===g.cat))?"h:"+g.cat:"q:"+g.cat,L=kShFor(a);if(L.length)r=(r?r+" ":"")+`🎬 Missed some? The short "${L[0][3]}" explains it in 30 seconds.`}}catch(_){}return r}}
})();
