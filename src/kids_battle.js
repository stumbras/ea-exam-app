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
let KBT=null,kBtTimer=0,kBtLast=null;
function kBtId(){try{if(KS().setup)return kLbK()}catch(_){}let g=null;try{g=JSON.parse(localStorage.getItem("kidsBtGuest")||"null")}catch(_){}
  if(!g){const b=new Uint8Array(12);crypto.getRandomValues(b);g={id:[...b].map(x=>x.toString(16).padStart(2,"0")).join(""),a:Math.floor(Math.random()*24),b:Math.floor(Math.random()*24)};try{localStorage.setItem("kidsBtGuest",JSON.stringify(g))}catch(_){}}return g}
function kBtApi(body){const L=kBtId();let av="🧠";try{av=String(KS().avatar||"🧠").slice(0,8)}catch(_){}
  return fetch(KBT_URL,{method:"POST",headers:{"content-type":"text/plain"},body:JSON.stringify(Object.assign({id:L.id,a:L.a,b:L.b,av},body))}).then(r=>r.json())}
function kBtPlain(Q){if(!Q||!Array.isArray(Q.o)||Q.o.length!==4||Q.a<0||Q.a>3)return null;let e="";
  if(Q.pic){const m=/^<div class="(?:kemoji|kflagbig)">([^<]{1,16})<\/div>$/.exec(Q.pic);if(m)e=m[1];else if(/^<div class="kpat">/.test(Q.pic)){e=[...Q.pic.matchAll(/<span[^>]*>([^<]{1,8})<\/span>/g)].map(x=>x[1]).join(" ")}else return null}
  return{q:String(Q.q),e,o:Q.o.map(String),a:Q.a,f:String(Q.f||"")}}
/* Battle modes (owner: "make more battle modes"). A mode is a list of sources; a level choice makes it fair between
   a kid and a grown-up or two kids of different ages. Questions are generated straight from the generators (never
   from the review queue: a due review returned the same question again and again, so players with history got
   "Could not make questions"). A plain arithmetic fallback guarantees a full set. */
const KBT_MODES=[
  {k:"mix",ic:"🧠",n:"Brain Mix",d:"A bit of everything",N:7,src:["math","sci","eng","code","geo","math","sci"]},
  {k:"math",ic:"➕",n:"Math Duel",d:"Numbers only",N:7,src:["math"]},
  {k:"fast",ic:"⚡",n:"Lightning",d:"10 quick sums. Speed wins",N:10,src:["sum"]},
  {k:"sci",ic:"🔬",n:"Science",d:"Space, animals, how things work",N:7,src:["sci"]},
  {k:"geo",ic:"🌍",n:"Flags & World",d:"Flags, countries, capitals",N:7,src:["flag","geo"]},
  {k:"eng",ic:"📖",n:"Word Wizard",d:"Spelling and words",N:7,src:["eng"]},
  {k:"code",ic:"💻",n:"Code & Logic",d:"Patterns and coding",N:7,src:["code","pat"]},
  {k:"boss",ic:"👑",n:"Boss Battle",d:"10 hard ones. No mercy",N:10,src:["math","sci","geo","code","eng"],hard:1}];
const KBT_LV=[{k:"easy",n:"😀 Easy"},{k:"mine",n:"🎯 My level"},{k:"hard",n:"🔥 Hard"}];
function kBtSum(L){const r=(a,b)=>a+Math.floor(Math.random()*(b-a+1)),big=L>8;let a,b,op,ans;const t=Math.random();
  if(t<.4){a=r(big?20:2,big?99:20);b=r(big?11:1,big?99:12);op="+";ans=a+b}else if(t<.7){a=r(big?30:5,big?150:20);b=r(1,Math.min(a,big?60:9));op="−";ans=a-b}else{a=r(2,big?12:6);b=r(2,big?12:9);op="×";ans=a*b}
  const o=new Set([ans]);let g=0;while(o.size<4&&g++<60){const d=r(1,big?10:4)*(Math.random()<.5?-1:1),w=ans+d;if(w>=0)o.add(w)}let x=ans+11;while(o.size<4)o.add(x++);
  const arr=[...o].sort(()=>Math.random()-.5);return{q:`${a} ${op} ${b} = ?`,o:arr.map(String),a:arr.indexOf(ans),f:`${a} ${op} ${b} = ${ans}`}}
