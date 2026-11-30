/* ================= Kids: Brain Battle (two players, same questions, live) =================
   Owner: "i want battle my kid option now" + friend battles. One player makes a battle and gets a 4-letter code
   (or shares a link); the other types the code on their own phone. Both get the same 7 questions; the bar on top
   shows the other player's progress live. Most right answers wins; a tie goes to the faster player.
   Server: solvinglife-seo worker /bt (rooms kept 1 day). Hero names only, no real names. Questions travel as plain
   text (q, emoji line, 4 options, answer index, fact): picture questions drawn with SVG are skipped, so nothing
   from another player is ever inserted as HTML. Works without a profile too (a parent can join from a link).
   Rewards (only with a kids profile): +5 XP per right answer, +10 coins for playing, +15 more and up to 3
   tickets a day for winning. */
const KBT_URL="https://solvinglife-seo.linaskerbelis.workers.dev/bt",KBT_N=7;
let KBT=null,kBtTimer=0;
function kBtId(){try{if(KS().setup)return kLbK()}catch(_){}let g=null;try{g=JSON.parse(localStorage.getItem("kidsBtGuest")||"null")}catch(_){}
  if(!g){const b=new Uint8Array(12);crypto.getRandomValues(b);g={id:[...b].map(x=>x.toString(16).padStart(2,"0")).join(""),a:Math.floor(Math.random()*24),b:Math.floor(Math.random()*24)};try{localStorage.setItem("kidsBtGuest",JSON.stringify(g))}catch(_){}}return g}
function kBtApi(body){const L=kBtId();let av="🧠";try{av=String(KS().avatar||"🧠").slice(0,8)}catch(_){}
  return fetch(KBT_URL,{method:"POST",headers:{"content-type":"text/plain"},body:JSON.stringify(Object.assign({id:L.id,a:L.a,b:L.b,av},body))}).then(r=>r.json())}
function kBtPlain(Q){if(!Q||!Array.isArray(Q.o)||Q.o.length!==4||Q.a<0||Q.a>3)return null;let e="";
  if(Q.pic){const m=/^<div class="(?:kemoji|kflagbig)">([^<]{1,16})<\/div>$/.exec(Q.pic);if(m)e=m[1];else if(/^<div class="kpat">/.test(Q.pic)){e=[...Q.pic.matchAll(/<span[^>]*>([^<]{1,8})<\/span>/g)].map(x=>x[1]).join(" ")}else return null}
  return{q:String(Q.q),e,o:Q.o.map(String),a:Q.a,f:String(Q.f||"")}}
function kBtMakeQs(){const out=[],seen=new Set(),src=[["math",""],["sci",""],["eng","words"],["code",""],["geo","flags"],["math",""],["sci",""]];let guard=0;
  while(out.length<KBT_N&&guard++<80){const [s,sc]=src[out.length%src.length];let Q=null;try{Q=kBtPlain(kQ(s,sc))}catch(_){}if(Q&&!seen.has(Q.q+Q.e)){seen.add(Q.q+Q.e);out.push(Q)}}
  return out}
function kBtOpen(code){kBtClose(true);KBT={st:"menu",code:"",qs:[],i:0,c:0,ms:0,t0:0,srv:null,err:"",pick:-1,off:0};
  const o=document.createElement("div");o.id="kbt";o.className="kbtov";o.addEventListener("click",e=>{e.stopPropagation();const b=e.target.closest("[data-bt]");if(b)kBtClick(b.dataset.bt,b)});
  (document.getElementById("view")||document.body).appendChild(o);kBtDraw();if(code){KBT.join=String(code).toUpperCase().replace(/[^A-Z]/g,"").slice(0,4);kBtJoin(KBT.join)}}
