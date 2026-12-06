/* ================= Kids: Battle Record (owner Dec 5 2026: "keep battles history, wins losses, badges, statistics, cool stuff") =================
   Every finished two-phone Brain Battle is saved on this device with the rest of the player's progress: wins, losses, ties,
   win streak, how many answers were right, the last 30 battles, and ten badges. Nothing new is sent to a server.
   Only hero names and avatars are stored, the same ones the battle already shows. */
const KBS_BADGES=[
{k:"first",ic:"🥇",n:"First Win",d:"Win your first battle",t:s=>s.w>=1},
{k:"b5",ic:"⚔️",n:"Warrior",d:"Play 5 battles",t:s=>s.n>=5},
{k:"b25",ic:"🛡️",n:"Veteran",d:"Play 25 battles",t:s=>s.n>=25},
{k:"w10",ic:"🏆",n:"Champion",d:"Win 10 battles",t:s=>s.w>=10},
{k:"st3",ic:"🔥",n:"On Fire",d:"Win 3 in a row",t:s=>s.best>=3},
{k:"st5",ic:"🌋",n:"Unstoppable",d:"Win 5 in a row",t:s=>s.best>=5},
{k:"perf",ic:"💯",n:"Perfect Brain",d:"Get every answer right in a battle",t:s=>s.perf>=1},
{k:"fast",ic:"⚡",n:"Lightning",d:"Win in under 4 seconds a question",t:s=>s.fast>=1},
{k:"modes",ic:"🎲",n:"Explorer",d:"Battle in 5 different modes",t:s=>Object.keys(s.modes||{}).length>=5},
{k:"rivals",ic:"🤝",n:"Friendly",d:"Battle 3 different players",t:s=>(s.riv||[]).length>=3}];
function kBsS(){const k=KS();if(!k.bts||typeof k.bts!=="object")k.bts={n:0,w:0,l:0,t:0,cur:0,best:0,right:0,asked:0,perf:0,fast:0,modes:{},riv:[],bd:[],h:[]};const s=k.bts;
  ["n","w","l","t","cur","best","right","asked","perf","fast"].forEach(f=>{if(!(s[f]>=0))s[f]=0});if(!s.modes||typeof s.modes!=="object")s.modes={};["riv","bd","h"].forEach(f=>{if(!Array.isArray(s[f]))s[f]=[]});return s}
/* called once, when both players have finished an online battle */
function kBsRecord(){if(!KBT||!KBT.srv||KBT.bsDone)return;const k=KS();if(!k.setup)return;const me=KBT.me===1?KBT.srv.p1:KBT.srv.p2,op=KBT.me===1?KBT.srv.p2:KBT.srv.p1;if(!me||!op)return;KBT.bsDone=1;
  const s=kBsS(),N=Math.max(1,(KBT.qs||[]).length),r=me.c>op.c?"w":me.c<op.c?"l":me.ms<op.ms?"w":me.ms>op.ms?"l":"t",mode=String((KBT.srv&&KBT.srv.mode)||KBT.mode||"all").slice(0,16),nick=String((typeof KON!=="undefined"&&KON.vs&&KON.vs.code===KBT.code&&KON.vs.nick)||op.nick||"Player").slice(0,40);
  s.n++;s[r]++;if(r==="w"){s.cur++;if(s.cur>s.best)s.best=s.cur}else if(r==="l")s.cur=0;s.right+=Math.min(N,me.c||0);s.asked+=N;if((me.c||0)>=N)s.perf++;if(r==="w"&&(me.ms||0)>0&&me.ms/N<4000)s.fast++;
  s.modes[mode]=(s.modes[mode]||0)+1;if(s.riv.indexOf(nick)<0&&s.riv.length<60)s.riv.push(nick);
  s.h.unshift({d:Date.now(),r,m:mode,c:me.c||0,oc:op.c||0,n:N,o:nick,oa:String(op.av||"🧠").slice(0,8)});if(s.h.length>30)s.h.length=30;
  const nb=[];KBS_BADGES.forEach(b=>{if(s.bd.indexOf(b.k)<0&&b.t(s)){s.bd.push(b.k);nb.push(b)}});KBT.nb=nb;try{persist()}catch(_){}}