function kBtGen(src,L){const T=Math.max(1,Math.min(5,Math.ceil(L/4)));
  if(src==="sum")return kBtSum(L);if(src==="math")return kMath(L);if(src==="flag")return kFlagQ(T);if(src==="pat")return kPatternQ(T);
  if(src==="eng")return kEng(T);if(src==="code")return Math.random()<.7?kCode(T):kBank("code",T);if(src==="geo")return Math.random()<.6?kGeo(T):kBank("geo",T);
  return Math.random()<.5&&T>=2?kSciGen(T):kBank("sci",T)}
function kBtLevel(src,df,hard){let L=4;try{const lv=KS().lv||{},s=src==="sum"||src==="math"?"math":src==="flag"||src==="geo"?"geo":src==="pat"||src==="code"?"code":src;L=+lv[s]||4}catch(_){}
  if(df==="easy")L=Math.min(L,3);else if(df==="hard")L=Math.min(20,Math.max(L+5,10));if(hard)L=Math.min(20,Math.max(L+4,12));return Math.max(1,Math.min(20,L|0))}
function kBtMakeQs(mode,df){const M=KBT_MODES.find(m=>m.k===mode)||KBT_MODES[0],out=[],seen=new Set();let tries=0;
  while(out.length<M.N&&tries<M.N*14){const src=M.src[tries%M.src.length];tries++;let Q=null;try{Q=kBtPlain(kBtGen(src,kBtLevel(src,df,M.hard)))}catch(_){}
    if(Q&&Q.q&&new Set(Q.o).size===4&&!seen.has(Q.q+Q.e)){seen.add(Q.q+Q.e);out.push(Q)}}
  let g=0;while(out.length<M.N&&g++<200){const Q=kBtPlain(kBtSum(kBtLevel("sum",df,M.hard)));if(Q&&!seen.has(Q.q)){seen.add(Q.q);out.push(Q)}}
  return out}
function kBtOpen(code){kBtClose(true);KBT={st:"menu",code:"",qs:[],i:0,c:0,ms:0,t0:0,srv:null,err:"",pick:-1,off:0,mode:(kBtLast||{}).mode||"mix",df:(kBtLast||{}).df||"mine",where:(kBtLast||{}).where||"net"};
  const o=document.createElement("div");o.id="kbt";o.className="kbtov";o.addEventListener("click",e=>{e.stopPropagation();const b=e.target.closest("[data-bt]");if(b)kBtClick(b.dataset.bt,b)});
  document.body.appendChild(o);kBtDraw();if(code){KBT.join=String(code).toUpperCase().replace(/[^A-Z]/g,"").slice(0,4);kBtJoin(KBT.join)}}
function kBtClose(silent){clearInterval(kBtTimer);kBtTimer=0;const o=document.getElementById("kbt");if(o)o.remove();KBT=null;if(!silent){try{render()}catch(_){}}}
function kBtErr(e){return e==="nocode"?"No battle with that code. Check the 4 letters.":e==="full"?"That battle already has two players.":e==="qs"?"Could not make questions. Try again.":"No connection. Check the internet and try again."}
function kBtNew(){kBtLast={mode:KBT.mode,df:KBT.df,where:KBT.where};
  if(KBT.where!=="net"){const qs=kBtMakeQs(KBT.mode,KBT.df);if(qs.length<3){KBT.err="Could not make questions. Try again.";return kBtDraw(true)}KBT.qs=qs;KBT.i=0;KBT.c=0;KBT.ms=0;KBT.pick=-1;
    if(KBT.where==="pass"){KBT.L={p:1,r:[null,null]};KBT.st="lready"}else{KBT.S={sc:[0,0],lock:[0,0],res:-1};KBT.st="split"}kBtPoll();return kBtDraw(true)}
  KBT.st="busy";kBtDraw();const qs=kBtMakeQs(KBT.mode,KBT.df);kBtApi({op:"new",qs}).then(j=>{if(!KBT)return;if(j.err){KBT.st="menu";KBT.err=kBtErr(j.err);return kBtDraw()}KBT.code=j.code;KBT.qs=j.qs;KBT.me=1;KBT.srv=j;kBtLiveSet(j.code);KBT.st="wait";kBtDraw();kBtPoll()}).catch(()=>{if(KBT){KBT.st="menu";KBT.err=kBtErr();kBtDraw()}})}
