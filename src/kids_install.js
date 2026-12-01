/* ================= Kids: "put it on your phone" guide + leaderboard =================
   1) Install guide: the first time the kids app opens in a browser (not yet installed), a card on the home screen
      shows the steps for this device (iPhone/iPad Safari, Android Chrome, computer). One tap installs where the
      browser allows it (beforeinstallprompt). "Later" hides it for 3 days; "Don't show again" hides it for good.
      It never shows inside the installed app.
   2) Leaderboard (owner: visible once at least 5 kids play; top 10 once 10 play). Privacy: no names. Each device
      gets a random id and a hero nickname made from two fixed word lists (the server builds it, so no free text).
      Only nickname, avatar emoji, XP and estimated grade are sent. A child or parent can switch it off. */
const KIN_K="kidsInstall";
function kInSt(){try{return JSON.parse(localStorage.getItem(KIN_K)||"{}")}catch(_){return{}}}
function kInSet(o){try{localStorage.setItem(KIN_K,JSON.stringify(Object.assign(kInSt(),o)))}catch(_){}}
function kInInstalled(){try{return matchMedia("(display-mode: standalone)").matches||navigator.standalone===true}catch(_){return false}}
function kInDev(){const u=navigator.userAgent||"";if(/iPhone|iPad|iPod/.test(u)||(/Macintosh/.test(u)&&navigator.maxTouchPoints>1))return /CriOS|FxiOS|EdgiOS|GSA\/|FBAN|FBAV|Instagram|Line\/|musical_ly|TikTok|Messenger|Snapchat/.test(u)?"ios-other":"ios";if(/Android/.test(u))return "android";return "pc"}
function kInGuest(){try{return kInInstalled()&&(sessionStorage.getItem("slLaunch")||"kids")!=="kids"}catch(_){return false}}
function kInOwnCard(){const s=kInSt();if(s.ownNever||(s.ownLater&&Date.now()-s.ownLater<3*864e5))return "";const d=kInDev(),U="https://study.solvinglifewith.com/kids/";
  const go=d==="ios"||d==="ios-other"?`<a class="kbtn green" style="display:block;text-align:center;text-decoration:none;margin-bottom:8px" href="x-safari-${U}">🧭 Open in Safari</a>`:d==="android"?`<a class="kbtn green" style="display:block;text-align:center;text-decoration:none;margin-bottom:8px" href="intent://study.solvinglifewith.com/kids/#Intent;scheme=https;package=com.android.chrome;end">🌐 Open in Chrome</a>`:"";
  const steps=d==="android"?["Tap the green button (it opens Chrome)","Tap <b>⋮</b>, then <b>Install app</b>","Now you have two icons: 🧠 for kids, 📚 for grown-ups"]:["Tap the green button (it opens Safari)","Tap <b>Share</b> <span class=\"kink\">⬆️</span>, then <b>Add to Home Screen</b>, then <b>Add</b>","Now you have two icons: 🧠 for kids, 📚 for grown-ups"];
  return `<div class="kcard kinst" id="kinst"><div class="kh">🧠 Give Becoming Genius its own icon</div><div class="ksmall" style="margin-bottom:6px">You opened it inside the study app. Kids can have their own app, and the study app stays as it is.</div>${go}
   <ol class="kinol">${steps.map(x=>`<li>${x}</li>`).join("")}</ol><div class="ksmall" style="margin:4px 0 6px">No green button working? Copy this link into ${d==="android"?"Chrome":"Safari"}: <b>study.solvinglifewith.com/kids</b> <button class="kbtn ghost" style="padding:3px 10px" onclick="try{navigator.clipboard.writeText('${U}');this.textContent='Copied!'}catch(_){}">Copy</button></div>
   <div class="kinrow"><button class="kbtn ghost" onclick="kInSet({ownLater:Date.now()});document.getElementById('kinst').remove()">Later</button><button class="kbtn ghost" onclick="kInSet({ownNever:1});document.getElementById('kinst').remove()">Don't show again</button></div></div>`}
