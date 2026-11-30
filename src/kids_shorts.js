/* 🎬 Genius Shorts screens. Needs kids_shorts_data.js. Loaded after kids_coach.js. */
const KSH_BASE="https://solvinglifellc-site.linaskerbelis.workers.dev/media/shorts/";
function kShK(){const k=KS();k.shorts=k.shorts||{};return k.shorts}
function kShOpts(S){if(Array.isArray(S[9])&&S[9].length===3)return S[9];const o=[S[5],S[6],S[7]];let h=7;for(const c of S[0])h=(h*31+c.charCodeAt(0))>>>0;const r=h%3;const a=o.slice();if(r===1){a.reverse()}else if(r===2){a.push(a.shift())}return a}
function kShFam(S){return S[1][0]==="q"?"📚 Knowledge":S[1][0]==="h"?"🧑‍🚀 Careers & life":"🎓 Lessons"}
/* short of the day: unseen first, preferring areas in today's path or next due in the Genius Brain plan */
function kShPick(){const K=kShK();let pref=[];try{pref=(kRot().path||[]).concat(kAreaPlan(12).map(o=>o.a.id))}catch(_){}
  const rank=S=>{const s=K[S[0]]||{};const i=pref.indexOf(S[1]);return(s.ok?200:s.w?100:0)+(i<0?50:i)};return KSHORTS.slice().sort((a,b)=>rank(a)-rank(b))[0]}
function kShCard(){const K=kShK(),S=kShPick(),nw=KSHORTS.filter(x=>!(K[x[0]]||{}).w).length;if(!S)return "";
  return `<div class="kcard kshortc"><div class="kh">🎬 Genius Shorts <span class="ksmall">${nw} new of ${KSHORTS.length}</span></div>
   <button class="kshday" data-ksh="${S[0]}"><img src="${KSH_BASE}${S[0]}.jpg" alt="" loading="lazy"><span><em>Short of the day</em><b>${S[2]} ${esc(S[3])}</b><i>${kShFam(S)} · about 25 seconds · quick check = 🎟️</i></span></button>
   <button class="kbtn" data-k="shorts" style="width:100%;margin-top:8px">🎬 All Genius Shorts</button></div>`}
function kShortsView(v){const K=kShK(),done=KSHORTS.filter(x=>(K[x[0]]||{}).ok).length;
  v.innerHTML=`<div class="kids">${kToastHtml()}${kTop("🎬 Genius Shorts","home")}
   <div class="kcard"><div class="ksmall">Short anime-style fact videos. Watch one, then answer the quick check. First right answer = +1 🎟️. ${done}/${KSHORTS.length} mastered.</div></div>
   <div class="kshgrid">${KSHORTS.map(S=>{const s=K[S[0]]||{};return `<button class="kshg" data-ksh="${S[0]}"><img src="${KSH_BASE}${S[0]}.jpg" alt="" loading="lazy"><b>${S[2]} ${esc(S[3])}</b><i>${s.ok?"⭐ mastered":s.w?"👀 watched":"🆕 new"}</i></button>`}).join("")}</div></div>`}
function kShortView(v){const S=KSHORTS.find(x=>x[0]===KV.id);if(!S){KV={scr:"shorts"};return kShortsView(v)}const g=KV,K=kShK(),s=K[S[0]]||{};
  let body;
  if(g.stage==="q"||g.stage==="a"){const o=kShOpts(S);body=`<div class="kcard"><div class="kh">❓ Quick check</div><div class="kshq">${esc(S[4])}</div>
     ${o.map((x,i)=>{const right=x===S[5],picked=g.pick===i;const cls=g.stage==="a"?(right?" ok":picked?" bad":""):"";return `<button class="kshopt${cls}" data-kshq="${i}">${"ABC"[i]}. ${esc(x)}</button>`}).join("")}
     ${g.stage==="a"?`<div class="ksmall" style="margin-top:8px">${g.right?"✅ Right! "+(g.tix?"+1 🎟️ ":"")+"+10 ⚡":"Not quite. The answer is: <b>"+esc(S[5])+"</b>."}<br>${S[8].map(f=>"• "+esc(f)).join("<br>")}</div>
       <button class="kbtn green" data-k="shnext" style="width:100%;margin-top:10px">▶ Next short</button>${g.right?"":`<button class="kbtn" data-ksh="${S[0]}" style="width:100%;margin-top:8px">🔁 Watch again</button>`}`:""}</div>`}
  else body=`<button class="kbtn green" data-k="shquiz" style="width:100%;margin-top:10px">❓ I watched it: quick check</button>`;
  v.innerHTML=`<div class="kids">${kToastHtml()}${kTop(S[2]+" "+S[3],"shorts")}
   <div class="kshplay"><video id="kshv" src="${KSH_BASE}${S[0]}.mp4" poster="${KSH_BASE}${S[0]}.jpg" controls playsinline preload="metadata" ${g.stage?"":"autoplay"} onended="kShEnded()"></video></div>${body}</div>`}