function kBsModeName(m){try{const x=KBT_MODES.find(y=>y.k===m);if(x)return x.n}catch(_){}return "Battle"}
function kBsCss(){if(document.getElementById("kbscss"))return;const st=document.createElement("style");st.id="kbscss";st.textContent=`#kbsrec{margin:10px 0;border:1px solid rgba(255,255,255,.18);border-radius:14px;background:rgba(255,255,255,.06);padding:10px 12px;text-align:left}
#kbsrec .kbsrow{display:grid;grid-template-columns:repeat(4,1fr);gap:6px;text-align:center}#kbsrec .kbsrow div{background:rgba(255,255,255,.08);border-radius:10px;padding:8px 2px}#kbsrec .kbsrow b{display:block;font-size:20px;line-height:1.1}#kbsrec .kbsrow span{font-size:11px;opacity:.85}
#kbsrec summary{cursor:pointer;font-weight:800;padding:10px 2px 4px;min-height:44px;display:flex;align-items:center}#kbsrec .kbsbd{display:grid;grid-template-columns:repeat(5,1fr);gap:6px;margin:6px 0 10px}#kbsrec .kbsbd div{text-align:center;border-radius:10px;padding:6px 2px;background:rgba(255,255,255,.08);font-size:10px;line-height:1.2}
#kbsrec .kbsbd div i{display:block;font-style:normal;font-size:24px}#kbsrec .kbsbd div.off{opacity:.38;filter:grayscale(1)}#kbsrec .kbsh{display:flex!important;flex-direction:row;gap:8px;align-items:center;padding:7px 0;border-top:1px solid rgba(255,255,255,.12);font-size:13px;text-align:left}#kbsrec .kbsh>*{display:block!important;margin:0!important;width:auto!important}#kbsrec .kbsh b{flex:1 1 0;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}#kbsrec .kbsh em{flex:none;font-style:normal;opacity:.8;font-size:12px;white-space:nowrap}
.kbthero{background:linear-gradient(135deg,#4f2bd6,#c2185b)!important;color:#fff!important;border:0!important;text-align:center;padding:16px 14px!important;box-shadow:0 8px 24px rgba(79,43,214,.35)}
.kbthero .kbhh{font-size:22px;font-weight:900;line-height:1.15;margin-bottom:10px}.kbthero .kbhrow{display:grid;grid-template-columns:1fr 1fr;gap:8px}.kbthero{padding:12px!important}.kbthero .kbhs{font-size:13px;opacity:.92;margin:4px 0 12px}.kbthero button{display:block;width:100%;border:0;border-radius:14px;font:inherit;font-weight:800;cursor:pointer}
.kbthero .kbhgo{background:#ffd54a;color:#201a00;font-size:20px;padding:14px 10px;min-height:56px}.kbthero .kbhalt{background:rgba(255,255,255,.16);color:#fff;font-size:14px;padding:11px 8px;margin-top:8px;min-height:44px}.kbthero .kbhrec{font-size:13px;margin-top:10px;opacity:.95}
#kbsnew{margin:10px 0;padding:10px 12px;border-radius:14px;background:#ffd54a;color:#201a00;font-weight:800;text-align:center}`;document.head.appendChild(st)}
function kBsHtml(){const s=kBsS(),pct=s.asked?Math.round(s.right/s.asked*100):0;
  if(!s.n)return `<b>🏅 My battle record</b><div style="font-size:13px;opacity:.9;margin-top:4px">No battles yet. Finish one to start your record and win your first badge!</div>`;
  const when=d=>{try{return new Date(d).toLocaleDateString(undefined,{month:"short",day:"numeric"})}catch(_){return ""}};
  return `<b>🏅 My battle record</b><div class="kbsrow" style="margin-top:8px"><div><b>${s.w}</b><span>wins</span></div><div><b>${s.l}</b><span>losses</span></div><div><b>🔥 ${s.cur}</b><span>win streak</span></div><div><b>${pct}%</b><span>right</span></div></div>
<details><summary>Badges ${s.bd.length} of ${KBS_BADGES.length} · last battles</summary><div class="kbsbd">${KBS_BADGES.map(b=>{const on=s.bd.indexOf(b.k)>=0;return `<div class="${on?"":"off"}" title="${esc(b.d)}"><i>${b.ic}</i>${esc(b.n)}</div>`}).join("")}</div>
<div style="font-size:12px;opacity:.85;margin-bottom:4px">${s.n} battle${s.n===1?"":"s"} · best streak ${s.best} · ${s.t} tie${s.t===1?"":"s"} · ${s.riv.length} different player${s.riv.length===1?"":"s"}</div>
${s.h.slice(0,10).map(x=>`<div class="kbsh"><span>${x.r==="w"?"✅":x.r==="l"?"❌":"🤝"}</span><span>${esc(x.oa)}</span><b>${esc(x.o)}</b><em>${x.c}–${x.oc} · ${esc(kBsModeName(x.m))} · ${when(x.d)}</em></div>`).join("")}</details>`}
function kBsPaint(){const o=document.getElementById("kbt");if(!o||!KBT)return;const c=o.querySelector(".kbtc");if(!c)return;kBsCss();
  if(KBT.st==="menu"&&!o.querySelector("#kbsrec")){let ok=false;try{ok=!!KS().setup}catch(_){}if(!ok)return;const d=document.createElement("div");d.id="kbsrec";d.innerHTML=kBsHtml();const a=c.querySelector(".kbts");if(a&&a.parentNode===c)a.insertAdjacentElement("afterend",d);else c.insertBefore(d,c.firstChild)}
  if(KBT.final&&KBT.nb&&KBT.nb.length&&!o.querySelector("#kbsnew")){const d=document.createElement("div");d.id="kbsnew";d.textContent="New badge"+(KBT.nb.length>1?"s":"")+": "+KBT.nb.map(b=>b.ic+" "+b.n).join(", ");c.insertBefore(d,c.firstChild)}}
