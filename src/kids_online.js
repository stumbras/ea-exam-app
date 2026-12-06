/* ================= Kids: who is online + challenge to a battle (owner Dec 5 2026) =================
   "in app add ability to see who is online and ability to challenge them for battle".
   Server: the small kids-lobby Worker (source in workers/kids_lobby_worker.js). It shows the player's own nickname (owner Dec 5: "use our real nicknames"), cleaned on the server
   (letters and digits only, 16 characters, rude words refused, hero name as the fallback), the avatar emoji and a short key. No chat, nothing saved:
   a player drops off the list about 40 seconds after closing the app. A child or parent can hide with one tap.
   A challenge just makes a normal battle code and hands it to the other player, who can accept or say "Not now". */
const KON_URL="https://kids-lobby.linaskerbelis.workers.dev/p";
let KON={on:[],n:0,inv:[],me:null,at:0,busy:0,timer:0,skip:{},sent:null,msg:""};
function kOnOk(){try{if(window.slBot||/[?&]utm_source=qa/.test(location.search)||!navigator.onLine||document.visibilityState!=="visible")return false;const k=KS();if(!k.setup)return false;return !!(document.querySelector(".kids")||document.getElementById("kbt"))}catch(_){return false}}
function kOnHidden(){try{return !!KS().onoff}catch(_){return false}}
function kOnApi(body){const L=kLbK();let av="🧠";try{const i=KS().avatar;av=typeof KAV!=="undefined"&&KAV[i||0]?String(KAV[i||0]):String(i||"🧠")}catch(_){}
  return fetch(KON_URL,{method:"POST",headers:{"content-type":"text/plain"},body:JSON.stringify(Object.assign({id:L.id,a:L.a,b:L.b,av,name:(()=>{try{return String(KS().name||"").slice(0,24)}catch(_){return ""}})()},body))}).then(r=>r.json())}
function kOnBusy(){try{return KBT&&KBT.st&&KBT.st!=="menu"&&!KBT.final?1:0}catch(_){return 0}}
function kOnTick(force){if(KON.busy||!kOnOk())return;const now=Date.now(),gap=document.getElementById("kbt")?5000:10000;if(!force&&now-KON.at<gap)return;KON.busy=1;KON.at=now;
  kOnApi({op:"hi",off:kOnHidden()?1:0,busy:kOnBusy()}).then(j=>{KON.busy=0;if(!j||!j.ok)return;const sig=JSON.stringify([KON.on,KON.inv]);KON.on=Array.isArray(j.on)?j.on:[];KON.n=j.n||KON.on.length;KON.me=j.me||null;KON.inv=(Array.isArray(j.inv)?j.inv:[]).filter(x=>!KON.skip[x.k+x.code]);
    if(j.dec&&KBT&&KBT.st==="wait"){KBT.err=j.dec+" can't play right now. Try someone else, or share your code.";try{kBtDraw(true)}catch(_){}}
    if(sig!==JSON.stringify([KON.on,KON.inv]))kOnPaint()}).catch(()=>{KON.busy=0})}
