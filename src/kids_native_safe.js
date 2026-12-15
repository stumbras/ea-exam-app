/* ---------- Kids app from Google Play / App Store (?app=native): children's-store safe mode ----------
   Dec 15 2026 (owner: "battles and leaderboards open to all no parent switch needed", "chat make it safe approved by
   parent add that function"): Brain Battle, who-is-online and the leaderboard are ON in the store app. They show a
   nickname and an avatar only; there is no free typing in them. The Message Board (moderated: AI screen on the server,
   unsure posts wait for a grown-up moderator) stays OFF on a device until a parent turns it on behind a grown-up question, shows a stay-safe
   reminder to the child, and can be turned off again in Grown-ups. The website is unchanged.
   Progress saving stays a grown-up step ("Parents: save progress"). */
(function(){
let nat=false;try{nat=/[?&]app=native/.test(location.search)||localStorage.getItem("slNative")==="1"}catch(_){}
if(!nat)return;
try{const st=document.createElement("style");st.textContent="#instcard{display:none!important}";(document.head||document.documentElement).appendChild(st)}catch(_){}
/* Dec 15 2026: the kids store app must not show the website bar (All apps, Home, Tax & bookkeeping help): those are links out of a children's app to the tax business. The bar is added at the edge (x-slb), so it is hidden here and its links are removed. Kids app only; the adult store app keeps it. */
try{if(/[?&]kids\b/.test(location.search)){const sb=document.createElement("style");sb.textContent=".slb,[class^=\"slb-\"],[class*=\" slb-\"]{display:none!important}";(document.head||document.documentElement).appendChild(sb);const zap=()=>{try{document.querySelectorAll(".slb,[class^=\"slb-\"],[class*=\" slb-\"]").forEach(e=>e.remove())}catch(_){}};if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",zap);else zap();setTimeout(zap,1500)}}catch(_){}

try{kInCard=function(){return ""}}catch(_){}
const KEY="slKidsChatOK";
const ok=()=>{try{return localStorage.getItem(KEY)==="1"}catch(_){return false}};
let BV=null,ML=null,MS=null;try{BV=kBoardView}catch(_){} try{ML=kMbLoad}catch(_){} try{MS=kMbSend}catch(_){}
const G={a:0,b:0,msg:""};const newQ=()=>{G.a=11+Math.floor(Math.random()*8);G.b=6+Math.floor(Math.random()*4);G.msg=""};newQ();
const gateView=v=>{v.innerHTML=`<div class="kids">${kTop("💬 Message Board","home")}
  <div class="kcard" id="kcggate"><div class="kh">🔒 Ask a grown-up</div>
  <p class="ksmall" style="font-size:15px;line-height:1.5">The Message Board lets players post short messages and ideas for the app. Every post is checked by our safety filter before anyone sees it, and a grown-up moderator looks at anything it is not sure about. Links, phone numbers, emails, addresses and meet-ups are refused.</p>
  <p class="ksmall" style="font-size:15px;line-height:1.5"><b>Parents:</b> to turn the Message Board on for this device, tick the box, answer the question and tap Allow. You can turn it off any time in 👨 Grown-ups.</p>
  <label style="display:flex;gap:10px;align-items:flex-start;margin:12px 0;font-size:15px;line-height:1.4"><input type="checkbox" id="kcgchk" style="width:24px;height:24px;flex:none"><span>I am this child's parent or guardian and I allow the moderated Message Board on this device.</span></label>
  <div style="display:flex;gap:10px;align-items:center;flex-wrap:wrap"><b style="font-size:18px">What is ${G.a} × ${G.b}?</b><input id="kcgans" type="number" inputmode="numeric" autocomplete="off" style="width:110px;min-height:46px;border-radius:12px;border:0;padding:8px 12px;font:inherit;font-size:18px"><button class="kbtn" data-kcg="allow">Allow</button></div>
  <p class="ksmall" id="kcgmsg" style="min-height:20px;margin-top:8px">${G.msg}</p></div></div>`};
try{kBoardView=function(v){if(ok()&&BV){BV(v);try{const w=v.querySelector(".kmbwarn");if(w&&!v.querySelector("#kcgsafe"))w.insertAdjacentHTML("beforebegin",'<div class="kcard" id="kcgsafe"><b>🛡️ Stay safe online</b><p class="ksmall" style="font-size:14px;line-height:1.45;margin:6px 0 0">Never share your real name, school, address, phone number, passwords or photos. If a message makes you feel bad or confused, stop and tell a grown-up you trust.</p></div>')}catch(_){}return}gateView(v)}}catch(_){}
try{kMbLoad=function(){if(ok()&&ML)return ML.apply(this,arguments)}}catch(_){}
try{kMbSend=function(){if(ok()&&MS)return MS.apply(this,arguments)}}catch(_){}
document.addEventListener("click",e=>{const b=e.target.closest&&e.target.closest("[data-kcg]");if(!b)return;e.stopPropagation();e.preventDefault();const k=b.getAttribute("data-kcg");
  if(k==="allow"){const c=document.getElementById("kcgchk"),a=document.getElementById("kcgans"),m=document.getElementById("kcgmsg");
    if(!c||!c.checked){if(m)m.textContent="A parent or guardian must tick the box first.";return}
    if(!a||Number(a.value)!==G.a*G.b){newQ();G.msg="That is not right. Please ask a grown-up to help.";try{renderKids()}catch(_){}return}
    try{localStorage.setItem(KEY,"1");localStorage.setItem(KEY+"At",String(Date.now()))}catch(_){}newQ();try{KV={scr:"board"};renderKids();scrollTo(0,0)}catch(_){}}
  else if(k==="off"){try{localStorage.removeItem(KEY)}catch(_){}newQ();try{renderKids()}catch(_){}}
  else if(k==="on"){newQ();try{KV={scr:"board"};renderKids();scrollTo(0,0)}catch(_){}}},true);
try{const RK=renderKids;renderKids=function(){const r=RK.apply(this,arguments);try{if(KV&&KV.scr==="grown"&&!document.getElementById("kcgcard")){const box=document.querySelector(".kids");if(box)box.insertAdjacentHTML("beforeend",`<div class="kcard" id="kcgcard"><div class="kh">💬 Message Board on this device</div><p class="ksmall" style="font-size:15px;line-height:1.5">${ok()?"ON. Your child can read the board and send posts. Every post is checked by our safety filter first, and a grown-up moderator looks at anything it is not sure about.":"OFF. Your child cannot read or post on the Message Board. Battles and the leaderboard show a nickname and an avatar only."}</p><button class="kbtn" data-kcg="${ok()?"off":"on"}">${ok()?"Turn the Message Board off":"Turn the Message Board on"}</button>${hid().length?`<p class="ksmall" style="margin-top:10px">${hid().length} hidden player(s) on this device. <button class="kbtn" data-kcg="unhide">Show them again</button></p>`:""}</div>`)}}catch(_){}return r}}catch(_){}

/* Report and hide (block) on the Message Board in the store app (Google Play user-content rules). Hide is kept on this device;
   a report goes to the same grown-up moderator queue as posts. */
const BK="slKidsMbHide";const hid=()=>{try{return JSON.parse(localStorage.getItem(BK)||"[]")}catch(_){return []}};
try{const MR=kMbRow;kMbRow=function(r,pending){try{if(!pending&&hid().indexOf(String(r.nick))>=0)return ""}catch(_){}let h=MR(r,pending);
  if(!pending&&r.role!=="creator"&&r.role!=="admin"){const q=String(r.text||"").slice(0,90).replace(/"/g,"'");h=h.replace(/<\/div><\/div>$/,`<span class="kcgact"><button data-kcg="report" data-n="${esc(r.nick)}" data-t="${esc(q)}">🚩 Report</button><button data-kcg="hide" data-n="${esc(r.nick)}">🙈 Hide this player</button></span></div></div>`)}return h}}catch(_){}
document.addEventListener("click",e=>{const b=e.target.closest&&e.target.closest("[data-kcg]");if(!b)return;const k=b.getAttribute("data-kcg");if(k!=="report"&&k!=="hide"&&k!=="unhide")return;e.stopPropagation();e.preventDefault();
  if(k==="hide"){const a=hid();if(a.indexOf(b.dataset.n)<0)a.push(b.dataset.n);try{localStorage.setItem(BK,JSON.stringify(a.slice(-200)))}catch(_){}kMbMsg="🙈 Hidden on this device. A grown-up can undo it in Grown-ups.";try{kMbPaint()}catch(_){}}
  else if(k==="unhide"){try{localStorage.removeItem(BK)}catch(_){}try{renderKids()}catch(_){}}
  else{b.disabled=true;kMbMsg="Sending report…";try{kMbPaint()}catch(_){}
    fetch(KMBURL,{method:"POST",headers:{"content-type":"text/plain"},body:JSON.stringify({id:kMbId(),kind:"idea",text:("REPORT about "+b.dataset.n+": "+b.dataset.t).slice(0,200)})}).then(r=>r.json()).then(d=>{kMbMsg=d&&d.ok?"🚩 Reported. A grown-up moderator will look at it.":"🚩 Could not send the report. Please tell a grown-up.";try{kMbPaint()}catch(_){}}).catch(()=>{kMbMsg="🚩 No connection. Please tell a grown-up.";try{kMbPaint()}catch(_){}})}},true);
try{const st2=document.createElement("style");st2.textContent=".kcgact{display:flex;gap:8px;margin-top:6px}.kcgact button{border:1px solid rgba(255,255,255,.25);background:rgba(255,255,255,.08);color:inherit;font:inherit;font-size:12px;border-radius:10px;padding:5px 9px;cursor:pointer}";document.head.appendChild(st2)}catch(_){}
})();