function kBtClose(silent){clearInterval(kBtTimer);kBtTimer=0;const o=document.getElementById("kbt");if(o)o.remove();KBT=null;if(!silent){try{render()}catch(_){}}}
function kBtErr(e){return e==="nocode"?"No battle with that code. Check the 4 letters.":e==="full"?"That battle already has two players.":e==="qs"?"Could not make questions. Try again.":"No connection. Check the internet and try again."}
function kBtNew(){KBT.st="busy";kBtDraw();const qs=kBtMakeQs();kBtApi({op:"new",qs}).then(j=>{if(!KBT)return;if(j.err){KBT.st="menu";KBT.err=kBtErr(j.err);return kBtDraw()}KBT.code=j.code;KBT.qs=j.qs;KBT.me=1;KBT.srv=j;KBT.st="wait";kBtDraw();kBtPoll()}).catch(()=>{if(KBT){KBT.st="menu";KBT.err=kBtErr();kBtDraw()}})}
function kBtJoin(code){if(!code||code.length!==4){KBT.err="Type the 4 letters of the battle code.";return kBtDraw()}KBT.st="busy";kBtDraw();
  kBtApi({op:"join",code}).then(j=>{if(!KBT)return;if(j.err){KBT.st="menu";KBT.err=kBtErr(j.err);return kBtDraw()}KBT.code=j.code;KBT.qs=j.qs||[];KBT.me=j.me;KBT.srv=j;KBT.off=j.now-Date.now();KBT.st=j.p2?"count":"wait";kBtDraw();kBtPoll()}).catch(()=>{if(KBT){KBT.st="menu";KBT.err=kBtErr();kBtDraw()}})}
function kBtPoll(){clearInterval(kBtTimer);kBtTimer=setInterval(()=>{if(!KBT||!document.getElementById("kbt")){clearInterval(kBtTimer);return}
  if(KBT.st==="count"){if(Date.now()+KBT.off>=KBT.srv.t0){KBT.st="play";KBT.qt=Date.now();kBtDraw()}else kBtDraw();}
  KBT.tick=(KBT.tick||0)+1;if(KBT.tick%3!==0)return;
  if(KBT.st==="done"&&KBT.final)return;
  kBtApi({op:"get",code:KBT.code}).then(j=>{if(!KBT||j.err)return;KBT.srv=j;KBT.off=j.now-Date.now();if(KBT.st==="wait"&&j.p2){KBT.st="count";}
    if(KBT.st==="done"){const a=j.p1,b=j.p2;if(a&&b&&a.n>=KBT.qs.length&&b.n>=KBT.qs.length&&!KBT.final){KBT.final=1;kBtReward()}}
    if(KBT.st!=="play"||KBT.pick<0)kBtDraw()}).catch(()=>{})},500)}
function kBtClick(a,b){if(!KBT)return;KBT.err="";
  if(a==="x")return kBtClose();if(a==="new")return kBtNew();
  if(a==="join"){const i=document.getElementById("kbtcode");return kBtJoin(i?i.value.toUpperCase().replace(/[^A-Z]/g,"").slice(0,4):"")}
  if(a==="share"){const url="https://study.solvinglifewith.com/?kids&battle="+KBT.code,text="Brain Battle me in Becoming Genius! 🧠⚔️ Code: "+KBT.code;
    if(navigator.share)navigator.share({text,url}).catch(()=>{});else{try{navigator.clipboard.writeText(text+" "+url);KBT.err="Copied! Paste it in a message."}catch(_){KBT.err="Tell them the code: "+KBT.code}kBtDraw()}return}
  if(a==="again"){return kBtOpen()}
  if(a[0]==="o"&&KBT.st==="play"&&KBT.pick<0){const i=+a.slice(1),Q=KBT.qs[KBT.i],ok=i===Q.a;KBT.pick=i;KBT.ms+=Math.min(60000,Date.now()-KBT.qt);if(ok)KBT.c++;
    try{kBeep(ok?"ok":"no")}catch(_){}kBtDraw();const n=KBT.i+1;kBtApi({op:"ans",code:KBT.code,n,c:KBT.c,ms:KBT.ms}).then(j=>{if(KBT&&!j.err)KBT.srv=j}).catch(()=>{});
    setTimeout(()=>{if(!KBT)return;KBT.pick=-1;KBT.i=n;if(n>=KBT.qs.length){KBT.st="done"}else KBT.qt=Date.now();kBtDraw()},ok?700:1700)}}
function kBtReward(){try{const k=KS();if(!k.setup)return;const me=KBT.me===1?KBT.srv.p1:KBT.srv.p2,op=KBT.me===1?KBT.srv.p2:KBT.srv.p1,win=me.c>op.c||(me.c===op.c&&me.ms<op.ms);
  k.xp+=5*KBT.c;k.coins+=10+(win?15:0);k.bt=k.bt||{d:"",w:0,n:0};if(k.bt.d!==kToday()){k.bt.d=kToday();k.bt.w=0}k.bt.n++;
  if(win&&k.bt.w<3){k.bt.w++;kTix(1,"⚔️ Battle win");KBT.tix=1}persist()}catch(_){}}