function kInShow(){if(kInInstalled())return false;const s=kInSt();if(s.never)return false;if(s.later&&Date.now()-s.later<3*864e5)return false;return true}
function kInCard(){if(kInGuest())return kInOwnCard();if(!kInShow())return "";const d=kInDev(),bip=!!window.__bip;
  const steps=d==="ios"?["Tap the <b>Share</b> button <span class=\"kink\">⬆️</span> at the bottom of Safari","Scroll down and tap <b>Add to Home Screen</b> <span class=\"kink\">➕</span>","Tap <b>Add</b>. The 🧠 icon appears on your home screen!"]
   :d==="ios-other"?["Tap the green button to open this page in <b>Safari</b>","In Safari tap <b>Share</b> <span class=\"kink\">⬆️</span>, then <b>Add to Home Screen</b>","Tap <b>Add</b>. The 🧠 icon appears on your home screen!"]
   :d==="android"?["Tap the <b>⋮</b> menu at the top right of Chrome","Tap <b>Install app</b> (or <b>Add to Home screen</b>)","Tap <b>Install</b>. The 🧠 icon appears with your apps!"]
   :["Click the <b>install icon</b> at the right end of the address bar (Chrome or Edge)","Or open the <b>⋮</b> menu and choose <b>Install Becoming Genius</b>","It opens in its own window, like a real app"];
  return `<div class="kcard kinst" id="kinst"><div class="kh">📲 Put Becoming Genius on your ${d==="pc"?"computer":"phone"}!</div>
   <div class="ksmall" style="margin-bottom:6px">It's free. It opens with one tap, fills the whole screen and works without internet.</div>
   ${bip?`<button class="kbtn green" style="width:100%;margin-bottom:8px" onclick="kInGo()">📲 Install now (one tap)</button><div class="ksmall" style="margin-bottom:4px">Or do it yourself:</div>`:""}
   ${d==="ios-other"?`<a class="kbtn green" style="display:block;text-align:center;text-decoration:none;margin-bottom:8px" href="x-safari-https://study.solvinglifewith.com/kids/">🧭 Open in Safari to install</a>`:""}${d==="ios"?`<div class="ksmall" style="margin-bottom:4px">Already have our study app? This adds Becoming Genius as its own 🧠 icon.</div>`:""}<ol class="kinol">${steps.map(x=>`<li>${x}</li>`).join("")}</ol>
   <div class="ksmall" style="margin:2px 0 6px">👩 Grown-ups: the study app installs as a separate icon from <a href="./?study" style="color:inherit;font-weight:700">study.solvinglifewith.com/?study</a></div><div class="kinrow"><button class="kbtn ghost" onclick="kInLater()">Later</button><button class="kbtn ghost" onclick="kInNever()">Don't show again</button></div></div>`}
function kInGo(){const e=window.__bip;if(!e)return;try{e.prompt();e.userChoice.then(c=>{if(c&&c.outcome==="accepted"){kInSet({never:1});const el=document.getElementById("kinst");if(el)el.remove()}window.__bip=null})}catch(_){}}
function kInLater(){kInSet({later:Date.now()});const el=document.getElementById("kinst");if(el)el.remove()}
function kInNever(){kInSet({never:1});const el=document.getElementById("kinst");if(el)el.remove()}
addEventListener("beforeinstallprompt",()=>{setTimeout(()=>{const el=document.getElementById("kinst");if(el)el.outerHTML=kInCard()},50)});
addEventListener("appinstalled",()=>{kInSet({never:1});const el=document.getElementById("kinst");if(el)el.remove()});

/* ---------- leaderboard ---------- */
const KLB_URL="https://solvinglife-seo.linaskerbelis.workers.dev/lb";
let kLbData=null,kLbAt=0,kLbBusy=false;
function kLbK(){const k=KS();if(!k.lb){const b=new Uint8Array(12);crypto.getRandomValues(b);k.lb={id:[...b].map(x=>x.toString(16).padStart(2,"0")).join(""),a:Math.floor(Math.random()*24),b:Math.floor(Math.random()*24),off:0};persist()}return k.lb}
function kLbSync(force){try{if(window.slBot||/[?&]utm_source=qa/.test(location.search)||kLbBusy||!navigator.onLine)return;const k=KS();if(!k.setup)return;const L=kLbK();const xpNow=Math.round(k.xp||0);if(!force&&xpNow===window.kLbXp&&Date.now()-kLbAt<5*60000)return;window.kLbXp=xpNow;kLbBusy=true;kLbAt=Date.now();
  let g=0;try{if(k.grown)g=13;else{const b=kBrain();g=b.known?b.g:0}}catch(_){}
  const body=L.off?null:JSON.stringify({id:L.id,a:L.a,b:L.b,av:String((typeof KAV!=="undefined"&&KAV[k.avatar|0])||"🧠").slice(0,8),nm:String(k.name||"").slice(0,30),xp:Math.max(0,Math.round(k.xp||0)),g});
  fetch(KLB_URL+(L.off?"?off="+L.id:""),body?{method:"POST",headers:{"content-type":"text/plain"},body}:{method:"GET"}).then(r=>r.json()).then(j=>{kLbData=j;kLbBusy=false;const el=document.getElementById("klb");if(el)el.outerHTML=kLbCard()}).catch(()=>{kLbBusy=false})}catch(_){kLbBusy=false}}