function kBtLive(){try{const v=JSON.parse(localStorage.getItem("kidsBtLive")||"null");return v&&v.code&&Date.now()-v.t<20*60000?v:null}catch(_){return null}}
function kBtLiveSet(code){try{if(code)localStorage.setItem("kidsBtLive",JSON.stringify({code,t:Date.now()}));else localStorage.removeItem("kidsBtLive")}catch(_){}}
function kBtJoin(code){if(!code||code.length!==4){KBT.err="Type the 4 letters of the battle code.";return kBtDraw()}KBT.st="busy";kBtDraw();
  kBtApi({op:"join",code}).then(j=>{if(!KBT)return;if(j.err){KBT.st="menu";KBT.err=kBtErr(j.err);return kBtDraw()}KBT.code=j.code;KBT.qs=j.qs||[];KBT.me=j.me;KBT.srv=j;KBT.off=j.now-Date.now();kBtLiveSet(j.code);const me=j.me===1?j.p1:j.p2;if(me&&me.n){KBT.i=me.n;KBT.c=me.c;KBT.ms=me.ms}
    KBT.st=!j.p2?"wait":KBT.i>=KBT.qs.length?"done":j.now<j.t0?"count":"play";KBT.qt=Date.now();kBtDraw();kBtPoll()}).catch(()=>{if(KBT){KBT.st="menu";KBT.err=kBtErr();kBtDraw()}})}
function kBtPoll(){clearInterval(kBtTimer);kBtTimer=setInterval(()=>{if(!KBT){clearInterval(kBtTimer);return}if(!document.getElementById("kbt")){const o=document.createElement("div");o.id="kbt";o.className="kbtov";o.addEventListener("click",e=>{e.stopPropagation();const b=e.target.closest("[data-bt]");if(b)kBtClick(b.dataset.bt,b)});document.body.appendChild(o);kBtDraw(true)}
  if(KBT.st==="count"){if(Date.now()+KBT.off>=KBT.srv.t0){KBT.st="play";KBT.qt=Date.now();kBtDraw()}else kBtDraw();}
  KBT.tick=(KBT.tick||0)+1;if(KBT.L||KBT.S||KBT.st==="menu")return;if(KBT.tick%3!==0)return;
  if(KBT.st==="done"&&KBT.final)return;
  kBtApi({op:"get",code:KBT.code}).then(j=>{if(!KBT||j.err)return;KBT.srv=j;KBT.off=j.now-Date.now();if(KBT.st==="wait"&&j.p2){KBT.st="count";}
    if(KBT.st==="done"){const a=j.p1,b=j.p2;if(a&&b&&a.n>=KBT.qs.length&&b.n>=KBT.qs.length&&!KBT.final){KBT.final=1;kBtLiveSet("");kBtReward()}}
    if(KBT.st!=="play"||KBT.pick<0)kBtDraw()}).catch(()=>{})},500)}