function kBtBar(){const s=KBT.srv||{},N=KBT.qs.length||KBT_N,row=(p,me)=>p?`<div class="kbtp${me?" me":""}"><span>${esc(p.av)}</span><b>${esc(p.nick)}${me?" (you)":""}</b><i><u style="width:${Math.round(p.n/N*100)}%"></u></i><em>✓ ${p.c}</em></div>`:`<div class="kbtp"><span>❔</span><b>Waiting for player 2…</b><i></i><em></em></div>`;
  return `<div class="kbtbar">${row(s.p1,KBT.me===1)}${row(s.p2,KBT.me===2)}</div>`}
function kBtDraw(){const o=document.getElementById("kbt");if(!o||!KBT)return;const B=KBT;let h="";
  const top=`<div class="kbttop"><b>⚔️ Brain Battle</b><button data-bt="x">✕</button></div>`,err=B.err?`<div class="kbterr">${esc(B.err)}</div>`:"";
  if(B.st==="menu")h=`${top}<div class="kbtc"><div class="kbtbig">⚔️</div><div class="kbth">Battle a friend, or your mom or dad!</div><div class="kbts">Same 7 questions on two phones. Most right answers wins. A tie goes to the faster brain.</div>
    <button class="kbtb go" data-bt="new">🆕 Start a battle</button><div class="kbts" style="margin-top:14px">Got a code from someone?</div>
    <input id="kbtcode" class="kbtin" maxlength="4" placeholder="CODE" autocapitalize="characters" autocomplete="off" value="${esc(B.join||"")}"><button class="kbtb" data-bt="join">➡️ Join battle</button>${err}</div>`;
  else if(B.st==="busy")h=`${top}<div class="kbtc"><div class="kbtbig">⏳</div><div class="kbth">Getting ready…</div></div>`;
  else if(B.st==="wait")h=`${top}<div class="kbtc"><div class="kbts">Your battle code</div><div class="kbtcode">${esc(B.code)}</div><div class="kbts">The other player opens Becoming Genius, taps ⚔️ Battle and types this code.</div>
    <button class="kbtb go" data-bt="share">📤 Send the invite</button>${kBtBar()}<div class="kbts">The battle starts by itself when they join.</div>${err}</div>`;
  else if(B.st==="count"){const left=Math.max(0,Math.ceil((B.srv.t0-(Date.now()+B.off))/1000));h=`${top}<div class="kbtc">${kBtBar()}<div class="kbtcode">${left||"GO!"}</div><div class="kbth">Get ready!</div></div>`}
  else if(B.st==="play"){const Q=B.qs[B.i];h=`${top}<div class="kbtc">${kBtBar()}<div class="kbts">Question ${B.i+1} of ${B.qs.length}</div><div class="kbtq">${esc(Q.q)}</div>${Q.e?`<div class="kbte">${esc(Q.e)}</div>`:""}
    <div class="kbto">${Q.o.map((x,i)=>`<button data-bt="o${i}" class="${B.pick<0?"":i===Q.a?"ok":i===B.pick?"bad":"dim"}">${esc(x)}</button>`).join("")}</div>${B.pick>=0&&B.pick!==Q.a&&Q.f?`<div class="kbtf">💡 ${esc(Q.f)}</div>`:""}</div>`}
  else if(B.st==="done"){const s=B.srv||{},me=B.me===1?s.p1:s.p2,op=B.me===1?s.p2:s.p1,N=B.qs.length;
    if(!B.final)h=`${top}<div class="kbtc">${kBtBar()}<div class="kbtbig">⏱️</div><div class="kbth">You finished: ${B.c} of ${N} right!</div><div class="kbts">Waiting for the other player to finish…</div><button class="kbtb" data-bt="x">Leave</button></div>`;
    else{const win=me.c>op.c||(me.c===op.c&&me.ms<op.ms),tie=me.c===op.c&&me.ms===op.ms;
      h=`${top}<div class="kbtc"><div class="kbtbig">${tie?"🤝":win?"🏆":"💪"}</div><div class="kbth">${tie?"It's a tie!":win?"YOU WIN!":"So close! Rematch?"}</div>${kBtBar()}
      <div class="kbts">You: ${me.c}/${N} in ${(me.ms/1000).toFixed(1)} s · ${esc(op.nick)}: ${op.c}/${N} in ${(op.ms/1000).toFixed(1)} s${me.c===op.c&&!tie?" · same score, faster brain wins":""}</div>
      ${(()=>{try{return KS().setup?`<div class="kbts">+${5*B.c} ⚡ XP · +${10+(win?15:0)} coins${B.tix?" · +1 🎟️":""}</div>`:""}catch(_){return ""}})()}
      <button class="kbtb go" data-bt="again">🔁 New battle</button><button class="kbtb" data-bt="x">Done</button></div>`}}
  if(B.st==="menu"&&document.activeElement&&document.activeElement.id==="kbtcode")return;o.innerHTML=h}