function kLbCard(){const k=KS();if(!k.setup)return "";const L=kLbK(),D=kLbData;
  if(L.off)return `<div class="kcard klb" id="klb"><div class="kh">🏆 Leaderboard <span class="ksmall">off</span></div><div class="ksmall">You're hidden from the leaderboard.</div><button class="kbtn ghost" style="margin-top:6px" onclick="kLbOff(0)">Show me again</button></div>`;
  if(!D)return `<div class="kcard klb" id="klb"><div class="kh">🏆 Leaderboard</div><div class="ksmall">Loading…</div></div>`;
  if(!D.top||!D.top.length)return `<div class="kcard klb" id="klb"><div class="kh">🏆 Leaderboard <span class="ksmall">coming soon</span></div><div class="ksmall">Earn ⚡ XP to be the first on the board! Your secret hero name: <b>${esc(D.nick||"")}</b></div></div>`;
  const all=!!window.kLbAll,shown=all?D.top:D.top.slice(0,5),more=D.top.length>5?`<button class="kbtn ghost" style="margin-top:6px;width:100%" onclick="window.kLbAll=!window.kLbAll;const e=document.getElementById('klb');if(e)e.outerHTML=kLbCard()">${all?"Show top 5 ▲":"See all "+D.top.length+" players ▼"}</button>`:"";
  const rows=shown.map((r,i)=>`<div class="klbr${r.me?" me":""}"><b>${i<3?["🥇","🥈","🥉"][i]:i+1}</b><span class="klba">${esc(r.av||"🧠")}</span><span class="klbn">${esc(r.nick)}${r.me?" (you)":""}${r.hb?`<em class="klbhb">${esc(r.hb)}</em>`:""}</span><em>${r.g?(r.g>=13?"👨 Parent":r.g>=9?"HS":"Gr "+r.g)+" · ":""}⚡ ${Number(r.xp).toLocaleString()}</em></div>`).join("");
  const mine=shown.some(r=>r.me)?"":D.top.findIndex(r=>r.me)>=0?(()=>{const j=D.top.findIndex(r=>r.me),r=D.top[j];return `<div class="klbr me"><b>${j+1}</b><span class="klba">${esc(r.av||"🧠")}</span><span class="klbn">${esc(r.nick)} (you)</span><em>⚡ ${Number(r.xp).toLocaleString()}</em></div>`})():(D.rank?`<div class="klbr me"><b>${D.rank}</b><span class="klba">${esc(String(k.avatar||"🧠"))}</span><span class="klbn">${esc(D.nick||"You")} (you)</span><em>⚡ ${Number(k.xp||0).toLocaleString()}</em></div>`:"");
  return `<div class="kcard klb" id="klb"><div class="kh">🏆 Leaderboard <span class="ksmall">${D.n} players · by ⚡ XP</span></div>${rows}${mine}${more}
   <div class="ksmall" style="margin-top:6px">Shows the first name typed in the app (or a hero name). Earn ⚡ by answering questions. <a href="#" onclick="kLbOff(1);return false" style="color:inherit">Hide me</a></div></div>`}
function kLbOff(v){const L=kLbK();L.off=v?1:0;persist();kLbData=null;kLbAt=0;const el=document.getElementById("klb");if(el)el.outerHTML=kLbCard();kLbSync(true)}
/* home screen: install guide at the top (first visits), leaderboard under the report card */
(function(){const RC=kReportCard;kReportCard=function(){let h="";try{h=kInCard()}catch(_){}h+=RC();try{h+=kLbCard();setTimeout(()=>kLbSync(false),300)}catch(_){}return h};
  const st=document.createElement("style");st.textContent=`.kinst{border:2px solid #2ec27e}.kinol{margin:0 0 8px 20px;padding:0;font-size:14.5px;font-weight:700;line-height:1.5}.kinol li{margin:3px 0}.kink{display:inline-block;background:rgba(255,255,255,.18);border-radius:6px;padding:0 4px}.kinrow{display:flex;gap:8px}.kinrow .kbtn{flex:1;font-size:13px;padding:8px}
.klbr{display:grid;grid-template-columns:30px 30px 1fr auto;gap:6px;align-items:center;padding:6px 8px;border-radius:10px;font-size:14px}.klbr:nth-child(even){background:rgba(255,255,255,.05)}.klbr.me{background:rgba(46,194,126,.22);font-weight:900}.klbr b{text-align:center}.klba{font-size:20px;text-align:center}.klbn{font-weight:800;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}.klbr em{font-style:normal;font-size:12.5px;opacity:.9;white-space:nowrap}`;document.head.appendChild(st)})();
/* Nov 30 2026 (owner: "where is kids app leaderboard i dont see it"): the board sits under the report card, about two
   screens down. A gold "🏆 Leaderboard" strip now shows near the top of the kids home (after the profile card); it shows
   the kid's rank once known and jumps to the full board. */
