/* ================= ⚡ Brain Boost: study inside every game (Nov 30 2026) =================
   Owner: "dont let just play and no study, incorporate study in all games too".
   1) Every game now needs step 1 first, has a time limit and an access-check question (before: several opened with no learning at all).
      Mine is left out: it already asks a question at every block.
   2) After every 5 minutes of play (owner: 2 was too often) the game pauses for one Brain Boost question, taken from the area
      the Genius Brain says is most due (science, math, words, maps, careers...). A right answer resumes
      the game with +20 coins and +1 minute of game time; 3 right in a row = +1 🎟️ ticket.
      A wrong answer shows the right one and its fact, then another question: one right answer is needed to go back.
      Answers count as practice in that area (coverage, hero level, review list), so games feed the rotation.
   The pause holds the game's animation frames; every game loop clamps its time step, so it resumes cleanly. */
(function(){
  try{Object.assign(KGSCR,{orbit:"orbit",hover:"hover",tworld:"tworld",base:"base"});
    Object.assign(KGDK,{orbit:"orbit",hover:"hover",tworld:"tworld",base:"base"});
    Object.assign(KGNAME,{orbit:"Orbit Docking",hover:"Hover Roadster",tworld:"Future Tech World",base:"Base Builder",poker:"Poker",mj:"Mahjong"});
    Object.assign(KLOGK,{derby:"drive",land:"fly",orbit:"orbit",hover:"hover",tworld:"tworld",base:"base"});
    /* these games were missing from the step-1 gate, so they opened before any learning */
    ["fly","land","orbit","hover","tworld","base","chessbot"].forEach(x=>{if(!KNEGPLAY.includes(x))KNEGPLAY.push(x)});
    Object.assign(KLOGT,{orbit:["sf","inv","cli"],hover:["af","inv","sf"],tworld:["inv","osl","cli"],base:["inv","biz","cli"]})}catch(_){}
})();
const KBST_SCR={city:1,fly:1,land:1,drive:1,derby:1,col:1,chessbot:1,tworld:1,orbit:1,hover:1,base:1,poker:1,mj:1};
const KBST_GAP=300; /* owner Nov 30 11:28: every 2 minutes was too often, use 5 */
function kBst(){const k=KS();k.bst=k.bst||{t:0,streak:0,n:0,ok:0,rec:[]};k.bst.rec=k.bst.rec||[];return k.bst}
/* ---- pause: hold animation frames while a boost is open ---- */
(function(){const raf=window.requestAnimationFrame.bind(window),caf=window.cancelAnimationFrame.bind(window);let held=new Map(),fid=0;
  window.requestAnimationFrame=function(cb){if(window.kBoostOn){const id=-(++fid);held.set(id,cb);return id}return raf(cb)};
  window.cancelAnimationFrame=function(id){if(id<0){held.delete(id);return}return caf(id)};
  window.kBoostRelease=function(run){const h=[...held.values()];held=new Map();window.kBoostOn=false;if(run)h.forEach(cb=>raf(cb));try{if(typeof kAC!=="undefined"&&kAC&&kAC.state==="suspended")kAC.resume()}catch(_){}};
})();
function kBstArea(){const B=kBst();let P=[];try{P=kAreaPlan(40).map(o=>o.a).filter(a=>a&&(a.kind==="hero"||(a.kind==="quiz"&&a.cat!=="bee")))}catch(_){}
  if(!P.length)try{P=kCovAreas().filter(a=>a.kind==="hero"||(a.kind==="quiz"&&a.cat!=="bee"))}catch(_){}
  let c=P.filter(a=>!B.rec.includes(a.id));if(!c.length)c=P;return c[Math.floor(Math.random()*Math.min(3,c.length))]||null}
function kBstMakeQ(){for(let tries=0;tries<6;tries++){const a=kBstArea();if(!a)return null;let Q=null;
    try{if(a.kind==="hero")Q=kHeroQ(a.hero);else{const sc=["flags","maps","space","tesla","spacex"].includes(a.cat)?a.cat:"";Q=kQ(a.sub,sc)}}catch(_){Q=null}
    if(Q&&Array.isArray(Q.o)&&Q.o.length>=2&&typeof Q.a==="number"&&Q.kind!=="bee"&&!Q.big&&!Q.oh){Q.area=a.id;Q.areaN=a.ic+" "+a.n;Q.areaK=a;return Q}}
  return null}
function kBstOpen(){if(window.kBoostOn||document.querySelector(".kpassov"))return false;const Q=kBstMakeQ();if(!Q)return false;
  window.kBoostOn=true;try{if(typeof kAC!=="undefined"&&kAC&&kAC.state==="running")kAC.suspend()}catch(_){}
  KV.bstQ={Q,ans:null,tries:0,from:KV.scr};kBstShow();kBeep("click");kLine("Brain Boost! Answer to power up.",2);return true}
