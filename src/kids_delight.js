/* ================= Delight + clear next step (Dec 13 2026, overnight review) =================
   From a play-through as a new player at phone (390x844) and tablet (820x1180) size:
   1) Home: the thing to do now (warm-up, then Mission Path step 1) sat about 2,500 px down, under Brain Battle and grown-up cards.
      A "Play next" card now sits right under the greeting, with the day streak as 7 dots (today glows).
   2) Right answers get a small pop (+ a combo badge at 3, 5, 10 in a row); a miss gets a gentle "try the next one" nudge.
      Visual only, works with sound off, skipped for reduced-motion users.
   3) Readability: the smallest labels on home tiles and path rows (11-12 px) go to 13 px. The grown-ups' floating
      "save progress" button shows only on the home screen, so it no longer covers answers and Next buttons in games.
   4) Offline-safe progress: every save stamps the kids profile with a time. If the main save ever fails (storage full) while the
      kids backup copy succeeded, the newer backup comes back on the next start, even when it is only a few answers ahead. */
let KDL={combo:0,last:0};
function kDlHome(){const s=KV&&KV.scr;return !s||s==="home"}
function kDlStreakDots(k){const days=k.days||{},out=[];for(let i=6;i>=0;i--){const d=kToday(-i),on=!!days[d];out.push(`<i class="kdlday${on?" on":""}${i===0?" now":""}" title="${d}"></i>`)}return out.join("")}
function kDlNext(){const k=KS();let wd=true,m=null,I=null;try{wd=!kWarmNeeded()}catch(_){}try{m=kMust();I=m&&kPathInfo(m)}catch(_){}
  if(!wd)return {ic:"🌅",t:"Brain warm-up",sub:"Step 1 of 3 · a quick start for your brain",attr:`onclick="kPlanTap(1,'now')"`};
  if(m&&I)return {ic:I.x[1]||"🧭",t:I.x[2]||"Mission step",sub:"Step 2 of 3 · Mission Path · win a round",attr:`data-k="${m}"`};
  return {ic:"🎮",t:"Your pick!",sub:"Today's plan is done. Play anything you like",attr:`data-k="gameroom"`}}
function kDlHero(){const k=KS(),n=kDlNext(),sn=(k.streak&&k.streak.n)||0;
  return `<div class="kdlhero"><button type="button" class="kdlgo" ${n.attr}><span class="kdlic">${n.ic}</span><span class="kdltx"><em>▶ Play next</em><b>${esc(n.t)}</b><small>${esc(n.sub)}</small></span></button>
   <div class="kdlstreak"><span>${sn?`🔥 <b>${sn}</b>-day streak`:"🔥 Start your streak"}</span><span class="kdldots">${kDlStreakDots(k)}</span><span class="kdlhint">${sn>=7?"Amazing week!":sn?"Play tomorrow to grow it":"Answer one question today!"}</span></div></div>`}
function kDlHook(){try{const k=KS(),v=$("#view");document.body.classList.toggle("kdlhome",!!(k.setup&&kDlHome()&&!v.querySelector(".kcert")));
  if(!k.setup||!kDlHome())return;const root=v.querySelector(".kids");if(!root||root.querySelector(".kdlhero"))return;if((k.trophyQ||[]).length)return;
  const top=root.querySelector(".ktop");if(!top)return;top.insertAdjacentHTML("afterend",kDlHero())}catch(_){}}
function kDlPop(txt,cls){try{if(window.matchMedia&&matchMedia("(prefers-reduced-motion: reduce)").matches)return;const e=document.createElement("div");e.className="kdlpop "+(cls||"");e.textContent=txt;document.body.appendChild(e);setTimeout(()=>e.remove(),1300)}catch(_){}}
function kDlAnswer(ok){try{if(!document.body.classList.contains("kidsmode"))return;const now=Date.now();if(now-KDL.last<250)return;KDL.last=now;
  if(ok){KDL.combo++;const c=KDL.combo;if(c===3||c===5||c===10||(c>10&&c%5===0))kDlPop(`🔥 ${c} in a row!`,"combo");else kDlPop(["✨ Yes!","⭐ Nice!","🚀 Great!","💎 Smart!","🎯 Got it!"][c%5],"ok")}
  else{KDL.combo=0;/* Dec 16 2026 weekly review: the same "no" sound also plays for locked doors and gates (Mission Path step 1 first,
     warm-up first, "opens at ⭐ 10", not enough tickets). There the "Try the next one!" bubble sat on top of the gate card's title and
     made no sense. Wait a moment and only nudge when no gate card or lock message came up. */
    setTimeout(()=>{try{if(document.querySelector(".kpassov"))return;const tm=(typeof kToast==="string"?kToast:"")+" "+[...document.querySelectorAll(".ktoast")].map(x=>x.textContent).join(" ");
      if(/🔒|opens (at|after)|You need \d|first[:!]|Not enough/i.test(tm))return;kDlPop("💪 Try the next one!","no")}catch(_){}},60)}}catch(_){}}