function kLbStrip(){const D=kLbData,L=(KS().lb||{});let t="See who's on top";
  if(L.off)t="You're hidden · tap to see";else if(D&&D.top&&D.top.length){const r=D.top.findIndex(x=>x.me);const rank=r>=0?r+1:D.rank;t=rank?`You're #${rank} of ${D.n}`:`${D.n} players`}
  return `<button class="klbstrip" id="klbstrip" onclick="kLbGo()"><span>🏆 Leaderboard</span><b>${t} ›</b></button>`}
function kLbGo(){const e=document.getElementById("klb");if(e){e.scrollIntoView({behavior:"smooth",block:"start"});e.classList.add("klbflash");setTimeout(()=>e.classList.remove("klbflash"),1600)}}
(function(){if(typeof renderKids!=="function")return;const RK=renderKids;renderKids=function(){const r=RK.apply(this,arguments);
  try{if(KV&&KV.scr==="home"&&KS().setup&&!document.getElementById("klbstrip")){const lb=document.getElementById("klb");if(lb){const first=lb.parentNode.querySelector(".kcard");if(first&&first!==lb)first.insertAdjacentHTML("afterend",kLbStrip())}}}catch(_){}return r};
  const st=document.createElement("style");st.textContent=`.klbstrip{display:flex;justify-content:space-between;align-items:center;gap:8px;width:100%;margin:10px 0;padding:12px 16px;border:0;border-radius:16px;background:linear-gradient(135deg,#ffd54a,#f59e0b);color:#3b2400;font:inherit;font-size:16px;font-weight:900;cursor:pointer;box-shadow:0 4px 14px rgba(245,158,11,.35)}.klbstrip b{font-size:14px}.klbflash{outline:4px solid #ffd54a;outline-offset:2px;transition:outline .3s}`;document.head.appendChild(st)})();
/* keep the strip's rank text fresh when board data arrives */
(function(){const S0=kLbSync;kLbSync=function(f){const r=S0.apply(this,arguments);setTimeout(()=>{const s=document.getElementById("klbstrip");if(s)s.outerHTML=kLbStrip()},2500);return r}})();

/* Honor badges from the server (owner Nov 30: "add honor badge to Tomas as app Creator"): shown next to the name on the
   board, and on the player's own profile card when it is theirs. */
(function(){const st=document.createElement("style");st.textContent=".klbhb{display:inline-block;margin-left:6px;padding:2px 8px;border-radius:999px;background:linear-gradient(135deg,#ffd54a,#f59e0b);color:#3b2400;font-style:normal;font-size:12px;font-weight:900;vertical-align:middle;white-space:nowrap}.kpilot .klbhb{display:table;margin:6px 0 2px}.klbn{white-space:normal!important;overflow:visible!important}.klbn .klbhb{display:table;margin:3px 0 0;font-size:11px}";document.head.appendChild(st);
  if(typeof renderKids!=="function")return;const RK=renderKids;renderKids=function(){const r=RK.apply(this,arguments);kHbPaint();return r};setInterval(kHbPaint,2000)})();
function kHbPaint(){try{const D=kLbData,me=D&&D.top&&D.top.find(x=>x.me&&x.hb);if(!me)return;try{localStorage.setItem("kHb",me.hb)}catch(_){}kHbPut(me.hb)}catch(_){try{const h=localStorage.getItem("kHb");if(h)kHbPut(h)}catch(_){}}}
function kHbPut(hb){const n=document.querySelector(".kpilot .kname");if(n&&!n.querySelector(".klbhb"))n.insertAdjacentHTML("beforeend",`<em class="klbhb">${esc(hb)}</em>`)}