function kShEnded(){const K=kShK(),S=KSHORTS.find(x=>x[0]===KV.id);if(!S||KV.scr!=="short")return;K[S[0]]=Object.assign(K[S[0]]||{},{w:1,d:kToday()});persist();if(!KV.stage){KV.stage="q";render()}}
function kShAnswer(i){const g=KV,S=KSHORTS.find(x=>x[0]===g.id);if(!S||g.stage!=="q")return;const o=kShOpts(S),ok=o[i]===S[5],K=kShK(),k=KS(),s=K[S[0]]=Object.assign(K[S[0]]||{},{w:1,d:kToday()});
  g.stage="a";g.pick=i;g.right=ok;g.tix=false;
  try{k.covr=k.covr||{};const c=k.covr[S[1]]=k.covr[S[1]]||{n:0,c:0};c.n++;if(ok)c.c++}catch(_){}
  if(ok){k.coins+=10;k.xp+=15;if(!s.ok){s.ok=1;kTix(1,"Genius Short");g.tix=true}kBeep("ok");kLine("Right! Genius!",1)}else{kBeep("no");kLine("Almost! Watch it again and you'll get it.",1)}
  if(KSHORTS.every(x=>(K[x[0]]||{}).ok)){try{kTrophy("shorts21","🎬","Shorts Master!","Answered every Genius Short right.")}catch(_){}}persist()}
(function(){
  const RK=renderKids;renderKids=function(){if(KV&&(KV.scr==="shorts"||KV.scr==="short")&&KS().setup){const v=$("#view");if(KV.scr==="shorts")kShortsView(v);else kShortView(v);try{const root=v.querySelector(".kids");if(root)root.classList.add("th-"+(KS().theme||"galaxy"))}catch(_){}try{kAfterRender()}catch(_){}return}return RK()};
  const G=kGate;kGate=function(d){if(d&&d.k==="shorts"){KV={scr:"shorts"};kBeep("click");return true}
    if(d&&d.ksh){KV={scr:"short",id:d.ksh,stage:null};kBeep("click");return true}
    if(d&&d.k==="shquiz"){KV.stage="q";const K=kShK();K[KV.id]=Object.assign(K[KV.id]||{},{w:1,d:kToday()});persist();return true}
    if(d&&d.kshq!==undefined){kShAnswer(+d.kshq);return true}
    if(d&&d.k==="shnext"){const K=kShK(),cur=KV.id,nx=KSHORTS.find(x=>x[0]!==cur&&!(K[x[0]]||{}).ok)||KSHORTS[(KSHORTS.findIndex(x=>x[0]===cur)+1)%KSHORTS.length];KV={scr:"short",id:nx[0],stage:null};return true}
    return G(d)};
  const BC=kBrainCard;kBrainCard=function(){let h=BC();try{h+=kShCard()}catch(_){}return h};
})();
(function(){const st=document.createElement("style");st.textContent=`.kshgrid{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:10px 0}.kshg{display:flex;flex-direction:column;gap:4px;background:var(--surface,#fff);border:2px solid rgba(0,0,0,.12);border-radius:16px;padding:6px;text-align:left;cursor:pointer;color:inherit;font:inherit}.kshg img{width:100%;aspect-ratio:9/16;object-fit:cover;border-radius:12px;background:#222}.kshg b{font-size:14px;line-height:1.2}.kshg i{font-size:12px;opacity:.75;font-style:normal}
.kshday{display:flex;gap:10px;align-items:center;width:100%;background:none;border:2px solid rgba(0,0,0,.12);border-radius:16px;padding:6px;text-align:left;cursor:pointer;color:inherit;font:inherit}.kshday img{width:72px;aspect-ratio:9/16;object-fit:cover;border-radius:10px;background:#222}.kshday span{display:flex;flex-direction:column;gap:2px}.kshday em{font-style:normal;font-size:12px;font-weight:700;color:#0E7C66;text-transform:uppercase;letter-spacing:.04em}.kshday i{font-style:normal;font-size:12px;opacity:.75}
.kshplay{display:flex;justify-content:center;margin:8px 0}.kshplay video{width:100%;max-width:420px;max-height:68vh;aspect-ratio:9/16;border-radius:18px;background:#000}.kshopt{display:block;width:100%;margin:6px 0;padding:14px 16px;text-align:left;font:800 18px/1.3 system-ui,sans-serif;color:#14163a;background:#fff;border:3px solid #c7cdf5;border-radius:16px;cursor:pointer;min-height:56px}.kshopt.ok{background:#16a34a;border-color:#0f7a35;color:#fff}.kshopt.bad{background:#dc2626;border-color:#a11d1d;color:#fff}.kshq{background:#fff;color:#14163a;border-radius:16px;padding:14px 16px;margin:6px 0 10px;font:800 19px/1.35 system-ui,sans-serif}`;document.head.appendChild(st)})();
