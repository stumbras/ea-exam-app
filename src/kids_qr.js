/* ✈️ No-internet battles between two phones (owner: "proximity bluetooth connection usable with no internet… on
   airplanes… would work between android and iphones"). Web apps can't do phone-to-phone Bluetooth on iPhone, so
   the phones talk by QR code: phone 1 shows a QR (battle type, level and a random seed), phone 2 scans it with the
   camera and builds the exact same questions offline. Both play, then each shows a result QR the other scans.
   A typed code works too when a camera isn't handy. The question hash catches different app versions. */
const KQR_B36="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
function kQrRng(seed){let a=seed>>>0;return function(){a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}
function kQrHash(qs){let h=7;qs.forEach(q=>{const s=q.q+"|"+q.o[q.a];for(let i=0;i<s.length;i++)h=(h*31+s.charCodeAt(i))%1296});return KQR_B36[h/36|0]+KQR_B36[h%36]}
function kQrMake(mi,L,seed){const M=KBT_MODES[mi];if(!M)return[];const R=Math.random,lv=kBtLevel;
  let sv=null;try{sv=kRecent.slice();kRecent.length=0}catch(_){}Math.random=kQrRng(seed);kBtLevel=function(src,df,hard){return hard?Math.min(20,Math.max(L+4,12)):L};
  try{return kBtMakeQs(M.k,"mine")}finally{Math.random=R;kBtLevel=lv;try{if(sv){kRecent.length=0;kRecent.push(...sv)}}catch(_){}}}
function kQrPack(mi,L,seed,h){let s="";for(let i=0;i<5;i++){s=KQR_B36[seed%36]+s;seed=Math.floor(seed/36)}return KQR_B36[mi]+KQR_B36[L]+s+h}
function kQrUnpack(t){t=String(t||"").toUpperCase();const m=t.match(/QB=([0-9A-Z-]{9,14})/)||[null,t];const c=m[1].replace(/[^0-9A-Z]/g,"");if(c.length!==9)return null;
  const mi=KQR_B36.indexOf(c[0]),L=KQR_B36.indexOf(c[1]);let seed=0;for(let i=2;i<7;i++)seed=seed*36+KQR_B36.indexOf(c[i]);
  if(mi<0||mi>=KBT_MODES.length||L<1||L>20)return null;return{mi,L,seed,h:c.slice(7),code:c}}
function kQrPretty(c){return c.slice(0,3)+"-"+c.slice(3,6)+"-"+c.slice(6)}
function kQrSvg(text){try{const q=qrcode(0,"M");q.addData(text);q.make();return q.createSvgTag({cellSize:6,margin:3,scalable:true})}catch(_){return""}}
function kQrStart(P,role){const qs=kQrMake(P.mi,P.L,P.seed);if(qs.length<3){KBT.err="Could not make questions. Try again.";KBT.st="menu";return kBtDraw(true)}
  if(role==="j"&&kQrHash(qs)!==P.h){KBT.err="The two phones have different app versions. Open Becoming Genius with internet once on both phones to update, then try again.";KBT.st="menu";return kBtDraw(true)}
  Object.assign(KBT,{qs,i:0,c:0,ms:0,pick:-1,mode:KBT_MODES[P.mi].k,L:{p:1,r:[null,null]},Q:{P,role,me:null,op:null}});KBT.st=role==="h"?"qshow":"qready";kBtPoll();kBtDraw(true)}
function kQrNew(){const mi=Math.max(0,KBT_MODES.findIndex(m=>m.k===KBT.mode)),src=KBT_MODES[mi].src[0];let L=kBtLevel(src==="f:emo"?"math":src,KBT.df,0);L=Math.max(1,Math.min(20,L|0));
  const seed=Math.floor(Math.random()*60466175),qs=kQrMake(mi,L,seed);kQrStart({mi,L,seed,h:kQrHash(qs)},"h");try{slEv("feature",{f:"qr_battle_host"})}catch(_){}}
function kQrResPack(){const Q=KBT.Q,c=Math.min(35,KBT.c),t=Math.min(1679615,Math.round(KBT.ms/100));let ts="";let x=t;for(let i=0;i<4;i++){ts=KQR_B36[x%36]+ts;x=Math.floor(x/36)}
  const ck=(c*7+t+Q.P.seed)%36;return"SLR"+KQR_B36[c]+ts+KQR_B36[ck]}
function kQrResUnpack(t){const m=String(t||"").toUpperCase().replace(/[^0-9A-Z]/g,"").match(/SLR([0-9A-Z])([0-9A-Z]{4})([0-9A-Z])/);if(!m)return null;
  const c=KQR_B36.indexOf(m[1]);let ms=0;for(const ch of m[2])ms=ms*36+KQR_B36.indexOf(ch);if((c*7+ms+KBT.Q.P.seed)%36!==KQR_B36.indexOf(m[3]))return{bad:1};return{c,ms:ms*100}}
function kQrDone(){try{kBtLocalReward(KBT.c)}catch(_){}try{slEv("feature",{f:"qr_battle_done"})}catch(_){}}
/* camera scanner: BarcodeDetector where the phone has it (Android Chrome), jsQR everywhere else (iPhone) */
let kQrCam=null;
function kQrStop(){if(!kQrCam)return;clearInterval(kQrCam.t);try{kQrCam.s.getTracks().forEach(t=>t.stop())}catch(_){}kQrCam=null}
function kQrScan(kind){kQrStop();const v=document.getElementById("kqrv");if(!v)return;const msg=document.getElementById("kqrm");
  if(!navigator.mediaDevices||!navigator.mediaDevices.getUserMedia){if(msg)msg.textContent="This browser can't open the camera. Type the code instead.";return}
  navigator.mediaDevices.getUserMedia({video:{facingMode:"environment"},audio:false}).then(s=>{if(!KBT||!document.getElementById("kqrv")){s.getTracks().forEach(t=>t.stop());return}
    v.srcObject=s;v.setAttribute("playsinline","");v.muted=true;v.play().catch(()=>{});const cv=document.createElement("canvas"),cx=cv.getContext("2d",{willReadFrequently:true});
    let bd=null;try{if("BarcodeDetector"in window)bd=new BarcodeDetector({formats:["qr_code"]})}catch(_){}
    kQrCam={s,t:setInterval(()=>{if(!kQrCam||!v.videoWidth)return;const hit=txt=>{if(!txt||!kQrCam)return;kQrStop();kQrGot(kind,txt)};
      if(bd){bd.detect(v).then(r=>{if(r&&r[0])hit(r[0].rawValue)}).catch(()=>{});return}
      const w=Math.min(640,v.videoWidth),h=Math.round(v.videoHeight*w/v.videoWidth);cv.width=w;cv.height=h;cx.drawImage(v,0,0,w,h);
      try{const r=jsQR(cx.getImageData(0,0,w,h).data,w,h,{inversionAttempts:"dontInvert"});if(r&&r.data)hit(r.data)}catch(_){}},220)}})
  .catch(()=>{if(msg)msg.textContent="The camera is off for this app. Allow the camera in your phone settings, or type the code below."})}
function kQrGot(kind,txt){if(!KBT)return;KBT.err="";
  if(kind==="b"){const P=kQrUnpack(txt);if(!P){KBT.err="That isn't a battle code. Try again.";return kBtDraw(true)}try{slEv("feature",{f:"qr_battle_join"})}catch(_){}return kQrStart(P,"j")}
  const r=kQrResUnpack(txt);if(!r||r.bad){KBT.err=r?"That result is from a different battle.":"That isn't a result code. Try again.";return kBtDraw(true)}KBT.Q.op=r;KBT.st="qend";kBtDraw(true)}
const _kQrDraw=kBtDraw;
kBtDraw=function(force){const B=KBT;if(!B||!B.st||B.st[0]!=="q"||!document.getElementById("kbt"))return _kQrDraw(force);
  const o=document.getElementById("kbt"),top=`<div class="kbttop"><b>✈️ No-internet battle</b><button data-bt="x">✕</button></div>`,err=B.err?`<div class="kbterr">${esc(B.err)}</div>`:"",Q=B.Q,N=(B.qs||[]).length;
  const cam=(kind,lab)=>`<div class="kqrcam"><video id="kqrv" playsinline muted></video><div class="kqrbox"></div></div><div class="kbts" id="kqrm">Point the camera at the ${lab} on the other phone.</div>
    <input id="kqrin" class="kbtin" maxlength="14" placeholder="${kind==="b"?"ABC-DEF-GHI":"SLR…"}" autocapitalize="characters" autocomplete="off" style="letter-spacing:2px"><button class="kbtb" data-bt="qtype:${kind}">⌨️ Use typed code</button>`;
  let h="";
  if(B.st==="qscan")h=`${top}<div class="kbtc"><div class="kbth">Scan the battle QR</div>${cam("b","battle QR")}${err}</div>`;
  else if(B.st==="qshow"){const code=kQrPack(Q.P.mi,Q.P.L,Q.P.seed,Q.P.h),M=KBT_MODES[Q.P.mi];
    h=`${top}<div class="kbtc"><div class="kbth">${M.ic} ${esc(M.n)} · ${N} questions</div><div class="kbts">On the other phone: open Becoming Genius → ⚔️ Battle → <b>📷 Scan a no-internet QR code</b>.</div>
    <div class="kqrimg">${kQrSvg("https://study.solvinglifewith.com/?kids&qb="+code)}</div><div class="kbts">No camera? Type this code:</div><div class="kbtcode" style="font-size:30px;letter-spacing:3px">${kQrPretty(code)}</div>
    <button class="kbtb go" data-bt="qplay">▶️ They scanned it. Let's play!</button><div class="kbts">Works on airplanes and between iPhone and Android. No internet or Bluetooth needed.</div>${err}</div>`}
  else if(B.st==="qready"){const M=KBT_MODES[Q.P.mi];h=`${top}<div class="kbtc"><div class="kbtbig">✅</div><div class="kbth">Battle loaded: ${M.ic} ${esc(M.n)}</div><div class="kbts">Same ${N} questions as the other phone. Most right answers wins. A tie goes to the faster brain.</div><button class="kbtb go" data-bt="qplay">▶️ Start!</button></div>`}
  else if(B.st==="qdone"){const r=kQrResPack();h=`${top}<div class="kbtc"><div class="kbth">You got ${Q.me.c} of ${N} in ${(Q.me.ms/1000).toFixed(1)} s</div>${B.lrw?`<div class="kbts">${B.lrw}</div>`:""}
    <div class="kbts">1. Show this to the other player so they can scan it:</div><div class="kqrimg sm">${kQrSvg(r)}</div><div class="kbts">Code: <b style="letter-spacing:2px">${r}</b></div>
    <button class="kbtb go" data-bt="qres">📷 2. Scan their result</button>${err}</div>`}
  else if(B.st==="qrscan")h=`${top}<div class="kbtc"><div class="kbth">Scan their result QR</div>${cam("r","result QR")}<button class="kbtb" data-bt="qback">◀ Back to my result</button>${err}</div>`;
  else if(B.st==="qend"){const a=Q.me,b=Q.op,win=a.c>b.c||(a.c===b.c&&a.ms<b.ms),tie=a.c===b.c&&Math.abs(a.ms-b.ms)<100;
    h=`${top}<div class="kbtc"><div class="kbtbig">${tie?"🤝":win?"🏆":"💪"}</div><div class="kbth">${tie?"It's a tie!":win?"You win!":"They win this time!"}</div>
    <div class="kbts">You: ${a.c}/${N} in ${(a.ms/1000).toFixed(1)} s · Them: ${b.c}/${N} in ${(b.ms/1000).toFixed(1)} s</div><button class="kbtb go" data-bt="again">🔁 New battle</button><button class="kbtb" data-bt="x">Done</button></div>`}
  o.innerHTML=h;
  if(B.st==="qscan"&&!kQrCam)kQrScan("b");if(B.st==="qrscan"&&!kQrCam)kQrScan("r");if(B.st!=="qscan"&&B.st!=="qrscan")kQrStop()};
const _kQrClick=kBtClick;
kBtClick=function(a,b){if(!KBT)return;
  if(a==="qscan"){KBT.err="";KBT.st="qscan";return kBtDraw(true)}
  if(a==="qplay"){KBT.err="";KBT.st="play";KBT.qt=Date.now();return kBtDraw(true)}
  if(a==="qres"){KBT.err="";KBT.st="qrscan";return kBtDraw(true)}
  if(a==="qback"){KBT.err="";KBT.st="qdone";return kBtDraw(true)}
  if(a.startsWith("qtype:")){const el=document.getElementById("kqrin");kQrStop();return kQrGot(a.slice(6),el?el.value:"")}
  if(a==="x"||a==="again")kQrStop();return _kQrClick(a,b)};
(function(){try{const st=document.createElement("style");st.textContent=`.kqrimg{background:#fff;border-radius:16px;padding:10px;margin:12px auto;width:min(78vw,300px)}.kqrimg.sm{width:min(60vw,220px)}.kqrimg svg{width:100%;height:auto;display:block}
.kqrcam{position:relative;width:min(82vw,320px);aspect-ratio:1;margin:12px auto;border-radius:18px;overflow:hidden;background:#000}.kqrcam video{width:100%;height:100%;object-fit:cover}
.kqrbox{position:absolute;inset:16%;border:3px solid #7cf;border-radius:14px;box-shadow:0 0 0 999px rgba(0,0,0,.35);animation:kpulse 1.4s infinite}`;document.head.appendChild(st)}catch(_){}
  setTimeout(()=>{try{const c=new URLSearchParams(location.search).get("qb");if(c&&document.querySelector(".kids,#view")){kBtOpen();const P=kQrUnpack("QB="+c);if(P)kQrStart(P,"j")}}catch(_){}},1800)})();