function kBtClick(a,b){if(!KBT)return;KBT.err="";
  if(a==="x"){if(KBT.st==="menu"||KBT.final)kBtLiveSet("");return kBtClose()}if(a==="resume"){const v=kBtLive();return v?kBtJoin(v.code):kBtDraw(true)}if(a==="copy"){try{navigator.clipboard.writeText(KBT.code)}catch(_){}KBT.err="Code copied: "+KBT.code;return kBtDraw(true)}if(a==="new")return kBtNew();
  if(a[0]==="m"&&a[1]===":"){KBT.mode=a.slice(2);return kBtDraw(true)}if(a[0]==="d"&&a[1]===":"){KBT.df=a.slice(2);return kBtDraw(true)}
  if(a==="join"){const i=document.getElementById("kbtcode");return kBtJoin(i?i.value.toUpperCase().replace(/[^A-Z]/g,"").slice(0,4):"")}
  if(a==="share"){const url="https://study.solvinglifewith.com/?kids&battle="+KBT.code,text="Brain Battle me in Becoming Genius! 🧠⚔️ Code: "+KBT.code;
    if(navigator.share)navigator.share({text,url}).catch(()=>{});else{try{navigator.clipboard.writeText(text+" "+url);KBT.err="Copied! Paste it in a message."}catch(_){KBT.err="Tell them the code: "+KBT.code}kBtDraw()}return}
  if(a==="again"){kBtLiveSet("");return kBtOpen()}
  if(a[0]==="w"&&a[1]===":"){KBT.where=a.slice(2);return kBtDraw(true)}
  if(a==="lgo"&&KBT.L){KBT.st="play";KBT.qt=Date.now();return kBtDraw(true)}
  if(a[0]==="s"&&a[2]===":"&&KBT.S&&KBT.st==="split"){const S=KBT.S,pl=+a[1],i=+a.slice(3),Q=KBT.qs[KBT.i];if(S.res>=0||S.lock[pl])return;
    if(i===Q.a){S.sc[pl]++;S.res=pl;try{kBeep("ok")}catch(_){}}else{S.lock[pl]=1;try{kBeep("no")}catch(_){}if(S.lock[0]&&S.lock[1])S.res=2}
    kBtDraw(true);if(S.res>=0)setTimeout(()=>{if(!KBT||!KBT.S)return;KBT.i++;S.lock=[0,0];S.res=-1;if(KBT.i>=KBT.qs.length){KBT.st="ldone";try{kBtLocalReward(S.sc[0]+S.sc[1]>0?Math.max(S.sc[0],S.sc[1]):0)}catch(_){}}kBtDraw(true)},1400);return}
  if(a[0]==="o"&&KBT.st==="play"&&KBT.pick<0){const i=+a.slice(1),Q=KBT.qs[KBT.i],ok=i===Q.a;KBT.pick=i;KBT.ms+=Math.min(60000,Date.now()-KBT.qt);if(ok)KBT.c++;
    try{kBeep(ok?"ok":"no")}catch(_){}kBtDraw(true);const n=KBT.i+1;if(!KBT.L)kBtApi({op:"ans",code:KBT.code,n,c:KBT.c,ms:KBT.ms}).then(j=>{if(KBT&&!j.err)KBT.srv=j}).catch(()=>{});
    setTimeout(()=>{if(!KBT)return;KBT.pick=-1;KBT.i=n;if(n>=KBT.qs.length){if(KBT.L){const L=KBT.L;L.r[L.p-1]={c:KBT.c,ms:KBT.ms};if(L.p===1){L.p=2;KBT.i=0;KBT.c=0;KBT.ms=0;KBT.st="lready"}else{KBT.st="ldone";try{kBtLocalReward(L.r[0].c)}catch(_){}}}else KBT.st="done"}else KBT.qt=Date.now();kBtDraw(true)},ok?700:1700)}}
function kBtReward(){try{const k=KS();if(!k.setup)return;const me=KBT.me===1?KBT.srv.p1:KBT.srv.p2,op=KBT.me===1?KBT.srv.p2:KBT.srv.p1,win=me.c>op.c||(me.c===op.c&&me.ms<op.ms);
  k.xp+=5*KBT.c;k.coins+=10+(win?15:0);k.bt=k.bt||{d:"",w:0,n:0};if(k.bt.d!==kToday()){k.bt.d=kToday();k.bt.w=0}k.bt.n++;
  if(win&&k.bt.w<3){k.bt.w++;kTix(1,"⚔️ Battle win");KBT.tix=1}persist()}catch(_){}}
function kBtLocalReward(right){const k=KS();if(!k.setup)return;k.bt=k.bt||{d:"",w:0,n:0,l:0};if(k.bt.d!==kToday()){k.bt.d=kToday();k.bt.w=0;k.bt.l=0}if((k.bt.l||0)>=5)return;k.bt.l=(k.bt.l||0)+1;k.xp+=3*right;k.coins+=5;KBT.lrw=`+${3*right} ⚡ XP · +5 coins`;persist()}
function kBtBar(){const s=KBT.srv||{},N=KBT.qs.length||KBT_N,row=(p,me)=>p?`<div class="kbtp${me?" me":""}"><span>${esc(p.av)}</span><b>${esc(p.nick)}${me?" (you)":""}</b><i><u style="width:${Math.round(p.n/N*100)}%"></u></i><em>✓ ${p.c}</em></div>`:`<div class="kbtp"><span>❔</span><b>Waiting for player 2…</b><i></i><em></em></div>`;
  return `<div class="kbtbar">${row(s.p1,KBT.me===1)}${row(s.p2,KBT.me===2)}</div>`}