(function(){try{const R=kBtReward;kBtReward=function(){try{kBsRecord()}catch(_){}return R.apply(this,arguments)};
  const D=kBtDraw;kBtDraw=function(){const r=D.apply(this,arguments);try{kBsPaint()}catch(_){}return r};
  window.kBtCard0=kBtCard;kBtCard=function(){return ""}}catch(_){}})();

/* owner Dec 5 2026: "make battle prominent on top of app". The battle card is now the first thing on the home screen. */
function kBtHero(){try{if(document.documentElement.classList.contains("knative-safe"))return ""}catch(_){}kBsCss();let rec="";try{if(KS().setup){const s=kBsS();if(s.n)rec=`<div class="kbhrec">🏅 ${s.w} win${s.w===1?"":"s"} · ${s.l} loss${s.l===1?"":"es"} · 🔥 streak ${s.cur} · ${s.bd.length} badge${s.bd.length===1?"":"s"}</div>`}}catch(_){}
  let v=null;try{v=kBtLive()}catch(_){}
  return `<div class="kcard kbtcard kbthero"><div class="kbhh">⚔️ Brain Battle</div><button class="kbhgo" onclick="kBtOpen()">${v?"↩️ Back to battle "+esc(v.code):"⚔️ Battle now!"}</button><div class="kbhrow"><button class="kbhalt" onclick="kDuOpen()">🎲 Board games</button><button class="kbhalt" data-k="board">💬 Chat</button></div>${rec}</div>`}