function kBstShow(){const S=KV.bstQ;if(!S)return;document.querySelectorAll(".kbstov").forEach(x=>x.remove());const Q=S.Q,B=kBst(),done=S.ans!=null,ok=done&&S.ans===Q.a;
  const o=document.createElement("div");o.className="kpassov kbstov";
  o.innerHTML=`<div class="kpassc kbstc"><div class="kbsth">⚡ BRAIN BOOST <span>${esc(Q.areaN||"")}</span></div>
   <div class="small" style="margin:2px 0 8px">${done?(ok?"Powered up!":"Almost. Here is the right answer:"):"The game is paused. Answer to power up."} · Streak ${B.streak}/3 🎟️</div>
   <div class="kh" style="margin-bottom:10px">${esc(Q.q)}</div>
   ${Q.o.map((x,i)=>`<button class="kbtn ${!done?"":i===Q.a?"green":i===S.ans?"red":"ghost"}" data-kbst="${done?"x":i}" style="width:100%;margin-top:6px;text-align:left">${"ABCD"[i]||""}. ${esc(x)}</button>`).join("")}
   ${done&&Q.f?`<div class="small" style="margin-top:8px">💡 ${esc(Q.f)}</div>`:""}
   ${done&&ok?`<div class="small" style="margin-top:8px">✅ +20 ⚡ coins · +1 minute of game time${S.tix?" · 🎟️ +1 ticket for 3 in a row!":""}</div><button class="kbtn green" data-kbst="back" style="width:100%;margin-top:10px">▶ Back to the game</button>`:""}
   ${done&&!ok?`<button class="kbtn green" data-kbst="next" style="width:100%;margin-top:10px">🔄 Another question</button>`:""}
   <button class="kbtn ghost" data-kbst="leave" style="width:100%;margin-top:8px">🏠 Leave the game</button></div>`;
  o.addEventListener("click",e=>{const b=e.target.closest("button[data-kbst]");if(!b)return;e.stopPropagation();e.preventDefault();kBstClick(b.dataset.kbst)});
  (document.getElementById("view")||document.body).appendChild(o)}
function kBstClick(v){const S=KV.bstQ;if(!S)return;const B=kBst(),k=KS();
  if(v==="x")return;
  if(v==="back"){kBstClose(true);return}
  if(v==="leave"){kBstClose(false);KV={scr:"home"};render();return}
  if(v==="next"){const Q=kBstMakeQ();if(Q){S.Q=Q;S.ans=null;S.tix=false}kBstShow();return}
  const i=+v;if(S.ans!=null||isNaN(i))return;S.ans=i;const Q=S.Q,ok=i===Q.a;S.tries++;B.n++;
  try{k.covr=k.covr||{};const r=k.covr[Q.area]=k.covr[Q.area]||{n:0,c:0};r.n++;if(ok)r.c++}catch(_){}
  try{if(Q.hero&&typeof kHeroTrack==="function")kHeroTrack(Q.hero,ok)}catch(_){}
  try{if(typeof kRevPush==="function")kRevPush(Q,ok)}catch(_){}
  B.rec=[Q.area].concat(B.rec.filter(x=>x!==Q.area)).slice(0,4);
  if(ok){B.ok++;B.streak++;k.coins=(k.coins||0)+20;k.xp=(k.xp||0)+10;try{const key=kGKeyNow();if(key&&k.gt&&k.gt[key])k.gt[key]=Math.max(0,k.gt[key]-60)}catch(_){}
    if(B.streak>=3){B.streak=0;kTix(1,"⚡ Brain Boost streak");S.tix=true}kBeep("ok");kLine("Correct! Powered up!",1)}
  else{B.streak=0;kBeep("no");kLine("Not quite. Read the fact, then try another one.",1)}
  persist();kBstShow();
  if(ok)setTimeout(()=>{if(KV.bstQ===S&&document.querySelector(".kbstov"))kBstClose(true)},4000)}
function kBstClose(run){document.querySelectorAll(".kbstov").forEach(x=>x.remove());KV.bstQ=null;window.kBoostRelease(run);const B=kBst();B.t=0;persist()}
/* every 5 seconds of visible play on a game screen counts toward the next boost */
setInterval(()=>{try{if(typeof KS!=="function"||document.visibilityState!=="visible"||!document.querySelector(".kids"))return;const k=KS(),B=kBst();
  if(window.kBoostOn){if(!document.querySelector(".kbstov")){KV.bstQ=null;window.kBoostRelease(true)}else{try{const key=kGKeyNow();if(key&&k.gt&&k.gt[key]>=5)k.gt[key]-=5}catch(_){}}return}
  if(!KBST_SCR[KV.scr]||(k.adultUntil||0)>Date.now())return;
  B.t=(B.t||0)+5;if(B.t>=KBST_GAP){if(kBstOpen())B.t=0}}catch(_){}},5000);
/* leaving a game screen while a boost is open (back button, rest screen) must never leave the next screen frozen */
(function(){const RK=renderKids;renderKids=function(){if(window.kBoostOn&&KV&&!KBST_SCR[KV.scr]){document.querySelectorAll(".kbstov").forEach(x=>x.remove());KV.bstQ=null;window.kBoostRelease(false)}return RK.apply(this,arguments)}})();
(function(){const st=document.createElement("style");st.textContent=`.kbstc{border:3px solid #f59e0b}.kbsth{font-weight:800;letter-spacing:.06em;color:#b45309;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap}.kbsth span{font-weight:600;letter-spacing:0;color:inherit;opacity:.8}`;document.head.appendChild(st)})();