function kOnCss(){if(document.getElementById("koncss"))return;const st=document.createElement("style");st.id="koncss";st.textContent=`.konbox{margin:10px 0 0;text-align:left}.konbox .konh{font-size:13px;font-weight:800;display:flex;align-items:center;gap:6px;margin-bottom:6px}.kondot{width:9px;height:9px;border-radius:50%;background:#35e07a;display:inline-block;box-shadow:0 0 0 3px rgba(53,224,122,.25)}
.konp{display:flex!important;align-items:center;gap:8px;background:rgba(255,255,255,.12);border-radius:12px;padding:6px 6px 6px 10px;margin-top:6px}.konp>span{font-size:22px}.konp>b{flex:1 1 0;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-size:14px;text-align:left}
.konp>button{flex:none;width:auto!important;border:0;border-radius:10px;background:#ffd54a;color:#201a00;font:inherit;font-weight:800;font-size:13px;padding:0 12px;min-height:44px;margin:0!important;cursor:pointer}.konp>em{flex:none;font-style:normal;font-size:12px;opacity:.8;padding-right:8px}
.konmore,.kontog{display:block;width:100%;background:none;border:0;color:inherit;font:inherit;font-size:12px;opacity:.9;text-decoration:underline;padding:10px 4px;min-height:44px;cursor:pointer;text-align:center}
.kbthero .konsnd{display:block;width:100%;background:rgba(255,255,255,.14);border:0;color:#fff;font:inherit;font-size:13px;font-weight:700;border-radius:12px;min-height:44px;margin-top:6px;cursor:pointer}.kbttop .konsnd{width:auto!important;padding:0 12px;font-size:14px!important;margin-left:auto;margin-right:8px;min-height:40px;border-radius:12px;white-space:nowrap}
#koninv{position:fixed;left:8px;right:8px;top:calc(8px + env(safe-area-inset-top,0px));z-index:100000;background:#201a4d;color:#fff;border:2px solid #ffd54a;border-radius:16px;padding:12px;box-shadow:0 12px 32px rgba(0,0,0,.45);max-width:460px;margin:0 auto;font-family:inherit}
#koninv .konit{font-weight:800;font-size:16px;line-height:1.3}#koninv .konis{font-size:13px;opacity:.9;margin-top:2px}#koninv .konib{display:flex;gap:8px;margin-top:10px}#koninv button{flex:1;border:0;border-radius:12px;font:inherit;font-weight:800;font-size:16px;min-height:48px;cursor:pointer}#koninv .y{background:#ffd54a;color:#201a00}#koninv .n{background:rgba(255,255,255,.16);color:#fff}`;document.head.appendChild(st)}
function kOnMode(m){try{return kBsModeName(m)}catch(_){return "Battle"}}
function kOnListHtml(max){if(kOnHidden())return `<div class="konh">⚪ You are hidden. Nobody can see or challenge you.</div><button class="kontog" data-kon="show">Show me as online</button>`;
  const L=KON.on||[];if(!L.length)return `<div class="konh"><i class="kondot"></i> You are online${KON.me&&KON.me.nick?" as "+esc(KON.me.nick):""}</div><div style="font-size:12px;opacity:.85">Nobody else is here right now. When a friend opens the app you will see them here.</div><button class="kontog" data-kon="hide">Hide me</button>`;
  return `<div class="konh"><i class="kondot"></i> ${KON.n} online now</div>`+L.slice(0,max).map(p=>`<div class="konp"><span>${esc(p.av||"🧠")}</span><b>${esc(p.nick)}</b>${p.busy?`<em>in a battle</em>`:`<button data-kon="c:${esc(p.k)}">⚔️ Challenge</button>`}</div>`).join("")+(L.length>max?`<button class="konmore" data-kon="all">See all ${KON.n} players</button>`:"")+`<button class="kontog" data-kon="hide">Hide me</button>`}
function kOnPaint(){try{kOnCss();
  document.querySelectorAll(".kbthero").forEach(h=>{let b=h.querySelector(".konbox");if(!b){b=document.createElement("div");b.className="konbox";h.appendChild(b)}b.innerHTML=kOnListHtml(3)+kOnSndBtn()});
  document.querySelectorAll("#kbt .kbttop").forEach(t=>{if(!t.querySelector(".konsnd")){const x=t.querySelector("[data-bt=x]");if(x)x.insertAdjacentHTML("beforebegin",kOnSndBtn())}});
  const o=document.getElementById("kbt");if(o&&KBT&&KBT.st==="menu"){const c=o.querySelector(".kbtc");if(c){let b=c.querySelector(".konbox");if(!b){b=document.createElement("div");b.className="konbox";b.id="konmenu";b.style.cssText="border:1px solid rgba(255,255,255,.18);border-radius:14px;background:rgba(255,255,255,.06);padding:10px 12px;margin:10px 0";const a=c.querySelector("#kbsrec")||c.querySelector(".kbts");if(a)a.insertAdjacentElement("afterend",b);else c.insertBefore(b,c.firstChild)}b.innerHTML=kOnListHtml(30)}}
  kOnInvPaint()}catch(_){}}