/* save stamp; the newer-backup restore itself runs in app.html right after the state loads (S is not ready yet here) */
(function(){
  try{const P=persist;persist=function(){try{if(S.kids&&S.kids.setup)S.kids._sv=Date.now()}catch(_){}return P.apply(this,arguments)}}catch(_){}
  try{const B=kBeep;kBeep=function(kind){if(kind==="ok"||kind==="yes")kDlAnswer(true);else if(kind==="no")kDlAnswer(false);return B.apply(this,arguments)}}catch(_){}
  try{const RK=renderKids;renderKids=function(){const r=RK.apply(this,arguments);kDlHook();return r}}catch(_){}
  try{document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden"&&S.kids&&S.kids.setup)try{persist()}catch(_){}})}catch(_){}
})();
(function(){const st=document.createElement("style");st.textContent=`
.kdlhero{margin:6px 0 12px}.kdlgo{display:flex;align-items:center;gap:14px;width:100%;padding:16px 18px;border:0;border-radius:22px;background:linear-gradient(135deg,#22c55e,#0ea5e9);color:#fff;text-align:left;font:inherit;cursor:pointer;box-shadow:0 6px 0 rgba(0,0,0,.25);animation:kdlbreath 2.6s ease-in-out infinite;-webkit-tap-highlight-color:transparent}
.kdlgo:active{transform:translateY(3px);box-shadow:0 3px 0 rgba(0,0,0,.25)}.kdlic{font-size:42px;line-height:1}.kdltx{display:flex;flex-direction:column;gap:2px;min-width:0}
.kdltx em{font-style:normal;font-weight:900;font-size:14px;letter-spacing:.04em;text-transform:uppercase;opacity:.95}.kdltx b{font-size:22px;line-height:1.15}.kdltx small{font-size:14px;opacity:.92}
.kdlstreak{display:flex;flex-wrap:wrap;align-items:center;gap:6px 10px;margin-top:8px;padding:8px 12px;border-radius:16px;background:rgba(255,255,255,.08);font-size:15px}
.kdldots{display:inline-flex;gap:5px}.kdlday{width:14px;height:14px;border-radius:50%;background:rgba(255,255,255,.18)}.kdlday.on{background:#ff9f1c}.kdlday.now{outline:2px solid #ffd23f;outline-offset:1px}.kdlhint{font-size:13px;opacity:.8}
@keyframes kdlbreath{0%,100%{filter:brightness(1)}50%{filter:brightness(1.12)}}
.kdlpop{position:fixed;left:50%;top:38%;z-index:9999;transform:translate(-50%,0);padding:10px 18px;border-radius:999px;font:900 22px system-ui,sans-serif;color:#14163a;background:#ffd23f;box-shadow:0 6px 20px rgba(0,0,0,.35);pointer-events:none;animation:kdlpop 1.2s ease-out forwards}
.kdlpop.combo{background:linear-gradient(135deg,#ff9f1c,#ff4d6d);color:#fff;font-size:26px}.kdlpop.no{background:#e0e7ff;color:#14163a;font-size:18px}
@keyframes kdlpop{0%{opacity:0;transform:translate(-50%,20px) scale(.7)}18%{opacity:1;transform:translate(-50%,0) scale(1.08)}30%{transform:translate(-50%,0) scale(1)}80%{opacity:1}100%{opacity:0;transform:translate(-50%,-40px) scale(1)}}
@media (prefers-reduced-motion:reduce){.kdlgo{animation:none}}
.kids .kpathb em,.kids .kplan span,.kids .kgr,.kids .knew,.kids .krwcard i{font-size:13px}
body.kidsmode:not(.kdlhome) #cskid{display:none!important}`;document.head.appendChild(st)})();