function kBtDraw(force){const o=document.getElementById("kbt");if(!o||!KBT)return;const B=KBT;let h="";
  const top=`<div class="kbttop"><b>⚔️ Brain Battle</b><button data-bt="x">✕</button></div>`,err=B.err?`<div class="kbterr">${esc(B.err)}</div>`:"";
  if(B.st==="menu"){const M=KBT_MODES.find(m=>m.k===B.mode)||KBT_MODES[0];h=`${top}<div class="kbtc"><div class="kbth">Battle a friend, or your mom or dad!</div><div class="kbts">Two phones, same questions. Most right answers wins. A tie goes to the faster brain.</div>
    ${(()=>{const v=kBtLive();return v?`<button class="kbtb go" style="background:#ffd54a;color:#201a00" data-bt="resume">↩️ Back to my battle ${esc(v.code)}</button>`:""})()}<div class="kbtlab">1. Pick a battle</div><div class="kbtmodes">${KBT_MODES.map(m=>`<button data-bt="m:${m.k}" class="${m.k===M.k?"on":""}"><span>${m.ic}</span><b>${m.n}</b><i>${m.d}</i></button>`).join("")}</div>
    <div class="kbtlab">2. How hard?</div><div class="kbtlv">${KBT_LV.map(l=>`<button data-bt="d:${l.k}" class="${l.k===B.df?"on":""}">${l.n}</button>`).join("")}</div>
    <div class="kbtlab">3. Where?</div><div class="kbtwh">${[["net","📱📱","Two phones","needs internet"],["pass","🔁","One phone, take turns","works offline"],["split","↕️","One phone, split screen","works offline"]].map(w=>`<button data-bt="w:${w[0]}" class="${w[0]===B.where?"on":""}"><span>${w[1]}</span><b>${w[2]}</b><i>${w[3]}</i></button>`).join("")}</div>
    <button class="kbtb go" data-bt="new">⚔️ Start ${esc(M.n)}${B.where==="net"?" · get my code":""}</button><div class="kbts" style="margin-top:16px">Got a code from someone?</div>
    <input id="kbtcode" class="kbtin" maxlength="4" placeholder="CODE" autocapitalize="characters" autocomplete="off" value="${esc(B.join||"")}"><button class="kbtb" data-bt="join">➡️ Join battle</button>${err}</div>`}
  else if(B.st==="busy")h=`${top}<div class="kbtc"><div class="kbtbig">⏳</div><div class="kbth">Getting ready…</div></div>`;
  else if(B.st==="wait")h=`${top}<div class="kbtc"><div class="kbts">Your battle code</div><div class="kbtcode">${esc(B.code)}</div><div class="kbts">The other player opens Becoming Genius, taps ⚔️ Battle and types this code.</div>
    <button class="kbtb go" data-bt="share">📤 Send the invite link</button><button class="kbtb" data-bt="copy">📋 Copy the code</button>${kBtBar()}<div class="kbts">The battle starts by itself when they join.</div>${err}</div>`;
  else if(B.st==="count"){const left=Math.max(0,Math.ceil((B.srv.t0-(Date.now()+B.off))/1000));h=`${top}<div class="kbtc">${kBtBar()}<div class="kbtcode">${left||"GO!"}</div><div class="kbth">Get ready!</div></div>`}
  else if(B.st==="play"){const Q=B.qs[B.i];h=`${top}<div class="kbtc">${B.L?`<div class="kbtpl">Player ${B.L.p}</div>`:kBtBar()}<div class="kbts">Question ${B.i+1} of ${B.qs.length}</div><div class="kbtq">${esc(Q.q)}</div>${Q.e?`<div class="kbte">${esc(Q.e)}</div>`:""}
    <div class="kbto">${Q.o.map((x,i)=>`<button data-bt="o${i}" class="${B.pick<0?"":i===Q.a?"ok":i===B.pick?"bad":"dim"}">${esc(x)}</button>`).join("")}</div>${B.pick>=0&&B.pick!==Q.a&&Q.f?`<div class="kbtf">💡 ${esc(Q.f)}</div>`:""}</div>`}
  else if(B.st==="lready"){const L=B.L;h=`${top}<div class="kbtc"><div class="kbtbig">${L.p===1?"🙋":"🔁"}</div><div class="kbth">${L.p===1?"Player 1 goes first":"Pass the phone to Player 2"}</div><div class="kbts">${L.p===1?`${B.qs.length} questions. Player 2: no peeking!`:`Player 1 got ${L.r[0].c} of ${B.qs.length} in ${(L.r[0].ms/1000).toFixed(1)} s. Same questions. Can you beat that?`}</div><button class="kbtb go" data-bt="lgo">▶️ Player ${L.p}, I'm ready!</button></div>`}
  else if(B.st==="split"){const S=B.S,Q=B.qs[B.i],half=pl=>`<div class="kbsh${pl===0?" flip":""}"><div class="kbss"><b>Player ${pl+1}</b><em>${S.sc[pl]} ⭐</em><i>${B.i+1}/${B.qs.length}</i></div><div class="kbsq">${esc(Q.q)}${Q.e?` <span>${esc(Q.e)}</span>`:""}</div>
      <div class="kbso">${Q.o.map((x,i)=>`<button data-bt="s${pl}:${i}" class="${S.res>=0?(i===Q.a?"ok":"dim"):S.lock[pl]?"dim":""}">${esc(x)}</button>`).join("")}</div><div class="kbsm">${S.res===pl?"✅ Point!":S.res>=0?(S.res===2?"Nobody got it":"Too slow!"):S.lock[pl]?"❌ Locked. Wait…":"First right tap wins"}</div></div>`;
    h=`<div class="kbsw">${half(0)}<button class="kbsx" data-bt="x">✕</button>${half(1)}</div>`}
  else if(B.st==="ldone"){const N=B.qs.length;let a,b,line;if(B.S){a=B.S.sc[0];b=B.S.sc[1];line=`Player 1: ${a} ⭐ · Player 2: ${b} ⭐`}else{const r=B.L.r;a=r[0].c*1e6-r[0].ms;b=r[1].c*1e6-r[1].ms;line=`Player 1: ${r[0].c}/${N} in ${(r[0].ms/1000).toFixed(1)} s · Player 2: ${r[1].c}/${N} in ${(r[1].ms/1000).toFixed(1)} s`}
    h=`${top}<div class="kbtc"><div class="kbtbig">${a===b?"🤝":"🏆"}</div><div class="kbth">${a===b?"It's a tie!":"Player "+(a>b?1:2)+" wins!"}</div><div class="kbts">${line}</div>${B.lrw?`<div class="kbts">${B.lrw}</div>`:""}<button class="kbtb go" data-bt="again">🔁 New battle</button><button class="kbtb" data-bt="x">Done</button></div>`}
  else if(B.st==="done"){const s=B.srv||{},me=B.me===1?s.p1:s.p2,op=B.me===1?s.p2:s.p1,N=B.qs.length;
    if(!B.final)h=`${top}<div class="kbtc">${kBtBar()}<div class="kbtbig">⏱️</div><div class="kbth">You finished: ${B.c} of ${N} right!</div><div class="kbts">Waiting for the other player to finish…</div><button class="kbtb" data-bt="x">Leave</button></div>`;
    else{const win=me.c>op.c||(me.c===op.c&&me.ms<op.ms),tie=me.c===op.c&&me.ms===op.ms;
      h=`${top}<div class="kbtc"><div class="kbtbig">${tie?"🤝":win?"🏆":"💪"}</div><div class="kbth">${tie?"It's a tie!":win?"YOU WIN!":"So close! Rematch?"}</div>${kBtBar()}
      <div class="kbts">You: ${me.c}/${N} in ${(me.ms/1000).toFixed(1)} s · ${esc(op.nick)}: ${op.c}/${N} in ${(op.ms/1000).toFixed(1)} s${me.c===op.c&&!tie?" · same score, faster brain wins":""}</div>
      ${(()=>{try{return KS().setup?`<div class="kbts">+${5*B.c} ⚡ XP · +${10+(win?15:0)} coins${B.tix?" · +1 🎟️":""}</div>`:""}catch(_){return ""}})()}
      <button class="kbtb go" data-bt="again">🔁 New battle</button><button class="kbtb" data-bt="x">Done</button></div>`}}
  if(B.st==="menu"&&!force&&document.activeElement&&document.activeElement.id==="kbtcode")return;if(B.st==="menu"){const ci=document.getElementById("kbtcode");if(ci)B.join=ci.value}o.innerHTML=h}