function kOnInvPaint(){let el=document.getElementById("koninv");const v=(KON.inv||[])[0];if(!v||kOnBusy()||!kOnOk()){if(el)el.remove();return}
  const key=v.k+v.code;if(el&&el.dataset.key===key)return;if(!el){el=document.createElement("div");el.id="koninv";el.setAttribute("role","alertdialog");document.body.appendChild(el);el.addEventListener("click",e=>{e.stopPropagation();const b=e.target.closest("[data-kon]");if(b)kOnClick(b.dataset.kon)})}
  el.dataset.key=key;el.innerHTML=`<div class="konit">${esc(v.av||"🧠")} ${esc(v.nick)} challenges you!</div><div class="konis">⚔️ ${esc(kOnMode(v.mode))} · same questions, fastest brain wins</div><div class="konib"><button class="y" data-kon="yes">⚔️ Accept</button><button class="n" data-kon="no">Not now</button></div>`;try{if(navigator.vibrate)navigator.vibrate(120)}catch(_){}}
function kOnChallenge(k){const p=(KON.on||[]).find(x=>x.k===k);if(!p)return;if(!document.getElementById("kbt")||!KBT||KBT.st!=="menu")kBtOpen();if(!KBT)return;KBT.where="net";KON.sent={k,nick:p.nick,t:Date.now(),done:0};kBtNew();
  const iv=setInterval(()=>{const S=KON.sent;if(!S||S.done||!KBT||Date.now()-S.t>20000){clearInterval(iv);return}if(KBT.st==="wait"&&KBT.code){S.done=1;clearInterval(iv);KON.vs={code:KBT.code,nick:S.nick};
    kOnApi({op:"ch",to:S.k,code:KBT.code,mode:KBT.mode}).then(j=>{if(!KBT||KBT.st!=="wait")return;KBT.err=j&&j.ok?"Challenge sent to "+S.nick+"! The battle starts when they accept.":j&&j.err==="busy"?S.nick+" is in a battle right now. Try someone else.":j&&j.err==="left"?S.nick+" just left. Try someone else, or share your code.":"Could not send the challenge. Share your code instead.";kBtDraw(true)}).catch(()=>{})}},250)}
function kOnSndOn(){try{return KS().sound!==false}catch(_){return true}}
function kOnSndBtn(){return `<button class="konsnd" data-kon="snd" aria-label="${kOnSndOn()?"Turn sound off":"Turn sound on"}">${kOnSndOn()?"🔊 Sound on":"🔇 Sound off"}</button>`}
function kOnClick(a){if(a==="snd"){try{const k=KS();k.sound=k.sound===false?true:false;persist();if(k.sound===false&&window.speechSynthesis)speechSynthesis.cancel()}catch(_){}document.querySelectorAll(".konsnd").forEach(b=>{b.outerHTML=kOnSndBtn()});return}
  if(a==="hide"||a==="show"){try{KS().onoff=a==="hide"?1:0;persist()}catch(_){}KON.on=[];KON.inv=[];KON.at=0;kOnPaint();return kOnTick(true)}
  if(a==="all")return kBtOpen();if(a.slice(0,2)==="c:")return kOnChallenge(a.slice(2));
  const v=(KON.inv||[])[0];if(!v)return;KON.skip[v.k+v.code]=1;KON.inv=KON.inv.slice(1);const el=document.getElementById("koninv");if(el)el.remove();
  if(a==="yes"){KON.vs={code:v.code,nick:v.nick};kOnApi({op:"yes",from:v.k}).catch(()=>{});kBtOpen(v.code)}else{kOnApi({op:"no",from:v.k}).catch(()=>{});kOnInvPaint()}}
(function(){try{
  document.addEventListener("click",e=>{const b=e.target.closest&&e.target.closest(".konbox [data-kon],.konsnd");if(b){e.preventDefault();e.stopPropagation();kOnClick(b.dataset.kon)}},true);
  const H=kBtHero;kBtHero=function(){const h=H.apply(this,arguments);try{if(h){setTimeout(()=>{kOnPaint();kOnTick()},0)}}catch(_){}return h};
  const D=kBtDraw;kBtDraw=function(){const r=D.apply(this,arguments);try{kOnPaint()}catch(_){}return r};
  setInterval(kOnTick,2500);document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="visible"){KON.at=0;kOnTick(true)}});
  addEventListener("pagehide",()=>{try{if(KS().setup&&navigator.sendBeacon){const L=kLbK();navigator.sendBeacon(KON_URL,JSON.stringify({op:"bye",id:L.id}))}}catch(_){}});
}catch(_){}})();