function kBtCard(){return `<div class="kcard kbtcard"><div class="kh">⚔️ Brain Battle <span class="ksmall">new!</span></div><div class="ksmall">Challenge a friend, or your mom or dad, on two phones. Same questions, fastest brain wins.</div><button class="kbtn green" style="width:100%;margin-top:8px" onclick="kBtOpen()">⚔️ Battle!</button></div>`}
(function(){const RC=kReportCard;kReportCard=function(){let h=RC();try{h+=kBtCard()}catch(_){}return h};
  setTimeout(()=>{try{const c=new URLSearchParams(location.search).get("battle");if(c&&document.querySelector(".kids,#view"))kBtOpen(c)}catch(_){}},1200);
  const st=document.createElement("style");st.textContent=`.kbtov{position:fixed;inset:0;z-index:9000;background:linear-gradient(180deg,#1b1464,#0b0a2e);color:#fff;overflow:auto;font-family:inherit}
.kbttop{display:flex;justify-content:space-between;align-items:center;padding:14px 16px;font-size:20px}.kbttop button{background:rgba(255,255,255,.15);border:0;color:#fff;font-size:18px;width:40px;height:40px;border-radius:50%;cursor:pointer}
.kbtc{max-width:460px;margin:0 auto;padding:6px 18px 40px;text-align:center}.kbtbig{font-size:64px;margin:10px 0 4px}.kbth{font-size:22px;font-weight:900;margin:6px 0}.kbts{font-size:14.5px;opacity:.85;margin:8px 0;line-height:1.4}
.kbtb{display:block;width:100%;margin:10px 0;padding:15px;border-radius:16px;border:0;font:900 18px inherit;background:rgba(255,255,255,.16);color:#fff;cursor:pointer}.kbtb.go{background:#2ec27e;color:#06301c}
.kbtin{width:100%;box-sizing:border-box;padding:14px;border-radius:16px;border:3px solid rgba(255,255,255,.35);background:#fff;color:#14163a;font:900 30px inherit;letter-spacing:.3em;text-align:center;text-transform:uppercase}
.kbtcode{font-size:72px;font-weight:900;letter-spacing:.12em;color:#ffd23f;margin:6px 0}.kbterr{background:#ff4d6d;color:#fff;border-radius:12px;padding:10px;margin-top:10px;font-weight:800}
.kbtbar{margin:10px 0 14px}.kbtp{display:grid;grid-template-columns:30px 1fr 90px 44px;gap:8px;align-items:center;padding:7px 10px;border-radius:12px;background:rgba(255,255,255,.08);margin:5px 0;text-align:left;font-size:14px}.kbtp.me{background:rgba(46,194,126,.25)}.kbtp span{font-size:20px}.kbtp b{overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.kbtp i{height:10px;border-radius:6px;background:rgba(255,255,255,.18);overflow:hidden;display:block}.kbtp i u{display:block;height:100%;background:#ffd23f;transition:width .4s}.kbtp em{font-style:normal;font-weight:900;text-align:right}
.kbtq{background:#fff;color:#14163a;border-radius:18px;padding:18px;font-size:21px;font-weight:900;line-height:1.3;margin:8px 0}.kbte{font-size:44px;margin:8px 0;letter-spacing:.08em}
.kbto{display:grid;grid-template-columns:1fr 1fr;gap:10px}.kbto button{padding:18px 8px;border-radius:16px;border:0;background:#fff;color:#14163a;font:900 19px inherit;cursor:pointer;min-height:68px}.kbto button.ok{background:#2ec27e;color:#fff}.kbto button.bad{background:#ff4d6d;color:#fff}.kbto button.dim{opacity:.45}
.kbtf{background:rgba(255,255,255,.12);border-radius:12px;padding:10px;margin-top:10px;font-size:14.5px;text-align:left}`;document.head.appendChild(st)})();