function kBtCard(){const v=kBtLive();return `<div class="kcard kbtcard"><div class="kh">⚔️ Brain Battle <span class="ksmall">new!</span></div><div class="ksmall">Challenge a friend, or your mom or dad, on two phones. Same questions, fastest brain wins.</div><button class="kbtn green" style="width:100%;margin-top:8px" onclick="kBtOpen()">${v?"↩️ Back to battle "+esc(v.code):"⚔️ Battle!"}</button></div>`}
/* an app update reloads the page: never in the middle of a battle (it threw players out); it is applied after */
(function(){try{const AU=applyUpdate;applyUpdate=function(){if(KBT&&KBT.st!=="menu"&&!KBT.final){try{updateReady=null}catch(_){}setTimeout(()=>{try{checkUpdate()}catch(_){}},60000);return}return AU.apply(this,arguments)}}catch(_){}})();
(function(){const RC=kReportCard;kReportCard=function(){let h="";try{h=kBtCard()}catch(_){}return h+RC()};
  setTimeout(()=>{try{const c=new URLSearchParams(location.search).get("battle");if(c&&document.querySelector(".kids,#view"))kBtOpen(c);else{const v=kBtLive();if(v&&document.querySelector(".kids")){kBtOpen();kBtJoin(v.code)}}}catch(_){}},1200);
  const st=document.createElement("style");st.textContent=`.kbtov{position:fixed;inset:0;z-index:9000;background:linear-gradient(180deg,#1b1464,#0b0a2e);color:#fff;overflow:auto;font-family:inherit}
.kbttop{display:flex;justify-content:space-between;align-items:center;padding:14px 16px;font-size:20px}.kbttop button{background:rgba(255,255,255,.15);border:0;color:#fff;font-size:18px;width:40px;height:40px;border-radius:50%;cursor:pointer}
.kbtwh{display:flex;flex-direction:column;gap:8px}.kbtwh button{display:flex;align-items:center;gap:10px;background:rgba(255,255,255,.1);border:2px solid transparent;color:#fff;border-radius:14px;padding:10px 12px;cursor:pointer;font-family:inherit;text-align:left}.kbtwh button span{font-size:22px}.kbtwh button b{font-size:15px;flex:1}.kbtwh button i{font-style:normal;font-size:12px;opacity:.8}.kbtwh button.on{border-color:#ffd54a;background:rgba(255,213,74,.22)}.kbtpl{font-size:18px;font-weight:900;background:rgba(255,255,255,.14);border-radius:12px;padding:8px;margin:4px 0}
.kbsw{position:fixed;inset:0;display:flex;flex-direction:column}.kbsh{flex:1;min-height:0;display:flex;flex-direction:column;justify-content:center;padding:8px 14px;gap:6px;text-align:center}.kbsh.flip{transform:rotate(180deg);background:rgba(255,255,255,.07)}.kbss{display:flex;justify-content:space-between;align-items:center;font-size:14px}.kbss em{font-style:normal;font-weight:900;font-size:18px}.kbss i{font-style:normal;opacity:.7}.kbsq{font-size:clamp(15px,4.4vw,21px);font-weight:800;line-height:1.25}.kbsq span{font-size:1.3em}.kbso{display:grid;grid-template-columns:1fr 1fr;gap:7px}.kbso button{background:#fff;color:#14163a;border:0;border-radius:13px;padding:11px 6px;font-size:clamp(14px,4vw,18px);font-weight:800;font-family:inherit;cursor:pointer;min-height:48px}.kbso button.ok{background:#2fd17d;color:#04351c}.kbso button.dim{opacity:.35}.kbsm{font-size:13px;opacity:.85;min-height:18px}.kbsx{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);z-index:2;width:34px;height:34px;border-radius:50%;border:2px solid #fff;background:#1b1464;color:#fff;font-size:14px;cursor:pointer}
.kbtlab{text-align:left;font-weight:900;font-size:15px;margin:14px 0 6px}.kbtmodes{display:grid;grid-template-columns:1fr 1fr;gap:8px}.kbtmodes button{background:rgba(255,255,255,.1);border:2px solid transparent;color:#fff;border-radius:16px;padding:10px 8px;cursor:pointer;font-family:inherit;display:flex;flex-direction:column;align-items:center;gap:2px}.kbtmodes button span{font-size:28px}.kbtmodes button b{font-size:15px}.kbtmodes button i{font-style:normal;font-size:11.5px;opacity:.8;line-height:1.25}.kbtmodes button.on,.kbtlv button.on{border-color:#ffd54a;background:rgba(255,213,74,.22)}.kbtlv{display:flex;gap:8px}.kbtlv button{flex:1;background:rgba(255,255,255,.1);border:2px solid transparent;color:#fff;border-radius:14px;padding:11px 4px;font-size:14.5px;font-weight:700;cursor:pointer;font-family:inherit}
.kbtc{max-width:460px;margin:0 auto;padding:6px 18px 40px;text-align:center}.kbtbig{font-size:64px;margin:10px 0 4px}.kbth{font-size:22px;font-weight:900;margin:6px 0}.kbts{font-size:14.5px;opacity:.85;margin:8px 0;line-height:1.4}
.kbtb{display:block;width:100%;margin:10px 0;padding:15px;border-radius:16px;border:0;font:900 18px inherit;background:rgba(255,255,255,.16);color:#fff;cursor:pointer}.kbtb.go{background:#2ec27e;color:#06301c}
.kbtin{width:100%;box-sizing:border-box;padding:14px;border-radius:16px;border:3px solid rgba(255,255,255,.35);background:#fff;color:#14163a;font:900 30px inherit;letter-spacing:.3em;text-align:center;text-transform:uppercase}
.kbtcode{font-size:72px;font-weight:900;letter-spacing:.12em;color:#ffd23f;margin:6px 0}.kbterr{background:#ff4d6d;color:#fff;border-radius:12px;padding:10px;margin-top:10px;font-weight:800}
.kbtbar{margin:10px 0 14px}.kbtp{display:grid;grid-template-columns:30px 1fr 90px 44px;gap:8px;align-items:center;padding:7px 10px;border-radius:12px;background:rgba(255,255,255,.08);margin:5px 0;text-align:left;font-size:14px}.kbtp.me{background:rgba(46,194,126,.25)}.kbtp span{font-size:20px}.kbtp b{overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.kbtp i{height:10px;border-radius:6px;background:rgba(255,255,255,.18);overflow:hidden;display:block}.kbtp i u{display:block;height:100%;background:#ffd23f;transition:width .4s}.kbtp em{font-style:normal;font-weight:900;text-align:right}
.kbtq{background:#fff;color:#14163a;border-radius:18px;padding:18px;font-size:21px;font-weight:900;line-height:1.3;margin:8px 0}.kbte{font-size:44px;margin:8px 0;letter-spacing:.08em}
.kbto{display:grid;grid-template-columns:1fr 1fr;gap:10px}.kbto button{padding:18px 8px;border-radius:16px;border:0;background:#fff;color:#14163a;font:900 19px inherit;cursor:pointer;min-height:68px}.kbto button.ok{background:#2ec27e;color:#fff}.kbto button.bad{background:#ff4d6d;color:#fff}.kbto button.dim{opacity:.45}
.kbtf{background:rgba(255,255,255,.12);border-radius:12px;padding:10px;margin-top:10px;font-size:14.5px;text-align:left}`;document.head.appendChild(st)})();
