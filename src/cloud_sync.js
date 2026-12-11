/* Google sign-in progress sync (web, installed app and store apps). One saved copy per Google account at
   sync.solvinglifewith.com, found by the sign-in email, so the same Google account shares one copy on every device.
   On sign-in and each open, this device is merged with the saved copy: every answered item is kept, attempt counts
   and ladder progress take the higher number, and the newer answer time is kept. A thinner copy never replaces a fuller one. */
(function(){
function csInit(){
if(typeof HOSTED==="undefined"||!HOSTED)return;
const CS_URL="https://sync.solvinglifewith.com",CS_CID="184315933690-kq6qmc1qjsi177ht716s3ignsn0osd4u.apps.googleusercontent.com",CS_K="slCloud";
let cs=null;try{cs=JSON.parse(localStorage.getItem(CS_K)||"null")}catch(_){}
/* Installed iPhone/Android app: Google's pop-up can't report back to a home-screen app, so it uses Google's redirect sign-in.
   The server sends the person back with #gsi=<one-time code>, which is swapped here for the normal sign-in result. */
function csStandalone(){try{return matchMedia("(display-mode: standalone)").matches||navigator.standalone===true}catch(_){return false}}
setTimeout(async()=>{const h=location.hash;if(!/[#&]gsi(err)?=/.test(h))return;const m=h.match(/gsi=([0-9a-f]+)/);history.replaceState(null,"",location.pathname+location.search);
  if(!m){csMsg="Google sign-in did not work. Please try again, or use an email code.";return csModal()}
  try{const{st,j}=await csReq("/gsi/claim",{code:m[1]});if(st!==200||!j.token){csMsg=j.error||"Sign-in did not work. Please try again.";return csModal()}await csDone(j)}catch(_){csMsg="No connection. Please try again.";csModal()}},0);
let csT=0,csBusy=false,csMsg="";
const csSave=()=>{try{cs?localStorage.setItem(CS_K,JSON.stringify(cs)):localStorage.removeItem(CS_K)}catch(_){}};
const csScore=o=>{try{const k=o&&o.kids||{};return (typeof spScore==="function"?spScore(o):JSON.stringify(o).length/1000)+(+k.xp||0)/20+(+k.secs||0)/60}catch(_){return 0}}; // kids progress counts too (Dec 2 2026: a fresh phone must never replace a child's saved progress)
function csRich(o){const it=(o&&o.it)||{},k=(o&&o.kids)||{};let n=0,att=0,box=0,ok=0;for(const id in it){n++;const r=it[id]||[];att+=+r[2]||0;box+=+r[0]||0;ok+=+r[3]||0}return{n,att,box,ok,xp:+k.xp||0,secs:+k.secs||0,score:csScore(o)}}
function csBehind(a,b){return a.n<b.n||a.att<b.att||a.box<b.box||a.ok<b.ok||a.xp+0.5<b.xp||a.secs+1<b.secs||a.score+0.5<b.score}
function csItemBehind(a,b){return a.n<b.n||a.att<b.att||a.box<b.box||a.ok<b.ok}
let csReady=false,csMerging=0;
function csRecoverLocal(){try{const prev=localStorage.getItem("ea-drill-before-restore");if(!prev||typeof mergeState!=="function")return;const o=JSON.parse(prev);if(!o||typeof o!=="object"||!csItemBehind(csRich(S),csRich(o)))return;S=mergeState(S,o);S.upd=Date.now();localStorage.setItem(LKEY,JSON.stringify(S))}catch(_){}}
async function csReconcile(saved){if(csMerging>2)return false;csRecoverLocal();
  if(!saved||typeof saved.data!=="string"){csReady=true;await csPush();return false}
  let remote;try{remote=JSON.parse(saved.data)}catch(_){csReady=true;await csPush();return false}
  if(!remote||typeof remote!=="object"||typeof mergeState!=="function"){csReady=true;await csPush();return false}
  const localR=csRich(S),far=csRich(remote);let merged;try{merged=mergeState(S,remote)}catch(_){return false}
  const both=csRich(merged);
  if(csItemBehind(both,localR)||csItemBehind(both,far)){if(csItemBehind(localR,far)&&!csItemBehind(far,localR)){csApply(saved.data);return true}return false}
  const grew=csBehind(localR,both),serverNeeds=csBehind(far,both);
  S=merged;if(serverNeeds)S.upd=Date.now();else S.upd=Math.max(+S.upd||0,+saved.upd||0,+remote.upd||0);
  try{localStorage.setItem(LKEY,JSON.stringify(S))}catch(_){}
  cs.serverScore=both.score;cs.serverN=both.n;csSave();csReady=true;
  if(serverNeeds){csMerging++;try{await csPush()}finally{csMerging--}}
  if(grew){try{sessionStorage.setItem("slCloudPulled","1")}catch(_){}location.reload();return true}
  return false}

function csChip(){const el=document.getElementById("sync"),tx=document.getElementById("synctext");if(!el||!tx)return;
  el.style.cursor="pointer";el.title=cs?"Progress saved to your Google account":"Sign in with Google to keep your progress on every device";
  el.classList.toggle("ok",!!cs);tx.textContent=cs?("☁️ Saved to "+(cs.email||"your account")):"☁️ Free sign-in · save progress"}
const _setSync=window.setSync;if(typeof _setSync==="function")window.setSync=function(){_setSync.apply(this,arguments);csChip()};
function csApply(data){try{localStorage.setItem("ea-drill-before-restore",localStorage.getItem(LKEY)||"")}catch(_){}
  try{localStorage.setItem(LKEY,data);sessionStorage.setItem("slCloudPulled","1")}catch(_){}location.reload()}
async function csReq(path,body){const r=await fetch(CS_URL+path,{method:body?"POST":"GET",headers:Object.assign({"content-type":"application/json"},cs&&cs.token?{authorization:"Bearer "+cs.token}:{}),body:body?JSON.stringify(body):undefined});
  const j=await r.json().catch(()=>({}));if(r.status===401&&path!=="/login"){cs=null;csSave();csChip()}return{st:r.status,j}}
async function csPush(){if(!cs||csBusy||!csReady)return;csBusy=true;try{
  const mine=csRich(S);
  if((cs.serverN&&!mine.n&&cs.serverN>0)||(cs.serverScore&&mine.score+0.5<cs.serverScore)){csBusy=false;if(csMerging>2)return;csMerging++;try{const{st,j}=await csReq("/load");if(st===200&&j.saved&&j.saved.data)return await csReconcile(j.saved)}finally{csMerging--}return}
  S.upd=S.upd||Date.now();
  const{st,j}=await csReq("/save",{upd:S.upd,data:JSON.stringify(S)});
  if(st===409&&j.saved){csBusy=false;if(csMerging>2)return;csMerging++;try{return await csReconcile(j.saved)}finally{csMerging--}}
  if(st===200){cs.last=Date.now();cs.serverScore=mine.score;cs.serverN=mine.n;csSave()}}catch(_){}finally{csBusy=false}}
function csLater(ms){if(!cs)return;if(ms){clearTimeout(csT);csT=setTimeout(()=>{csT=0;csPush()},ms);return}if(csT)return;csT=setTimeout(()=>{csT=0;csPush()},60000)} // at most one cloud save a minute while studying (plus one when the app is closed or hidden)
const _persist=window.persist;if(typeof _persist==="function")window.persist=function(){const r=_persist.apply(this,arguments);csLater();return r};
document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden"&&cs){clearTimeout(csT);csT=0;csPush()}});
async function csOnCred(resp){csMsg="Checking your Google account…";csModal();
  try{const{st,j}=await csReq("/login",{id_token:resp.credential});if(st!==200||!j.token){csMsg=j.error||"Sign-in did not work. Please try again.";return csModal()}
    await csDone(j)}
  catch(_){csMsg="No connection. Please try again when you're online.";csModal()}}
async function csDone(j){
    try{window.slEv&&slEv("signin",(typeof acApp==="function"&&acApp())||(typeof SLAPP==="function"&&SLAPP())||"app")}catch(_){}
    cs={token:j.token,email:j.email,name:j.name,last:0,serverScore:0,serverN:0,acc:j.access?{access:j.access,usedMs:j.usedMs,limitMs:j.limitMs,at:Date.now()}:null};csSave();csChip();setTimeout(acDraw,50);
    try{refClaimNow()}catch(_){}
    csRecoverLocal();
    if(j.saved&&j.saved.data){csMsg="Found your saved progress. Combining it with this device…";csModal();const re=await csReconcile(j.saved);if(re)return;csMsg="Done! Progress on this device and in "+j.email+" is now one copy. Open the app on your other device and it will match.";csModal();return}
    csReady=true;await csPush();csMsg="Done! Your progress is now saved to "+j.email+". Sign in with the same email on any phone or computer to continue.";csModal()}
let csMailTo="",csMailSent=false;
function csMailHtml(){return csMailSent?`<div style="margin-top:12px"><p style="margin:0 0 6px">We emailed a 6-digit code to <b>${esc(csMailTo)}</b>. Check inbox and spam.</p><input id="cscode" inputmode="numeric" autocomplete="one-time-code" maxlength="6" placeholder="123456" style="width:100%;box-sizing:border-box;font-size:22px;letter-spacing:6px;text-align:center;padding:10px;border-radius:12px;border:1px solid #9aa7b2;background:#fff;color:#10202e;-webkit-text-fill-color:#10202e"><div style="display:flex;gap:8px;margin-top:8px"><button id="csverify" style="background:#0f766e;color:#fff;border:0;border-radius:12px;padding:13px 16px;font:700 16px system-ui;flex:1">Sign in</button><button id="csback" style="background:#e3ebf0;color:#10202e;border:1px solid #c9d3db;border-radius:12px;padding:12px 14px;font:700 15px system-ui">Change email</button></div></div>`
  :`<div style="margin-top:12px"><p style="margin:0 0 6px;font-weight:700">Or sign in with an email code</p><input id="csmail" type="email" autocomplete="email" placeholder="you@example.com" value="${esc(csMailTo)}" style="width:100%;box-sizing:border-box;font-size:16px;padding:12px;border-radius:12px;border:1px solid #9aa7b2;background:#fff;color:#10202e;-webkit-text-fill-color:#10202e"><button id="cssend" style="background:#0f766e;color:#fff;border:0;border-radius:12px;padding:13px 16px;font:700 16px system-ui;width:100%;margin-top:8px">Email me a code</button></div>`}
function csMailWire(){const sd=document.getElementById("cssend");if(sd)sd.onclick=async()=>{const e=(document.getElementById("csmail").value||"").trim();if(!/^[^\s@]+@[^\s@]+\.[a-z]{2,}$/i.test(e)){csMsg="Please type a valid email address.";return csModal()}
    csMailTo=e;csMsg="Sending your code…";csModal();try{const{st,j}=await csReq("/mail/start",{email:e});if(st!==200){csMsg=j.error||"Could not send the code.";return csModal()}csMailSent=true;csMsg="";csModal()}catch(_){csMsg="No connection. Please try again.";csModal()}};
  const v=document.getElementById("csverify");if(v)v.onclick=async()=>{const c=(document.getElementById("cscode").value||"").replace(/\D/g,"");if(c.length!==6){csMsg="Type the 6-digit code from the email.";return csModal()}
    csMsg="Checking your code…";csModal();try{const{st,j}=await csReq("/mail/verify",{email:csMailTo,code:c});if(st!==200||!j.token){csMsg=j.error||"That code did not work.";return csModal()}csMailSent=false;await csDone(j)}catch(_){csMsg="No connection. Please try again.";csModal()}};
  const bk=document.getElementById("csback");if(bk)bk.onclick=()=>{csMailSent=false;csMsg="";csModal()}}
function csGis(cb){if(window.google&&google.accounts&&google.accounts.id)return cb();const s=document.createElement("script");s.src="https://accounts.google.com/gsi/client";s.async=true;s.onload=cb;s.onerror=()=>{csMsg="Google sign-in could not load. Check your connection.";csModal()};document.head.appendChild(s)}
(function(){try{if(/[?&]app=native/.test(location.search))localStorage.setItem("slNative","1")}catch(_){}})();
function csNative(){try{return localStorage.getItem("slNative")==="1"}catch(_){return false}}
function csInApp(){if(csNative())return true;return /FBAN|FBAV|FB_IAB|FBIOS|Messenger|Instagram|Line\/|TikTok|musical_ly|Snapchat|Twitter|; wv\)/i.test(navigator.userAgent)}
function csModal(){let m=document.getElementById("csmodal");if(!m){m=document.createElement("div");m.id="csmodal";document.body.appendChild(m);if(!document.getElementById("csmodalcss")){const st=document.createElement("style");st.id="csmodalcss";st.textContent="#csmodal .btn{background:#0f766e!important;color:#fff!important;border:0!important}#csmodal .btn.ghost{background:#fff!important;color:#10202e!important;border:2px solid #10202e!important}#csmodal input{background:#fff!important;color:#10202e!important;-webkit-text-fill-color:#10202e}#csmodal a{color:#1d5fd1}";document.head.appendChild(st)}}
  m.style.cssText="position:fixed;inset:0;z-index:9999;background:rgba(10,15,30,.6);display:flex;align-items:center;justify-content:center;padding:18px";
  const when=cs&&cs.last?new Date(cs.last).toLocaleString("en-US",{month:"short",day:"numeric",hour:"numeric",minute:"2-digit"}):"";
  m.innerHTML=`<div style="background:#fff;color:#10202e;max-width:420px;width:100%;border-radius:20px;padding:22px;box-shadow:0 20px 60px rgba(0,0,0,.35);font:16px/1.45 system-ui,sans-serif">
   <div style="font-size:22px;font-weight:800;margin-bottom:6px">☁️ Keep your progress</div>
   ${cs?`<p style="margin:0 0 10px">Signed in as <b>${esc(cs.email||"")}</b>. Your progress in every Solving Life app saves to your Google account${when?` (last saved ${when})`:""}.</p>
     <div style="display:flex;gap:10px;flex-wrap:wrap"><button id="csnow" class="btn">Save now</button><button id="csout" class="btn ghost">Sign out</button><button id="csx" class="btn ghost">Close</button></div>`
   :`<p style="margin:0 0 12px"><b>Signing in is free.</b> It only saves your progress, nothing else. No card, no payment.</p><p style="margin:0 0 12px">Sign in with Google or an email code to save your progress and continue on any phone or computer. We only use your name and email to find your saved progress.</p>
     <div id="csbtn" style="min-height:44px;display:flex;justify-content:center"></div>
     ${csMailHtml()}
     <p style="font-size:13px;opacity:.75;margin:12px 0 0">${Date.now()<1798786799000?"<b>Free through Dec 31:</b> every app is open, no sign-in needed. Sign in only to save your progress on all your devices. No card. ":"Signing in starts your free hour and saves your progress. "}<a href="https://solvinglifewith.com/privacy.html" target="_blank" rel="noopener">Privacy</a></p>
     <div style="margin-top:12px;text-align:right"><button id="csx" class="btn ghost">Not now</button></div>`}
   ${csMsg?`<p style="margin:12px 0 0;font-weight:600">${esc(csMsg)}</p>`:""}</div>`;
  const close=()=>{m.remove();csMsg="";setTimeout(()=>{try{acDraw()}catch(_){}},30)};m.onclick=e=>{if(e.target===m)close()};
  const x=document.getElementById("csx");if(x)x.onclick=close;csMailWire();
  const o=document.getElementById("csout");if(o)o.onclick=()=>{cs=null;csSave();csChip();try{google.accounts.id.disableAutoSelect()}catch(_){}close()};
  const n=document.getElementById("csnow");if(n)n.onclick=async()=>{csMsg="Saving…";csModal();await csPush();csMsg="Saved.";csModal()};
  if(!cs&&csInApp()){const b=document.getElementById("csbtn");if(b){const ios=/iPhone|iPad|iPod/.test(navigator.userAgent)||(navigator.platform==="MacIntel"&&navigator.maxTouchPoints>1),u=location.href.replace(/^http:/,"https:"),go=ios?"x-safari-"+u:"intent://"+u.replace(/^https:\/\//,"")+"#Intent;scheme=https;package=com.android.chrome;S.browser_fallback_url="+encodeURIComponent(u)+";end";
    if(csNative()){b.style.cssText="display:block";b.innerHTML=`<p style="margin:0 0 10px;font-weight:700">In the app, sign in with an email code below. Use the same email you use on the website and your progress syncs both ways (it is the same account as Google sign-in with that email).</p>`;}else{b.style.cssText="display:block";b.innerHTML=`<p style="margin:0 0 10px;font-weight:700">Google sign-in does not work inside Messenger, Facebook or Instagram. Use the email code below, or open the app in ${ios?"Safari":"Chrome"} for Google sign-in:</p><a href="${go}" style="display:block;text-align:center;background:#1a73e8;color:#fff;font-weight:800;padding:14px;border-radius:999px;text-decoration:none">Open in ${ios?"Safari":"Chrome"}</a><p style="font-size:13px;margin:10px 0 0;opacity:.8">If nothing happens: tap ••• at the top, then <b>Open in ${ios?"Safari":"browser"}</b>.</p><button id="cscopy" style="background:#e3ebf0;color:#10202e;border:1px solid #c9d3db;border-radius:12px;padding:12px 14px;font:700 15px system-ui;margin-top:8px">Copy link</button>`;}
    const cp=document.getElementById("cscopy");if(cp)cp.onclick=()=>{try{navigator.clipboard.writeText(u);cp.textContent="Copied ✓"}catch(_){}}}return}
    if(!cs&&csStandalone()){const b=document.getElementById("csbtn");if(b){const nn=Math.random().toString(36).slice(2),q=new URLSearchParams({client_id:CS_CID,redirect_uri:CS_URL+"/gsi",response_type:"id_token",scope:"openid email profile",response_mode:"form_post",nonce:nn,prompt:"select_account"});
    b.style.cssText="display:block";b.innerHTML=`<a href="https://accounts.google.com/o/oauth2/v2/auth?${q}" style="display:flex;align-items:center;justify-content:center;gap:10px;background:#1a73e8;color:#fff;font:700 16px system-ui;padding:13px;border-radius:999px;text-decoration:none"><span style="background:#fff;border-radius:50%;width:26px;height:26px;display:inline-flex;align-items:center;justify-content:center;color:#1a73e8;font-weight:900">G</span>Sign in with Google</a>`}}
  else if(!cs)csGis(()=>{try{google.accounts.id.initialize(Object.assign({client_id:CS_CID,callback:csOnCred,auto_select:false,ux_mode:"popup"},csStandalone()?{ux_mode:"redirect",login_uri:CS_URL+"/gsi"}:{}));
    const b=document.getElementById("csbtn");if(b)google.accounts.id.renderButton(b,{theme:"filled_blue",size:"large",shape:"pill",text:"signin_with",width:280,locale:"en"})}catch(_){}})}

/* ---------- ACCESS: free 60-minute preview per Google account, then full access for people the owner adds in his hub.
   Kids (Becoming Genius) is always free. Not signed in = a sign-in screen on the exam apps. ---------- */
const AC_BUY="https://www.solvinglifellc.com/product-page/all-4-exam-study-apps-12-months-buy-one-get-all";
const AC_BUY_APP={cdl:{url:"https://www.solvinglifellc.com/product-page/cdl-permit-prep-app-12-months",label:"CDL Prep only: $10 for 12 months"}}; // single-app products; a grant for one opens that app only
function acApp(){try{return typeof view!=="undefined"&&view!=="start"&&typeof PARTS!=="undefined"&&PARTS[part]?PARTS[part].x:""}catch(_){return""}}
function acBuy(){const a=AC_BUY_APP[acApp()];return a?a.url:AC_BUY}
let acLast=Date.now(),acPend=0,acBusy=false;
const AC_ANON_MS=10*60000;let acAnon=0;try{acAnon=+localStorage.getItem("ac-anon")||0}catch(_){} // signed-out visitors get 10 minutes of a paid app before the sign-in wall
["pointerdown","keydown","touchstart","scroll"].forEach(ev=>document.addEventListener(ev,()=>{acLast=Date.now()},{passive:true,capture:true}));
function acKids(){try{return (typeof view!=="undefined"&&view==="kids")||(typeof part!=="undefined"&&typeof PARTS!=="undefined"&&PARTS[part]&&PARTS[part].free&&typeof view!=="undefined"&&view!=="start")||(typeof SLAPP==="function"&&["cit","drive","moto"].includes(SLAPP()))||(typeof SLAPP==="function"&&SLAPP()==="kids")||document.body.classList.contains("kidsmode")}catch(_){return false}}
function acState(){if(!cs)return"out";const a=cs.acc;if(!a)return"unknown";if(a.access!=="full"&&a.apps&&a.apps.length&&a.apps.includes(acApp()))return"full";return a.access}
function acLeft(){const a=cs&&cs.acc,m=a?Math.max(0,Math.ceil(((a.limitMs||3600000)-(a.usedMs||0))/60000)):60;return m>=2880?Math.floor(m/1440)+" days":m>=120?Math.floor(m/60)+" h":m+" min"}
async function acCheck(){if(!cs||acBusy)return;acBusy=true;try{const{st,j}=await csReq("/status");if(st===200&&j.access){if(!j.email){cs=null;csSave();csChip()}else{cs.acc=Object.assign(j,{at:Date.now()});csSave()}}}catch(_){}finally{acBusy=false;acDraw()}}
async function acTick(){if(!cs||!cs.acc||cs.acc.access!=="trial"||acState()==="full"||acPend<5000)return;const ms=acPend;acPend=0;
  try{const{st,j}=await csReq("/tick",{ms});if(st===200&&j.access){cs.acc=Object.assign(j,{at:Date.now()});csSave()}else acPend+=ms}catch(_){acPend+=ms}acDraw()}
function acBadge(show){try{if(show&&((typeof view!=="undefined"&&view==="tp")||(typeof tpAcadOn==="function"&&tpAcadOn())))show=false}catch(_){}let b=document.getElementById("acbadge");if(!show){if(b)b.remove();return}
  if(!b){b=document.createElement("button");b.id="acbadge";b.style.cssText="position:fixed;right:10px;bottom:10px;z-index:60;border:0;border-radius:999px;padding:8px 13px;font:700 13px system-ui;background:#ffd666;color:#3a2a00;box-shadow:0 4px 14px rgba(0,0,0,.25)";b.onclick=()=>window.open(acBuy(),"_blank");document.body.appendChild(b)}
  b.textContent="Free preview · "+acLeft()+" left · Get full access"}
function acWall(kind){let w=document.getElementById("acwall");if(!kind){if(w)w.remove();return}try{if(window.slEv&&!sessionStorage["slPw"+kind]){sessionStorage["slPw"+kind]=1;slEv("paywall_view",kind+":"+((typeof acApp==="function"&&acApp())||"app"))}}catch(_){}
  const one=AC_BUY_APP[acApp()],wk=kind+(one?":"+acApp():"");if(w&&w.dataset.k===wk)return;if(!w){w=document.createElement("div");w.id="acwall";document.body.appendChild(w)}w.dataset.k=wk;
  w.style.cssText="position:fixed;inset:0;z-index:9000;background:linear-gradient(160deg,#0f2e47,#1a6b55);color:#fff;display:flex;align-items:center;justify-content:center;padding:20px;overflow:auto";
  const kidsLink=`<p style="margin:16px 0 0;font-size:14px;opacity:.85">The kids app is always free: <a style="color:#ffd666" href="./?kids">Becoming Genius</a></p>`;
  w.innerHTML=kind==="out"?`<div style="max-width:440px;text-align:center;font:16px/1.5 system-ui,sans-serif">
    <div style="font-size:44px">🎓</div><div style="font:700 13px system-ui;letter-spacing:.08em;text-transform:uppercase;opacity:.8">${(document.title||"Solving Life Academy").replace(/[<>&"]/g,"")}</div>${Date.now()<1798786799000?`<h2 style="font-size:26px;margin:6px 0">Free week: every app is free</h2>
    <p>Sign in with Google or an email code and every Solving Life study app (CDL, enrolled agent, Series 65, SIE, MLO and more) is fully open and free through Thursday, December 31, with or without signing in. No card. Signing in saves your progress to your account.</p>`:(Date.now()<1798786799000?`<h2 style="font-size:26px;margin:6px 0">7 days free: every app</h2>
    <p>Sign in with Google or an email code by December 31 and every Solving Life study app (CDL, enrolled agent, Series 65, SIE, MLO and more) is fully open, free, for 7 days. No card. Your progress is saved to your account.</p>`:`<h2 style="font-size:26px;margin:6px 0">Start your free hour</h2>
    <p>Sign in with Google or an email code to study free for 60 minutes. Your progress is saved to your account and follows you to every phone and computer.</p>`)}
    <button id="acin" style="border:0;border-radius:999px;padding:14px 22px;font:800 17px system-ui;background:#ffd666;color:#3a2a00;margin-top:8px">Sign in (Google or email)</button>
    <p style="margin:14px 0 0"><a style="color:#ffd666" href="${AC_BUY}" target="_blank" rel="noopener">See full access options</a></p>${kidsLink}</div>`
  :`<div style="max-width:440px;text-align:center;font:16px/1.5 system-ui,sans-serif">
    <div style="font-size:44px">⏰</div><h2 style="font-size:26px;margin:6px 0">Your free hour is done</h2>
    <p>Hope it helped! Get full access to every Solving Life exam app (enrolled agent, Series 65, SIE, MLO, CDL, customs broker and more), always updated, with your progress kept.</p>
    ${one?`<a href="${one.url}" target="_blank" rel="noopener" style="display:inline-block;border-radius:999px;padding:14px 22px;font:800 17px system-ui;background:#ffd666;color:#3a2a00;text-decoration:none;margin-top:8px">${one.label}</a><br>`:""}
    <a href="${AC_BUY}" target="_blank" rel="noopener" style="display:inline-block;border-radius:999px;padding:${one?"10px 18px;font:700 15px":"14px 22px;font:800 17px"} system-ui;background:${one?"#fff":"#ffd666"};color:#3a2a00;text-decoration:none;margin-top:8px">${one?"Or every exam app: $49":"Get full access: $49 for all exam apps"}</a>
    <p style="font-size:14px;margin:8px 0 0;opacity:.9">Pay with the same email you signed in with (<b>${esc(cs&&cs.email||"")}</b>). Access opens in about a minute: come back and tap "I already paid".</p>
    <p style="margin:14px 0 0;display:flex;gap:6px;justify-content:center;flex-wrap:wrap"><input id="accode" placeholder="Have a code?" style="border:0;border-radius:999px;padding:10px 14px;font:600 15px system-ui;width:150px;text-transform:uppercase"><button id="acapply" style="border:0;border-radius:999px;padding:10px 14px;font:700 15px system-ui;background:#fff;color:#0f2e47">Apply</button></p>
    <p style="margin:10px 0 0"><button id="acre" style="background:none;border:1px solid #fff8;color:#fff;border-radius:999px;padding:9px 14px;font:600 14px system-ui">I already paid: check again</button></p>
    <p style="font-size:14px;opacity:.85">Signed in as ${esc(cs&&cs.email||"")} · <a style="color:#ffd666" href="#" id="acsw">use another account</a></p>${kidsLink}</div>`;
  const i=document.getElementById("acin");if(i)i.onclick=()=>csModal();
  const r=document.getElementById("acre");if(r)r.onclick=async()=>{r.textContent="Checking…";await acCheck();if(acState()!=="full")r.textContent="Not yet. Message us at info@solvinglifellc.com with this email."};
  const ap=document.getElementById("acapply");if(ap)ap.onclick=async()=>{const c=(document.getElementById("accode").value||"").trim();if(!c)return;ap.textContent="…";
    try{const{st,j}=await csReq("/redeem",{code:c});if(st===200&&j.access){cs.acc=Object.assign(j,{at:Date.now()});csSave();acDraw()}else{ap.textContent=j.error||"Not valid";return}}catch(_){ap.textContent="Offline"}};
  const sw=document.getElementById("acsw");if(sw)sw.onclick=e=>{e.preventDefault();cs=null;csSave();csChip();acDraw();csModal()}}
const AC_ON=/(^|\.)solvinglifewith\.com$|\.workers\.dev$|\.github\.io$/.test(location.hostname);
function acDraw(){if(!AC_ON||acKids()){acWall(null);acBadge(false);return}if(Date.now()<1798786800000){acWall(null);acBadge(true);const fb=document.getElementById("acbadge");if(fb)fb.textContent=cs?"🎁 Everything free through Dec 31":"🎁 Everything free through Dec 31 · Sign in to save progress";return} // owner Dec 1 2026: every app fully free, no sign-in needed, until Dec 31 (Denver)
const st=acState();
  if(st==="out"){if(acAnon<AC_ANON_MS&&!document.getElementById("csmodal")){acWall(null);acBadge(true);const bb=document.getElementById("acbadge");if(bb){bb.textContent=Date.now()<1796626799000?"Free week · Sign in: every app free to Dec 6":(Date.now()<1798786799000?"7 days free · Sign in: every app free for 7 days":"Try it free · "+Math.max(1,Math.ceil((AC_ANON_MS-acAnon)/60000))+" min · Sign in to save progress");bb.onclick=()=>csModal()}return}
    acBadge(false);if(!document.getElementById("csmodal"))acWall("out");else acWall(null);return}
  if(st==="expired"){acBadge(false);acWall("expired");return}
  acWall(null);acBadge(st==="trial");const bb=document.getElementById("acbadge");if(bb&&AC_BUY_APP[acApp()])bb.textContent="Free preview · "+acLeft()+" left · "+AC_BUY_APP[acApp()].label}
setInterval(()=>{if(cs&&cs.acc&&cs.acc.access==="trial"&&acState()!=="full"&&!acKids()&&document.visibilityState==="visible"&&Date.now()-acLast<120000)acPend+=15000},15000);
setInterval(()=>{if(AC_ON&&!cs&&!acKids()&&document.visibilityState==="visible"&&Date.now()-acLast<120000&&acAnon<AC_ANON_MS){acAnon+=15000;try{localStorage.setItem("ac-anon",acAnon)}catch(_){}}},15000);
setInterval(acTick,180000);setInterval(acDraw,4000);setInterval(acCheck,10*60000);
document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden")acTick();else acCheck()});
window.slAccess={check:acCheck,draw:acDraw};
window.slCloudOpen=csModal;
document.addEventListener("click",e=>{const c=e.target.closest&&e.target.closest("#sync");if(c){e.stopImmediatePropagation();csModal()}},true);
async function csStart(){csChip();try{acDraw()}catch(_){}if(!cs)return;acCheck();csRecoverLocal();try{if(sessionStorage.getItem("slCloudPulled")){sessionStorage.removeItem("slCloudPulled");csReady=true;return csLater(8000)}}catch(_){}
  try{const{st,j}=await csReq("/load");if(st!==200){if(cs.serverScore&&csRich(S).score+0.5>=cs.serverScore)csReady=true;return}if(j.saved&&j.saved.data){await csReconcile(j.saved);return}csReady=true;csLater(3000)}catch(_){}}
function csKid(){const k=document.body.classList.contains("kidsmode");let b=document.getElementById("cskid");
  if(!k){if(b)b.remove();return}if(!b){b=document.createElement("button");b.id="cskid";b.style.cssText="position:fixed;left:10px;bottom:10px;z-index:50;border:0;border-radius:999px;padding:8px 12px;font:600 13px system-ui;background:rgba(255,255,255,.92);color:#123;box-shadow:0 4px 14px rgba(0,0,0,.25)";b.onclick=e=>{e.stopPropagation();csModal()};document.body.appendChild(b)}
  b.textContent=cs?("☁️ Saved"):"🔐 Parents: save progress";b.title=cs?("Saved to "+(cs.email||"Google")):"Sign in with Google to save progress";b.style.background=cs?"rgba(255,255,255,.85)":"#1a73e8";b.style.color=cs?"#123":"#fff";b.style.padding=cs?"6px 10px":"9px 13px";b.style.fontSize=cs?"12px":"13.5px";b.style.opacity=cs?".8":"1";document.body.style.paddingBottom="56px"}
setTimeout(csStart,1200);setInterval(()=>{csChip();csKid()},3000);
}
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",csInit);else setTimeout(csInit,0);
})();

/* ---------- REFERRALS: a friend who opens your link and signs in counts; 2 friends = 30 days of CDL Prep (up to 3 times). ---------- */
(function(){try{const r=new URLSearchParams(location.search).get("ref");if(r&&/^[A-Za-z0-9]{6,12}$/.test(r)&&!localStorage.getItem("slRef"))localStorage.setItem("slRef",r)}catch(_){}})();
async function refClaimNow(){try{const r=localStorage.getItem("slRef");if(!r||!cs||localStorage.getItem("slRefDone"))return;const{st}=await csReq("/ref/claim",{ref:r});if(st===200)localStorage.setItem("slRefDone","1")}catch(_){}}
setTimeout(refClaimNow,4000);
window.refInfoGet=async function(){if(!cs)return null;try{const{st,j}=await csReq("/ref");return st===200?j:null}catch(_){return null}};
/* ---------- Group promo codes in links: ?code=MONTHFREE is kept until the person signs in, then redeemed once (Dec 1 2026) ---------- */
(function(){try{const c=new URLSearchParams(location.search).get("code");if(c&&/^[A-Za-z0-9-]{4,24}$/.test(c))localStorage.setItem("slCode",c.toUpperCase())}catch(_){}})();
async function codeRedeemNow(){try{const c=localStorage.getItem("slCode");if(!c||!cs)return;const{st,j}=await csReq("/redeem",{code:c});
  if(st===200&&j.access){cs.acc=Object.assign(j,{at:Date.now()});csSave();localStorage.removeItem("slCode");if(typeof acDraw==="function")acDraw();codeToast("🎉 Code "+c+" applied: "+(j.days?j.days+" days":j.added+" minutes")+" of full access to every study app.")}
  else if(st&&st!==401){localStorage.removeItem("slCode");codeToast("Code "+c+": "+((j&&j.error)||"not valid"))}}catch(_){}}
function codeToast(t){const d=document.createElement("div");d.textContent=t;d.style.cssText="position:fixed;left:50%;bottom:22px;transform:translateX(-50%);z-index:9999;background:#0f2e47;color:#fff;padding:12px 18px;border-radius:14px;font:700 15px system-ui;max-width:92vw;box-shadow:0 6px 24px #0005";document.body.appendChild(d);setTimeout(()=>d.remove(),7000)}
setTimeout(codeRedeemNow,3000);setInterval(codeRedeemNow,15000);
